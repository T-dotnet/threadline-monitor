# Goal D recovery runbook

Status: locally verified engineering procedure

Date: 27 November 2026

This runbook verifies that an independently created Monitor backup can be restored into an isolated database. It must never target the frozen demonstrator or a production environment.

## Preconditions

- Use PostgreSQL 16 tooling compatible with the hosted major version.
- Create dedicated source and restore databases with no connection to deployed services.
- Use synthetic fixture data only.
- Confirm the target database names and data directory before any drop or replacement action.
- Keep backup files in ignored local storage and exclude credentials from evidence.

## Procedure

1. Apply all repository migrations to a clean source database in filename order.
2. Run all cumulative pgTAP suites against that source database.
3. Load `scripts/test-support/goal-d-recovery-fixture.sql`.
4. Create a custom-format backup with `pg_dump`.
5. Calculate the backup SHA-256 checksum.
6. Restore into a separately created empty database with `pg_restore`.
7. Run `scripts/verify-backup-restore.ps1` against the source and restored databases.
8. Compare migration count, table count, RLS table count, policy count, audit records, report artifacts and protected row counts.
9. Validate foreign keys and the structural locks for automatic deletion and payment collection.
10. Record evidence without storing connection strings or secrets.

## Verified result

The 27 November 2026 isolated exercise restored SHA-256 `8c1c6378a669e7990bb276347014850272949de0446c062e667a9113815b694e`. The restored database contained 44 migrations, 100 tables, 100 RLS-enabled tables, 99 policies, two audit records and one approved report artifact. All 15 restoration assertions passed and protected row counts matched the source.

Machine-readable evidence is retained at `output/goal-d/backup-restoration.json`.

## Failure and escalation

- Stop if migration history differs, foreign keys fail validation, protected row counts differ or artifact checks fail.
- Preserve the source, backup checksum and failed restore for investigation.
- Do not overwrite another environment to retry.
- Production recovery objectives, provider snapshots, encryption assurance, geographic recovery and restoration authority remain subject to provider and owner approval.

This procedure establishes local restoration integrity only. It does not establish a production recovery-time objective, recovery-point objective or hosting-provider guarantee.
