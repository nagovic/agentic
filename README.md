# Agentic Zero-Dependency Setup

A pure-markdown, zero-dependency agentic workflow that you can drop into **any project** (new or existing) across any programming language. 

It provides the structured discipline of GitHub Spec Kit (Specification-Driven Development) combined with strict **TDD (Red-Green-Refactor)** and an **AI Interview / Challenger** mode, without needing `uv`, Python, or any CLI tools.

---

## Drop-in Installation

To add this workflow to any project, simply copy this folder's contents into the root of your project:

```bash
# Example: Copying into your new or existing project
cp -r /path/to/agentic/* /path/to/your-project/
cp -r /path/to/agentic/.* /path/to/your-project/ 2>/dev/null || true
```

That's it. No package managers, no global CLI tools, no build steps.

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
