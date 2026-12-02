# Goal D2.1 completion report

Date: 27 November 2026

## Completion status

Goal D2.1 is complete within the authorised private synthetic-demonstrator boundary.

- Starting remote main: `bd576f11fa60f460b19a7c7a770a936e6c6ba72f`
- Implementation commit: `3894a879078c250041a140cd680ab5b141f66c88`
- Deployed Worker version: `07690ae8-cb7e-4b4d-aaa8-94b80e8d7a2f`
- Private URL: `https://threadline-monitor-private.oliver-136.workers.dev`
- Supabase project: `qpgapsftokybjthwlmrb`, Oceania Sydney
- Historical freeze tag and commit: preserved unchanged

Goal D3 and Goal E have not commenced. The Expert Review Guide was not changed.

## Implemented functionality

1. Reconciled the final Embedded Science v1.1.2 inventory into governed, persistent tables without overwriting newer cumulative behaviour.
2. Added versioned reference-dataset and methodology records with RLS, read-only client access and audited migration provenance.
3. Verified the pinned CDC source files and selected linear age interpolation for stature, weight, BMI and extended BMI.
4. Replaced the active RCH heart-rate guide with verified NHANES 1999-2008 grouped percentile comparisons. Fleming is comparator-only.
5. Added structural AAP table lookup and refusal tests without loading restricted table values.
6. Added controlled scientific-integrity utilities for complete-response PROMIS readiness, WFIRS-P response-state separation, compatible raw differences and numerical uncertainty calculations.
7. Corrected extreme normal-tail numerical precision after CDC-B-03 identified a reproducible defect.
8. Added prominent independent-family and child safety boundaries while preserving default-screen simplicity.
9. Reconciled the canonical benchmark, the remaining backlog, 21 approved product decisions, reference register, decision log and IP provenance register.

## Scientific inventory

| Inventory item | Result |
|---|---:|
| Numbered contextual explanations | 26 |
| Supplied reference records reconciled | 19 |
| Supplied evidence mappings reconciled | 43 |
| Cumulative live evidence mappings | 109 |
| Family and child content records | 14 |
| New expert questions | 22, CEQ-18 through CEQ-39 |
| Existing explanation amendments | 23 |
| Preserved original test vectors | 40 |
| Additional acceptance tests | 31 |
| Alternative methodology examples | 1 |

Scientific review and clinical activation remain separate. All new content is pending expert review and not activated for real-world clinical use.

## Verification

| Gate | Result |
|---|---|
| Automated tests | 30 files, 184 tests passed |
| Coverage | 50.36% statements, 40.16% branches, 36.75% functions, 61.88% lines |
| TypeScript and production build | Passed |
| Security check | Passed for 78 source files and 11 Goal D RLS tables |
| Phase 0 validation | Passed |
| Production dependency audit | No known vulnerabilities |
| Hosted migration | Applied successfully |
| Hosted authenticated scientific-data verification | Passed, read-only |
| Private gate | Unauthenticated application and health requests return 401 |
| Crawler protection | `robots.txt` disallows all and responses return `X-Robots-Tag: noindex, nofollow` |
| Production communications | Remain locked in `synthetic` mode; no external message sent |

The added pgTAP file was not run locally because a local PostgreSQL or Docker runtime is unavailable. The migration parsed and applied to hosted PostgreSQL, and the relevant live RLS and catalogue assertions passed through authenticated Supabase clients. No pgTAP execution is claimed.

## Backup and recovery basis

A read-only Supabase CLI check after deployment confirmed two completed physical backups in Oceania Sydney:

- 26 November 2026 at 22:01:34 UTC
- 25 November 2026 at 22:28:32 UTC

The latest backup completed before the Goal D2.1 migration and was under 24 hours old. The previously verified isolated restoration procedure remains the recovery evidence. No additional service or charge was introduced.

## Benchmark

No status was inflated and no exclusion was added.

