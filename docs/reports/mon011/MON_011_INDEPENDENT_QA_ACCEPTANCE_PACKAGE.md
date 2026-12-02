# MON-011 independent QA acceptance package

Date: 1 December 2026

Assignee: Ken

## Scope

Independently verify the hosted candidate using dedicated synthetic fixtures. Do not modify curated reference patients. Report Passed, Partial, Failed or Not tested, with screenshot, request, database or artifact evidence as appropriate.

## Required fixtures

- Approved clinician with zero clients.
- Approved clinician with one writable Anika.
- Approved clinician with fifty synthetic clients.
- Unapproved clinician.
- Administrator without implicit patient access.
- Family member linked only to the writable Anika.
- Youth invitation fixture.
- Teacher invitation fixture.
- Partial, complete, missing-response and incompatible-instrument histories.
- Reviewer workspace already provisioned once for idempotency and concurrency tests.

Credentials are supplied through the secure local credential file, never Git, Drive or the report.

## Functional acceptance

1. Complete clinician, family, youth, teacher and administrator journeys.
2. Confirm zero, one and fifty-client states.
3. Exercise Now, Earlier, Story, Care, Treatment and response, Evidence, Review, Reports and Connected Products.
4. Confirm measurement-plan creation, schedule display, transactional confirmation, cancellation and completion suppression.
5. Force a permitted failed save, then verify recovery without duplicate records.
6. Verify goal creation, progress, status transitions and immutable event history.
7. Verify message unread and read state persists across sessions.
8. Re-run reviewer provisioning twice and concurrently. Confirm no duplicate account, practice, patient or relationship and no data loss.

## Measurement and calculation acceptance

1. Execute the approved RCADS-25 scoring vectors for Youth and Caregiver.
2. Verify complete-response raw and T-scores against the authoritative norm rows and version identifiers.
3. Verify explicit missingness and rejection of unsupported score calculation.
4. Verify informant separation and incompatible-instrument separation.
5. Trace every displayed score to original responses, calculation method, norm, source and date.
6. Confirm SNAP-5 scoring remains unavailable and no SWAN equivalence is implied.
7. Confirm historical measurements are not represented as current or as proven treatment effects.

## Permissions and security acceptance

1. Patient and role isolation across two clinician practices and two family accounts.
2. Administrator has administrative authority but no implicit blanket clinical record access.
3. Unapproved, rejected and suspended clinician restrictions.
4. Youth token expiry, revocation, one-use redemption and family RLS exclusion.
5. Teacher token expiry, revocation and scoped result visibility.
6. Original Evidence Package document and metadata integrity, duplicate prevention and identity mismatch denial.
7. Private gate, no indexing, secure redirects and no credential leakage.
8. Production communication restrictions and recipient controls.

## Accessibility and usability evidence

- Keyboard-only completion of principal journeys.
- Automated accessibility scan of representative pages.
- 320 px reflow and 200 percent zoom.
- Visible focus, error association, status announcements and target size.
- Genuine screen-reader tests remain Not tested unless performed with the named assistive technology and browser.
- Record task time, success, errors, assistance and burden for any representative-user session. Do not infer human usability from automation.

## Regression and artifacts

- Run the repository quality gate, application tests, cumulative pgTAP suite, TypeScript, production build, dependency audit and Phase 0 validation.
- Compare unchanged approved clinical and family PDF bytes to the recorded artifacts.
- Verify existing SWAN, WFIRS-P, CGI-S, CGI-I, physical monitoring, reports and sharing behaviour.
- Verify flag-off behaviour returns the accepted prior experience without deleting new history.

## Stop conditions

Stop the affected path immediately for any safety, confidentiality, RLS, privilege, scoring, identity, consent, artifact-integrity or data-loss defect. Preserve evidence and notify Oli. Continue independent unaffected tests where safe.

## Required output

- Test environment, source SHA and Worker version.
- Result for every task.
- Evidence locator.
- Defect severity and reproduction steps.
- Retest result.
- Explicit list of human, screen-reader or external-provider tasks not executed.
