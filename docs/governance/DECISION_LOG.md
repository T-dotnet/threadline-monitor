# Decision log

Last updated: 28 November 2026

| ID | Decision | Status | Basis or next action |
|---|---|---|---|
| ADR-0001 | Phase 0 is local, synthetic-only, and does not provision remote or cloud resources | Accepted | User scope and supplied pack |
| ADR-0002 | Use a small standalone React, Vite, Worker, and Supabase architecture | Accepted | Owner approved on 26 Nov 2026 |
| ADR-0003 | Maintain Monitor-owned UI using authorised Threadline tokens and selective source ports | Accepted | Owner approved reuse; Style Guide remains design authority |
| ADR-0004 | Integrate through versioned contracts and adapters, never direct database access | Accepted | Product independence, consent, provenance, and audit requirements |
| ADR-0005 | Do not represent current interim SWAN as SNAP-5 | Accepted | Inspected active seed is SWAN `phenx-px121502` |
| D-006 | Use the separately identified interim SWAN for initial synthetic development | Accepted | Owner direction; licensing remains a release gate |
| D-007 | Use deterministic summaries before any external AI service | Accepted | Owner direction for factual, source-linked summaries |
| D-008 | Use independent Monitor infrastructure and versioned interfaces instead of a shared Navigator database | Accepted | Owner direction supersedes the historical shared-Thread implementation concept |
| D-009 | Treat Foundations and Reference Pack v0.2 as additive discovery history | Accepted | Owner request; newer verified engineering findings remain authoritative |
| D-010 | Use the Threadline Style Guide as design authority and do not inspect Yonder assets | Accepted | Owner direction on 26 Nov 2026 |
| D-011 | Prefer Sydney for Supabase while documenting every processing location | Accepted | Australian database hosting alone is not treated as complete data residency |
| D-012 | Leave formal clinical ownership unassigned for the synthetic demonstrator | Accepted | No clinical approval or patient-care claim is permitted |
| D-013 | Implement synthetic Evidence Package and measurement imports only through versioned contracts | Accepted | Live Navigator, SNAP-5, and HealthLink integrations wait for supported interfaces |
| D-014 | Include optional practice membership without practice-wide patient access | Accepted | Patient authority continues to require an explicit care or guardian relationship |
| D-015 | Use genuine administrative clinician approval states | Accepted | Pending, approved, rejected and suspended are audited; approval is not professional verification |
| D-016 | Use independent resources inside the established Threadline Supabase and Cloudflare accounts | Accepted | No Monitor database, credentials, storage, Worker or policies are shared with reference products |
| D-017 | Use `monitor.threadline.com.au` as the canonical private demonstrator domain | Accepted | Cloudflare gate precedes application authentication; indexing remains disabled |
| D-018 | Keep the Priya historical report outside GitHub until synthetic content and reproduction rights are confirmed | Accepted | Restricted source archive and checksum remain registered |
| D-019 | Temporarily enable the private `workers.dev` origin until the canonical DNS zone is available | Accepted with limitation | The same password gate, application authentication, synthetic-data restriction and no-index controls apply; canonical release remains `monitor.threadline.com.au` |
| D-020 | Use a short-lived HMAC-signed form token for the demonstration gate | Accepted | Preserves anti-forgery protection while supporting browsers that send `Origin: null` under the strict referrer policy |
| D-021 | Bootstrap one synthetic administrator with account-review authority only | Accepted | Least privilege, audited status changes, no claim of identity or professional registration verification |
| D-022 | Use three named synthetic identities for Phase 1 verification | Accepted | Administrator, clinician, and family accounts are confined to the independent Monitor Supabase project |
| D-023 | Store instrument definitions as immutable, versioned, content-hashed JSON snapshots | Accepted | A submitted measurement remains reproducible even after a future definition version is introduced |
| D-024 | Activate only interim SWAN `phenx-px121502` in Phase 2 | Accepted with limitation | Private demonstrator use is owner-authorised and PhenX reports permission is not required; wider distribution confirmation remains open |
| D-025 | Implement SWAN domain means only, with no total, transform, threshold, norm, percentile or interpretation | Accepted | Pinned source record and approved implementation boundary; missing required responses block scoring |
| D-026 | Keep historical references and treatment baselines as separate clinician-confirmed concepts | Accepted | Historical evidence must not be represented as a current treatment baseline without an explicit audited action |
| D-027 | Allow family accounts to complete parent requests only | Accepted | Teacher, clinician and child informant workflows require separately authorised contributors; the database enforces the restriction |
| D-028 | Establish exactly seven target instrument families and exclude Vanderbilt | Accepted | Owner-approved Phase 2.1 specification; historical Vanderbilt references remain provenance only |
| D-029 | Keep technical, licensing, clinical, lifecycle and availability states separate | Accepted | Implementation readiness must never imply permission or clinical approval |
| D-030 | Keep instrument definitions and scoring code-controlled | Accepted | No unrestricted questionnaire authoring interface; deployment and code review govern content changes |
| D-031 | Permit technical administrators to govern synthetic availability only | Accepted | Clinical approval and clinical activation require a future appropriately authorised clinical process |
| D-032 | Register RCADS-25 permission request 810 without storing questionnaire content | Accepted with limitation | Youth and Caregiver English EHR incorporation is recorded; longitudinal Monitor and scoring scope remain open |
| D-033 | Use route-level React lazy loading for major application views | Accepted | Resolves the production bundle advisory without a routing-framework or architecture change |
| D-034 | Use one official Threadline logo, brandmark and icon set across Monitor | Accepted | Product identity is interface text, never a separate product logo; supplied handover assets are used unchanged |
| D-035 | Use only the full Threadline logo on authenticated brand surfaces | Accepted | Owner feedback on 26 Nov 2026; the `MONITOR` label is removed and the brandmark is reserved for favicon and application icon use |
| D-036 | Adopt Strategic Development Mandate v2.1 as an enduring programme constraint | Accepted | Functional parity is foundational; S, N, R and I must be traced in each phase without automatic scope expansion |
| D-037 | Preserve the supplied 269-row feature register unchanged and maintain a separate engineering reconciliation | Accepted | Protects historical benchmark claims while allowing evidence-based verified, partial, blocked, not-started, excluded and deferred status |
| D-038 | Govern research-to-product translation through a versioned register and human approval | Accepted | No collaboration, endorsement, research access or automatic clinical rule ingestion is assumed |
| D-039 | Treat Inform, Contribute and Interact as separately gated integration levels | Accepted | HealthLink and SMART on FHIR remain strategic directions until supported interfaces, agreements and validation exist |
| D-040 | Protect approved simple UX as a cross-phase acceptance requirement | Accepted | New capability uses contextual action and progressive disclosure before new default-screen complexity or navigation |
| D-041 | Keep measurement profiles code-controlled and patient plans historically versioned | Accepted | Research-led configuration can change prospectively without rewriting the schedule or context used by earlier requests |
| D-042 | Use random single-use collection tokens whose SHA-256 hashes are stored | Accepted | Account-free contributors receive only a request-scoped projection, with expiry, revocation and replay rejection |
| D-043 | Record reminder delivery synthetically without sending external messages | Accepted | Phase 3 validates scheduling, deduplication and audit infrastructure without external communications or recurring cost |
| D-044 | Do not invent a child wellbeing instrument to satisfy the Phase 3 interface | Accepted with limitation | Child-scoped collection, assent, sharing acknowledgement and assistance attribution are implemented, but an authorised child definition remains required for an end-to-end child demonstration |
| D-045 | Model longitudinal care as immutable source records with append-only corrections | Accepted | Medication, interventions, tolerability, physical health, goals, strengths and everyday observations retain source identity and audit provenance |
| D-046 | Show raw paediatric physical-health trends without centiles or clinical thresholds | Accepted with limitation | BMI may be calculated from paired height and weight with explicit provenance, but no interpretation, centile, reference range or alert is applied without clinical approval |
| D-047 | Keep Threadline-authored tolerability observations distinct from validated instruments | Accepted with limitation | The structure supports synthetic demonstration and is explicitly labelled as not clinically activated or validated |
| D-048 | Derive changes since review deterministically from dated source records | Accepted | The summary is factual, links to source records and never attributes recorded change to treatment |
| D-049 | Correct exact synthetic duplicate measurements through an append-only exclusion ledger | Accepted | Original records remain immutable, one canonical result remains active and every correction records actor, reason and audit provenance |
| D-050 | Pin each clinical review to a versioned configuration and frozen source snapshot | Accepted | Saved sections can resume without silently changing the evidence or protocol context used at review start |
| D-051 | Generate clinician and family drafts through deterministic provider-independent synthesis | Accepted | No external AI service, recommendation engine or new recurring charge is required for Phase 5 |
| D-052 | Preserve approved care plans and reports as immutable versions with amendment lineage | Accepted | Corrections create a new draft and never rewrite an approved artifact |
| D-053 | Implement report delivery as a synthetic provider-independent lifecycle only | Accepted with limitation | No HealthLink or other external send occurs before supported interfaces, agreements, consent controls and security validation exist |
| D-054 | Treat Research Pack v1.1 as the controlling research source and disregard Instrument Content Pack v1.0 | Accepted | Only permission-appropriate v1.1 content is committed; restricted and permission-gated sources remain outside Git |
| D-055 | Use CDC 2000 LMS and the CDC 2022 extended-BMI method for descriptive growth centiles | Accepted with limitation | Reference datasets, checksums and calculation parameters are preserved; no threshold or clinical interpretation is generated; BP centiles and heart-rate norms remain excluded |
| D-056 | Implement WFIRS-P, CGI-S and CGI-I from confirmed Tier A definitions | Accepted with limitation | WFIRS-P remains limited to the private synthetic demonstrator pending commercial and age-suitability review; CGI ratings are clinician-entered and never auto-generated |
| D-057 | Translate Research Pack v1.1 monitoring stages into versioned candidate profiles | Accepted with limitation | Profiles are clinician-confirmed, provisional and auditable; interim SWAN substitutes for unavailable SNAP-5 without implying equivalence |
| D-058 | Preserve the Phase 5 report lifecycle while external report templates are designed | Accepted | Design templates may change presentation only and must not bypass generation, approval, immutable versioning, provenance, amendment, revocation or delivery records |
| D-059 | Add the Master Roadmap Extension as planning authority without interrupting Phase 5.1 | Accepted | Phase 5.3, Phase 6, Phase 7, external messaging, new spend and public release remain separately gated |
| D-060 | Establish evidence transparency as a permanent pre-expert-review capability | Accepted for roadmap | The Evidence Library distinguishes evidence, guideline, rationale and validation claims; contextual rationale uses progressive disclosure and never implies clinical validation |
| D-061 | Keep the private demonstration gate independent from production-style application onboarding | Accepted | Registration and authentication can mature behind the gate; removing the gate remains an explicit release decision |
| D-062 | Record the absence of a current SonarQube quality gate as a production-readiness gap | Accepted | Phase 7.5 must configure the approved service and enforcement; no findings may be suppressed or thresholds weakened merely to pass |
| D-063 | Implement the supplied report designs through the existing immutable report lifecycle | Accepted | Presentation is generated from actual Monitor snapshots and never bypasses draft editing, approval, amendment, revocation, provenance or audience controls |
| D-064 | Store an immutable evidence citation snapshot on each generated report | Accepted | Later Evidence Library changes must not silently rewrite the scientific foundations shown in an approved report |
| D-065 | Keep report authorship, clinical review responsibility and approval as distinct recorded roles | Accepted | One synthetic clinician may hold more than one role, but the data model and report presentation preserve the role distinctions |
| D-066 | Generate report growth curves only from pinned CDC reference data | Accepted with limitation | Height and weight curves are descriptive and include no BP, heart-rate, abnormality or treatment interpretation |
| D-067 | Keep the Evidence Library within existing clinician settings and administrator navigation | Accepted | Search and progressive disclosure add transparency without adding a new default clinical navigation item |
| D-068 | Treat scientific explanations and feature mappings as governed content | Accepted | Administrators can propose and review changes through audited functions; reviewed citations still require future clinical and research oversight |
| D-069 | Lazy-load the PDF engine and font tooling | Accepted | The large fontkit chunk is downloaded only when a report is generated, preserving the approved default-screen performance and avoiding a new report service |
| D-070 | Use integrated review completion with separately governed audience reports | Accepted | Clinicians can approve both reports together or defer the family summary; approval never implies sharing |
| D-071 | Use SMTP2GO through an independent Monitor adapter and credential | Accepted with limitation | The owner approved the Starter plan charge; existing Navigator and SNAP-5 keys, webhooks and configuration are not reused or modified |
| D-072 | Permit only synthetic and restricted test communication environments | Accepted | Production delivery is absent from the database state model and remains disabled until separately authorised |
| D-073 | Route restricted test delivery through the Cloudflare Worker | Accepted | The browser provides an administrator JWT, while provider credentials remain Worker-only and a second Worker allowlist limits recipients |
| D-074 | Treat the report handover v1.0 as authoritative design and governance reference | Accepted | The archive is preserved unchanged; Monitor reconciles all 57 mappings without importing reference implementation code or illustrative values |
| D-075 | Establish a measured engineering quality baseline in CI | Accepted | Tests, coverage regression thresholds, build, dependency audit and secret scanning are mandatory; Sonar analysis activates only when existing service secrets are available |
| D-076 | Provision a dedicated Monitor SMTP2GO key with only email and SMS send permissions | Accepted | Key is stored only as a Cloudflare Worker secret, limited to 25 emails per day and does not enable production delivery |
| D-077 | Separate synthetic HealthLink product completion from live commercial integration | Accepted | Phase 6.2 implements simulated REF^I12 messaging and acknowledgements; Phase 9.2 owns partner re-engagement, UAT, compliance, provisioning and live approval |
| D-078 | Enforce independent application limits for each communication channel | Accepted | Supabase caps dispatch attempts at 25 emails and 5 one-unit SMS messages per Australia/Sydney day; failed attempts and retries consume quota, claims are serialised, and direct Worker dispatch requires a separate absent-by-default enable flag |
| D-079 | Use Measurement Exchange 1.0 for synthetic SNAP-5 ecosystem continuity | Accepted | The contract requires exact patient matching, explicit sharing scope, immutable source responses, instrument and scoring version provenance, and source measurement and submission dates. The current fixture uses interim SWAN and is not represented as SNAP-5. |
| D-080 | Model Secure Messaging as a provider-independent synthetic lifecycle | Accepted with limitation | Monitor generates internal REF^I12-shaped messages from approved report PDFs, stores recipient and message snapshots, and simulates transport outcomes. It makes no HealthLink connectivity or compliance claim. |
| D-081 | Treat a positive synthetic acknowledgement as import responsibility only | Accepted | An AA outcome does not mean a clinician read or acted on the report. Missing or negative acknowledgements never establish delivery. |
| D-082 | Apply conservative pre-compliance message limits | Accepted with limitation | Synthetic preparation limits the PDF to 3 MiB, the encoded OBX payload to 4 MiB and the overall message to 4 MiB plus 64 KiB. Formal limits remain subject to Phase 9.2 compatibility and compliance testing. |
| D-083 | Use Evidence Package 1.0 as the comprehensive Navigator continuity contract | Accepted with limitation | The contract preserves a sealed source snapshot, separate perspectives, historical measurements, narrative evidence, document metadata, gaps and findings. A supported live Navigator interface remains unavailable. |
| D-084 | Keep imported narrative priorities as evidence until clinician review | Accepted | Candidate goals and family priorities are not automatically converted into Monitor clinical goals. Clinicians separately classify retained evidence as relevant, requiring update, missing or not relevant. |
| D-085 | Restrict comprehensive imported evidence to approved patient-linked clinicians | Accepted | Family and administrator accounts cannot read Evidence Package snapshots or normalised items because imported packages may contain historical clinician findings and document metadata. |
| D-086 | Keep the private demonstration gate independent from production-style account onboarding | Accepted | The outer gate remains a deployment control. Supabase authentication, verification, recovery and onboarding operate behind it without depending on the gate. |
| D-087 | Use patient-scoped invitations for family and additional clinician access | Accepted | Practice membership never grants patient access. An invitation is email-bound, expires, requires an eligible authenticated account and creates only the explicit patient relationship after acceptance. |
| D-088 | Treat clinician administrative approval and professional registration verification as different states | Accepted | Professional registration references support administrative review, but neither the synthetic workflow nor approval represents external identity or registration verification. |
| D-089 | Implement account closure as an auditable request and controlled revocation workflow | Accepted | Immediate self-deletion could break clinical provenance and shared-record obligations. Completion suspends access, revokes active relationships and preferences, and retains necessary audit records. |
| D-090 | Prepare policy acceptance storage without presenting placeholder legal text | Accepted | Only approved, hashed and effective policy versions can be accepted. Draft placeholders exist solely to validate the versioned data structure before Phase 7.4 legal wording. |
| D-091 | Provide patient-scoped structured portability through an audited versioned export | Accepted | The export reuses authorised records, preserves source responses and provenance, records a checksum and manifest, applies RLS, and excludes clinician-only evidence from family exports. |
| D-092 | Classify every baseline Partial and Not started benchmark row without deleting or inflating requirements | Accepted | All 117 rows retain their identifiers, starting status, one dependency class and a row-level explanation. Only functioning synthetic-demonstrator capabilities move to Verified. |
| D-093 | Preserve the current smaller navigation while the benchmark navigation wording is reconciled | Accepted with limitation | Monitor currently has three clinician and two family navigation items. Requirement 14.06 remains unverified rather than adding unused navigation solely to match wording. |
| D-094 | Treat Monitor's Australian medical-device status as unresolved and release-blocking | Accepted | The ongoing disease-monitoring purpose creates a credible qualification question. No exemption, classification, clearance or clinical-use claim is made without external specialist review. |
| D-095 | Use one locked intended purpose as the control point for claims, functions, evidence and regulatory change | Accepted | Interface wording, reports, marketing and future functions must not silently expand the reviewed purpose. |
| D-096 | Maintain AI-disabled deterministic summaries as the approved current control | Accepted | Any model use requires a separate authorised AI, privacy, clinical safety and regulatory case. |
| D-097 | Keep child collection unavailable until safeguarding and information-sharing governance is approved | Accepted | Technical capability does not establish guardian authority, assent, confidentiality, disclosure escalation or clinical safety. |
| D-098 | Treat Sydney core hosting as a location control, not proof of Australian end-to-end residency | Accepted | Edge processing, support, telemetry, subprocessors, communications and recipient devices remain part of the data boundary. |
| D-099 | Correct continuity requirement 13.09 from Verified to Partial | Accepted | A runbook exists, but accountable owners, approved RPO/RTO, restoration evidence and an exercised production response remain open. |
| D-100 | Treat independent findings as pending re-verification after Phase 7.5B remediation | Accepted | Internal implementation and tests do not close an independent audit finding. Claude or another independent reviewer must repeat the published sequence. |
| D-101 | Enforce optional export, questionnaire sharing and new care relationships through purpose-specific current consent at the database boundary | Accepted | Withdrawal blocks future optional operations without deleting retained clinical records. Consent remains separate from access, care relationship, policy acceptance and retention. |
| D-102 | Restrict raw teacher contributions from family roles in the interim synthetic configuration | Accepted interim safeguard | RLS, reports and exports apply the restriction. Final minor, guardian and teacher information-sharing rules remain reserved. |
| D-103 | Keep raw physical measurements when reference calculations are unavailable and do not store browser-asserted derived values | Accepted | Server derives age and BMI. Authoritative CDC centiles remain a clinical release dependency. |
| D-104 | Separate trajectories and comparisons by instrument, version, scorer, domain, informant and individual rater | Accepted | Incompatible instruments and different teachers are never joined; negative SWAN values and elapsed-time spacing are preserved. |
| D-105 | Preserve approved report attribution, content hash, source hash, renderer version and amendment lineage | Accepted | Corrected synthetic reports are approved amendments and earlier versions remain immutable. |
| D-106 | Reverse unapproved exclusions for canonical requirements 11.06, 11.10 and 11.15 | Accepted | Rows return to Not started. Any future exclusion or implementation requires product owner approval. |
| D-107 | Stop after the stable Phase 7.5B private synthetic release | Accepted | Phase 7.6, real data, public release, external communication and additional spend remain unauthorised. |
| D-100 | Keep Phase 7.3 governance records as preliminary engineering assessments | Accepted | They support expert review but do not substitute for legal, regulatory, clinical, privacy, security or accessibility approval. |
| D-101 | Adopt a function-by-function Australian regulatory assessment method | Accepted | Each implemented behaviour is assessed for medical-device purpose, exclusions, amended CDSS exemption and Rules 4.5 to 4.8 before considering the whole product. Luna's product conclusion is not transferred to Monitor. |
| D-102 | Seek the lowest defensible burden without artificially narrowing Monitor | Accepted | Non-device through higher-class pathways remain open. Clinically useful functions are not removed and intended purpose is not contradicted solely to obtain a lower class. |
| D-103 | Treat Class I ARTG inclusion as a potentially positive commercial pathway | Accepted with limitation | Rule 4.6 Class I may be defensible for some non-danger monitoring functions. Physical-health, tolerability and emotional-wellbeing functions create a credible Class IIa question requiring specialist review. |
| D-104 | Make regulatory capability metadata a permanent architectural control | Accepted | Audience, patient specificity, urgency, transparency, calculation, interpretation, alerting, recommendation and monitoring behaviour must be assessed for material changes. Any module boundary must be real and testable. |
| D-105 | Integrate Contextual Evidence Pack v1.0 into the existing Evidence Library | Accepted with limitation | Fifteen use cases, reconciled stable references and seventeen expert questions are persistent. All new explanations remain in review and private-demo-visible only. |
| D-106 | Adopt permanent must-not-say boundaries for contextual scientific content | Accepted | General education may not become patient-specific interpretation, significance, reassurance, warning, treatment advice, risk assessment, Monitor-validation claim or presentation of proposed configuration as established science. |
| D-107 | Preserve radical simplicity through three-level evidence disclosure | Accepted | Workflow surfaces show a compact Why this matters control, detailed rationale lives in the existing Evidence Library, and original research remains one further step away. No new top-level clinical navigation item is added. |
| D-108 | Use the exact four strategic pillars across permanent product governance | Accepted | The controlling terms are Radical Simplicity, Embedded Science, Connected Ecosystem, and Seamless Integration. Earlier abbreviations remain historical context only. |
| D-109 | Treat Phase 7.4 legal documents as versioned demonstration working drafts | Accepted with limitation | Authenticated users must accept the applicable version before access. This records informed demonstration use but does not represent specialist legal approval or production readiness. |
| D-110 | Use append-only purpose-specific consent and authority events | Accepted | Account terms, family authority, patient-scoped access, questionnaire participation, sharing, communications and export choices are distinct. Withdrawal supersedes rather than erases provenance. |
| D-111 | Separate professional verification review from clinician access approval | Accepted | An administrator can record a manual public-register review state without changing access. Demonstrator approval remains an administrative permission and is not professional registration verification. |
| D-112 | Keep every instrument behind independent technical, licensing and clinical gates | Accepted | No commercial, clinical or wider release follows from technical availability. NovoPsych-derived application content was not found in the Phase 7.4 repository audit. |
| D-113 | Enforce external participation disclosures at the database boundary | Accepted | Teacher notice acknowledgement and child assent, sharing and assistance context cannot be bypassed through a direct RPC call. |
| D-114 | Use risk-based coverage improvement rather than superficial percentage optimisation | Accepted | Safety-critical report, communication, RLS, participation and deployment paths receive priority. Difficult production code remains in the coverage denominator. |
| D-115 | Keep formal Sonar analysis as an explicit owner-authorised external processing gate | Accepted with limitation | Repository configuration and conditional CI are ready, but no Sonar result or enforced gate is claimed until the service, source processing and secrets are approved. |
| D-116 | Propose 24-hour RPO and one-business-day RTO for synthetic expert review | Proposed | The objectives require owner approval and do not extend to clinical service. A safe isolated restore requires a temporary charged project and was not executed. |
| D-117 | Freeze a coherent multi-state synthetic evaluation set | Accepted | Priya remains the flagship record; Anika and Aria cover independent family monitoring; Eli, Noah and Zoe cover baseline, active monitoring and continuing care. |
| D-118 | Preserve stage-specific release gates | Accepted | Synthetic expert review may proceed under restrictions without implying readiness for research, clinical pilot or commercial release. |
| D-119 | Treat requirement 14.06 as a product-owner decision | Accepted with limitation | The current restrained navigation is preserved until exact-count versus maximum-budget intent is decided. |
| D-120 | Replace arbitrary family email linking with verified patient-scoped invitation acceptance | Accepted | The invitation, verified identity, current policies, subject-recorded care-team consent and acceptance are all required; the legacy link function is denied. |
| D-121 | Use a patient-scoped persistent external-informant identity for teachers | Accepted | The stored identity is a patient-scoped SHA-256 digest of a normalised address. Raw teacher email is not retained in the clinical database, repeated ratings join, and different teachers remain separate. |
| D-122 | Apply one interim teacher-information boundary across every family data path | Accepted interim safeguard | Raw teacher responses, imports, requests, tolerability, clinician-only timeline events, report data and family exports remain unavailable to family roles unless a later approved policy changes the boundary. |
| D-123 | Require exact approved PDF artifact binding | Accepted | New approval atomically binds PDF bytes, SHA-256, renderer version, content hash, source hash and approver. Historical approvals without an artifact are not silently regenerated. |
| D-124 | Withhold browser-generated CDC curves and centiles from new reports | Accepted interim safeguard | Raw height, weight, BMI and vital-sign records remain available. Reference curves and centiles require an authoritative server-controlled calculation plus clinical approval. |
| D-125 | Treat executable PostgreSQL behaviour as the database verification gate | Accepted | Structural assertions remain useful, but database verification requires clean migration application and real authorised and denied operations. The portable suite now runs 14 files and 297 assertions. |
| D-126 | Retain requirements 11.06, 11.10 and 11.15 as active | Accepted | Phase 7.5D does not exclude or redefine these rows. Their current status remains Not started with row-specific dependencies. |
| D-127 | Stop after the Phase 7.5D release candidate | Accepted | Phase 7.6, real data, live HealthLink, public release, production communications and additional expenditure remain unauthorised. |
| D-128 | Embed the approved raster Threadline logo directly in deterministic PDF reports | Accepted | Live verification found that browser SVG decoding could fail during artifact creation. The approved repository PNG is deterministic, same-origin and visually verified. Approval continues to fail closed if any report asset is unavailable or invalid. |

