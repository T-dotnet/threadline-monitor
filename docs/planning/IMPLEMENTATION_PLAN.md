# Implementation plan v0.4

The Strategic Development Mandate v2.1 governs all remaining phases. It does not authorise every benchmark requirement. The row-level reconciliation under `docs/strategy` controls traceability and proposed sequencing.

## Phase 0: establish

Status: Complete and published at `129c20e`, tagged `phase-0-2026-11-26`.

Delivered: local Git repository, specification manifest, pinned reference audit, infrastructure proposal, refined architecture, logical schema, test strategy, evidence contract, ADRs, decision log, IP provenance register, and blocker list.

Gate: owner resolves the required Phase 1 decisions. Remote and cloud provisioning remain excluded.

## Phase 1: approved application foundation

Status: Implemented and verified on 26 November 2026. Canonical-domain attachment remains an infrastructure blocker.

Deliver independent application and deployment foundations; Threadline Style Guide implementation; Supabase authentication and patient-scoped permissions; clinician and family shells; patient and care-team management; synthetic persistent records; an action-oriented clinician home; a concise patient overview; versioned synthetic Evidence Package and measurement import paths; automated tests; and security foundations.

The Phase 1 import slice must stage a preview, require explicit patient confirmation, verify checksum and schema version, preserve the original package, remain idempotent, reject subject mismatch, and record audit outcomes. It must not imply live Navigator or SNAP-5 compatibility.

Gate result: genuine Supabase Auth and hosted RLS paths passed for pending clinician, approved clinician, family, relationship-scoped patient access, forbidden family privilege escalation, and practice membership neutrality. Reload persistence, versioned imports, audit creation, Threadline tokens, and synthetic-only claims passed. Rejected and suspended account browser journeys remain covered structurally and by the same status gate but were not destructively exercised against the approved clinician account.

Approved additions: optional practice membership without implicit patient access; genuine administrative clinician approval states; private Cloudflare demonstration gate; and `monitor.threadline.com.au` as the canonical application domain.

## Phase 2: evidence and instrument foundation

Status: implemented and deployed to the private demonstrator on 26 November 2026.

Delivered: versioned and content-hashed instrument definitions; frozen definition snapshots; parent and teacher eligibility; configurable rendering for single-choice, numeric, boolean and text responses; explicit answered, nil, not-applicable and not-collected states; Supabase autosave and session resumption; domain-mean scoring with versioned calculation provenance; immutable submitted sessions; original-response inspection; persistent history; historical Evidence Package and measurement review; duplicate-safe imports; and clinician-confirmed historical or treatment baselines.

Gate result: a real parent draft persisted across a full browser reload, and a real teacher questionnaire submitted all 18 responses against Supabase. Historical parent and newly collected teacher contributions remained separate. The result retained its definition hash, scoring version, answered counts and all original responses. Family access to the teacher workflow was rejected. The live private gate and security-header checks passed.

Implement the versioned Evidence Package validator, preview and confirm import, immutable source snapshot, idempotency, conflict handling, instrument registry, collection definition snapshot, raw responses, and traceable derived results. Add the synthetic Priya fixture only after the fixture fields are approved.

Gate: duplicate import creates no duplicate evidence, patient mismatch blocks import, historic evidence remains source-linked, missing values stay distinct from zero, and incompatible versions cannot be merged silently.

## Phase 3: collection slice

Status: stable private Phase 3 checkpoint on 26 November 2026. The live migration, authenticated parent workflow, account-free teacher workflow, persistence, token-negative tests, role isolation, responsive browser checks and private Worker deployment passed. See `docs/reports/PHASE_3_COMPLETION_REPORT.md`.

Add family mobile collection, expiring teacher links, child contribution with assistance and assent metadata, recurring and ad hoc requests, save and resume, due state, and simulated reminders.

Implemented: versioned provisional profiles and patient plans; individual schedule revisions; recurring, ad hoc and review-related requests; full request lifecycle; duplicate prevention; expiring hashed one-use invitations; account-free teacher questionnaire autosave and submission; child participation metadata boundary; family-initiated eligible measures; synthetic reminder history and preferences; cancellation and rescheduling; and factual review-readiness counts within existing screens.

Deferred within Phase 3: an end-to-end child contribution requires an authorised child definition and approved sharing rules. Everyday observations, goals and strengths are implemented in Phase 4 as persistent longitudinal records rather than duplicated Phase 3 forms.

Strategic obligations: preserve the approved default screens and use contextual task actions; support voluntary entry from authorised evidence without forced re-entry; pin versioned schedule and collection context; do not introduce a speculative partner integration.

Gate: scope, expiry, revocation, replay, respondent, assistance, and persistence tests pass on desktop and mobile.

## Phase 4: longitudinal care record

Add separate respondent series, treatment events, adherence, tolerability, physical observations, goals, everyday observations, and source-linked trends.

Strategic obligations: keep detail one level deeper, compare only compatible trajectories, retain baseline and protocol lineage, define metric denominators and preserve canonical observations and care events.

Gate: units, dates, missingness, version comparability, and treatment overlays are correct. The UI makes no causal claim.

## Phase 5: review and reporting

Status: implemented against the private synthetic demonstrator on 26 November 2026. Final deployment and browser evidence are recorded in `docs/reports/PHASE_5_COMPLETION_REPORT.md`.

Add saved review drafts, freely navigable sections, provenance-aware prefill, decisions and next plan, deterministic factual summary, clinician approval, immutable report version, family view, and permission-aware sharing.

Implemented: controlled duplicate correction without deletion; versioned review configurations and source snapshots; baseline, treatment-initiation, treatment-optimisation, continuing-care and ad hoc review types; freely navigable saved sections; provisional checklist prompts; clinician findings and decisions; versioned care plans; deterministic audience-specific synthesis; immutable approved reports; amendments; professional PDF downloads; synthetic provider-independent delivery records; and closed-loop next-review actions.

Deferred: clinical approval of the provisional review protocol; a decision on one combined approval action versus separate clinician and family approvals; live HealthLink or other external delivery; recipient-directory verification; consent enforcement for external transport; external AI; prescribing support; recommendations; and Phase 6 adapters.

Strategic obligations: deliver one focused review with no duplicate entry, retain source measurements and configuration lineage, and prepare a secure-report lifecycle without live transport unless separately approved.

