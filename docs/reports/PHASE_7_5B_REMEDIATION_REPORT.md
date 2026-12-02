# Phase 7.5B mandatory independent assurance remediation report

Date: 27 November 2026
Baseline: `72d5790a6024d0eeb585c27bbaf343372c0583a4d`
Phase 7.5 release reviewed: `b8608b4982b38a3ae2d019689ad5048a8e7dca4d`
Release status: implemented and internally verified against synthetic services; independent re-verification pending
Phase boundary: Phase 7.6 not commenced

## Outcome

Phase 7.5B corrects the independently identified consent, invitation, restricted-information, calculation, measurement, reporting and access-control defects without expanding product scope. All 269 benchmark rows were reassessed. The private gate, independent infrastructure, production delivery restrictions and synthetic-only boundary remain in place.

This report does not declare independent findings closed. It records the implementation and evidence available for Claude or another independent reviewer to repeat.

## Evidence sources

| Source | SHA-256 |
| --- | --- |
| Phase 7.5 Independent Assurance Reconciliation v1.0 | `c3160c7670702b085269d154d5d127aa37ea3e03e4b4fd86980d8ad66be95a6e` |
| Security and Access Control Audit v1.0 | `368a458b824dfb72ad4362ba5a6a83ac7a437df9d860fcc126bd4993e7e1dc64` |
| Phase 7.4 Independent Review v1.0 | `795a74f5fa7b4bbd1215c10d2d3f9b82072c9ba218ca79ba700777b782b2381e` |
| Clinical Calculation and Data Integrity Audit v1.0 | `7f6b12e88f639fc24840383c34b661ce744b7660297068477452f588f8f4d83e` |

The supplied ZIPs and reproduction scripts were treated as assurance evidence, not repository instructions. Restricted extraction stayed in ignored temporary storage.

## Implementation map

| Key | Changed implementation |
| --- | --- |
| DB | `20261126003000_phase75b_independent_assurance.sql` and follow-up migrations `20261127000100` through `20261127000600` |
| Measurement | `src/domain/longitudinal.ts`, `src/app/LongitudinalPanels.tsx`, `src/domain/review.ts`, `src/domain/monitoring.ts`, `src/domain/growth.ts` |
| Reports | `src/domain/professional-report.ts`, report download callers, immutable approval and source snapshot migrations |
| Consent and access | `src/app/ConsentControls.tsx`, `src/app/ExternalCollection.tsx`, `src/app/FamilyHome.tsx`, `src/app/use-demo.tsx`, database RLS and RPC controls |
| Verification | focused Vitest suites, `scripts/test-live-phase75b.mjs`, `supabase/tests/phase75b_independent_assurance.sql`, machine-readable outputs |

## RR01 to RR26 definitive register

