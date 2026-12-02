# Goal D security assurance

Status: local engineering assurance, not certification

Date: 27 November 2026

## Controls implemented

- RLS and scoped policies cover all 11 Goal D tables.
- Organisation roles do not expand patient access.
- Session registration binds to the authenticated JWT session identifier and revoked sessions fail the application access predicate.
- Identity-provider metadata requires HTTPS and PKCE and does not accept provider secrets.
- Operational analytics reject patient and clinical keys.
- Administrative changes create audit events without clinical payloads.
- Automatic deletion and payment collection are constrained false.
- Worker health output contains safe configuration booleans only.
- Communication previews render text without unsafe HTML insertion.
- Existing communication and integration idempotency and delivery locks remain unchanged.

## Automated gate

`pnpm security:check` inspects source for unsafe HTML insertion, dynamic execution, wildcard CORS and client-side service credentials. It also checks Worker security headers, RLS enablement for Goal D tables and the structural deletion and payment locks.

The cumulative database suite verifies anonymous denial, role scope, membership neutrality, session revocation, audit creation, support scope, correction scope and governance locks. Dependency audit results are recorded in the Goal D test report.

## Assurance limits

This work is repository review and behavioural testing. It is not:

- an independent penetration test;
- a vulnerability scan of deployed infrastructure;
- a formal threat-model review;
- an identity-provider compatibility assessment;
- an encryption-at-rest certification;
- an ACSC Essential Eight maturity assessment;
- an ISO certification; or
- production approval.

Provider encryption, privileged access, MFA, secrets rotation, hosted logging, alerting, backup controls and subprocessor assurance require separate verification before real data or commercial release.