Gate: every displayed claim has a source, drafts survive interruption, approved versions do not mutate, and sharing respects consent and revocation.

## Phase 5.1: clinical measurement and research translation

Status: authorised and in progress. This phase takes priority over later roadmap packages.

Complete code-controlled Tier A instrument definitions and scoring, versioned candidate monitoring stages, physical-health reference calculations, provenance, schedule completeness, research-to-product governance and the full 269-row reconciliation. Preserve the existing report generation, approval, immutable versioning, provenance and delivery architecture while separate report designs are prepared.

Gate: permitted definitions validate against the universal engine; missing and not-applicable responses remain distinct from zero; client and server scoring agree; growth calculations retain reference checksums and parameters; monitoring stages create immutable plan versions; the Priya report snapshot excludes credentials and infrastructure details; and all 269 benchmark rows have current evidence, status and dependencies.

Explicit exclusions: RCADS content in Git or external demonstration, SDQ or Pittsburgh wording, BP centiles, heart-rate norms, abnormal-parameter flags, live clinical activation, external messages, new spend, and Phase 6.

## Phase 5.2: evidence transparency

Status: implemented for synthetic and restricted test operation on 26 November 2026. Production delivery remains disabled.

Build a compact Evidence Library from the existing reference registers. Store versioned citations, links, categories, topics, summaries, findings, product rationale, limitations, review history and related publications. Maintain many-to-many feature mappings that distinguish published evidence, guideline recommendations, product rationale and validated Monitor outcomes. Relevant workflows may expose one unobtrusive `Why this matters` interaction with plain-language rationale and sources under progressive disclosure.

Administration must preserve provenance, review and audit history. Proposed expert literature remains unendorsed until reviewed. Do not reproduce publications without rights, imply validation from citation, or create a comprehensive academic-reference manager. Complete this package before the Expert Review Guide.

## Phase 5.3: communications and notifications

Status: implemented for synthetic operation on 26 November 2026. Restricted test infrastructure is present but external delivery has not been authorised or exercised.

Implement transactional email and SMS only after SMTP2GO account access, Australian processing, retention, sender verification, SMS Sender ID, pricing and separate Monitor credentials are confirmed. Cover registration, verification, recovery, approvals, invitations, measurement requests and reminders, review reminders, report availability and security notices. Templates must be branded, versioned, content-minimised and auditable. Scheduling, preferences, delivery history, retry, failure handling, idempotency, restricted test mode and production activation controls are required.

Gate: no sensitive clinical information appears in ordinary messages; secure links retain scope and expiry; duplicates and retries are safe; test mode cannot contact unapproved recipients; and no external message or charge occurs without explicit authorisation.

## Phase 6: integration adapters

Status: implemented and deployed for synthetic exchange on 26 November 2026. No external partner transport is active.

Phase 6.1 delivers Measurement Exchange 1.0 and a voluntary synthetic snap5.org ecosystem path. Phase 6.2 delivers contextual synthetic Secure Messaging from approved reports. Phase 6.3 delivers Evidence Package 1.0, source normalisation, relevance review and historical-measurement continuity. All three use persistent Monitor services, versioned contracts and replaceable provider adapters.

### Phase 6.2: synthetic HealthLink integration

Implement a clinician-complete simulated workflow using the approved Monitor clinical reports. The internal messaging boundary must support Australian HL7 v2.3.1 REF^I12 message construction, encoded PDF payloads, patient and provider field mapping, synthetic recipient-directory search, configurable message-size validation, message generation and validation, positive and negative acknowledgements, delivery states, failure handling, controlled retries, duplicate prevention, amended-report lineage and audit records.

All transport and directory outcomes remain synthetic and clearly labelled. No external message, HealthLink endpoint, live directory, production credential or compliance claim is permitted. The confidential HealthLink sources remain outside Git with checksums registered. Live testing and commercial work remain Phase 9.2.

Strategic obligations: treat Inform, Contribute and Interact as separate gates; maintain provider-independent contracts and standalone operation; test retry, mismatch, consent, duplicate, correction and outage behaviour; validate that integration reduces rather than creates duplicate entry.

Gate: retry, failure, duplicate, acknowledgement, and revocation paths pass. The product never labels a simulation as live.

## Phase 7: production-style readiness behind the private gate

Deploy only to approved private infrastructure with synthetic labels and reset controls. Complete browser, mobile, accessibility, security, migration, backup, restore, rollback, dependency, and walkthrough evidence.

Phase 7.1 completes production-style onboarding and account lifecycle. Phase 7.2 performs the functional-completeness and simplicity audit. Phase 7.3 prepares Monitor-specific governance and regulatory readiness. Phase 7.4 implements versioned legal documents and auditable acceptance. Phase 7.5 completes production-readiness and quality assurance, including SonarQube or an approved equivalent. Phase 7.6 prepares accurate source material for the separately designed Expert Review Guide without finalising its structure early.

Phase 7.1 implementation status on 26 November 2026: production-style registration, email verification controls, password recovery, professional access requests, administrator review, independent family monitoring, multiple synthetic children, patient-scoped invitations, relationship revocation, profile and notification settings, closure requests, synthetic lifecycle communications and versioned policy-acceptance storage are implemented. External professional verification, approved legal wording, real communications and clinical release remain gated.

Phase 7.2 implementation status on 26 November 2026: all 269 benchmark rows are retained, all 117 baseline Partial and Not started rows have one dependency classification and a row-level explanation, 27 persistent synthetic journeys are verified, and the simplicity, evidence, instrument and integration audits are complete. A patient-scoped structured export now preserves original responses, provenance, report snapshots, a manifest, checksum and audit evidence without broadening RLS. Onboarding, support and continuity runbooks record the remaining operational ownership gaps.

Phase 7.3 is not authorised and has not started. Clinical, legal, regulatory, licensing, live-partner, custom-domain, accessibility, security-assurance and backup-restoration gates remain explicit.

Strategic obligations: complete the full synthetic care cycle, establish a comparative task-evaluation baseline, reconcile every feature-register delta and preserve explicit exclusions. Do not claim clinical effectiveness or competitive superiority.

Gate: full synthetic journeys pass for Priya, a fresh patient, and an independently tracking family later linked to a clinician. This is not a clinical release.

## Phase 8: expert feedback and refinement

Run consolidated clinical, psychometric, research, regulatory and usability review against a structured feedback register. Approved changes require explicit prioritisation and must not turn every suggestion into scope.

