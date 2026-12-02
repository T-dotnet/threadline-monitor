# MON-011 hosted release candidate and deployment plan

Date: 1 December 2026

Status: Prepared, not authorised for execution

## Candidate source

- Approved engineering baseline: `1af25db87a943013448de4308711b6237618cc79` on `mon-010-final-readiness`.
- Code commit: `d4749b0d3c2f8998ae78a7bff367bb0f11bea03c`.
- Reconciliation commit: `d7aa9c67345cc12020a9b8f4b2caa31f748f021b`.
- Evidence commit: `1af25db87a943013448de4308711b6237618cc79`.
- MON-004 remains the retained hosted baseline until a separate go decision.

Create a temporary review base at the latest accepted evaluation baseline and open a draft PR containing the three MON-010 commits. Do not merge to `main`, rewrite the existing branch or move historical tags.

## Environment decision

The default no-cost route is to update the existing isolated Monitor integration environment only after Dan and Ken complete the MON-004 review and the product owner approves the replacement window. Before change, record its Worker version, Supabase project reference, configuration inventory, migration ledger, synthetic-record inventory and recoverable logical backup.

If the MON-004 and MON-010 candidates must remain concurrently available, stop. A second hosted database or Worker must be separately approved after cost and isolation are confirmed.

Never use the primary Monitor or Navigator databases for this candidate.

## Preflight

1. Confirm the exact Worker and Supabase project from read-only configuration and provider inventory.
2. Confirm Sydney region, synthetic-only records and no primary or Navigator dependency.
3. Verify the existing candidate can be restored using the recorded logical backup, storage manifest and previous Worker version.
4. Compare the remote migration ledger with all local migrations through MON-004.
5. Record checksums for restricted RCADS-25 definitions and synthetic fixture inputs without committing protected wording.
6. Confirm independent secrets, private gate, authentication redirects, no-index headers, production communication locks and daily limits.
7. Confirm zero incremental cost before any write.

Any failed isolation, backup, migration, permission or cost check is a stop condition.

## Migration sequence

1. Put the candidate into a controlled deployment window without deleting records.
2. Capture the pre-change logical backup, storage inventory, migration ledger and health response.
3. Apply `20261201000100_mon009_rcads25_scoring.sql`.
4. Apply `20261201000200_mon010_rcads25_complete_evaluation.sql`.
5. Keep new definitions inactive while database, RLS, privilege and flag-off checks run.
6. Load the authorised Youth and Caregiver definitions and norms from restricted local configuration.
7. Verify definition hashes, version identity, scoring-method identity and fail-closed behaviour.
8. Load dedicated synthetic reference histories and reviewer fixtures. Do not alter curated MON-004 records.
9. Activate only the approved synthetic-evaluation catalogue entries.
10. Deploy the reviewed Worker candidate and record the source SHA and Worker version.

## Mandatory verification

- Migration ledger and schema checks.
- Cumulative pgTAP suite and all application tests.
- RLS, privilege and service-role isolation.
- Youth token expiry, one-use, guardian authority, assent and family RLS exclusion.
- RCADS-25 scoring vectors, missingness, raw and T-score provenance and informant separation.
- SNAP-5 scoring fail closed and no SWAN equivalence.
- Report artifact byte equivalence for unchanged approved reports.
- Goal history, message read receipts and measurement-plan records preserved.
- Clinician, family, youth, teacher, administrator and unapproved-clinician journeys.
- Zero, one and fifty-client fixtures.
- Failed-save recovery, idempotent provisioning and concurrent operations.
- 320 px reflow, 200 percent zoom, keyboard and available automated accessibility checks.
- Private gate, no indexing, health endpoint and dependency audit.

## Hosted acceptance result rules

- Passed requires observation against the hosted candidate and actual persisted services.
- Fixture-only or contract-stub evidence is identified as such and does not establish cross-product acceptance.
- Human usability and screen-reader tasks remain Not tested until performed by people.
- A failed safety, permission, scoring, identity, confidentiality or data-integrity test is a no-go.

## Operational rollback

Do not reverse additive migrations or delete new clinical history in the retained environment.

For a presentation or application defect:

1. Disable the candidate feature flag where applicable.
2. Restore the previous Worker version.
3. Leave additive tables, goal events, read receipts, measurement-plan records and audit history intact.
4. Record the containment event and verify the previous user journey.

For a data or permission defect, stop writes to the affected path, revoke the affected route or definition, preserve evidence, repair forward, and re-run isolation tests. A destructive restore rehearsal belongs only in a disposable database.

## Go criteria

- Product owner approves the deployment window and environment.
- Code review and migration review are complete.
- Existing review sessions are no longer dependent on the unchanged MON-004 environment.
- Backup and recovery evidence is satisfactory.
- No incremental cost or new external communication is introduced.
- Every preflight and mandatory safety test passes.

## No-go criteria

- Uncertain environment identity or cross-product dependency.
- Migration drift or incomplete backup.
- Real or confidential data present.
- RLS, privilege, scoring, token, consent or identity failure.
- Protected wording or licensing material committed outside the approved boundary.
- Need for new expenditure or an unapproved provider change.

## Known limitations

The candidate will not provide SNAP-5 scoring, live SMS proof, primary Navigator connectivity, clinical alerts, paediatric BP centiles, production assurance or the six candidate instruments and clinical methods still awaiting decisions.
