# Test strategy

## Test layers

| Layer | Purpose |
|---|---|
| Unit | Instrument validation, deterministic scoring, date and unit handling, summary claims |
| Contract | Evidence Package schema, adapter mapping, idempotency, version compatibility |
| SQL | Constraints, grants, RLS, immutability, audit append-only behaviour |
| Service integration | Auth transitions, imports, collection saves, report versioning, outbox retries |
| Browser | Family, clinician, child, teacher, unauthorised, expired, revoked, reload, mobile |
| Accessibility | Keyboard, focus, labels, contrast, error association, chart alternatives, WCAG 2.2 AA |
| Security | Cross-patient access, token tampering, replay, CSRF, XSS, unsafe redirect, storage isolation |
| Operational | Migration, backup restore, fixture reset, deployment rollback, dependency scan |

## High-risk acceptance cases

- Missing is never converted to zero.
- Parent and teacher series are never averaged together.
- Incompatible instrument versions are not plotted as one continuous series.
- A collection occasion retains the exact instrument content it used.
- Reimport is idempotent and conflicting patient identity blocks confirmation.
- Revoked guardians, clinicians, teachers, and anonymous users lose access immediately.
- Teacher tokens are patient-scoped, request-scoped, expiring, revocable, and replay-tested.
- Draft review data survives reload and remains separate from approved output.
- Every factual summary claim links to source records and excludes causal or treatment inference.
- Simulated delivery cannot be displayed as sent or delivered.
- No test log, screenshot, fixture, or report contains real patient data.

## Phase gates

Every implementation phase must add tests for its acceptance gate before the phase is reviewed. Failing negative authorisation, integrity, or clinical-content tests block release regardless of UI completeness.