| Status | Count |
|---|---:|
| Verified | 187 |
| Partial | 43 |
| Not started | 1 |
| Excluded | 33 |
| Decision required | 2 |
| Deferred | 2 |
| Blocked | 1 |
| Total | 269 |

Explicit review results:

- 06.11 remains Decision required because physical-parameter visual flags need a clinical safety policy, regulatory assessment and approved thresholds.
- 10.15 remains Decision required because Monitor makes no outcome-effectiveness claim and engineering cannot choose one.
- 13.13 remains Not started because no formal clinical safety owner has been appointed.
- 03.11, 06.09, 07.04 and 15.13 remain Partial for the exact rights, data, clinical approval or evaluation dependencies recorded in the backlog.

## Strategic differentiators

| Differentiator | Goal D2.1 support |
|---|---|
| Radical simplicity | New science is delivered through concise default wording and progressive disclosure. No extra primary navigation or default dashboard complexity was added. |
| SNAP-5 ecosystem | Instrument-independent scoring and exchange boundaries remain ready, while SNAP-5 stays separate and unavailable until its authoritative definition and rights are supplied. |
| Research-led innovation | Dataset, method, explanation and question records are versioned. Measurement reliability is recorded as a proposed research question, not a partnership claim. |
| Seamless interoperability | Original values, method versions, provenance and compatible-series identities remain exportable and traceable. No unsupported partner integration was added. |

## Deployment result

The Worker assets and workers.dev trigger deployed successfully. Cloudflare again returned error 10082 for `monitor.threadline.com.au` because the deployment account cannot infer the authoritative parent zone. Successful Worker changes were retained. This known external dependency does not affect the private workers.dev route.

The post-deployment unauthenticated checks confirmed HTTPS, HSTS, private no-store responses, restrictive CSP, frame denial, no-index headers and crawler blocking.

## Communications and cost controls

No external email or SMS was sent. Provider mode remains `synthetic`. The application limits remain 25 email and 5 single-unit SMS attempts per Australia/Sydney day, including failures and retries. No expenditure or recurring service was added.

Exact owner procedures for the custom domain, verified test recipients, Monitor allowlist, email sender, Australian SMS sender registration and restricted-test rollback are in `GOAL_D2_1_OWNER_ACTIONS.md`.

## Evidence package

- `GOAL_D2_1_SCIENTIFIC_RECONCILIATION.md`
- `GOAL_D2_1_REFERENCE_METHOD_REGISTER.md`
- `GOAL_D2_1_INSTRUMENT_SCORING_MATRIX.md`
- `GOAL_D2_1_TEST_RESULTS.md`
- `GOAL_D2_1_BENCHMARK_DELTA.csv`
- `GOAL_D2_1_REMAINING_REQUIREMENT_BACKLOG.csv`
- `GOAL_D2_1_DECISION_DISPOSITION.md`
- `GOAL_D2_1_OWNER_ACTIONS.md`
- `output/goal-d2-1/live-verification.json`
- `docs/screenshots/goal-d2-1/`

## Known limitations and outstanding decisions

1. Formal clinical safety, scientific-review, licensing and regulatory owners remain unappointed.
2. CDC and NHANES require Australian clinical endorsement before real-world use.
3. AAP table reproduction permission and pairing policy remain unresolved.
4. PROMIS, RCADS-25, SDQ, SNAP-5, CSHQ and Pittsburgh content or scoring remain gated as recorded in the instrument matrix.
5. WFIRS-P minimum completion, younger-child suitability and interpretive thresholds remain unapproved.
6. The custom domain requires parent-zone authority.
7. Controlled external email and SMS evidence requires named, verified recipients and confirmed sender identities.
8. Formal independent security, accessibility and clinical assurance remain pre-release gates.

Threadline Monitor remains a private synthetic demonstrator. It is not clinically approved and is not suitable for patient care or commercial release.
