# Phase 7.3 completion report

Date: 26 November 2026

Status: complete for independent governance, clinical safety and regulatory assessment. The application remains a private synthetic demonstrator and is not approved for patient care. Phase 7.4 has not commenced.

## Outcome

Phase 7.3 established a coherent expert-review package covering intended purpose, preliminary Australian and international regulatory considerations, clinical safety, instrument and psychometric governance, privacy, child safeguarding, research, AI, suppliers, security, residency, incidents, backup, accessibility and IP provenance. The authorised supplementary assessment then applied a function-by-function Australian method, compared non-device, excluded, exempt CDSS, Class I and higher pathways, and added contextual scientific evidence to the private demonstrator under explicit draft controls.

The review does not provide legal advice, clinical approval, a regulatory determination, certification or a conformance claim. It identifies 14 P0 release blockers, 10 P1 pre-production decisions and 5 P2 strategic decisions. Routine protections remain active and no additional expenditure was incurred.

## Delivered records

- `docs/governance/PHASE_7_3_GOVERNANCE_INDEX.md`
- `docs/governance/INTENDED_PURPOSE_AND_REGULATORY_ASSESSMENT.md`
- `docs/governance/CLINICAL_SAFETY_CASE.md`
- `docs/governance/PRIVACY_CHILD_RESEARCH_AND_AI_ASSESSMENT.md`
- `docs/governance/SUPPLIER_SECURITY_CONTINUITY_AND_ACCESSIBILITY_ASSESSMENT.md`
- `docs/governance/PHASE_7_3_RELEASE_GATE_AND_DECISION_REGISTER.md`
- `docs/governance/PHASE_7_3_SUPPLEMENTARY_FUNCTIONAL_REGULATORY_ASSESSMENT.md`
- `docs/governance/CONTEXTUAL_EVIDENCE_REVIEW_AGENDA.md`
- `docs/reports/PHASE_7_3_DECISION_REGISTER.csv`
- `docs/reports/TAJANKA_REGULATORY_BRIEFING.md`
- `docs/reports/CONTEXTUAL_EVIDENCE_IMPLEMENTATION_REPORT.md`

The active decision, reference, IP provenance, security, residency, continuity and implementation records were updated. The two earlier Threadline regulatory rationales remain outside Git, are checksum-registered and were used as process references only.

## Principal findings

### Australian regulatory position

Monitor cannot safely rely on a generic “information only” or “not a medical device” position. Its purpose includes longitudinal monitoring of ADHD-related health information during ongoing care. Current TGA guidance recognises remote and non-real-time monitoring, and qualification follows intended purpose and function.

The function-by-function supplement concludes that bounded administration, communication, EHR, survey, calculator and general-reference functions may be non-device or excluded when their actual purpose meets the relevant provisions. A transparent clinician-only schedule function may be an amended CDSS exemption candidate. Family-facing decision support cannot use that exemption.

Class I under Rule 4.6 is plausible for non-danger ADHD symptom and functioning monitoring with no thresholds, inference or safety interpretation. Class IIa remains a credible whole-product alternative because physical-health, tolerability and emotional-wellbeing information can indicate other danger. Immediate self-harm detection, urgent triage, direct diagnosis or high-consequence recommendations could produce Class IIb or higher functions. The preliminary position does not remove functionality or claim a classification.

A locked intended purpose and external Australian specialist assessment are P0 release blockers.

### Clinical safety

The preliminary log records 22 hazards. The highest-consequence themes are wrong-patient association, incorrect scoring or version use, missed urgent or safeguarding concerns, unverified clinicians, unauthorised disclosure, account compromise, mistaken transport status, future AI error and overinterpretation of physical data.

Current controls are meaningful for a demonstrator, including source and informant separation, immutable provenance, explicit missingness, versioned definitions, clinician-confirmed baselines, role and relationship RLS, deterministic reporting, simulation labels and production delivery disablement. Residual risk cannot be accepted until an accountable clinical safety owner and qualified reviewers approve the hazards, mitigations and release case.

### Privacy and child safeguarding

The data lifecycle and Australian privacy framework are documented, but a formal PIA remains incomplete. Entity structure, applicable jurisdictions, lawful basis, notices, guardian authority, consent, retention, access, correction, complaints, supplier contracts and breach operations require expert decisions.

Child contribution remains unavailable. Production use requires an approved child-safety model covering capacity, guardian authority, assent, confidentiality, disclosure, complaints, emergency redirection, personnel, training and representative testing.

### Research and AI

Research-led translation remains governance of published evidence, not research participation or institutional endorsement. Any study requires protocol-specific institutional and ethics review under the current National Statement.

No external AI service is used. Deterministic source-linked output remains the approved control. Any AI proposal requires a separately authorised governance, validation, privacy, safety and regulatory case.

### Suppliers, security and residency

Supabase core database, Auth, Storage origin and backups use Sydney, but support, telemetry, CDN, edge, communication and subprocessor flows mean end-to-end Australian residency is not established. Cloudflare Workers remain global edge by default. Paid localisation features were not enabled or proposed.

RLS, private gating, defensive headers, synthetic restrictions, secret separation and delivery controls are strong demonstrator foundations. Production requires a formal threat model, independent penetration test, MFA and privileged-access policy, access review, monitoring, incident ownership, supplier due diligence and tested rotation and recovery.

### Continuity and accessibility

No isolated restore, approved RPO or RTO, or production tabletop has occurred. This review deliberately did not create another paid project or perform a destructive restoration. Requirement 13.09 was corrected from Verified to Partial.

