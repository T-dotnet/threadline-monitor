# Goal D service operations

Status: local technical foundation

Date: 27 November 2026

## Operating model

Monitor remains independently operable by an approved clinician. Practice membership is optional. Organisation administration does not create patient access, and patient authority continues to require an explicit care relationship.

The restricted Operations view provides:

- organisation membership and offboarding status;
- thirty-day privacy-safe workflow aggregates;
- safe application, database, communications and integration health status;
- application-session and incident detail;
- scoped support history;
- processing-location and retention configuration;
- local recovery evidence; and
- non-billing entitlement status.

## Monitoring boundaries

Operational events may contain a controlled event key, outcome, duration and non-identifying dimensions. Patient identifiers, names, clinical text, questionnaire responses, medication details and report content are prohibited. Metrics do not measure clinical effectiveness.

The Worker health route reports configuration presence and safe state only. It does not return secret values. No external telemetry, monitoring vendor or alerting service is configured.

## Support and escalation

Support requests are limited to a category, urgency, brief subject and non-clinical description. Monitor is not an emergency service and requests are not continuously monitored. Privacy and information-sharing categories receive priority classification, but named owners and service targets remain unresolved.

Operational owners must be appointed before production use for service support, privacy, security incidents, clinical safety, evidence review and continuity. The current interface records an assigned owner only when an administrator explicitly supplies one.

## Reliability and retry

Existing communication and synthetic integration queues retain idempotency, controlled retry and failure status. Goal D adds incident and health foundations without changing delivery locks. External communications and live integration remain disabled.

## Provider-dependent completion

Production completion requires:

- safe hosted monitoring and alert routing;
- provider account and database connectivity checks;
- queue-depth and scheduled-job alerts;
- incident notification ownership and service targets;
- hosted backup policy, restoration authority and recovery objectives;
- verified identity-provider configuration; and
- an isolated deployed environment for end-to-end testing.

None of these provider-dependent controls is claimed by the local Goal D evidence.
