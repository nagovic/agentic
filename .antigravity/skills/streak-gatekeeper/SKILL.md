---
name: streak-gatekeeper
description: Evaluates code against REVIEW_CHECKLIST.md to ensure TDD integrity, hygiene, zero scope creep, and continuous learning/pruning verification before a streak is approved.
---

# Streak Gatekeeper Skill

Use this skill to perform an independent, objective review of a completed streak before approving it for squash-merge.

## Verification Protocol
1. **Deterministic Guardrail Check**: Run `sh scripts/verify-streak.sh` first. Treat any failure as `[CHANGES_REQUESTED]` (governance tamper alerts require explicit human sign-off via `--allow-governance` — never self-authorize). Investigate every `[WARN]` (such as a GREEN commit modifying a test file from `test(red):`).
2. **Verifiable RED Proof (via Git History)**: Inspect `git log` and the `test(red)` commit diff (`git show`) on the streak branch to verify the automated test was committed and confirmed failing *before* production code was added.
3. **Implementation Hygiene & Code Smells**:
   - Ensure the implementation is minimal to pass the test without premature optimization or speculative abstractions.
   - Audit for code smells: duplicated code (DRY), long methods, bloated parameters, tight coupling, and hidden side effects.
4. **Performance Metrics Compliance**:
   - If performance or resource metrics are specified in the spec, verify compliance or benchmark passes.
   - Verify no blatant regressions (e.g., $N+1$ queries, leaks, unbounded iteration).
5. **Checklist Review**: Evaluate the complete branch diff against `templates/REVIEW_CHECKLIST.md`.
6. **Continuous Learning & Pruning Audit (Prior to `[APPROVED]`)**:
   - **Distillation (Friction-Triggered):** If a `[CHANGES_REQUESTED]` loop, throwaway `spike/<topic>`, or unexpected trap occurred on this streak, verify reusable lessons were distilled on the branch using the **Promotion Hierarchy & Format** in `LEARNINGS.md`. *(Skip if no friction occurred.)*
   - **Pruning (Decoupled from Friction):** Regardless of friction, if the streak removed/refactored files or added test/lint enforcement that obsoletes an anchored `LEARNINGS.md` entry, verify that entry was pruned.
7. **Decision & Loop**:
   - If issues, smells, missed distillation/pruning, or newly discovered traps require code, test, lint, or rule/learning edits: Provide `[CHANGES_REQUESTED]` with actionable points and loop back to Phase 3 (TDD)—never allow unreviewed edits after `[APPROVED]`.
   - If clean: Provide `[APPROVED]` so the streak branch can be squash-merged into `main` (with optional `Review-Fixes:` / `Promoted-Learning:` footers in the squash commit body if friction or distillation occurred).
