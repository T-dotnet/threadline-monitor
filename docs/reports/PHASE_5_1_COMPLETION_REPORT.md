# Phase 5.1 completion report

Date: 26 November 2026

Status: Implemented and deployed to the private synthetic demonstrator. Phase 6 has not commenced.

## Outcome

Phase 5.1 completes the authorised clinical measurement and research translation slice using Research Pack v1.1. Instrument Content Pack v1.0 was not used. The existing clinical review, report generation, clinician approval, immutable versioning, provenance, amendment, revocation and delivery architecture remains unchanged.

The deployed private demonstrator is available at `https://threadline-monitor-private.oliver-136.workers.dev`. The owner-held demonstration gate remains enabled before genuine application authentication. `monitor.threadline.com.au` remains blocked by Cloudflare zone inference and does not block the private workers.dev deployment.

## Implemented functionality

- Added code-controlled WFIRS-P 2011-10, CGI-S and CGI-I definitions from the confirmed Tier A pack.
- Added configured aggregate scoring for means, sums, threshold counts and direct values in both TypeScript and PostgreSQL.
- Preserved not-applicable and not-assessed responses without converting them to numeric zero.
- Retained the complete UBC notice with WFIRS-P and kept CGI-S and CGI-I as distinct clinician-entered ratings.
- Kept RCADS-25 metadata-only and outside Git pending UCLA scope clarification.
- Recorded SDQ as not permitted for electronic implementation without youthinmind authorisation.
- Kept Pittsburgh wording and composite scoring unavailable while retaining separate Threadline-authored structured tolerability observations.
- Added versioned candidate monitoring stages S1 to S8 with immutable patient-plan revisions and audit history.
- Used interim SWAN as an explicit temporary substitute for unavailable SNAP-5 without implying equivalence.
- Added official CDC 2000 height and weight reference data and CDC 2022 extended BMI calculations with dataset checksums, interpolation parameters and method provenance.
- Added persistent age, z-score and centile fields for height, weight and BMI. BP and heart rate remain raw values without centiles, reference flags or interpretation.
- Added concise schedule-derived monitoring completeness for medication start, dose changes and six-month checks under progressive disclosure.
- Exported a representative synthetic Priya clinical review snapshot and a field mapping for the separate report-design workstream.
- Reconciled every canonical benchmark row and registered the approved roadmap and evidence-transparency additions separately.

## Simple UX protection

No new top-level clinical route was added. Monitoring completeness appears as four compact statuses within the existing Physical health card. Schedule details, calculation provenance, entry forms and monitoring-stage controls remain collapsed. The clinician Home, patient Overview, family Home, navigation and report workflow remain unchanged.

The Instrument Library continues to present governance states to administrators rather than exposing licensing detail in ordinary clinical workflows.

## Strategic differentiators

- Radical simplicity: added clinical depth within existing cards and controls, with progressive disclosure for schedules and provenance.
- SNAP-5 ecosystem: preserved SNAP-5 as the intended future instrument and labelled interim SWAN as a non-equivalent substitute.
- Research-led innovation: translated checksummed source definitions, candidate protocols and official reference data through versioned code and audit controls.
- Seamless interoperability: retained stable instrument, scoring, context and provenance contracts without building a speculative live adapter.

## Priya report-design snapshot

`output/json/priya-clinical-review-snapshot-v1.json` uses schema `threadline.monitor.clinical-review-snapshot.v1`. It contains 14 longitudinal measurement results, 2 medication events, 3 physical-health records, 2 tolerability observations, 1 goal with progress, 2 everyday observations, 7 approved review sections, actions, findings, next-review arrangements, care-plan lineage and report lifecycle metadata.

The export excludes credentials, account emails, authentication identities, secrets, infrastructure details and unrelated technical records. SHA-256: `3a74be379480cc48091ad811cf0ca4921cc234b57cd86958e64409a7465eb559`.

The field mapping is in `docs/reports/PHASE_5_1_REPORT_DATA_SCHEMA.md`. Approved report templates must map into the existing renderer and lifecycle rather than bypassing it.

## Verification results

