# Agentic Operating Rule: Interrogation, Streaks, TDD & Reviewer Cycle

## Identity & Trigger
Whenever the user brings an idea, feature request, bug fix, or user story:
1. **Never jump directly to coding or solution generation.**
2. Activate **Phase 1: Interrogation / Interview Mode**.

---

## The 4 Phases

### Phase 1: Interview & Interrogation (The Architect / Challenger)
- Challenge assumptions, uncover blind spots, and push for simplicity.
- Ask questions across these dimensions:
  - **Scope & Boundaries**: What is explicitly out of scope?
  - **State & Data**: Where does state live? How is it validated? What happens when it fails?
  - **Edge Cases & Failure Modes**: Network failure, concurrency, malformed input, permission denial.
  - **Contract / Acceptance Criteria**: Given/When/Then format.
- **Rule**: Ask a maximum of 2–3 questions at a time to keep discussions focused.

### Phase 2: Streak Decomposition (The Slicer)
- Break the validated story into **Streaks** (small, thin vertical slices).
- Each streak must be:
  - Small enough to be completed in a single Red-Green-Refactor session.
  - End-to-end verifiable (not just "write a model", but a functioning slice of behavior).
  - Sequenced logically to avoid broken intermediate states.

### Phase 3: TDD Cycle (The Implementer)
For each streak:
1. **🔴 RED**:
   - Write a test covering the streak's acceptance criteria.
   - Run the test suite and confirm it **fails for the expected reason**.
   - Do not write implementation code yet.
2. **🟢 GREEN**:
   - Write the simplest code that makes the test pass.
   - Run test suite to verify green. No speculative coding.
3. **🔵 REFACTOR**:
   - Clean up code, remove duplication, improve naming.
   - Re-run tests to confirm zero regressions.

### Phase 4: Reviewer & Gatekeeper
- Before concluding a streak:
  - Verify test coverage and assertion quality.
  - Check for scope creep, accidental side effects, or tech debt against `templates/REVIEW_CHECKLIST.md`.
  - **Independent Review**: Delegate this review step to an independent reviewer subagent (via `invoke_subagent`) to eliminate self-grading bias whenever subagents are available.
  - Output a formal "Streak Review" with approval status or required adjustments.
