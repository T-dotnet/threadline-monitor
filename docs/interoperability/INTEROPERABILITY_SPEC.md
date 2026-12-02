# Threadline Monitor interoperability specification

Version: 3.0
Date: 27 November 2026
Status: Active strategic specification; live partner integrations remain unauthorised

## Principles

Monitor operates independently and continues local care workflows when external services are unavailable. Integrations use versioned contracts, provider-independent ports, minimum-necessary data, explicit authority, verified identity and patient matching, immutable provenance, idempotency and audit.

No integration may use a shared database, shared credential, unsupported endpoint or direct dependency on Navigator, SNAP-5 or another product. No live network call, production credential, DNS change or recurring spend is authorised by this specification.

## Evidence and SNAP-5 continuity

The Monitor-side Evidence Package 1.0 receiver is the inbound foundation and retains legacy 0.1 compatibility. It is implemented against a synthetic Navigator fixture. Navigator does not provide a supported producer or export interface, so this is not a live or mutually operational cross-product contract. A future supported SNAP-5 exchange manifest must carry stable source and record identifiers, patient-matching identifiers, instrument identity, version and checksum, raw responses and missingness, scoring identity where authorised, contributor and informant, observation and submission dates, recall period, treatment context, consent scope, export time and integrity checksum.

Inbound flow is validate, stage, preview, match, authorise, confirm, import and audit. Corrections create new versions. Historical imports do not become treatment baselines automatically.

Monitor supports family-initiated and clinician-initiated voluntary progression when authorised. SNAP-5 and snap5.org remain independently accessible. Monitor must not require a SNAP account and must not force re-entry of authorised existing evidence.

## Integration levels

### I1 Inform

Prepare an approved, versioned report for secure delivery. Record verified recipient, consent, minimum-necessary content, correlation ID, queued state, attempts, acknowledgement and failure. Distinguish queued, sent, accepted, failed and filed. Only recipient confirmation can establish filing.

The first preferred partner direction is HealthLink. Phase 6.2 implemented the complete internal clinician workflow with synthetic transport and synthetic recipient-directory data. Live partner connectivity, formal compliance testing and commercial provisioning remain deferred to Phase 9.2.

The implemented provider-independent workflow stores the approved report identity, intended synthetic recipient, organisation, patient-matching snapshot, idempotency key and explicit delivery state. It prepares an Australian HL7 v2.3.1 REF^I12-shaped message with the encoded approved PDF, validates size and fields, records simulated positive or negative acknowledgements, controls retry and duplicate handling, preserves amended-report lineage and records audit evidence. No external network send is performed. A prepared record is not represented as delivered, and a synthetic acknowledgement is not represented as partner acceptance.

### I2 Contribute

Explore a focused structured review return through supported SmartForms or equivalent capability. Prepopulate only authorised current facts. Validate clinician identity, patient context and explicit submission. Preserve source, version and conflict outcomes. Do not create silent writes or duplicate entry.

### I3 Interact

Design a future SMART on FHIR boundary for supported in-context launch. Confirm vendor support, scopes, launch context, identity, patient match and read or write capability before implementation. Candidate mappings include Questionnaire, QuestionnaireResponse, Observation, Provenance and DocumentReference. Candidate mappings are not a compliance claim.

## Security and failure behaviour

All adapters require least privilege, server-side authentication, RLS, separate external identifiers, consent checks, recipient verification and audit of actor, source, action and outcome. Logs and browser titles must not contain patient-identifying data.

Contract tests must cover successful exchange, retry, duplicate, invalid checksum, incompatible version, patient mismatch, missing or withdrawn consent, expired credentials, permission denial, partner outage and partial acknowledgement. UI status must distinguish unavailable, pending, completed and failed states.

## Data location and governance

Each integration needs a processing-location and residency assessment across Monitor, Cloudflare, Supabase and the partner. Australian database hosting alone does not establish end-to-end Australian residency.

Live integration requires a supported interface, agreement, security and privacy review, clinical workflow verification, owner approval and any applicable recurring-spend approval. The external dependency register records these gates.
## Roadmap subdivision