The interface has semantic and responsive foundations, but automated tests do not establish WCAG 2.2 AA. Independent keyboard, screen-reader, zoom, reflow, contrast, cognitive and representative-user testing remains required. PDF/UA is an explicit owner decision.

## Appropriate remediation completed

- Replaced the earlier implicit future regulatory gate with a documented preliminary assessment and explicit non-claim.
- Established a controlled intended-purpose draft and regulatory change triggers.
- Created the hazard log and preserved safety invariants.
- Added privacy, child, research, AI, supplier, security, residency, continuity and accessibility decision criteria.
- Consolidated judgement calls into a prioritised machine-readable register.
- Corrected the continuity benchmark status from Verified to Partial.
- Removed the stale `phase73Started: false` output from the Phase 7.2 live verifier without changing its tested scope.
- Retained all private, synthetic, no-index and production-delivery restrictions.

The initial governance pass added no UI, clinical protocol, instrument content, score, infrastructure dependency or external communication. The later authorised contextual-evidence supplement added only progressively disclosed educational content, persistent draft governance and source navigation. It did not change scores, clinical protocols, intended purpose, production delivery controls or infrastructure dependencies.

## Benchmark reconciliation

| Status | Phase 7.2 | Phase 7.3 | Delta |
|---|---:|---:|---:|
| Verified | 124 | 123 | -1 |
| Partial | 49 | 52 | +3 |
| Not started | 41 | 40 | -1 |
| Excluded | 33 | 33 | 0 |
| Decision required | 12 | 11 | -1 |
| Deferred | 9 | 9 | 0 |
| Blocked | 1 | 1 | 0 |
| Total | 269 | 269 | 0 |

Changes:

- 10.11 Privacy impact assessment: Decision required to Partial.
- 13.12 Australian regulatory gate: Not started to Partial.
- 13.09 Continuity and incident plan: Verified to Partial after evidence correction.

No implementation credit was awarded merely for writing governance documents. Final expert approval, production exercises and operating evidence remain open.

## Verification

| Check | Result |
|---|---|
| Repository quality and secret-pattern gate | Passed, 376 tracked files at test time |
| Unit and component tests | 17 files, 82 tests passed after the contextual-evidence supplement |
| Coverage | 32.98% statements, 26.22% branches, 24.62% functions, 40.85% lines |
| TypeScript and production build | Passed |
| Phase 0 Node test | 1 passed |
| Phase 0 validation script | Passed |
| Production dependency audit | No known vulnerabilities |
| Live service suites | 10 of 10 passed using synthetic accounts and records |
| Live gate without access | 401 with private no-store, HSTS, CSP, frame, MIME, referrer, permissions and no-index headers |
| Authenticated browser experience | Clinician care, measurements, goals, review and Evidence Library navigation verified; administrator governance and literature suggestions verified |
| Keyboard and responsive evidence UX | Disclosure toggled with Enter; clinical review and Evidence Library had no horizontal overflow at 390 by 844 |
| `robots.txt` | 200, all crawling disallowed |
| External communication | None sent |

The production build retains lazy-loaded report and font assets. Vite still reports the known 711 kB minified fontkit chunk, which is downloaded only during PDF generation. No architecture change is justified by default-screen performance evidence.

## Deployment

- Private URL: `https://threadline-monitor-private.oliver-136.workers.dev`
- Worker version: `045de785-556e-4565-aa89-8152d5230645`
- Data mode: synthetic only
- Communication mode: synthetic
- Private gate: enabled
- Observability: disabled

The Worker and Workers.dev trigger deployed successfully. Cloudflare again could not attach `monitor.threadline.com.au` because it could not infer the zone, error 10082. Successful trigger changes were retained. The custom-domain dependency remains open and did not block the private demonstrator.

## Strategic differentiators

- Radical simplicity: no navigation, required input or default-screen complexity was added. Governance remains outside the care workflow until approved wording is available.
- SNAP-5 ecosystem: the independent versioned contract and distinct instrument identities remain unchanged. No authoritative SNAP-5 content or unsupported interface is claimed.
- Research-led innovation: public evidence can continue through the governed translation register, with explicit ethics, IP, privacy and approval boundaries.
- Seamless interoperability: synthetic provider-independent adapters remain intact, standalone operation is preserved and live partner claims remain prohibited.

## UX preservation

No navigation item, required input or default-screen burden was introduced. The contextual evidence uses collapsed disclosures at existing workflow locations, direct navigation into the existing Evidence Library and separate original-source views. Existing clinician and family navigation and Threadline styling remain unchanged. Fifteen use cases are covered across four grouped workflow surfaces, avoiding repeated icons and keeping scientific depth off the default surface.

## Release blockers and decisions

The prioritised source of truth is `docs/governance/PHASE_7_3_RELEASE_GATE_AND_DECISION_REGISTER.md`. The most urgent decisions are:

1. appoint regulatory, clinical safety, privacy, safeguarding, security and incident owners;
2. lock intended purpose and obtain formal Australian regulatory advice;
3. complete privacy, child-safety and information-sharing governance;
4. resolve instrument-specific rights and clinical approval;
5. establish professional verification and required quality-system controls;
6. complete supplier, security, accessibility and recovery assurance;
7. complete Phase 7.4 legal materials under separate authority.

## Planning integrity and exclusions

Phase 7.3 and its authorised supplements did not start Phase 7.4 or Phase 8, enable real data, remove the private gate, enable production delivery, add AI, activate child questionnaire content, claim clinical approval or a regulatory classification, modify SNAP-5 or Navigator, incur a charge or engage HealthLink.

Phase 7.4 remains unauthorised and has not commenced.
