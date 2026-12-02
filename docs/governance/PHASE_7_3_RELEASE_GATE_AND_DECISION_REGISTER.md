# Phase 7.3 release gate and decision register

Date: 26 November 2026

The private synthetic demonstrator may continue under its existing controls. No entry in this register authorises real patient data, clinical use, public release or external delivery.

## Release blockers

| ID | Priority | Decision or evidence required | Accountable authority | Current protection |
|---|---|---|---|---|
| G-01 | P0 | Lock intended purpose and obtain Australian software medical-device qualification, function and classification advice | Product owner with Australian regulatory specialist | Synthetic-only, no clinical or regulatory claim |
| G-02 | P0 | Appoint clinical safety owner and approve hazard acceptability, safety-net wording and release safety case | Product owner and appropriately qualified clinical authority | Preliminary hazard log and clinical boundaries |
| G-03 | P0 | Complete a formal privacy impact assessment, jurisdiction map, notices, lawful basis, consent and retention model | Privacy lead with Australian privacy counsel | RLS, audit, minimum data and synthetic-only |
| G-04 | P0 | Approve child safeguarding, guardian authority, capacity, assent, confidentiality, disclosure and escalation model | Safeguarding and clinical authorities with legal review | Child content unavailable and non-urgent boundary |
| G-05 | P0 | Approve rights, definition, scoring, population and clinical release for every active instrument version | Rights owner, psychometric reviewer and clinical authority | Separate status registry and metadata-only entries |
| G-06 | P0 | Verify clinician identity and professional registration using an approved process | Product owner, legal and operational owner | Administrative approval explicitly disclaims verification |
| G-07 | P0 | Establish the quality, risk, clinical evidence, change and post-market system required by the final regulatory position | Legal manufacturer and regulatory lead | Versioning, audit and engineering tests only |
| G-08 | P0 | Complete production security threat review and independent penetration test, including family and invite abuse cases | Security owner and qualified assessor | Private gate, Auth, RLS, headers and negative tests |
| G-09 | P0 | Approve production incident, privacy breach, clinical safety and safeguarding escalation with named responders and hours | Product owner, privacy, safety and support owners | Technical runbook and production delivery disabled |
| G-10 | P0 | Review supplier contracts, subprocessors, support access, transfer locations, retention, exit and assurance for real data | Privacy, security and legal owners | Independent services, Sydney core data and synthetic-only |
| G-11 | P0 | Approve recovery objectives and complete an isolated restoration and continuity exercise | Product owner and service owner | Platform backups and non-destructive runbook only |
| G-12 | P0 | Complete independent WCAG 2.2 AA and representative assistive-technology review, plus PDF accessibility decision | Accessibility owner and qualified assessor | Semantic controls, responsive UI and searchable PDFs |
| G-13 | P0 | Obtain specialist approval of the Phase 7.4 legal documents, privacy policy, consent model and production acceptance wording | Product owner and legal counsel | Versioned demonstration working drafts and authenticated acceptance flow are implemented and clearly labelled |
| G-14 | P0 | Approve all patient, family, child, teacher and recipient information-sharing rules | Privacy, clinical and safeguarding authorities | Relationship RLS and separate report audiences |
| G-15 | P0 | Determine the Australian regulatory pathway for each material function and the whole product, including whether physical-health, tolerability or emotional-wellbeing monitoring raises Monitor above Class I | Product owner with Tajanka or another Australian regulatory specialist | Function map, intended-purpose lock, synthetic-only gate and no classification claim |
| G-16 | P0 | Clinically and scientifically approve contextual evidence content and resolve all P1 review questions before publication or clinical release | Appointed clinical and evidence-review owners | Private demonstrator only, all 15 explanations marked expert review pending |

## Required pre-production decisions

| ID | Priority | Decision required | Decision authority | Current disposition |
|---|---|---|---|---|
| D-01 | P1 | Set production RPO and RTO and decide whether paid point-in-time recovery is necessary | Product owner | No new charge approved; daily backup capability only |
| D-02 | P1 | Decide whether Australian-only edge processing is required and proportionate | Privacy, security and product owner | Global Cloudflare edge documented; no paid add-on |
| D-03 | P1 | Set privacy, health-record, audit, communication and account-closure retention schedules | Legal and privacy owners | No production deletion or retention claim |
| D-04 | P1 | Decide whether formal PDF/UA conformance is required | Accessibility, legal and product owner | Searchable PDFs, no PDF/UA claim |
| D-05 | P1 | Approve independent clinical and usability evaluation plan and outcome claims | Clinical, regulatory and research owners | No effectiveness or equivalence claim |
| D-06 | P1 | Approve support model, contact channels, service hours and emergency redirection | Product and support owners | Private demonstrator support only |
| D-07 | P1 | Select production monitoring, alerting and security logging with safe payload and retention | Security, privacy and service owners | Worker observability disabled |
| D-08 | P1 | Approve external communication recipients, consent, sender identity and activation | Product, privacy and communications owners | Synthetic mode and restricted controls only |
| D-09 | P1 | Resolve the canonical domain and account authority | Product and Cloudflare account owners | Verified private Workers.dev route |
| D-10 | P1 | Define complaints, access, correction, data portability and representative-authority operations | Privacy, legal and support owners | Technical export and account request foundations |
| D-11 | P1 | Select the preferred Australian pathway after specialist review, including whether Class I inclusion offers a proportionate commercial advantage or whether Class IIa obligations are required | Product owner with regulatory specialist | No pathway claim; planning supports all options |
| D-12 | P1 | Approve the actual regulatory module boundary, if any, rather than relying on labels or database flags | Product, regulatory, clinical safety and architecture owners | Higher-risk functions remain separately identifiable and gated |
| D-13 | P1 | Resolve the 17 contextual evidence questions, including the five P1 publication gates | Clinical and evidence-review owners | Draft content can be demonstrated privately but not represented as approved |

## Strategic and later decisions

| ID | Priority | Decision required | Current boundary |
|---|---|---|---|
| S-01 | P2 | Approve any University of Melbourne collaboration, ethics route, agreement, data plan and public claim | Strategic direction only, no endorsement or data access |
| S-02 | P2 | Authorise an AI use case and complete a separate AI safety, privacy, clinical and regulatory case | AI remains disabled |
| S-03 | P2 | Approve live SNAP-5 or Navigator agreements and supported interfaces | Synthetic versioned contracts only |
| S-04 | P2 | Re-engage HealthLink and approve costs, UAT and compliance in Phase 9.2 | Synthetic messaging only, no charge |
| S-05 | P2 | Select markets and complete jurisdiction-specific regulatory assessments | Australia is the only current preliminary assessment |

## Routine controls confirmed without owner escalation

- The private gate, application authentication, synthetic-only boundary and no-index controls stay enabled.
- External delivery, AI, live partner integrations and child content stay disabled.
- Instrument definitions and scoring remain code-controlled with no unrestricted authoring.
- Practice membership remains outside the patient-access predicate.
- Administrative clinician approval remains distinct from professional verification.
- Historical evidence, informants, missingness and incompatible versions remain distinct.
- Engineering may maintain tests, documentation, dependency patches and reversible safety wording without expanding intended purpose.

The machine-readable register is `docs/reports/PHASE_7_3_DECISION_REGISTER.csv`.
