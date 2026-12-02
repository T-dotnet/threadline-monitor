# MON-010 final integration and acceptance plan

## Objective

Create one final private synthetic expert-evaluation candidate after Dan and Ken report, without changing the current MON-004 environment during their review.

## Sequence

1. Reconcile Dan, Ken and product-owner findings into one approved remediation list.
2. Review MON-010 as separate commits for engine, database boundary, UI integration, tests and governance evidence.
3. Create or select the authorised isolated final-candidate environment.
4. Take and verify a logical backup before migration.
5. Apply the additive MON-009 scoring migration, then the MON-010 planning and participation migration.
6. Run cumulative pgTAP, RLS, privilege and flag-off checks.
7. Load the checksum-controlled restricted definitions and synthetic reference histories.
8. Verify the two definitions remain synthetic-only and enable them through the governed catalogue control.
9. Run authenticated clinician, family and Youth journeys, including autosave, resume, submission, missingness, duplicate prevention, revocation and expiry.
10. Verify separate longitudinal series, clinical review facts, report facts, original responses, audit and provenance.
11. Confirm family accounts cannot read Youth sessions, responses or results.
12. Run the full application, database, security, accessibility and integration regression gates.
13. Obtain Ken's independent technical acceptance, clinical expert review and product-owner acceptance.
14. Capture definitive screenshots only after the candidate is accepted.

## Rollback

Operational rollback is forward containment. Deactivate RCADS-25 for new plans and invitations while preserving definitions, plans, sessions, responses, results, reviews and audit history. Restore the application version only after confirming schema compatibility. A destructive down migration is permitted only in a disposable database.

## Stop conditions

Stop the affected path if environment isolation, synthetic-only enforcement, guardian authority, RLS, original-response traceability, scoring checksum, audit history, report integrity or existing integration behaviour cannot be demonstrated. Continue independent unaffected verification where safe.

