# Phase 3 completion report

Date: 26 November 2026

Status: stable private checkpoint deployed

## Outcome

Phase 3 establishes persistent multi-informant collection without adding top-level navigation or crowding the approved patient overview. Clinicians can create and revise a patient measurement plan, issue planned or additional requests, create a scoped teacher link, record synthetic reminders, reschedule or cancel requests, and see factual collection readiness. Families can complete parent requests and start eligible independent measurements. Teachers can complete one scoped questionnaire without an account.

The production migration and browser acceptance workflows ran only in the independent Monitor Supabase project. All records used for verification are synthetic.

## Implemented and verified

- Versioned provisional measurement profiles and patient-specific plan history.
- Monthly, quarterly, ad hoc, review-related and custom interval data structures.
- Active, suspended and completed plan states with audited changes.
- Draft, issued, pending, in-progress, completed, overdue, cancelled and expired request states.
- Duplicate open-request prevention.
- Account-free teacher invitations with 256-bit random tokens, SHA-256 hash storage, seven-day default expiry, revocation and one-use enforcement.
- Minimum invitation projection with no patient record, clinician note, family record or other-informant access.
- Questionnaire autosave, reload and resume through real Supabase services.
- Separate parent and teacher result attribution with frozen instrument definitions, original responses and calculation provenance.
- Child-scoped infrastructure for assent, sharing acknowledgement and assistance attribution.
- Family-initiated collection for eligible family-facing definitions.
- Persistent in-app reminder preferences, synthetic delivery history and same-day duplicate prevention.
- Cancellation, rescheduling and factual readiness counts on the clinician home and patient workspace.
- Audit records for plan, request, invitation, reminder and collection actions.

## Acceptance evidence

Live acceptance run:

- Priya plan created and revised from version 1 to version 3.
- Parent request completed by the synthetic family account and resumed from a second authenticated client.
- Teacher request completed through a scoped account-free link and resumed from a second anonymous client.
- Parent and teacher results remained separate.
- Random, replayed and revoked invitation tokens were rejected.
- Past expiry was rejected at invitation creation.
- Direct invitation-table access and anonymous session reads were rejected.
- Family access to the teacher path was rejected.
- Administrator patient access remained zero.
- Duplicate open requests and duplicate reminder deliveries were prevented.
- Existing Phase 1, Phase 2 and Phase 2.1 live regression checks passed.

Automated verification:

- TypeScript: pass.
- Vitest: 8 files, 34 tests passed.
- Production Vite build: pass.
- Live Phase 1 to Phase 2.1 regression suite: pass.
- Live Phase 3 service acceptance suite: pass.
- Private gate, invalid-password rejection, authenticated health endpoint and security headers: pass.
- Desktop clinician Measures view: verified.
- Mobile family home: verified at 390 by 844.
- Mobile teacher invitation and focused questionnaire: verified at 390 by 844.

Stable implementation commit: `30d7ac91e1d9ccb028d02b540bbdd75198c117f0`.

## Competitive benchmark reconciliation

The affected Phase 3 rows were reconciled against the live acceptance evidence. Register integrity remains 269 unique requirements and nine columns.

- Verified: 39.
- Partial: 34.
- Not started: 138.
- Deferred: 10.
- Decision required: 14.
- Excluded: 33.
- Blocked: 1.

Infrastructure-only youth, reminder-delivery, family-monitoring, in-consultation and clinical change-control requirements remain Partial. They were not promoted solely because a schema or interface boundary exists.

## Strategic differentiators

- Radical simplicity: measurement planning stays inside the existing Measures tab, default schedules reduce repeated configuration, and the external contributor sees one focused task.
- SNAP-5 ecosystem: all collection and plan records pin instrument identity and version, allowing an authoritative SNAP-5 definition to enter through governance without a new workflow. No equivalence with SWAN is implied.
- Research-led innovation: profiles and patient schedules are versioned, previous plan context is immutable, and audit records support future controlled evaluation without granting research access.
- Seamless interoperability: request, invitation, result and schedule records carry stable identifiers and provenance suitable for future versioned exchange. No unsupported partner interface was implemented.

## Simplicity preserved

No new top-level navigation was added. The clinician home remains action-oriented, the patient overview remains concise, detailed configuration is disclosed only in Measures, and the family experience remains mobile-first. Instrument limitations and collection state are expressed in plain factual language.

## Limitations and dependencies

- No child questionnaire is active. An authorised definition and approved consent, assent and sharing rules are required.
- Independent family observation, goal and strengths forms remain part of the Phase 4 longitudinal record. The Phase 3 family home currently labels observation entry as planned.
- Reminder delivery is an audited synthetic record. No external email or SMS is sent.
- Automatic background scheduling is represented by an idempotent materialisation service but no new recurring scheduler has been purchased or enabled.
- SWAN remains interim, synthetic-only and separate from SNAP-5.
- The custom domain is still unavailable because the Cloudflare Worker deployment cannot infer the `threadline.com.au` zone for `monitor.threadline.com.au`. The Worker URL remains operational.
- Formal clinical ownership, protocol approval and professional verification remain outside this synthetic demonstrator.

## Phase boundary

Phase 4 has not been claimed in this checkpoint. The next assignment should implement the longitudinal care schema and Living Thread in bounded slices, starting with source-traceable trajectories, medication and intervention history, physical health, observations and goals. Phase 5 remains unauthorised.
