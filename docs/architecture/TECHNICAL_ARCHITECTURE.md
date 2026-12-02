# Technical architecture v0.4

Status: Accepted for the synthetic demonstrator, with provisioning details pending.

Canonical private domain: `https://monitor.threadline.com.au`. Externally managed DNS points this subdomain to a minimal Cloudflare Pages gateway. The gateway passes each original request to the existing Monitor Worker through an internal service binding. A signed Cloudflare demonstration-gate cookie still protects the entire origin before Supabase PKCE authentication. The application never treats the gate cookie as an application identity or patient-authorisation grant.

## Foundations v0.2 reconciliation

The historical Monitor v0.5 concept described Monitor as a view over a shared Threadline record. The current owner decision is different at the infrastructure boundary: Monitor is standalone and must not share Navigator tables, credentials, or production services. Continuity is preserved through stable source identities, immutable source snapshots, and versioned import and export contracts.

ADMiRE 2026 strengthens the requirement for an API-first service boundary, a concise living case summary, remote pre-review collection, longitudinal views, document reuse, and role-based access. Monitor will benchmark these functions for ongoing measurement-based care without copying ADMiRE or Zendra software and without implementing their referral, diagnostic, prescribing, or appointment workflows.

The Threadline Style Guide is the design authority. The live guide observed on 26 Nov 2026 uses semantic emerald and neutral tokens, Fraunces for display headings, Inter for controls and body copy, a 4-point spacing rhythm, restrained elevation, and asymmetric feature surfaces. Monitor-owned components must track those semantics without depending on Navigator's Next.js application.

## Architecture decision

Build Monitor as a standalone React 19 and Vite 8 application with TypeScript, Tailwind 4, a same-origin Cloudflare Worker API, and an independent Supabase Postgres, Auth, and Storage project. Start as one package rather than a Turborepo. Create package boundaries only when a second runtime or separately versioned library requires them.

The choice follows the small deployment model proven by SNAP-5 and the portable design primitives proven by Navigator. It avoids Navigator's Next.js and workspace complexity because Monitor does not need server-rendered marketing pages or multiple applications.

## Roadmap architecture extensions

Evidence transparency will use independent Monitor tables for versioned references, reference reviews, feature keys, many-to-many evidence relationships and proposed expert literature. Only reviewed records can become authoritative. Rationale projections are read-only to clinical users, while administrative changes use audited functions and preserve supersession history. Citations link to authoritative sources and do not store publication copies unless rights permit.

Transactional communications will use a provider-independent outbox and adapter boundary. Message intents, template versions, recipient purpose, idempotency keys, schedules, attempts and delivery state remain in Monitor. SMTP2GO email and SMS adapters receive minimum-necessary payloads only after separate credentials, processing, retention, sender and cost approval. Test mode uses an allowlist and cannot silently become production mode.

Production onboarding remains inside Supabase Auth and patient-scoped RLS. The Cloudflare demonstration gate stays outside application authentication and can be removed by deployment configuration only after release approval. Versioned legal documents, consent and acceptance records remain independent from authentication sessions.

Phase 6 adapter namespaces remain separate for SNAP-5, HealthLink and Navigator or Evidence Package integration. Measurement Exchange 1.0, Evidence Package 1.0 and the synthetic Secure Messaging transport are implemented inside Monitor with independent tables, RLS, audit and replaceable ports. No adapter creates a dependency on another Threadline product's database, credentials or runtime.

The repository contains `sonar-project.properties` and a conditional CI scan step, but no connected SonarQube or SonarCloud service, remote analysis result or enforced Sonar gate is confirmed. Phase 7.5 must establish the approved service, project identifiers, tokens, coverage import and merge or deployment enforcement without weakening thresholds. Existing unit, integration, RLS, security, browser and build checks continue in the meantime and are the only quality gate currently reported as passing.

## System boundaries

```text
Browser
  -> Cloudflare Pages gateway, custom hostname and no application state
       -> Monitor Worker through internal service binding, same public origin
       -> application services and policy checks
       -> Supabase Auth verification
       -> Postgres with RLS and explicit grants
       -> private object storage
       -> simulated outbox adapters

Navigator adapter -> versioned Evidence Package import only
SNAP adapter      -> versioned synthetic exchange only until authorised
HealthLink adapter-> internal synthetic REF^I12-shaped transport only; live adapter deferred
```

