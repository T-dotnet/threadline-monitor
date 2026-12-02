# Phase 7.4 completion report

Date: 26 November 2026

Status: complete for the private synthetic demonstrator. Phase 7.5 has not commenced.

## Outcome

Phase 7.4 establishes a working legal, privacy, consent, authority, professional-verification and instrument-rights foundation without representing draft material as approved production advice. The existing private gate, genuine application authentication, patient-scoped RLS, synthetic-only restriction and production delivery controls remain in force.

Private demonstrator: `https://threadline-monitor-private.oliver-136.workers.dev`

Worker version: `eecdb442-ef29-4952-b59a-3386ed4f3f8c`

The deployment completed on the established Workers.dev route. Cloudflare again could not infer the `threadline.com.au` zone for the custom-domain trigger. This known account-authority issue did not roll back the Worker deployment and remains an external blocker for `monitor.threadline.com.au`.

## Implemented functionality

### Legal and privacy

- Working-draft clinician and family terms, privacy policy, collection notices, teacher participation notice, child information, acceptable use, service boundaries, complaints, access, correction, closure, research and practice heads.
- Clearly labelled demonstration status with no claim of specialist approval or production readiness.
- Persistent policy documents with version, audience, content hash, effective date, material-change marker and reacceptance requirement.
- Authenticated access gate that requires every applicable current version before application use.
- Immutable acceptance provenance with account, timestamp, method, policy snapshot and demonstration notice.
- A contextual Legal and privacy centre in clinician, family and administrator experiences.

### Consent and authority

- Append-only purpose-specific events for account terms, family record creation, care-team access, questionnaire participation, questionnaire sharing, optional communications, research contact and data export.
- Explicit decision, actor, subject, patient scope, authority basis, policy snapshot and supersession lineage.
- Family authority declaration before creating a synthetic child record.
- Patient-scoped authority declaration before accepting a care-team invitation.
- Child assent and sharing acknowledgement retained.
- Teacher participation notice and acknowledgement added before questionnaire collection.
- Patient Profile now shows separate current states for care-team access, questionnaire sharing and structured export. Withdrawal preserves earlier provenance.

### Clinician access and verification

- Administrative demonstrator approval remains separate from professional registration verification.
- A distinct professional verification review record supports not checked, pending, confirmed, unable to confirm and expired states.
- Administrators can record that an Ahpra public-register check is pending without changing application access or implying that a check occurred.
- The action is administrator-only, RLS-protected and audited.

### Instrument and operations governance

- All seven target instrument families plus the Threadline tolerability candidate were reconciled against the Licensing Pack.
- No NovoPsych-derived content was found in application source, public assets, migrations or automated tests.
- SWAN and other implemented candidates remain limited to private synthetic evaluation pending exact rights and clinical release decisions.
- SNAP-5, RCADS-25, SDQ and Pittsburgh remain metadata-only or unavailable where authoritative content or permission is unresolved.
- Operations Pack proposals were reconciled without appointing owners or authorising production operations.
- Private review, usability, research, pilot and commercial stages are now explicitly separated.

## UX preservation

No clinician or family top-level navigation item was added. Legal information is progressively disclosed in existing Settings and patient Profile views. Administration adds one contextual Legal and privacy section to the established administration navigation. Default Home, Overview, Measures, Care and Thread experiences remain unchanged.

The visual implementation uses the existing Threadline logo, semantic colours, typography, cards, buttons, forms, spacing and single-corner treatment. Browser titles contain no patient identity.

## Strategic pillars

| Pillar | Phase 7.4 support |
| --- | --- |
| Radical Simplicity | Legal and authority controls are contextual, concise and progressively disclosed. No new clinician or family application section was introduced. |
| Embedded Science | Instrument provenance, licensing, scoring, clinical approval and evidence review remain separate governed states. |
| Connected Ecosystem | Consent and authority records are purpose and patient scoped, supporting future voluntary Threadline exchange without assuming permission. |
| Seamless Integration | Policy snapshots, consent events and exports use stable versioned records that can support future authorised exchange while Monitor remains standalone. |

