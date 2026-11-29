# Sample Spec: User Registration & Authentication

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
  - Password recovery email flows (slated for Phase 2 spec)

---

## 3. Acceptance Criteria
- [ ] **Scenario 1 (Validation Error)**: Given an invalid email format, When registering, Then return HTTP 400 Bad Request with an error description.
- [ ] **Scenario 2 (Duplicate Email)**: Given an existing email, When registering with that email, Then return HTTP 409 Conflict without revealing password hash.
- [ ] **Scenario 3 (Successful Login)**: Given valid credentials, When posting to `/api/auth/login`, Then return HTTP 200 with a valid JWT token.

---

## 4. Streaks (Vertical Slices)
- [ ] **Streak 1**: Reject registration requests with invalid email address format -> *Test Target: `tests/auth/test_registration.py::test_invalid_email_format`*
- [ ] **Streak 2**: Reject registration for duplicate existing user emails -> *Test Target: `tests/auth/test_registration.py::test_duplicate_email`*
- [ ] **Streak 3**: Authenticate valid user and issue signed JWT -> *Test Target: `tests/auth/test_login.py::test_successful_login`*

---

## 5. Streak Execution Log
### Streak 1
- **🔴 RED**: `pytest tests/auth/test_registration.py` fails with `404 Not Found` (endpoint not implemented).
- **🟢 GREEN**: Implemented route validation for email regex; returned `400 Bad Request`. Test passes.
- **🔵 REFACTOR**: Extracted email validation logic into a shared validator utility; test suite rerun with 100% green.
- **🛡️ REVIEW**: Reviewer subagent verified minimal implementation, clear error message, and zero scope creep. Approved.