No reference repository database, credential, service role, storage bucket, or production endpoint is shared.

## Application layers

1. Presentation: role-specific React routes and approved Threadline design primitives.
2. Use cases: patient authority, imports, requests, responses, monitoring, review, reporting, and sharing.
3. Domain: versioned instruments, evidence, collection occasions, care events, goals, reviews, and report claims.
4. Ports: database, storage, clock, ID, notification outbox, evidence adapters, and future AI summary provider.
5. Adapters: Supabase, Cloudflare, synthetic fixture, Navigator contract, SNAP contract, and simulated delivery.

Domain and contract code must not depend on React, Supabase, Cloudflare, or an AI provider.

## Phase 2 measurement persistence

`instrument_definitions` stores the approved portable definition, stable key and version, SHA-256 content identity, rights status and activation state. A `measurement_session` freezes that definition and its hash at collection start. Responses are stored separately with an explicit collection state and raw JSON value. Submission is transactional: required responses are validated, the versioned scoring method is applied, a result with calculation provenance is created, and the session becomes immutable.

All tables use RLS. Authenticated users receive patient-scoped read access only. Writes use security-definer RPCs that recheck patient authority, account role, request informant, contributor identity and frozen item constraints. Family accounts may complete parent requests only. Baseline confirmation is restricted to the lead clinician and is audited. Practice membership is not consulted for patient access.

Historical imports remain immutable source snapshots. They are not silently recalculated or combined with collected results. A historical reference and a treatment baseline are distinct records, and selecting either requires an explicit clinician action.

## Evidence integrity model

Adopt and extend the strongest common patterns from both references:

- Versioned immutable instrument content with content hash.
- Frozen collection definition on every request and response set.
- Raw item response separate from derived result.
- Source reporter separate from actual contributor, data-entry actor, assistance, and ingestion provenance.
- Answered, nil, not applicable, and not collected represented explicitly.
- Immutable submitted evidence with append-only supersession.
- Versioned imports with source namespace and idempotency key.
- Approved report versions with claim-to-source links.
- No derived summary replaces or mutates source evidence.

## Authorisation model

Permissions are patient-scoped and purpose-scoped. Roles alone do not grant record access. The model requires a current relationship or grant, requested action, allowed data scope, and valid time window.

RLS is mandatory on all patient data and storage. Server services also enforce policy and return minimal projections. Service-role access is restricted to server adapters and never reaches the browser.

Optional practice membership is organisational metadata only. It is deliberately absent from the patient-access predicate. Clinician patient access requires an active care relationship even when two clinicians share a practice.

Clinician registration creates a pending profile. An active Monitor administrator may approve, reject, suspend or return the account to pending. Each transition is audited. Demonstrator approval is not professional registration or identity verification.

Teacher and external-recipient access uses random opaque tokens whose hashes are stored. Grants include patient, request, purpose, scope, expiry, maximum uses, revocation, and audit metadata.

## UI strategy

Use Monitor-owned UI source. If approved, port a small atomic subset of Navigator's `packages/ui` at the pinned commit and record each path in the provenance register. Do not import Navigator as a live package and do not copy its product compositions.

The proposed first subset is theme tokens, Button, Card, Input, Label, Select, Textarea, Tabs, StatusBadge, Modal, Progress, Page, Section, and QuestionOption. Validate each component in Vite and Storybook or an equivalent isolated harness. Preserve visible focus, keyboard use, semantic labels, forced-colour behaviour, and chart data alternatives.

## Integration architecture

All integrations pass through versioned contracts and staged import or outbox services. The application never reads a reference product database directly.

Inbound flow: validate envelope, verify supported schema, authorise purpose, stage preview, match patient explicitly, confirm, import transactionally, and record item-level outcomes.

Outbound flow: approve immutable report, verify consent and recipient, enqueue, adapt, attempt idempotently, record acknowledgement, and expose actual status. Simulation and delivery states must be visibly distinct.

## AI boundary

Start with deterministic factual summaries. Any later model-generated draft must use de-identified or approved data handling, cite source record IDs, distinguish reported from verified facts, avoid diagnostic or treatment inference, and require clinician approval. Calculations remain deterministic outside the model.

