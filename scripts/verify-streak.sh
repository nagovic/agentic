#!/bin/sh
set -u

# Zero-dependency POSIX streak guardrail verifier for the agentic framework.
# Compatible with macOS BSD and Linux GNU userlands (sh, awk, grep, git).

DEFAULT_TEST_REGEX='(^|/)(tests?|__tests__)/|(\.|_)(test|spec)\.[^/]+$|Tests?\.[^/]+$'
DEFAULT_MAX_LEARNINGS=30

BASE_REF="${STREAK_BASE_REF:-}"
BRANCH_NAME="${STREAK_BRANCH_NAME:-}"
TEST_REGEX="${STREAK_TEST_PATH_REGEX:-$DEFAULT_TEST_REGEX}"
MAX_LEARNINGS="${STREAK_MAX_LEARNINGS:-$DEFAULT_MAX_LEARNINGS}"
ALLOW_GOVERNANCE="${STREAK_ALLOW_GOVERNANCE:-0}"
SKIP_TDD="${STREAK_SKIP_TDD:-0}"

FAIL_COUNT=0
WARN_COUNT=0
TMP_DIR=""

cleanup() {
  [ -n "${TMP_DIR:-}" ] && rm -rf "$TMP_DIR"
}
trap cleanup EXIT
trap 'cleanup; exit 129' HUP
trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM

usage() {
  cat <<'EOF'
Usage: sh scripts/verify-streak.sh [options]

Options:
  --base <ref>          Base git ref for branch diff checks (env: STREAK_BASE_REF)
  --branch <name>       Override branch name (env: STREAK_BRANCH_NAME)
  --test-regex <ere>    ERE matching test file paths, or 'off' (env: STREAK_TEST_PATH_REGEX)
  --max-learnings <N>   Max active entries in LEARNINGS.md (env: STREAK_MAX_LEARNINGS, default: 30)
  --allow-governance    Downgrade protected governance edits from FAIL to WARN (env: STREAK_ALLOW_GOVERNANCE=1)
  --skip-tdd            Skip TDD commit order and RED diff checks (env: STREAK_SKIP_TDD=1)
  -h, --help            Show this help message
EOF
}

log_fail() {
  FAIL_COUNT=$((FAIL_COUNT + 1))
  printf '[FAIL] %s\n' "$1"
}

log_warn() {
  WARN_COUNT=$((WARN_COUNT + 1))
  printf '[WARN] %s\n' "$1"
}

log_info() {
  printf '[INFO] %s\n' "$1"
}

log_ok() {
  printf '[OK]   %s\n' "$1"
}

