# Threadline Monitor independent evaluation guide

Release candidate date: 26 November 2026

## Evaluation boundary

Threadline Monitor is a private synthetic demonstrator. It is not clinically approved, not suitable for patient care and not an emergency or continuously monitored service. Do not enter real patient, family, clinician, teacher or provider information. Automated verification and this guide are not independent usability research.

The frozen release identifier is the Phase 7.5 Git commit and Cloudflare Worker version recorded in `PHASE_7_5_COMPLETION_REPORT.md`. Use the private Workers.dev URL and existing outer-gate credentials, then one of the established synthetic accounts:

- `clinician.monitor@threadline.com.au`
- `family.monitor@threadline.com.au`
- `admin.monitor@threadline.com.au`

Passwords and private-gate credentials are distributed separately and never stored in this guide.

## Synthetic starting states

| Patient | State | Intended reviewer journey |
|---|---|---|
| Priya | Flagship complex longitudinal record | Historical evidence, measurement history, treatment context, review, reports and sharing |
| Anika | Existing independent family record | Family-only starting point and independent monitoring |
| Aria | Additional independent family record | Minimum-friction family journey |
| Eli | Initial clinical baseline | Open parent and teacher requests with baseline context |
| Noah | Active treatment monitoring | Clinician-only synthetic treatment and tolerability context |
| Zoe | Established continuing care | Connected family, prior review context and personalised goal |

All names and records are synthetic. Treatment labels are demonstrator placeholders and are not clinical recommendations.

## Repeatable tasks

### Clinician

1. Sign in and identify the highest-priority action without opening every patient.
2. Open Priya, distinguish parent and teacher contributions, inspect original measurement responses and review evidence provenance.
3. Resume or complete a measurement, then confirm it persists after sign-out and sign-in.
4. Prepare a review, compare history, inspect a report preview and identify the separate approval and sharing boundaries.
5. Open Eli and explain why this is an initial baseline state.
6. Open Noah and locate treatment and tolerability context without interpreting the software as prescribing advice.
7. Export Priya's structured record and locate schema version, checksum and provenance.

### Family

1. Sign in on a mobile viewport and distinguish independent and clinician-connected children.
2. Open Aria or Anika and begin an available family measurement.
3. Open Priya or Zoe and identify family-visible actions and explicitly shared summaries.
4. Locate policy, consent, data-access and account-closure request information.

### Teacher or child invited participant

1. Use only a supplied synthetic invitation link.
2. Identify who requested the contribution and who can receive the answers.
3. Confirm the participation notice or child assent and sharing statements.
4. Save an incomplete response, return, and confirm resumption.
5. Verify an expired, revoked or used link does not permit a new submission.

### Administrator

1. Review pending clinician access and distinguish demonstrator approval from professional registration verification.
2. Inspect the seven-family Instrument Library and separate implementation, licensing and clinical-release status.
3. Preview a governed definition without unrestricted authoring.
4. Inspect communications configuration, production lock, quotas and delivery history.
5. Review evidence status, versioning, limitations and literature suggestions.

## Evaluation measures

Record task completion, time on task, backtracking, errors, requests for help, confidence, perceived burden and observations about default-screen restraint. Requirement 14.06 must be treated as a maximum navigation budget until the product owner decides whether exact counts are intended. Do not convert a small synthetic review into a clinical effectiveness or safety claim.

## Evidence fixtures

- SNAP exchange fixtures: `test/fixtures/snap5-exchange` and the versioned exchange contracts in `src/contracts` or `docs/interoperability`.
- Evidence Package fixtures: `src/data/import-fixtures.ts` and contract tests.
- HealthLink scenarios: positive acknowledgement, negative acknowledgement, controlled retry, duplicate prevention and amended report paths in `test/secure-messaging.test.ts` and the synthetic live suite.
- Reports: deterministic clinical and family PDF generation from approved synthetic review snapshots.
- Evidence Library: 15 contextual explanations, original publication links, limitations and review status.

## Reset and contamination control

Do not delete or restore the active demonstrator. Before a session, run the Phase 7.5 starting-state verifier. If a task creates a new record, use a unique `Evaluation <date> <sequence>` synthetic label and record it in the session log. Reset through a fresh isolated Supabase project or a product-owner-approved synthetic reseed, never by editing approved reports or immutable source records.

For a formal repeatable study, clone or restore to an isolated authorised project, apply the full migration history, bootstrap the synthetic accounts, run `seed-phase75-demo.mjs`, verify all delivery flags are disabled and record the starting-state checksum. This requires owner approval if it creates a charge.

## Known limitations

- Custom domain is not operational; use the private Workers.dev URL.
- Policies are working drafts and professional account approval is not registration verification.
- SWAN is interim and only authorised instrument definitions may be displayed.
- SNAP-5, Navigator, HealthLink and SMART on FHIR are synthetic or deferred boundaries, not live connections.
- Contextual explanations remain in review and provide general science, not patient-specific recommendations.
- No independent penetration, accessibility-conformance, usability or clinical-safety certification has been completed.
- Real email and SMS delivery is locked.
