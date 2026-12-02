# Phase 7.5D completion report

Date: 27 November 2026

Status: complete for the private synthetic release candidate. Phase 7.6 has not commenced.

## Outcome

Phase 7.5D reconciled all supplied independent assurance packages, remediated the independently achievable engineering findings, applied the migration to the independent Sydney Monitor Supabase project and deployed the application to the existing private Cloudflare Worker.

The live application remains behind the private demonstration gate, uses synthetic data only, blocks search indexing, keeps production communications disabled and makes no clinical-approval, medical-device, live SNAP-5, Navigator or HealthLink claim.

Private demonstrator: `https://threadline-monitor-private.oliver-136.workers.dev`

Implementation commit: `6733858`

Worker version: `81bd59c0-5fae-48f0-824b-501f023ab340`

The custom domain `monitor.threadline.com.au` remains blocked by Cloudflare parent-zone authority. This did not block the private workers.dev deployment.

## Remediation themes

| Theme | Implemented result | Verification |
| --- | --- | --- |
| Family access | Removed arbitrary email linking. Verified patient-scoped invitation, current policies, subject consent and explicit acceptance are required. | Clean-database behavioural tests and application flow |
| Consent actors | Only the authenticated subject records consent. Administrators cannot impersonate a user. | Denied-operation database tests |
| Account restrictions | Suspended and rejected accounts cannot mutate profiles to recover access. | Denied-operation database tests |
| Teacher identity | Patient-scoped persistent external-informant identity joins repeat contributions and keeps different teachers separate without storing raw email. | Database and report-series tests |
| Teacher privacy | Family queries, exports, reports, timelines, tolerability and imported evidence exclude raw teacher content. | Database and domain tests |
| Teacher participation | Current notice acknowledgement, expiry, revocation and scoped token rules fail closed. | Database behavioural tests |
| Public database surface | Direct client DML is revoked across public clinical tables. Anonymous execution is restricted to four invitation RPCs. | Catalog and behavioural assertions |
| Structured export | A current requester-specific grant is required and another guardian is denied. | Database behavioural tests |
| Measurement integrity | Instrument, definition, scorer, subscale, informant and persistent rater identity remain separate compatibility dimensions. | Domain and database tests |
| Physical health | Raw values and server-derived BMI remain available. Unverified browser centiles and CDC curves are withheld from new reports. | Report tests and visual inspection |
| Report integrity | Approval atomically binds exact PDF bytes, SHA-256, renderer version, source hash, content hash and approver. Artifacts are immutable. | 35 Phase 7.5D assertions plus live approval and download |
| Historical reports | Historical approvals without an exact artifact are not silently rerendered. | Live fail-closed browser verification |
| Clinician home | Added planned-review status and measurement response rate with explicit denominator, without adding navigation. | Unit tests and live browser verification |
| Source governance | Reconciled all supplied assurance, evidence, licensing, operations, report, research and positioning packs by checksum and use boundary. | Reference, IP, package and decision registers |

## Database verification

The portable clean-database runner applied all 37 migrations to PostgreSQL 16.11 with Supabase-compatible authentication stubs.

- 14 PgTAP suites
- 297 assertions
- 297 passed
- machine-readable result: `output/phase75d/database-tests.json`
- limitations: isolated synthetic PostgreSQL verification, not a penetration test and not supplier infrastructure certification

The Phase 7.5D suite specifically verifies consent, invitation provenance, requester-specific export authority, teacher filtering, administrator isolation, direct-link denial, legitimate family acceptance, persistent teacher identity, notice versioning, expiry, revocation, public privilege reduction, exact artifact binding, rollback on invalid artifacts and artifact immutability.

## Application and quality verification

| Gate | Result |
| --- | --- |
| Repository quality gate | Passed for 488 tracked files in the staged release candidate |
| Unit and component tests | 21 files, 113 tests passed |
| Statements | 47.75% |
| Branches | 35.21% |
| Functions | 33.16% |
| Lines | 57.84% |
| TypeScript | Passed |
| Production build | Passed |
| Phase 0 baseline validation | Passed |
| Production dependency audit | No known vulnerabilities |
| Private gate | 401 without gate access |
| Search indexing | `robots.txt` disallows all and `X-Robots-Tag` is `noindex, nofollow` |
| Browser console | No errors after corrected deployment and live artifact download |

The production build retains the known lazy-loaded fontkit size advisory. It does not affect the default screen bundle and does not justify a separate report service.

Formal Sonar analysis remains unprovisioned. The enforced gate is the repository validation, coverage, type, build, dependency and secret-scanning gate.

## Live report verification

