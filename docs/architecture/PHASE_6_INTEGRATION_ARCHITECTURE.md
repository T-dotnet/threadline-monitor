# Phase 6 integration architecture

## Boundary

Monitor remains the independent system of record for imported snapshots and outbound message evidence. Every adapter has the same boundary: validate a versioned contract, preview an explicit patient or recipient match, confirm authority, persist an immutable source snapshot, execute through a replaceable provider port, record outcome and audit the actor.

No adapter accesses a reference product database. No Phase 6 transport makes an external network request.

## Measurement exchange

Measurement Exchange 1.0 preserves the source record and version, exact patient namespace, sharing-authorisation reference, instrument identity and definition hash, original response states, informant identity, dates and scoring provenance. Imports are idempotent on source system, source record and source version. Baseline establishment remains a separate clinician decision.

## Synthetic Secure Messaging

The clinician opens an approved clinical report and progressively discloses Secure Messaging. The application searches an internal synthetic directory, confirms one recipient, regenerates the approved report PDF, constructs an internal REF^I12-shaped snapshot, validates required fields and conservative size limits, and persists a ready message. A synthetic transport function records one of the governed test outcomes.

The data model pins the report and version, amendment lineage, recipient snapshot, message identifier, PDF digest, sizes, immutable attempt evidence and at most one final acknowledgement. Duplicate preparation returns the existing record. Retries are limited to three total attempts and are available only after a retry-required outcome.

Status semantics:

| Status | Meaning |
|---|---|
| Ready | Internally prepared and validated, not transmitted |
| Submitted | Synthetic transport accepted the submission step |
| Awaiting acknowledgement | No acknowledgement recorded; delivery cannot be assumed |
| Import confirmed | Synthetic receiving system returned AA and accepted responsibility for import, not human review |
| Failed | Terminal synthetic validation, recipient or negative acknowledgement outcome |
| Retry required | Temporary synthetic transport failure and controlled retry is available |
| Cancelled | Clinician cancelled a non-terminal synthetic message with a reason |

Live HealthLink directory, connectivity, UAT, compliance testing, commercial agreement and production provisioning remain Phase 9.2.