Phase 5 uses no external model service. `review_instances` pin the review type, configuration version, reviewer and frozen preparation snapshot. Patient-scoped `review_sections` store resumable clinician work. `care_plan_versions` and `review_reports` retain independent version and approval lineage. Database triggers reject mutation of approved artifacts. Amendments create a new draft that supersedes an approved report without rewriting it.

`measurement_result_corrections` is an exclusion ledger for exact synthetic duplicates. It retains both original result records, records the canonical result, requires a reason and audit event, and removes only the corrected result from active review snapshots and presentation.

PDF generation is client-side and lazy-loaded through `pdf-lib`. It uses only the approved report projection already available to the authenticated user. No report content is sent to a third-party PDF or AI service.

## Operational architecture

Use local, test, and private demo environments with synthetic data only. Pin dependencies and actions. Migrations are append-only and tested from an empty database. A release requires RLS negative tests, backup restore, rollback, dependency scan, accessibility checks, and known-limitations documentation.

## Phase 2.1 instrument governance architecture

`instrument_catalogue` stores the seven family-level governance records. `instrument_licensing_records` stores product-local permission evidence and restrictions. `instrument_definitions` remains the immutable deployed-definition store and now carries family, technical readiness, availability, release and source-reference metadata. Questionnaire content and scoring cannot be created or edited through an RPC or administrator form.

RLS exposes catalogue and licensing records only to the Monitor administrator role. Ordinary authenticated application users can read only active definitions whose scope permits synthetic or clinical collection. Administrative access does not add a patient relationship and therefore does not grant patient-record access.

Synthetic activation is a security-definer transaction that requires administrator role, a governance reason, an implemented or validated definition, a licensing state that permits the action, and a non-suspended lifecycle. It changes only synthetic availability and writes an audit event. There is deliberately no technical-administrator RPC for clinical approval or clinical activation.

The universal renderer accepts single choice, multiple choice, number, boolean, text and structured response definitions. Live collection and read-only administration previews share the same component. Deterministic scoring remains definition-specific and versioned. Conditional logic, schedule configuration and clinical-programme availability remain later controlled capabilities.

## Strategic architecture constraints v2.1

The architecture must support relevant measurement-based care functional parity without importing competitor application structure. Radical simplicity is protected structurally: presentation routes remain role-focused, domain capability sits behind contextual use cases, and cross-cutting benchmark requirements do not automatically create screens or navigation.

The exact strategic pillars are Story First, Radical Simplicity, Embedded Science, Seamless Thread and Connected Ecosystem. Architecture reviews must record how a change supports each applicable pillar without weakening standalone operation, permission boundaries, provenance or independent infrastructure.

SNAP-5 continuity uses a versioned adapter boundary and the same stable instrument identity contract across independently deployed products. Definitions are checksum-verified where authorised. Monitor remains available when snap5.org is unavailable and never shares credentials, databases or mandatory registration with SNAP-5.

Research-led configuration separates instrument definitions, scoring, programme configuration, schedule templates, completeness checklists, outcome domains, report templates and presentation. Each clinically meaningful configuration needs a stable ID, version, source, effective date, rationale, review state, approving authority, permitted population and change history. Measurement plans, collection occasions, reviews and reports pin the version they use. Later releases do not rewrite historical lineage.

Research findings enter through a human-governed translation register. The system does not ingest research findings or clinical rules automatically. Research access and exports remain disabled until a separate approved architecture and agreement exist.

Interoperability uses independent ports for Evidence Packages, SNAP-5, secure report delivery, structured review contribution and future contextual launch. The Inform, Contribute and Interact levels share canonical domain objects but remain separately approved adapters. Local workflows continue during external outage.

The Phase 5 delivery record is provider-independent and synthetic. It records intended recipient metadata, patient matching snapshot, status, idempotency key, timestamps and audit provenance. It does not send externally and does not claim HealthLink compatibility beyond readiness of the canonical report lifecycle.

## Strategic acceptance evidence

Every phase must connect implemented use cases to the 269-row reconciliation, the four differentiators and current exclusions. Evidence includes persistent synthetic workflows, negative permission tests, contract tests, accessibility checks and role task walkthroughs. A field, mock screen or unit test alone does not establish end-to-end completion.

