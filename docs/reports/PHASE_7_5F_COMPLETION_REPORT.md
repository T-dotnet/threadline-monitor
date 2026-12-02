# Phase 7.5F completion report

Date: 27 November 2026
Scope: Final integrity remediation and MBC functional completion
Data: Synthetic only
Deployment: Private expert demonstrator
Phase 7.6: Not commenced

## Outcome

Phase 7.5F is implemented, migrated and deployed within the authorised synthetic-demonstrator boundary. The work closes the material report-access regression, applies the conservative teacher-information boundary to new submissions, makes care-team withdrawal enforceable, uses the exact teacher notice accepted by the contributor, persists gate failures outside a Worker isolate, withholds unverified centiles, completes the 18 independently identified engineering and user-journey requirements, and strengthens the professional report showcase.

The application remains behind the private Cloudflare gate and genuine Supabase authentication. External communications remain restricted, live HealthLink is disabled, real patient data is prohibited and no additional recurring service or charge was introduced.

## A1 to A9 reconciliation

| Item | Original failure | Underlying cause | Implemented source changes | Behavioural regression evidence | Executed result | Remaining limitation |
|---|---|---|---|---|---|---|
| A1 | A guardian could retrieve a clinician-only approved artifact | Artifact access reused patient access and did not enforce report purpose | Report-level authorisation now checks audience, approval, current clinician relationship, recipient identity, sharing, revocation and suspension | `phase75f_integrity_and_mbc.sql` tests clinician success and guardian, unrelated clinician and suspended-account denial | Passed | Final production information-sharing rules still require specialist approval |
| A2 | A guardian could retrieve an unshared family artifact | Family sharing state was not an individual download authority | Explicit `report_recipient_authorisations` are created at sharing and revoked with reports, relationships and account closure | Positive shared-family and negative unshared, revoked and withdrawn paths | Passed | Existing pre-7.5F shared reports receive a conservative linked-guardian backfill only when still approved and shared |
| A3 | New teacher submission metadata appeared in the family timeline | Submission events had no structured information-scope control | Teacher submissions now create clinician-only timeline events with source context; family projections remain restricted | New teacher invitation, submit, clinician visibility and family invisibility assertions | Passed | Final minor, guardian and teacher policy remains reserved |
| A4 | Care-team consent withdrawal wording exceeded its effect | Withdrawal blocked some optional operations but did not end the subject's relationship access | Withdrawal revokes the subject guardian relationship, individual report grants and future access while retaining records | Grant, verify access, withdraw, then verify patient and report denial | Passed | Statutory access, lawful processing and retention require specialist determination |
| A5 | Displayed teacher notice could differ from the recorded version or hash | Interface and acknowledgement used separate constants | Immutable notice content is returned by the invitation RPC; start requires exact text version and SHA-256 hash | Wrong version and hash fail; exact displayed values succeed and are stored | Passed | Future notice changes require a new immutable version |
| A6 | Gate failures were held only in temporary Worker memory | Per-isolate state did not provide shared enforcement | The existing Durable Object stores failures, window start and block expiry by hashed address bucket | Seventh failure blocks, block survives object re-instantiation, valid attempts remain blocked until expiry | Passed | This is not a distributed anti-abuse service and does not aggregate attackers across source addresses |
| A7 | Historical browser-calculated growth centiles remained visible | Display logic trusted historical fields without authoritative provenance | All current views and new reports require verified server-controlled provenance; raw measurements remain visible | Unit tests deny browser provenance and accept only verified server provenance; live UI visually checked | Passed | Approved historical artifacts are not rewritten; authoritative centile methodology remains gated |
| A8 | Behavioural database evidence was too narrow | Most prior assertions checked structure rather than authorised outcomes | Added 38 Phase 7.5F positive and negative behavioural assertions and retained all earlier suites | Clean PostgreSQL 16.11 run of 15 files and 335 assertions | Passed | It is not a penetration test or production restoration exercise |
| A9 | Benchmark and report evidence overstated completeness or lacked showcase depth | Prior classifications and persisted report data did not evidence the identified journeys | Reconciled all 269 rows, completed 18 rows, updated report renderer and produced short and complex examples | Register count validation, report unit tests, searchable PDF checks and visual inspection of every complex-report page | Passed | Independent re-verification and specialist release approval remain external |

