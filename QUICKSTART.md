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
├── CLAUDE.md                     <-- Enforced rules for Claude Code / Anthropic
├── CORE_RULES.md                 <-- Single source of truth for the entire workflow
├── workflow.json                 <-- Machine-readable workflow spec
├── specs/
│   ├── .gitkeep
│   └── sample-auth-spec.md       <-- Reference specification and streak log
├── templates/
│   ├── STORY_TEMPLATE.md         <-- Template for interview, assumptions, streaks
│   └── REVIEW_CHECKLIST.md       <-- Gatekeeper checklist before completing streaks
└── README.md
```

---

## How It Works in Practice

### 0. Calibrate to Your Project (One-Time Setup)
Because this scaffold is intentionally stack-agnostic, tailor it to your repository before running your first feature:
- Fill in your test runner, linter/formatter, type-checker, and build commands in the **Project Toolchain & Calibration** section of [CORE_RULES.md](./CORE_RULES.md).
- Add stack-specific rules and architectural boundaries to Section 6 of [REVIEW_CHECKLIST.md](./templates/REVIEW_CHECKLIST.md).

**Optional — Bootstrap Mode (Agent-Assisted Calibration):** After copying the files, you can ask your agent to inspect your repo and draft the calibration for your review:
> *"Inspect this repository's stack, test setup, linter/type-checker, and conventions, then propose updates to `CORE_RULES.md` (Project Toolchain section) and `templates/REVIEW_CHECKLIST.md` to fit this project. Do not modify application code."*

### 1. Initiating a New Project or Feature
Whenever you start a non-trivial project, feature, or bug fix:
- Simply tell your AI agent:
  > *"I want to build [XYZ]. Run the agentic workflow on this."*
- The AI will immediately enter **Interrogation Mode** (challenging assumptions, probing edge cases, defining non-goals) instead of rushing into code.

> **Note on Trivial Changes:** This workflow intentionally has no "fast-track" bypass for typos, formatting tweaks, or one-line edits. Handle trivial edits manually in your editor—use the agent when the change warrants a spec, a failing test, and a review gate.

### 2. Slicing into Streaks
- Once requirements and acceptance criteria (Given/When/Then) are locked in, the AI decomposes the work into thin vertical **Streaks**.

### 3. The TDD Cycle for Each Streak
- **RED**: The agent creates and runs a failing test first.
- **GREEN**: The agent implements only the code needed to make that test pass.
- **REFACTOR**: The agent refactors for clean architecture while keeping tests green.

### 4. Reviewer Gatekeeper
- The agent reviews the code against [REVIEW_CHECKLIST.md](./templates/REVIEW_CHECKLIST.md) before moving to the next streak.

---

## Portability
To add this scaffold to a project anywhere on your system (without copying `.git` or overwriting your project's `README.md`):
```bash
cp -r /path/to/agentic/CORE_RULES.md \
      /path/to/agentic/CLAUDE.md \
      /path/to/agentic/workflow.json \
      /path/to/agentic/.antigravity \
      /path/to/agentic/.github \
      /path/to/agentic/templates \
      /path/to/agentic/specs \
      /path/to/your-project/
```
If copying into an existing project, merge `CLAUDE.md` and `.github/copilot-instructions.md` instead of overwriting them. Antigravity, Claude Code, and Copilot will automatically detect their respective configuration files in the root—then complete **Step 0 (Calibrate)** before starting your first feature.
