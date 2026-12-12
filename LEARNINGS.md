# Project Learnings & Gotchas (Curated Agent Memory)

> **Purpose:** Preserve high-signal tactical lessons across squash-merged streaks and discarded `spike/` branches so future agent sessions do not repeat the same mistakes.

---

## Promotion Hierarchy (Route Lessons to the Strongest Sink)

Before adding an entry here, prefer stronger enforcement mechanisms first:

1. **Automated Test / Type / Linter Rule** — If a rule can be enforced mechanically, add it to tests, types, or lint config and do **not** add prose here.
2. **Review Checklist (`templates/REVIEW_CHECKLIST.md`, Section 6)** — If a mistake caused a `[CHANGES_REQUESTED]` review loop and should be checked on every streak.
3. **Project Invariants (`CORE_RULES.md`)** — If it is a project-wide architectural boundary or forbidden pattern.
4. **Decision Record (`decisions/YYYY-MM-DD-<topic>.md`)** — If it is a major architectural trade-off or non-obvious scope cut.
5. **This File (`LEARNINGS.md`)** — For tactical traps, library/runtime quirks, flaky test pitfalls, or throwaway `spike/` findings that are too small for an ADR.

---

## Anti-Rot Rules

- **Format:** ``- **[domain]** (`optional/path`) Trap / context → Rule to follow.`` (1–2 lines max; no narrative diaries, and never commit SHAs—use `git blame` for commit provenance.)
- **Tag by module/domain & anchor with a path when scoped:** Domain tags (e.g., `[auth]`, `[db]`, `[tests]`, `[ci]`) let agents scan only relevant entries; an optional file/directory path makes stale entries immediately obvious to prune when that code is refactored or deleted.
- **Graduate or prune:** Delete an entry as soon as it is enforced by tooling/tests or its anchored path/dependency is removed. Consolidate or prune if this file grows beyond ~30 active entries.

---

## Active Learnings

<!-- Add concise domain-tagged entries below as friction reveals them. Examples:
- **[tests]** (`tests/repositories/`) Mocking the ORM hides SQL constraint errors → Use the ephemeral test DB for repository streaks; mock only external HTTP boundaries.
- **[payments]** (`src/webhooks/stripe.ts`) JSON body parser mutates raw payload bytes → Mount the Stripe webhook route before JSON middleware.
-->