Major application views are loaded with React route-level lazy boundaries. The administrator library and patient workspace are separate production chunks, reducing the initial bundle without adding a routing framework or shared runtime dependency.

## Phase 3 collection architecture

Patient measurement plans point to immutable plan versions. Each version pins a code-controlled profile version, active instrument definition, informant, cadence, interval and due-date offset. Suspending, resuming, completing or customising a plan creates a new historical version. A deterministic service materialises due requests without a third-party scheduler and prevents duplicate open requests.

Account-free collection uses a 256-bit random token. Only its SHA-256 hash and an eight-character support hint are stored. The invitation is scoped to one patient request, informant and expiry. Direct table access is denied to anonymous and authenticated clients. Security-definer functions return a minimum projection, freeze the active definition in a session, autosave only that session, reject revocation, expiry and replay, and record anonymous audit events without granting access to patient records.

Authenticated session writes reject invitation-owned sessions, so a clinician or family identity cannot use the ordinary measurement RPCs to alter an account-free contribution. Child-scoped invitations additionally require recorded assent, sharing acknowledgement and assistance status. No child instrument is activated until an authorised definition and governance rules are supplied.

Reminder preferences and delivery history are persistent. Demonstrator delivery remains an audited synthetic record. No external email or SMS adapter is enabled and no new recurring service is introduced.

## Phase 4 longitudinal records

Longitudinal care is stored in separate typed tables for medication events, interventions, tolerability observations, physical-health measurements, personalised goals and progress, strengths and everyday observations. Submitted rows are immutable. Corrections create a new everyday-observation version linked to the superseded source.

Each record carries an explicit source kind and unique source-record key. Clinician and family writes are exposed only through security-definer functions that recheck patient relationships and role status, then create audit events. Families can contribute observations, strengths and family-defined goals. Only approved clinicians can create medication, treatment, tolerability and physical-health records.

Measurement trajectories group only identical instrument, instrument version, scoring method, scoring version, domain and informant identities. Missing or non-numeric values are not plotted. Physical-health views use recorded values only. BMI is a transparent arithmetic derivation from paired height and weight and has no attached reference range or interpretation.

## Phase 5.2 evidence and report architecture

Persistent evidence is separated into references, product features, feature mappings, contextual explanations and literature suggestions. RLS permits approved application users to read only active reviewed material, while administrators can read all governance states. Security-definer functions enforce administrator-only reference, mapping, explanation and triage changes and create audit events.

Each generated report stores `reviewer_id`, `author_id` and a JSON evidence snapshot containing the citation, source version, review state, review date and mapped feature keys used at generation time. Approval continues to use the existing immutable trigger. Historical approved reports were not backfilled because doing so would violate the immutability invariant.

`src/domain/professional-report.ts` generates PDFs in the authenticated browser from the existing persisted report projection. `pdf-lib` and fontkit are dynamically imported only when a report is approved. The renderer embeds valid TTF conversions of the approved OFL fonts, rasterises the official SVG logo in-browser, uses A4 pages, stores searchable text and sends no report data to an external report service.

Approval atomically stores the exact approved PDF bytes, SHA-256 hash and renderer version against the immutable report version. Downloads retrieve that bound artifact. Historical approvals created before artifact binding are never silently regenerated and require an approved amendment before a downloadable approved artifact is available.

New reports show raw height and weight trends only. They do not calculate or display browser-derived CDC centiles or reference curves. BMI remains a deterministic server-derived calculation with provenance. Activation of growth references or centiles requires a separately approved methodology, clinical release decision and verification record.

External questionnaire contributors use a patient-scoped persistent identity derived from a one-way hash of the normalised invitation address. The raw address is not stored in Monitor. Repeated contributions from the same external informant can remain distinct from other contributors without exposing contact details to family users. Invitation acceptance remains versioned, scoped, revocable and auditable.

## Phase 5.3 communications architecture

Postgres owns versioned templates, preferences, immutable template snapshots, idempotent events, attempts and audit records. RLS limits preferences to the owning user, exposes operational history only to authorised scopes and does not grant administrators patient-record access. Security-definer functions schedule, suppress, claim, finalise and retry events through narrow validated parameters.

