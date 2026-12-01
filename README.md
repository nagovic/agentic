# Agentic Zero-Dependency Setup

A pure-markdown, zero-dependency, **stack-agnostic agentic workflow scaffold** that you can drop into **any project** (new or existing) and calibrate to your toolchain. 

It enforces **Specification-Driven Development (SDD)** combined with **Dual TDD (Test-Driven Development & Trunk-Driven Development via short-lived branches)** and an **AI Interview / Challenger** mode.

---

## Drop-in Installation

Copy the workflow files into the root of your project (excluding `.git` and this repository's `README.md`):

```bash
# Example: Copying workflow files into a new or existing project
cp -r /path/to/agentic/CORE_RULES.md \
      /path/to/agentic/CLAUDE.md \
      /path/to/agentic/workflow.json \
      /path/to/agentic/.antigravity \
      /path/to/agentic/.github \
      /path/to/agentic/templates \
      /path/to/agentic/specs \
      /path/to/your-project/
```

No package managers, no global CLI tools, and no build steps—just calibrate the scaffold to your project below.

---

## Project Calibration (Required After Copy)

This repository is an **intentionally agnostic workflow skeleton**. While it requires zero dependencies to install, you must tailor it to fit your specific stack before running your first feature:

1. **Define Your Toolchain (`CORE_RULES.md`):** Fill in the **Project Toolchain & Calibration** section in `CORE_RULES.md` (the single source of truth for all agents) with your exact test runner, linter/formatter, type-checker, and build commands so the agent knows how to verify the 🔴 **RED**, 🟢 **GREEN**, 🔵 **REFACTOR**, and **Reviewer Gate** phases.
2. **Customize the Rubric (`templates/REVIEW_CHECKLIST.md`):** Add your project's architectural boundaries, naming conventions, and stack-specific anti-patterns to Section 6 of the Reviewer Gate.
3. **Protect Existing Configs:** If copying into an existing project, merge (don't overwrite) your existing `.gitignore`, `CLAUDE.md`, or `.github/copilot-instructions.md`.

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
3. Agent writes `specs/auth-spec.md` with acceptance criteria, optional metrics, and vertical STREAKS:
   - [ ] Streak 1: Reject registration with invalid email format (400)
   - [ ] Streak 2: Hash password and store valid user
   - [ ] Streak 3: Login endpoint returning signed token
   │
   ▼
4. For EACH Streak, the agent runs TDD:
   - 🔴 RED: Writes automated test and verifies it fails.
   - 🟢 GREEN: Writes minimal code to pass the test.
   - 🔵 REFACTOR: Cleans up code while keeping tests green.
   │
   ▼
5. REVIEWER GATE:
   - Evaluates code against `templates/REVIEW_CHECKLIST.md` (smells, metrics, regression).
   - If changes requested: loops back to TDD cycle.
   - If approved: checks off the streak in `specs/auth-spec.md`.
```

---

## Repository Files Overview

- **`CORE_RULES.md`**: The central operational constitution for the agents (4-Phase pipeline).
- **`CLAUDE.md`**: Claude Code entry point.
- **`.github/copilot-instructions.md`**: GitHub Copilot entry point.
- **`.antigravity/rules/workflow.md`**: Antigravity entry point rule.
- **`.antigravity/skills/`**: Optional Antigravity skills (`spec-interviewer` and `streak-gatekeeper`).
- **`templates/STORY_TEMPLATE.md`**: Format for storing specs, challenged assumptions, and streaks.
- **`templates/REVIEW_CHECKLIST.md`**: Quality rubric for the gatekeeper before approving a streak.
- **`specs/`**: Where your feature specifications, streaks, and sample specs live.
