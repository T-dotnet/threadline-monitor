# Continuity and incident runbook

Status: documented foundation for the private synthetic demonstrator. No production tabletop or restoration exercise has been completed.

## Service boundaries

Monitor uses an independent Sydney Supabase project for database and authentication, an independent Cloudflare Worker for the web application and restricted provider adapters, and independent secrets. The Workers.dev private deployment remains the verified route. The custom domain is not operational.

## Triage

1. Confirm whether the issue affects the outer gate, Worker, Supabase authentication, database, report generation, communications, or a synthetic integration adapter.
2. Stop affected external or restricted delivery by removing its enable flag. Do not disable audit recording.
3. Preserve timestamps, request identifiers, deployment version, database migration state and relevant provider status. Do not copy secrets into incident records.
4. Verify patient access and sharing boundaries before restoring writes.
5. Record the incident, decision owner, containment, recovery evidence and follow-up action.

## Expected degradation

- If synthetic HealthLink transport is unavailable, clinical records and approved reports remain usable. Messages remain queued or failed with controlled retry state.
- If SMTP2GO is unavailable, communication attempts retain failure history and can be retried after limits and suppression rules are checked.
- If report PDF generation fails, approved source snapshots and report versions remain intact.
- If a partner import is unavailable, Monitor remains standalone and no unsupported fallback API is used.
- If the Worker is unavailable, no browser write can proceed. Supabase remains protected by authentication and RLS.

## Recovery checks

After recovery, verify authentication, role status, patient-scoped access, one representative write, one report read, one communication suppression rule, audit creation, and cross-session persistence. Reconcile queued or failed operations by idempotency key. Never replay a message or import without checking the existing immutable source record.

## Backup and restoration

The Supabase plan provides platform backup capabilities, but a Monitor-specific restore exercise has not been completed. Before production release, document backup retention, recovery point and recovery time objectives, perform a restore into an isolated non-production project, verify checksums and RLS, and record owner approval. No production restoration claim is made in Phase 7.2.

## Tabletop scenarios

Exercise at least: authentication outage, database write failure, incorrect role assignment, accidental relationship revocation, report delivery failure, duplicate import, provider quota exhaustion, synthetic acknowledgement failure and suspected credential exposure. Credential rotation must use the independent Monitor secret stores and must not affect SNAP-5 or Navigator.

## Ownership gaps

Incident commander, privacy lead, clinical safety lead, security contact, after-hours support, notification thresholds, status communication channel, retention period and supplier escalation contacts require owner approval before production operation.

## Phase 7.3 governance escalation

Every suspected incident must be screened across four independent tracks: service continuity, information security and privacy, clinical safety, and child safeguarding. A technical recovery does not close the other tracks. The privacy track must preserve the contain, assess, notify and review sequence described by the OAIC. The clinical and safeguarding tracks require qualified human owners and cannot be resolved by engineering alone.

Before production, record named primary and deputy owners, contact routes, response hours, severity thresholds, regulator and affected-person notification authority, supplier escalation paths and an exercised scenario. Until those controls exist, the application remains synthetic-only with production delivery disabled.
