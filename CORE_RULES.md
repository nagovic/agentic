# PROJECT CONSTITUTION & AGENT DIRECTIVES

> **Zero Dependencies**: This repository contains pure markdown instructions and file conventions. It does not require `uv`, `python`, or external CLIs. It works out of the box with **Antigravity**, **Claude Code**, and **GitHub Copilot**.

---

## The 5-Stage Agentic Operating Pipeline

Whenever working on this project, the AI agent must strictly navigate through these sequential stages. **Never skip directly to code implementation.**

```
[Intent / Story] 
       │
       ▼
1. /specify & /clarify ──► (Interview & Challenge Assumptions)
       │
       ▼
2. /plan & /tasks      ──► (Decompose into Vertical Streaks in specs/)
       │
       ▼
3. 🔴 RED              ──► (Write & verify failing executable test)
       │
       ▼
4. 🟢 GREEN            ──► (Minimal production code to pass test)
       │
       ▼
5. 🔵 REFACTOR & REVIEW ──► (Clean code, pass tests, Gatekeeper sign-off)
```

---

## Stage 1: Intent & Interrogation (Interview Mode)
When the user introduces a new idea, feature, or bug fix:
1. **Trigger**: Do not write code or provide full solutions.
2. **Action**: Act as an **Architect / Challenger**.
3. **Questioning Rules**:
   - Limit questions to **2–3 concise, high-impact questions per turn**.
   - Probe: scope boundaries, failure modes, data contracts, and non-goals.
   - Clarify edge cases and establish concrete acceptance criteria (Given / When / Then).
4. **Artifact**: Create or update `specs/[feature-name]-spec.md` using `templates/STORY_TEMPLATE.md`.

---

## Stage 2: Streak Slicing (Task Decomposition)
1. Deconstruct the specification into **Streaks** (small, vertical, end-to-end testable slices).
2. **Rule**: Streaks are *vertical slices of behavior* (e.g. "Streak 1: Reject empty payload with 422 error"), NOT horizontal architectural layers (e.g. "Step 1: Write database schema").
3. Record the streak list with checkboxes in the spec file under `specs/`.

---

## Stage 3: The TDD Cycle (Strict Red-Green-Refactor)
Execute one streak at a time:

### 🔴 RED
- Write an automated test covering the streak's acceptance criteria.
- Run the test suite and confirm it **fails for the expected reason**.
- *Do not write application code yet.*

### 🟢 GREEN
- Write the *minimal* production code needed to make the test pass.
- Run the test suite and verify everything passes.
- *No speculative coding, gold-plating, or premature optimization.*

### 🔵 REFACTOR
- Improve naming, modularity, and structure.
- Re-run all tests to guarantee zero regressions.

---

## Stage 4: Reviewer Gatekeeper Sign-Off
Before checking off a streak:
1. Check the code against `templates/REVIEW_CHECKLIST.md`:
   - Did the test truly verify the business logic?
   - Is there dead code or scope creep outside the current streak?
   - Are error cases properly handled?
2. If issues are found: address them in the RED/GREEN loop.
3. If approved: mark `[x]` on the streak in the spec document and move to the next streak.
