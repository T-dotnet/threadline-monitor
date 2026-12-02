# MON-009 Deferral Recommendation

Date: 1 December 2026

## Recommendation

Formally defer the following four capabilities until after private expert evaluation. This is a sequencing recommendation, not a reduction in Threadline's interoperability strategy.

| Capability | Current position | Reason to defer | Re-entry gate |
|---|---|---|---|
| Live HealthLink | Monitor has a provider-independent synthetic secure-messaging experience, report payload generation, acknowledgement simulation, retries, duplicate controls and audit. No external transmission is enabled. | Live directory access, specifications, commercial terms, UAT and compliance testing require HealthLink engagement and approved expenditure. | Phase 9.2 owner authority, current specifications, updated price, permitted scope, UAT connection and formal compliance approval. |
| SmartForms | Strategic opportunity only. No supported production interface or approved partner scope is implemented. | Building against assumed interfaces would create rework and weaken standalone simplicity. | Partner agreement, authoritative technical specification, privacy and security review, and a bounded product use case. |
| Enterprise SSO | Standard Monitor authentication and role isolation are implemented. Enterprise federation is not. | No expert-evaluation need or confirmed customer identity provider justifies added complexity. | Confirmed customer requirement, identity-provider metadata, account-linking rules, support model and security review. |
| External terminology mapping | Monitor preserves its own versioned data contracts and source terminology. External clinical terminology mapping is not complete. | Mapping requires a named standard, licensing, governance, version management and clinical validation. | Named interoperability use case, standards and licensing decision, mapping owner, validation set and change-control process. |

## Canonical status treatment

MON-009 does not change the canonical benchmark. The four requirements retain their existing classifications until the product owner formally accepts this recommendation and the canonical register is updated under its status rules. Requirements must not be marked Verified or Deferred solely because this paper recommends a sequence.

## Capabilities retained before evaluation

- standalone Monitor operation;
- versioned Evidence Package contracts;
- actual isolated SNAP-5 and Navigator integration evidence within approved boundaries;
- synthetic HealthLink message generation and clinician workflow;
- structured exports and governed reports; and
- existing authentication, role and audit controls.