| D-129 | Preserve accepted invitations as historical evidence after guardian withdrawal | Accepted | Withdrawal revokes only the subject's active guardian relationship and future grants. It does not recast or erase a completed invitation, consent event, audit event or unrelated relationship. |
| D-130 | Separate flagship demonstration data from regression data | Accepted | Priya remains clinically coherent. Repetitive, extreme and boundary-condition tests use the synthetic QA Regression patient and may reach Priya only through an explicitly approved, auditable correction exercise. |
| D-131 | Correct synthetic clinical data through append-only status and correction records | Accepted | Source physical and measurement records remain retained. Current views and new reports exclude entered-in-error, duplicate and test-artifact records without rewriting immutable artifacts. |
| D-132 | Use the latest eligible clinician-confirmed baseline for each exact compatible series | Accepted | Eligibility requires observation date at or before the comparison plus exact instrument, version, scoring key, scoring version, subscale, informant and individual-rater identity. Baselines are never created automatically. |
| D-133 | Exclude the ADMiRE 2026 competitive benchmark from scientific report references | Accepted | ADMiRE 2026 remains a functional benchmark and registered product reference. It is not presented as clinical evidence validating a patient-specific conclusion. |
| D-134 | Return requirement 04.12 to Partial | Accepted | Bounded holiday, literacy, rescheduling and assisted-completion support exists, but broader accessibility, burden and transition evidence is not complete. |
| D-135 | Freeze the private synthetic demonstrator after Phase 7.5G | Accepted | Phase 7.6, real data, public release, production communications, live integrations and additional expenditure remain unauthorised. |
| D-136 | Accept and freeze the expert demonstrator release candidate | Accepted | The frozen application identifier is commit `48a69a62ebebb052967ec58f8bfffa90e8f7208d`; the deployed identifier is Worker version `958433b6-b226-4d52-9948-0e574a3c2c39`. Later governance-only records do not change the accepted application release. |
| D-137 | Prohibit live write testing against curated showcase patients | Accepted | The six named legacy Priya clinical-writer scripts and every other write-capable live harness are prohibited against the frozen environment. Future behavioral tests use isolated synthetic environments or dedicated QA patients. |
| D-138 | Limit the frozen demonstrator to governed private expert review | Accepted | Real-world clinical use, commercial release, public access and Phase 7.6 remain unauthorised. The Expert Review Guide awaits product-owner direction. |
| D-139 | Accept the Expert Review Guide v1.2 distribution package and close Phase 7.6 | Accepted | The package is bound by SHA-256 `0B4307D0D1E13B60E41B5872FBA0999A393DDD78CB83DE2F2721E57E826DD4E5` to the frozen application commit and Worker version. This documentation-only closeout does not move the freeze tag, alter benchmark statuses, change the application or authorise Phase 8. |