## Phase 9: clinical and commercial release

Complete the clinical, licensing, legal, regulatory and security release gates. Remove the private demonstration gate only after explicit release approval.

## Phase 7.3: Governance, clinical safety and regulatory review

Status: completed for independent assessment and documentation on 26 November 2026. Expert approvals and release blockers remain open.

- Established a review draft intended purpose and a preliminary Australian software medical-device assessment without claiming exemption or classification.
- Created a 22-hazard clinical safety log with existing controls, residual concerns and release actions.
- Documented preliminary privacy, child safeguarding, research and AI governance assessments.
- Established supplier, security, residency, backup, continuity and accessibility assessments.
- Consolidated P0 release blockers and P1 or P2 owner decisions in a machine-readable register.
- Preserved the private gate, synthetic-only boundary, production delivery disablement and independent infrastructure.
- Introduced no new service, integration, patient data or recurring charge.

Phase 7.4 has not commenced. Its legal documents and acceptance flows remain a P0 release gate and require separate authorisation.

### Phase 9.2: live HealthLink commercial launch preparation

Re-engage HealthLink only after the remaining product functionality and consolidated expert feedback are complete. Confirm current specifications, permitted Threadline products and message scope, updated commercial pricing, provider-directory access, UAT connectivity and formal compliance requirements. Verify message import in supported GP and specialist systems, amended-report handling, production provisioning and explicit approval for live transmission.

The July 2026 proposal of approximately A$4,000 excluding GST is historical only. No HealthLink testing, service or compliance charge may be incurred without explicit owner approval. SmartForms and SMART on FHIR remain longer-term strategic opportunities.

## Delivery discipline

Each phase produces one reviewable vertical slice, a decision-log update, provenance changes, test commands and results, screenshots where useful, and explicit limitations. Do not build disconnected screens ahead of the authority and evidence foundations.

Each phase report must include:

1. Feature-register delta with repository and workflow evidence.
2. Impact on Story First, Radical Simplicity, Embedded Science, Seamless Thread and Connected Ecosystem.
3. Simplicity walkthrough, navigation changes, new required inputs and accessibility results.
4. Functional requirements implemented and verified end to end.
5. Clinical, instrument, research, privacy and IP governance implications.
6. SNAP-5 and interoperability contracts, tests and external blockers.
7. Outstanding dependencies and decisions requiring owner approval.
8. Proposed next scope and exclusions that remain in force.

## Phase 2.1: Instrument Library and measurement governance

Status: implemented for the private synthetic demonstrator on 26 November 2026.

Delivered foundation:

- administrator-only searchable catalogue for seven target families;
- persistent licensing register and separate technical, licensing, clinical, lifecycle and availability states;
- immutable code-deployed definition versions with source references and checksums;
- live-renderer read-only previews and read-only scoring metadata;
- governed synthetic activation and deactivation with audit events;
- aggregate usage without patient identifiers;
- RCADS-25 request 810 metadata and authoritative UCLA source links, with content unavailable;
- response-schema readiness for single choice, multiple choice, number, boolean, text and structured inputs;
- route-level production code splitting.

Deferred gates:

- authoritative RCADS-25 JSON import, schema mapping and scoring validation;
- permission confirmation for longitudinal Monitor use and scoring or norm implementation;
- restricted supporting-document upload, retention, malware scanning and access policy;
- clinical approver identity, review workflow and clinical activation;
- clinical programme availability and default schedules;
- controlled metadata editing beyond licensing review;
- remaining standardised definitions after licensing and clinical review.

No Phase 3 work starts until the Phase 2.1 completion report is accepted.

## Phase 4: Longitudinal care

Status: implemented and deployed to the private synthetic demonstrator on 26 November 2026.

- Add immutable longitudinal source records with patient-scoped RLS and audited RPC writes.
- Add informant-separated compatible measurement trajectories and calculation provenance.
- Add medication, intervention, tolerability and raw physical-health histories.
- Add personalised goals, progress entries, strengths and everyday observations.
- Add deterministic Living Thread and changes-since-review views.
- Create an internally consistent synthetic Priya longitudinal record.
- Verify clinician, family, administrator and anonymous permission boundaries against live services.
- Preserve the existing navigation and default-screen simplicity through collapsed entry forms and source-detail disclosures.

Completion evidence is recorded in `docs/reports/PHASE_4_COMPLETION_REPORT.md`. The live gate, authentication, RLS, audit, cross-session persistence, desktop and mobile browser journeys, type checks, unit tests and production build passed. The Worker deployment succeeded at the private workers.dev endpoint. The custom-domain trigger remains separately blocked by Cloudflare zone inference.

Explicitly deferred: paediatric centiles, clinical reference lines, validated adverse-effect scoring, clinical activation of child content, external reminders, live integrations and Phase 5 work.

## Phase 5.2: Professional reporting and evidence transparency

Status: implemented and deployed to the private synthetic demonstrator on 26 November 2026.

- Implement professional Clinical Review Report and Family Review Summary PDFs using actual Monitor snapshots.
- Preserve draft editing, separate audience approval, immutable versions, amendment, revocation, delivery and provenance controls.
- Add distinct reviewer, author and approver fields plus immutable report evidence snapshots.
- Add searchable persistent Evidence Library references, product mappings, contextual explanations and structured export.
- Add audited administrator functions for reference, mapping, explanation and suggestion governance.
- Add contextual scientific explanations through progressive disclosure in existing workflows.
- Add separate-informant report charts and descriptive CDC height and weight curves from pinned data.
- Validate the live Sydney Supabase schema, RLS, negative permission paths, audit events and cross-session persistence.
- Deploy through the independent Monitor Worker without introducing a new service or recurring charge.

Phase 6 synthetic integration is complete. Live HealthLink, SNAP-5, Navigator and external messaging interfaces remain separately gated.

## Phase 5.3: Communications, notifications and engineering quality

Status: implemented for synthetic and restricted test operation on 26 November 2026. Production delivery remains disabled.

