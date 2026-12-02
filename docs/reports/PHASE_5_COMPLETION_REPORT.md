# Threadline Monitor Phase 5 completion report

Date: 26 November 2026

Status: implemented, verified and deployed to the private synthetic demonstrator.

Deployment: `https://threadline-monitor-private.oliver-136.workers.dev`

The demonstrator remains behind the private access gate and genuine application authentication. It contains synthetic data only and is not clinically approved or suitable for patient care.

## Outcome

Phase 5 adds persistent, versioned clinical reviews and audience-specific reporting while preserving the approved Monitor navigation and visual simplicity.

Implemented functionality:

- controlled duplicate measurement correction with retained source records, explicit canonical linkage and audit history;
- persistent baseline, treatment initiation, treatment optimisation, continuing care and ad hoc review types;
- configurable provisional review sections with free navigation, save and resume, reviewed, skipped, deferred and not-applicable states;
- deterministic source-linked review preparation across measurements, treatment, tolerability, physical health, goals, strengths and everyday observations;
- structured clinician findings, decisions, agreed actions and next-review dates without prescribing or automated treatment recommendations;
- versioned care plans and separate clinician and family reports;
- immutable approved report content, controlled amendments, explicit supersession lineage and reasoned revocation;
- professional searchable PDF downloads generated in the browser;
- synthetic HealthLink-ready delivery records without external transmission;
- operational review events and audit records;
- a closed loop from approved review to the next scheduled review state and measurement cycle;
- a synthetic Priya history spanning baseline, treatment optimisation and continuing care.

## Acceptance results

| Requirement | Result | Evidence |
| --- | --- | --- |
| Correct the Phase 4 duplicate safely | Passed | The duplicate remains in the source table, is linked to a canonical result in the correction ledger, is excluded from active review calculations and has an audit event. |
| Persistent review lifecycle | Passed | Review type, state, configuration version, source snapshot, section states and timestamps persist in Supabase. |
| Automated review preparation | Passed | Preparation links to original measurement, treatment, tolerability, physical-health, goal and observation records. |
| Guided, resumable workflow | Passed | Clinicians can navigate sections freely and save reviewed, skipped, deferred, not-applicable or in-progress states. |
| Clinician findings and decisions | Passed | Findings, decisions, actions, responsibilities and next steps persist without automated recommendations. |
| Versioned care plans | Passed | Draft and approved care-plan versions retain source snapshots and provenance. |
| Separate clinician and family outputs | Passed | Family users can read only approved family reports. Clinician content remains inaccessible. |
| Amendment, supersession and revocation | Passed | Amendments create a new linked draft; approved successors label prior versions as superseded; revocation retains immutable content, requires a reason and is audited. |
| PDF output | Passed | Clinician and family PDFs are downloadable, searchable and visually verified. |
| Synthetic delivery record | Passed | Prepared-delivery metadata persists with an idempotency key. No external message is sent. |
| Closed-loop next state | Passed | Approval records the next review date and the next review can be opened and resumed. |
| Real persistence and permissions | Passed | Fresh authenticated sessions returned persisted records; family, administrator and anonymous boundaries were verified. |

## Automated results

| Check | Result |
| --- | --- |
| TypeScript type check | Passed |
| Vitest | 10 files, 40 tests passed |
| Phase 0 regression | 1 test passed |
| Phase 0 validation | Passed |
| Production build | Passed |
| Live authentication and role test | Passed |
| Live Phase 3 regression | Passed |
| Live Phase 4 regression | Passed |
| Live Phase 5 persistence, RLS, immutability and audit test | Passed |
| Private gate and security-header test | Passed |
| Browser console | 0 errors across verified Phase 5 journeys |

The PDF library is loaded as a separate production chunk. The main application bundle remains below the previous advisory threshold and no unnecessary application framework dependency was introduced.

## Security and permissions

- Private gate, invalid-password rejection, valid login, health check and required security headers passed.
- Only an assigned clinician can create or change clinical review records.
- Family access is limited to approved family-audience reports for an explicitly related patient.
- Family clinical writes were rejected.
- Administrator access returned zero patient reports.
- Anonymous review reads were rejected.
- Approved report content cannot be edited or deleted.
- Revocation can change lifecycle metadata only, requires a reason and records both audit and operational events.
- Every live record used for verification is synthetic.

## Strategic differentiators

### Radical simplicity

The patient workspace retains the existing Overview, Measures, Care, Thread and Profile structure. The home screen adds one clear review action. Detailed preparation, provenance, section states, amendments and revocation controls appear only when relevant.

### SNAP-5 ecosystem

Reviews consume versioned measurement records through instrument-independent contracts. Instrument identity, version, scoring method, source and informant remain separate. No equivalence is implied between interim SWAN, SNAP-IV and SNAP-5.

### Research-led innovation

Review configuration versions, immutable source snapshots, operational events and calculation provenance support later governed research-to-product translation. No external research participation or unapproved clinical method is activated.

### Seamless interoperability

Audience-specific reports and synthetic delivery records provide a controlled foundation for future HealthLink integration. No unsupported API, live HealthLink transmission or dependency on SNAP-5 or Navigator infrastructure was introduced.

## Clinical and research governance

- Clinical ownership remains unassigned.
- The review checklist is provisional and is not represented as a validated clinical protocol.
- Deterministic synthesis is factual and source-linked. No external AI service is used.
- Parent and teacher contributions remain distinct.
- Missing information is explicit and is never treated as zero.
- Historical evidence is not presented as current.
- Reported change is descriptive and is not presented as a proven treatment effect.
- Reports contain no prescribing logic, automated treatment recommendation or claim of clinical approval.
- Family summaries contain only the separate family-audience content approved by a clinician.

## Feature-register reconciliation

The permanent register remains 269 feature rows and 9 columns. Phase 5 evidence changed the reconciliation counts from:

- Verified: 71 to 85;
- Partial: 56 to 61;
- Not started: 84 to 65;
- Excluded: 33 unchanged;
- Deferred: 10 unchanged;
- Decision required: 14 unchanged;
- Blocked: 1 unchanged.

Phase 5 did not activate functions solely because they exist in the competitive benchmark.

## Screenshots

- [Clinician home](screenshots/phase5/clinician-home-desktop.jpg)
- [Review preparation](screenshots/phase5/review-preparation-desktop.jpg)
- [Review findings](screenshots/phase5/review-findings-desktop.jpg)
- [Report approval](screenshots/phase5/report-approval-desktop.jpg)
- [Family home on mobile](screenshots/phase5/family-home-mobile.jpg)

## Example PDF artifacts

- [Synthetic clinician review report](../../output/pdf/phase5-priya-clinical-review-v1.pdf)
- [Synthetic family review summary](../../output/pdf/phase5-priya-family-summary-v1.pdf)

Both artifacts use synthetic data. All pages were rendered with Poppler and visually inspected. Text extraction confirmed that both files are searchable.

## Outstanding issues and decisions

1. `monitor.threadline.com.au` remains blocked because Wrangler cannot infer the Cloudflare zone for the custom domain. The private workers.dev URL is fully operational.
2. The review checklist, clinical report structure and family-summary content require formal clinical-owner review before any patient-care use.
3. Live HealthLink delivery requires an agreement, supported interface, addressing rules and security validation.
4. SNAP-5 use remains dependent on its authoritative definition and authorised integration arrangements.
5. The University of Melbourne collaboration and external research workflows remain strategic directions only.
6. Advanced review scheduling, multidisciplinary approval and externally signed documents remain sequenced for later consideration rather than being added because a competitor offers them.

No Phase 6 implementation has commenced.