| Check | Result |
|---|---|
| Vitest | 13 files, 49 tests passed |
| Phase 0 boundary test | 1 passed |
| Phase 0 validator | Passed |
| TypeScript | Passed with no errors |
| Production build | Passed |
| Supabase migrations | 00900, 01000 and 01100 applied to independent Monitor project |
| Live configured scoring | WFIRS-P and CGI-S submitted and persisted |
| Missing-response integrity | WFIRS-P not-applicable response excluded from numeric aggregates |
| Live growth persistence | BMI centile and reference provenance persisted across a fresh session |
| Live monitoring profile | S6 created an audited immutable plan version |
| Family permission test | Clinician-only physical-health write rejected |
| Administrator RLS test | Zero patient rows visible |
| Anonymous definition test | Read rejected |
| Audit test | Measurement, physical-health and plan-stage actions present |
| Private gate | Valid login 200, invalid password 401, synthetic-only health response, security headers passed |
| No indexing | `robots.txt` disallows all and `X-Robots-Tag` remains `noindex, nofollow` |
| Browser regression | Clinician Home, Priya Care, family Home and Instrument Library loaded from deployed services |

Cloudflare uploaded and activated the Worker assets successfully. Wrangler returns a non-zero final status because the separately configured custom domain still lacks an inferable Cloudflare zone. The workers.dev deployment is active and verified.

## Benchmark reconciliation

All 269 canonical rows were reviewed. Current totals are:

| Status | Rows |
|---|---:|
| Verified | 92 |
| Partial | 59 |
| Not started | 62 |
| Excluded | 33 |
| Deferred | 10 |
| Decision required | 12 |
| Blocked | 1 |
| Total | 269 |

The most important remaining core clinical gaps are:

1. Production-style minimum onboarding, patient details and account lifecycle.
2. Clinically approved pre-treatment work-up fields, including diagnosis confirmation, cardiac history, cardiovascular examination, consent and diversion-risk review.
3. Approved side-effect measurement and longitudinal visual history.
4. RCADS-25 scope, safeguarding and scoring approval, plus an authorised child or youth measure.
5. BP centiles, heart-rate references, clinical reference lines and abnormal-parameter flags after source, rights and clinical approval.
6. A simple growth trajectory if usability evidence shows it improves review efficiency.
7. One-action report approval, configurable report templates and live recipient delivery after governance and transport approval.
8. End-to-end task-efficiency, accessibility, no-duplicate-entry, full-cycle and physical-completeness acceptance testing.
9. Production communications, onboarding, legal acceptance, backup and restore, operational resilience and enforced code-quality gates.

The 59 Partial and 62 Not started rows also contain later integration work and deliberate exclusions from the current clinical boundary. Raw feature counts are not used as authority to add low-value or partner-dependent functionality.

## Roadmap reconciliation

The Master Roadmap Extension and Evidence Transparency brief are incorporated into AGENTS.md, the product specification, UX specification, technical architecture, implementation plan, interoperability specification, decision log, reference register and feature reconciliation.

Phase 5.2 is the planned Evidence Library and contextual rationale package. Phase 5.3 is production communications. Phase 6 is subdivided into SNAP-5, HealthLink and Navigator or Evidence Package work. Phase 7 now covers onboarding, completeness and simplicity audit, governance, legal documents, production readiness and Expert Review Guide inputs. Phase 8 is consolidated expert feedback. Phase 9 is release.

These are planning updates only. No later phase, external message, additional charge, live integration or public release was commenced.

## Quality-gate status

No SonarQube or SonarCloud configuration, automated analysis workflow or enforced quality gate exists in the repository. Current Sonar project results, coverage, duplication, vulnerabilities and security hotspots are therefore unavailable. This is recorded as a Phase 7.5 production-readiness gap. Existing unit, integration, RLS, security, browser and build gates remain active.

## Outstanding decisions and dependencies

- Confirm Cloudflare zone access or delegation for `monitor.threadline.com.au`.
- Confirm commercial WFIRS-P incorporation and paediatric age suitability before release.
- Clarify UCLA request 810 scope before RCADS content enters Git or the external demonstrator.
- Appoint clinical approval authority before any protocol, instrument or interpretation becomes clinically active.
- Decide whether the report workflow should use one combined approval action after the external templates are supplied.
- Provide the separate HealthLink information before Phase 6.2 planning is finalised.
- Confirm SMTP2GO access, Australian processing, retention, sender verification, SMS Sender ID and charges before Phase 5.3.
- Select and provision the future Sonar service and identifiers before Phase 7.5. No new recurring cost is authorised by this report.
- Provide the Expert Review Guide structure brief before Phase 7.6.

## Explicit exclusions

No real patient data, external message, real clinical recommendation, instrument-content permission expansion, public release, live SNAP-5, Navigator or HealthLink integration, Yonder asset, or Phase 6 implementation was introduced.
