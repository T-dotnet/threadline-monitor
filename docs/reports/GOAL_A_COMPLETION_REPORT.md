# Product Completion Programme Goal A completion report

Date: 27 November 2026  
Goal: Complete Clinical Functionality  
Status: Independently achievable scope implemented and behaviourally verified  
Starting commit: `956bef37e66cfbcc22670795cf3999fa9fced48e`  
Implementation commit: `d389825`  
Branch: `goal-a-complete-clinical-functionality`

## Outcome

Goal A adds bounded clinical recording, structured tolerability and server-controlled provisional growth calculations without changing the frozen expert demonstrator. The implementation preserves raw observations, explicit missingness, informant identity, source provenance and factual clinical boundaries.

The canonical 269-row benchmark now records:

- 155 Verified.
- 45 Partial.
- 19 Not started.
- 7 Decision required.
- 9 Deferred.
- 1 Blocked.
- 33 Excluded.

There are 236 non-excluded requirements. Eighty-one remain incomplete or unresolved, down from 96 at the accepted programme baseline. No requirement identifier was removed and no new exclusion was introduced.

## Functionality implemented

### Clinical information and treatment review

Approved clinicians can add append-only, dated, source-attributed factual records for diagnosis history, symptom summary, impairment by setting, co-occurring conditions, medication initiation and response review, cardiac review, external medication-consent confirmation, misuse or diversion review, poor-response considerations, school performance, peer relationships, mood and anxiety, and daily functioning. Each write creates an audit event.

The interface shows recorded and not-recorded information coverage and explicitly states that this is not diagnostic-criteria coverage. Monitor does not diagnose, prescribe, recommend treatment, calculate a clinical risk or route care.

### Measurement foundation

The existing instrument-independent engine is verified with synthetic technical definitions for configured ADHD total and separate oppositional-domain outputs. Child contribution and in-consultation collection remain supported through the existing generic workflow. No restricted questionnaire content or arbitrary clinical scoring method was introduced.

### Structured tolerability

The Threadline structured tolerability record, version `1.0.0`, captures observation type, explicit response state, severity when answered, reported impact, informant, context, notes and pre-treatment baseline status. Missing states remain nonnumeric. The record is clearly distinguished from a validated side-effect instrument and does not infer medication causality, urgency or treatment action.

### Physical health

Authenticated application users submit raw observations to a private Worker route. The Worker verifies the user, obtains date of birth, reference sex and active configuration from the database, calculates eligible height, weight and BMI values from pinned datasets, then persists raw and derived values through service-only functions. Browsers cannot call those functions or supply trusted derived values directly.

Configuration `cdc-child-growth-provisional` version `2026-11-27` is versioned, reversible and marked `provisional_evaluation`. Unsupported configurations fail closed to raw-only recording. Blood pressure and heart rate remain raw observations without centiles, reference lines, abnormal flags or clinical interpretation.

### Reports and access separation

Clinical report preparation can include clinician-authored factual information and richer tolerability detail. Family report preparation removes clinician-only clinical information. Representative synthetic draft PDFs were generated from the existing report architecture and visually inspected.

## Requirement disposition

Thirty-seven Goal A requirements have an explicit row-level disposition in `docs/reports/GOAL_A_BENCHMARK_DELTA.csv`.

- Fifteen requirements moved to Verified through implemented and executed evidence.
- Three unavailable-instrument requirements moved from Not started to Partial because their controlled technical foundations are now demonstrated without restricted content.
- Five clinical-policy requirements moved from Decision required to Partial because neutral recording is implemented while the substantive clinical decision remains open.
- Height centiles, weight centiles and growth charts remain Partial because scientific suitability and release approval remain unresolved.
- Blood-pressure centiles, heart-rate references, abnormal-value flags and clinical reference lines remain inactive and retain Decision required status.

## Implemented but awaiting approval