The Cloudflare Worker is the only component permitted to hold SMTP2GO credentials. Restricted queue processing requires both the private demonstration session and a genuine Supabase administrator JWT. The Worker claims events through the authenticated RPC, reroutes them only to its independently configured test allowlist, applies a second content-policy check and calls the SMTP2GO AU API. Results are written back through the authenticated finalisation RPC. Production mode is absent from the database enum and Worker configuration.

The queue claim uses row locking, a ten-minute lease and persistent idempotency keys. Completion, cancellation or expiry of a measurement request cancels queued reminders. Provider acceptance, failures and retries create separate attempts without storing unrestricted message bodies. A future scheduler may invoke the same repeat-safe boundary, but no unsupported external scheduler or partner interface is assumed.

Channel limits are enforced before a queue claim and again during synthetic processing. Monitor permits at most 25 email and 5 one-unit SMS dispatch attempts per Australia/Sydney calendar day. Failed attempts and retries consume quota. A locked singleton settings row serialises claims, and current dispatch reservations count against the quota, preventing concurrent processors from exceeding it. The Worker direct-send endpoint is independently disabled unless an additional deployment flag is deliberately enabled, and that flag is absent from the private demonstrator.

## Contextual evidence and regulatory capability architecture

The Phase 5.2 Evidence Library remains the only scientific-content registry. Contextual explanations extend it with stable use-case identity, a concise workflow rationale, a detailed rationale, evidence-status categories, limitations, design decisions, must-not-say controls, interface locations, reference links and visible review status. Literature suggestions remain review-only and cannot publish references or explanations. The structured export includes all explanations, mappings, references and the expert-review question register.

Private-demonstrator visibility is distinct from clinical approval. RLS permits authenticated demonstration users to read an active reviewed record or a record explicitly marked `demo_visible`; the UI always labels the latter as pending expert review. Administrators may inspect all states. This exception does not activate an instrument or establish clinical approval.

Every material future clinical capability requires reviewable regulatory metadata covering intended audience, patient specificity, urgency, source transparency, calculation, interpretation, alerting, recommendation and monitoring behaviour. A higher-risk function can be held behind a release gate, but a regulatory module boundary is not accepted unless it has a separate interface, data flow, claims boundary, availability control and verification record.

## Phase 7.5F integrity boundaries

Approved-report access is now a report-level decision. `private.can_read_review_report` requires current clinician access for clinician reports. Family reports additionally require approved and shared state, an unrevoked individual recipient grant, an active guardian relationship and a usable account. The same predicate controls report metadata and immutable artifact retrieval. Relationship, report and account revocation invalidate future retrieval without mutating historical artifacts.

External teacher submission creates a clinician-only timeline event with structured source context. The raw response, request, import, timeline, report, chart and export projections apply the same interim teacher boundary. The authoritative participation notice is stored as immutable versioned content. The invitation response supplies that content, and session start records only an acknowledgement that matches its exact version and hash.

The private demonstration gate uses one Durable Object instance per SHA-256 address bucket. Failure state and block expiry persist outside a Worker isolate. The seventh failed attempt returns 429 and the block remains across object instances. This is a private-demonstrator control, not a distributed denial-of-service or credential-stuffing service.

Care activities, physical-monitoring requirements and bounded synthetic patient documents are separate immutable or versioned records with narrow RPC writes and patient-scoped RLS. They extend existing care, profile and review workflows rather than creating new navigation. Longitudinal comparison functions require exact instrument, version, scoring, informant and individual-rater compatibility.

Professional PDFs remain client-generated searchable documents. Phase 5.3 adds total page numbers, draft watermarking, amendment banners, accessible data tables, explicit family safety wording and a family projection without the clinical evidence bibliography. Formal PDF/UA tagging remains a production-readiness assessment.

## Product Completion Programme Goal A architecture

`clinical_information_records` is an append-only clinician-only table for bounded factual and completion-state records. A security-definer RPC rechecks approved clinician status and the active patient relationship, validates controlled record types and writes an audit event. Family users cannot read or write the table. Clinical report projections may include these records. Family projections explicitly remove them unless a future separately authorised sharing model is implemented.

