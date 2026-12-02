# Threadline Monitor product specification

Version: 2.1
Date: 26 November 2026
Status: Active programme specification for the private synthetic demonstrator

This document reconciles the immutable v0.1 specification, accepted Phase 0 findings, completed Phases 1 to 2.1, and the Strategic Development Mandate v2.1. Newer verified engineering decisions and the governance registers remain authoritative where historical concepts differ.

## Product purpose

Threadline Monitor is a general measurement-based care platform initially configured for paediatric ADHD. It helps clinicians, children, families and teachers collect, preserve, review and share longitudinal evidence without replacing clinical judgement.

The product objective is functional completeness for relevant ongoing measurement-based care with an exceptionally simple experience. Competitive parity is a foundation for scope assessment, not permission to copy Zendra Navigator or add its entire feature set.

Product statement: **Measurement-based care, made simple.**

## Enduring principles and differentiators

Every approved phase must protect clinical rigour, functional completeness, radical simplicity and seamless interoperability.

The exact five strategic pillars are:

1. **Story First:** organise the experience around the child's current story, meaningful change, immediate action and earlier chapters rather than system records or data types.
2. **Radical Simplicity:** deliver comprehensive workflows through focused default screens, progressive disclosure, reuse of existing information and clear next actions.
3. **Embedded Science:** support governed translation of approved evidence and methods into versioned product configuration without assuming collaboration, endorsement or data access.
4. **Seamless Thread:** preserve consented continuity, original attribution and understandable history across people, time and products without implying equivalence or causation.
5. **Connected Ecosystem:** preserve SNAP-5 independence and scientific integrity while supporting optional, consented continuity through provider-independent, versioned adapters. Monitor remains fully useful as a standalone product.

## Product boundary

Monitor covers the ongoing care cycle:

1. Establish a patient record from an authorised Evidence Package, an authorised measurement import or minimum direct entry.
2. Connect an explicitly authorised care team.
3. Review historical evidence and confirm a treatment baseline separately.
4. Collect compatible measures from eligible informants.
5. Track symptoms, functioning, wellbeing, tolerability, physical health, adherence, treatment events and personalised goals.
6. Prepare, conduct and approve a focused clinical review.
7. Share an approved report through an authorised channel.
8. Schedule the next measurement and review cycle.

Independent family monitoring may precede a clinical relationship. A clinician connection must not silently change consent, access, provenance or the meaning of historical evidence.

Monitor is not an EMR, referral service or practice-management platform. It excludes referral and eligibility triage, waitlists, diagnosis or classification, prescribing, medication recommendations, interaction analysis, appointment booking, billing, accounting, unrestricted messaging, unrestricted questionnaire authoring and therapy delivery. Ambient transcription, enterprise SSO and other deferred functions require separate approval.

## Users and authority

- Clinicians may register independently or belong to an optional practice. Practice membership never grants patient access.
- Demonstrator clinician approval controls access only. It is not professional registration verification.
- Families receive child-specific access through an explicit relationship and may begin independently where authorised.
- Teachers contribute through a future expiring, request-scoped link without a mandatory account and without access to other patient information.
- Children contribute with age-appropriate assent, assistance attribution and confidentiality controls when approved.
- Administrators govern accounts, instrument metadata and synthetic availability without blanket access to patient records.
- External recipients may receive an approved minimum-necessary report without becoming Monitor users.

## Functional requirements

### Identity, evidence and baseline

Patient authority is relationship-based and purpose-based. Imports require schema validation, preview, explicit identity matching, consent or authority, immutable source snapshots, idempotency and audit. Historical evidence is never automatically represented as a treatment baseline.

### Measurement and collection

Instrument definitions, response semantics and scoring methods are versioned and code-controlled. Original responses, missingness, contributor, informant, dates, context, definition checksum and calculation provenance remain traceable. Different informants and incompatible versions are not silently combined.

Collection supports save and resume, explicit missing-response states and role-appropriate presentation. Future scheduling, reminders, teacher links and child contribution must use approved versioned programme configuration.

### Longitudinal care

Monitor will support compatible trajectories for symptoms, function, wellbeing, tolerability, physical observations, adherence, treatment events and goals. Charts and summaries must expose data age, source, missingness and compatibility. Reported changes are not presented as proven treatment effects.

### Review and reporting

The target review is one focused, freely navigable flow with autosave, provenance-aware reuse, explicit clinician confirmation and one approval action. Approved reports are immutable versions linked to their source facts. Transport acceptance is not represented as receipt or filing.

Phase 5 implements this as a versioned review instance that pins a source snapshot and provisional checklist configuration. Sections may be completed in any order, saved, resumed, deferred or marked not applicable with a reason. Clinicians record findings and decisions directly. The system produces separate clinician and family drafts through deterministic factual assembly, then preserves approved versions as immutable records with amendment lineage. The current demonstrator uses separate audience approval actions. A single combined approval action remains a simplicity decision.

