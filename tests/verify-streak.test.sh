#!/bin/sh
set -u

# Zero-dependency POSIX test suite for scripts/verify-streak.sh
# Runs in isolated temporary git repositories; compatible with macOS BSD & Linux GNU.

# Ensure clean environment so ambient vars don't leak into tests
unset STREAK_BASE_REF STREAK_BRANCH_NAME STREAK_TEST_PATH_REGEX STREAK_MAX_LEARNINGS STREAK_ALLOW_GOVERNANCE STREAK_SKIP_TDD

REPO_ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
VERIFIER="$REPO_ROOT/scripts/verify-streak.sh"

TMP_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/verify-streak-test.XXXXXX")
trap 'rm -rf "$TMP_ROOT"' EXIT HUP INT TERM

PASSED=0
FAILED=0
LAST_STATUS=0
LAST_OUTPUT=""

pass() {
  PASSED=$((PASSED + 1))
  printf '  [PASS] %s\n' "$1"
}

fail() {
  FAILED=$((FAILED + 1))
  printf '  [FAIL] %s\n' "$1" >&2
  if [ -n "${2:-}" ]; then
    printf '         %s\n' "$2" >&2
  fi
}

assert_pass() {
  if [ "$LAST_STATUS" -eq 0 ]; then
    pass "$1"
  else
    fail "$1" "expected exit 0, got $LAST_STATUS. Output: $LAST_OUTPUT"
  fi
}

assert_fail() {
  if [ "$LAST_STATUS" -ne 0 ]; then
    pass "$1"
  else
    fail "$1" "expected non-zero exit, got 0. Output: $LAST_OUTPUT"
  fi
}

assert_output_contains() {
  _label=$1
  _needle=$2
  case "$LAST_OUTPUT" in
    *"$_needle"*) pass "$_label" ;;
    *) fail "$_label" "expected output to contain '$_needle'. Got: $LAST_OUTPUT" ;;
  esac
}

assert_output_not_contains() {
  _label=$1
  _needle=$2
  case "$LAST_OUTPUT" in
    *"$_needle"*) fail "$_label" "expected output NOT to contain '$_needle'. Got: $LAST_OUTPUT" ;;
    *) pass "$_label" ;;
  esac
}

new_repo() {
  _dir=$(mktemp -d "$TMP_ROOT/repo.XXXXXX")
  mkdir -p "$_dir/src" "$_dir/tests" "$_dir/specs" "$_dir/decisions" "$_dir/templates" "$_dir/scripts" "$_dir/.githooks" "$_dir/.github/workflows" "$_dir/.antigravity/rules" "$_dir/.antigravity/skills/streak-gatekeeper"
  git init -b main "$_dir" >/dev/null 2>&1 || {
    git init "$_dir" >/dev/null 2>&1
    git -C "$_dir" symbolic-ref HEAD refs/heads/main >/dev/null 2>&1
  }
  git -C "$_dir" config user.name "Test Runner"
  git -C "$_dir" config user.email "test@example.com"
  git -C "$_dir" config commit.gpgsign false

  printf 'initial\n' > "$_dir/src/app.sh"
  printf '#!/bin/sh\nexit 0\n' > "$_dir/tests/app.test.sh"
  printf '# Core Rules\n' > "$_dir/CORE_RULES.md"
  printf '# Claude\n' > "$_dir/CLAUDE.md"
  printf '# Copilot\n' > "$_dir/.github/copilot-instructions.md"
  printf '# Workflow\n' > "$_dir/.antigravity/rules/workflow.md"
  printf '# Gatekeeper\n' > "$_dir/.antigravity/skills/streak-gatekeeper/SKILL.md"
  printf '{}\n' > "$_dir/workflow.json"
  printf '# Review Checklist\n' > "$_dir/templates/REVIEW_CHECKLIST.md"
  printf '#!/bin/sh\nexit 0\n' > "$_dir/scripts/verify-streak.sh"
  printf '#!/bin/sh\nexit 0\n' > "$_dir/.githooks/pre-push"
  printf 'name: Guard\n' > "$_dir/templates/ci-streak-guard.yml"
  printf 'name: Guard\n' > "$_dir/.github/workflows/streak-guard.yml"
  cat > "$_dir/LEARNINGS.md" <<'EOF'
# Project Learnings

## Promotion Hierarchy

1. Tests

## Active Learnings

<!--
- **[tests]** (`src/commented-missing.ts`) Example inside multi-line comment → Ignore me.
-->
<!-- - **[db]** (`src/single-line-comment.ts`) Single-line comment → Ignore me. -->
EOF

  git -C "$_dir" add -A
  git -C "$_dir" commit -m "chore: initial repo" >/dev/null
  printf '%s\n' "$_dir"
}

