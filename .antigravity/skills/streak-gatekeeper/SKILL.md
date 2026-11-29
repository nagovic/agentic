---
name: streak-gatekeeper
description: Evaluates code against REVIEW_CHECKLIST.md to ensure TDD integrity, hygiene, and zero scope creep before a streak is closed.
---

# Streak Gatekeeper Skill

Use this skill to perform an independent, objective review of a completed streak before checking it off.

## Verification Protocol
1. **Test Verification**: Verify that the automated test was verified failing in the RED phase before implementation code was added.
2. **Implementation Hygiene & Code Smells**:
   - Ensure the implementation is minimal to pass the test without premature optimization or speculative abstractions.
   - Audit for code smells: duplicated code (DRY), long methods, bloated parameters, tight coupling, and hidden side effects.
3. **Performance Metrics Compliance**:
   - If performance or resource metrics are specified in the spec, verify compliance or benchmark passes.
   - Verify no blatant regressions (e.g., $N+1$ queries, leaks, unbounded iteration).
4. **Checklist Review**: Evaluate the changes against `templates/REVIEW_CHECKLIST.md`.
5. **Decision & Loop**:
   - If issues or smells are found: Provide `[CHANGES_REQUESTED]` with actionable points and loop back to Phase 3 (TDD).
   - If clean: Provide `[APPROVED]` so the streak can be closed.
