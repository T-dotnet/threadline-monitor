# Phase 7.5B security and access verification

Date: 27 November 2026
Scope: independent Monitor project, synthetic records only
Status: internally verified, independent re-verification pending

## Controls verified against the live independent service

| Control | Negative case | Legitimate case | Result |
| --- | --- | --- | --- |
| Structured export consent | Export after withdrawal returns `current structured export authorisation is required`. | Export succeeds before withdrawal and after a new grant. | Passed |
| Questionnaire sharing | Withdrawal revokes the outstanding teacher invitation. | A current, authorised invitation can be accepted once. | Passed |
| Restricted teacher information | Family queries return zero teacher sessions and results; family export contains no teacher responses. | Authorised clinician access remains available. | Passed |
| Teacher participation | Missing or obsolete notice acknowledgement is rejected. | Current version and content hash are recorded. | Passed |
| Observation dates | A 2001 observation date is rejected as outside the permitted collection period. | A current valid date is accepted. | Passed |
| Physical health derived values | Browser-supplied age and centiles are ignored. | Server stores age 115.285 months and BMI 45.92 for the synthetic boundary case. | Passed |
| Database scoring | Invalid and unsupported definitions remain controlled. | Production SQL scorer returned SWAN domain means 0 and 0 with answered counts 9 and 9. | Passed |
| Professional verification | Confirmation without source name and reference is rejected. | Complete verification snapshots preserve checked identity and authority. | Passed |
| Report approval | Reapproval cannot overwrite an approved version or silently replace attribution. | Version 4 amendments preserve hashes, actual approver and prior version relationships. | Passed |
| External delivery | Production delivery locks remain enabled. | Synthetic delivery records remain testable. | Passed, no external delivery |

Machine-readable evidence is in `output/phase75b/live-verification.json` and `output/phase75b/report-amendments.json`.

## Defence in depth

- The private demonstration gate limits casual web access and has Worker-side rate limiting.
- Supabase authentication, verified identity, account state, professional approval, patient relationships and RLS remain independently enforced.
- Public self-registration cannot establish a patient relationship without a current, single-use invitation and required authority.
- Suspended accounts are rejected by protected database functions.
- Service-role and privileged credentials are not shipped to browser clients.
- Family export filtering is performed inside the database function, not only in the interface.
- Communications remain provider-locked and test delivery remains restricted.

## Verification limitations

- This was authorised synthetic-service verification, not an intrusive penetration test.
- The 34-check PgTAP suite in `supabase/tests/phase75b_independent_assurance.sql` was authored but not executed because no isolated local PostgreSQL or Docker runtime was available. Independent assurance should execute it before closure.
- Direct production platform configuration should be rechecked by an independent reviewer using the project dashboard and least-privilege test accounts.
- Final child, guardian, teacher, retention and clinical safety policies remain specialist decisions.
