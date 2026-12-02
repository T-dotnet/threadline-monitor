# Preliminary clinical safety case and hazard log

Date: 26 November 2026

Status: engineering hazard assessment for expert review. It is not an ISO 14971 claim, clinical sign-off or evidence of safe clinical use.

## Safety boundary

Monitor is a private synthetic demonstrator. It is not continuously monitored, not suitable for emergencies, not clinically approved and not authorised for real patient care. Current controls include source and informant separation, immutable provenance, explicit missingness, clinician-confirmed baselines, deterministic reporting, role and relationship-based access, synthetic-only delivery and visible simulation states.

## Risk method

Severity is rated Low, Moderate, Major or Critical. Likelihood is rated Unlikely, Possible or Likely. Residual ratings are provisional because no accountable clinical safety owner or representative clinical usability study exists. “Blocked” means real-patient release is prohibited until the stated control is independently accepted.

| ID | Hazard and foreseeable cause | Potential harm | Existing control | Residual state and required action |
|---|---|---|---|---|
| H-01 | Demonstrator or administrative clinician approval mistaken for clinical approval or professional verification | Inappropriate reliance and care decisions | Synthetic badge, sign-in warning, approval wording and private gate | Major, Possible, Blocked. Verify identity and registration, approve labelling and train users. |
| H-02 | Record, import or report linked to the wrong child | Another child’s information used or disclosed | Exact matching preview, relationship RLS, immutable source snapshot and audit | Critical, Unlikely, Blocked. Clinical usability test, reconciliation workflow and incident response. |
| H-03 | Parent, teacher, child or clinician contributions combined or attributed incorrectly | Misleading clinical interpretation | Informants remain distinct and source attribution is persistent | Major, Unlikely. Instrument-specific clinical review and report verification. |
| H-04 | Missing responses treated as zero or complete | Understatement of symptoms or impairment | Explicit missing states, validation and scoring exclusion | Major, Unlikely. Independent instrument verification and regression fixtures. |
| H-05 | Incompatible instrument identities, versions or scoring methods combined | Invalid trend or score comparison | Versioned definitions, scoring provenance and compatibility rules | Major, Unlikely. Clinical and psychometric approval for each released definition. |
| H-06 | Historical evidence presented as current or as a treatment baseline | Misjudged current state or response | Separate historical reference and clinician-confirmed treatment baseline | Major, Unlikely. Usability validation and training. |
| H-07 | Descriptive change interpreted as proven treatment effect | False benefit or harm attribution | Reports state descriptive change and avoid causal claims | Major, Possible. Clinical review of wording and claims monitoring. |
| H-08 | Definition, score, norm or calculation defect | Incorrect derived value affects review | Code-controlled definitions, checksums, original responses and testable engines | Critical, Possible, Blocked. Independent psychometric validation and release sign-off. |
| H-09 | Unlicensed or clinically unapproved instrument becomes available | Rights breach and unsafe use | Separate licensing, technical, clinical and availability states | Major, Unlikely, Blocked. Rights evidence and clinical approval per version. |
| H-10 | Urgent concern or safeguarding disclosure is assumed to be monitored | Delayed response to risk or harm | Non-urgent wording in family experience and communications | Critical, Possible, Blocked. Approved safeguarding process, owner, support hours and escalation wording across relevant journeys. |
| H-11 | Family report exposes teacher, child or clinician-confidential material | Privacy, trust or safety harm | Separate audience report and explicit approval | Major, Possible, Blocked. Information-sharing rules, consent model and report content review. |
| H-12 | Practice membership grants unintended patient access | Confidentiality breach | Practice membership excluded from patient-access predicate | Critical, Unlikely. Retain negative RLS tests and periodic access review. |
| H-13 | Report amendment, revocation or version is misunderstood | Superseded information used | Immutable versions, amendment lineage, status and audit | Major, Unlikely. Recipient workflow and live transport validation before release. |
| H-14 | Synthetic secure-message acceptance is mistaken for human review | Clinical action assumed but not taken | Simulation label and explicit acceptance semantics | Critical, Unlikely. Keep live transport disabled until Phase 9.2 compliance and workflow testing. |
| H-15 | Reminder sent to the wrong or unconsented recipient or contains sensitive content | Privacy breach and distress | Minimum content, preferences, allowlist, quotas, suppression and production disablement | Major, Unlikely. Legal review, verified contact workflow and authorised delivery tests. |
| H-16 | Invite, account or relationship is compromised | Unauthorised access | Email-bound expiring invites, authentication, revocation, RLS and audit | Critical, Possible, Blocked. MFA strategy, security assessment and support response. |
| H-17 | Outage or failed save causes stale or lost information | Review proceeds on incomplete evidence | Autosave, persistent state, idempotency and source snapshots | Major, Possible. Set recovery objectives, restore test and clear degraded-state communication. |
| H-18 | Physical observations or reference curves are overinterpreted | Inappropriate clinical action | Descriptive presentation without thresholds or recommendations | Major, Possible, Blocked. Clinical approval of reference, population and wording. |
| H-19 | Family independent monitoring is mistaken for clinician-directed care | False reassurance or delayed care | Relationship status and non-urgent service boundary | Major, Possible. Usability test and approved safety-net language. |
| H-20 | A future AI summary invents, omits or biases information | Unsafe review or inequitable care | AI disabled, deterministic source-linked summaries only | Critical, Possible, Blocked. Separate AI case, validation, human oversight and approval before any model use. |
| H-21 | Export or report is downloaded or shared without proper authority | Persistent disclosure outside Monitor | Patient-scoped export, checksum, audit and audience controls | Major, Possible. Privacy review, device guidance and recipient confirmation. |
| H-22 | Clinician relies on outdated measurement plan or review schedule | Missed or inappropriate follow-up | Versioned plans, effective dates, status and persistent history | Major, Possible. Clinical protocol approval and overdue-state usability review. |

## Safety requirements retained in code and release gates

1. Missing responses are never converted to zero.
2. Original responses, dates, source and informant remain traceable.
3. Historical and current measurements remain distinguishable.
4. Incompatible instruments and versions are not silently combined.
5. Derived values retain calculation provenance.
6. Reported change is descriptive, not proof of treatment effect.
7. Administrative approval does not verify professional registration.
8. Practice membership does not establish patient authority.
9. External delivery and AI remain disabled until separately approved.
10. Synthetic transport outcomes never claim live delivery or human review.

## Required safety governance

Before real patient use, appoint an accountable clinical safety owner and a deputy, review every hazard with clinical and user representatives, define acceptability criteria, link mitigations to tests, establish complaint and incident escalation, approve safety-net wording, and sign a release safety case. Critical residual risk cannot be accepted by engineering alone.