Care plans are versioned records containing only clinician-confirmed and family-approved content. The application does not generate treatment recommendations, prescribing advice or causal claims. Synthetic delivery records can represent prepared, sent, acknowledged, failed or cancelled states without implying that any external message was sent.

### Administration and governance

The Instrument Library remains a controlled catalogue rather than an authoring interface. Technical implementation, licensing, clinical approval, lifecycle and availability remain separate. Clinical activation requires an appropriately authorised process that does not yet exist.

### Evidence transparency

Monitor's permanent target includes a versioned Evidence Library and structured feature-to-evidence relationships. Records distinguish academic evidence, guideline recommendations, product design rationale and independently validated Monitor functionality. Relevant clinical workflows may expose a concise plain-language rationale and sources under progressive disclosure. A citation must never be presented as clinical validation of Monitor.

Evidence administration preserves provenance, review dates, proposed changes and audit history. Expert literature suggestions remain unendorsed until reviewed. The product does not reproduce copyrighted publications without appropriate rights and is not intended to become a comprehensive academic-reference manager.

### Production-style account lifecycle and communications

The launch-ready target includes clinician access requests and professional information, family registration and invitations, email verification, password recovery, account settings, suspension, revocation and versioned acceptance of terms, privacy, consent and child-assent arrangements. These capabilities remain behind the private demonstration gate during development and expert review. The gate is a deployment control independent of application authentication.

Transactional email and SMS require separate Monitor credentials, versioned Threadline templates, minimum-necessary content, secure scoped links, preferences, delivery history, retry, idempotency, audit and explicit test-to-production activation. Ordinary email and SMS must not contain sensitive clinical detail. External sending and additional charges require separate approval.

### Launch and expert-review sequence

Monitor completes the core clinical product and Phase 5.1 research translation before evidence transparency, communications, integrations, production onboarding, governance, legal, quality assurance and expert-review preparation. Phase 8 consolidates external feedback. Phase 9 is the release gate. These roadmap packages do not expand the clinical intended purpose or authorise real-world care.

## Strategic ecosystem requirements

### SNAP-5

SNAP-5 is the preferred future core ADHD instrument when its authoritative definition, rights, scoring and longitudinal use are confirmed. SWAN remains a distinct interim instrument. Monitor must work without snap5.org, use no shared credentials or databases, and require an optional authorised transfer. No consortium endorsement or access is assumed.

### Research translation

Published and authorised research can influence product requirements only through the research translation register, clinical and legal review, versioned configuration, implementation tests and approved release. Unpublished or restricted material stays outside the repository unless expressly authorised. Research access and export remain disabled.

### Interoperability

Monitor remains fully functional when external systems are unavailable. HealthLink is the preferred initial partner direction, subject to supported interfaces and agreements. Inform, Contribute and Interact are integration capability levels, not product delivery phase numbers.

## Simplicity acceptance

Every feature proposal must identify the user problem, the simplest safe approach, information reused, new required inputs, navigation impact and details hidden behind progressive disclosure. No new top-level route is added solely to satisfy a benchmark row.

Each affected role requires a synthetic task walkthrough, before and after screenshots, accessibility evidence and a record of task completion, errors, assistance and abandonment when evaluation is authorised. Suggested timing hypotheses are evaluation inputs, not clinical or superiority claims.

## Release boundaries

The current deployment is private and synthetic-only. It is not clinically approved or suitable for patient care. Clinical or commercial release requires a clinical owner, approved protocols, instrument permissions, privacy and residency review, regulatory and safety assessment, service security, usability validation, partner agreements and operational readiness.

The 269-row benchmark is a traceability register. It does not authorise immediate implementation. Row-level status and sequencing are maintained in `docs/strategy/FEATURE_RECONCILIATION.csv`.

## Product Completion Programme Goal A boundary

Goal A completes neutral clinical information, treatment review, tolerability and functional-outcome recording within the existing patient workspace. The application may store clinician-confirmed or reported information, completion states, dates, settings, informants and provenance. It does not determine diagnosis, prescribe, recommend treatment, calculate clinical risk or route urgent care.

The measurement engine remains instrument-independent. Technical readiness for child contribution, aggregate totals and separate domains does not make unavailable instrument families active. SNAP-5, RCADS-25, SDQ and Pittsburgh content and scoring remain controlled by authoritative-definition, rights and clinical-release gates.

The provisional CDC growth configuration supports synthetic server-controlled evaluation for height, weight and BMI only. Active configuration does not mean clinically approved. Blood-pressure centiles, heart-rate references, abnormal-value flags and clinical reference lines remain inactive.

