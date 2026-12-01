# Sample Working Spec: User Registration & Authentication

> **Lifecycle:** Example of an active working guess while streaks are in progress. Once Streak 3 is merged, this file is deleted and any lasting trade-offs (e.g., stateless JWT + httpOnly refresh cookies, excluding OAuth/MFA) are captured in `decisions/YYYY-MM-DD-auth-strategy.md`.

## 1. Intent / User Story
**As a** registered customer  
**I want** to securely sign in with an email and password  
**So that** I can access my private account dashboard.

---

## 2. Challenged Assumptions & Architectural Decisions
- **Assumption 1**: Session cookies vs. JWT tokens.
  - *Challenge & Resolution*: Decided on short-lived JWT access tokens with refresh tokens in httpOnly cookies to maintain stateless backend services.
- **Assumption 2**: Social login (OAuth) support.
  - *Challenge & Resolution*: Explicitly scoped out for initial release.
- **Performance / Resource Metrics (Optional)**:
  - *Requirement*: Password hashing (Argon2id/bcrypt) configured to execute within $200\text{ms} \pm 50\text{ms}$ to balance brute-force resistance against server load.
  - *Status*: Accepted (Active metric verified in Streak 3).
- **Out of Scope**:
  - OAuth / SSO (Google, GitHub)
  - Multi-factor authentication (MFA)
  - Password recovery email flows (slated for a future story)

---

## 3. Acceptance Criteria
- [x] **Scenario 1 (Validation Error)**: Given an invalid email format, When registering, Then return HTTP 400 Bad Request with an error description.
- [ ] **Scenario 2 (Duplicate Email)**: Given an existing email, When registering with that email, Then return HTTP 409 Conflict without revealing password hash.
- [ ] **Scenario 3 (Successful Login)**: Given valid credentials, When posting to `/api/auth/login`, Then return HTTP 200 with a valid JWT token.

---

## 4. Streaks (Revisable Vertical Map)
> *Only the active streak is locked. Re-evaluate remaining streaks after each squash-merge to `main`.*

- [x] **Streak 1**: Reject registration requests with invalid email address format -> *Test Target: `tests/auth/test_registration.py::test_invalid_email_format`*
- [ ] **Streak 2**: Reject registration for duplicate existing user emails -> *Test Target: `tests/auth/test_registration.py::test_duplicate_email`*
- [ ] **Streak 3**: Authenticate valid user and issue signed JWT -> *Test Target: `tests/auth/test_login.py::test_successful_login`*
