# Threadline Monitor UX specification

Version: 2.1
Date: 26 November 2026
Status: Active UX authority beneath the live Threadline Style Guide

## Experience objective

Threadline Monitor must make comprehensive measurement-based care feel clear, calm and focused. Radical simplicity is a formal acceptance criterion, not a visual preference.

The exact strategic pillars are Story First, Radical Simplicity, Embedded Science, Seamless Thread and Connected Ecosystem. Default screens remain task-focused. Evidence, ecosystem context, integration detail, legal history and governance controls use progressive disclosure.

The current action-oriented clinician Home, concise patient Overview, mobile-first family experience and Threadline design system are approved. New capability must use progressive disclosure and contextual action before adding persistent navigation or default-screen density.

## Navigation baseline

Clinician top level remains Home, Patients, Resources and Settings. Patient context opens with the Story First Now chapter. Measurements, record detail, sharing and reports remain available through contextual controls and progressive disclosure rather than permanent patient tabs. Routes not yet implemented remain planned, not placeholders that must appear early.

Family navigation remains task-first and mobile-first. Teacher contribution uses a single request-scoped journey without a portal or mandatory account. Administration stays separate from clinical navigation.

Any proposal for a new top-level route must document why an existing contextual action, tab or secondary view cannot safely support the task.

## Evidence rationale interaction

Evidence transparency must remain unobtrusive. Relevant measures, schedules, multi-informant collection, goals, physical monitoring and review steps may expose one consistent information icon or `Why this matters` link. The first layer gives a short plain-language rationale. A popover, drawer or expandable panel then provides source citations, limitations and a path to the Evidence Library.

The interaction must work by keyboard, screen reader, touch and pointer on desktop and mobile. It must not place academic citations throughout default clinical screens, interrupt task completion, imply validation, or add a new top-level route solely for evidence. Administrative evidence maintenance remains outside ordinary clinical navigation.

Production onboarding and communications must use the existing task-first patterns. The outer private gate remains visually and technically separate from registration, email verification, recovery and application authentication.

## Default screen contract

The clinician Home answers:

- What needs attention now?
- Which reviews or measurements are outstanding?
- What changed recently?
- What is the next action?

The patient Overview answers:

- What changed?
- What information is missing or old?
- Which informants disagree or have not responded?
- What happens next?

Detailed charts, item responses, scoring provenance, evidence sources and administrative metadata remain one level deeper. Important uncertainty and missingness must not be hidden to make a screen look simpler.

## Role experiences

### Clinician

Use one focused review flow with autosave, free movement, prefill with provenance, explicit confirmation and an immutable approved report. Reuse facts already available. Never automate clinician judgement.

Phase 5 keeps the review behind one contextual patient action. It does not add a top-level navigation destination or new default-screen density. Review preparation shows concise source-linked facts and missing information first, with provenance details behind disclosure. The section list supports free movement and clear saved states. Clinician working content is not shown to families. Families see only an approved family summary and agreed next steps.

Report history stays on the patient overview. Draft generation, approval, PDF download and amendment actions appear only when relevant. The current two-audience approval pattern is functional but remains a simplicity review item because the benchmark calls for one approval action.

### Family

Show the next task, due state, sharing context and connection status. Questionnaires save and resume. Observations and goals use short focused forms. The experience clearly states that Monitor is not monitored for urgent concerns.

### Teacher

Show requester, purpose, recipient, expected time and the requested form only. Use one question at a time where suitable. Support save and resume within the authorised token. Do not require registration or expose other child data.

### Child

Use age-appropriate content and record assent, assistance and actual contributor. Child confidentiality rules require clinical and legal approval before real use.

### Administrator

Keep account approval and instrument governance separate from patient records. Instrument Library previews are read-only. Do not expose unrestricted definition or scoring authoring.

## Simplicity change review

Every UX change must record:

1. User and task.
2. Existing path and proposed path.
3. New navigation, fields and decisions introduced.
4. Existing information reused.
5. Details moved behind progressive disclosure.
6. Safety, missingness and provenance that must remain visible.
7. Accessibility and responsive behaviour.
8. A simpler alternative considered.

Reject duplicated entry, unexplained status, unnecessary configuration and new screens that do not improve a defined task.

## Evaluation

For affected roles, capture a synthetic baseline before changing a workflow. Record task completion, elapsed time, errors, assistance, abandonment and accessibility findings. Suggested hypotheses such as understanding an overview in about 30 seconds are evaluation prompts only. Safety and evidence fidelity take priority over speed.