- Add versioned email and SMS catalogues, persistent preferences, template snapshots, idempotent scheduling, cancellation, attempts, failure history and retries.
- Add an independent SMTP2GO AU adapter in the Cloudflare Worker with administrator authentication, a synthetic-recipient allowlist and explicit per-channel cost limits. Email is capped at 25 and SMS at 5 single-unit dispatch attempts per Australia/Sydney calendar day, including failures and retries.
- Add contextual communications administration and notification settings without changing clinician or family navigation.
- Add integrated clinical and family report approval with family deferral and separate explicit sharing.
- Reconcile the approved reporting handover v1.0 and preserve all 57 field mappings with verified, partial or deferred dispositions.
- Add searchable and accessible report refinements while deferring formal PDF/UA certification.
- Add CI build, unit coverage, dependency audit, secret-pattern scanning and optional Sonar analysis.
- Preserve all 269 benchmark requirements and update only the separate engineering reconciliation.

Before production communications: verify a Monitor webhook, complete separately authorised restricted synthetic-recipient tests, confirm Australian SMS sender registration and obtain explicit production authorisation. The Monitor-specific SMTP2GO credential is stored as a Worker secret with narrow send permissions and a 25-per-day provider email rate limit. Supabase independently enforces 25 emails and 5 single-unit SMS messages per Sydney calendar day.

## Phase 7.3 supplementary regulatory and contextual evidence work

Status: implemented for the private synthetic demonstrator on 26 November 2026.

- Apply the owner-supplied function-by-function regulatory method to actual Monitor behaviour and compare non-device, exclusions, amended CDSS exemption, Class I and higher-class pathways.
- Keep Class I ARTG inclusion available as a potentially useful commercial pathway while preserving a credible Class IIa concern for functions that can indicate danger.
- Make regulatory capability characteristics and real module boundaries permanent architecture and release controls.
- Reconcile Contextual Evidence Pack v1.0 into the existing Evidence Library, preserving stable IDs and avoiding a parallel registry.
- Persist all 15 contextual use cases, 44 source-record reconciliations and 17 expert-review questions with visible review status, RLS and audit provenance.
- Implement Level 1 workflow explanations, Level 2 Evidence Library detail and Level 3 original-source links without adding clinical navigation.
- Keep P1 content questions as publication and clinical-release gates. Do not represent private-demonstrator visibility as approval.

## Phase 7.4 legal, privacy and consent

Status: implemented as a private synthetic-demonstrator working foundation on 26 November 2026. Specialist approvals remain open.

- Maintain versioned demonstration working drafts and authenticated reacceptance foundations.
- Record purpose-specific consent and authority as append-only events with patient scope and provenance.
- Keep administrative clinician access separate from professional verification review.
- Reconcile instrument rights, operations, support, offboarding, privacy and legal release gates.
- Preserve the existing navigation and use progressive disclosure in Settings, Profile and Administration.
- Stop before Phase 7.5. Production wording, named owners and specialist approvals remain separate decisions.

## Phase 7.5 engineering quality, operational readiness and functional completeness

Status: implemented for the frozen private synthetic demonstrator on 26 November 2026.

- Reconcile every canonical requirement and provide row-level classifications for all baseline Partial and Not started rows.
- Add risk-based testing for professional reports, communication boundaries, RLS, external participation and deployment controls without excluding difficult code.
- Enforce teacher and child participation context at the database RPC boundary.
- Prepare formal Sonar configuration and precise owner setup while retaining an honest distinction from the repository quality gate.
- Complete internal security, accessibility, performance, reliability, backup and operational readiness assessments.
- Verify instrument provenance, all 15 contextual evidence opportunities and implemented research-readiness foundations.
- Prepare a coherent multi-state synthetic data set and an independent evaluation guide with repeatable tasks and reset safeguards.
- Reconcile stage-specific release gates from synthetic review through commercial release.
- Deploy and push the stable Phase 7.5 release, then stop before Phase 7.6.

## Phase 7.5B mandatory independent assurance remediation

Status: implemented and internally verified for the private synthetic demonstrator on 27 November 2026. Independent re-verification remains pending.

- Correct consent withdrawal, invitation acceptance, policy evidence and restricted teacher-information enforcement at the database boundary.
- Correct report attribution, approval snapshots, amendments, measurement series, medication detail and reproducible source snapshots.
- Correct server-controlled physical-health derivation, monitoring boundaries and production SQL scoring verification.
- Replace weak evidence with behavioural unit and live synthetic negative-path tests.
- Reassess all 269 benchmark rows and reverse the three unapproved exclusions.
- Preserve the private gate, delivery locks, independent infrastructure, synthetic-only use and no-spend boundary.
- Deploy and push the stable Phase 7.5B release, then stop before Phase 7.6.

## Phase 7.5D final remediation and competitive functional completeness

Status: implemented and internally verified for the private synthetic release candidate on 27 November 2026. Independent re-verification remains external.

- Replace direct family email linking with verified, consented, patient-scoped invitations and correct the synthetic seed path.
- Introduce persistent patient-scoped teacher identities without teacher accounts, while retaining expiry, revocation, notice and privacy boundaries.
- Apply clinician-only raw teacher information selection to native, imported, report, timeline, tolerability and export paths.
- Revoke direct client DML across public clinical tables and reduce anonymous execution to the four scoped invitation functions.
- Repair all 14 committed PgTAP suites and execute 297 real assertions in a clean PostgreSQL 16 database.
- Bind exact approved PDF artifacts to approval and refuse silent rerendering of historical approvals without an artifact.
- Suppress unverified browser-derived growth centiles and CDC reference curves while retaining raw measurements.
- Add overdue-review facts and measurement response rate to the existing clinician home without adding navigation.
- Reconcile all 269 requirements, retain requirements 11.06, 11.10 and 11.15, and preserve row-specific dependencies.
- Reconcile all supplied assurance, evidence, licensing, operations, report and positioning packs without activating gated decisions.
- Deploy and push the stable Phase 7.5D release candidate, then stop before Phase 7.6.

## Phase 7.5F final integrity remediation and MBC completion

Status: implemented and internally verified for the private synthetic expert demonstrator on 27 November 2026.