| Capability | Engineering state | Approval still required |
|---|---|---|
| CDC height, weight and BMI references | Worker-controlled calculation and persistence complete | Australian clinical suitability, independent specialist validation and clinical release approval |
| Structured tolerability | Versioned factual workflow complete | Clinical review if used beyond synthetic evaluation, plus a separately governed validated instrument if desired |
| Cardiac, misuse, poor-response and consent review records | Neutral recording complete | Approved clinical content, responsible roles, escalation policy and safety review |
| Youth and in-consultation contribution | Generic technical workflow complete | Instrument-specific eligibility, authorised content, assent and sharing policy |
| Configured total and domain scoring | Generic scoring behaviour complete | Authoritative instrument definitions, rights and approved scoring methodology |

## Technically incomplete or unavailable

- Actual youth ADHD, RCADS-25 and SDQ definitions are not active.
- A validated side-effect instrument is not active.
- Blood-pressure centiles and heart-rate reference values are not implemented.
- Abnormal-value flags, clinical reference thresholds and automated triage are not implemented.
- No isolated deployed Goal A Supabase and Worker environment exists, so deployed authentication and end-to-end verification remain outstanding.

These are recorded as exact dependencies rather than treated as generic release blockers.

## Verification

- Application: 23 test files and 129 tests passed.
- Coverage: 48.72% statements, 37.98% branches, 34.90% functions and 59.61% lines.
- Database: 41 migrations, 17 pgTAP suites and 364 assertions passed in isolated PostgreSQL 16.11.
- TypeScript and production build: passed.
- Production dependency audit: no known vulnerabilities.
- Phase 0 repository test and validation: passed.

Detailed evidence is in `docs/reports/GOAL_A_TEST_RESULTS.md` and `docs/reports/artifacts/goal-a/database-tests.json`.

## Radical Simplicity and strategic pillars

- Radical Simplicity: no new primary navigation was introduced. Clinical information, physical health and tolerability remain in the existing Care view with progressive disclosure.
- Embedded Science: calculation identity, version, checksums, method, source references and limitations are persistent and inspectable.
- Connected Ecosystem: the instrument-independent engine and governed instrument boundaries remain intact for future authorised definitions.
- Seamless Integration: Worker and database contracts preserve standalone operation and do not introduce dependencies on SNAP-5, Navigator or HealthLink infrastructure.

## Screenshots and representative reports

Current local synthetic component renders:

- `docs/screenshots/goal-a/clinician-care.png`
- `docs/screenshots/goal-a/family-care.png`

Representative draft report artifacts:

- `docs/reports/artifacts/goal-a/PRIYA_GOAL_A_CLINICAL_REVIEW_REPORT_DRAFT.pdf`, SHA-256 `d3040c2a1d74df64987638cb7a9eb2d6598f6b1591e071f80d6276426f4d7d4d`
- `docs/reports/artifacts/goal-a/PRIYA_GOAL_A_FAMILY_REVIEW_SUMMARY_DRAFT.pdf`, SHA-256 `16ce7ba04ba7586f7f310162a2b271a369474e1ae79cd33f33a6f42e36e8af6a`

The screenshots use the actual React components with a local synthetic state. The PDFs are draft examples, not approved artifacts, and were not written to any patient record.

## Required owner actions

1. Appoint or authorise an appropriate clinical and scientific reviewer to assess the provisional CDC configuration for Australian use and clinical release.
2. Provide authoritative instrument definitions and confirm reproduction and scoring permissions before activating youth ADHD, RCADS-25, SDQ or a validated side-effect instrument.
3. Decide whether Monitor should implement blood-pressure centiles, heart-rate references, abnormal flags or reference lines, then provide the approved references, policy and safety review.
4. Approve clinical content and escalation policy before any cardiac, chest-symptom, misuse, poor-response or consent workflow is allowed to do more than neutral recording.
5. For deployed Goal A verification, provide an already-funded isolated Supabase and Worker environment or approve the additional recurring project cost. No charge has been incurred.

## Release and infrastructure position

No application deployment or remote migration was performed. The historical tag `expert-demonstrator-freeze-2026-11-27`, application commit `48a69a62ebebb052967ec58f8bfffa90e8f7208d`, Worker version `958433b6-b226-4d52-9948-0e574a3c2c39`, private gate, curated records and communication locks remain unchanged.

The Expert Review Guide remains an internal reference draft. No expert engagement, HealthLink compliance work, real-world clinical use or external communication was initiated.

