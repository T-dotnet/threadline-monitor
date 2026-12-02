# MON-009 Operational Readiness Update

Date: 1 December 2026

Boundary: no deployment, external communication, destructive change or cost

## Uptime monitoring

The existing no-cost UptimeRobot configuration and dependency-aware Monitor health endpoint remain the authoritative MON-008 baseline. Monitor ID `804844957` is recorded in the operational evidence. The health endpoint checks application configuration, database reachability and synthetic-only mode rather than relying on a static gateway response.

A safe alert and recovery test is prepared but was not executed while Dan and Ken are reviewing the MON-004 candidate. The proposed controlled test is:

1. confirm `support@threadline.com.au` is the only approved alert contact;
2. notify the evaluation owner of a short test window;
3. use a temporary no-cost monitor targeting a controlled failing synthetic endpoint to prove alert and recovery routing without affecting Monitor;
4. restore the endpoint, confirm recovery notice and record timestamps;
5. delete the temporary monitor; and
6. retain the primary Monitor health monitor unchanged.

This proves alert routing and recovery without intentionally making the application unhealthy. A true primary dependency-failure exercise should occur only in an isolated disposable environment after evaluation sessions finish.

## SMS readiness

The current provider request is SMTP2GO support request `#422004`. It supersedes `#421696` as the active Australian Sender ID registration reference. `THREADLINE` remains pending. The Letter of Authorisation and Australian Sender ID Registration Form have been prepared and signed.

No SMS was sent during MON-009. The existing controls remain:

- restricted verified recipients;
- participant consent;
- five SMS messages per Sydney day;
- content minimisation;
- delivery history and audit;
- no arbitrary recipient entry;
- shared sending-number pool;
- no dedicated number;
- no auto-recharge; and
- no claim of verified delivery until an authorised recipient confirms receipt.

After approval, the technical test remains one message to the already authorised number, followed by provider acceptance, application audit, handset receipt confirmation and immediate review of suppression and rate-limit controls.

## Recovery objectives

The approved synthetic evaluation objectives remain:

- RPO: 24 hours.
- RTO: one business day.

These targets do not apply to real-patient operation. The MON-008 local logical restore evidence remains authoritative and is not duplicated here.

## Outstanding owner decisions

| Decision | Proposed owner | Timing |
|---|---|---|
| Confirm Oliver as support and incident owner with a one-business-day response target | Product owner | Before external expert access |
| Nominate a deputy for periods when the primary owner is unavailable | Product owner | Before external expert access |
| Approve the safe UptimeRobot routing test window | Product owner | After Dan and Ken finish reviewing |
| Confirm the clinical safety owner and escalation contact | Product owner and clinical lead | Before clinical expert evaluation |
| Confirm evaluation governance, participant consent and feedback route | Product owner | Before invitations |
| Authorise one restricted SMS delivery test after Sender ID approval | Product owner | After provider approval |

## Reused assurance evidence

MON-009 relies on the existing MON-008 privacy, data residency, security, clinical safety, regulatory, accessibility, incident and support evidence packs. It does not recreate or supersede them. New instrument-specific evidence is limited to the MON-009 instrument and clinical-decision records.
