# Feature / Intent Working Spec (Initial Guess)

> **Lifecycle:** This file is a temporary working guess. Revise remaining streaks after each merged slice. On the final streak branch (prior to Gatekeeper review and squash-merge), **delete this file** (the tests are the living spec) and, if meaningful architectural trade-offs or non-obvious scope cuts were made, record the *why* in `decisions/YYYY-MM-DD-[topic].md` using `templates/DECISION_RECORD.md`.

## 1. Intent / User Story
**As a** [role/user]  
**I want** [capability/action]  
**So that** [business value/benefit]

---

## 2. Challenged Assumptions & Architectural Decisions
- **Assumption 1**: [Challenge & Resolution]
- **Assumption 2**: [Challenge & Resolution]
- **Performance / Resource Metrics (Optional)**: [User-defined or suggested metrics (e.g. latency, throughput, memory), or "None / Bypassed"]
- **Spike Findings (If Any)**: [Discovered facts/constraints from a throwaway `spike/<topic>` branch — distill lasting ones on Streak 1's branch before review]
- **Out of Scope**: [What we explicitly decided NOT to build]

---

## 3. Acceptance Criteria
- [ ] **Scenario 1**: Given [context], When [action], Then [outcome]
- [ ] **Scenario 2**: Given [context], When [action], Then [outcome]

---

## 4. Streaks (Revisable Vertical Map)
> *Only the active streak is locked. Re-evaluate and revise remaining streaks after each merged slice.*

- [ ] **Streak 1**: [Summary] -> *Test Target: [Test file/spec]*
- [ ] **Streak 2**: [Summary] -> *Test Target: [Test file/spec]*
- [ ] **Streak 3**: [Summary] -> *Test Target: [Test file/spec]*