The historical demonstrator freeze remains unchanged. Goal A is not deployed to it and does not authorise real-world care, expert engagement or commercial release.

## Phase 4 longitudinal care boundary

Monitor provides a source-traceable view of measurements, medication and dosage events, interventions, tolerability, raw physical health, personalised goals, strengths and everyday observations. Parent, teacher, child and clinician contributions remain distinct. Historical events retain their original dates and source identities.

The Living Thread and changes-since-review summary are deterministic factual views over persisted records. They are not clinical interpretations and do not claim that treatment caused an observed change. Paediatric centiles, clinical reference lines, adverse-event escalation, medication decision support and validated side-effect scoring remain outside the approved implementation boundary pending appropriate clinical governance and authorised sources.

## Phase 5.2 professional reporting and evidence transparency

Monitor generates separate professional Clinical Review Reports and plain-language Family Review Summaries from persisted review snapshots. Draft narrative can be edited before approval. Approved versions remain immutable, amendments create a new version, revocation retains the original record and delivery remains provider-independent. Reviewing clinician, author and approver are recorded as separate roles even when the same authorised synthetic identity performs more than one role.

Reports use searchable A4 PDF output, dynamic pagination, Threadline presentation, separate informant measurement series, actual pinned CDC height and weight reference curves, explicit limitations and an immutable evidence citation snapshot. Teacher and child information is excluded from the family projection unless separately authorised. No report presents a recorded change as a proven treatment effect.

The Evidence Library provides a persistent searchable catalogue, feature-to-evidence mappings, limitations, provenance and structured export. Administrators govern reference summaries, mappings, contextual explanations and literature suggestion triage through audited functions. A citation supports transparency and rationale only. It does not establish clinical validation, regulatory approval or endorsement of Monitor.

The private demonstrator includes 15 contextual scientific explanations across physical health, measurement, treatment context, goals, child perspective and structured reviews. Each follows three levels: a compact Why this matters explanation in workflow, a detailed Evidence Library entry with applicability and limitations, and original research links. All supplied content remains pending expert review. P1 expert questions block publication and clinical release, but not private synthetic demonstration.

Contextual explanations provide general scientific education only. They do not interpret an individual measurement, identify clinical significance, provide reassurance or warning, recommend treatment, create a risk assessment, claim that Monitor is validated, or present a proposed configuration as established science.

Monitor's regulatory product strategy is to retain clinical usefulness while seeking the lowest defensible burden. Class I ARTG inclusion is an acceptable possible commercial outcome. The actual behaviour and intended purpose govern, and clinically useful functionality is not removed or inaccurately described solely to seek a lower classification.

## Phase 5.3 transactional communications

Monitor supports versioned transactional email and concise SMS templates for account, invitation, measurement, reminder, review and report-availability journeys. Persistent notification preferences distinguish optional reminders from necessary account and security messages. Event scheduling is repeat-safe, request completion cancels later reminders, delivery attempts are audited and ordinary messages exclude clinical detail.

The demonstrator supports synthetic delivery and an administrator-controlled restricted test mode. Production delivery remains structurally disabled. SMTP2GO configuration is independent for Monitor, uses the AU endpoint and may send only to the Worker-level synthetic allowlist until a later release decision. No marketing, campaign or unrestricted authoring capability is included.

Clinical and family report approval is presented as one review-completion decision while preserving separate immutable report versions. A clinician may defer the family summary. Approval never shares a report automatically, and family access requires a distinct audited sharing action.

## Product Completion Programme Goal B

Monitor provides structured in-app care communication between authorised clinicians and linked family members. Communication is patient-scoped, auditable and limited to information requests, clarification, administration and care coordination. It is not an emergency channel, triage service or continuously monitored inbox.

Questionnaire participation records whether the respondent completed independently or with practical help. When help is used, Monitor preserves the helper role, help type and who entered the responses. Helpers may read, navigate or enter the respondent's answers but may not change approved wording or choose an answer. Remote child collection remains disabled pending specialist approval.

The governed resource library stores versioned metadata, authoritative links, applicability, review status and sharing permission. Clinicians may share approved links with family. Monitor does not reproduce restricted content or convert general information into a patient-specific recommendation.

Reports use code-controlled templates for clinical review, family summary, discharge, School Progress Summary, diagnostic background and primary care updates. Clinicians remain responsible for content and approval. School documents stay within the measurement-based care scope and do not constitute a full educational or diagnostic assessment. Historical approved School Monitoring Summary artifacts retain their original title and bytes.

## Product Completion Programme Goal C