## Decisions awaiting owner input

- Consent, guardian authority, child contribution, retention, privacy, safety, and regulatory ownership.
- DNS ownership or delegated zone access required to attach `monitor.threadline.com.au` to the deployed Worker.
- Confirmation that the Priya report is entirely synthetic and that its historical instrument wording may lawfully be retained.
- Navigator and SNAP external contract ownership once supported interfaces exist.
- Written confirmation for any distribution of the interim SWAN beyond the private demonstrator, including the adapted presentation.
- Approval and authoritative definitions for any additional instrument. Candidates remain inactive until rights, wording, scoring and clinical review are complete.
- Confirmation that UCLA request 810 covers longitudinal Monitor use, plus authorised scoring and norm implementation for RCADS-25.
- Appointment of a clinical approving authority and definition of the clinical activation workflow.
- Approval of retention, malware scanning and access controls before supporting permission documents are uploaded to Monitor storage.
- Agreement, IP terms, ethics and privacy approvals, data management and release authority for any University of Melbourne research collaboration or data flow.
- Supply the access-restricted HealthLink implementation pack when Phase 6.2 is explicitly authorised. Live HealthLink interfaces, partner engagement, UAT, compliance and commercial approval remain Phase 9.2 gates.
- An authorised child or young-person definition, plus approved consent, assent and information-sharing rules, before activating child collection content.
- Appoint a clinical approving authority and approve or replace the provisional Phase 5 review configuration before any clinical use.
- Appoint evidence-review and clinical-review owners before reviewed Evidence Library entries or contextual explanations can support clinical release.
- Decide whether future production PDFs require formal PDF/UA tagging in addition to the current searchable A4 output.
- Confirm and register the Australian SMS sender identity before any external SMS test.
- Approve the exact synthetic email and SMS test recipients before restricted delivery is exercised.
- Provide or approve an existing SonarQube or SonarCloud project and repository secrets if central analysis is required before production readiness.
- Confirm whether benchmark requirement 14.06 describes a maximum navigation budget or requires exact item counts. The current approved experience is simpler at three clinician and two family items.
- Name production support, privacy, safety, incident and evidence-review owners, plus support hours and escalation targets.
- Approve recovery objectives and an isolated Supabase backup restoration exercise before any production continuity claim.

