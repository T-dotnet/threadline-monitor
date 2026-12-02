# Goal D4C test results

Date: 28 November 2026

## Passed gates

| Gate | Result |
|---|---|
| Application tests | 36 files, 228 tests passed |
| Coverage | 52.13% statements, 42.01% branches, 40.05% functions, 63.63% lines; enforced thresholds passed |
| Database migrations | 58 cumulative migrations applied to disposable PostgreSQL 17.12 |
| Database tests | 25 pgTAP suites, 647 assertions passed using checksum-pinned pgTAP 1.3.3 |
| Embedded database controls | 15 cumulative D3B and privilege assertions passed |
| TypeScript | `tsc --noEmit` passed |
| Production build | Vite production build passed |
| Security scan | 87 source files plus 11 Goal D and 11 Goal D3 tables passed repository checks |
| Dependency audit | No known production dependency vulnerabilities |
| Phase 0 regression | Node test and Phase 0 validation passed |
| Browser accessibility | 8 of 8 local Chromium cases passed after one contrast remediation |

Database evidence is retained at `output/goal-d4c/database-verification.json`. Browser evidence is retained at `output/goal-d4c/accessibility-browser-verification.json`.

## Functional verification

- School Progress Summary: template version 3 is active for new reports, the internal `school_monitoring_summary` identifier remains, and no migration updates existing review reports or artifact bytes.
- Medication resource completion: authenticated family-only completion, date and actor persistence, clinician visibility, audit event, idempotence and withdrawal boundaries passed code and database checks.
- Teacher supports: scoped teacher invitation, 2,000-character server bound, clinician-only context, safe audit metadata and UI submission order passed.
- FHIR R4: generated Patient identifiers, Questionnaire identity and version, QuestionnaireResponse values, missing states and informant, Observation value and source, and Provenance targets round-tripped semantically.
- Availability: healthy, failure, open, duplicate and resolved synthetic alert paths passed without patient content or external delivery.
- Evaluation metrics: explicit eligible population, denominator, exclusions, missingness, duplicate refusal, protocol version and no-efficacy boundary passed.
- D4A Thread and D3B integration regressions remained within the cumulative application, database, build and security gates.

## Hosted deployment verification

| Check | Result |
|---|---|
| Managed backup | Completed physical backup at `2026-11-27T22:01:29.752Z`; Sydney `ap-southeast-2`; WAL-G enabled; PITR disabled |
| Migration dry run | Exactly `20261128001100_goal_d4c_feature_closure.sql` pending |
| Hosted migration | Applied successfully; remote and local ledgers aligned through `20261128001100` |
| Worker deployment | Version `679a2116-839e-4bed-9745-b0999f5f4675` active at the private workers.dev origin |
| Private gate | Root and `/api/health` return HTTP 401 without access |
| Crawler control | `robots.txt` returns HTTP 200 with `Disallow: /`; protected responses return `X-Robots-Tag: noindex, nofollow` |
| Delivery control | `COMMUNICATION_MODE=synthetic` retained; no external communication sent |
| Worker schedule | Existing `*/15 * * * *` schedule deployed with Thread sync and availability checks |
| Custom domain | Existing Cloudflare zone-authority error 10082 remains; workers.dev deployment succeeded |

The migration is additive. Existing approved report records and artifact bytes were not updated. Rollback remains configuration-first, followed by a reviewed compensating migration if needed. Audit and provenance history must not be purged.

## Unexecuted hosted checks

Authenticated hosted browser verification was not executed because the process has no private-gate password or synthetic account password. No credential was rotated or bypassed.

The fresh 32-check direct SNAP-5 to Monitor live run was not executed because these existing ephemeral values were unavailable: `MONITOR_SUPABASE_URL`, `MONITOR_SUPABASE_ANON_KEY`, `MONITOR_SUPABASE_SERVICE_ROLE_KEY`, `SNAP_SUPABASE_URL`, `SNAP_SUPABASE_SECRET_KEY`, `MONITOR_SOURCE_CONFIG_JSON`, `SNAP_PARTNER_CONFIG_JSON`, `SNAP_RECEIVER_CONFIG_JSON` and `MONITOR_SYNTHETIC_PASSWORD`.

The exact owner action is to make those existing values available to the approved acceptance process through the secure credential-management arrangement, plus the existing private-gate credential for browser verification. Do not paste them into Git, reports or chat. The harness should then be rerun against dedicated QA records, not Priya or another curated showcase patient.

## Build advisory

The production build retains the existing large `fontkit` chunk advisory. The build passes and the chunk is already separated from the initial application shell. No additional architecture or dependency was introduced in Goal D4C.