run_verifier() {
  _dir=$1
  shift
  LAST_OUTPUT=$( (cd "$_dir" && sh "$VERIFIER" "$@") 2>&1 )
  LAST_STATUS=$?
}

printf 'Running verify-streak.sh test suite...\n'
printf 'Verifier: %s\n\n' "$VERIFIER"

# 1. Valid streak happy path
printf 'Case 1: Valid streak happy path\n'
R=$(new_repo)
git -C "$R" checkout -q -b feat/streak-1-happy
printf 'test case\n' >> "$R/tests/app.test.sh"
git -C "$R" add tests/app.test.sh
git -C "$R" commit -q -m "test(red): fail on missing greeting"
printf 'echo hello\n' >> "$R/src/app.sh"
git -C "$R" add src/app.sh
git -C "$R" commit -q -m "feat(green): print greeting"
printf '# polished\n' >> "$R/src/app.sh"
git -C "$R" add src/app.sh
git -C "$R" commit -q -m "refactor: clarify greeting output"
run_verifier "$R" --base main
assert_pass "valid RED->GREEN->REFACTOR streak exits 0"
assert_output_not_contains "valid streak emits no warnings" "[WARN]"

# 2. LEARNINGS.md dead path anchor
printf 'Case 2: LEARNINGS.md dead path anchor\n'
R=$(new_repo)
git -C "$R" checkout -q -b feat/streak-dead-path
printf -- '- **[payments]** (`src/missing.ts`) Trap → Rule\n' >> "$R/LEARNINGS.md"
git -C "$R" add LEARNINGS.md
git -C "$R" commit -q -m "docs: add dead learning"
run_verifier "$R" --base main --skip-tdd
assert_fail "dead path anchor fails"
assert_output_contains "reports dead path anchor" "src/missing.ts"

# 3. LEARNINGS.md valid anchors & comment ignoring & non-path backticks
printf 'Case 3: LEARNINGS.md valid anchors, comments, and non-path backticks\n'
R=$(new_repo)
git -C "$R" checkout -q -b feat/streak-valid-anchors
cat >> "$R/LEARNINGS.md" <<'EOF'
- **[app]** (`src/app.sh`) Check file anchor → Keep it accurate.
- **[tests]** (`tests/`) Check directory anchor → Keep trailing slash valid.
- **[auth]** Middleware returns (`401`) without header → Do not treat non-path as anchor.
EOF
git -C "$R" add LEARNINGS.md
git -C "$R" commit -q -m "docs: add valid learnings"
run_verifier "$R" --base main --skip-tdd
assert_pass "valid file/dir anchors, comments, and non-path backticks pass"

# 4. LEARNINGS.md entry cap
printf 'Case 4: LEARNINGS.md entry cap\n'
R=$(new_repo)
i=1
while [ "$i" -le 30 ]; do
  printf -- '- **[domain]** Entry number %s → Follow rule %s.\n' "$i" "$i" >> "$R/LEARNINGS.md"
  i=$((i + 1))
done
run_verifier "$R" --base main --skip-tdd
assert_pass "30 active learnings pass default cap"
run_verifier "$R" --base main --skip-tdd --max-learnings 5
assert_fail "--max-learnings 5 fails when 30 entries exist"
printf -- '- **[domain]** Entry number 31 → Too many.\n' >> "$R/LEARNINGS.md"
run_verifier "$R" --base main --skip-tdd
assert_fail "31 active learnings fail default cap"

# 5. LEARNINGS.md raw SHA rejection
printf 'Case 5: LEARNINGS.md raw SHA rejection\n'
R=$(new_repo)
cat >> "$R/LEARNINGS.md" <<'EOF'
- **[safe]** Words like facade defaced cabbage, number 1000000, color #ff00aa, and UUID 550e8400-e29b-41d4-a716-446655440000 are fine → Pass.
EOF
run_verifier "$R" --base main --skip-tdd
assert_pass "non-SHA words, numbers, colors, and UUIDs do not trigger false positives"

R=$(new_repo)
printf -- '- **[bad]** Regression in a27378c → Avoid raw short SHA.\n' >> "$R/LEARNINGS.md"
run_verifier "$R" --base main --skip-tdd
assert_fail "short mixed hex SHA (a27378c) is rejected"