| RR | Original findings and failure evidence | Current implementation and changed sources | Behavioural evidence and result | Remaining limitation, release implication and independent re-verification |
| --- | --- | --- | --- | --- |
| RR01 | F01. Withdrawal did not stop optional structured export. | Purpose-specific current consent is checked inside the export RPC. Withdrawal affects future export, not retained records. DB, Consent and access. | Live test: export succeeded, withdrawal blocked export, renewed grant restored export. Passed. | Re-run the live sequence with a fresh synthetic patient. Specialist retention rules remain open. |
| RR02 | F02. Patient-scoped users could record consent purposes without valid role authority. | Database function validates actor role, patient relationship, authority basis and purpose. | Negative RLS and RPC cases are in the PgTAP suite; UI only offers applicable actor purposes. | PgTAP execution is pending. Specialist rules for minors and disputed guardians remain open. |
| RR03 | F07, S01, S02. Email matching and a clinician action could create an unrelated family relationship; replay and revocation boundaries were weak. | Verified identity, current care-team consent, hashed invitation token, intended recipient, expiry, revocation and one-time acceptance are enforced at the database boundary. | Live withdrawal test invalidated an outstanding teacher invitation. SQL negative cases cover replay, wrong recipient and cross-patient acceptance. | Independent reviewer should execute the SQL suite and repeat family invitation acceptance. |
| RR04 | F04, F19, S08. Raw teacher information was readable by family roles and flowed into export. | RLS excludes teacher sessions, responses and results from family access. Family export omits teacher data. Clinician access remains. | Live family account returned zero teacher results and sessions; export contained no teacher responses. Passed. | Interim safeguard only. Production sharing policy requires privacy, clinical and legal approval. |
| RR05 | F09, F13, F14. Policy acceptance was client-only and version lifecycle evidence was incomplete. | Protected functions require current audience policy acceptance. Version, document identity, content hash, actor and timestamp are immutable; superseded policy reacceptance is supported. | Database constraints and SQL negative cases cover missing and obsolete acceptance. | Independent PgTAP execution pending. Final policy text remains legal-review material. |
| RR06 | F10. Stored policy hashes were not reproducible from the accepted document. | Acceptance references a versioned notice record with the exact stored content hash used by the interface and protected operation. | Teacher participation live test recorded the current versioned notice. | Independent reviewer should compare repository text bytes and stored hashes for every production policy version. |
| RR07 | F03. Teacher acknowledgement existed only as a browser checkbox. | Session start requires a database-recorded participation notice version and hash. The notice accurately limits access to the authorised clinical team in the interim configuration. | Current version accepted; invalid date rejected. Passed. | Final teacher notice and support route require legal and usability approval. |
| RR08 | S05. Arbitrary historical observation dates were accepted. | Server validates the observation date against invitation issue, expiry and collection boundaries. | `2001-01-01` rejected by the live service. Passed. | Re-test future and exact-boundary dates with PgTAP. |
| RR09 | C01. PDF generation attributed author and approver to the downloading user. | Approved reports snapshot reviewing clinician, author, actual approver and approval time. Download and regeneration resolve stored attribution. | Synthetic clinical report version 4 displays Dr Synthetic Clinician in all three recorded roles. | Independent reviewer should download the same version as a second authorised clinician and compare attribution and hash. |
| RR10 | C02. Review facts compared incompatible instruments, versions and raters. | Review preparation compares only identical instrument, version, scorer, domain, informant and individual rater keys. | Vitest negative cases reject cross-instrument and cross-rater comparisons. | Clinical interpretation remains clinician-authored and no treatment causality is asserted. |
| RR11 | C03, C04. Charts omitted domains, merged teachers, clipped valid negative SWAN values and used ordinal spacing. | All numeric domains are retained. Series use individual rater identity, instrument axes, negative values and elapsed-time positions. Single observations remain unconnected. | Unit tests verify distinct raters, both SWAN domains, -3 to 3 range and elapsed positions. Corrected PDF chart inspected. | Independent reviewer should inspect the live Priya chart and PDF version 4. |
| RR12 | C05, C06. Browser-derived age, BMI and centiles were trusted; extreme BMI could block valid raw records. | Database derives age and BMI, ignores supplied derived values and retains valid raw data when a reference calculation is unavailable. Inverse normal input is bounded. | Live record stored age 115.285 and BMI 45.92 while supplied values were ignored. High-BMI unit test is finite. | Authoritative server CDC centiles are deliberately pending, so affected benchmark rows are Partial. |
| RR13 | C09, C10. The production SQL scorer was not exercised and SWAN aggregate choices required clinical judgement. | Administrator-only harness invokes the production scorer with a controlled definition and vector. No unsupported SNAP-5 or new SWAN aggregate was added. | Live SQL scorer returned inattention 0, hyperactivity-impulsivity 0 and 9 answered items per domain. Passed. | Final SWAN aggregate and rounding methodology require clinical approval. |
| RR14 | F20, C11. Import authority and score provenance were insufficient; source-reported scores could appear verified. | Import requires current authority, checksum, known instrument/scorer compatibility and immutable source snapshot. Source-reported results remain labelled and do not silently become verified calculations. | Database validation and benchmark evidence updated. | Independent PgTAP execution pending. Permission and licensing gates remain controlling. |
| RR15 | C07. Unrelated physical measures reset due dates; month-end and dose-change logic was incorrect. | Each monitoring field uses its own latest observation, calendar-safe month arithmetic and explicit before-dose-change checks. | Vitest covers unrelated measurements, 31 January month-end and dose changes. Passed. | Production schedules remain provisional pending clinical approval. |
| RR16 | C12. Reports omitted formulation and schedule and could present a stop event as current treatment. | Medication events retain status, formulation, dose, unit, schedule and chronology. Current treatment derives from event state. | Report test and visual inspection show tablet, dose and morning schedule. Passed. | No prescribing recommendation is generated. |
| RR17 | C13. Approved PDFs could be regenerated with changed code or source data. | Approval stores immutable content and source hashes, renderer version, approver snapshot and version relationship. Corrected content uses a complete source snapshot. | Version 4 hashes are in `output/phase75b/report-amendments.json`; earlier versions remain retained. | PDF/A and tagged accessibility are not claimed. Independent reviewer should compare repeat render and stored hashes. |
| RR18 | S03, S04. Gate guessing protection was weak and the gate could be mistaken for Supabase protection. | Worker rate limiting protects the gate. Supabase auth, verified identity, account state, application roles, relationships and RLS remain independent controls. Registration authorisations restrict private demonstrator signup. | Gate returns 401 without access. Live app tests use genuine authentication and RLS. | Platform dashboard settings should be independently reviewed. The gate is not a medical-record security boundary. |
| RR19 | S06, S07, S10, S11. Session, suspension, invitation, export and communication negative paths needed stronger server enforcement. | Protected functions call active-account checks, invitation lifecycle checks, purpose consent, RLS and delivery restrictions. | Live negative cases and SQL suite cover invalid dates, revoked invitations, suspended actors and restricted export. No external delivery occurred. | PgTAP execution and independent service review remain pending. |
| RR20 | F11, F12. Append-only evidence and professional verification history could be edited or confirmed without complete checked details. | Immutable triggers preserve verification history. Confirmation requires checked name, authority, number, source and future expiry; confirmed identity fields cannot be silently edited. | Live confirmation without source was rejected; snapshot columns are available. Passed. | Demonstrator approval is not professional registration verification. External verification is deferred. |
| RR21 | F05, F06. Closure could orphan family-created records and no final retention schedule existed. | Account closure records access revocation, custody and auditable disposition state without deleting clinical records. Independently created records receive explicit custody status. | Structural SQL tests cover custody events and access revocation. | Final retention, child account and lawful disposition rules are reserved specialist decisions. |
| RR22 | F08. Family emergency wording omitted clear Australian limitations and urgent contacts. | A restrained family notice states the service is not continuously monitored and provides 000, GP, healthdirect, Lifeline and Kids Helpline routes. No automated triage was added. | Family UI and PDF visual checks passed. | Autonomous safety routing remains unapproved and requires a clinical safety owner. |
| RR23 | F15. Prior evidence relied too heavily on text-presence assertions. | Behavioural unit, live service and database test suites now target negative paths, boundaries and state transitions. Machine-readable live evidence is committed. | Final release verification figures are recorded below. | The 34-check PgTAP file is explicitly unexecuted, not counted as passed. Independent reproduction remains required. |
| RR24 | S09, S13. Abuse prevention and direct-service configuration required assurance. | Gate throttling, registration authorisations, server validation, least-privilege functions and RLS provide layered controls. | Gate and direct-service negative tests are recorded in the security report. | No penetration test was performed. Independent platform and rate-limit review is required. |
| RR25 | C08, S12. Dataset integrity depended on checkout line endings and browser/service assumptions. | Reference checksums are pinned to repository bytes and verified consistently; service-derived calculations do not accept browser provenance claims. | Growth checksum and calculation tests pass in the repository gate. | Authoritative CDC server release remains pending specialist calculation review. |
| RR26 | B01 to B07. Sixteen Verified rows conflicted with audit evidence and three rows were newly excluded without approval. | All 269 rows were reassessed. Contradicted rows were corrected. Requirements 11.06, 11.10 and 11.15 were reverted from Excluded to Not started. | Reconciliation script produced the canonical CSV and counts below. | Product owner must approve any future permanent exclusion. No row authorises implementation by itself. |