The target is WCAG 2.2 AA. Keyboard operation, visible focus, semantic labels, responsive layout, loading and error states, non-colour status cues and chart data alternatives are required.

## Brand

The live Threadline Style Guide and approved common assets are authoritative. Use the full Threadline logo in the application and reserve the brandmark for favicon and application icons. Product names are interface text, not separate logos. Do not inspect or derive from Yonder or competitor assets.

## Phase 4 longitudinal interaction

- The existing five patient tabs remain unchanged.
- Overview answers what needs attention and what has factually changed without adding a chart dashboard.
- Measures contains compatible, informant-separated trajectories with calculation and source details behind disclosure.
- Care contains medication, treatment, tolerability and raw physical-health history. Entry forms remain collapsed until requested.
- Thread becomes the Living Thread, a filterable source-linked chronology combining measurement and everyday care records.
- Family members can add a short everyday observation, a strength or what-helps reflection, and a family-defined goal.
- No screen describes recorded change as a proven treatment effect or presents raw physical values as clinically normal or abnormal.

## Phase 5.2 reporting and evidence interactions

- Report approval remains the final step in the existing guided review and does not add a new clinical route.
- Draft clinical and family narrative is editable in place before approval. The control states that approval creates an immutable version.
- Reviewing clinician, author, approver, version, audience and snapshot status remain visible without expanding technical provenance by default.
- Professional PDFs use the official Threadline logo, Fraunces headings, Inter body text, emerald accents, A4 pagination and concise section hierarchy.
- Measurement charts show separate informant series and connect only compatible instrument and scoring versions.
- Family summaries use plain language, contain only approved family-sharing information and include a clear next review and next steps.
- Clinicians reach the Evidence Library from Settings. Administrators reach it from the existing administration sections. No new top-level clinical navigation item is added.
- Search and topic filtering are immediately available. Detailed provenance, limitations and scientific context use progressive disclosure.
- Reusable `Why this matters` disclosures explain separate informants, monitoring intervals, physical health context and pre-treatment observations without crowding default screens.

## Phase 5.3 communications interactions

- Notification preferences live in existing Settings and do not add top-level clinical navigation.
- Family and clinician default screens remain unchanged. Communications appear only where a workflow already creates an invitation, request, reminder or report-sharing action.
- Administrators use one contextual Communications section for environment status, code-controlled template previews, limits, queue history and controlled retries.
- Email previews show the approved standalone Threadline logo, concise copy, one clear action and a plain-text alternative.
- SMS previews show character count and message units. Patient names and clinical detail are prohibited.
- The review-completion step offers one integrated approval decision, with an explicit family-summary deferral option. Sharing is always a later explicit action.
- Delivery metadata and failures are progressively disclosed. Ordinary clinician and family users never receive an administration dashboard.

## Product Completion Programme Goal A interactions

- Keep the existing five patient tabs. Do not add a clinical-information or tolerability route.
- Place clinician factual records in Care under one coverage summary and two collapsed disclosures for review and entry.
- Describe coverage as recorded inputs, not diagnostic-criteria coverage.
- Keep physical-health entry in its existing disclosure. Show centiles only when provenance is verified and server-controlled, with the provisional approval boundary available in source detail.
- Keep tolerability history concise. Show non-answered states as missing, never as zero. Place the structured entry form behind one disclosure.
- Family users may review authorised factual care history but do not receive clinician-only structured clinical information or its entry controls.
- Draft reports clearly retain synthetic-only, unapproved and draft status. Family projections exclude clinician-only records.

## Phase 7.3 contextual evidence interactions

- The existing clinical navigation remains unchanged. Scientific depth appears only beside the relevant measurement, physical-health, goal, treatment or review context.
- Level 1 uses one keyboard-accessible `Why this matters` disclosure. Related explanations may be grouped under one control to avoid repeated icons.
- Level 2 opens the selected contextual guide inside the existing Evidence Library and moves focus through ordinary semantic page navigation.
- Level 3 presents original research as named links with evidence category and review status. External source links never include patient information.
- All new content shows `Expert review pending` in the private demonstrator. The label cannot be hidden by an evidence category badge.
- Detailed applicability, limitations and content-governance boundaries remain progressively disclosed. Default patient views retain their existing information hierarchy.
- Desktop and mobile checks must cover summary controls, buttons, tabs, source links, focus visibility, keyboard operation and responsive stacking.

## Goal B interaction constraints

