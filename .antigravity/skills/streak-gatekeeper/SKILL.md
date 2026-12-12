---
name: streak-gatekeeper
description: Evaluates code against REVIEW_CHECKLIST.md to ensure TDD integrity, hygiene, and zero scope creep before a streak is closed.
---

# Streak Gatekeeper Skill

Use this skill to perform an independent, objective review of a completed streak before checking it off.

## Verification Protocol
1. **Verifiable RED Proof (via Git History)**: Inspect `git log` and the `test(red)` commit diff (`git show`) on the streak branch to verify the automated test was committed and confirmed failing *before* production code was added.
2. **Implementation Hygiene & Code Smells**:
   - Ensure the implementation is minimal to pass the test without premature optimization or speculative abstractions.
   - Audit for code smells: duplicated code (DRY), long methods, bloated parameters, tight coupling, and hidden side effects.
3. **Performance Metrics Compliance**:
   - If performance or resource metrics are specified in the spec, verify compliance or benchmark passes.
   - Verify no blatant regressions (e.g., $N+1$ queries, leaks, unbounded iteration).
4. **Checklist Review**: Evaluate the changes against `templates/REVIEW_CHECKLIST.md`.
5. **Continuous Learning Check (Friction-Triggered)**:
   - Only when a `[CHANGES_REQUESTED]` loop, throwaway `spike/<topic>`, or unexpected codebase trap occurred on the streak: verify whether a reusable lesson should be distilled *before* squash-merge into the strongest sink (automated test/lint rule → `templates/REVIEW_CHECKLIST.md` Section 6 → `CORE_RULES.md` Project Invariants → `LEARNINGS.md` as a 1–2 line `[domain] (optional/path) Trap → Rule` entry → `decisions/`).
   - If no friction occurred, skip with zero overhead.
   - Prune any `LEARNINGS.md` entry newly enforced by tooling/tests or whose anchored path/code was removed or replaced.
6. **Decision & Loop**:
   - If issues or smells are found: Provide `[CHANGES_REQUESTED]` with actionable points and loop back to Phase 3 (TDD).
   - If clean: Provide `[APPROVED]` so the streak branch can be squash-merged into `main` (with optional `Review-Fixes:` / `Promoted-Learning:` footers in the squash commit body if friction occurred; and if it is the final streak, the working spec retired into tests + optional Decision Record in `decisions/`).