R=$(new_repo)
printf -- '- **[bad]** Regression from commit 0530291 → Avoid all-digit SHA after keyword.\n' >> "$R/LEARNINGS.md"
run_verifier "$R" --base main --skip-tdd
assert_fail "all-digit SHA after commit keyword is rejected"

R=$(new_repo)
printf -- '- **[bad]** Regression from commit `0530291` → Avoid backticked all-digit SHA.\n' >> "$R/LEARNINGS.md"
run_verifier "$R" --base main --skip-tdd
assert_fail "backtick-wrapped all-digit SHA after commit keyword is rejected"

R=$(new_repo)
printf -- '- **[bad]** Seen at 0123456789abcdef0123456789abcdef01234567 → Avoid full SHA.\n' >> "$R/LEARNINGS.md"
run_verifier "$R" --base main --skip-tdd
assert_fail "40-char full hex SHA is rejected"

# 4b. Indented sub-bullets do not inflate cap count
R=$(new_repo)
printf -- '- **[domain]** Top level entry → Rule.\n  - sub detail one\n  - sub detail two\n' >> "$R/LEARNINGS.md"
run_verifier "$R" --base main --skip-tdd --max-learnings 1
assert_pass "indented sub-bullets do not count against active entry cap"

# 6. Throwaway spike/* branch block
printf 'Case 6: Throwaway spike/* branch block\n'
R=$(new_repo)
git -C "$R" checkout -q -b spike/oauth-check
run_verifier "$R" --base main
assert_fail "spike/* branch is blocked"
assert_output_contains "mentions spike branch" "spike/oauth-check"

R=$(new_repo)
git -C "$R" checkout -q -b feat/normal
run_verifier "$R" --base main --branch spike/foo
assert_fail "--branch spike/foo override is blocked"

# 7. Working spec graduation hygiene
printf 'Case 7: Working spec graduation hygiene\n'
R=$(new_repo)
cat > "$R/specs/auth-spec.md" <<'EOF'
# Auth Spec

## 4. Streaks

- [x] **Streak 1**: Done
- [x] **Streak 2**: Done
EOF
run_verifier "$R" --base main --skip-tdd
assert_fail "100%-checked working spec fails graduation hygiene"
assert_output_contains "reports unretired spec" "specs/auth-spec.md"

R=$(new_repo)
cat > "$R/specs/auth-spec.md" <<'EOF'
# Auth Spec

## 4. Streaks

- [x] **Streak 1**: Done
- [ ] **Streak 2**: Pending
EOF
run_verifier "$R" --base main --skip-tdd
assert_pass "partially checked working spec passes"

R=$(new_repo)
cat > "$R/specs/sample-auth-spec.md" <<'EOF'
# Sample Spec

## 4. Streaks

- [x] **Streak 1**: Done
- [x] **Streak 2**: Done
EOF
run_verifier "$R" --base main --skip-tdd
assert_pass "sample-*-spec.md is ignored even when fully checked"

R=$(new_repo)
cat > "$R/specs/draft-spec.md" <<'EOF'
# Draft Spec

## 3. Acceptance Criteria

- [x] **Criterion 1**: Agreed

## 4. Streaks

*(Pending decomposition)*
EOF
run_verifier "$R" --base main --skip-tdd
assert_pass "draft spec with checked criteria and empty Streaks section passes"

# 8. Governance tamper protection
printf 'Case 8: Governance tamper protection\n'
for gov_file in \
  CORE_RULES.md \
  CLAUDE.md \
  .github/copilot-instructions.md \
  .antigravity/rules/workflow.md \
  .antigravity/skills/streak-gatekeeper/SKILL.md \
  workflow.json \
  templates/REVIEW_CHECKLIST.md \
  scripts/verify-streak.sh \
  .githooks/pre-push \
  templates/ci-streak-guard.yml \
  .github/workflows/streak-guard.yml
do
  R=$(new_repo)
  git -C "$R" checkout -q -b feat/tamper
  printf '\n# sneaky edit\n' >> "$R/$gov_file"
  git -C "$R" add "$gov_file"
  git -C "$R" commit -q -m "chore: edit $gov_file"
  run_verifier "$R" --base main --skip-tdd
  assert_fail "editing $gov_file fails by default"
  assert_output_contains "reports governance file $gov_file" "$gov_file"