is_protected_file() {
  case "$1" in
    CORE_RULES.md|\
    CLAUDE.md|\
    .github/copilot-instructions.md|\
    .antigravity/rules/workflow.md|\
    .antigravity/skills/streak-gatekeeper/SKILL.md|\
    workflow.json|\
    templates/REVIEW_CHECKLIST.md|\
    scripts/verify-streak.sh|\
    .githooks/pre-push|\
    templates/ci-streak-guard.yml|\
    .github/workflows/*)
      return 0
      ;;
    *)
      return 1
      ;;
  esac
}

# Parse CLI arguments
while [ $# -gt 0 ]; do
  case "$1" in
    --base)
      [ $# -ge 2 ] || { printf 'Missing value for --base\n' >&2; exit 2; }
      BASE_REF=$2
      shift 2
      ;;
    --branch)
      [ $# -ge 2 ] || { printf 'Missing value for --branch\n' >&2; exit 2; }
      BRANCH_NAME=$2
      shift 2
      ;;
    --test-regex)
      [ $# -ge 2 ] || { printf 'Missing value for --test-regex\n' >&2; exit 2; }
      TEST_REGEX=$2
      shift 2
      ;;
    --max-learnings)
      [ $# -ge 2 ] || { printf 'Missing value for --max-learnings\n' >&2; exit 2; }
      MAX_LEARNINGS=$2
      shift 2
      ;;
    --allow-governance)
      ALLOW_GOVERNANCE=1
      shift
      ;;
    --skip-tdd)
      SKIP_TDD=1
      shift
      ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      printf 'Unknown option: %s\n' "$1" >&2
      usage >&2
      exit 2
      ;;
  esac
done

case "$MAX_LEARNINGS" in
  ''|*[!0-9]*)
    printf 'Invalid --max-learnings value: %s (must be a non-negative integer)\n' "$MAX_LEARNINGS" >&2
    exit 2
    ;;
esac

if ! git rev-parse --show-toplevel >/dev/null 2>&1; then
  printf 'Error: must be run inside a git repository.\n' >&2
  exit 2
fi

REPO_ROOT=$(git rev-parse --show-toplevel)
cd "$REPO_ROOT" || exit 2

TMP_DIR=$(mktemp -d "${TMPDIR:-/tmp}/verify-streak.XXXXXX") || {
  printf 'Error: failed to create temporary directory.\n' >&2
  exit 2
}

if [ -z "$BRANCH_NAME" ]; then
  BRANCH_NAME=$(git symbolic-ref --short HEAD 2>/dev/null || true)
fi

if [ -z "$BASE_REF" ]; then
  for candidate in origin/main main origin/master master; do
    if git rev-parse --verify --quiet "$candidate" >/dev/null 2>&1; then
      BASE_REF=$candidate
      break
    fi
  done
fi

# ---------------------------------------------------------------------------
# 1. Spike & Working Spec Hygiene
# ---------------------------------------------------------------------------
case "$BRANCH_NAME" in
  spike/*)
    log_fail "[spike] Branch '$BRANCH_NAME' is a throwaway spike branch and must never be merged into main."
    ;;
esac

spec_found=0
spec_errors=0
for spec_file in specs/*-spec.md; do
  [ -f "$spec_file" ] || continue
  spec_base=$(basename "$spec_file")
  case "$spec_base" in
    sample-*) continue ;;
  esac
  spec_found=1
  counts=$(awk '
    function count_boxes(line) {
      if (line ~ /^[[:space:]]*-[[:space:]]+\[[xX]\]/) checked++
      else if (line ~ /^[[:space:]]*-[[:space:]]+\[ \]/) unchecked++
    }
    /^## 4\. Streaks/ {
      in_section = 1
      saw_section = 1
      next
    }
    in_section && /^## / {
      in_section = 0
    }
    {
      if (in_section) count_boxes($0)
      if ($0 ~ /^[[:space:]]*-[[:space:]]+\[[xX]\]/) all_checked++
      else if ($0 ~ /^[[:space:]]*-[[:space:]]+\[ \]/) all_unchecked++
    }
    END {
      if (saw_section) {
        printf "%d %d\n", checked + 0, unchecked + 0
      } else {
        printf "%d %d\n", all_checked + 0, all_unchecked + 0
      }
    }
  ' "$spec_file")
  set -- $counts
  s_checked=$1
  s_unchecked=$2
  if [ "$s_checked" -gt 0 ] && [ "$s_unchecked" -eq 0 ]; then
    log_fail "[spec] Working spec '$spec_file' has all $s_checked streaks checked off — delete it before merging (or graduate lasting trade-offs to decisions/)."
    spec_errors=1
  fi
done
if [ "$spec_found" -eq 1 ] && [ "$spec_errors" -eq 0 ]; then
  log_ok "[spec] Active working specs are properly in progress."
fi

# ---------------------------------------------------------------------------
# 2. LEARNINGS.md Anti-Rot Check
# ---------------------------------------------------------------------------
if [ -f "LEARNINGS.md" ]; then
  LEARN_OUT="$TMP_DIR/learnings-check.out"
  awk '
    function strip_comments(line,    out, start_idx, end_idx, rest) {
      out = ""
      rest = line
      while (length(rest) > 0) {
        if (in_comment) {
          end_idx = index(rest, "-->")
          if (end_idx == 0) {
            rest = ""
          } else {
            in_comment = 0
            rest = substr(rest, end_idx + 3)
          }
        } else {
          start_idx = index(rest, "<!--")
          if (start_idx == 0) {
            out = out rest
            rest = ""
          } else {
            out = out substr(rest, 1, start_idx - 1)
            in_comment = 1
            rest = substr(rest, start_idx + 4)
          }
        }
      }
      return out
    }
    function check_sha(line, lineno,    low, matched, n, i, tok) {
      low = tolower(line)
      if (match(low, /(^|[^0-9a-z_-])(commit|sha|rev)[[:space:]]+[`"'"'"']?[0-9a-f]{7,40}[`"'"'"']?([^0-9a-z_-]|$)/)) {
        matched = substr(low, RSTART, RLENGTH)
        gsub(/^[^0-9a-z]+|[^0-9a-z]+$/, "", matched)
        print "SHA:" lineno ":" matched
        return
      }
      n = split(low, parts, /[^0-9a-z_#-]+/)
      for (i = 1; i <= n; i++) {
        tok = parts[i]
        if (tok == "") continue
        if (substr(tok, 1, 1) == "#") continue
        if (index(tok, "-") > 0 || index(tok, "_") > 0) continue
        if (tok ~ /^[0-9a-f]{40}$/) {
          print "SHA:" lineno ":" tok
          return
        }
        if (tok ~ /^[0-9a-f]{7,39}$/ && tok ~ /[0-9]/ && tok ~ /[a-f]/) {
          print "SHA:" lineno ":" tok
          return
        }
      }
    }
    /^## Active Learnings[[:space:]]*$/ {
      in_active = 1
      next
    }
    in_active && /^## / {
      in_active = 0
    }
    in_active {
      clean = strip_comments($0)
      if (clean ~ /^[[:space:]]*$/) next
      body = clean
      if (clean ~ /^-[[:space:]]+/) {
        count++
        if (match(clean, /^-[[:space:]]+\*\*\[[^]]+\]\*\*[[:space:]]+\(`[^`]+`\)/)) {
          prefix = substr(clean, RSTART, RLENGTH)
          body = substr(clean, RSTART + RLENGTH)
          if (match(prefix, /\(`[^`]+`\)/)) {
            anchor = substr(prefix, RSTART + 2, RLENGTH - 4)
            print "ANCHOR:" NR ":" anchor
          }
        }
      }
      check_sha(body, NR)
    }
    END {
      print "COUNT:" (count + 0)
    }
  ' LEARNINGS.md > "$LEARN_OUT"

  learn_count=0
  learn_errors=0
  while IFS= read -r line; do
    case "$line" in
      COUNT:*)
        learn_count=${line#COUNT:}
        ;;
      ANCHOR:*)
        rest=${line#ANCHOR:}
        lineno=${rest%%:*}
        anchor=${rest#*:}
        case "$anchor" in
          */)
            if [ ! -d "$anchor" ]; then
              log_fail "[learnings] Dead directory anchor '$anchor' at LEARNINGS.md:$lineno."
              learn_errors=1
            fi
            ;;
          *)
            if [ ! -e "$anchor" ]; then
              log_fail "[learnings] Dead path anchor '$anchor' at LEARNINGS.md:$lineno."
              learn_errors=1
            fi
            ;;
        esac
        ;;
      SHA:*)
        rest=${line#SHA:}
        lineno=${rest%%:*}
        token=${rest#*:}
        log_fail "[learnings] Raw commit SHA '$token' detected at LEARNINGS.md:$lineno — rely on git blame / Promoted-Learning: footers instead."
        learn_errors=1
        ;;
    esac
  done < "$LEARN_OUT"

  if [ "$learn_count" -gt "$MAX_LEARNINGS" ]; then
    log_fail "[learnings] Active entry count ($learn_count) exceeds cap ($MAX_LEARNINGS) — graduate or prune entries in LEARNINGS.md."
    learn_errors=1
  fi

  if [ "$learn_errors" -eq 0 ]; then
    log_ok "[learnings] LEARNINGS.md passed ($learn_count/$MAX_LEARNINGS active entries, valid anchors, no raw SHAs)."
  fi
fi

# ---------------------------------------------------------------------------
# Branch-diff checks (skipped directly on main/master or without valid base)
# ---------------------------------------------------------------------------
RUN_BRANCH_CHECKS=1
if [ "$BRANCH_NAME" = "main" ] || [ "$BRANCH_NAME" = "master" ]; then
  log_info "Running directly on '$BRANCH_NAME' — skipping branch-only governance and TDD commit checks."
  RUN_BRANCH_CHECKS=0
elif [ -z "$BASE_REF" ] || ! git rev-parse --verify --quiet "$BASE_REF" >/dev/null 2>&1; then
  log_info "No base ref found — skipping branch-only governance and TDD commit checks."
  RUN_BRANCH_CHECKS=0
fi

COMMITS_FILE="$TMP_DIR/commits.tsv"
DIFF_FILES="$TMP_DIR/diff-files.txt"
HAS_COMMITS=0
TAB=$(printf '\t')

if [ "$RUN_BRANCH_CHECKS" -eq 1 ]; then
  git log --reverse --format="%H${TAB}%s" "$BASE_REF..HEAD" > "$COMMITS_FILE"
  if [ -s "$COMMITS_FILE" ]; then
    HAS_COMMITS=1
    git diff --name-only --no-renames "$BASE_REF...HEAD" > "$DIFF_FILES"
  else
    log_info "No commits in $BASE_REF..HEAD — skipping branch-only governance and TDD commit checks."
    RUN_BRANCH_CHECKS=0
  fi
fi

# ---------------------------------------------------------------------------
# 3. Governance Tamper Protection
# ---------------------------------------------------------------------------
if [ "$RUN_BRANCH_CHECKS" -eq 1 ] && [ "$HAS_COMMITS" -eq 1 ]; then
  gov_touched=0
  while IFS= read -r changed_file; do
    [ -n "$changed_file" ] || continue
    if is_protected_file "$changed_file"; then
      gov_touched=1
      if [ "$ALLOW_GOVERNANCE" = "1" ]; then
        log_warn "[governance] Protected file modified (allowed via --allow-governance): $changed_file"
      else
        log_fail "[governance] Protected file modified without --allow-governance: $changed_file"
      fi
    fi
  done < "$DIFF_FILES"
  if [ "$gov_touched" -eq 0 ]; then
    log_ok "[governance] No protected governance files modified."
  fi
fi

# ---------------------------------------------------------------------------
# 4. TDD Commit Discipline
# ---------------------------------------------------------------------------
if [ "$RUN_BRANCH_CHECKS" -eq 1 ] && [ "$HAS_COMMITS" -eq 1 ]; then
  if [ "$SKIP_TDD" = "1" ]; then
    log_info "[tdd] Skipped via --skip-tdd."
  else
    # Check docs/* branch exemption (only when ALL changed files are markdown and no GREEN commits exist)
    skip_for_docs=0
    case "$BRANCH_NAME" in
      docs/*)
        all_md=1
        while IFS= read -r changed_file; do
          [ -n "$changed_file" ] || continue
          if ! printf '%s\n' "$changed_file" | grep -Eq -- '\.md$'; then
            all_md=0
            break
          fi
        done < "$DIFF_FILES"

        has_green_on_docs=0
        while IFS="$TAB" read -r _sha _subj; do
          if printf '%s\n' "$_subj" | grep -Eq -- '^(feat|fix)\(green\):[[:space:]]+'; then
            has_green_on_docs=1
            break
          fi
        done < "$COMMITS_FILE"

        if [ "$all_md" -eq 1 ] && [ "$has_green_on_docs" -eq 0 ]; then
          skip_for_docs=1
          log_info "[tdd] docs/* branch modifies only markdown files — TDD commit check exempted."
        fi
        ;;
    esac

    if [ "$skip_for_docs" -eq 0 ]; then
      seen_red=0
      tdd_failed=0
      red_files="$TMP_DIR/red-files.txt"
      : > "$red_files"

      while IFS="$TAB" read -r sha subject; do
        [ -n "$sha" ] || continue
        if printf '%s\n' "$subject" | grep -Eq -- '^test\(red\):[[:space:]]+'; then
          seen_red=1
          commit_files="$TMP_DIR/commit-files.txt"
          git diff-tree --no-commit-id --name-only --no-renames -r --root "$sha" > "$commit_files"
          while IFS= read -r cfile; do
            [ -n "$cfile" ] || continue
            printf '%s\n' "$cfile" >> "$red_files"
            if [ "$TEST_REGEX" != "off" ]; then
              if ! printf '%s\n' "$cfile" | grep -Eq -- "$TEST_REGEX"; then
                log_fail "[tdd] RED commit $(printf '%.7s' "$sha") ('$subject') modified non-test file: $cfile"
                tdd_failed=1
              fi
            fi
          done < "$commit_files"
        elif printf '%s\n' "$subject" | grep -Eq -- '^(feat|fix)\(green\):[[:space:]]+'; then
          if [ "$seen_red" -eq 0 ]; then
            log_fail "[tdd] GREEN commit $(printf '%.7s' "$sha") ('$subject') appears before any test(red): commit."
            tdd_failed=1
          fi
          commit_files="$TMP_DIR/commit-files.txt"
          git diff-tree --no-commit-id --name-only --no-renames -r --root "$sha" > "$commit_files"
          while IFS= read -r cfile; do
            [ -n "$cfile" ] || continue
            if [ -s "$red_files" ] && grep -Fxq -- "$cfile" "$red_files"; then
              log_warn "[tdd] GREEN commit $(printf '%.7s' "$sha") modified test file from test(red): ($cfile) — Gatekeeper: verify assertions were not weakened."
            fi
          done < "$commit_files"
        fi
      done < "$COMMITS_FILE"

      if [ "$seen_red" -eq 0 ]; then
        log_fail "[tdd] No 'test(red): <summary>' commit found in $BASE_REF..HEAD."
        tdd_failed=1
      fi

      if [ "$tdd_failed" -eq 0 ]; then
        log_ok "[tdd] TDD commit order and RED test isolation verified."
      fi
    fi
  fi
fi

# ---------------------------------------------------------------------------
# Summary
# ---------------------------------------------------------------------------
if [ "$FAIL_COUNT" -eq 0 ]; then
  printf '\nResult: PASS (%d failure(s), %d warning(s))\n' "$FAIL_COUNT" "$WARN_COUNT"
  exit 0
else
  printf '\nResult: FAIL (%d failure(s), %d warning(s))\n' "$FAIL_COUNT" "$WARN_COUNT"
  exit 1
fi