## Phase 7.5F final integrity decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-129 | Authorise report artifacts by report purpose and named recipient, not patient access alone | Accepted | Clinician reports require current clinical access. Family reports require approval, explicit sharing, an active individual recipient grant, a current guardian relationship and an unsuspended account. Revocation and care-team withdrawal end future access without deleting the record. |
| D-130 | Use one authoritative teacher notice record for display and acknowledgement | Accepted | The invitation projection supplies the exact notice text, numeric version and SHA-256 hash. Session start fails closed unless all three match the recorded acceptance. |
| D-131 | Keep teacher-origin metadata clinician-only under the conservative interim boundary | Accepted interim safeguard | New teacher submissions create clinician-only timeline records with structured source context. Family queries, reports, exports and automated summaries apply the same restriction. |
| D-132 | Enforce the private gate through a persistent per-address Durable Object | Accepted | The seventh failure starts a 15-minute block stored outside an individual Worker instance. A successful login resets the persisted record. Distributed-source attacks remain an infrastructure-level limitation. |
| D-133 | Withhold every growth centile lacking verified server-controlled provenance | Accepted interim safeguard | Raw measurements and transparent BMI remain visible. Historical browser-generated centiles are preserved in source records but are not presented as authoritative in current application views or new reports. |
| D-134 | Treat care-team consent withdrawal as prospective access revocation | Accepted interim safeguard | Withdrawal revokes the subject's active guardian relationship and individual report grants for future access. It does not erase retained clinical records or claim to determine statutory access and retention rights. |
| D-135 | Integrate remaining MBC recording and presentation into existing patient screens | Accepted | Baselines, medication context, blood pressure, tolerability, monitoring completeness, care activities and documents use progressive disclosure. No new top-level navigation or independent treatment-recommendation function was introduced. |
| D-136 | Bind new approved PDFs to renderer `phase75f-v1` | Accepted | Approval snapshot, audit record, exact PDF bytes, checksum and renderer now use the same version. Earlier approved artifacts remain immutable. |
| D-137 | Conclude Phase 7.5F at the private synthetic expert-demonstrator boundary | Accepted | Phase 7.6, real data, public release, production communications, live HealthLink and clinical use remain unauthorised. |

## Product Completion Programme and Goal A decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-140 | Resume product development from post-Phase 7.6 main commit `956bef37e66cfbcc22670795cf3999fa9fced48e` while preserving the original demonstrator freeze | Accepted | The freeze remains an immutable historical milestone. New work uses separate branches and isolated synthetic environments. |
| D-141 | Retain Expert Review Guide v1.2 as an internal reference draft | Accepted | Its former distribution designation is superseded. Expert engagement, guide revision and distribution remain deferred. |
| D-142 | Use append-only clinician factual records for Goal A clinical information | Accepted | This completes neutral recording without diagnosis, treatment recommendation, risk scoring or automated routing. |
| D-143 | Treat Threadline structured tolerability as a versioned provisional record, not a validated instrument | Accepted | Explicit response state, severity, impact, context and baseline support synthetic evaluation while instrument rights and clinical approval remain separate. |
| D-144 | Use a Worker-authenticated, service-only boundary for provisional CDC growth calculations | Accepted with limitation | Raw values, dataset checksums, method, configuration version and approval status persist together. Australian clinical suitability and specialist validation remain unresolved. |
| D-145 | Keep blood-pressure centiles, heart-rate reference values, abnormal flags and clinical reference lines inactive | Accepted | Authoritative sources, rights, validation, clinical safety policy and approval remain unresolved. |
| D-146 | Reclassify five neutral review functions from Decision required to Partial | Accepted | Neutral recording is implemented, while clinical content, escalation, consent policy and safety decisions remain explicitly unresolved. |
| D-147 | Do not provision a separate paid development project without owner approval | Accepted | Local implementation continues. Live migration, screenshots and end-to-end verification require an isolated environment and must not use the frozen demonstrator. |

## Product Completion Programme Goal B decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-148 | Implement two-way care communication as bounded patient-scoped records | Accepted | The feature supports information requests, observation clarification, administration and care coordination. It is not emergency messaging, triage, continuously monitored care or external delivery. |
| D-149 | Record assisted completion as administration context, not a different questionnaire | Accepted | Respondent, helper role, help type and response-entry attribution are retained. Approved item wording cannot be changed. Remote child collection remains disabled pending specialist approval. |
| D-150 | Govern resources as versioned source-linked metadata | Accepted | Monitor links to authoritative content, records applicability and sharing permission, and does not reproduce restricted content or generate patient-specific recommendations. Seeded resources remain in review. |
| D-151 | Use code-controlled report templates rather than a free-form template builder | Accepted | Templates define sections and optional appendices while preserving clinician authorship, existing approval, immutable artifacts, provenance and access controls. |
| D-152 | Treat school reports as monitoring summaries within the MBC scope | Accepted | Monitor may organise teacher contributions, school context, functioning and agreed supports. It does not perform a full educational or diagnostic assessment. |
| D-153 | Keep reusable review workflows versioned and provisional | Accepted | A clinician selects an applicable workflow. Configuration identity and version are audited, but the workflow is not represented as an approved clinical protocol or decision-support recommendation. |
| D-154 | Keep all production communication delivery locks in place during Goal B | Accepted | Existing templates, preferences, scheduling, suppression, retries and application limits remain active. No email or SMS is sent without approved recipients and explicit authority. |

