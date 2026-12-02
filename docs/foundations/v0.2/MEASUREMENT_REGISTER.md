# Measurement register v0.1 – provisional

> Handoff note (26 November 2026): read ../README.md and PHASE_0_HANDOFF.md for newer findings and implementation decisions. This is the discovery baseline, not a replacement for the engineering project’s existing documents.

Approved product direction: small instrument library, SNAP-5 core, controlled versioned definitions in code (no admin questionnaire builder). Clinical content not approved by this specification.

| Capability | Respondents | Status / conditions |
|---|---|---|
| SNAP-5 | Parent, teacher | Future core; Phase 0 reports interim SWAN, not SNAP-5; inspect exact current definition, permissions, intended recall period and repeat-monitoring validity; do not assume SNAP-IV equivalence |
| Functional outcomes | Parent, teacher, child | Core structured observations; WFIRS-P candidate subject to licensing and age/respondent fit |
| Tolerability | Parent, child, clinician | Core structured symptom capture; standardised side-effect instrument TBD; collect pretreatment symptoms where relevant |
| Adherence | Parent, child, clinician | Core structured observations; record context, missed doses and barriers |
| Physical health | Clinician/authorised contributor | Core height cm, weight kg, systolic/diastolic mmHg, pulse bpm; BMI from clinically appropriate paired observations; centiles pending approved references |
| Goals | Family, child, clinician | Core personalised measures, not validated scale |
| Everyday observations | Authorised contributors | Core dated narrative |
| RCADS-25 | Eligible caregiver/youth | High priority candidate; confirm permission scope, form and scoring |
| CGI-S, CGI-I | Clinician | High priority candidates; confirm definitions and rights |
| C-GAS, SKAMP | Eligible clinician/teacher | Medium priority candidates |
| CSHQ | Eligible caregiver | Later candidate |

Measurement definition: stable identifier, version, copyright/licence status, intended purpose, eligible age/respondent, language, recall period, item IDs and wording, response options, requiredness, missing rules, scoring algorithm/version, output units/ranges/direction, comparability rules, approval state. Store raw responses and derived result separately. Freeze definition at collection. Changes produce new version; no silent remapping. Scoring is deterministic only when authorised; no severity bands or diagnostic labels by default. Never average parent/teacher ratings; compare only compatible series and preserve time/context.

Collection occasion: request ID, patient, instrument/version, intended respondent, actual contributor, event date and submitted date, assistance, setting, treatment context, response completeness and source. Statuses draft/requested/in-progress/submitted/expired/cancelled; outstanding is not zero. Record corrections as superseding versions.

Profiles: baseline (symptoms, functioning, goals, child perspective, clinical assessment; tolerability and physical when relevant); optimisation (frequent symptom/adherence/tolerability and relevant goals/physical checks); continuing care (before reviews and periodic teacher/child/functional measures). Clinician customises. Exact intervals and age/clinical criteria require clinical review; demo uses clearly labelled fictional cadence, not clinical defaults.

Goals support duration, count, frequency with denominator, subjective rating with anchors, milestone, qualitative observation. Record baseline/date/source, target, direction, unit, reporter, review date and updates. Avoid fabricated percent-progress; show actual baseline/current/target.