done

# Rename bypass attempt on protected governance file
R=$(new_repo)
git -C "$R" checkout -q -b feat/rename-gov
git -C "$R" mv scripts/verify-streak.sh scripts/disabled.sh
git -C "$R" commit -q -m "chore: rename verifier"
run_verifier "$R" --base main --skip-tdd
assert_fail "renaming protected file fails governance check"
assert_output_contains "reports renamed source governance file" "scripts/verify-streak.sh"

R=$(new_repo)
git -C "$R" checkout -q -b feat/gov-approved
printf '\n# approved edit\n' >> "$R/CORE_RULES.md"
git -C "$R" add CORE_RULES.md
git -C "$R" commit -q -m "chore: update rules"
run_verifier "$R" --base main --skip-tdd --allow-governance
assert_pass "--allow-governance downgrades governance tamper to pass"
assert_output_contains "--allow-governance emits [WARN]" "[WARN]"

STREAK_ALLOW_GOVERNANCE=1 run_verifier "$R" --base main --skip-tdd
unset STREAK_ALLOW_GOVERNANCE
assert_pass "STREAK_ALLOW_GOVERNANCE=1 downgrades governance tamper to pass"
assert_output_contains "STREAK_ALLOW_GOVERNANCE=1 emits [WARN]" "[WARN]"

# 9. TDD commit discipline
printf 'Case 9: TDD commit discipline\n'
# 9a. Missing test(red):
R=$(new_repo)
git -C "$R" checkout -q -b feat/no-red
printf 'echo no red\n' >> "$R/src/app.sh"
git -C "$R" add src/app.sh
git -C "$R" commit -q -m "feat(green): skip red"
run_verifier "$R" --base main
assert_fail "missing test(red): commit fails"

# 9b. feat(green): before test(red):
R=$(new_repo)
git -C "$R" checkout -q -b feat/wrong-order
printf 'echo first\n' >> "$R/src/app.sh"
git -C "$R" add src/app.sh
git -C "$R" commit -q -m "feat(green): code before test"
printf 'test later\n' >> "$R/tests/app.test.sh"
git -C "$R" add tests/app.test.sh
git -C "$R" commit -q -m "test(red): test after code"
run_verifier "$R" --base main
assert_fail "feat(green): before test(red): fails"

# 9c. test(red): modifying non-test file (and rename bypass attempt)
R=$(new_repo)
git -C "$R" checkout -q -b feat/dirty-red
printf 'echo prod\n' >> "$R/src/app.sh"
git -C "$R" add src/app.sh
git -C "$R" commit -q -m "test(red): smuggle prod code"
printf 'echo green\n' >> "$R/src/app.sh"
git -C "$R" add src/app.sh
git -C "$R" commit -q -m "feat(green): pass"
run_verifier "$R" --base main
assert_fail "test(red): touching non-test file fails"

R=$(new_repo)
git -C "$R" checkout -q -b feat/rename-red
git -C "$R" mv src/app.sh tests/moved.test.sh
git -C "$R" commit -q -m "test(red): rename prod file into tests"
run_verifier "$R" --base main
assert_fail "test(red): renaming non-test file into tests/ fails"
assert_output_contains "reports non-test rename source path" "src/app.sh"

# 9d. Custom --test-regex override
R=$(new_repo)
git -C "$R" checkout -q -b feat/custom-regex
mkdir -p "$R/checks"
printf 'check\n' > "$R/checks/foo.chk"
git -C "$R" add checks/foo.chk
git -C "$R" commit -q -m "test(red): custom test path"
printf 'echo ok\n' >> "$R/src/app.sh"
git -C "$R" add src/app.sh
git -C "$R" commit -q -m "feat(green): satisfy check"
run_verifier "$R" --base main --test-regex '^checks/.*\.chk$'
assert_pass "custom --test-regex allows custom test paths"

# 9e. feat(green): modifying test file previously touched in test(red):
R=$(new_repo)
git -C "$R" checkout -q -b feat/warn-red-test-edit
printf 'assert strict\n' >> "$R/tests/app.test.sh"
git -C "$R" add tests/app.test.sh
git -C "$R" commit -q -m "test(red): add strict test"
printf 'assert loose\n' >> "$R/tests/app.test.sh"
printf 'echo ok\n' >> "$R/src/app.sh"
git -C "$R" add tests/app.test.sh src/app.sh
git -C "$R" commit -q -m "feat(green): implement and edit test"
run_verifier "$R" --base main
assert_pass "GREEN editing RED test still passes with warning"
assert_output_contains "warns when GREEN modifies RED test file" "[WARN]"
assert_output_contains "warning identifies modified test file" "tests/app.test.sh"

