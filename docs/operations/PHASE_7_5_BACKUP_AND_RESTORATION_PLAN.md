# Phase 7.5 backup and restoration assessment

Date: 26 November 2026

## Current capability

Monitor uses a dedicated Supabase project in Sydney and an independently deployed Cloudflare Worker. Supabase documents automatic daily database backups for Pro, Team and Enterprise projects, with seven days retained on Pro. Database backups do not include Storage object contents. Point-in-time recovery is a separately charged add-on and is not enabled or authorised for Monitor. The application currently has no clinical file-upload workflow, but future Storage use still needs a separate object backup design.

Cloudflare deployment source and configuration are reproducible from Git, the pinned lockfile and Worker configuration. Secrets are not stored in Git and must be recovered from the approved secrets inventory. Worker observability is intentionally disabled for the synthetic demonstrator, so Cloudflare logs are not a backup or audit store.

Authoritative references:

- [Supabase database backups](https://supabase.com/docs/guides/platform/backups)
- [Supabase regions and data location](https://supabase.com/docs/guides/platform/regions)
- [Supabase residency and transfers](https://supabase.com/legal/privacy-resources/data-residency-and-transfers-faq)
- [Cloudflare Workers Logs](https://developers.cloudflare.com/workers/observability/logs/workers-logs/)

## Proposed objectives

For the synthetic expert-review stage, propose RPO 24 hours and RTO one business day. These are engineering proposals, not approved clinical-service commitments. A limited clinical pilot requires a documented impact assessment and owner approval before accepting these values. PITR must not be enabled without explicit approval because its current documented price introduces material recurring cost.

## Safe isolated restoration exercise

The exercise was prepared but not executed. Supabase restore-to-new-project provisions a separate project and therefore incurs compute cost. Restoring over the active demonstrator is prohibited.

Owner-approved procedure:

1. Confirm the selected backup timestamp, seven-day availability and that all source records are synthetic.
2. Approve the temporary new-project cost and create the restored project in Sydney with independent credentials.
3. Keep email, SMS, HealthLink and partner delivery disabled. Do not attach the public or private demonstrator domain.
4. Apply no migration until the restored schema version has been recorded.
5. Use isolated synthetic accounts and run schema inventory, migration history, RLS enumeration, audit continuity, immutable report checks, export checksum validation and one representative read and write.
6. Confirm Auth dependencies separately because database backup behaviour and authentication recovery must be validated in the actual project plan.
7. Record achieved RPO, provisioning time, validation time, defects and evidence hashes.
8. Destroy the isolated project after the evidence retention period, with product owner confirmation. Never delete or restore the active Monitor project.

## Limitations and dependencies

- The dashboard backup inventory and current project plan must be confirmed by an authorised account owner before relying on the documented supplier capability.
- Storage objects require a separate backup and restore process.
- Secrets, DNS, external providers and local downloaded reports are not recovered by a database restore.
- Sydney placement covers primary database, Auth and Storage origin, but support, telemetry, account data and edge processing may involve other locations.
- Named incident, recovery, privacy and supplier owners remain unassigned.
