# Phase 7.4 operations reconciliation

Status: working operational foundation, 26 November 2026

## Source and boundary

The Operations Pack v1.0 was reviewed as a proposal, not as an instruction to appoint people or commence production operations. The source remains outside Git and is registered by SHA-256 `9FE5FBD21DDDDD97CD2D616875A31E9140226D68C5F74CFD928340F162762297`.

## Stage model

| Stage | Current authority | Data | External delivery | Clinical use |
| --- | --- | --- | --- | --- |
| Private expert review | Authorised | Synthetic only | Restricted and specifically authorised tests only | Prohibited |
| Usability evaluation | Not yet authorised | Requires approved protocol | Requires approved recipients and controls | Not established |
| Research study | Not authorised | Requires ethics, consent, governance and agreement | Protocol-specific | Research use only as approved |
| Clinical pilot | Not authorised | Requires privacy, clinical safety, licensing and regulatory release gates | Production providers only after approval | Limited to approved intended purpose |
| Commercial release | Not authorised | Production governance required | Production contracts and monitoring required | Subject to final intended purpose and regulatory position |

## Responsibility matrix

Accountable owners remain unassigned for clinical safety, evidence review, privacy, security, incident response, support, accessibility, instrument licensing and regulatory affairs. Suggested role names in the pack are not appointments. The decision register retains these as launch blockers.

## Clinician onboarding

Administrative account approval and professional registration verification are now separate data records and separate actions. The administration interface may record that an Ahpra public-register check is pending. It does not claim that a check occurred. A future production process must define:

1. who performs the check;
2. the authoritative source and fields compared;
3. discrepancy handling;
4. recheck interval and expiry;
5. evidence minimisation;
6. suspension and appeal handling.

The current demonstration access decision remains an administrative permission only.

## Support and escalation

The existing onboarding and continuity runbooks remain the operational baseline. Phase 7.4 adds legal and privacy categories for access or correction requests, consent questions, privacy complaints, suspected data breaches, instrument-rights questions and professional verification discrepancies. Emergency or urgent clinical concerns remain outside the service. Users are directed to appropriate health or emergency services.

## Data breach response

The response process must support containment, evidence preservation, scope assessment, legal review and notification. Under the Notifiable Data Breaches scheme, an eligible breach requires notification to the OAIC and affected individuals. OAIC guidance expects a suspected eligible breach assessment to be completed expeditiously and, where reasonable, within 30 calendar days.

## Exit and offboarding

Account closure is a reviewed request, not immediate deletion. The design preserves audit, clinical provenance, report versions and legal retention needs while allowing relationship revocation and access termination. Production retention periods, deletion criteria, export obligations, practice transitions and support service levels remain owner and legal decisions.

## Phase 7.5D engineering controls

The following controls were re-verified on 27 November 2026:

- suspended and rejected accounts cannot mutate their own profile to recover access;
- direct family-to-patient linking is disabled and legitimate access records the source invitation;
- family invitation acceptance requires verified identity, current policy acceptance and the subject's applicable consent;
- administrators cannot record consent for another user and do not gain patient access through their role;
- structured export requires a current requester-specific grant;
- direct client DML is removed from public tables and anonymous execution is limited to the four scoped collection functions;
- teacher links require current notice acknowledgement and fail closed after revocation or expiry;
- approved report PDFs are immutable artifacts bound to approval, hash and renderer version.

These are engineering controls for the private synthetic demonstrator. Penetration testing, isolated backup restoration, accountable owner appointment, accessibility evaluation and production incident exercises remain release gates.

## Sources

- [Privacy Act 1988](https://www.legislation.gov.au/C2004A03712/latest/text)
- [OAIC Notifiable Data Breaches scheme](https://www.oaic.gov.au/privacy/notifiable-data-breaches)
- [Ahpra Registers of practitioners](https://www.ahpra.gov.au/registration/registers-of-practitioners.aspx)
- [Australian Consumer Law](https://www.legislation.gov.au/C2004A00109/latest/text)
- [Spam Act 2003](https://www.legislation.gov.au/C2004A01214/latest/text)
- [National Statement on Ethical Conduct in Human Research 2025](https://www.nhmrc.gov.au/about-us/publications/national-statement-ethical-conduct-human-research-2025)