## Verification

### Repository quality gate

- Quality gate: passed for 426 tracked files.
- Vitest: 18 files, 87 tests passed.
- Coverage: 33.23% statements, 26.15% branches, 24.70% functions and 41.25% lines.
- TypeScript: passed with no emit.
- Production build: passed.
- Phase 0 Node test: 1 passed.
- Phase 0 validation: passed.
- Build advisory: the existing `fontkit` chunk remains above 500 kB. This is a non-blocking advisory and was not addressed through unnecessary architecture changes.
- Formal Sonar analysis: not provisioned. The repository quality gate is enforced.

### Live service and permission verification

- Five current demonstration policy versions persisted.
- Clinician, family and administrator accepted only their applicable versions with content-hash snapshots.
- Family policy history could not read another account's acceptance.
- A synthetic Priya data-export authority was granted and withdrawn as two linked immutable events.
- A family account could neither create nor read professional-verification reviews.
- An administrator created a pending manual-review record without changing clinician access approval.
- Required policy and professional-review audit events persisted.
- No external communication was sent.
- Private route returns `401` without the demonstration gate credential.
- `robots.txt` returns `Disallow: /` and application responses retain `X-Robots-Tag: noindex, nofollow`.
- HTTPS, HSTS, CSP, frame, permissions, referrer and no-store headers remain present.

## Benchmark reconciliation

Phase 7.4 changes three rows:

- 10.07 Consent exchange: Partial to Verified.
- 13.07 Offboarding: Not started to Partial.
- 13.16 Support and escalation: Not started to Partial.

Updated 269-row position:

| Status | Count |
| --- | ---: |
| Verified | 124 |
| Partial | 53 |
| Not started | 38 |
| Excluded | 33 |
| Decision required | 11 |
| Deferred | 9 |
| Blocked | 1 |
| Total | 269 |

The row-level delta is in `PHASE_7_4_BENCHMARK_DELTA.csv`. No benchmark wording was deleted or used to authorise additional functionality.

## Screenshots

- `docs/screenshots/phase-7-4/clinician-home.jpg`
- `docs/screenshots/phase-7-4/clinician-legal-privacy-settings.jpg`
- `docs/screenshots/phase-7-4/legal-working-draft.jpg`
- `docs/screenshots/phase-7-4/patient-purpose-specific-authority.jpg`
- `docs/screenshots/phase-7-4/administrator-clinician-governance.jpg`
- `docs/screenshots/phase-7-4/administrator-legal-privacy.jpg`
- `docs/screenshots/phase-7-4/family-home.jpg`
- `docs/screenshots/phase-7-4/family-legal-privacy-settings.jpg`

## Outstanding decisions

P0 decisions before real personal information or clinical use:

1. Identify the operating and contracting entity, jurisdictional model and accountable legal manufacturer.
2. Appoint privacy, clinical safety, safeguarding, security, incident, support, accessibility, evidence and instrument-rights owners.
3. Obtain Australian specialist advice on the whole-product TGA pathway and the Class I or Class IIa function boundaries.
4. Approve the privacy impact assessment, supplier and cross-border map, retention schedule, breach process and production privacy wording.
5. Approve guardian authority, child capacity, assent, confidentiality, disclosure and safety-escalation rules.
6. Approve a manual professional-registration verification procedure, accountable verifier, discrepancy process and recheck period.
7. Resolve exact reproduction, digital implementation, scoring, reporting, modification and commercial rights for every released instrument version.
8. Complete production security, restoration, accessibility and operational exercises.

The complete prioritised list is in `docs/legal/PHASE_7_4_UNRESOLVED_QUESTIONS.md` and the updated release gate.

## Planning integrity

- No real patient data was used.
- No reference repository was modified.
- No Yonder material was obtained or inspected.
- No external communication or licensing contact occurred.
- No new recurring charge was incurred.
- No clinical, legal, regulatory, professional-verification or production-readiness claim is made.
- Phase 7.5 remains unauthorised and has not commenced.