## Product Completion Programme Goal C decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-155 | Keep Goal C adapters provider-independent and inside Monitor | Accepted | Executable ports and tests complete the internal boundary without a shared database, shared credential, public endpoint or premature shared service. |
| D-156 | Use signed partner requests with independently governed credential lifecycles | Accepted | HMAC-SHA256 signatures, scope, expiry, revocation, replay protection, idempotency and rate limits are maintainable for isolated synthetic verification. Only secret fingerprints persist. |
| D-157 | Treat the Monitor producers as executable references, not evidence that another product conforms | Accepted | Navigator and SNAP-5 require separately authorised producer adapters and their own mapping tests. Read-only inspection found no supported producer at the recorded commits. |
| D-158 | Preserve withdrawal as a provenance event rather than deletion | Accepted | A receiving clinical record remains traceable. Withdrawal changes transfer status and future reliance without rewriting or erasing retained evidence. |
| D-159 | Use internal FHIR R4 representations without inventing terminology mappings | Accepted | Base resources support executable mapping tests. External terminology and provider conformance require authoritative codes, target profiles and specialist validation. |
| D-160 | Implement Contribute as a provider-independent structured review return | Accepted | Identity, authority, factual fields, provenance, duplicates and corrections can be completed without inventing a proprietary SmartForms interface. |
| D-161 | Implement Interact as a local SMART security foundation | Accepted | Discovery, HTTPS, S256 PKCE, state, scopes, patient context and revocation are independently testable. Vendor compatibility remains external. |
| D-162 | Verify cumulative Goal A, B and C migrations on isolated PostgreSQL during Goal C | Accepted | All 43 migrations and 425 assertions passed without using hosted infrastructure or the frozen demonstrator. |

## Product Completion Programme Goal D decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-163 | Keep organisation membership separate from patient authority | Accepted | Independent clinicians and practice members use the same explicit care-relationship rule. Membership, ownership and administration never grant broad patient access. |
| D-164 | Add Monitor application-session revocation above the authentication provider | Accepted | The current JWT session identifier is registered and can be denied by `private.can_use_app`, while password recovery and credential lifecycle remain with Supabase Auth. |
| D-165 | Limit operational analytics to privacy-safe service events | Accepted | Event keys, outcomes, durations and non-identifying dimensions support product operations without patient-level clinical interpretation or third-party transmission. |
| D-166 | Keep retention configurable but automatic deletion disabled | Accepted | Legal retention rules and destructive lifecycle decisions remain unresolved. Access revocation, correction, retention and deletion remain separate processes. |
| D-167 | Represent entitlements without pricing or payment collection | Accepted | Evaluation and access states support onboarding. No price, charge, billing integration or paid participation is approved. |
| D-168 | Treat isolated restoration as engineering evidence, not provider recovery assurance | Accepted | The local procedure verifies schema, data, artifacts, audit history, RLS and migration compatibility without making hosted recovery claims. |
| D-169 | Keep OpenID Connect foundations disabled until provider verification | Accepted | HTTPS, PKCE and non-secret metadata are independently testable. Provider compatibility, secret handling and production redirect configuration require later verification. |
| D-170 | Enforce local security and output-handling checks in the repository quality gate | Accepted | The gate detects defined high-risk patterns and Goal D RLS omissions. It is not a substitute for penetration testing or Sonar analysis. |
| D-171 | Preserve lazy report-font loading and document the size advisory | Accepted | Report libraries already load only in the report-generation path. Removing approved font support could reduce typography or accessibility quality, so speculative refactoring is not justified. |
| D-172 | Reconcile benchmark status only from behavioural evidence | Accepted | Goal D closes five open requirements and records exact missing criteria for all 68 remaining non-excluded items without adding exclusions. |

## Product Completion Programme Goal D2 decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-173 | Treat Goal D2 as final independently achievable paediatric functional completion | Accepted | The benchmark remains canonical at 269 rows and 33 exclusions. Newly approved functionality is tracked in a separate supplementary register. |
| D-174 | Use one longitudinal sleep domain | Accepted | Routine observations, time-limited diary entries, treatment context, review snapshots and reports use one source record. New duplicate sleep entries in tolerability are blocked while historical records are preserved. |
| D-175 | Keep PROMIS sleep and CSHQ as rights-gated catalogue shells | Accepted | Age and readiness metadata may be retained, but item wording, definitions and scoring remain absent until authoritative material, permissions and clinical approval are available. |
| D-176 | Adopt respondent-specific check-in budgets as product targets | Accepted | Parent and child targets protect simplicity without shortening validated instruments, omitting required monitoring or representing time budgets as clinical thresholds. |
| D-177 | Use the seven-stage profile as a provisional configurable programme | Accepted | The profile supports synthetic functional evaluation and bounded clinician customisation. It is not represented as an approved clinical protocol. |
| D-178 | Limit initial child participation to clinician-facilitated bounded contributions | Accepted interim safeguard | Distinct source, age, assent, authority and confidentiality scope are recorded. Remote child collection remains disabled pending specialist approval. |
| D-179 | Preserve records during authorised care-mode transition | Accepted | Family-independent observations, results, goals, sleep and provenance are retained. Historical records are not automatically converted into confirmed treatment baselines. |
| D-180 | Use server-controlled AAP and RCH factual physical comparisons | Accepted with limitation | AAP simplified blood-pressure values are screening comparisons, not centiles. RCH heart-rate values are a factual guide. Neither creates alerts, diagnosis or treatment advice. |
| D-181 | Complete five code-controlled professional report families | Accepted | Clinical Review, Family Review, GP Progress, Discharge and School Monitoring reports share approval, immutable artifact, correction, provenance and audience-access controls. |
| D-182 | Treat clinical release approval separately from technical completion | Accepted | Scientifically defensible provisional functions may be technically verified while instrument rights, clinical approval, legal approval and regulatory release remain explicit gates. |
| D-183 | Keep external communication testing restricted | Accepted | Genuine email and SMS may be tested only to designated synthetic recipients, without clinical content, using application and provider limits. Unrestricted delivery remains disabled. |
| D-184 | Reserve cross-product producer work for Goal D3 | Accepted | Monitor-side contracts and handovers are complete. Navigator and SNAP-5 repositories remain unchanged until separately authorised. |
| D-185 | Deploy cumulative Goal A to D2 changes to the existing independent Monitor environment | Accepted and completed | Synthetic-only checks, recent managed backup evidence, clean migration verification and rollback procedures preceded deployment. Hosted writes were restricted to the dedicated QA Regression patient. |
| D-186 | Treat managed backup evidence and isolated restoration as the current recovery basis | Accepted with limitation | Two completed Sydney-region managed backups were observed and prior isolated restore assertions remain valid. A new manual hosted dump was not created because the CLI path requires unavailable Docker, and no hosted restore claim is made. |
| D-187 | Keep external communication delivery locked until test destinations are explicitly verified | Accepted | Provider and application functionality is complete, but no external email or SMS is sent without a verified destination, receipt-confirmation path and confirmed SMS sender identity. |
| D-188 | Keep the configured custom domain pending parent-zone authority | Accepted external blocker | The Worker route is configured, but Cloudflare returned HTTP 400 for domain record operations and DNS returns SERVFAIL. The owning account must expose the zone or delegate sufficient DNS authority without changing unrelated records. |

## Product Completion Programme Goal D2.1 decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-189 | Retain linear age interpolation as the only selected CDC growth method | Accepted | Official CDC data guidance permits interpolation of L, M and S. The selected implementation is versioned as `cdc-lms-linear-interp-v1`. `CDC-G-04N` remains a comparison example only. |
| D-190 | Replace the RCH heart-rate guide implementation with verified NHANES NHSR No. 41 brackets | Accepted for private synthetic evaluation | Every transcribed value from Tables 2 and 3 was independently checked. Results remain grouped, sex-specific, descriptive and provisional. The medication-exclusion caveat is always retained. |
| D-191 | Retain Fleming 2011 as an Evidence Library comparator only | Accepted | Fleming is not used by any selected calculation. The prior dataset-verification dependency is superseded by completed NHANES table verification. |
| D-192 | Implement AAP blood-pressure comparison structure without reproducing restricted table values | Accepted | Completed-year age selection, nearest configured height column and lower-inclusive band logic are testable. Full values, release use and clinical classification remain blocked by permission and governance. |
| D-193 | Keep PROMIS sleep scoring inactive while implementing a complete-response local-scoring boundary | Accepted | A future approved form must use its own pinned scoring table locally. Incomplete responses are not scored, no prorating occurs and nothing is sent to an external scoring service. |
| D-194 | Limit longitudinal change to factual compatible-series differences | Accepted | Monitor does not apply reliable-change or clinical-importance labels to SWAN or WFIRS-P. Score-specific uncertainty requires authoritative approved parameters. |
| D-195 | Preserve WFIRS-P blank and not-applicable as separate response states | Accepted | Both are excluded from numeric aggregation, but missing and not-applicable counts remain distinct. An incomplete result is not treated as clinically valid without an approved minimum-completion rule. |
| D-196 | Separate scientific review, demonstration visibility and clinical activation | Accepted | Final handover content may be visible in the private synthetic demonstrator while remaining in review and not activated for real clinical use. |

