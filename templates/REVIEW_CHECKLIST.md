# Reviewer Gatekeeper Checklist

Evaluate the streak against this checklist before marking it complete or merging:

### 1. Verification & Test Rigor
- [ ] Does `sh scripts/verify-streak.sh` pass cleanly (RED→GREEN order, test-only RED diff, `LEARNINGS.md` anti-rot, spec/spike hygiene, and governance protection), with any warnings investigated?
- [ ] Does branch git history (`git log` / `test(red)` commit) verify the test was committed and confirmed failing in RED before production code was added?
- [ ] Does the test assert specific behavior and error conditions, not just truthy/falsy values?
- [ ] Does the test mock boundary services appropriately without mocking the logic under test?

### 2. Implementation Hygiene & Code Smells
- [ ] Is the implementation minimal to satisfy the test (no gold-plating or speculative features)?
- [ ] Are error boundaries and edge cases handled gracefully?
- [ ] Is naming clear, consistent, and domain-appropriate?
- [ ] **Code Smell Audit**: Is the code free of obvious smells?
  - No duplicated logic (DRY)
  - No oversized/bloated methods or parameter lists
  - No inappropriate coupling, deep nesting, or hidden side effects

### 3. Performance & Resource Metrics (If Specified in Spec)
- [ ] If performance metrics (e.g. latency, throughput, memory limits, $O(n)$ bounds) are defined in the spec, are they verified or benchmarked?
- [ ] Are obvious performance regressions avoided (e.g. $N+1$ queries, redundant allocations, unbounded loops)?
- [ ] *(Note: If no metrics are specified in the spec, mark N/A)*

### 4. Scope & Regression
- [ ] Did the changes stay strictly within the boundaries of the streak?
- [ ] Do all existing tests in the suite continue to pass?
- [ ] Are there any unaddressed TODOs or temporary bypasses?

### 5. Trunk-Based Integration, Continuous Learning & Spec Graduation
- [ ] Is this streak small, self-contained, and ready to squash-merge into `main` without breaking existing workflows?
- [ ] If exposing unfinished capabilities, is it safely hidden or gated behind a feature flag?
- [ ] *(If friction occurred: `[CHANGES_REQUESTED]`, throwaway spike, or unexpected trap)* Were reusable lessons distilled on the branch prior to review using the Promotion Hierarchy in `LEARNINGS.md`? *(Otherwise mark N/A)*
- [ ] *(Decoupled from friction — if files/dependencies were removed/refactored or new test/lint enforcement was added)* Were obsoleted or newly enforced `LEARNINGS.md` entries pruned? *(Otherwise mark N/A)*
- [ ] *(Final streak only)* Is the temporary working spec in `specs/` deleted, and—if meaningful trade-offs or non-obvious scope cuts were made—has a Decision Record been added under `decisions/`?

### 6. Project-Specific Verification Checks & Tooling (Calibrate for Your Stack)
- [ ] Do the project's configured linter, formatter, and type-checker pass cleanly? *(See `CORE_RULES.md`)*
- [ ] `[Add repeatable Phase 4 Gatekeeper checks for recurring review failures or stack anti-patterns that cannot yet be automated by a linter — graduate into lint rules when possible]`

---

**Gatekeeper Decision**:
- `[APPROVED]` Ready for next streak.
- `[CHANGES_REQUESTED]` Provide specific actionable feedback to address in RED/GREEN/REFACTOR.