## Core MBC functionality

All ten identified core MBC requirements now have an implemented ordinary workflow and executed evidence:

- 05.05 records dated clinician-directed treatment cessation, reason, source and retained history without making a recommendation.
- 05.15 labels exact compatible measurement baselines and preserves instrument, version, scoring, informant and individual-rater identity.
- 05.16 distinguishes pre-treatment tolerability observations from later observations without inferring medication causality.
- 05.17 identifies dated pre-treatment physical records and retains raw-value provenance.
- 06.16 presents repeated tolerability categories by symptom and informant, with not-known values retained but not numerically plotted.
- 07.05 exposes factual medication state and latest dose-change context for each measurement date.
- 07.08 draws separate systolic and diastolic histories without thresholds or automated interpretation.
- 07.09 provides a compact tolerability visual history with response-category and missing-data controls.
- 07.16 compares only with an exact compatible clinician-confirmed baseline.
- 14.02 shows clinician-configured physical monitoring as recorded, outstanding or not scheduled.

## Remaining achievable requirements

The eight additional user-journey and engineering rows are complete within their approved boundaries:

| Requirement | Disposition |
|---|---|
| 01.11 and 12.14 | Synthetic PDF or text originals can be preserved with classification, source date, filename, checksum, provenance, duplicate prevention and clinician-only retrieval. |
| 02.09 | Other services involved are recorded in the existing care workflow. |
| 04.12 | School-holiday and literacy-support context, due-date extension and assisted child completion are available without a new module. |
| 05.10 and 05.11 | Psychoeducation and parent-training activity are recorded as reported events, not generated recommendations. |
| 13.07 | Closure records custody for all patient relationships, revokes report grants and preserves unresolved lawful-disposition decisions. |
| 14.07 | Account-free teacher collection remains scoped to one form. Child assent, sharing acknowledgement and assistance are recorded. Family access remains authenticated and patient scoped. |

## Professional reports

The Phase 7.5F renderer is `phase75f-v1`. New approval snapshots, audit events and immutable artifacts must agree on that version.

Four searchable synthetic examples were generated from the persisted Priya report snapshot:

- `PRIYA_CLINICAL_REVIEW_REPORT_COMPLEX.pdf`
- `PRIYA_FAMILY_REVIEW_SUMMARY_COMPLEX.pdf`
- `PRIYA_CLINICAL_REVIEW_REPORT_SHORT.pdf`
- `PRIYA_FAMILY_REVIEW_SUMMARY_SHORT.pdf`

The complex clinician example contains actual synthetic reviewing clinician, author and approver names, compatible measurement charts, medication history, treatment changes, physical health, blood-pressure history, tolerability, goals, clinician findings, agreed actions, relevant citations and immutable provenance. The evidence section is omitted when no evidence exists and is populated only with a governed reference snapshot. Every page of the complex clinical and family examples was rendered to PNG and visually inspected. No overlap, clipping or empty promised evidence section was observed.

The examples are evidence renders. New live approved artifacts remain bound only through the approval transaction and are not silently regenerated from historical content.

## Embedded Science

All 15 contextual explanations remain present and `in_review`. Phase 7.5F reconciles the explanations for raw growth measurements, pre-treatment context, blood-pressure history and medication context. The content remains general education, uses must-not-say boundaries and does not generate patient-specific significance, treatment advice or causal claims.

## Verification

