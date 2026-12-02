# Phase 7.5B decision register

Status: release decisions recorded 27 November 2026. Phase 7.6 is not authorised.

## Release decisions

| ID | Decision | Status | Release effect |
| --- | --- | --- | --- |
| P75B-01 | Treat all independent findings as pending independent re-verification after internal remediation. | Accepted | No finding is described as independently closed. |
| P75B-02 | Enforce purpose-specific consent at the database boundary for future structured export, questionnaire sharing and new care relationships. | Accepted | Withdrawal blocks future optional operations but does not delete the clinical record. |
| P75B-03 | Restrict raw teacher sessions, responses and results from family access in the interim synthetic configuration. | Accepted interim safeguard | Production child, guardian and teacher access rules still require specialist review. |
| P75B-04 | Require verified identity, an authorised invitation, current consent and single-use acceptance before a family relationship is established. | Accepted | Direct email matching no longer grants patient access. |
| P75B-05 | Store server-derived age and BMI, ignore browser-supplied derived growth values and mark reference calculations unavailable when not independently validated. | Accepted | Valid raw measurements are retained. Authoritative CDC centiles remain a clinical release dependency. |
| P75B-06 | Separate measurement trajectories by instrument, version, scoring method, domain, informant and individual rater. | Accepted | Incompatible results and different teachers are never connected. |
| P75B-07 | Preserve approved report content and source hashes, actual attribution, approval time and immutable version relationships. | Accepted | Corrected synthetic reports are new amendments. Earlier versions remain auditable. |
| P75B-08 | Revert the unapproved exclusions for requirements 11.06, 11.10 and 11.15 to Not started. | Accepted | Product owner approval remains necessary before any permanent exclusion or implementation. |
| P75B-09 | Keep the private gate, application authentication, RLS and service controls as independent layers. | Accepted | The gate is not relied on as the patient-data security boundary. |
| P75B-10 | Do not activate communications, live integration, real data or clinical use. | Accepted | No external communication was sent and no new charge was incurred. |

## Reserved specialist decisions

| Priority | Decision | Required owner | Current safeguard |
| --- | --- | --- | --- |
| P0 | Final regulatory classification and intended purpose | Regulatory specialist and product owner | Synthetic demonstrator statements and no real clinical use |
| P0 | Production child and adolescent consent, restricted-information and disputed-guardian rules | Privacy, legal and clinical owners | Clinician-only raw teacher data and current-consent checks |
| P0 | Definitive retention, custody and lawful disposition schedule | Privacy and legal owners | Auditable closure and custody events without destructive deletion |
| P0 | Instrument licensing and production clinical configurations | Clinical and licensing owners | Only approved definitions may activate |
| P0 | Formal clinical ownership and final age boundaries | Product owner and clinical owner | No imposed 5 to 14 boundary |
| P1 | Authoritative CDC reference calculation release | Clinical and calculation reviewers | Raw data retained; unvalidated centiles not stored as authoritative |
| P1 | Autonomous safety routing | Clinical safety owner | Emergency information only, no automated triage |
| P1 | Isolated PostgreSQL execution of the 34-check PgTAP suite | Independent assurance reviewer | SQL suite is committed but not represented as executed |