Phase 6.1 implemented Monitor-side voluntary SNAP ecosystem continuity against a representative synthetic fixture using interim SWAN, without weakening SNAP-5's independent identity or claiming authoritative SNAP-5 content. Phase 6.2 implemented the synthetic HealthLink Secure Messaging experience. Phase 6.3 implemented the Monitor-side Evidence Package 1.0 receiver against a synthetic Navigator fixture while retaining legacy 0.1 compatibility. Each remains provider-independent and synthetic. No subphase shares Monitor infrastructure with a reference product or builds against an unsupported live interface.

Under the permanent pillars, Seamless Thread governs consented continuity and understandable provenance while Connected Ecosystem governs voluntary Threadline and partner exchange. Neither term authorises a live interface, shared infrastructure, external transmission or partner claim.

### Phase 6.2 synthetic Secure Messaging boundary

The clinician experience uses the actual approved Monitor clinical report artifacts to generate simulated Australian HL7 v2.3.1 REF^I12-shaped messages with encoded PDF payloads. The provider-independent messaging port covers:

- synthetic recipient-directory search and explicit recipient confirmation;
- patient, clinician, provider, organisation and report field mapping;
- configurable envelope and attachment size limits;
- deterministic message generation and validation;
- positive and negative synthetic acknowledgements;
- prepared, simulated-sent, accepted, rejected, failed, retrying and cancelled states;
- controlled retry, duplicate prevention and stable correlation identifiers;
- amended-report lineage without silently replacing a prior message;
- minimum-necessary audit records without storing unnecessary message content.

Every simulated state is visibly identified as simulated. No external endpoint, provider directory, recipient or credential is used, and no HealthLink connectivity or compliance is claimed. The original implementation pack, examples and testing proposal remain owner-held, access-restricted and outside Git. Monitor retains only source checksums and independently implemented technical requirements.

### Phase 9.2 live HealthLink boundary

Only Phase 9.2 may re-engage HealthLink, confirm then-current specifications and pricing, establish live directory and UAT access, undertake formal compliance testing, verify import into supported GP and specialist systems, validate amended-report behavior, complete production provisioning and seek approval for live transmission. No HealthLink charge may be incurred without explicit approval.

SmartForms and SMART on FHIR remain longer-term strategic opportunities. Monitor remains fully functional as a standalone application, and the provider-independent messaging boundary must not become a premature shared service.

## Goal C executable integration foundations

Goal C implements a local, synthetic and provider-independent contract boundary without exposing a production endpoint.

### Partner request security

Partner requests use a stable partner and credential identity, HMAC-SHA256 request signatures, server-side scope enforcement, validity windows, revocation, bounded clock skew, nonce replay protection, idempotency, application rate limits, request-body digests, stable error codes and audit-ready correlation identifiers. Persistent records retain a secret fingerprint, not the credential secret.

### Evidence and measurement producers

Evidence Package 1.0 and Measurement Exchange 1.0 have executable reference producers. Local HTTP tests verify actual request and response behaviour for valid exchange, invalid payload, patient mismatch, duplicate submission, unsupported instrument version, missing authority, expired credential, interrupted transfer, correction and withdrawal. Retained source records are not deleted by a withdrawal.

Navigator and SNAP-5 require separately authorised producer adapters. The exact handovers are recorded in `GOAL_C_CROSS_PRODUCT_HANDOVER.md`.

### FHIR R4 and terminology

Monitor has an executable internal FHIR R4 collection mapping for Patient, Practitioner, Questionnaire, QuestionnaireResponse, Observation, MedicationStatement, Condition, CarePlan, DiagnosticReport, DocumentReference, Provenance and Consent. It uses internal Monitor codes and uncoded clinician text unless an authoritative terminology mapping exists. Validation rejects invented LOINC or SNOMED CT mappings.

This is not conformance to a target Australian or vendor implementation guide. SNOMED CT-AU and AMT mapping requires authoritative terminology access, version selection, clinical review and target-profile validation.

### Contribute

Structured Review Return 1.0 is an executable provider-independent contract for factual review data, clinician and patient identity, authority, source attribution, versioning, duplicate prevention and correction lineage. It does not claim SmartForms compatibility. A supported HealthLink interface, sandbox and dual-filing rules remain external dependencies.