- Replace patient-access-based report retrieval with audience, approval, named-recipient, sharing, relationship, revocation and suspension checks across metadata, RLS and artifact RPC paths.
- Apply one conservative teacher-information boundary to new submissions, timeline metadata, reports, exports, charts and summaries.
- Persist private-gate failures in the existing Cloudflare Durable Object and enforce a 15-minute block from the seventh failure.
- Withhold historical centiles without verified server-controlled provenance while retaining raw measurements and immutable historical artifacts.
- Make care-team withdrawal revoke the subject's future relationship access and individual family-report grants without erasing retained records.
- Serve and acknowledge the exact teacher notice text, numeric version and SHA-256 hash from one authoritative database source.
- Complete the 18 independently identified MBC and user-journey requirements through existing patient screens and progressive disclosure.
- Generate concise and complex clinical and family report examples from the persisted synthetic Priya snapshot, add relevant governed citations and visually inspect every page.
- Execute 335 database assertions across 15 suites, including 38 Phase 7.5F behavioural assertions, plus 118 application tests and the repository quality gate.
- Reconcile all 269 benchmark rows to 141 Verified, 46 Partial, 27 Not started, 33 Excluded, 12 Decision required, 9 Deferred and 1 Blocked.
- Deploy and push the stable Phase 7.5F candidate, then stop before Phase 7.6.

## Phase 7.5G final corrections and demonstrator freeze

Status: implemented and verified for the private synthetic expert demonstrator on 27 November 2026.

- Repair invitation-linked guardian withdrawal through the full verified invitation, consent, acceptance and withdrawal path while preserving accepted-invitation history, consent lineage, audit evidence and unrelated guardian access.
- Correct the Priya flagship dataset through append-only entered-in-error and measurement-correction records. Preserve every source record and separate future regression activity into the synthetic QA Regression patient.
- Generate and approve replacement clinician and family reports from the corrected persisted snapshot through the normal governed workflow. Retain earlier approved artifacts as revoked history.
- Select the latest eligible clinician-confirmed baseline at or before each result date, with exact instrument, version, scoring, subscale, informant and individual-rater compatibility. Never create a baseline automatically.
- Execute 349 real database assertions across 16 suites and retain machine-readable evidence with exact suite and assertion counts.
- Reconcile all 269 benchmark requirements to 140 Verified, 47 Partial, 27 Not started, 33 Excluded, 12 Decision required, 9 Deferred and 1 Blocked. Requirement 04.12 returns to Partial because its broader production acceptance evidence remains incomplete.
- Preserve the private gate, synthetic-only restriction, production communication locks, instrument gates and no-spend boundary.
- Deploy and push the frozen Phase 7.5G demonstrator, then stop. Phase 7.6 is not authorised.

## Expert demonstrator freeze record

Status: accepted and formally frozen on 27 November 2026.

- Accepted application commit: `48a69a62ebebb052967ec58f8bfffa90e8f7208d`.
- Release tag: `expert-demonstrator-freeze-2026-11-27`, pointing to the accepted application commit.
- Accepted deployed Worker version: `958433b6-b226-4d52-9948-0e574a3c2c39`.
- Scope: appropriately governed private clinical and academic expert review with synthetic data only.
- Excluded: real-world clinical use, commercial release, public access, production communications and Phase 8 without explicit authorisation.
- Further application development is stopped unless a material issue is reported and separately authorised.
- Live write testing against Priya and every curated showcase patient is prohibited. Use isolated synthetic environments or dedicated QA patients.
- The Expert Review Guide v1.2 distribution package is accepted as documentation for the unchanged frozen demonstrator.

## Phase 7.6 expert review guide and factual closeout

Status: complete on 27 November 2026 as documentation-only work.

- Accept Expert Review Guide distribution package version 1.2, SHA-256 `0B4307D0D1E13B60E41B5872FBA0999A393DDD78CB83DE2F2721E57E826DD4E5`.
- Bind the package to frozen application commit `48a69a62ebebb052967ec58f8bfffa90e8f7208d` and Worker version `958433b6-b226-4d52-9948-0e574a3c2c39` without moving the original freeze tag.
- Reconcile stale interoperability and screenshot-coverage documentation using the final bounded factual confirmation.
- Preserve all 269 canonical benchmark statuses and all private, synthetic, clinical, licensing, communication and integration restrictions.
- Stop after the documentation-only commit. Phase 8 requires explicit product-owner authorisation.

## Product Completion Programme reset

Status: active from 27 November 2026.

- Use main commit `956bef37e66cfbcc22670795cf3999fa9fced48e` as the post-Phase 7.6 development baseline.
- Preserve tag `expert-demonstrator-freeze-2026-11-27` at application commit `48a69a62ebebb052967ec58f8bfffa90e8f7208d` and preserve deployed Worker version `958433b6-b226-4d52-9948-0e574a3c2c39`.
- Treat Expert Review Guide v1.2 as an internal reference draft. Its former distribution designation is superseded. Expert engagement and package distribution are deferred.
- Complete the 236 non-excluded benchmark requirements by authorised goals. Do not introduce exclusions or reduce scope without owner approval.

## Goal A: Complete Clinical Functionality

Development branch: `goal-a-complete-clinical-functionality`.

- Add append-only clinician factual records for assessment coverage, diagnosis history, symptoms, impairment by setting, co-occurring conditions, treatment reviews and functional observations.
- Keep diagnosis, prescribing, treatment recommendations, risk scoring, triage and automated safety routing outside the implementation.
- Preserve the instrument-independent renderer, explicit missingness and configured aggregate scoring. Use synthetic technical fixtures only where actual instrument content or scoring remains permission-gated.
- Implement versioned Threadline structured tolerability observations with separate response state, severity, impact, context, informant and baseline status. Do not represent this as a validated instrument.
- Move growth centile persistence behind a Worker-authenticated, service-only boundary. Pin dataset checksums and a versioned provisional reference configuration. Do not add blood-pressure or heart-rate centiles, abnormal flags or clinical reference lines.
- Keep new functions inside the existing Care, Measures and review paths through progressive disclosure.
- Update reports, scientific limitations, benchmark evidence, tests and provenance without touching the frozen environment.

Isolated development infrastructure remains an owner action if a separately deployed Supabase project would incur a recurring charge. Local application tests and static report verification may proceed without expenditure. Database migration execution, current application screenshots and live end-to-end verification require an isolated Supabase and Worker development environment. They must never be run against the frozen demonstrator.

## Goal B: Complete Family and Clinician Experience

Development branch: `goal-b-complete-family-clinician-experience`.

