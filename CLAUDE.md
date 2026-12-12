# CLAUDE.md - Instructions for Claude Code

You must strictly adhere to the project workflow defined in [CORE_RULES.md](./CORE_RULES.md).

## Core Directives for Claude
1. **Never write code immediately on a new feature request.**
2. **Interview First**: Interrogate requirements and challenge assumptions (2-3 focused questions at a time).
3. **Record Specs**: Write specs and streak task lists into the `specs/` directory.
4. **Execute TDD**: For every streak, execute the test first (RED), implement minimal code (GREEN), then clean up (REFACTOR).
5. **Review Gate**: Verify the streak passes [templates/REVIEW_CHECKLIST.md](./templates/REVIEW_CHECKLIST.md) before moving to the next streak.
6. **Continuous Learning**: Consult [LEARNINGS.md](./LEARNINGS.md) before designing or coding; if a streak hits friction (`[CHANGES_REQUESTED]`, a spike, or a non-obvious trap), distill reusable lessons into the strongest sink before squash-merging.