`tolerability_observations` now retains a controlled observation key, explicit response state, separate severity and impact, factual notes, informant and baseline status. Non-answered states store `not_known` rather than a numeric zero. The code-controlled definition in `src/domain/tolerability.ts` is versioned and marked as a provisional Threadline record, not a validated instrument.

Physical growth writes use `POST /api/clinical/growth`. The Worker verifies the application JWT, obtains date of birth, growth reference sex and the active versioned reference configuration through a service-only RPC, calculates with pinned repository datasets and writes through a second service-only RPC. The database rechecks clinician access, raw bounds, age, BMI, configuration identity and dataset checksums. Browser-supplied derived values are never trusted.

`growth_reference_configurations` separates technical activation from lifecycle status and clinical approval. The Goal A seed is `cdc-child-growth-provisional` version `2026-11-27`, active only for synthetic evaluation. Configuration and calculation provenance are stored with each result. There is no browser or administrator authoring interface and no clinical-approval RPC.

The Worker service-role secret remains Worker-only. The new API route remains behind the existing private demonstration gate and genuine application authentication. The frozen Worker is not redeployed. An isolated development Worker and Supabase project are required before live end-to-end verification.

## Goal B architecture extension

Goal B adds independent Monitor tables for patient-scoped care communication, governed resources, resource shares and code-controlled report templates. All tables use RLS and read access is derived from existing patient relationships. Writes use security-definer functions that recheck current user status and patient authority, then append audit records.

Questionnaire assistance remains JSON administration context on the immutable measurement session. Server validation requires an explicit completion mode, response-entry attribution and confirmation that approved wording was unchanged. Teacher invitation notice identity, patient scope and guardian sharing authority remain mandatory. Remote child collection remains fail-closed.

Additional documents remain `review_reports` and inherit the existing draft edit, approval, immutable artifact, amendment, revocation and sharing architecture. Template key and version are persisted on every report. Review configuration key and version remain persisted on every review instance.

No shared service, external message transport, new recurring infrastructure or dependency on Navigator or SNAP-5 infrastructure is introduced.

## Goal C integration architecture extension

Goal C keeps adapters inside Monitor as replaceable domain ports rather than creating a premature shared integration service. `exchange-producers.ts` supplies deterministic Evidence Package and Measurement Exchange references. `synthetic-contract-receiver.ts` exercises the receiving boundary through a real local HTTP server without adding a Worker route.

Partner authentication uses HMAC-SHA256 over method, path, timestamp, nonce, idempotency key, scope and canonical body digest. Credentials have scoped validity, expiry, revocation and rate limits. Only a secret fingerprint is persistent. Nonce and idempotency behaviour are enforced before a contract is accepted.

`integration_partners`, `integration_credentials`, `integration_request_audit`, `structured_review_imports` and `integration_transfer_controls` provide independent persistence, RLS and append-only provenance. Administrators may inspect technical partner metadata but do not gain clinical patient access. Assigned clinicians may inspect patient-scoped integration evidence but cannot read credential metadata. Family, unassigned clinicians, teacher and child collection contexts are denied.

The FHIR R4 mapper is an internal collection representation and validator, not a server or conformance claim. SMART launch is a local state machine implementing discovery, HTTPS, S256 PKCE, state, nonce, scope and patient-context controls. Structured Review Return is a provider-independent Contribute contract. No live endpoint, token exchange or partner call is enabled.

## Goal D platform and operations architecture

Goal D adds independent Monitor persistence for organisation configuration and invitations, application sessions, privacy-safe operational events, health snapshots, incidents, support requests, governance configuration, entitlements, identity-provider metadata, recovery evidence and correction requests. Every table has RLS. Security-definer functions recheck active account, role and scope before mutation and append audit records for administrative changes.

Practice membership remains distinct from patient authority. Membership never expands `private.can_access_patient`; patient access continues to require an explicit care relationship. Organisation offboarding changes membership and configuration state without deleting care relationships or clinical provenance.

Authenticated application sessions bind the Supabase JWT session identifier to a Monitor session registry. Revocation causes `private.can_use_app` to fail for that session. Password recovery and credential verification remain the responsibility of the existing authentication provider. The OpenID Connect record stores non-secret metadata, requires HTTPS and PKCE, and remains disabled until an external provider and protected secret storage are configured and verified.

