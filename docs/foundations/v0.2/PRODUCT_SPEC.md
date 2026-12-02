# Product specification v0.1

> Handoff note (26 November 2026): read ../README.md and PHASE_0_HANDOFF.md for newer findings and implementation decisions. This is the discovery baseline, not a replacement for the engineering project’s existing documents.

26 November 2026 | Threadline Monitor | Private demonstrator

## Purpose and boundaries
General-purpose measurement-based care engine initially configured for paediatric ADHD. Help clinicians, children, families and teachers systematically collect, review and understand outcomes over time; clinician directs care. GPs, paediatricians, psychiatrists and multidisciplinary clinics are equally supported. Independent family tracking may begin before diagnosis; formal clinical MBC starts when an authorised treating clinician connects. Standalone now, unify family experience with Navigator later. No diagnostic classifier, referral triage, prescribing, billing, appointment booking, chat or telehealth. Curated resource library; structured requests, reminders and report sharing; configurable checklists without treatment recommendations.

## Actors and permissions
Family self-registers, manages multiple children with distinct guardian authority and consent; can track SNAP-5, observations, goals and selected wellbeing measures. Child contributes age-appropriate perspective with assent/assistance recorded. Teacher uses expiring scoped link without account; no access to other child data. Individual clinicians self-register with proposed professional verification, optional practice membership; multiple authorised clinicians with designated lead and explicit care relationship. Admin manages membership/configuration, not blanket access to clinical records. External recipient may receive authorised report without full platform adoption. Permissions enforced server-side; child confidentiality, changing guardianship and sharing rules require review before real use.

## Functional domains and acceptance outcomes
1. Identity/care team: add/search patient, invite and revoke contributor, assign lead, enforce per-child scopes.
2. Evidence/baseline: import synthetic Evidence Package, import SNAP-5 authorised synthetic record or start blank; review historical evidence and missing fields, confirm treatment baseline separately.
3. Measurement: versioned instruments, original item responses, respondent eligibility and permitted scoring; distinguish missing from zero and different informants.
4. Collection: configurable default profiles, ad hoc and recurring requests, due dates, scoped links, save/resume, reminders with test outbox, status tracking.
5. Monitoring: source-linked symptom/function/wellbeing/physical trends aligned with treatment and care events; no implied causality or extrapolated pending results.
6. Treatment: record clinician-entered medication name, formulation, dose/unit, frequency, start/change/stop dates, adherence and non-drug interventions; no prescribing.
7. Tolerability: record potential adverse symptoms, presence, frequency/severity/impact, dates and informant; avoid assigning medication cause.
8. Physical health: height, weight, BP, pulse, appropriate BMI; centiles gated on approved references.
9. Goals: family and clinician create personalised goals, baseline/target, unit, cadence, reporter, observations, status; candidate goals from Navigator require agreement.
10. Reviews: prepare from received evidence, allow freely navigable sections, autosave drafts, document decisions, next review and measurement plan; clinician approves report.
11. Thread and AI: chronological dated events, source-linked factual summary of changes and gaps; separate reported vs verified; no clinical inference. New family observations between reviews.
12. Reports/interoperability: versioned family and clinical outputs, approval and authorised sharing, structured import/export, future HealthLink adapters. Resource library curated with source/date and owner.

## Entry pathways
A: Navigator structured authorised snapshot (synthetic fixture now). B: SNAP-5 structured responses (live transport only if synthetic, authorised, isolated and feasible; otherwise working fixture). C: minimal new record; enrich progressively. Preserve historic evidence even when stale; clinician confirms treatment baseline and refreshes measures as appropriate. Do not demand diagnosis or full Navigator intake to begin tracking. Import cannot silently grant consent or merge patients. Keep original report as immutable reference; new monitoring events extend record.

## Demonstration scenario
Synthetic Priya, age 9: import historical parent/teacher evidence and child perspective; connect family and clinician; agree goals; request measurements; receive teacher via secure link and parent via portal; record treatment events and physical measures; add observation; examine separate trends; conduct review, approve report, simulate delivery and schedule next cycle. Include a fresh patient with no Navigator history and an independent family record later linked to clinician. All steps persist after reload. No claim of clinical validation.
