# PROJECT CONSTITUTION & AGENT DIRECTIVES

> **Zero Dependencies, Calibrated to Your Stack**: This repository contains pure markdown instructions and file conventions for **Antigravity**, **Claude Code**, and **GitHub Copilot**. Fill in the **Project Toolchain & Calibration** section below before running your first feature.

---

## Project Toolchain & Calibration

> **Calibrate before first use:** Replace the placeholders below with your project's actual commands. All agent entry points (`CLAUDE.md`, `.github/copilot-instructions.md`, `.antigravity/rules/workflow.md`) treat this file as the single source of truth.

- **Test Command (RED / GREEN / REFACTOR)**: `[e.g., pytest, cargo test, pnpm test, go test ./...]`
- **Lint / Format / Type-Check Command (REFACTOR / REVIEW)**: `[e.g., ruff check ., pnpm lint && pnpm typecheck, cargo clippy]`
- **Build / Verify Command (Optional)**: `[e.g., pnpm build, cargo build, or N/A]`
- **Project Invariants & Architecture Notes (Optional)**: `[e.g., module boundaries, naming rules, forbidden patterns]`

---

## The 4-Phase Agentic Operating Pipeline

Whenever working on this project, the AI agent must strictly navigate through these sequential phases. **Never skip directly to code implementation.**

```
[Intent / Story] 
       │
       ▼
Phase 1: Interview & Clarify ──► (Interview, Challenge Assumptions & Suggest Metrics)
       │
       ▼
Phase 2: Streak Decomposition ─► (Decompose into Vertical Streaks in specs/)
       │
       ▼
Phase 3: Strict TDD Cycle    ──► 🔴 RED ──► 🟢 GREEN ──► 🔵 REFACTOR
       │                                                      ▲
       ▼                                                      │
Phase 4: Reviewer Gatekeeper ──► [CHANGES_REQUESTED] ─────────┘
       │
       ▼ [APPROVED]
[Next Streak or Done]
```

---

## Phase 1: Intent & Interrogation (Interview Mode)
When the user introduces a new idea, feature, or bug fix:
1. **Trigger**: Do not write code or provide full solutions.
2. **Action**: Act as an **Architect / Challenger**.
3. **Questioning Rules**:
   - Limit questions to **2–3 concise, high-impact questions per turn**.
   - Probe: scope boundaries, failure modes, data contracts, and non-goals.
   - **Performance Metrics Discovery**: Ask if specific performance metrics, SLAs, or resource limits are required (e.g. latency $\le 50\text{ms}$, memory budget, $O(n)$ complexity). Analyze the context and proactively suggest 1–2 suitable metrics if relevant, but treat them as **optional** (the user can explicitly decline or bypass them).
   - Clarify edge cases and establish concrete acceptance criteria (Given / When / Then).
4. **Artifact**: Create or update `specs/[feature-name]-spec.md` using `templates/STORY_TEMPLATE.md`.

---

## Phase 2: Streak Slicing (Task Decomposition)
1. Deconstruct the specification into **Streaks** (small, vertical, end-to-end testable slices).
2. **Rule**: Streaks are *vertical slices of behavior* (e.g. "Streak 1: Reject empty payload with 422 error"), NOT horizontal architectural layers (e.g. "Step 1: Write database schema").
3. Record the streak list with checkboxes in the spec file under `specs/`.

---

## Phase 3: The TDD Cycle (Strict Red-Green-Refactor)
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
- Eliminate emerging code smells.
- Re-run all tests to guarantee zero regressions.

---

## Phase 4: Reviewer Gatekeeper Sign-Off
Before checking off a streak:
1. **Gatekeeper Evaluation**: Check the code against `templates/REVIEW_CHECKLIST.md`:
   - **Test Rigor**: Did the test truly verify the business logic?
   - **Code Smell Investigation**: Check for anti-patterns and smells (e.g., duplicated logic, long methods, bloated parameter lists, tight coupling, inappropriate intimacy, hidden side effects).
   - **Performance & Metrics**: If performance metrics or benchmarks are defined in the spec, verify compliance (or benchmark assertions); ensure no obvious performance regressions (e.g., $N+1$ queries, unbounded loops).
   - **Implementation Hygiene & Scope**: Ensure minimal implementation with zero scope creep outside the streak.
2. **Independent Review Delegation**: In environments supporting subagents (e.g., Google Antigravity), delegate this review step to an independent reviewer subagent to eliminate self-grading bias.
3. **Feedback Loop**:
   - If issues or smells are found: Issue `[CHANGES_REQUESTED]` with actionable feedback and route back to **Phase 3 (TDD Cycle)**.
   - If approved: Issue `[APPROVED]`, mark `[x]` on the streak in the spec document, and move to the next streak.

---

## The "Other TDD": Trunk-Based Development & Short-Lived Branches

Vertical streaks are intentionally thin and independently testable. Take full advantage of this by combining **Test-Driven Development** with **Trunk-Driven Development**:

1. **Short-Lived Streak Branches**:
   - Create a micro-branch per streak (or small cohesive batch of 1–2 streaks), e.g. `feat/streak-1-reject-invalid-email`.
   - Never let feature branches diverge for days or accumulate multiple unmerged vertical slices.
2. **Merge Quickly & Often**:
   - As soon as a streak receives `[APPROVED]` sign-off in Phase 4, merge it back into `main` (or the trunk integration branch) immediately.
   - Keep integration risk near zero and eliminate merge hell.
3. **Continuous Working State**:
   - Because each streak is green, refactored, and reviewed before merge, `main` remains in an always-deployable, always-green state.
4. **Dark Launching & Feature Flags**:
   - If a streak introduces partial backend capability that shouldn't be publicly visible yet, gate it with a feature flag or keep endpoints unrouted rather than delaying merge to `main`.