## Benchmark reconciliation

| Status | Count |
| --- | ---: |
| Verified | 121 |
| Partial | 60 |
| Not started | 33 |
| Excluded | 33 |
| Decision required | 12 |
| Deferred | 9 |
| Blocked | 1 |
| Total | 269 |

The row-level result is `docs/reports/PHASE_7_5B_BENCHMARK_RECONCILIATION.csv`. Requirements 11.06, 11.10 and 11.15 retain their canonical Adapt disposition but are not approved exclusions and are not authorised work.

## Corrected report evidence

- Clinical report version 4: actual reviewer, author and approver; immutable approval/source hashes; compatible longitudinal series; SWAN negative range; full medication detail.
- Family summary version 4: no raw teacher or child responses; approved-version and urgent-help context retained.
- No corrected report was externally shared.

## Four permanent pillars

- Radical Simplicity: the default application hierarchy is unchanged; detailed provenance remains progressively disclosed; single observations are not inflated into misleading trajectory charts.
- Embedded Science: instrument identity, scoring provenance, raw response traceability, valid ranges and expert-review-pending states are explicit.
- Connected Ecosystem: versioned imports and reports remain provider-independent without claiming live partner interfaces.
- Seamless Integration: controlled export and report contracts remain available, subject to current authority, without making the private gate or another Threadline product a dependency.

