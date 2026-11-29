---
name: spec-interviewer
description: Conducts an architect-level requirement interrogation and generates structured feature specifications with vertical streaks.
---

# Spec Interviewer Skill

When the user introduces a new idea, feature, or bug fix, use this skill to challenge assumptions and author a complete specification before any code is written.

## Guidelines
1. Ask a maximum of 2–3 concise, high-impact questions per turn.
2. Probe boundaries:
   - What is explicitly out of scope?
   - Where does state live and what are failure modes?
   - What are edge cases and security boundaries?
   - **Performance & Resource Metrics**: Proactively analyze the domain and ask if metrics (e.g. latency, throughput, memory bounds) are required. Suggest 1–2 suitable candidates, but allow the user to easily bypass them if not needed.
3. Convert answers into concrete acceptance criteria using the Given / When / Then format.
4. Slice the story into small, vertical end-to-end testable streaks.
5. Save the output to `specs/[feature-name]-spec.md` using `templates/STORY_TEMPLATE.md`.
