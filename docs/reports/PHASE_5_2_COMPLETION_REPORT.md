# Phase 5.2 completion report

Date: 26 November 2026

Status: Implemented and deployed to the private synthetic demonstrator. Phase 6 has not commenced.

## Phase 5.1 clarification

| Area | Current status |
|---|---|
| Interim SWAN | Executable for the private synthetic demonstrator with dimensional domain means, explicit missing response handling and no threshold or treatment interpretation. It is not SNAP-5 or SNAP-IV. |
| WFIRS-P | Executable under the restricted Phase 5.1 demonstration boundary. Commercial incorporation and paediatric suitability remain unresolved. |
| CGI-S and CGI-I | Executable as separate clinician-entered definitions. They are never inferred from other records. |
| RCADS-25 | Metadata and technical readiness only. Questionnaire content, norms and scoring remain unavailable pending UCLA scope confirmation and clinical review. |
| SNAP-5, SDQ and Pittsburgh | Not executable. SNAP-5 awaits an authoritative definition and interface; SDQ permission is unavailable; Pittsburgh wording and composite scoring are not authorised. |
| Vanderbilt | Excluded from the target library. |
| Physical health | CDC height, weight and extended BMI calculations persist with method and dataset provenance. BP and heart rate remain raw values without reference interpretation. |
| Monitoring profiles | Persistent, versioned, audited and clinician-confirmed candidate stages. They remain provisional and are not an approved clinical protocol. |

## Implemented Phase 5.2 functionality

- Added professional A4 Clinical Review Report and Family Review Summary PDFs based on actual persisted Monitor report snapshots.
- Applied the approved Threadline report treatment, official logo, emerald `#108560`, Fraunces headings and Inter body typography.
- Preserved draft generation, clinician editing, separate audience approval, immutable versions, amendment lineage, revocation and provider-independent delivery records.
- Recorded reviewing clinician, author and approver as distinct fields and displayed them before approval and in the clinical report.
- Added immutable evidence citation snapshots to new reports, including citation, source version, governance status, review date and mapped capability keys.
- Added separate parent, teacher, child and clinician chart series with compatibility checks before connecting points.
- Added actual CDC 3rd, 50th and 97th height and weight reference curves from pinned datasets. No illustrative handover curve data is used.
- Added a persistent searchable Evidence Library with nine reviewed seed references, twelve Monitor capabilities, fourteen reviewed mappings and seven reviewed contextual explanations.
- Added structured Evidence Library export, applicability limitations, provenance and related capability presentation.
- Added audited administrative reference, mapping, explanation and suggestion governance.
- Added reusable `Why this matters` disclosures to measurement, scheduling and longitudinal physical-health contexts.
- Preserved the existing navigation and default-screen information hierarchy.

## Report artifacts

| Artifact | Pages | SHA-256 |
|---|---:|---|
| `output/pdf/priya-clinical-review-report-phase52.pdf` | 4 | `ED48F35F5665301819029B32AE1367E263E1ED3536AA168BD16B03A4FD85B3CF` |
| `output/pdf/priya-family-review-summary-phase52.pdf` | 2 | `BED80B0E7D51169D25C25D6FBCDEFE49666B51298FCC8AF72F614BB7412AE516` |

Both artifacts are A4, searchable, unencrypted and contain no JavaScript. They contain synthetic data only. Rendered QA screenshots are retained under `docs/reports/screenshots/phase52`.

## Simple UX protection

The clinician Home, patient tabs, family Home and guided review hierarchy are unchanged. Report editing and approval remain the final step in the existing review. The Evidence Library is reached through clinician Settings or the existing administrator sections. Scientific explanations use progressive disclosure. Default patient screens do not become citation dashboards.

## Strategic differentiators

- Radical simplicity: added professional reporting and evidence transparency within existing routes, with details hidden until requested.
- SNAP-5 ecosystem: preserved SNAP-5 as a future independent instrument and retained interim SWAN identity without implying equivalence.
- Research-led innovation: established versioned evidence references, feature mappings, contextual explanations, report snapshots and audited suggestions.
- Seamless interoperability: preserved provider-independent report projections and delivery records without building an unsupported live integration.

## Verification

| Check | Result |
|---|---|
| Vitest | 13 files, 52 tests passed |
| TypeScript | Passed with no errors |
| Production build | Passed |
| Supabase migrations | `01200` and `01300` applied to independent project `qpgapsftokybjthwlmrb` |
| Live evidence data | 9 references, 12 capabilities, 14 mappings and 7 explanations loaded |
| Report lifecycle | Draft edit audited; approval immutable; evidence snapshot persisted; reviewer, author and approver retained |
| Family boundary | Family account received only the approved family projection for the Phase 5.2 review |
| Evidence administration | Clinician write rejected; administrator mapping update and suggestion triage audited |
| Administrator patient isolation | 0 patient report rows visible |
| Anonymous evidence isolation | Read rejected |
| PDF visual QA | All 6 pages rendered through Poppler without font or syntax errors and were inspected |
| PDF metadata | A4, searchable text, no encryption, no JavaScript |
| Private Worker | Independent workers.dev deployment uploaded successfully; private gate and no-index controls remain configured |

The large PDF fontkit module is a lazy report-download chunk. It is not included in the default application path. The build still reports the chunk-size advisory for that isolated module, but no initial-screen bundle regression was introduced.

## Benchmark reconciliation

All 269 canonical requirements remain reconciled. Phase 5.2 moves physical growth charts and clinical evidence fidelity from Partial to Verified within the synthetic demonstrator boundary.

| Status | Rows |
|---|---:|
| Verified | 94 |
| Partial | 57 |
| Not started | 62 |
| Excluded | 33 |
| Deferred | 10 |
| Decision required | 12 |
| Blocked | 1 |
| Total | 269 |

Verified does not mean clinically validated, production ready or approved for patient care.

## Sonar status

No SonarQube or SonarCloud project is configured. No quality gate was weakened or suppressed. Establishing an approved service, ruleset, secrets and enforcement remains a Phase 7.5 production-readiness task and may require separate cost approval.

## Known limitations and decisions required

1. Appoint clinical and evidence-review owners before clinical activation or public release.
2. Confirm whether production reports require formal PDF/UA tagging. Current PDFs are searchable and visually inspected but are not tagged PDF/UA documents.
3. Confirm whether clinician and family artifacts should retain separate approval actions or use a governed combined action.
4. Confirm UCLA RCADS-25 longitudinal, scoring and norm scope before content implementation.
5. Confirm wider interim SWAN and WFIRS-P rights before distribution beyond the private synthetic demonstrator.
6. BP centiles, heart-rate references, abnormality flags and automated clinical interpretation remain excluded.
7. The Evidence Library seed summaries require formal clinical and research review. Their presence does not validate Monitor.
8. `monitor.threadline.com.au` remains blocked by Cloudflare zone inference. The private workers.dev deployment remains available and this does not block Phase 5.2.
9. Sonar configuration, backup and restore evidence, accessibility audit, threat model refresh and release operations remain production-readiness work.

No recurring service or charge was added. No Navigator or SNAP-5 repository or infrastructure was modified. No Yonder material was obtained or inspected.