Live browser testing first confirmed that a historical approved report without an artifact fails closed. A fresh Continuing Care amendment was then approved using the corrected Phase 7.5D renderer. The live application downloaded the bound artifact without silently regenerating it.

- artifact: `docs/reports/artifacts/phase-7-5d/PRIYA_CLINICAL_REVIEW_REPORT_V2.pdf`
- SHA-256: `DCC25A4E593749B2E6276ADCF312848D482F9A94BDADA3896CB146DAEA2013B0`
- renderer: `phase75d-v1`
- size: 29,990 bytes
- pages: 2
- synthetic only: yes
- external sharing: none

Both pages were rendered and visually inspected. Branding, amended-report labelling, author and approver attribution, limitations, deterministic synthesis statement, scientific provenance, report identifiers, footer and pagination are legible and correctly separated.

Screenshots:

- `docs/screenshots/phase-7-5d/approved-clinical-report-cover.png`
- `docs/screenshots/phase-7-5d/approved-clinical-report-provenance.png`
- live clinician home and report-history screenshots were captured during deployed-browser verification
- unchanged family and administrator visual references remain in `docs/screenshots/phase-7-2`

## Benchmark reconciliation

All 269 canonical requirements remain present.

| Status | Count |
| --- | ---: |
| Verified | 123 |
| Partial | 60 |
| Not started | 31 |
| Excluded | 33 |
| Decision required | 12 |
| Deferred | 9 |
| Blocked | 1 |

Phase 7.5D added Verified evidence for missed-review tracking and measurement response rate. All seven challenged Verified rows were reassessed. Report versioning retained Verified status only after exact approved artifact binding was implemented and executed.

Open Partial and Not started rows are classified as:

- 43 clinical or scientific approval dependencies;
- 17 external integration dependencies;
- 9 licensing dependencies;
- 8 regulatory dependencies;
- 5 independent evaluation dependencies;
- 4 infrastructure dependencies;
- 3 deliberately deferred;
- 2 deliberately excluded.

Requirements 11.06, 11.10 and 11.15 remain active and Not started. They were not excluded or redefined.

## Simplicity and strategic differentiators

- Radical Simplicity: no top-level navigation was added. Review status and response rate use the existing clinician home hierarchy. Teacher invitation details remain progressively disclosed.
- Embedded Science: source versions, limitations, evidence snapshots and expert-review-pending status remain attached to governed content and reports.
- Connected Ecosystem: instrument, source, informant, version and immutable provenance remain portable without introducing live dependencies.
- Seamless Integration: versioned contracts and synthetic messaging remain available while Monitor continues to operate independently.

The approved visual hierarchy, Threadline branding and clinician, family and administrator shells were preserved.

## Clinical, research, SNAP-5 and interoperability implications

No new questionnaire wording, clinical scoring method, diagnostic interpretation, treatment recommendation or clinical alert was introduced. All 15 contextual evidence explanations remain `in_review`. The seven-family catalogue remains metadata-first and separates technical, licensing and clinical-release status.

SNAP-5 remains metadata-only until an authoritative definition, permissions and release approval are available. The interim SWAN identity remains distinct. Live Navigator, SNAP-5 and HealthLink integrations remain unavailable. Synthetic contracts preserve the future integration boundary without implying supported connectivity.

## Remaining decisions and release gates

1. specialist determination of intended purpose and Australian regulatory pathway;
2. clinical, evidence, privacy, safety, support, incident, accessibility and supplier owner appointments;
3. instrument-family licensing, scoring, reproduction and clinical-release approval;
4. child authority, consent, retention, record custody and account-closure decisions;
5. independent penetration testing, accessibility assessment and human usability evaluation;
6. approved RPO and RTO followed by an authorised isolated restoration exercise;
7. production data-residency and supplier assurance;
8. Cloudflare authority for `monitor.threadline.com.au`;
9. approved amendments for any historical report that needs a downloadable exact artifact;
10. live integration, external communication, real-data and public-release authority.

No additional recurring charge was incurred. No external communication was sent. Phase 7.6 remains unauthorised and has not commenced.

## Supporting records

- `docs/reports/PHASE_7_5D_RR_RECONCILIATION.csv`
- `docs/reports/PHASE_7_5D_BENCHMARK_DELTA.csv`
- `docs/reports/PHASE_7_5D_PACKAGE_RECONCILIATION.md`
- `docs/evaluation/PHASE_7_5D_ENGINEERING_EVALUATION.md`
- `docs/governance/PHASE_7_5_RELEASE_GATE_AND_DECISION_REGISTER.md`
- `docs/strategy/FEATURE_RECONCILIATION.csv`
- `docs/governance/REFERENCE_REGISTER.md`
- `docs/governance/IP_PROVENANCE.md`
- `docs/governance/DECISION_LOG.md`
