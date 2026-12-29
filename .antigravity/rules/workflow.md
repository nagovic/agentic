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
- Scan `LEARNINGS.md` and `decisions/` (**by filename first**, opening only relevant records) so settled trade-offs and known codebase traps inform your questions.
- Challenge assumptions, uncover blind spots, and push for simplicity (use `.antigravity/skills/spec-interviewer/SKILL.md` for Example Mapping and trade-off questioning).
- Ask questions across these dimensions:
  - **Scope & Boundaries**: What is explicitly out of scope?
  - **State & Data**: Where does state live? How is it validated? What happens when it fails?
  - **Performance / Metrics (Optional)**: Proactively analyze requirements and ask if specific performance metrics, SLAs, or limits are required (latency, memory, complexity). Suggest suitable metrics if relevant, but allow the user to bypass/decline them.
  - **Edge Cases & Failure Modes**: Network failure, concurrency, malformed input, permission denial.
  - **Contract / Acceptance Criteria**: Given/When/Then format.
- **Technical Unknowns (Spikes — Purely for Learning)**: If a critical unknown cannot be resolved in conversation, recommend a human-approved, time-boxed `spike/<topic>` branch. Discard spike code (never merge to `main`): if proceeding, capture facts in the working spec and distill lasting constraints on **Streak 1's branch** before review; if cancelling the feature, preserve lasting negative findings in `LEARNINGS.md` (or `decisions/`) via a tiny `docs/spike-<topic>-learnings` branch before deleting the spike branch.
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
4. **🧭 Pre-Review Learning Distillation & Pruning (Before Phase 4 Sign-Off)**:
   - **Distill (Friction-Triggered):** If a `[CHANGES_REQUESTED]` loop, throwaway spike, or unexpected trap/pivot occurred, distill reusable lessons on the streak branch using the **Promotion Hierarchy & Format** in `LEARNINGS.md` before requesting review. *(Skip if no friction occurred.)*
   - **Prune (Decoupled from Friction):** Regardless of friction, if files/dependencies were removed/refactored or new test/lint enforcement obsoletes an anchored `LEARNINGS.md` entry, prune it before requesting review.
   - **Final Streak Prep:** On the final streak branch, also delete `specs/[feature-name]-spec.md` and add any warranted `decisions/YYYY-MM-DD-<topic>.md` prior to review.

### Phase 4: Reviewer Gatekeeper, Learning Audit & Spec Graduation
- Before approving a streak:
  - **Deterministic Guardrail Check**: Run `sh scripts/verify-streak.sh` first (treat failures as `[CHANGES_REQUESTED]` and investigate every `[WARN]`; governance edits require explicit human sign-off via `--allow-governance`).
  - **Verify RED via Git**: Inspect `git log` / `git show` on the `test(red)` commit to confirm the failing test preceded implementation.
  - Verify test coverage and assertion quality.
  - **Code Smell Audit**: Check for anti-patterns, duplicated logic, oversized methods, and unneeded complexity.
  - **Performance Compliance**: If performance/resource metrics are defined in the spec, verify compliance; ensure no blatant regressions ($N+1$ queries, unbounded loops).
  - **Learning & Pruning Audit**: Verify friction-triggered distillation (if applicable) and decoupled pruning against `templates/REVIEW_CHECKLIST.md` and `LEARNINGS.md`.
  - Check for scope creep, accidental side effects, or tech debt against `templates/REVIEW_CHECKLIST.md`.
  - **Independent Review**: Delegate this review step to an independent reviewer subagent (via `invoke_subagent`) to eliminate self-grading bias whenever subagents are available.
  - **Feedback Loop & Integration**:
    - If issues, smells, missed distillation/pruning, or newly uncovered traps require code, test, lint, or rule/learning edits: Output `[CHANGES_REQUESTED]` and route back to **Phase 3 (TDD)**—never make unreviewed edits after `[APPROVED]`.
    - If approved: Output `[APPROVED]`. Check off `[x]` on the completed streak in the working spec (for non-final streaks), then squash-merge into `main` and re-evaluate remaining streaks before starting the next branch.

---

## Dual TDD: Test-Driven + Trunk-Driven Development (Short-Lived Branches)
- Treat streaks as the unit of integration.
- **Short-Lived Branches with Micro-Commits**: Create a lightweight branch per streak (e.g. `streak/<id>-<name>`) with `test(red)` → `feat(green)` → optional `refactor` commits for verifiable review.
- **Squash-Merge Often**: Once a streak is `[APPROVED]`, squash-merge immediately into `main` so trunk stays clean with one atomic, green commit per streak. When friction or learning distillation occurred, add optional `Review-Fixes:` / `Promoted-Learning:` footers in the squash commit body.
- **Always Green Trunk**: Keep `main` continuously verified and deployable. Use feature flags if incomplete capabilities should not be exposed.
