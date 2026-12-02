# MON-004 isolated deployment plan

Status: Prepared for approval. Do not execute without separate product-owner authorisation.

## Target architecture

Use the existing independent Monitor integration boundary only:

- Cloudflare Worker environment: `integration`, deployed as `threadline-monitor-integration`.
- Supabase: the retained isolated Monitor integration project, provided its project reference and Sydney region are positively confirmed before any connection.
- Application origin: the private `workers.dev` integration URL, not `monitor.threadline.com.au`.
- Data: dedicated synthetic QA fixtures only.
- Communications: `synthetic_only`, no external email or SMS.
- Navigator and SNAP-5 partner connections: disabled for MON-004 acceptance unless a specific read-only regression row requires an already-authorised isolated contract fixture.

The primary Worker, primary Supabase project, curated showcase records and historical freeze deployment are out of scope.

## Preconditions

1. Product owner approves this plan.
2. Local and remote `mon-004-r2-2` point to the approved closeout commit.
3. The exact baseline comparison from `3d6e151ed1684e85ecfff0127c04c0a52e7545dd` is reviewed.
4. Corrected coverage and all other local gates pass.
5. The target Supabase project reference, organisation and Sydney region are confirmed by two identifiers, with no reliance on display name alone.
6. The target Worker environment resolves to `threadline-monitor-integration` and not the primary Worker.
7. No real patient, reviewer or recipient data is present.
8. Existing cost and plan allowances are confirmed. Any new charge is a stop condition.

## Credentials and configuration

Retrieve secrets only from the approved secure local credential arrangement or provider secret store. Do not print, commit, upload or place them in reports.

Required target values and secrets are:

- `VITE_SUPABASE_URL` and `VITE_SUPABASE_PUBLISHABLE_KEY` for the isolated build.
- `SUPABASE_URL`, `SUPABASE_ANON_KEY` and `SUPABASE_SERVICE_ROLE_KEY` for the isolated Worker and authorised verification scripts.
- `DEMO_PASSWORD` and `DEMO_SESSION_SECRET` for the private gate.
- `VITE_THREAD_CHAPTERS`, initially absent or `false`.
- Existing non-secret integration environment values from `wrangler.jsonc`.

Do not copy primary production credentials into the integration environment. Leave SMTP2GO, SMS and direct dispatch credentials absent. Keep `COMMUNICATION_MODE=synthetic_only`.

## Backup and recovery checkpoint

Before migration:

1. Record the isolated Supabase project reference, region, database version and migration list without secret values.
2. Capture an encrypted logical database export and a storage-object manifest.
3. Export auth metadata only through an authorised administrative method and store it encrypted outside Git.
4. Record counts for patients, profiles, relationships, plans, reports, artifacts, audit events and communications.
5. Record checksums for approved report artifacts already present in the isolated project.
6. Restore the logical export into a disposable PostgreSQL instance and run schema, row-count and artifact-manifest assertions.
7. Record the backup checksum, restoration result and recovery owner.

If restoration cannot be verified, stop.

## Migration sequence

1. Confirm that the hosted migration history exactly matches the repository up to the pre-MON-004 migration.
2. Keep the application feature flag false.
3. Apply `20261130000100_mon004_measurement_plan_confirmation.sql`.
4. Verify function signature, owner, search path, revoked public and anon privileges, authenticated execute, lead-clinician enforcement, validation and audit action.
5. Apply `20261130000200_mon004_message_read_receipts.sql`.
6. Verify table RLS, select-only authenticated privilege, function privilege, patient access, role restriction, idempotent upsert, advisory lock and audit semantics.
7. Apply `20261130000300_mon004_goal_lifecycle.sql`.
8. Verify RLS, immutable trigger, restrict references, transition matrix, sequence uniqueness, row locking, writer guard and audit event.
9. Run the hosted pgTAP suites and cumulative database verification.
10. Run the three concurrency cases against dedicated QA records.
11. Do not execute the destructive rollback rehearsal against the hosted project.

Any failed statement or unexpected migration history is a stop condition. Do not edit an applied migration file.

## Application deployment sequence

1. Build with `VITE_THREAD_CHAPTERS=false` and isolated Supabase public configuration.
2. Run type checking, production build, security scan, dependency audit and corrected coverage.
3. Deploy only to Cloudflare environment `integration`.
4. Record the Worker version and source commit.
5. Verify private gate, no-index headers, health endpoint, authentication and existing flag-off journeys.
6. Confirm no change to primary Monitor URLs or Worker version.
7. Build the same source commit with `VITE_THREAD_CHAPTERS=true`.
8. Deploy only to the same isolated Worker after the flag-off gate passes.
9. Record the second Worker version and retain the flag-off version for traffic rollback.

## Synthetic fixture sequence

1. Use dedicated QA users and patients. Do not copy curated primary records.
2. Load the approved WREN, ESTUARY, Anika, Noah, Zoe, Eli, Ruby and Kai synthetic scenario fixtures into the isolated project only.
3. Mark fixture provenance, scenario identifier and reset key.
4. Provision two reviewer workspaces through the approved script, with paired family accounts.
5. Verify all fixture records are synthetic before browser acceptance begins.
6. Do not send account invitations or communications.

## Security controls

- Private gate remains mandatory.
- Supabase authentication and RLS remain mandatory behind the gate.
- Service-role credentials remain Worker or administrative-script only.
- Application bundles contain only publishable keys.
- Security headers and no-index controls must match the private demonstrator.
- Communications and external integrations remain disabled.
- Logs must not contain tokens, passwords, questionnaire links or patient-level content.
- Direct table writes remain denied where RPCs are the governed boundary.
- Reviewer practices and writable patients remain isolated.

## Verification

Execute `MON_004_HOSTED_VERIFICATION_PLAN.csv` in order. Capture result, timestamp, account role, fixture identifier and evidence location for every row. A row is Passed only when observed in the isolated hosted application or database. Local fixtures do not satisfy hosted acceptance.

Also run:

- All 24 representative scenarios according to `MON_004_SCENARIO_RECONCILIATION.csv`.
- The reviewer provisioning test plan.
- Cumulative application, database, security and dependency gates.
- Manual 320-pixel, 200-percent zoom, keyboard and available screen-reader checks.
- Approved report artifact byte comparisons.

## Operational rollback

Application rollback uses the retained flag-off Worker version. Database rollback follows `MON_004_MIGRATION_ROLLBACK_PLAN.md` and is forward-only after any hosted write. Do not drop goal lifecycle events or audit history.

If a severe migration defect is found before any MON-004 write, traffic remains on the flag-off Worker while a restored disposable copy is investigated. If environment restoration is required, restore to another isolated project and verify it before traffic change.

## Expected costs

Expected incremental recurring cost is USD 0 if the retained isolated Supabase project and current Cloudflare account allowances are reused. No estimate is treated as authority to purchase. Stop before any resource creation, plan upgrade, paid backup, paid monitoring or other charge.

## Completion record

The deployment record must contain source commit, Worker versions, Supabase project reference masked to a non-secret identifier, region, migration list, backup checksum, verification results, known limitations and rollback version. It must state that the environment is synthetic, private, isolated and not clinically approved.
