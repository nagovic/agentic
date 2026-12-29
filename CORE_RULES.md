# PROJECT CONSTITUTION & AGENT DIRECTIVES

> **Zero Dependencies, Calibrated to Your Stack**: This repository contains markdown instructions, file conventions, and optional POSIX guardrails for **Antigravity**, **Claude Code**, and **GitHub Copilot**. Fill in the **Project Toolchain & Calibration** section below before running your first feature.

---

## Project Toolchain & Calibration

> **Calibrate before first use:** Replace the placeholders below with your project's actual commands. All agent entry points (`CLAUDE.md`, `.github/copilot-instructions.md`, `.antigravity/rules/workflow.md`) treat this file as the single source of truth.

- **Test Command (RED / GREEN / REFACTOR)**: `[e.g., pytest, cargo test, pnpm test, go test ./...]`
- **Lint / Format / Type-Check Command (REFACTOR / REVIEW)**: `[e.g., ruff check ., pnpm lint && pnpm typecheck, cargo clippy]`
- **Build / Verify Command (Optional)**: `[e.g., pnpm build, cargo build, or N/A]`
- **Streak Guardrail Command (REVIEW)**: `sh scripts/verify-streak.sh` *(opt-in hook: `git config core.hooksPath .githooks`; CI template: `templates/ci-streak-guard.yml`)*
- **Test File Path Regex (Optional — `STREAK_TEST_PATH_REGEX`)**: `[default matches tests/, __tests__/, *.test.*, *_test.*, *.spec.*, *Test(s).*; set to a custom ERE or 'off' if your stack differs]`
- **Project Invariants & Architecture Notes (Optional)**: `[Proactive upfront boundaries, naming rules, or forbidden patterns read before coding — graduate growing lists into automated lint rules when possible]`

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
Phase 3: Strict TDD Cycle    ──► 🔴 RED ──► 🟢 GREEN ──► 🔵 REFACTOR (+ Pre-Review Distill / Prune)
       │                                                                  ▲
       ▼                                                                  │
Phase 4: Reviewer Gatekeeper ──► [CHANGES_REQUESTED] ─────────────────────┘
       │
       ▼ [APPROVED]
