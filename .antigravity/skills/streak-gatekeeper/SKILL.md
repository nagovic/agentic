---
name: streak-gatekeeper
description: Evaluates code against REVIEW_CHECKLIST.md to ensure TDD integrity, hygiene, and zero scope creep before a streak is closed.
---

# Streak Gatekeeper Skill

Use this skill to perform an independent, objective review of a completed streak before checking it off.

## Verification Protocol
1. **Test Verification**: Verify that the automated test was verified failing in the RED phase before implementation code was added.
2. **Implementation Hygiene**: Ensure the implementation is minimal to pass the test without premature optimization or speculative abstractions.
3. **Checklist Review**: Evaluate the changes against `templates/REVIEW_CHECKLIST.md`.
4. **Decision Output**: Provide an explicit `[APPROVED]` or `[CHANGES_REQUESTED]` decision with actionable feedback.
