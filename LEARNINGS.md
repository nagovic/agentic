# Project Learnings & Gotchas (Curated Agent Memory)

> **Purpose:** Preserve high-signal tactical lessons across squash-merged streaks and discarded `spike/` branches so future agent sessions do not repeat the same mistakes.

---

## Promotion Hierarchy (Route Lessons to the Strongest Sink)

Before adding an entry here, prefer stronger enforcement mechanisms first:

1. **Automated Test / Type / Linter Rule** — If a rule can be enforced mechanically at build/test time, add it to tests, types, or lint config and do **not** add prose here.
2. **Project Invariants (`CORE_RULES.md`)** — Proactive, repo-wide architectural boundaries or forbidden patterns loaded *before* designing or coding. *(Graduate growing prose invariants into lint rules when possible.)*
3. **Review Checklist (`templates/REVIEW_CHECKLIST.md`, Section 6)** — Reactive Phase 4 Gatekeeper checks for judgment-based, recurring `[CHANGES_REQUESTED]` failures that cannot yet be automated. *(Graduate into lint rules when possible.)*
4. **Decision Record (`decisions/YYYY-MM-DD-<topic>.md`)** — Macro architectural trade-offs, rejected alternatives, or non-obvious scope cuts.
5. **This File (`LEARNINGS.md`)** — Micro tactical traps, library/runtime quirks, flaky test pitfalls, or lasting `spike/` discoveries too small for an ADR.

---

## Anti-Rot Rules

- **Format:** ``- **[domain]** (`optional/path`) Trap / context → Rule to follow.`` (1–2 lines max; no narrative diaries, and never commit SHAs—rely on `git blame` plus optional `Promoted-Learning:` squash-commit footers for provenance.)
- **Tag by module/domain & anchor with a path when scoped:** Domain tags (e.g., `[auth]`, `[db]`, `[tests]`, `[ci]`) let agents scan only relevant entries; an optional file/directory path makes stale entries immediately obvious to prune when that code is refactored or deleted.
- **Prune independently of friction:** Whenever any streak removes/refactors an anchored path or adds test/lint enforcement that obsoletes an entry, delete that entry before Gatekeeper review—even on a completely smooth streak. Consolidate or prune if this file grows beyond ~30 active entries.

---

## Active Learnings

<!-- Add concise domain-tagged entries below as friction reveals them. Examples:
- **[tests]** (`tests/repositories/`) Mocking the ORM hides SQL constraint errors → Use the ephemeral test DB for repository streaks; mock only external HTTP boundaries.
- **[payments]** (`src/webhooks/stripe.ts`) JSON body parser mutates raw payload bytes → Mount the Stripe webhook route before JSON middleware.
-->