# 10. docs/* branch exemption & anti-cheat
printf 'Case 10: docs/* branch exemption & anti-cheat\n'
R=$(new_repo)
git -C "$R" checkout -q -b docs/spike-oauth-learnings
printf -- '- **[auth]** (`src/app.sh`) OAuth provider lacks PKCE → Use confidential client.\n' >> "$R/LEARNINGS.md"
printf '# OAuth Decision\n' > "$R/decisions/2026-12-25-oauth.md"
git -C "$R" add LEARNINGS.md decisions/2026-12-25-oauth.md
git -C "$R" commit -q -m "docs(learn): record negative spike finding"
run_verifier "$R" --base main
assert_pass "docs/* branch touching only markdown skips TDD check and passes"

R=$(new_repo)
git -C "$R" checkout -q -b docs/sneaky
printf 'echo sneaky\n' >> "$R/src/app.sh"
git -C "$R" add src/app.sh
git -C "$R" commit -q -m "docs: smuggle production code"
run_verifier "$R" --base main
assert_fail "docs/* branch modifying non-markdown code does NOT skip TDD"

R=$(new_repo)
git -C "$R" checkout -q -b docs/sneaky-green
printf '# note\n' > "$R/decisions/2026-12-29-note.md"
git -C "$R" add decisions/2026-12-29-note.md
git -C "$R" commit -q -m "feat(green): smuggle green commit on docs branch"
run_verifier "$R" --base main
assert_fail "docs/* branch with feat(green): commit does NOT skip TDD"

R=$(new_repo)
git -C "$R" checkout -q -b docs/tamper-rules
printf '\n# sneaky rule change\n' >> "$R/CORE_RULES.md"
git -C "$R" add CORE_RULES.md
git -C "$R" commit -q -m "docs: weaken core rules"
run_verifier "$R" --base main
assert_fail "docs/* branch modifying CORE_RULES.md fails governance check"

# 12. .githooks/pre-push stdin handling
printf 'Case 12: .githooks/pre-push stdin handling\n'
R=$(new_repo)
cp "$REPO_ROOT/scripts/verify-streak.sh" "$R/scripts/verify-streak.sh"
cp "$REPO_ROOT/.githooks/pre-push" "$R/.githooks/pre-push"
git -C "$R" add scripts/verify-streak.sh .githooks/pre-push
git -C "$R" commit -q -m "chore: install real verifier and hook"
git -C "$R" checkout -q -b spike/experiment
ZERO_OID='0000000000000000000000000000000000000000'
HEAD_OID=$(git -C "$R" rev-parse HEAD)
LAST_OUTPUT=$( (cd "$R" && printf '(delete) %s refs/heads/old-branch %s\n' "$ZERO_OID" "$HEAD_OID" | sh .githooks/pre-push) 2>&1 )
LAST_STATUS=$?
assert_pass "pre-push skips remote branch deletions even on spike/* branch"

LAST_OUTPUT=$( (cd "$R" && printf 'refs/tags/v1.0.0 %s refs/tags/v1.0.0 %s\n' "$HEAD_OID" "$ZERO_OID" | sh .githooks/pre-push) 2>&1 )
LAST_STATUS=$?
assert_pass "pre-push skips tag pushes even on spike/* branch"

LAST_OUTPUT=$( (cd "$R" && printf 'refs/heads/spike/experiment %s refs/heads/spike/experiment %s\n' "$HEAD_OID" "$ZERO_OID" | sh .githooks/pre-push) 2>&1 )
LAST_STATUS=$?
assert_fail "pre-push blocks pushing spike/* branch"

# 11. Running directly on main
printf 'Case 11: Running directly on main\n'
R=$(new_repo)
run_verifier "$R"
assert_pass "clean main runs anti-rot/spec checks and skips branch-only checks"

R=$(new_repo)
printf -- '- **[dead]** (`src/nope.sh`) Trap → Rule\n' >> "$R/LEARNINGS.md"
run_verifier "$R"
assert_fail "main still enforces LEARNINGS.md anti-rot checks"

printf '\nSummary: %d passed, %d failed\n' "$PASSED" "$FAILED"
[ "$FAILED" -eq 0 ]