- No new primary navigation is introduced. Care communication and resources appear through progressive disclosure in the existing Care view.
- Every care communication surface states that it is not for urgent help, is not continuously monitored and does not provide triage.
- The assisted-completion form asks only for completion mode, helper role, practical help type and response-entry attribution. It explains that questionnaire wording and answer choice remain unchanged.
- Family resource views show only actively shared resources. Clinicians can share or withdraw a resource without exposing an unrestricted content editor.
- Report template choice remains inside the existing clinical review completion flow. Default screens continue to prioritise the current action and concise patient picture.
- Plain-language evidence explanations use the existing contextual evidence registry and remain labelled as pending expert review.

## Goal C interaction constraints

- Ordinary clinician and family navigation remains unchanged. Evidence import stays inside Measures and secure report delivery stays inside the approved report disclosure.
- Integration readiness appears only within the existing administrator Communications section and is progressively disclosed.
- Every integration surface distinguishes internal implementation, synthetic exchange, external verification and commercial readiness.
- Patient matching is exact and shown before confirmation. No fuzzy or name-only match is offered.
- Synthetic acknowledgements explain that system acceptance does not prove human reading or clinical action.
- Provider configuration, credentials, scopes and technical failures are not placed in routine clinical screens.
- The interface never describes interim SWAN as SNAP-5 or internal FHIR mapping as vendor compatibility.

## Goal D interaction constraints

- Platform operations use the existing administrator navigation and add no new global navigation level.
- Account operations remain within Settings. Default clinician, family and patient screens are unchanged.
- Organisation membership is described as optional and never as patient authority.
- Service analytics are aggregated, privacy-safe and explicitly separated from clinical interpretation.
- Health, identity-provider, processing-location and incident detail use progressive disclosure.
- Support forms prohibit patient names, questionnaire responses and clinical details, and state that support is not an emergency service or continuously monitored.
- Session termination, support submission and correction requests provide clear status feedback.
- Mobile controls stack at narrow widths, labels remain visible and destructive actions are explicit.
- Automated accessibility checks supplement, but do not replace, representative-user testing or formal certification.

## Goal D2 interaction constraints

- Sleep, check-in burden, child participation and care-mode transition use existing patient tabs and add no top-level navigation.
- Routine sleep recording remains brief. The diary and optional instruments are clinician-activated and progressively disclosed.
- Expected completion time appears before a respondent starts a bundled check-in. A longer justified check-in names the expected duration and exception rather than silently dropping a measure.
- Validated instruments remain whole. Optional items rotate around them rather than fragmenting their administration.
- Child contributions use simple bounded choices. Open text is restricted to clinician-facilitated consultation. Remote child collection remains off.
- Parent, teacher and child sources are never visually merged. Missing responses remain visible and are not displayed as zero.
- Physical comparisons always show the source limitation. No colour or wording implies diagnosis, urgency or treatment advice.
- The five report types reuse the established professional document design and controlled approval workflow. School output is a monitoring summary, not a diagnostic assessment.

## Goal D2.1 interaction constraints

- Scientific context remains behind the existing evidence disclosure and adds no primary navigation.
- Independent family home clearly states that no care team is connected, entries are not reviewed clinically and Monitor does not interpret results.
- Essential family and child safety wording is prominent rather than hidden in an evidence drawer.
- Remote child collection remains disabled. The synthetic child screen states who would see answers and that the wording is not approved for real use.
- Physical-reference summaries name the exact source and limitation. They do not use normal, abnormal, target, elevated, hypertensive or tachycardic as patient judgements.
- Routine duration targets remain visible product expectations. A clinically required longer check-in is an explicit clinician exception, not silent measure removal.
- Instrument readiness, scientific review and clinical activation are never collapsed into one status.

## Goal D4R Story First interaction constraints

- The patient record opens on a story-led Now chapter, not a tab strip or dashboard of modules.
- The clinician default answers four questions: how is the child doing, what changed, what needs attention and what are we working towards.
- The family default shows the child's story, the next relevant task, a short add-note action, goals and recent observations. Clinician-only tasks never appear.
- Earlier information groups into month chapters and then year disclosures for older history.
- Evidence, record entry, sharing and report functions remain available as contextual controls. They do not compete with the story as equal default destinations.
- Latest and previous compatible results appear together. Expanded trajectories use separate labelled and shape-distinguished series plus an accessible data table.
- Empty and zero-value status decoration is omitted unless the absence itself changes the user's next action.
- Safety, consent, source identity, missingness and provisional clinical status remain visible even when other detail is progressively disclosed.
- Desktop and mobile audits use isolated WREN and ESTUARY synthetic histories at approximately three months, one year and three years.