[Squash-Merge ─► Next Streak or Complete Feature]
```

---

## Phase 1: Intent & Interrogation (Interview Mode)
When the user introduces a new idea, feature, or bug fix:
1. **Trigger**: Do not write production code or provide full solutions.
2. **Action**: Act as an **Architect / Challenger** (see `.antigravity/skills/spec-interviewer/SKILL.md` for Example Mapping, trade-off questioning, and slicing craft). Scan `LEARNINGS.md` and `decisions/` (**by filename first**, opening only relevant records to avoid context bloat) so settled trade-offs and known codebase traps inform your questions.
3. **Questioning Rules**:
   - Limit questions to **2–3 concise, high-impact questions per turn**.
   - Probe: scope boundaries, failure modes, data contracts, and explicit non-goals.
   - **Performance Metrics Discovery**: Ask if specific performance metrics, SLAs, or resource limits are required (e.g. latency $\le 50\text{ms}$, memory budget, $O(n)$ complexity). Analyze the context and proactively suggest 1–2 suitable metrics if relevant, but treat them as **optional** (the user can explicitly decline or bypass them).
   - Clarify edge cases and establish concrete acceptance criteria (Given / When / Then).
   - **Technical Unknowns (Throwaway Spikes — Purely for Learning)**: If a critical unknown cannot be answered through conversation alone, recommend a **human-approved, time-boxed Spike** on a `spike/<topic>` branch. Spikes exist **purely for learning**—spike code must always be **discarded (never merged into `main`)**:
     - *If proceeding with the feature*: record discovered facts in the working spec (`specs/`), then distill any lasting constraints/gotchas into `LEARNINGS.md` (or `decisions/` for macro trade-offs) on **Streak 1's branch** before Gatekeeper review.
     - *If the spike cancels or defers the feature*: before deleting `spike/<topic>`, preserve the lasting finding in `LEARNINGS.md` (or `decisions/`) via a tiny `docs/spike-<topic>-learnings` branch so hard-won negative findings are never lost.
4. **Artifact (Initial Guess)**: Create or update `specs/[feature-name]-spec.md` using `templates/STORY_TEMPLATE.md`. Treat this file as an **ephemeral initial guess**—not permanent documentation.

---

## Phase 2: Streak Slicing (Revisable Vertical Map)
1. Deconstruct the working spec into **Streaks** (small, vertical, end-to-end testable slices).
2. **Rule**: Streaks are *vertical slices of behavior* (e.g. "Streak 1: Reject empty payload with 422 error"), NOT horizontal architectural layers (e.g. "Step 1: Write database schema").
3. **Revisable Map**: Sketch Streaks `1..N` upfront at low resolution so early slices avoid architectural myopia, but **lock only the active streak**. After each streak merges, re-evaluate and revise remaining streaks based on what real implementation revealed.
4. Record the streak list with checkboxes in the working spec under `specs/`.

---

## Phase 3: The TDD Cycle (Strict Red-Green-Refactor with Micro-Commits)
Execute one streak at a time on a short-lived streak branch, committing each TDD phase so the Reviewer Gatekeeper can independently verify the discipline via git history. Before writing tests or code, scan any domain-relevant entries in `LEARNINGS.md` to avoid known traps:

### 🔴 RED
- Write an automated test covering the streak's acceptance criteria.
- Run the test suite and confirm it **fails for the expected reason**.
- *Do not write application code yet.*
- Commit the failing test: `test(red): <concise streak summary>`.

### 🟢 GREEN
- Write the *minimal* production code needed to make the test pass.
- Run the test suite and verify everything passes.
- *No speculative coding, gold-plating, or premature optimization.*
- Commit the passing implementation: `feat(green): <concise streak summary>` (or `fix(green): ...`).

### 🔵 REFACTOR
- Improve naming, modularity, and structure.
- Eliminate emerging code smells.
- Re-run all tests to guarantee zero regressions.
- If changes were made, commit them: `refactor: <concise summary>` (skip if already minimal and clean).

### 🧭 Pre-Review Learning Distillation & Pruning (Before Phase 4 Sign-Off)
Because squash-merging discards intermediate commits (and `specs/` / `spike/` branches are retired), handle continuous learning on the streak branch **before** requesting Gatekeeper review so every test, lint rule, or learning edit is audited prior to `[APPROVED]`:
- **Distill (Friction-Triggered):** *Only* when friction occurred—a `[CHANGES_REQUESTED]` loop, a `spike/<topic>` feeding Streak 1, or an unexpected trap/mid-feature pivot—ask: *"Did we hit a non-obvious trap, recurring review mistake, or constraint that a future agent would stumble on again?"* If yes, route it using the **Promotion Hierarchy** in `LEARNINGS.md`:
  1. **Automated test, type, or linter rule** (prefer deterministic enforcement over prose).
  2. **`CORE_RULES.md` (*Project Invariants*)** for proactive upfront boundaries/forbidden patterns.
  3. **`templates/REVIEW_CHECKLIST.md` (Section 6)** for reactive Phase 4 checks on recurring review failures.
  4. **`decisions/YYYY-MM-DD-<topic>.md`** for macro architectural trade-offs or non-obvious scope cuts.
  5. **`LEARNINGS.md`** for concise 1–2 line tactical traps (``- **[domain]** (`optional/path`) Trap → Rule``) or lasting spike findings.
  *(If no friction occurred, skip distillation with zero overhead.)*
- **Prune (Decoupled from Friction):** Regardless of whether friction occurred, if this streak removed/refactored files or added test/lint enforcement that obsoletes an anchored `LEARNINGS.md` entry, delete that entry before requesting review.
- **Final Streak Graduation Prep:** On the final streak branch, also retire `specs/[feature-name]-spec.md` and (when warranted) draft `decisions/YYYY-MM-DD-[topic].md` before requesting Gatekeeper review so graduation artifacts are reviewed too.

---

## Phase 4: Reviewer Gatekeeper Sign-Off & Integration
Before merging a streak:
1. **Gatekeeper Evaluation**: Check the complete branch diff against `templates/REVIEW_CHECKLIST.md`:
   - **Deterministic Guardrail Check**: Run `sh scripts/verify-streak.sh` first (enforces `spike/*` block, spec graduation hygiene, `LEARNINGS.md` anti-rot/cap/no-SHA rules, governance tamper protection, and `test(red)` → `feat/fix(green)` commit order & RED isolation). Governance tamper alerts require explicit human sign-off via `--allow-governance` (never self-authorized by the agent). Investigate every `[WARN]` (e.g., GREEN modifying RED test files).
   - **Verifiable RED Proof**: Inspect `git log` / `git show` on the `test(red)` commit to confirm the test was committed and verified failing *before* production code was added.
   - **Test Rigor**: Did the test truly verify the business logic?
   - **Code Smell Investigation**: Check for anti-patterns and smells (e.g., duplicated logic, long methods, bloated parameter lists, tight coupling, inappropriate intimacy, hidden side effects).
   - **Performance & Metrics**: If performance metrics or benchmarks are defined in the spec, verify compliance (or benchmark assertions); ensure no obvious performance regressions (e.g., $N+1$ queries, unbounded loops).
   - **Implementation Hygiene & Scope**: Ensure minimal implementation with zero scope creep outside the streak.
   - **Continuous Learning & Pruning Audit**: Verify that friction-triggered distillation (if applicable) followed `LEARNINGS.md`'s Promotion Hierarchy, and that any `LEARNINGS.md` entries obsoleted by removed/refactored paths or new test/lint enforcement were pruned.
2. **Independent Review Delegation**: In environments supporting subagents (e.g., Google Antigravity), delegate this review step to an independent reviewer subagent to eliminate self-grading bias.
3. **Feedback Loop & Integration**:
   - If issues, smells, missed distillation/pruning, or newly uncovered traps require code, test, lint, or rule/learning edits: Issue `[CHANGES_REQUESTED]` with actionable feedback and route back to **Phase 3 (TDD Cycle)**—never make unreviewed code or governance edits after `[APPROVED]`.
   - If approved: Issue `[APPROVED]`. Check off `[x]` on the completed streak in the working spec (for non-final streaks), then **squash-merge** the streak branch into `main` so trunk stays clean with zero stray edits. Re-evaluate the remaining streak map before opening the next streak branch.
4. **Spec Graduation (Final Streak Branch, Reviewed Prior to Squash-Merge)**:
   - **Retire the Working Spec**: Delete `specs/[feature-name]-spec.md` on the final streak branch so stale working specs never rot in the repository—the automated tests are now the living specification.
   - **Decision Record (When Warranted)**: If meaningful architectural trade-offs or non-obvious scope cuts were made, distill the *why* and explicit non-goals into `decisions/YYYY-MM-DD-[topic].md` using `templates/DECISION_RECORD.md` in the same final streak branch prior to Gatekeeper sign-off.

---

## The "Other TDD": Trunk-Based Development & Short-Lived Branches

Vertical streaks are intentionally thin and independently testable. Take full advantage of this by combining **Test-Driven Development** with **Trunk-Driven Development**:

1. **Short-Lived Streak Branches**:
   - Create a micro-branch per streak (or small cohesive batch of 1–2 streaks), e.g. `feat/streak-1-reject-invalid-email`.
   - Use phase micro-commits (`test(red)` → `feat(green)` → optional `refactor`) on the branch to give the Reviewer verifiable TDD proof.
   - Never let feature branches diverge for days or accumulate multiple unmerged vertical slices.
2. **Squash-Merge Quickly & Often**:
   - As soon as a streak receives `[APPROVED]` sign-off in Phase 4, **squash-merge** it back into `main` (or the trunk integration branch) immediately so `main` stays clean with one atomic, green commit per vertical streak.
   - When friction or learning distillation occurred on the branch, include optional structured footers in the squash commit body (`Review-Fixes: ...` and/or `Promoted-Learning: ...`) to preserve a lightweight forensic trail in `git blame`.
   - Keep integration risk near zero and eliminate merge hell.
3. **Continuous Working State**:
   - Because each streak is green, refactored, and reviewed before merge, `main` remains in an always-deployable, always-green state.
4. **Dark Launching & Feature Flags**:
   - If a streak introduces partial backend capability that shouldn't be publicly visible yet, gate it with a feature flag or keep endpoints unrouted rather than delaying merge to `main`.
