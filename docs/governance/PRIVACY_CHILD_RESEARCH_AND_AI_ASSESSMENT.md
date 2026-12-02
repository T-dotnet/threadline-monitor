# Privacy, child safeguarding, research and AI assessment

Date: 26 November 2026

Status: preliminary assessment for expert review. It is not legal advice, a completed privacy impact assessment or child-safety certification.

## Privacy impact assessment summary

Monitor would handle highly sensitive health information, identity and contact information, professional details, reports, communications metadata and audit records. The OAIC states that a private organisation providing a health service and holding health information may be covered by the Privacy Act even if it is a small business. Private health service providers in New South Wales, Victoria and the Australian Capital Territory may also be subject to state or territory health privacy law.

### Data lifecycle assessment

| Stage | Current design | Unresolved production requirement |
|---|---|---|
| Collection | Purpose-scoped fields, source attribution, synthetic data only | Lawful basis, consent and notice for each user and source, plus data-minimisation review |
| Authority | Patient relationships, guardian role and invitation scopes | Guardian authority, mature-minor capacity, shared-care, separation and dispute rules |
| Use | Care review, measurement and approved reporting | Final primary and secondary purposes, complaints and access/correction procedures |
| Disclosure | Audience-specific report and controlled export | Recipient authority, consent, minimum necessary content and cross-border assessment |
| Storage | Sydney Supabase core services with RLS | Contract, DPA, subprocessor, support access, retention and deletion approval |
| Edge processing | Global Cloudflare Worker by default | Real-data processing location, metadata boundary and entitlement decision |
| Communications | Synthetic mode, safe content and production disablement | Sender registration, consent, verified contacts, provider terms and test evidence |
| Retention | Immutable provenance and audit foundations | Record class schedule, child records, legal holds, account closure and deletion exceptions |
| Access and correction | Structured export and profile updates | APP 12 and 13 process, identity proof, representative authority and response time |
| Breach | Technical runbook foundation | Appointed privacy lead, Notifiable Data Breaches process, notification templates and exercise |

This review creates a preliminary PIA record but does not close benchmark requirement 10.11. A lawyer or qualified privacy professional must complete the assessment against the final entity structure, jurisdictions, contracts, notices, consent model, retention schedule and operating procedures.

## Child safeguarding

The Australian Human Rights Commission National Principles require child safety to be embedded in governance, children to be informed and heard, families to be involved, equity to be respected, concerns to be handled through child-focused processes and online environments to reduce harm.

Monitor currently has technical separation and a non-urgent boundary, but does not yet have an approved child-safety operating model. Before any child contribution or real child data:

1. appoint a safeguarding lead and escalation deputy;
2. approve age, capacity, guardian authority, assent and withdrawal rules;
3. define what a child can see, what a guardian can see and when confidentiality may be limited;
4. provide age-appropriate notices, complaints and help routes;
5. define disclosure triage, mandatory-reporting interfaces and emergency redirection by jurisdiction;
6. train and screen relevant personnel under applicable laws and organisational policy;
7. test coercion, shared-device, separated-family, unsafe-home and accessibility scenarios;
8. prohibit automated risk inference or claims of active monitoring;
9. review teacher invitations, report audiences and account recovery for child safety;
10. review and improve the safeguards with children, families and clinical experts.

Child collection content remains unavailable until these controls and the relevant instrument permissions are approved.

## Research governance

Research-led development does not authorise research involving people, access to University of Melbourne data, secondary use of clinical records or a collaboration claim. The National Statement on Ethical Conduct in Human Research 2025 became effective on 23 June 2026.

Any future research use requires a protocol-specific determination covering sponsor and institution, ethics review or documented exemption, participant information and consent, data management, privacy, security, Indigenous data considerations where relevant, conflicts, adverse events, publication, IP, withdrawal and release authority. Product analytics and quality improvement must not be relabelled to avoid appropriate ethics review.

The existing Research Translation Register may record public findings and product proposals. It must not contain participant data or represent a proposed collaboration as endorsed.

## AI governance

No external AI service is used. Current summaries and reports are deterministic and source-linked. This is the approved safety control.

Any proposed AI use requires separate owner authorisation and a documented case aligned to the Australian Government Guidance for AI Adoption. At minimum it must include accountability, impact and risk assessment, data and model provenance, privacy and IP review, representative evaluation, human oversight, explainability, logging, security, monitoring, complaint handling, change control and a safe off switch. Patient or clinical data must not be sent to a model until provider terms, locations, retention, training use and contractual safeguards are approved.

AI must not autonomously diagnose, classify, recommend treatment, alter a score, hide source evidence or communicate externally. A clinician approval step alone is not sufficient if users cannot meaningfully review the basis of an output.

## Incident and breach response

The OAIC quick guide describes four response steps: contain, assess, notify and review. Monitor has a technical containment runbook, but production requires an eligible-data-breach assessment owner, decision log, 30-day assessment control, regulator and individual notification templates, evidence preservation, supplier coordination, clinical-safety triage and post-incident corrective action.

## Primary sources

- [OAIC Guide to Health Privacy, version 2.0](https://www.oaic.gov.au/__data/assets/pdf_file/0020/251183/Guide-to-Health-Privacy-Collated-May-2025.pdf), May 2025.
- [OAIC Guide to undertaking privacy impact assessments](https://www.oaic.gov.au/privacy/privacy-guidance-for-organisations-and-government-agencies/privacy-impact-assessments/guide-to-undertaking-privacy-impact-assessments).
- [OAIC quick reference guide for responding to data breaches](https://www.oaic.gov.au/privacy/notifiable-data-breaches/quick-reference-guide-for-responding-to-data-breaches), updated 29 June 2026.
- [OAIC state and territory privacy legislation](https://www.oaic.gov.au/privacy/privacy-legislation/state-and-territory-privacy-legislation), updated 1 December 2025.
- [Australian Human Rights Commission National Principles for Child Safe Organisations](https://humanrights.gov.au/resource-hub/resources-for-organisations-businesses/child-safe-organisations).
- [NHMRC National Statement on Ethical Conduct in Human Research](https://www.nhmrc.gov.au/research-policy/ethics/national-statement-ethical-conduct-human-research), 2025 edition effective 23 June 2026.
- [Australian Government Guidance for AI Adoption](https://www.industry.gov.au/sites/default/files/2025-10/guidance-for-ai-adoption-foundations.pdf), October 2025.
