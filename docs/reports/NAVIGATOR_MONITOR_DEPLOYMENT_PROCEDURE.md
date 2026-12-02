# Navigator to Monitor deployment procedure

Date: 29 November 2026

Status: isolated preview deployed and accepted; primary connection not authorised

## Accepted isolated deployment

| Component | Identifier |
| --- | --- |
| Private Navigator preview | `https://threadline-navigator-integration.vercel.app` |
| Vercel project | `threadline-navigator-integration` |
| Vercel deployment | `dpl_HxEaTf48bYvfFDELTBim4QnEbjfF` |
| Navigator commit | `2c4f6eb1c33814be48836dac9cc0884c04de74bd` |
| Isolated Monitor Worker | `841798b5-daa1-4608-920d-14c81f08660e` |
| Navigator Supabase | `rromromyivkwyioslbfp`, Sydney Micro |
| Monitor Supabase | `qsocjtbeeoosufpxgqfk`, Sydney Micro |

The preview uses Vercel Authentication, a restricted automation bypass stored outside Git, isolated credentials and a stable Ed25519 signing key stored with Windows DPAPI. It targets only the isolated Monitor Worker. The primary Monitor application remains disconnected.

The security, PDF bundling and reviewer-access proposal is recorded in `NAVIGATOR_SECURITY_PDF_AND_REVIEWER_ACCESS_PROPOSAL.md`.

## Verification corrections

The previous procedure incorrectly assumed that only migrations 026, 027 and 028 would need to be considered for the primary Monitor project. Remote Monitor `main` is currently `d426b666e23abd9ce53978750cf3d150ca5d7e67`, while the accepted integration branch is `9e5ec4b27eff7f7c6b3a5cfc83eb44daacf0f109`. There are 29 migration files after the common commit, from `20261127001700_goal_d3_thread.sql` through `20261128002800_navigator_patient_binding_guard.sql`.

Hosted evidence indicates that the primary database has received later migrations through 025 during approved deployments, even though those commits have not been consolidated into remote `main`. The deployment process must therefore compare the primary hosted migration ledger with the branch and apply every missing migration in timestamp order. It must not blindly apply only 026 to 028, and it must not replay migrations already recorded remotely.

The current primary Monitor Worker deployment is version `70f3c792-162e-4201-ab9d-0352292a6265`, created by the approved partner-secret rotation on 28 November 2026. Record it again immediately before any future deployment because it is the present rollback point, not a permanent identifier.

## Preconditions

1. Jesse reviews and approves Navigator draft pull request 659.
2. Jesse reviews any required protected build-configuration correction for reliable cold Vercel PDF generation.
3. The product owner separately authorises connection to the primary Monitor environment.
4. The approved Monitor branch is consolidated through the normal reviewed repository process. Do not deploy an unmerged branch as an undocumented primary source state.
5. Both draft branches remain current and all required checks pass.
6. A read-only comparison confirms the exact primary database migration ledger against all 29 post-main migrations.
7. A current database backup and the previous Worker deployment identifiers are recorded.
8. New production integration credentials are generated. The temporary isolated credentials must not be reused.
9. The Navigator and Monitor feature flags remain disabled until post-deployment smoke checks pass.

## Proposed sequence

1. Preserve the accepted isolated Vercel preview and its final six-group acceptance evidence.
2. Resolve the protected cold-render bundling limitation after Jesse approval and repeat a new-release PDF check in the isolated preview.
3. In a disposable, explicitly targeted deployment workspace, compare the primary project `qpgapsftokybjthwlmrb` migration ledger with the accepted branch. Do not relink or reuse the isolated project workspace by accident.
4. Apply every missing migration from `20261127001700` through `20261128002800` in timestamp order. If the documented expectation is correct, only 026, 027 and 028 will be pending. Stop if the remote ledger differs unexpectedly.
5. Verify migration state, RLS, storage policies, cross-patient binding and the transfer reconciliation query before deploying Worker code.
6. Add new direction-specific HMAC credentials and permitted origin configuration to each application without exposing values in logs or Git.
7. Deploy the Monitor Worker with `VITE_NAVIGATOR_IMPORT_ENABLED` and `NAVIGATOR_IMPORT_ENABLED` disabled.
8. Deploy the approved Navigator integration files with `MONITOR_EVIDENCE_EXPORT_ENABLED` disabled by default.
9. Confirm the primary private gate, no-index headers, application authentication, reports, communications and existing SNAP-5 pathway before enabling either direction.
10. Enable the feature for one dedicated synthetic QA family and patient only.
11. Repeat family authorisation, structured preview, original PDF byte comparison, duplicate prevention, revocation, concurrent request, historical instrument permission and cross-patient isolation checks.
12. Confirm that a Navigator outage or disabled flag leaves Monitor fully functional.
13. Expand the feature only after the product owner accepts the primary hosted evidence.

## Rollback

1. Disable both feature flags immediately.
2. Roll each application back to its recorded pre-deployment version.
3. Revoke the new integration credentials.
4. Do not reverse migrations by default. If no transfer has been accepted, use the supplied down scripts for 028, 027 and 026 only after an explicit rollback approval and a dependency review. If a transfer has been accepted, retain audit and immutable source records with the feature disabled.
5. Re-run private-gate, authentication, role-isolation and report checks.

## Preservation requirements

- Do not merge Navigator changes without Jesse's approval.
- Do not expose a public Navigator preview.
- Do not use curated Monitor patients for write acceptance.
- Do not use an Evidence Report share link as transfer authority.
- Do not release historical instrument content without an export permission.
- Keep the original PDF byte-identical and protect it with the same patient and authority boundary as the structured package.
- Keep the primary Monitor application fully functional if the integration is disabled or unavailable.
- Do not reuse the isolated HMAC secret, Vercel automation bypass or isolated Supabase credentials in the primary connection.
- Do not expose the Vercel automation bypass to expert reviewers. Use a controlled Vercel Shareable Link plus separate synthetic application accounts.

## Owner actions

1. Jesse reviews draft pull request 659 and the protected cold-render bundling correction.
2. The product owner authorises or declines the primary connection procedure above.