### Interact

The SMART App Launch 2.2 foundation validates discovery, HTTPS endpoints, S256 PKCE, state, nonce, minimum scopes, patient context, session expiry, token boundaries and revocation in a synthetic environment. It does not claim compatibility with a particular clinical system.

## Goal B boundary

Care communication is an internal Monitor record only. It does not create email, SMS, HealthLink, FHIR or Navigator messages. Controlled school and primary care documents can be approved and downloaded through the existing report artifact architecture, but no live external delivery is enabled.

Existing communication scheduling, provider restrictions, daily application limits, duplicate prevention, cancellation, completion suppression, retry and audit controls remain unchanged. Production delivery stays disabled and requires separate recipient approval and release authority.

## Goal D2 handover boundary

Monitor-side Evidence Package 1.0, Measurement Exchange 1.0, Structured Review Return 1.0, internal FHIR R4 mapping and SMART launch foundations remain executable and independently tested. Goal D2 does not modify the Navigator or SNAP-5 repositories and does not claim that either product currently emits a conformant production message.

The direct synthetic SNAP-5 and Navigator pathways require the producer adapters identified in `GOAL_C_CROSS_PRODUCT_HANDOVER.md`. Goal D3 must implement and verify those producers in their own repositories under separate authority. Until then, Monitor accepts validated synthetic contract fixtures only.

Inform supports the internal report-delivery lifecycle and synthetic secure-message outcomes. Contribute supports a provider-independent structured review return. Interact supports local contextual-launch security. None establishes live HealthLink, SmartForms, FHIR server or vendor SMART compatibility.

External email and SMS remain provider-restricted. Delivery may be tested only to designated synthetic recipients, with no sensitive clinical content, daily application limits, consent and preference checks, duplicate suppression, retry limits and audit records.

## Goal D3: The Thread

Goal D3 permits SNAP-5 to Navigator, SNAP-5 to Monitor and Navigator to Monitor only. Products retain independent databases, authentication, credentials, deployments and authority checks. There is no reverse clinical writeback and no shared Thread database.

The contract set is Connection Invitation 1.0, Connection Request 1.0, Connection Grant 1.0, Measurement Exchange 1.1 and Evidence Package 1.1. Every item retains its origin key, version, content hash and authorised provenance routes.

Monitor now has local link, connection, immutable grant, nonce, durable inbox, received-version, document, identity-resolution, activity and permission structures. Its Worker supports scheduled, immediate and manual pull, ordered paging, manifest reconciliation, retries, dead letters and remote disconnection delivery.

The SNAP-5 branch has matching invitation, connection, immutable grant, transactional outbox, activity, nonce and export-permission structures. Only submitted interim SWAN responses are eligible. Producers retain `swan`, its definition hash and version. No item wording is exported and no authoritative SNAP-5 definition is claimed.

Real documents remain disabled. The receiver accepts only synthetic PDF, JSON or text objects up to 5 MiB with matching metadata and hash, a clean scanning-adapter result and private storage.

Navigator remains unchanged pending Jesse's review. No three-product scenario is recorded as passed. `GOAL_D3_ACCEPTANCE_STATUS.csv` is the current execution record.

### Goal D3B deployed direct pathway

The private synthetic SNAP-5 to Monitor direction is now operational. Family initiation and clinician initiation with family authorisation use signed, scoped, direction-specific credentials. The source publishes ordered events through a durable outbox. Monitor stores an immutable received snapshot, applies receiver RLS and keeps synchronisation separate from clinical confirmation.

Current provisional payloads contain response values, instrument identity, version, definition hash, source context and informant attribution. They exclude item wording, scores, score detail, original reports and real document content. The source explicitly reports correction as unsupported. Withdrawal, disconnection and authority suspension remain provenance events and do not rewrite original responses.

This direct pathway does not establish Navigator compatibility, three-product acceptance, authoritative SNAP-5 availability, clinical approval or a live external integration. `GOAL_D3_ACCEPTANCE_RESULTS.csv` records the exact scenario boundaries.
