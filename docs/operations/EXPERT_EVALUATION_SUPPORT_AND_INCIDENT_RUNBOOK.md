# Expert Evaluation Support and Incident Runbook

Date: 29 November 2026

Status: ready for private expert evaluation, subject to the owner confirmations listed below

## Scope

This runbook applies only to the private, synthetic-data expert evaluation of Threadline Monitor at `https://monitor.threadline.com.au`.

The environment is not approved for real patient care, commercial release, clinical outcome claims or unrestricted public access.

## Proposed operating decisions

The following product-owner decisions are recorded as proposed and remain subject to confirmation:

- Oliver is the support and incident owner for private expert evaluation.
- The response target is one business day.
- The Expert Evaluation Pack is the reviewer training material for this phase.
- No clinical outcome or effectiveness claim is permitted before formal evaluation.
- Reviewers return feedback to `support@threadline.com.au` or through direct conversation.
- HealthLink, SmartForms, SSO and clinical terminology mapping remain deferred until after expert evaluation.

## Support intake

1. Receive reports through `support@threadline.com.au` or direct conversation.
2. Record the reporter, time, environment, role, affected synthetic patient, observed result and reproduction steps.
3. Do not request passwords, gate credentials, access tokens or clinical information by email.
4. Confirm receipt within one business day under the proposed service target.
5. Keep all investigation inside approved private services and dedicated QA records.

## Severity and response

| Level | Examples | Immediate response |
|---|---|---|
| Critical | Private gate bypass, role isolation failure, secret exposure, real patient data, or uncontrolled external communication | Stop evaluation access where safely possible, preserve evidence, notify the product owner immediately and do not alter affected records except to contain the incident. |
| High | Reviewer can change another reviewer workspace, curated record is writable, report artifact mismatch, or authentication failure affecting all reviewers | Suspend the affected workflow, preserve logs and notify the product owner the same day. |
| Medium | A material workflow fails for one reviewer or a presentation defect could mislead an evaluator | Record, reproduce with a dedicated QA patient and schedule a bounded correction. |
| Low | Cosmetic issue with no effect on meaning, security or task completion | Record for triage without interrupting evaluation. |

## Health and availability

- The primary health probe is `https://monitor.threadline.com.au/api/health`.
- A healthy response is HTTP 200 with runtime configuration, database reachability and `synthetic-only` mode all confirmed.
- The probe returns no patient, account or secret information.
- A no-cost UptimeRobot monitor has been requested for five-minute checks and alerts to `support@threadline.com.au`.
- Activation requires a confirmation action in the monitored support inbox. Until that action is completed, external uptime monitoring is not represented as active.

## Communications

- Email and SMS remain restricted to verified recipients, recorded consent and application limits.
- The initial limits remain 25 emails and 5 single-unit SMS attempts per Australia/Sydney day.
- SMS Sender ID `THREADLINE` is pending under SMTP2GO ticket `421696`.
- No SMS is described as delivered until an authorised recipient confirms receipt.
- Auto-recharge and dedicated-number purchase remain disabled.

## Incident evidence

Preserve the following where available:

- UTC and Australia/Sydney timestamps;
- application URL, source commit and Worker version;
- affected role and synthetic patient reference;
- audit event identifiers and masked delivery identifiers;
- browser and device information;
- relevant screenshot without credentials;
- exact reproduction steps using a dedicated QA record.

Do not include passwords, API keys, tokens, real patient data or restricted instrument wording in the incident record.

## Recovery boundaries

- Do not change curated showcase patients to reproduce a defect.
- Do not run legacy live scripts against Priya or other curated patients.
- Use isolated synthetic environments or dedicated QA patients for behavioural and boundary testing.
- Reviewer workspaces may be reset only through the governed reset procedure in `EXPERT_REVIEWER_PROVISIONING_RUNBOOK.md`.
- Preserve the original demonstrator freeze tag and the accepted v1.3 evaluation tag.

## Closure

An incident is closed only when the correction or operational action is verified, affected checks are rerun, evidence is recorded and the product owner is informed of any remaining limitation.