- Add bounded patient-scoped care communication inside the existing Care view, with audit, closure and explicit non-urgent limitations.
- Preserve independent and assisted questionnaire completion context, including separate respondent and helper attribution. Keep remote child collection disabled pending specialist approval.
- Add a governed resource catalogue with version, source, review status, applicability, sharing permission and audited family sharing.
- Add code-controlled clinical review, family, discharge, School Progress Summary, diagnostic background and primary care report templates. Reuse existing approval, provenance, immutable artifact and access controls. Preserve historical report titles and artifact bytes.
- Add clinician-selectable versioned review workflows while retaining provisional status and clinician responsibility.
- Preserve communication templates, preferences, scheduling, suppression, retries, cost controls and production delivery locks.
- Reconcile all 269 benchmark requirements without introducing exclusions.

Consolidated isolated deployment, live authentication, database and cross-role verification remain scheduled for Goal E. The frozen expert demonstrator must not receive these migrations or application changes.

## Goal C: Complete the Connected Ecosystem and Seamless Integration

Development branch: `goal-c-connected-ecosystem-integration`.

Status: independently achievable implementation and isolated verification complete on 27 November 2026.

- Added executable Evidence Package 1.0 and Measurement Exchange 1.0 producer references and local HTTP contract tests.
- Inspected Navigator commit `692f4468edccf83340d978d9978218a675465763` and SNAP-5 commit `079e79c76f46754f20a1031b6401da73daa06a64` read-only, then recorded exact producer handovers.
- Added scoped partner request signing, credential lifecycle, replay protection, idempotency, rate limits, audit persistence and revocation foundations without exposing a public API.
- Added provider-independent Structured Review Return 1.0 with duplicate and correction handling.
- Added executable internal FHIR R4 mapping and validation without inventing external terminology mappings.
- Added local SMART App Launch 2.2 discovery, S256 PKCE, state, scope, patient-context, expiry and revocation controls.
- Extended synthetic secure messaging with constructed and correlated acknowledgements.
- Applied all 43 cumulative migrations to isolated PostgreSQL 16.11 and passed 425 assertions across 19 suites.
- Preserved existing clinical and family navigation. Added one progressively disclosed administrator readiness panel within Communications.

Hosted deployment verification, live partner interfaces, HealthLink compliance, SmartForms confirmation, vendor SMART registration, terminology approval and production release remain later external gates. Goal D requires explicit authorisation.

## Goal D: Platform and Operational Completion

Development branch: `goal-d-platform-operational-completion`.

Status: independently achievable implementation and isolated verification complete on 27 November 2026.

- Added optional organisation configuration, invitations, membership roles, withdrawal and offboarding while preserving explicit patient relationships.
- Added application session registration and revocation, non-secret OpenID Connect metadata and provider-readiness boundaries.
- Added privacy-safe workflow events, thirty-day aggregate metrics, safe health snapshots, incident foundations and configuration checks.
- Added bounded support, correction, governance, processing-location, entitlement and recovery views through existing navigation.
- Kept automatic deletion and payment collection structurally disabled.
- Added a local security gate, automated accessibility checks and removal of unsafe HTML preview rendering.
- Applied 44 cumulative migrations to isolated PostgreSQL 16.11 and passed 497 assertions across 20 suites.
- Created and restored an isolated custom-format backup containing synthetic clinical, audit and approved artifact fixtures, then passed 15 restoration assertions.
- Reconciled all 269 requirements. Five open items were closed and the remaining 68 are recorded with exact dependencies in the Goal D backlog.

Provider monitoring and alerts, hosted backup assurance, live SSO verification, independent penetration testing, formal accessibility evaluation, legal retention rules, pricing, billing and deployed environment verification remain external or later-programme gates. Goal D2 and Goal E require separate authorisation.

## Goal D2: Final Functional Completion

Development branch: `goal-d2-final-functional-completion`.

Status: independently achievable implementation, deployment and hosted verification complete on 27 November 2026.

- Completed the seven-stage provisional paediatric ADHD programme and respondent-specific burden controls.
- Added one longitudinal sleep record, routine factual sleep observation, bounded diary and rights-gated PROMIS and CSHQ catalogue readiness.
- Completed clinician-facilitated child participation and authorised family-to-clinician transition.
- Extended server-controlled physical references without diagnostic interpretation or treatment recommendations.
- Completed controlled Clinical Review, Family Review, GP Progress, Discharge and School Progress report families. Earlier approved School Monitoring Summary artifacts remain immutable historical records.
- Reconciled all 68 Goal D open rows, retained all 269 identifiers and 33 exclusions, and recorded 22 supplementary requirements separately.
- Applied 45 cumulative migrations and passed 544 assertions across 21 database suites.
- Passed 164 application tests across 29 files, plus TypeScript, production build, security, dependency and Phase 0 checks.
- Deployed Worker version `87be4948-9efc-470b-91fa-ae325624c34b` to the existing private Monitor environment after confirming synthetic-only data and recent completed managed backups.
- Passed hosted authentication, RLS, persistence, configuration, private-gate and no-index checks using only the dedicated QA Regression patient for write-capable verification.
- Reduced the open non-excluded benchmark from 68 to 49, with no category A independently achievable engineering work remaining.

Controlled external delivery remains blocked pending verified recipient details and confirmed SMS sender identity. `monitor.threadline.com.au` remains blocked pending Cloudflare parent-zone visibility or delegated DNS authority. Exact owner actions are recorded in `docs/reports/GOAL_D2_COMPLETION_REPORT.md`.

Goal D3 producer implementation, Goal E independent acceptance, real patient use, live HealthLink, instrument-rights release, payment infrastructure and expert engagement remain unauthorised.

## Goal D2.1: Scientific reconciliation and functional closure

Status: implementation and verification in progress on 27 November 2026.

- Reconcile final Embedded Science Completion v1.1.2, Reference Methodology Register v1.1 and Measurement Test Vectors v1.1.
- Independently verify official CDC file checksums, numerical LMS and extended-BMI expectations, and NHSR No. 41 resting-pulse tables.
- Retain linear CDC age interpolation and treat `CDC-G-04N` as a comparison example only.
- Replace the RCH heart-rate guide with verified NHANES bracket comparisons while retaining Fleming only as an Evidence Library comparator.
- Complete AAP blood-pressure lookup infrastructure without reproducing restricted table values.
- Implement inactive local complete-response PROMIS scoring structure without form content, tables, prorating or external transmission.
- Preserve distinct WFIRS-P missing and not-applicable states and withhold clinical validity for incomplete scores.
- Load 26 contextual explanations, 19 reconciled source reference records, 43 mappings and 14 family or child content records with separate review, visibility and activation states.
- Preserve the existing simple UI through progressive disclosure and prominent bounded safety wording.
- Keep the private gate, synthetic-only restriction, communications locks, historical freeze and independent infrastructure unchanged.

