# Agentic Operating Rule: Interrogation, Streaks, TDD & Reviewer Cycle

> Follow the full constitution and calibrated project toolchain commands defined in `CORE_RULES.md` as the single source of truth.

## Identity & Trigger
Whenever the user brings an idea, feature request, bug fix, or user story:
1. **Never jump directly to coding or solution generation.**
2. Activate **Phase 1: Interrogation / Interview Mode**.

---

## The 4 Phases

### Phase 1: Interview & Interrogation (The Architect / Challenger)
- Treat the resulting spec in `specs/` as an **ephemeral initial guess**—not permanent documentation.
- Scan `LEARNINGS.md` and relevant `decisions/` records first so settled trade-offs and known codebase traps inform your questions.
- Challenge assumptions, uncover blind spots, and push for simplicity (use `.antigravity/skills/spec-interviewer/SKILL.md` for Example Mapping and trade-off questioning).
- Ask questions across these dimensions:
  - **Scope & Boundaries**: What is explicitly out of scope?
  - **State & Data**: Where does state live? How is it validated? What happens when it fails?
  - **Performance / Metrics (Optional)**: Proactively analyze requirements and ask if specific performance metrics, SLAs, or limits are required (latency, memory, complexity). Suggest suitable metrics if relevant, but allow the user to bypass/decline them.
  - **Edge Cases & Failure Modes**: Network failure, concurrency, malformed input, permission denial.
  - **Contract / Acceptance Criteria**: Given/When/Then format.
- **Technical Unknowns (Spikes)**: If a critical unknown cannot be resolved in conversation, recommend a human-approved, time-boxed `spike/<topic>` branch. Discard spike code (never merge to `main`) and return learnings to the spec (and to `LEARNINGS.md` or `decisions/` if lasting).
- **Rule**: Ask a maximum of 2–3 questions at a time to keep discussions focused.

### Phase 2: Streak Decomposition (Revisable Vertical Map)
- Break the validated story into a revisable map of **Streaks** (small, thin vertical slices).
- Each streak must be:
  - Small enough to be completed in a single Red-Green-Refactor session.
  - End-to-end verifiable (not just "write a model", but a functioning slice of behavior).
  - Sequenced logically to avoid broken intermediate states.
- **Lock only the active streak**: After each streak merges, re-evaluate and revise remaining streaks based on what implementation revealed.

### Phase 3: TDD Cycle (The Implementer — Verifiable Micro-Commits)
For each streak (on a short-lived streak branch), check domain-relevant entries in `LEARNINGS.md` first, then execute:
1. **🔴 RED**:
   - Write a test covering the streak's acceptance criteria.
   - Run the test suite and confirm it **fails for the expected reason**.
   - Do not write implementation code yet.
   - Commit the failing test: `test(red): <summary>`.
2. **🟢 GREEN**:
   - Write the simplest code that makes the test pass.
   - Run test suite to verify green. No speculative coding.
   - Commit the minimal implementation: `feat(green): <summary>` (or `fix(green): ...`).
3. **🔵 REFACTOR**:
   - Clean up code, remove duplication, improve naming.
   - Re-run tests to confirm zero regressions.
   - Commit `refactor: <summary>` if changes were made.

### Phase 4: Reviewer & Gatekeeper
- Before concluding a streak:
  - **Verify RED via Git**: Inspect `git log` / `git show` on the `test(red)` commit to confirm the failing test preceded implementation.
  - Verify test coverage and assertion quality.
  - **Code Smell Audit**: Check for anti-patterns, duplicated logic, oversized methods, and unneeded complexity.
  - **Performance Compliance**: If performance/resource metrics are defined in the spec, verify compliance; ensure no blatant regressions ($N+1$ queries, unbounded loops).
  - Check for scope creep, accidental side effects, or tech debt against `templates/REVIEW_CHECKLIST.md`.
  - **Independent Review**: Delegate this review step to an independent reviewer subagent (via `invoke_subagent`) to eliminate self-grading bias whenever subagents are available.
  - **Feedback Loop & Integration**:
    - If issues or smells are found: Output `[CHANGES_REQUESTED]` and route back to **Phase 3 (TDD)**.
    - If approved: Output `[APPROVED]`. Run the **Continuous Learning Distillation** check below if friction occurred, update `[x]` on the working spec (or graduate the spec on the final streak) on the streak branch before squash-merging into `main`, then re-evaluate remaining streaks before starting the next branch.
  - **Continuous Learning Distillation (Friction-Triggered, Before Squash-Merge)**: If a `[CHANGES_REQUESTED]` loop, throwaway spike, or unexpected trap/pivot occurred, distill any reusable lesson on the streak branch before squashing into the strongest sink (test/lint rule → `templates/REVIEW_CHECKLIST.md` Section 6 → `CORE_RULES.md` Project Invariants → `LEARNINGS.md` as 1–2 line `[domain] (optional/path) Trap → Rule` → `decisions/`). Prune any `LEARNINGS.md` entry enforced by tooling/tests or whose anchored path was removed. Skip with zero overhead when no friction occurred.
  - **Spec Graduation (Final Streak Branch, Before Squash-Merge)**: Delete the temporary working spec in `specs/` (tests are now the living spec). If meaningful trade-offs or non-obvious scope cuts were made, record them in `decisions/YYYY-MM-DD-<topic>.md` using `templates/DECISION_RECORD.md`.

---

## Dual TDD: Test-Driven + Trunk-Driven Development (Short-Lived Branches)
- Treat streaks as the unit of integration.
- **Short-Lived Branches with Micro-Commits**: Create a lightweight branch per streak (e.g. `streak/<id>-<name>`) with `test(red)` → `feat(green)` → optional `refactor` commits for verifiable review.
- **Squash-Merge Often**: Once a streak is `[APPROVED]`, squash-merge immediately into `main` so trunk stays clean with one atomic, green commit per streak. When friction or learning distillation occurred, add optional `Review-Fixes:` / `Promoted-Learning:` footers in the squash commit body.
- **Always Green Trunk**: Keep `main` continuously verified and deployable. Use feature flags if incomplete capabilities should not be exposed.