Monitor supports provider-independent, versioned technical exchange through Evidence Package 1.0, Measurement Exchange 1.0, Structured Review Return 1.0, internal FHIR R4 mappings and SMART App Launch foundations. All current execution is synthetic and local.

Cross-product transfer requires explicit authority, exact patient identifier and namespace, source and instrument identity, original dates and informants, integrity validation, duplicate prevention, correction lineage and audit. Withdrawal stops or changes future reliance without silently deleting retained clinical provenance.

Inform, Contribute and Interact remain distinct maturity levels. Inform has a complete synthetic report-messaging lifecycle. Contribute has a provider-independent structured review return but no confirmed SmartForms interface. Interact has local SMART and FHIR foundations but no vendor registration or compatibility claim.

Monitor remains fully functional without an integration. No shared database, public partner endpoint, live HealthLink connectivity, external communication or provider-specific workflow is introduced by Goal C.

## Product Completion Programme Goal D

Monitor supports independent clinicians and optional practice membership with invitation, role, withdrawal and offboarding workflows. Practice membership does not grant patient access. Account settings provide session termination, concise onboarding guidance, scoped support requests, record-correction requests, processing-location visibility and access-entitlement status.

Restricted administrators can oversee organisation membership, privacy-safe service metrics, safe component health, support status, governance configuration, recovery evidence and entitlements from one progressively disclosed Operations section. Administrators do not gain patient access through these capabilities.

Operational analytics describe workflow counts, failures and duration without patient or clinical identifiers. They are not research analytics and do not establish clinical effectiveness. Support is not an emergency service and is not continuously monitored.

Retention rules, external identity providers, payment collection, automatic deletion, production monitoring and external alerting remain disabled or unconfigured. Goal D does not approve pricing, billing, live SSO, production recovery claims, external communications or real-world clinical use.

## Goal D2 product completion boundary

Monitor now supports a provisional seven-stage paediatric ADHD monitoring programme, one longitudinal sleep record, respondent-specific check-in budgets, clinician-facilitated child participation, authorised family-to-clinician transition, server-controlled physical references and five controlled professional report families.

The default experience remains concise. Sleep, child participation and transition controls appear inside existing patient views through progressive disclosure. No questionnaire builder, autonomous diagnosis, prescribing, treatment selection, clinical triage or unrestricted report designer is introduced.

Instrument content remains independently governed. PROMIS sleep and CSHQ are metadata-only until authoritative content, electronic permissions, scoring and clinical approval are available. Remote child collection remains disabled. Physical references are factual and provisional. The application is synthetic-only and not approved for clinical use.

The canonical 269-row benchmark remains the product acceptance register. Goal D2 adds a separate supplementary register for newly approved functionality without changing the denominator or the accepted 33 exclusions.

## Goal D2.1 scientific boundary

Monitor provides versioned scientific reference methods and plain-language contextual explanations without converting evidence into patient-specific advice. The private synthetic demonstrator may show content that is still in scientific review, but demonstration visibility does not mean clinical activation.

The selected growth method uses pinned CDC data and linear age interpolation. The selected resting-pulse method uses verified NHANES age-group and sex brackets. Both are descriptive population comparisons with visible provenance and limitations. AAP table-based blood-pressure comparison remains structural only because restricted values and clinical approval are unresolved.

PROMIS sleep forms, RCADS-25, SDQ, SNAP-5 and CSHQ remain unavailable unless their authoritative definitions, applicable rights, scoring and clinical approval are complete. Generic local scoring infrastructure must never be represented as instrument availability. SWAN remains a conservative complete-response interim measure. WFIRS-P missing and not-applicable states remain distinct.

Factual longitudinal differences require an exact compatible series. Monitor does not label reliable change, clinical significance or treatment effect. Family and child content remains separately versioned, in review and not activated for real-patient use.

## Goal D4R: Story First and radical simplicity

Monitor is organised around the child's evolving story, not application modules. The five permanent product pillars are Story First, Radical Simplicity, Embedded Science, Seamless Thread and Connected Ecosystem.

The clinician patient record opens with Now: how the child is doing, what changed, what needs attention, current goals and relevant life context. Earlier information is grouped into progressively disclosed chapters. The family experience opens with the child's story, one current task when applicable, a short observation action, goals, recent observations and earlier chapters.

All existing governed capabilities remain available through contextual controls for evidence, record information, care team and sharing, and reports and export. This structure replaces the former tab set. It does not create a second competing destination.

Compatible measurement results may share a time axis, but every informant, individual rater, instrument version and scoring method remains a distinct labelled series. Missing responses are not plotted. Treatment events are factual temporal context and never evidence of treatment effect.

The Product Simplicity Acceptance Contract under `docs/simplicity` is a standing product gate. Its targets are evaluation objectives and must not be presented as completed human usability research or formal accessibility certification.