At Goal D2.1 close, Goal D3 and Goal E were unauthorised. Goal D3 was subsequently authorised by the product owner. Goal E, expert engagement, real-world activation, restricted instrument release and external communication remain unauthorised.

## Goal D3: Connected Ecosystem

Status on 27 November 2026: Monitor and SNAP-5 local implementation is partially complete. Navigator and final acceptance are blocked by required engineering review.

1. S-00 inspection is complete.
2. Monitor receiver schema, Worker, UI and focused tests are implemented locally. Database execution is pending an isolated PostgreSQL environment.
3. SNAP-5 source schema, partner API, family controls and focused tests are implemented locally. Database execution is pending.
4. Navigator J-01 through J-08 are not started and are not authorised without Jesse's review.
5. Cross-product credentials are not provisioned. Integration flags remain disabled by default.
6. Synthetic pathway B deployment is pending migration, backup and rollback checks.
7. All 62 actual-application scenarios remain not passed. Local tests are supporting evidence only.
8. Three-product acceptance is blocked by Navigator review and implementation.

No additional project, queue or paid service is proposed.

## Goal D3B direct integration closure

Status on 28 November 2026: direct SNAP-5 to Monitor service integration is implemented and deployed in the existing private synthetic environments.

1. Hosted migration ledgers match local Monitor through `20261128000900` and SNAP-5 through `20261128000500`.
2. Direction-specific credentials and signed partner requests are active. Monitor inbound identity is registered through the audited integration registry.
3. The actual direct applications passed 32 of 32 acceptance checks.
4. Provisional transfer remains response-only and cannot establish a compatible series or treatment baseline.
5. Navigator and all-three-product work remain pending Jesse's approval.
6. Goal D4A was subsequently authorised and completed for Monitor. Goal E remains unstarted.

## Goal D4A: The Thread experience in Monitor

Status on 28 November 2026: independently achievable Monitor implementation is complete and deployed to the existing private synthetic environment.

1. The Living Line, family and clinician home strips, received-item attribution and Your Thread settings are implemented against Monitor's existing state and D3 connection model.
2. Invitation receiving uses the approved two-decision summary, child identity confirmation and refusal path.
3. Disconnection uses an accessible confirmation sheet. Scope expansion remains a source-product action and cannot be performed by Monitor.
4. Browser captures cover representative mobile family, desktop clinician and desktop Thread settings views.
5. Cumulative application, database, security, coverage, dependency and build gates passed.
6. Worker version `8833ad5f-ed0d-4f4b-9351-77ebc0c5cd0d` is active in the private synthetic environment.
7. Navigator work remains pending Jesse approval. Three-product acceptance is not claimed.
8. The 49 unresolved canonical requirements retain their existing statuses. No independently achievable category A Monitor gap remains.

The recommended next assignment is Goal D4B after Navigator approval, followed by genuine Navigator to Monitor and three-product acceptance. Goal E remains outside this assignment.

## Goal D4C: Remaining Monitor feature closure

Status on 28 November 2026: all independently achievable Monitor implementation, cumulative verification and safe private deployment are complete.

1. Future school reports use School Progress Summary while historical approved records and PDF bytes remain unchanged.
2. Families can record an audited review of an actively shared medication resource. The record does not imply comprehension, consent or clinical approval.
3. Teacher collection can record one optional, bounded, clinician-only description of current school supports with original session attribution.
4. Monitor-generated synthetic FHIR R4 collections now support bounded semantic round-trip verification without creating a general import endpoint.
5. The existing Worker schedule records privacy-safe availability health and synthetic alert lifecycle events without patient data or external delivery.
6. Eight local Chromium accessibility cases passed for representative family, clinician, teacher, administrator, review, report, Thread and 200 percent reflow-equivalent views. Formal conformance is not claimed.
7. The full isolated database run applied 58 migrations and passed 647 pgTAP assertions plus 15 embedded control assertions. All 228 application tests, TypeScript, build, security, dependency and coverage gates passed.
8. Migration `20261128001100` is active in the existing Sydney Monitor project. Worker version `679a2116-839e-4bed-9745-b0999f5f4675` is active at the private workers.dev origin.
9. The private gate, synthetic delivery mode, no-index controls, instrument restrictions, historical freeze and independent infrastructure remain unchanged.
10. The canonical benchmark is 196 Verified, 34 Partial, 1 Not started, 2 Decision required, 2 Deferred, 1 Blocked and 33 Excluded. No independently achievable software gap remains among the 40 unresolved non-excluded rows.

Authenticated hosted browser verification and a fresh direct SNAP-5 acceptance rerun remain unexecuted because the existing secure credentials were unavailable. The custom domain remains blocked by Cloudflare parent-zone authority. Navigator work remains subject to Jesse's approval. Goal E remains outside this assignment.

## Goal D4R: Story First and radical simplicity

1. Replace the clinician and family patient-record tab structure with Story First Now and Earlier chapters.
2. Make clinician home patient-led and action-led, removing decorative summary totals and response-rate display.
3. Consolidate compatible longitudinal measurement series on shared axes while preserving source and methodology boundaries.
4. Keep all D4C capabilities available through contextual controls and progressive disclosure.
5. Verify family task scoping, historical folding, measurement missingness and incompatible-series separation through automated tests.
6. Run WREN and ESTUARY desktop and mobile browser checks at three-month, one-year and three-year history depths.
7. Reconcile simplicity acceptance separately from the canonical 269-row benchmark and preserve all 33 exclusions.
8. Deploy only after cumulative application, database, security, dependency, browser and private-environment gates pass.

Goal D4R did not authorise Goal E acceptance, Navigator work, SNAP-5 changes, new instrument content, real patient use, external communication or additional spend. Goal E1 was subsequently authorised by the product owner.

## Goal E1: Standalone Monitor acceptance and defect resolution

Status on 28 November 2026: independently achievable standalone technical acceptance is complete.

