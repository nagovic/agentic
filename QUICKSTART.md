# How to Use This Agentic Setup in Any New Project

This directory contains a portable, **stack-agnostic agentic workflow scaffold**. You can copy it into any new or existing repository regardless of programming language, then calibrate it to match your project's toolchain and conventions.

---

## Project Structure

```text
agentic/
├── .antigravity/
│   ├── rules/
│   │   └── workflow.md           <-- Enforced rules for Google Antigravity
│   └── skills/                   <-- Modular skills (spec-interviewer, streak-gatekeeper)
├── .github/
│   └── copilot-instructions.md   <-- Enforced rules for GitHub Copilot Workspace & Chat
├── .githooks/
│   └── pre-push                  <-- Opt-in local Git hook (runs verify-streak.sh)
├── scripts/
│   └── verify-streak.sh          <-- Zero-dependency POSIX guardrail verifier
├── CLAUDE.md                     <-- Enforced rules for Claude Code / Anthropic
├── CORE_RULES.md                 <-- Single source of truth for the entire workflow
├── LEARNINGS.md                  <-- Curated agent memory for tactical gotchas & spike findings
├── workflow.json                 <-- Machine-readable workflow spec
├── specs/
│   ├── .gitkeep
│   └── sample-auth-spec.md       <-- Reference active working spec (retired on completion)
├── decisions/
│   └── .gitkeep                  <-- Lasting Decision Records (ADRs) for meaningful trade-offs
├── templates/
│   ├── STORY_TEMPLATE.md         <-- Template for temporary working spec & revisable streaks
│   ├── DECISION_RECORD.md        <-- Lightweight ADR template for lasting decisions
│   ├── REVIEW_CHECKLIST.md       <-- Gatekeeper checklist before squash-merging streaks
│   └── ci-streak-guard.yml       <-- Copyable GitHub Actions PR guardrail template
└── README.md
```

---

## How It Works in Practice

### 0. Calibrate to Your Project (One-Time Setup)
Because this scaffold is intentionally stack-agnostic, tailor it to your repository before running your first feature:
- Fill in your test runner, linter/formatter, type-checker, build commands, and proactive **Project Invariants** in [CORE_RULES.md](./CORE_RULES.md).
- Add repeatable Phase 4 Gatekeeper checks for stack-specific anti-patterns to Section 6 of [REVIEW_CHECKLIST.md](./templates/REVIEW_CHECKLIST.md).
- *(Optional, recommended)* Enable mechanical guardrails:
  - Local hook: `git config core.hooksPath .githooks`
  - GitHub Actions CI: `mkdir -p .github/workflows && cp templates/ci-streak-guard.yml .github/workflows/streak-guard.yml` (label PRs `governance-approved` when intentionally updating protected rule files).
  - Custom test paths: calibrate `STREAK_TEST_PATH_REGEX` if your repo does not match standard `tests/` / `*.test.*` / `*.spec.*` conventions.

**Optional — Bootstrap Mode (Agent-Assisted Calibration):** After copying the files, you can ask your agent to inspect your repo and draft the calibration for your review:
> *"Inspect this repository's stack, test setup, linter/type-checker, and conventions, then propose updates to `CORE_RULES.md` (Project Toolchain section) and `templates/REVIEW_CHECKLIST.md` to fit this project. Do not modify application code."*

### 1. Initiating a New Project or Feature
Whenever you start a non-trivial project, feature, or bug fix:
- Simply tell your AI agent:
  > *"I want to build [XYZ]. Run the agentic workflow on this."*
- The AI will immediately enter **Interrogation Mode**—scanning [LEARNINGS.md](./LEARNINGS.md) and `decisions/` (by filename first), then running Example Mapping, challenging assumptions, defining non-goals, or recommending a throwaway `spike/` branch (purely for learning) if blocked by a technical unknown—and draft an initial working spec in `specs/`.

> **Note on Trivial Changes:** This workflow intentionally has no "fast-track" bypass for typos, formatting tweaks, or one-line edits. Handle trivial edits manually in your editor—use the agent when the change warrants a spec, a failing test, and a review gate.

### 2. Slicing into a Revisable Streak Map
- Once initial acceptance criteria (`Given / When / Then`) are aligned, the AI sketches a revisable map of thin vertical **Streaks**. Only the active streak is locked; remaining streaks are re-evaluated after each merge.

### 3. The TDD Cycle for Each Streak (Micro-Commits & Pre-Review Learning)
On a short-lived streak branch:
- **RED**: The agent writes a failing test, verifies it fails, and commits `test(red): ...`.
- **GREEN**: The agent implements minimal code to pass the test and commits `feat(green): ...`.
- **REFACTOR**: The agent cleans up while keeping tests green and commits `refactor: ...` (if needed).
- **Pre-Review Distill & Prune**: If friction occurred (a `[CHANGES_REQUESTED]` loop, a throwaway `spike/`, or a non-obvious trap), distill reusable lessons on the branch following the Promotion Hierarchy in [LEARNINGS.md](./LEARNINGS.md). Regardless of friction, prune any `LEARNINGS.md` entries obsoleted by removed/refactored paths or new test/lint enforcement. (On the final streak, also retire the working spec in `specs/` and add any warranted `decisions/` record prior to review.)

### 4. Reviewer Gatekeeper & Integration
- Run `sh scripts/verify-streak.sh` first to verify TDD commit order, RED test isolation, `LEARNINGS.md` anti-rot, spike/spec hygiene, and governance protection.
- The gatekeeper then inspects `git log` / `test(red)`, code hygiene, and learning/pruning edits against [REVIEW_CHECKLIST.md](./templates/REVIEW_CHECKLIST.md) **before** issuing `[APPROVED]`, then squash-merges the streak into `main`.
- If a negative `spike/` branch cancels a feature before Streak 1 ever runs, preserve the lasting discovery in [LEARNINGS.md](./LEARNINGS.md) (or `decisions/`) via a tiny `docs/spike-<topic>-learnings` branch before deleting the spike branch.

---

## Portability
To add this scaffold to a project anywhere on your system (excluding `.git`, `tests/`, and this repository's `README.md`):
```bash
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
If copying into an existing project (or upgrading the scaffold), merge—don't overwrite—`CLAUDE.md`, `.github/copilot-instructions.md`, and any accumulated `LEARNINGS.md`. Antigravity, Claude Code, and Copilot will automatically detect their respective configuration files in the root—then complete **Step 0 (Calibrate)** before starting your first feature.