Operational events accept only a controlled event key, outcome, duration and non-identifying dimensions. Patient identifiers, clinical content and questionnaire responses are rejected. Aggregates support workflow and reliability oversight but do not measure clinical effectiveness. No third-party analytics transport is configured.

The Worker health endpoint reports boolean configuration checks and safe status labels only. It does not return secret values or patient data. Continuous monitoring, alert routing and provider recovery assurance remain external release dependencies.

Retention is configuration-only and automatic deletion is structurally disabled. Entitlements represent access state only and payment collection is structurally disabled. The isolated backup and restore procedure verifies schema, row counts, foreign keys, RLS, policies, audit history and approved report artifacts without touching the frozen demonstrator.

## Goal D2 clinical completion architecture

Goal D2 adds independent RLS-protected persistence for sleep records and immutable observations, time-limited sleep layers and diary entries, check-in budgets and bundles, child participation profiles and immutable contributions, care-mode transitions and clinical reference configurations. Security-definer mutations recheck actor status and patient authority and write audit events.

Sleep is a canonical domain. New sleep entries are rejected from the tolerability table, while historical sleep tolerability observations are preserved and migrated into the sleep record as historical unconfirmed sources. Review snapshots include sleep, child contribution, clinical information and transition provenance.

Growth and physical-reference calculations remain behind the authenticated Worker boundary. The Worker derives age and sex from server-retrieved patient context, calculates with pinned methods and persists through a service-only RPC. Browser-supplied clinical results are not accepted.

Check-in planning keeps validated instruments atomic and calculates burden separately for each respondent. Profiles, stages, bundles, report templates and evidence explanations are versioned. Catalogue shells do not make an instrument available and contain no restricted items.

No new shared service or paid environment is introduced. Existing Worker, Supabase, storage, secrets, private gate and synthetic-only controls remain independent from Navigator and SNAP-5.

## Goal D2.1 scientific architecture

`clinical_reference_datasets` and `clinical_reference_methodologies` separate dataset identity, checksum, rights, technical verification, selected method and clinical status. They are code-seeded and read-only to application users. No unrestricted method or questionnaire authoring surface is introduced.

Growth calculations remain Worker-controlled. The selected method is `cdc-lms-linear-interp-v1`, with pinned dataset hashes and stable historical provenance. The inverse-normal calculation uses a stable upper-tail method and numerical refinement so extreme extended-BMI vectors reproduce independently verified expectations.

Resting pulse uses an immutable code-controlled NHANES table verified against NHSR No. 41. The Worker supplies server-retrieved reference sex and age. Missing sex returns no comparison. AAP table logic is isolated from data so structural tests can execute with unrestricted synthetic fixtures while copyrighted values remain unloaded.

Generic PROMIS readiness accepts an injected, approved form-specific local table only. Complete responses are required. The boundary rejects out-of-range responses, does not prorate and has no external transport. Catalogue status remains unavailable.

`contextual_content_records` stores family and child wording separately from contextual explanations. Review status, private-demonstration visibility, real-use blocking and clinical activation are independent fields. RLS permits only authenticated application access and no client mutation.

## Goal D3 connected-product architecture

The Thread is a federation of independent product records, not a shared database or identity provider.

The source writes an outbox record in the same transaction that makes a submitted item eligible. The receiver polls a signed feed, records an idempotent inbox item, leases it, fetches the item, obtains a fresh source assertion and commits only after local authority, link, grant, confidentiality and export-permission checks pass.

Requests use HMAC-SHA256 over method, exact path and query, timestamp, nonce and body hash. A durable nonce ledger rejects replay. Each direction has a separate credential and scope set. Secrets are Worker-only. Activity records exclude clinical content.

Monitor uses a free 15-minute Cloudflare Cron trigger, immediate establishment sync and manual sync. Paged feeds and manifest reconciliation protect prolonged outages. Unacknowledged source entries are not purged. Dead letters require a reason to abandon.

Document bytes travel server to server. The receiver validates size, MIME and SHA-256, applies a scanning adapter and stores accepted synthetic objects privately. Authenticated download revalidates stored size and hash. Real-document mode remains disabled.

All integration flags default to disabled. Enabling a direction requires executed database tests, direction-specific credentials, synthetic endpoints, backup and rollback evidence, and applicable approval.