## Product Completion Programme Goal D3 decisions

| ID | Decision | Status | Implementation disposition |
|---|---|---|---|
| D-197 | Present original SNAP-5 results without Navigator recalculation | Accepted, pending Navigator review | Monitor and SNAP-5 preserve source values. Navigator J-02 remains unmodified. |
| D-198 | Use single-use, revocable, seven-day invitations | Accepted | Source expiry, locking, revocation and supersession are implemented locally. |
| D-199 | Require actual SNAP-5 integration | Accepted | The actual SNAP-5 repository has a dedicated D3 branch. Stubs are not final acceptance. |
| D-200 | Permit authorised original-document transfer | Accepted with release guard | Monitor supports private synthetic transfer. SNAP-5 report export and real documents remain disabled. |
| D-201 | Share eligible information by default with optional selection | Accepted | Grants default to all eligible. Restricted content stays excluded. |
| D-202 | Use persistent automatic synchronisation by default | Accepted | Grants also support approve-each mode. Source and receiver queues are durable. |
| D-203 | Permit only the three approved clinical directions | Accepted | No reverse clinical writeback exists. |
| D-204 | Provide consistent Connected Products controls | Accepted, partially implemented | Monitor and SNAP-5 are implemented locally. Navigator is pending. |
| D-205 | Permit independent family connection to Monitor | Accepted | Information remains family-provided history until review. |
| D-206 | Prevent clinician initiation bypassing family authority | Accepted | Requests grant no access and receiver establishment requires current family authority. |
| D-207 | Require clinician confirmation before compatible screening joins a series | Accepted | Compatibility and baseline confirmation remain separate. |
| D-208 | Keep connection management outside paid gates | Accepted | Connections neither read nor change entitlements. |
| D-209 | Include authorised SNAP-5 results in new Navigator Evidence Reports | Accepted, pending Navigator review | Earlier releases remain immutable. J-02 and J-04 are required. |

## Product Completion Programme Goal D3A decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-210 | Use native disposable PostgreSQL 17 for cumulative migration and pgTAP verification | Accepted | The harness tests real PostgreSQL semantics without hosted writes, additional infrastructure or changes to the frozen demonstrator. |
| D-211 | Derive Monitor-request invitation tokens deterministically at the SNAP-5 Worker boundary | Accepted | A domain-separated HMAC over the request and current draft permits safe lost-response and concurrent retry while the database stores only the SHA-256 hash. |
| D-212 | Keep submitted SNAP-5 responses immutable and expose correction as unsupported | Accepted | No lawful source correction operation exists in the current product. A new screening remains a distinct record. Withdrawal is an explicit provenance event and never rewrites responses. |
| D-213 | Exclude withdrawn and control events from current source manifests | Accepted | A manifest reports current clinical items only. Grant and connection controls remain in the ordered change feed and audit history. |
| D-214 | Treat local database execution as engineering evidence, not cross-product acceptance | Accepted | Genuine acceptance still requires separately configured running applications, independent credentials, hosted persistence and observed end-to-end outcomes. |
| D-215 | Stabilise Monitor tests by bounding worker concurrency and async test waits | Accepted | The transient failure came from test-runner saturation during lazy loading. Product timing and navigation behaviour were not changed. |

## Product Completion Programme Goal D3B decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-216 | Activate only the direct SNAP-5 to Monitor direction in the existing private synthetic environments | Accepted and completed | Exact project, backup, migration and gate checks passed. Navigator remains untouched and no new infrastructure or cost was introduced. |
| D-217 | Register every Monitor inbound credential in the governed integration registry and enforce its validity window | Accepted | Durable nonce replay protection requires a persistent active credential identity. Cloudflare secret rotation alone is insufficient, and unknown, revoked, expired or not-yet-valid credentials are denied at the database boundary. |
| D-218 | Keep provisional SNAP-5 transfer response-only | Accepted interim safeguard | The current registry can share permitted synthetic responses and informant provenance, but not wording, scores, reports or authoritative SNAP-5 claims. |
| D-219 | Treat direct service integration as genuine pathway evidence but not three-product acceptance | Accepted | The actual SNAP-5 and Monitor applications passed 32 checks. Navigator-specific and all-three scenarios remain blocked or fixture-only. |
| D-220 | Keep compatible-series and baseline confirmation blocked for provisional unscored evidence | Accepted | No approved scoring method or compatibility metadata exists for the provisional registry. Automatic synchronisation cannot create clinical confirmation or a treatment baseline. |

## Product Completion Programme Goal D4A decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-221 | Use the Living Line as continuity context rather than a clinical progress score | Accepted and implemented | The line is derived from dated local contributions and authorised received items. It has no percentage, rank, direction-of-improvement or clinical interpretation. |
| D-222 | Keep sharing-scope expansion in the source product | Accepted and implemented | Monitor can display its received scope and disconnect, but cannot enlarge source authority. Source expansion requires family confirmation in the source product. |
| D-223 | Retain canonical benchmark statuses after D4A | Accepted | D4A completes the supplementary Monitor Thread experience but does not remove the external, clinical, licensing or roadmap dependencies on any of the 49 unresolved canonical rows. |
| D-224 | Treat local Chromium captures as browser presentation evidence only | Accepted | They verify responsive Monitor components with representative synthetic state. They do not replace authenticated hosted journeys, genuine cross-product acceptance or human usability evaluation. |

## Product Completion Programme Goal D4C decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-225 | Rename future school reports to School Progress Summary while retaining `school_monitoring_summary` internally | Accepted and implemented | The user-facing change applies to new template version 3. Previously approved report rows and PDF bytes are not rewritten. |
| D-226 | Record family review of a shared medication resource as a distinct audited event | Accepted and implemented | The event records who and when, does not imply comprehension or consent, and does not add medication advice. Re-sharing creates a new review opportunity while audit history remains intact. |
| D-227 | Store optional teacher-reported supports in the scoped measurement session assistance record | Accepted and implemented | This preserves teacher attribution, submission date and clinician-only confidentiality without adding a school module or automated interpretation. |
| D-228 | Bound FHIR round-trip verification to Monitor-generated synthetic collections | Accepted and implemented | Semantic parsing is an isolated contract test and is not a general clinical import endpoint or conformance claim. |
| D-229 | Use the existing Worker schedule and database for synthetic availability alert lifecycle evidence | Accepted and implemented | Checks create, deduplicate and resolve non-patient operational alerts without external delivery, a new supplier or additional spend. |
| D-230 | Separate engineering accessibility evidence from formal conformance | Accepted | Automated and browser checks can close the engineering acceptance boundary while specialist assistive-technology, representative-user and PDF/UA review remain release dependencies. |
| D-231 | Deploy Goal D4C only to the existing private synthetic Monitor resources | Accepted and completed | A current physical backup, isolated database verification, dry-run migration check, private-gate controls and synthetic communication mode were confirmed before applying the additive migration and deploying Worker version `679a2116-839e-4bed-9745-b0999f5f4675`. The known custom-domain zone-authority limitation remains open. |

## Product Completion Programme Goal D4R decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-232 | Adopt Story First, Radical Simplicity, Embedded Science, Seamless Thread and Connected Ecosystem as the five permanent product pillars | Accepted | Story and immediate action become the organising layer while scientific depth, provenance and ecosystem continuity remain available without crowding the default view. |
| D-233 | Replace patient-record tabs with the Option B Story First structure | Accepted and implemented | Clinicians see Now and Earlier chapters. Families see the child's story, due work, observations, goals and earlier chapters. Existing capabilities remain available through contextual controls and progressive disclosure. |
| D-234 | Treat the Product Simplicity Acceptance Contract as a standing product gate | Accepted | Navigation budgets, completion targets, WREN and ESTUARY histories and initial and focused audits are repeatable evaluation methods. They do not establish formal usability, accessibility or clinical approval claims. |
| D-235 | Keep measurement series separate while sharing compatible time axes and treatment context | Accepted and implemented | Parent, teacher, child, instrument version, scoring method and individual rater identity remain distinct. Missing responses remain unplotted and no causal interpretation is generated. |
| D-236 | Keep Goal D4R within the existing data, permission and governance model | Accepted | No database migration, new authority, new instrument content, Navigator change or SNAP-5 change is required for the information architecture refinement. |
| D-237 | Preserve canonical benchmark statuses during Goal D4R | Accepted | Story First is a supplementary simplicity acceptance layer. It does not independently close licensing, clinical, privacy, external integration or specialist-review dependencies in the 269-row register. |
| D-238 | Deploy Goal D4R only to the existing private synthetic Monitor Worker | Accepted and completed | No database migration or permission change was required. Cumulative gates passed before deployment of Worker version `60027f03-1dc4-42f5-a759-081763be3324`; private access, no-index and synthetic delivery controls remain active. |