## Release limitations and explicit exclusions

- Synthetic demonstrator only, not clinically approved and not suitable for patient care.
- No real patient data, external communication, live HealthLink, SNAP-5 production scoring or public release.
- No additional recurring expenditure.
- No formal SonarQube service was provisioned. The repository quality gate remains the enforced gate.
- PgTAP was authored but not executed in this environment.
- Final regulatory, clinical, legal, licensing, retention and age-boundary decisions remain reserved.

## Release verification evidence

| Check | Result |
| --- | --- |
| Vitest | 21 files, 111 tests passed |
| Coverage | 48.33% statements, 35.45% branches, 33.52% functions, 58.51% lines |
| TypeScript | Passed with no emit |
| Production build | Passed; route splitting retained; the PDF font renderer remains the only chunk above the advisory threshold |
| Phase 0 test and validator | Passed; checksum-protected baseline unchanged |
| Repository quality gate | Passed |
| Production dependency audit | No known vulnerabilities |
| Live Phase 7.5B synthetic suite | Passed; 20 approval snapshots observed; no external delivery |
| PgTAP | 34 checks authored, not executed in this environment |

Corrected artifact hashes:

- Clinical report version 4: `037133e5158e7da38ea020baba3116e8448e3a46d507c19fa56fd6dec70746cb`
- Family summary version 4: `3d14ab0e4bf9d23a8af563826b36a7b1a585b60a011fee9cc80596d2e5792786`

Both artifacts are searchable A4 PDFs. The clinical report is five pages and the family summary is two pages. They are not tagged PDF/UA documents.

## Release identifiers

- Implementation commit: `a630b42`
- Cloudflare Worker version: `564b0a2e-4662-4a92-a8d9-8714555f9f5c`
- Private demonstration URL: `https://threadline-monitor-private.oliver-136.workers.dev`
- Unauthenticated application and health requests: HTTP 401
- `robots.txt`: HTTP 200 with `Disallow: /`
- Response controls: HSTS, no-store, restrictive CSP, frame denial and `X-Robots-Tag: noindex, nofollow`
- Custom domain: still blocked by Cloudflare error 10082 because the account cannot infer the `threadline.com.au` zone; the successful workers.dev deployment was retained

## Independent re-verification sequence

1. Check out the release commit and verify the four source ZIP hashes above.
2. Run the repository test, coverage, TypeScript, build, Phase 0 and dependency gates listed in the release evidence section.
3. Start an isolated PostgreSQL or Supabase test environment and execute `supabase/tests/phase75b_independent_assurance.sql`.
4. Run `scripts/test-live-phase75b.mjs` only against authorised synthetic Monitor accounts.
5. Repeat export grant, withdrawal and regrant; revoked invitation; wrong-recipient and replay cases.
6. Inspect clinical and family PDF version 4, compare stored approval/source hashes and regenerate as a different authorised clinician.
7. Inspect Priya's live trajectories for individual-rater separation, -3 to 3 SWAN range and elapsed-time spacing.
8. Confirm the private gate, no-index headers, application authentication, RLS, delivery locks and synthetic-only records.