| Gate | Result |
|---|---|
| Application tests | 21 files, 119 tests passed |
| Database tests | 15 suites, 335 assertions passed on PostgreSQL 16.11 |
| Phase 7.5F database assertions | 38 behavioural assertions passed |
| TypeScript | `tsc --noEmit` passed |
| Production build | Passed |
| Repository quality gate | Passed |
| Production dependency audit | 0 known vulnerabilities across 22 production dependencies |
| Coverage | Statements 47.42%, branches 35.12%, functions 33.33%, lines 57.81% |
| PDF verification | A4, searchable text, 6-page complex clinical report and 2-page complex family summary visually inspected |
| Private gate | Unauthenticated root returned 401 |
| Indexing protection | `robots.txt` disallows all and responses contain `X-Robots-Tag: noindex, nofollow` |
| Live clinician workflow | Priya trajectories, medication context, withheld centiles, pre-treatment physical context, blood-pressure history, monitoring completeness and document controls visually verified against live services |

The exact owner-supplied Python reproduction drivers could not execute on this Windows host because no Python runtime is installed. Their reported failure cases were reproduced as clean-database PgTAP behavioural assertions and executed successfully. This is recorded as an evidence-method limitation and is not represented as execution of the original Python files.

## Benchmark reconciliation

All 269 canonical rows remain present. The 18 challenged achievable rows moved only after implementation and verification.

| Status | Count |
|---|---:|
| Verified | 141 |
| Partial | 46 |
| Not started | 27 |
| Excluded | 33 |
| Decision required | 12 |
| Deferred | 9 |
| Blocked | 1 |
| Total | 269 |

Applicable synthetic-demonstrator MBC parity is materially stronger for longitudinal measurement, treatment context, tolerability, physical monitoring, reporting and family or external contribution. Monitor does not claim full commercial parity with ADMiRE or Zendra because licensed instrument breadth, specialist release gates, production operations and live integrations remain open. Functional parity remains an engineering direction, not a claim of clinical equivalence or product validation.

## Strategic differentiators

- Radical Simplicity: all additions use the existing Measures, Care and Profile sections with compact summaries and progressive disclosure. No top-level navigation was added.
- Embedded Science: contextual explanations, compatible-series rules, calculation provenance, citation snapshots and must-not-say boundaries remain explicit and governed.
- Connected Ecosystem: instrument-independent contracts, evidence snapshots and the independent SNAP-5 adapter boundary are preserved without adding a live dependency.
- Seamless Integration: immutable reports, structured exports and provider-independent messaging objects remain ready for later authorised adapters while Monitor continues standalone.

## Deployment

- Private URL: `https://threadline-monitor-private.oliver-136.workers.dev`
- Implementation commit: `766445ade55e6efdca5be67c8b7e393b933097b8`
- Worker version: `4f0d6c47-7a13-4978-a4b9-4bf39c384efd` (version 51)
- Database migration: `20261127000800_phase75f_integrity_and_mbc.sql`
- Data mode: synthetic only
- External communication: none sent
- Additional recurring charge: none

The Worker and assets deployed successfully. The custom-domain trigger remains unresolved because Cloudflare cannot infer the authoritative zone for `monitor.threadline.com.au` from the current account configuration. This did not block the workers.dev deployment.

## Remaining dependencies

1. Independent re-verification of Phase 7.5F, including execution of the original Python reproduction harness in a suitable isolated environment.
2. Specialist clinical, regulatory, legal, privacy, child-safeguarding, evidence-review, accessibility and instrument-licensing decisions recorded in the decision register.
3. Appointment of clinical, safety, privacy, incident, support and evidence-review owners.
4. Approval of an authoritative growth-reference methodology before any centile release.
5. A production document-malware scanning, storage and retention design before removing the synthetic-only document boundary.
6. Formal PDF/UA assessment if required for production.
7. Formal Sonar service provisioning if the owner authorises external source processing. The enforced repository quality gate is not a Sonar result.
8. Cloudflare zone authority or delegation for `monitor.threadline.com.au`.
9. Live communications, HealthLink, SNAP-5, Navigator and research integrations remain separately gated.

Phase 7.6 has not commenced.