## Goal E1 decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-239 | Treat Story First, Radical Simplicity, Embedded Science, Seamless Thread and Connected Ecosystem as the controlling five-pillar model | Accepted and reconciled | D-232 supersedes the earlier four-pillar terminology for active product governance. Historical records remain unchanged. |
| D-240 | Retain Goal E acceptance pack v1.1 as an exact synthetic test fixture | Accepted and implemented | The manifest, data, scripts and synthetic documents are committed unchanged under the test fixture boundary. No restricted instrument wording or real patient data is introduced. |
| D-241 | Use WFIRS-P blank handling outcome A for the current implementation | Accepted existing behavior | Because the controlled definition marks every item required, a blank blocks submission and scoring while in-progress responses remain distinct. Blank is never recoded as zero or not applicable. |
| D-242 | Separate standalone technical acceptance from human, clinical and cross-product acceptance | Accepted | Automated or local browser evidence cannot establish usability targets, clinical suitability, formal conformance or genuine Navigator acceptance. Each remains separately classified. |
| D-243 | Preserve canonical benchmark statuses during Goal E1 unless new executed evidence satisfies the complete criterion | Accepted | The acceptance run confirmed existing statuses but did not use stub-only, inherited or unexecuted evidence to upgrade any row. |
| D-244 | Correct four bounded accessibility defects without redesigning the approved UX | Accepted and implemented | The corrections add a semantic family auxiliary heading, improve two small-label contrast cases and repair an invalid ARIA group declaration. |

## Goal E1A decisions

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-245 | Do not rotate or bypass non-exportable hosted credentials during E1A | Accepted | Cloudflare confirms the approved bindings exist but does not export their values. The product owner must supply the existing five values through a local-only secret file before credentialed acceptance can proceed. |
| D-246 | Preserve `AS-47` while applying the five approved strategic pillars | Accepted | The owner-supplied pack retains its historical wording for byte-level provenance. Active acceptance uses Story First, Radical Simplicity, Embedded Science, Seamless Thread and Connected Ecosystem. |

## Canonical domain delivery

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-247 | Use a minimal Cloudflare Pages gateway for the externally managed Monitor subdomain | Accepted and implemented | Pages can validate an externally managed subdomain through a CNAME without transferring the parent zone. An internal service binding preserves the existing Worker as the sole application and security boundary. The approach changes no existing DNS record, adds no fixed-cost service and avoids a second application architecture. |

## Restricted expert communications

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-248 | Retain genuine email and SMS delivery in restricted test mode for the private expert environment | Accepted and implemented | Delivery is available only to verified contacts bound to active authenticated accounts and explicitly enabled through notification preferences. The application caps delivery at 25 emails and 5 single-unit SMS messages per Sydney day, suppresses pre-activation queue records, rejects clinical content, preserves audit history and keeps direct diagnostic dispatch disabled. SMTP2GO shared-pool SMS provisioning remains subject to provider account activation, without a dedicated number or auto-recharge. |
| D-249 | Adopt Transactional Communications v2 for the private expert environment | Accepted and implemented | Twenty application email templates, eight SMS templates and two Supabase Auth templates use one versioned Threadline layout with plain-text alternatives, preview text, Australian dates and content minimisation. Care team and teacher invitations require explicit recipient consent attestation, remain synthetic-patient scoped and preserve secure-link revocation and expiry. Child participation remains disabled. Historical queued messages remain suppressed. |
| D-250 | Adopt simplified Threadline transactional copy as template version 3 | Accepted and implemented | The product owner approved a Threadline-first voice, concise copy, a discreet configurable evaluation footer and safety wording only where relevant. Versions 1 and 2 remain immutable. Delivery consent, recipient verification, rate limits, audit history, scoped links and production locks are unchanged. |

## Final Monitor feature closure

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-251 | Use a deterministic, non-destructive Goal E presentation namespace in the existing private Monitor project | Accepted and implemented | The presentation loader creates only synthetic records with dedicated identifiers, preserves existing curated and frozen records, and fails closed when approved evaluation accounts are unavailable. |
| D-252 | Display entered-in-error physical records in a separate correction history | Accepted and implemented | Clinicians need to see the original date and correction reason. Invalid values remain excluded from active charts, summaries and report calculations while database audit history is preserved. |
| D-253 | Do not rotate non-exportable SNAP-5 partner secrets solely to recreate acceptance evidence | Accepted | A fresh regression requires existing service and HMAC values that Cloudflare does not export. The prior genuine 32 of 32 result remains evidence, but is not described as a fresh run. Credential rotation requires a separately controlled cross-product change. |
| D-254 | Preserve clinical, licensing and specialist-assurance gates in the final benchmark | Accepted | Completion of routine engineering work does not activate restricted instruments, establish clinical approval, approve outcome claims or replace external assurance. Custom-domain requirement 10.18 is the only canonical status upgraded by this closure. |

## Final software completion

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-255 | Rotate SNAP-5 partner secrets only under the product owner's explicit completion authority | Accepted and completed | Two direction-specific, time-bounded credentials were rotated across Monitor and SNAP-5 while unrelated secrets were preserved. The 32-check genuine regression passed and rollback versions were retained. This supersedes D-253 for this explicitly authorised run. |
| D-256 | Use a separate QA patient for teacher acceptance | Accepted and completed | A fresh scoped invitation verified hosted saving, resumption and submission without modifying any curated patient or invitation. The temporary QA clinician relationship was revoked after capture. |
| D-257 | Keep Navigator transfer disabled by default and separate from primary deployment | Accepted | Actual application code and isolated hosted services passed the Phase 1 transfer boundary. Jesse review and a separate product-owner deployment approval are still required before connecting the primary Monitor environment. |
| D-258 | Preserve canonical benchmark statuses after final technical completion | Accepted | Fresh Navigator, SNAP-5, teacher, report and pgTAP evidence strengthens the existing register but does not remove clinical, licensing, legal, specialist-assurance, product-agreement or primary-deployment gates. |
| D-259 | Retain a private isolated Vercel Navigator integration preview without connecting primary Monitor | Accepted and implemented | The preview deploys the exact Navigator integration commit from a clean archive, uses Vercel Authentication, isolated Sydney Supabase services, isolated secrets and a stable signing key. Six hosted transfer groups passed. A protected cold-PDF bundling correction remains subject to Jesse approval, and primary Monitor connection still requires separate product-owner authority. |

## Final independent review remediation

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-260 | Resolve PF-1 to PF-7 at their shared presentation and data-derivation boundaries | Accepted and implemented | Human labels, family care status, instrument names, correction provenance, tolerability presentation and chart label placement are corrected across the relevant components rather than patched for one synthetic record. Automated and hosted regression evidence passed. |
| D-261 | Provision one isolated practice and writable Anika copy per approved expert reviewer | Accepted and implemented | Shared curated reference records remain read-only. Reviewer workspaces, practices, relationships, resets and audit records are isolated. No external reviewer is provisioned until the owner approves the reviewer list. |
| D-262 | Use a dependency-aware public health probe with no-cost external monitoring | Accepted and implemented in part | The deployed probe checks runtime configuration, database reachability and synthetic-only mode without exposing data. UptimeRobot activation awaits confirmation in the monitored support inbox, so external monitoring is not yet represented as active. |
| D-263 | Extend the existing SNAP-5 integration credential without rotating its secret | Accepted and implemented | Expiry is extended to 28 February 2027, unrelated credentials are preserved and the change is audited. SAT-21 remains unexecuted without an authorised read-only database catalogue export. |
| D-264 | Preserve canonical benchmark classifications during final remediation | Accepted | Root-cause corrections and stronger evidence do not remove external, clinical, licensing, legal or owner-decision dependencies. Counts remain 197 Verified, 34 Partial, 1 Not started, 2 Decision required, 2 Deferred, 0 Blocked and 33 Excluded. |

## MON-004 final engineering verification

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-265 | Reconcile repeated reviewer provisioning and use forward containment as the operational rollback | Accepted and implemented in the isolated environment | Reviewer-specific transaction locking and relationship reconciliation preserve one workspace and all existing records. Operational containment keeps additive tables, lifecycle events, read receipts and audit history. Destructive down-migration remains restricted to disposable databases. |

## MON-009 instrument and evaluation readiness

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-266 | Develop MON-009 on an isolated branch without redeploying the MON-004 evaluation candidate | Accepted and implemented | Dan and Ken retain the exact candidate under review. MON-009 begins at commit `1a01761b1473b67af1eb08d7fce609b4a707a883` and makes no hosted change. |
| D-267 | Keep RCADS-25 wording and norm tables outside Git while implementing governed engine support | Accepted and implemented | Restricted source files generate versioned Youth and Caregiver definitions, checksums and inactive staging artifacts locally. The repository contains only content-free configuration schemas, scoring logic, tests and provenance records. |
| D-268 | Keep SNAP-5 fail closed until authoritative scoring and evaluation-use permission are recorded | Accepted and implemented | Six inspected definitions remain provisional and contain no scoring methodology. Response and provenance transfer may continue within the existing approved boundary, but Monitor derives no SNAP-5 score and does not equate SNAP-5 with SWAN. |
| D-269 | Preserve the canonical benchmark classifications during MON-009 | Accepted | Implementation and local verification do not establish hosted activation, clinical approval, licensing completion, independent QA or human usability. Counts remain 197 Verified, 34 Partial, 1 Not started, 2 Decision required, 2 Deferred and 33 Excluded. |
| D-270 | Recommend post-evaluation deferral of live HealthLink, SmartForms, enterprise SSO and external terminology mapping | Proposed for owner decision | Each capability depends on partner, standards, licensing, commercial or customer inputs that are unnecessary for the private expert evaluation. The recommendation does not change canonical statuses until accepted. |

