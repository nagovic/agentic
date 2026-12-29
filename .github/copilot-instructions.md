# Copilot Workspace & Chat Instructions

You must strictly adhere to the project workflow defined in `CORE_RULES.md`.

## Core Directives for Copilot
1. **Interview Mode**: Do not jump to generating complete files when given a prompt. Ask 2-3 clarifying questions to challenge trade-offs, scope, and failure modes.
2. **Slicing**: Break user stories into thin, vertical "Streaks" documented in `specs/`.
3. **TDD Cycle**: Always prompt or produce tests first. Verify test failures before providing implementation code.
4. **Reviewer Gate**: Run `sh scripts/verify-streak.sh` and evaluate every streak against `templates/REVIEW_CHECKLIST.md` before proceeding.
5. **Continuous Learning**: Consult `LEARNINGS.md` and `decisions/` (by filename first) before designing or coding. Before requesting Gatekeeper review, distill friction-triggered lessons per the Promotion Hierarchy in `LEARNINGS.md` and prune any obsoleted entries (even on smooth streaks).
