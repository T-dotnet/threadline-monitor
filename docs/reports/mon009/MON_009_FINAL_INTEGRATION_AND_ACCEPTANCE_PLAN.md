# MON-009 Recommended Final Integration and Acceptance Plan

## Objective

Combine accepted MON-009 capability with Dan's UX findings, Ken's independent QA findings and product-owner decisions without interrupting the retained MON-004 evaluation candidate.

## Sequence

1. Complete Dan and Ken's independent reviews against the unchanged MON-004 environment.
2. Triage findings into defects, design recommendations, clinical decisions and non-blocking future work.
3. Obtain Dave's decisions from the Clinical Design Decisions Paper and confirm the RCADS-25 permission boundary for named expert participants.
4. Review the MON-009 branch and restricted definition manifest. Keep questionnaire wording and norm tables outside Git.
5. Create the final candidate branch from the latest accepted engineering baseline. Apply accepted MON-009 changes and accepted review remediations as separately reviewable commits.
6. Build a disposable or retained isolated synthetic candidate. Back up the database and record migration checksums first.
7. Apply the additive RCADS-25 engine migration. Run database, RLS, privilege and flag-off checks before loading any definition.
8. Stage the two RCADS-25 definitions as inactive. Confirm that ordinary users cannot read or start them.
9. If clinical, permission and product gates are recorded, activate RCADS-25 for the isolated synthetic environment only. Otherwise continue evaluation without activation.
10. Run Youth and Caregiver scoring, missingness, longitudinal separation, source-provenance, unauthorised-access and safeguarding-boundary acceptance.
11. Re-run SNAP-5 integration acceptance without deriving scores. Confirm SWAN remains historically and visually distinct.
12. Run cumulative application, database, coverage, build, dependency, security, accessibility and role-isolation checks.
13. Complete product-owner acceptance and independent QA. Human usability tasks remain Not tested until actual participants complete them.
14. Capture definitive screenshots and reports only after the final candidate is accepted.
15. Promote to the primary environment only under separate authority with backup, rollback, support coverage and communication controls confirmed.

## Rollback and containment

The migration is additive. Safe operational rollback uses forward containment:

- set RCADS-25 definitions inactive;
- set catalogue availability to unavailable;
- stop new sessions;
- retain definitions, responses, scores, audit records and provenance;
- deploy the last accepted application version; and
- investigate before any further activation.

Deleting definition, response or result history is not an operational rollback. Destructive down-migration is permitted only in a disposable database rehearsal.

## Stop conditions

Stop the affected package if any of the following occurs:

- permission evidence does not cover the intended participants or use;
- scoring differs from an authoritative example;
- raw and T-scores cannot be distinguished;
- parent and child records are combined;
- missing responses are treated as zero;
- remote youth access bypasses the approved participation boundary;
- RLS or privilege isolation fails;
- historical SWAN identity or provenance changes;
- a curated evaluation record would be modified; or
- deployment would interrupt Dan or Ken.

Independent work such as documentation, static tests and restricted local validation may continue when another package is blocked.

## Acceptance evidence required

- exact source commit and migration checksums;
- definition and source checksums without protected content;
- authoritative scoring example results;
- RLS and privilege evidence;
- raw and T-score screenshots for separate informants;
- explicit missingness and resume evidence;
- SNAP-5 response-only provenance evidence;
- flag-off and containment evidence;
- product-owner, clinical and permission decisions; and
- independent QA and human UX results.
