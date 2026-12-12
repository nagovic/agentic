---
name: spec-interviewer
description: Conducts architect-level requirement interrogation using Example Mapping, non-leading trade-off questions, vertical slicing litmus tests, and throwaway spike detection to produce a lean, revisable working spec.
---

# Spec Interviewer Skill

Use this skill when the user introduces a new idea, feature, or bug fix—before writing production code. First scan `LEARNINGS.md` and `decisions/` (**by filename first**, reading only relevant records) so prior architectural decisions and known codebase traps inform your questions.

> **Core Philosophy — Specs Are an Initial Guess:** A spec is a lightweight, disposable alignment artifact, not a Waterfall contract. Its job is to eliminate silent LLM assumptions *before* coding, then graduate into **executable tests**, **production code**, and (when meaningful trade-offs occurred) a **Decision Record** in `decisions/`.

---

## 1. Example Mapping (Eliminate Vague Adjectives)
Never accept ambiguous adjectives (*"fast"*, *"secure"*, *"clean"*, *"scalable"*, *"handle errors properly"*). Turn every requirement into falsifiable examples:
- **Rule → Concrete Examples:** For every business rule, pin down at least one happy-path example and one boundary/failure example in `Given / When / Then` format.
- **Explicit Non-Goals:** Always capture what is *out of scope*. Naming non-goals is the single strongest guardrail against agent overproduction.
- **Optional Performance / Resource Metrics:** Proactively suggest 1–2 concrete metrics when domain-relevant (e.g., latency budget, memory ceiling, $O(n)$ bound), but make them effortless for the user to decline or bypass.

## 2. High-Signal Questioning Craft
- **Cap at 2–3 concise, high-impact questions per turn.** Do not dump a 10-question questionnaire.
- **Ask trade-off questions, not leading yes/no questions:**
  - *Weak:* "Should we use JWTs?"
  - *Strong:* "For sessions, do you want stateless short-lived JWTs (simpler scaling, harder instant revocation) or server-side sessions (instant revocation, requires shared store)?"
- **Probe high-leverage dimensions first:**
  1. Scope boundaries & explicit non-goals
  2. State ownership, contracts, and failure modes (invalid input, concurrency, partial failure)
  3. Security / permission boundaries
  4. Optional performance or resource limits

## 3. Detecting Technical Unknowns (Time-Boxed Throwaway Spikes — Purely for Learning)
Sometimes conversation cannot answer a critical question (e.g., *"Does this third-party API support streaming?"*, *"Can library X run in our runtime?"*).
- **Do not guess in the spec.** Instead, propose a **human-approved, time-boxed Spike**—spikes exist **purely for learning**.
- **Hard Spike Rules:**
  1. Requires explicit user approval before writing any exploratory code.
  2. Must run on a dedicated `spike/<topic>` branch.
  3. **Spike code is always discarded—never merged into `main`.**
  4. **Preserve the learning before deleting `spike/<topic>`:**
     - *If proceeding with the feature*: capture discovered facts/constraints in Section 2 of the working spec, then distill any lasting constraints/gotchas into `LEARNINGS.md` (or `decisions/` for macro trade-offs) on **Streak 1's branch** before Gatekeeper review.
     - *If the spike cancels or defers the feature*: commit the lasting finding to `LEARNINGS.md` (or `decisions/`) via a tiny `docs/spike-<topic>-learnings` branch so hard-won negative findings are never lost.

## 4. Vertical vs. Horizontal Slicing (Revisable Streak Map)
Decompose the story into a **revisable map of thin vertical Streaks**.

### The Vertical Litmus Test
Before adding a streak, ask: *"Can this slice be verified end-to-end as observable behavior and squash-merged into `main` without leaving unused or half-wired layers behind?"*

- **Horizontal (Anti-Pattern — Reject):**
  - "Streak 1: Create database schema and User model"
  - "Streak 2: Write password hashing utility"
  - "Streak 3: Build registration controller"
- **Vertical (Target):**
  - "Streak 1: Reject registration with invalid email format (`400`)"
  - "Streak 2: Reject duplicate email registration (`409`)"
  - "Streak 3: Hash password, persist valid user, and return `201`"

### Keep the Map Revisable
- Sketch Streaks `1..N` upfront at low resolution so Streak 1 avoids architectural myopia.
- **Lock only the active streak.** Treat Streaks `2..N` as hypotheses—re-evaluate, split, or drop remaining streaks after each merged slice as real code reveals new facts.

## 5. Spec Output & Graduation
1. Save the working guess to `specs/[feature-name]-spec.md` using `templates/STORY_TEMPLATE.md`.
2. Update the streak map as slices complete or pivot.
3. **Graduate on completion:** On the final streak branch (prior to Gatekeeper review and squash-merge), delete `specs/[feature-name]-spec.md` (the automated tests are now the living specification) and, if meaningful architectural trade-offs or non-obvious scope cuts were made, distill the *why* into `decisions/YYYY-MM-DD-[topic].md` using `templates/DECISION_RECORD.md`.
