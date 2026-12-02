# Threadline Monitor Phase 4 completion report

Date: 26 November 2026

Status: implemented, verified and deployed to the private synthetic demonstrator.

Deployment: `https://threadline-monitor-private.oliver-136.workers.dev`

The demonstrator remains behind the private access gate and genuine application authentication. It contains synthetic data only and is not clinically approved or suitable for patient care.

## Outcome

Phase 4 adds a persistent longitudinal care record without changing the approved navigation model. Priya's workspace retains Overview, Measures, Care, Thread and Profile. New entry forms and provenance detail remain collapsed until requested.

Implemented functionality:

- compatible, instrument-versioned and scoring-versioned measurement trajectories;
- parent and teacher series kept separate;
- medication identity, formulation, dose, schedule, dose change and adherence event support;
- intervention and clinical review markers;
- structured tolerability observations without causal attribution;
- raw height, weight, blood pressure and heart-rate records, with BMI derived only from paired height and weight;
- personalised goals and dated goal progress;
- strengths, what-helps reflections and everyday observations;
- a filterable, source-linked Living Thread;
- factual changes since the latest recorded review;
- immutable source snapshots, source-record keys, audit events and patient-scoped RLS;
- a coherent synthetic Priya timeline spanning July to November 2026.

## Acceptance results

| Requirement | Result | Evidence |
| --- | --- | --- |
| Longitudinal symptom trajectories | Passed | Four compatible trajectory series are shown by domain and informant. |
| Informants remain separate | Passed | Parent and teacher series, histories and provenance remain distinct. |
| Medication and dose history | Passed | Start and dose-change events persist with formulation, schedule and source keys. |
| Treatment and intervention timeline | Passed | Medication, school and family-support events appear in Care and the Living Thread. |
| Tolerability | Passed within provisional scope | Structured observations persist. No validated adverse-effect score or causal claim is used. |
| Physical health | Passed within raw-data scope | Height, weight, blood pressure, heart rate and derived BMI persist with explicit provenance. No centiles or clinical flags are shown. |
| Goals and outcomes | Passed | A family-defined goal and two dated progress records persist. |
| Strengths and everyday observations | Passed | Family entries persist and appear in the source-linked chronology. |
| Changes since review | Passed | The Overview presents a factual source-record summary without interpretation. |
| Real persistence | Passed | Fresh authenticated sessions returned the persisted longitudinal records. |
| Permission boundaries | Passed | Family clinical writes, administrator patient access and anonymous reads were rejected. |
| Auditability | Passed | All nine required Phase 4 write-action audit events were present. |
| Desktop and mobile browser journeys | Passed | Clinician, family and administrator experiences were checked against the deployed Worker. |

## Synthetic case record

The live Priya record contains:

- 1 clinical review;
- 2 medication events;
- 2 intervention events;
- 2 tolerability observations;
- 2 physical-health observations;
- 1 personalised goal and 2 progress records;
- 2 strength or what-helps reflections;
- 2 everyday observations;
- 8 submitted measurement results across historical and newly collected records.

One duplicated parent measurement dated 14 July 2026 remains from an interrupted synthetic verification run. It is retained as a visible separate source record rather than silently removed. The repeat-safe live test now prevents recurrence. Removing the existing duplicate requires a controlled synthetic-data correction.

## Security and permissions

- Private gate returned HTTP 200.
- Invalid gate password returned HTTP 401.
- Valid gate login and health check returned HTTP 200.
- Synthetic-only mode and required security headers passed.
- Family medication and physical-health writes were rejected.
- Administrator access returned zero patient longitudinal rows.
- Anonymous longitudinal reads were rejected.
- Clinician, family and administrator authentication and role states passed.
- Practice membership remained patient-neutral.

## Automated results

| Check | Result |
| --- | --- |
| TypeScript type check | Passed |
| Vitest | 9 files, 38 tests passed |
| Phase 0 regression | 1 test passed |
| Phase 0 validation | Passed |
| Production build | Passed |
| Live authentication and role test | Passed |
| Live Phase 4 persistence, RLS and audit test | Passed |
| Private gate and security-header test | Passed |

The production build retains route-level splitting. The PatientWorkspace chunk is approximately 54.86 kB before gzip. No production-bundle advisory was introduced by Phase 4.

## Strategic differentiators

### Radical simplicity

The default patient view remains concise. Longitudinal functions live inside the existing tabs. Data-entry forms, calculation provenance and source details use progressive disclosure.

### SNAP-5 ecosystem

The trajectory model is instrument-independent and keeps instrument, version, scoring method, informant and original responses separate. Interim SWAN remains a synthetic development instrument and is not presented as SNAP-5 or an equivalent.

### Research-led innovation

Source snapshots, versioned scoring provenance, immutable longitudinal events and audit records support later governed research-to-product translation. No unapproved threshold, centile or treatment-effect method was introduced.

### Seamless interoperability

Longitudinal records carry source kind, source-record key and original snapshot fields. These prepare versioned exports without creating a live SNAP-5, Navigator, HealthLink or FHIR dependency.

## Clinical and research governance

- Clinical ownership remains unassigned.
- All scoring, tolerability and physical-health interpretations remain provisional.
- Missing responses are not plotted or treated as zero.
- Incompatible instrument or scoring versions are not combined.
- Historical measurements remain labelled by original date and source.
- Recorded changes are descriptive and are not presented as proven treatment effects.
- No centiles, reference lines, thresholds or clinical alerts are implemented.
- The Pittsburgh side-effects family remains metadata-only pending licensing and clinical approval.

## Feature-register reconciliation

The permanent 269-feature register remains 269 rows and 9 columns. Phase 4 evidence changed the reconciliation counts from:

- Verified: 39 to 71;
- Partial: 34 to 56;
- Not started: 138 to 84;
- Excluded: 33 unchanged;
- Deferred: 10 unchanged;
- Decision required: 14 unchanged;
- Blocked: 1 unchanged.

Decision-required rows for centiles, paediatric reference values, abnormal physical-parameter flags and clinical reference lines remain unchanged.

## Screenshots

- [Clinician home](screenshots/phase4/clinician-home-desktop.jpg)
- [Patient overview](screenshots/phase4/patient-overview-desktop.jpg)
- [Measurement trajectories](screenshots/phase4/measurement-trajectories-desktop.jpg)
- [Care timeline](screenshots/phase4/care-timeline-desktop.jpg)
- [Living Thread](screenshots/phase4/living-thread-desktop.jpg)
- [Family home on mobile](screenshots/phase4/family-home-mobile.jpg)
- [Administrator home](screenshots/phase4/administrator-home-desktop.jpg)
- [Instrument Library](screenshots/phase4/instrument-library-desktop.jpg)

## Outstanding issues and decisions

1. The Cloudflare Worker is deployed, but `monitor.threadline.com.au` remains blocked because Wrangler cannot infer the zone for the custom domain. The verified private workers.dev URL remains available.
2. The existing duplicated synthetic parent measurement can be removed only through a controlled data correction. The application does not hide it.
3. Paediatric centiles, blood-pressure centiles, heart-rate reference values, abnormal-parameter flags and clinical reference lines require approved clinical methods and source data.
4. A validated adverse-effect instrument requires licensing, an authoritative definition, scoring validation and clinical approval.
5. SNAP-5, University of Melbourne collaboration, HealthLink and consortium work remain subject to agreements, permissions and technical specifications.

No Phase 5 implementation has commenced.
