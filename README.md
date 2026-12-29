# Agentic Zero-Dependency Setup

A zero-dependency, **stack-agnostic agentic workflow scaffold** (markdown instructions plus optional POSIX mechanical guardrails) that you can drop into **any project** (new or existing) and calibrate to your toolchain. 

It enforces Specification-Driven Development combined with Test-Driven Development, short-lived branches, and an **AI Interview / Challenger** mode—backed by optional zero-dependency POSIX mechanical guardrails.

---

## Drop-in Installation

Copy the workflow files into the root of your project (excluding `.git`, `tests/`, and this repository's `README.md`):

```bash
# Example: Copying workflow files into a new or existing project
cp -r /path/to/agentic/CORE_RULES.md \
      /path/to/agentic/LEARNINGS.md \
      /path/to/agentic/CLAUDE.md \
      /path/to/agentic/workflow.json \
      /path/to/agentic/scripts \
      /path/to/agentic/.githooks \
      /path/to/agentic/.antigravity \
      /path/to/agentic/.github \
      /path/to/agentic/templates \
      /path/to/agentic/specs \
      /path/to/agentic/decisions \
      /path/to/your-project/
```

No package managers, no global CLI tools, and no build steps—just calibrate the scaffold to your project below.

---

## Project Calibration (Required After Copy)

This repository is an **intentionally agnostic workflow skeleton**. While it requires zero dependencies to install, you must tailor it to fit your specific stack before running your first feature:

1. **Define Your Toolchain (`CORE_RULES.md`):** Fill in the **Project Toolchain & Calibration** section in `CORE_RULES.md` (the single source of truth for all agents) with your exact test runner, linter/formatter, type-checker, and build commands so the agent knows how to verify the 🔴 **RED**, 🟢 **GREEN**, 🔵 **REFACTOR**, and **Reviewer Gate** phases.
2. **Customize the Rubric (`templates/REVIEW_CHECKLIST.md`):** Add repeatable Phase 4 Gatekeeper checks for stack-specific anti-patterns to Section 6 (and put proactive upfront boundaries in `CORE_RULES.md`'s *Project Invariants*).
3. **Enable Mechanical Guardrails (Optional, Recommended):**
   - **Local pre-push hook:** `git config core.hooksPath .githooks` (runs `sh scripts/verify-streak.sh` before every push).
   - **GitHub Actions CI:** `mkdir -p .github/workflows && cp templates/ci-streak-guard.yml .github/workflows/streak-guard.yml` (enforces guardrails on PRs; apply label `governance-approved` to permit edits to protected rule files).
   - If your test paths use a non-standard layout, set `STREAK_TEST_PATH_REGEX` (or pass `--test-regex`).
4. **Protect Existing Configs & Learnings:** If copying into an existing project (or upgrading the scaffold), merge—don't overwrite—your existing `.gitignore`, `CLAUDE.md`, `.github/copilot-instructions.md`, or accumulated `LEARNINGS.md`.

> **Note on Trivial Changes:** This workflow is purposefully heavy and does not include a "fast-track" bypass for typos, formatting tweaks, or one-line edits. If a change is too small to warrant a spec and a failing test, **do it manually in your editor**—reserve the agent for real engineering work.

---

## How It Works in Your AI Tools

Once dropped into a repository, your AI assistants will automatically read their respective instruction files:

| AI Agent | Configuration File Read |
| :--- | :--- |
| **Google Antigravity** | `.antigravity/rules/workflow.md` & `CORE_RULES.md` |
| **Claude Code** | `CLAUDE.md` & `CORE_RULES.md` |
| **GitHub Copilot** | `.github/copilot-instructions.md` & `CORE_RULES.md` |

---

## The Workflow in Action

Whenever you interact with the agent, the flow runs as follows:

```
1. You say: "I want to add user authentication"
   │
   ▼
2. Agent enters INTERVIEW MODE:
   - "How will sessions be stored (JWT vs Redis session)?"
   - "What is the token expiration and renewal policy?"
   - "Are specific performance metrics required (e.g. hash computation latency, throughput)?" (Optional)
   - "What is explicitly out of scope (e.g., OAuth/SSO)?"
   │
   ▼
3. Agent writes a temporary working spec `specs/auth-spec.md` (initial guess + revisable vertical STREAKS):
   - [ ] Streak 1: Reject registration with invalid email format (400)
   - [ ] Streak 2: Hash password and store valid user
   - [ ] Streak 3: Login endpoint returning signed token
   │
   ▼
4. For EACH Streak (on a short-lived branch), the agent runs TDD with verifiable micro-commits:
   - 🔴 RED: Writes automated test, verifies it fails, commits `test(red): ...`.
   - 🟢 GREEN: Writes minimal code to pass the test, commits `feat(green): ...`.
   - 🔵 REFACTOR: Cleans up code while keeping tests green, commits `refactor: ...` (if needed).
   - 🧭 PRE-REVIEW DISTILL & PRUNE: If friction occurred (`[CHANGES_REQUESTED]`, spike, or trap), distills reusable lessons per `LEARNINGS.md`'s Promotion Hierarchy; regardless of friction, prunes obsoleted `LEARNINGS.md` entries. (On final streak: retires working spec and adds any warranted `decisions/` ADR.)
   │
   ▼
5. REVIEWER GATE & INTEGRATION:
   - Runs `sh scripts/verify-streak.sh` (TDD order, RED test isolation, `LEARNINGS.md` anti-rot, spike/spec hygiene, governance protection).
   - Audits `git log` / `test(red)` commit, code hygiene, and learning/pruning edits against `templates/REVIEW_CHECKLIST.md`.
   - If changes requested: loops back to TDD cycle.
   - If approved: squash-merges streak into `main` (with optional `Review-Fixes:` / `Promoted-Learning:` footers) and re-evaluates remaining streaks.
```

---

## Repository Files Overview

- **`CORE_RULES.md`**: The central operational constitution for the agents (4-Phase pipeline).
- **`LEARNINGS.md`**: Curated, anti-rot repository memory for tactical gotchas, spike findings, and traps avoided across squash-merged streaks.
- **`CLAUDE.md`**: Claude Code entry point.
- **`.github/copilot-instructions.md`**: GitHub Copilot entry point.
- **`.antigravity/rules/workflow.md`**: Antigravity entry point rule.
- **`.antigravity/skills/`**: Modular Antigravity skills (`spec-interviewer` craft playbook and `streak-gatekeeper`).
- **`scripts/verify-streak.sh`**: Zero-dependency POSIX guardrail verifier (TDD order, RED test isolation, `LEARNINGS.md` anti-rot/cap/no-SHA, `spike/*` block, spec graduation hygiene, and governance tamper protection).
- **`.githooks/pre-push`**: Opt-in Git pre-push hook that executes `scripts/verify-streak.sh`.
- **`templates/ci-streak-guard.yml`**: Copyable GitHub Actions PR workflow template for enforcing `scripts/verify-streak.sh` in CI.
- **`templates/STORY_TEMPLATE.md`**: Format for temporary working specs, challenged assumptions, and revisable streaks.
- **`templates/DECISION_RECORD.md`**: Lightweight ADR template for capturing lasting architectural trade-offs and non-goals.
- **`templates/REVIEW_CHECKLIST.md`**: Quality rubric for the gatekeeper before approving a streak.
- **`specs/`**: Temporary working specs (initial guesses) retired once graduated into tests, code, and decision records.
- **`decisions/`**: Lasting Decision Records (`YYYY-MM-DD-<topic>.md`) written when meaningful trade-offs or non-obvious scope cuts were made.
- **`tests/verify-streak.test.sh`**: Self-contained POSIX test suite for the verifier script in this repo *(exclude `tests/` when copying into target projects)*.
