# Demonstration data integrity

Status: mandatory for the frozen private synthetic demonstrator from 27 November 2026.

## Dataset roles

- Priya is the flagship longitudinal demonstration patient. Her current clinical views must remain coherent, plausible and suitable for clinician and family review demonstrations.
- QA Regression is the default synthetic patient for repeated, extreme, malformed, duplicate, failure-path and boundary-condition tests.
- Other named synthetic fixtures retain their documented journey purpose. They must not silently become general regression targets.

## Permanent rules

1. Never use real patient data.
2. Do not write repetitive, extreme or intentionally invalid test values into Priya's current record.
3. Prefer transaction-rolled-back database fixtures, isolated local databases or the QA Regression patient for service tests.
4. If a test artifact reaches a flagship record, retain the source and apply an authorised correction status or correction record. Do not delete or rewrite clinical history, audit history or approved artifacts.
5. Current application views, new source snapshots and new reports must exclude records marked entered in error, duplicate or test artifact.
6. Approved reports remain immutable. A corrected report is a new governed artifact and the earlier artifact is revoked or superseded with a reason.
7. Preserve original dates, source attribution, informant identity, rater identity and correction provenance.
8. Do not treat a test correction as evidence of clinical review or professional verification.

## Verification before a demonstration release

- Confirm Priya has no active repeated extreme physical values.
- Confirm corrected measurement results remain auditable and do not appear in current trajectories or newly generated reports.
- Confirm the family account can retrieve only approved, shared family artifacts.
- Confirm clinician artifacts remain clinician-only.
- Generate report examples through the normal persisted review, approval, artifact and sharing workflow.
- Record exact report identifiers, renderer version and SHA-256 checksums in machine-readable verification output.

## Phase 7.5G correction record

Four synthetic 90 kg physical records are retained with `entered_in_error` status. Thirteen measurement results are retained with duplicate or test-artifact correction records. Seven coherent measurement results and three valid physical records remain current for Priya. The replacement clinician and family reports were generated from this corrected view.