1. Goal E acceptance pack v1.1 is retained as a byte-verified portable fixture under `test/fixtures/goal-e-v1.1` with its original manifest, synthetic documents and provenance.
2. Monitor's production scorer matches all 32 SWAN expectations and all complete WFIRS-P expectations. The one explicit WFIRS-P blank follows approved outcome A: submission is refused and no score is produced.
3. The cumulative isolated database applied 58 migrations and passed 647 pgTAP assertions plus 15 embedded controls.
4. Eleven current Chrome cases cover Goal E clinician, family and administrator views without serious or critical automated accessibility findings, horizontal overflow or console errors.
5. Four interface accessibility defects were corrected and regression verified. Active permanent specifications were also reconciled to the five approved pillars.
6. The 47 acceptance scripts distinguish passed standalone technical work from human usability, clinical review, Navigator, fresh hosted SNAP-5, external supplier and licensing dependencies.
7. The canonical benchmark remains 196 Verified, 34 Partial, 1 Not started, 2 Decision required, 2 Deferred, 1 Blocked and 33 Excluded. No status was upgraded from unexecuted or stub-only evidence.
8. Authenticated hosted browser acceptance and the fresh 32-check SNAP-5 rerun remain unexecuted because the secure credential set was unavailable. The existing private gate was confirmed to remain locked without credentials.

Goal E1 does not establish human usability, formal accessibility conformance, clinical acceptance, commercial readiness, real-patient suitability or genuine Navigator acceptance.

## Goal E1A: Hosted verification and consolidation readiness

Status on 28 November 2026: every independently executable infrastructure and merge-readiness check is complete.

1. Cumulative application, isolated database, build, browser, security, quality, dependency, Phase 0 and fixture-integrity gates pass.
2. All 58 local migrations exactly match the hosted Monitor project through `20261128001100`.
3. Remote `main` is the branch merge base, so the reviewed consolidation path is fast-forward only.
4. The historical demonstrator freeze tag remains unchanged locally and remotely.
5. Credentialed hosted journeys and the fresh 32-check SNAP-5 to Monitor run remain pending five owner-held values that cannot be exported from Cloudflare.
6. No credential was rotated or bypassed, and no curated showcase patient was written.
7. External email and SMS remain disabled pending exact named-recipient authorisation and controlled restricted-test configuration.
8. `AS-47` retains its identifier and applies Story First, Radical Simplicity, Embedded Science, Seamless Thread and Connected Ecosystem.

The exact secure owner action, domain options, communication gates and proposed merge procedure are recorded in `docs/reports/GOAL_E1A_COMPLETION_REPORT.md`. No merge is authorised by Goal E1A.

## MON-009 final instrument and evaluation readiness

MON-009 is developed on `mon-009-instrument-readiness` from the latest verified MON-004 baseline. It does not redeploy or modify the environment being reviewed by Dan and Ken.

The independently achievable package includes code-controlled RCADS-25 scoring support, restricted definition generation, inactive staging and forward containment, SNAP-5 fail-closed readiness checks, clinical decision material, operational sequencing and an unchanged 269-row benchmark reconciliation.

Final integration waits for independent UX and QA findings. The final candidate sequence is: reconcile findings, record clinical and permission decisions, review the restricted definition manifest, apply the additive migration in an isolated synthetic environment, stage definitions inactive, run privilege and flag-off checks, activate only with explicit authority, execute instrument and cross-product acceptance, then obtain product-owner acceptance before any primary promotion.

Operational rollback is forward containment. Definitions become inactive and unavailable while all historical responses, scores, messages and audit history are preserved. Destructive rollback is limited to disposable databases.

## MON-010 complete expert evaluation demonstrator

MON-010 is developed on `mon-010-final-readiness` without changing the hosted MON-004 candidate under independent review.

RCADS-25 Youth and Caregiver are implemented as complete private synthetic evaluation flows. The final integration sequence is documented in `docs/reports/mon010/MON_010_FINAL_INTEGRATION_AND_ACCEPTANCE_PLAN.md`. Protected wording and norm tables remain outside Git. Operational containment disables new availability while retaining every historical definition, plan, response, result, review fact and audit event.

SNAP-5 connected response and provenance behaviour is preserved, but scoring remains fail closed pending authoritative methodology and permission inputs. Live HealthLink, SmartForms, enterprise SSO and external terminology mapping are formally deferred. Final hosted integration waits for Dan and Ken's findings and separate product-owner approval.

## MON-011 final readiness and acceptance sequence

MON-011 starts from exact MON-010 commit `1af25db87a943013448de4308711b6237618cc79`. The reproducible reconciliation closes four requirements from executed evidence and leaves 27 active requirements that depend on hosted acceptance, independent QA, clinical or founder decisions, or external approval.

No unconditional application engineering assignment is required before hosted evaluation. The approved sequence is subject to product-owner authorisation:

1. Review the three MON-010 commits against the retained evaluation baseline.
2. Confirm the isolated Worker, Supabase project, synthetic data, zero incremental cost, backup and migration ledger.
3. Apply the two additive RCADS-25 migrations, stage restricted definitions inactive and run database, RLS, privilege and flag-off checks.
4. Load dedicated synthetic fixtures, activate only the authorised synthetic entries and deploy the reviewed Worker candidate.
5. Execute hosted functional, calculation, permission, security, artifact, responsive and accessibility checks.
6. Complete the founder, independent QA, technical integration and clinical expert packages.
7. Remediate material findings and approved decision outcomes only, then retest.

Operational rollback is forward containment. It restores the previous Worker or disables availability while preserving goal history, message read receipts, measurement-plan records, original responses, scores and audit history. Destructive reversal is restricted to disposable databases.

## MON-012 functional demonstrator completion

MON-012 reuses the isolated Monitor integration environment only. Preflight confirms a private Worker, an independent Sydney Supabase project, synthetic records, a restorable pre-deployment backup and no incremental recurring cost.

The approved sequence is complete:

1. Capture the database and storage baseline before change.
2. Apply the two additive RCADS-25 migrations to the isolated database only.
3. Load the restricted Youth and Caregiver definitions from the controlled package.
4. Activate the definitions only for synthetic evaluation and load dedicated Maya and Noah histories.
5. Deploy the reviewed candidate with the private gate and approved Thread experience enabled.
6. Run cumulative application, build, security, database, privilege, hosted role and measurement acceptance.
7. Verify Youth and Caregiver autosave, resume, submission, raw and T-score provenance, informant separation and access controls.
8. Reconcile every canonical requirement without changing its ID, scope or acceptance boundary.

The authorised demonstrator is 204 of 204 functionally complete. Canonical clinical, production, human-assurance and external gates remain open. Primary promotion, real-patient use and commercial release require separate approval.

