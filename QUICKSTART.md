# How to Use This Agentic Setup in Any New Project

This directory contains a complete, portable agentic development workflow. You can copy it into any new repository or project regardless of the programming language or stack.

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

### 1. Initiating a New Project or Feature
Whenever you start a project or feature:
- Simply tell your AI agent:
  > *"I want to build [XYZ]. Run the agentic workflow on this."*
- The AI will immediately enter **Interrogation Mode** (challenging assumptions, probing edge cases, defining non-goals) instead of rushing into code.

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
To bootstrap a new project anywhere on your system:
```bash
cp -r /path/to/agentic /path/to/your-new-project/
```
Antigravity, Claude Code, and Copilot will automatically detect their respective configuration files in the root.