## MON-010 complete expert evaluation demonstrator

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-271 | Implement RCADS-25 Youth and Caregiver end to end for the private synthetic expert-evaluation candidate | Accepted and implemented locally | The product owner confirmed the necessary permission. Protected content remains outside Git, activation is synthetic-only and factual presentation creates no diagnosis, threshold alert or treatment recommendation. |
| D-272 | Permit governed remote Youth contribution only within the synthetic RCADS-25 evaluation boundary | Accepted and implemented locally | Guardian authority, consent reference, a versioned child notice, assent, sharing acknowledgement, a short-lived single-use token and clinical-team-only visibility are enforced. Hosted and clinical acceptance remain required. |
| D-273 | Keep SNAP-5 scoring fail closed while preserving connected response-only evidence | Accepted | Available source-product questionnaire journeys and Monitor transfer provenance are retained, but no score is invented while authoritative scoring and permission inputs remain unresolved. SWAN remains separate. |
| D-274 | Formally defer live HealthLink, SmartForms, enterprise SSO and external terminology mapping | Accepted | These four capabilities are unnecessary for private expert evaluation and depend on external commercial, partner, licensing or customer inputs. Existing synthetic and versioned foundations remain preserved. |
| D-275 | Make no clinical outcome or effectiveness claim until formal evaluation supports it | Accepted | Technical verification, clinical acceptance, human usability and commercial release are reported separately. |
| D-276 | Name Oliver as the private-evaluation support and incident owner without assigning a deputy | Accepted | The arrangement is proportionate to the bounded private evaluation. It does not establish a commercial support model or service level. |
| D-277 | Add a demonstrator-readiness view without replacing the canonical benchmark | Accepted and implemented | The 269 canonical IDs and status definitions remain authoritative. The additional view distinguishes local implementation from hosted and independent acceptance. |

## MON-011 final readiness audit and acceptance planning

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-278 | Reconcile executed evidence against the unchanged canonical acceptance boundaries | Accepted and implemented | Requirements 01.06, 03.12, 07.12 and 15.05 now have executed evidence satisfying their stated boundary. The canonical position becomes 203 Verified, 25 Partial, 1 Not started, 1 Decision required, 6 Deferred and 33 Excluded. Hosted revalidation after a material candidate change remains required without reopening the satisfied boundary. |
| D-279 | Progress MON-010 to controlled isolated hosted acceptance without another broad feature assignment | Proposed for product-owner approval | The audit found no unconditional application engineering gap before hosted evaluation. The candidate plan preserves MON-004, uses additive migrations and forward containment, and stops on any isolation, backup, permission, scoring, privacy, safety or cost failure. |
| D-280 | Retain neutral physical and measurement presentation until exact clinical methods are approved | Proposed for clinical and product-owner approval | BP centiles, abnormal flags and reference lines should not be invented to increase benchmark completion. Working factual trends are suitable for synthetic evaluation while the clinical method and regulatory boundary are reviewed. |
| D-281 | Use current factual pathways during expert evaluation for oppositional symptoms, sleep and tolerability, and keep SDQ inactive | Proposed for clinical and product-owner approval | Experts should evaluate the implemented factual pathways before Threadline obtains more licences or adds complexity. A later implementation or formal deferral must be an explicit decision. |
| D-282 | Treat curated Healthdirect and medicine information links as the default medication-information boundary | Proposed for product-owner and clinical approval | Existing governed authoritative links minimise maintenance and clinical authorship risk. Threadline-authored sheets should be created only if experts identify a specific unmet need. |

## MON-012 functional demonstrator completion

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-283 | Add a 204-function demonstrator denominator without altering the 269-row canonical benchmark | Accepted and implemented | The demonstrator view counts only authorised functions that can be completed and technically verified in the private synthetic environment. Clinical decisions, production assurance, human acceptance, external dependencies, deferrals and exclusions remain visible outside that denominator. |
| D-284 | Reuse only the isolated Monitor integration Worker and Sydney database for MON-012 | Accepted and implemented | Positive preflight confirmed isolation, synthetic records, recoverability and no incremental recurring cost. Primary Monitor, Navigator, Empiric and protected tags were unchanged. |
| D-285 | Activate RCADS-25 Youth and Caregiver only for the private synthetic evaluation boundary | Accepted and implemented | Both authoritative definitions retain version and content hashes, missing responses are never zero, raw and T-scores remain distinct, youth results are clinician-only and no interpretation, threshold or diagnosis is added. |
| D-286 | Use forward containment as the MON-012 operational rollback | Accepted | Restoring the previous Worker and disabling new synthetic instrument availability preserves responses, scores, plans, consent, messages and audit history. Destructive down-migration remains limited to disposable databases. |

## MON-015 final product quality

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-287 | Correct synthetic longitudinal fixtures through append-only replacements and governed current-record views | Accepted and implemented | Original physical-health and medication rows remain immutable. Correction links, replacement provenance and audit events preserve the complete history while reviewer-facing views exclude superseded values. |
| D-288 | Present CDC growth centiles only when independently reproduced with pinned provenance | Accepted and implemented for synthetic evaluation | Six Noah measurements use the selected linear age interpolation method and pinned CDC references. Presentation remains descriptive, identifies the US reference limitation and records clinical approval as provisional. No threshold or clinical interpretation is added. |
| D-289 | Make successful sign-in explicitly refresh application state | Accepted and implemented | The previous callback-only reload could leave an administrator session on the loading screen. Explicit refresh removes that race without changing authentication, role, RLS or private-gate controls. |
| D-290 | Retain the existing report PDF engine and disclose its lazy chunk size | Accepted | The font engine is isolated from normal interactive routes. A deeper PDF architecture change would add disproportionate risk during the finishing cycle, so the remaining build advisory is documented rather than hidden. |

## MON-015 approved report design v2.0

| ID | Decision | Status | Rationale |
|---|---|---|---|
| D-291 | Implement the five approved report designs within the existing governed artifact workflow | Accepted and implemented in the isolated environment | Distinct clinical, family, GP, transfer or discharge, and school renderers preserve deterministic generation, clinician approval, immutable bytes, amendments, provenance and audit history. The school report requires current purpose-specific family authority and excludes social functioning by default. |
| D-292 | Use Funnel Sans as the report body typeface while retaining Fraunces for display headings | Accepted and implemented | The approved v2.0 design package supersedes the earlier Inter report-body treatment. Official static TTF files are embedded for reliable searchable PDF output, and the supplied WOFF2 assets and OFL licence remain retained. |
| D-293 | Correct Noah's inconsistent late medication entries through append-only governed replacements | Accepted and implemented in the isolated synthetic environment | The original 4 November and 25 November rows remain immutable and linked to replacement current-dose confirmation records. The corrected clinical example remains provisional until qualified clinical approval. |
| D-294 | Do not fabricate a provider number for a synthetic clinician | Accepted and implemented | The GP progress letter requires a provider-number field. Because the retained synthetic Dr Lin profile has no registration identifier, the evaluation artifact states that the number is not applicable in synthetic evaluation. Real clinical use remains blocked unless a valid authorised credential is recorded. |

## UX Dan branch: Review v5 and Care structure

| ID | Decision | Status | Rationale |
|---|---|---|---|
| UX-DAN-01 | Make dated care records the default Care view and keep current monitoring facts in Overview | Owner-authorised and implemented for draft review | The owner explicitly requested viewing first, current care in Overview and realistic synthetic examples. Search and topic views support record retrieval without mixing configuration changes into care events. |
| UX-DAN-02 | Keep one global Record action and replace the duplicate Care recording action with Care setup | Owner-authorised and implemented for draft review | Monitoring stage, participation authority and diary activation describe configuration. Care setup groups those existing controls, with one labelled form shown in a protected modal. No new clinical or authorisation model is introduced. |
| UX-DAN-03 | Use typed client-record addresses, current navigation semantics and protected editing surfaces | Owner-authorised and implemented for draft review | Browser location, return context and dirty/busy protection address observed Review v5 failures. Role and patient-access enforcement remain in the existing owning layers. |
| UX-DAN-04 | Deliver a bounded frontend draft with per-finding and capability evidence | Implemented; human and hosted acceptance pending | Local technical checks do not close all 44 issue groups or re-certify the benchmark. Missing environment values, two unavailable vision documents and backend acknowledgement, questionnaire and report handoff cases remain explicit dependencies. No merge or deployment follows from this decision. |
| UX-DAN-05 | Keep Evidence results and their history together, with questionnaires as the separate task view | Implemented within owner-authorised Evidence UX work | Latest results expose inline trajectories for compatible series, with separate History and Source disclosure and exact original-response access. The legacy history address remains valid. Existing scoring and date-position helpers are reused; no instrument, clinical threshold or interpretation is added. |
| UX-DAN-06 | Merge existing questionnaire status and management into the same Evidence row | Owner-authorised and implemented for draft review | Reminder, Extend, Cancel and invitation controls use the exact existing request ID and API arguments beside each request. Duplicate operational rows are hidden in Care setup, while legacy authoring remains available. Pending actions protect navigation and filtering, and invitation forms preserve consent and norm-reference gates. Generated links survive filtering within the page; no backend or durable token storage is added. |

