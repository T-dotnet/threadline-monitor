# Jesse final technical handover

Date: 29 November 2026

Status: final technical handover for product acceptance and independent QA

## Executive status

Threadline Monitor, SNAP-5 integration and the isolated Navigator-to-Monitor integration have reached the approved product-acceptance boundary. No further feature development is authorised or required.

The primary Monitor application remains deployed and unchanged at `https://monitor.threadline.com.au`. Navigator remains disconnected from primary Monitor. The two isolated Sydney Supabase projects and the private Vercel Navigator preview remain available for review and defect reproduction.

This handover consolidates the exact source branches, hosted versions, pull request, evidence, QA instructions, proposed security and PDF correction, reviewer access and rollback controls. It contains no credentials or secrets.

## Non-negotiable boundary

- Do not merge Navigator PR 659 without Jesse's approval and completion of its merge gates.
- Do not change Jesse's existing Navigator Vercel project, database or protected components.
- Do not connect Navigator to primary Monitor without separate product-owner approval.
- Do not deploy the proposed Next.js or PDF correction to Jesse's environment.
- Preserve the primary Monitor Worker and both isolated Sydney projects.
- Use synthetic data only.
- Limit later engineering to accepted defects, Ken's independent QA findings and separately approved deployment work.

## Final version inventory

| Surface | Version or identifier | State |
| --- | --- | --- |
| Primary Monitor | `https://monitor.threadline.com.au` | Deployed, private and unchanged |
| Primary Monitor Worker | `70f3c792-162e-4201-ab9d-0352292a6265` | Current rollback checkpoint, re-confirm before any later deployment |
| Primary Monitor prior Worker | `abd2bca4-6eae-470b-b7a2-bfb1fe6c2a21` | Recorded prior code rollback point |
| Monitor integration branch | `feat/navigator-evidence-import` | Remote head `fd2fd7e4ed163e8656c43613454b26d6f50bf3aa`; documentation and source retained, not merged |
| Monitor hosted acceptance checkpoint | `4ebb09d7567870b39be7e5027c88ea067230d358` | Evidence archive source checkpoint |
| Isolated Monitor Worker | `841798b5-daa1-4608-920d-14c81f08660e` | Deployed only for isolated Navigator acceptance |
| Navigator branch | `feat/monitor-evidence-export` | Remote head `2c4f6eb1c33814be48836dac9cc0884c04de74bd`; clean and not merged |
| Navigator PR | [PR 659](https://github.com/Threadline-Org/threadline-navigator/pull/659) | Open, draft, mergeable, approval and quality gates outstanding |
| Navigator Vercel project | `threadline-navigator-integration` | Separate private Hobby project |
| Navigator Vercel deployment | `dpl_HxEaTf48bYvfFDELTBim4QnEbjfF` | Ready, production target, functions in `syd1` |
| Navigator preview | `https://threadline-navigator-integration.vercel.app` | Vercel Authentication enforced |
| Navigator isolated Supabase | `rromromyivkwyioslbfp` | Sydney Micro, synthetic only, retained |
| Monitor isolated Supabase | `qsocjtbeeoosufpxgqfk` | Sydney Micro, synthetic only, retained |
| SNAP-5 Worker | `0c97aa5a-e034-4f83-9b63-af73cc2c1742` | Genuine 32-check regression passed |
| SNAP-5 source | `59c1a4574e0f3c871422e9ae66c101b8d4e1f6b4` | Accepted integration checkpoint |

The two retained Supabase Micro projects remain the only incremental fixed infrastructure cost, totalling US$20 per month plus applicable taxes. The Vercel Hobby preview adds no fixed recurring charge.

## Navigator PR 659

PR 659 is titled `Phase 1: governed Monitor evidence export`. It targets Navigator `main` from `feat/monitor-evidence-export` at commit `2c4f6eb1c33814be48836dac9cc0884c04de74bd`.

The diff contains 18 added files and modifies no pre-existing file. It provides:

- explicit and separate family consent for PDF and structured evidence;
- signed, single-use transfer authorisation;
- released-assessment-only export;
- recursive confidentiality filtering and fixed output mapping;
- transfer of the original cached Evidence Report PDF;
- historical run-snapshot definitions where retained and permitted;
- revocation, duplicate prevention, audit and failure recovery;
- a feature flag that is disabled by default.

### Verified evidence

- focused Navigator integration tests: 8 of 8 passed;
- Navigator TypeScript and production build: passed;
- genuine hosted Navigator-to-Monitor acceptance: 6 of 6 groups passed;
- 150 structured evidence items and one historical definition transferred;
- the 1,068,965-byte original PDF remained byte-identical with SHA-256 `210062a3898e7c65242490babb1ebf4b4af791fac87fa41bc269821915dcfc97`;
- revocation, concurrency, duplicate prevention, confidentiality and cross-patient binding passed;
- the hosted release signature, content address and non-revocation checks passed.

### Open merge gate

The current PR head has a failed SonarQube Cloud check. This must not be hidden by the successful functional verification.

Failed gate conditions:

- 3.2% duplicated new code, threshold 3%;
- D Security Rating on new code, required A;
- D Reliability Rating on new code, required A.

The check contains 17 annotations: three failure-level annotations and 14 warnings. The failure-level annotations concern the SHA-1 operation used in deterministic UUID generation, canonical sorting without `localeCompare`, and cognitive complexity of 16 where 15 is allowed. Warnings include the internal `http://navigator.local` URL construction, two regular-expression performance findings, nested ternaries, property typing and readability findings.

Jesse should review each issue as a defect, maintainability change or documented false positive under Navigator's normal Sonar process. PR 659 must remain draft until the quality gate passes or Jesse explicitly accepts a documented exception. No Sonar remediation was implemented during this closeout.

## Proposed Next.js security upgrade

Navigator currently pins Next.js `16.4.1`. The official `16.4.5` release fixes seven advisories. All seven apply to the resolved dependency version, but repository inspection found none of their published exploit conditions reachable in Navigator's current implementation:

- Cache Components is disabled;
- no `use cache` directive or `unstable_cache` call exists;
- Navigator runs on Vercel rather than self-hosted `next start`;
- no attacker-controlled fetched `Response` is forwarded unchanged;
- no Edge Route Handler sets cookies;
- the only `next/image` use receives one of five fixed local JPEG paths.

The upgrade remains recommended before broader expert access. The proposed change is limited to:

1. `apps/navigator/package.json`, Next.js `16.4.1` to `16.4.5`;
2. `pnpm-lock.yaml`, only the required lock changes;
3. the separate protected PDF tracing correction below.

No upgrade has been performed. The exact assessment and test gate are in `NAVIGATOR_SECURITY_PDF_AND_REVIEWER_ACCESS_PROPOSAL.md`.

## Proposed PDF bundling correction

The accepted hosted transfer used a previously generated immutable PDF because the first cold Vercel render could not find `@sparticuz/chromium/bin` in the serverless package.

Local Next.js route trace manifests already contain all four required Brotli assets for each PDF route. The narrow proposed fix is to add the monorepo root to protected `apps/navigator/next.config.ts`:

```ts
import path from "node:path";

const nextConfig: NextConfig = {
  outputFileTracingRoot: path.join(__dirname, "../.."),
  // existing configuration remains unchanged
};
```

This file is a protected Navigator build surface and requires Jesse's explicit approval before editing or committing. The first deployment gate after approval must use a newly released synthetic assessment with no cached PDF. Its first hosted PDF request must return a valid PDF without a missing-bin error. The cached acceptance artifact does not satisfy this cold-generation gate.

Do not initially replace Chromium, introduce a hosted binary archive or change the report renderer. If the trace-root change fails, `serverExternalPackages: ["@sparticuz/chromium"]` is the documented second-stage option for separate Jesse consideration.

## Reviewer access

Reviewers do not need Threadline Vercel team membership.

Use a Vercel Shareable Link for the accepted deployment while keeping Vercel Authentication enabled. The Shareable Link bypasses only the outer Vercel challenge. It does not bypass Navigator Supabase authentication, role checks, patient access, family authority or Monitor transfer consent.

Controls:

1. create one Shareable Link from the accepted deployment using `Anyone with the link`;
2. distribute it only through the controlled reviewer invitation process;
3. issue each reviewer a separate, least-privilege synthetic Navigator account;
4. never share the automation bypass with reviewers;
5. revoke the Shareable Link when the review closes or if it is disclosed;
6. keep the isolated database synthetic and private.

The Hobby plan permits one active Shareable Link per account. Individual Vercel external-user grants are limited to one user at a time on Hobby and are not suitable for a multi-person expert team. Password Protection would add cost and is not required for the isolated review.

No reviewer Shareable Link was created during this closeout. Existing Vercel Authentication and the secure automation bypass remain unchanged.

## QA instructions

### Product-owner and Ken QA against primary Monitor

- Use `https://monitor.threadline.com.au` and the existing private-gate credentials.
- Use only established synthetic evaluation accounts and dedicated QA patients.
- Do not write to curated showcase patients unless a specific acceptance script is authorised for that record.
- Treat Navigator integration as unavailable in primary Monitor. It is intentionally not connected.
- Record application URL, Worker version, account role, synthetic record, exact steps, expected result, actual result, time and screenshots for every defect.
- Do not send unrestricted communications. Existing recipient, consent and daily-limit controls remain mandatory.
- Confirm any apparent clinical, licensing or governance problem before treating it as an engineering defect.

### Navigator integration QA

- Use the Shareable Link for the exact accepted Vercel deployment, followed by a dedicated synthetic Navigator account.
- Use the isolated Monitor URL `https://threadline-monitor-integration.oliver-136.workers.dev` and isolated synthetic accounts.
- Reuse the accepted six-group scenario only with dedicated QA records.
- Do not use the original Evidence Report share link as transfer authority.
- Confirm separate PDF and structured-data consent, patient match, original PDF checksum, informants, historical definition permissions, duplicate refusal, revocation, concurrent authorisation isolation and cross-patient rejection.
- Record the cold PDF path as a known limitation until Jesse's approved bundling correction passes the new-release cold-generation gate.

### Regression requirements after an accepted defect fix

- run the affected focused tests;
- run Navigator lint, TypeScript, content consistency, unit tests and production build when Navigator changes;
- run Monitor TypeScript, Vitest, production build, security checks and relevant database tests when Monitor changes;
- re-run the complete six-group hosted integration acceptance for any transfer-contract, authentication, consent, PDF or data-boundary change;
- re-run SonarQube Cloud and require the PR gate to pass or carry a Jesse-approved exception;
- preserve feature flags disabled by default;
- deploy only to the isolated environments until primary deployment is separately approved.

## Evidence and recoverability

The final evidence archive is:

`docs/reports/artifacts/Threadline_Monitor_Expert_Evaluation_Evidence_v1.2.zip`

- size: 5,951,979 bytes;
- SHA-256: `B409FA6BDCFD435D209F260BF1FBAB8943929E0F2265407A098B6BB036F99DB8`;
- internal schema: `threadline.monitor.expert-evaluation-evidence.v1.2`;
- internal manifest entries: 115;
- independent re-verification: 115 of 115 entries present with matching byte lengths and SHA-256 values.

The archive is an immutable evidence snapshot. The security proposal and corrected deployment procedure were produced after the archive and are retained in Git at Monitor commit `fd2fd7e4ed163e8656c43613454b26d6f50bf3aa`. Do not regenerate the evidence archive merely to incorporate later governance documents.

Authoritative handover files:

| File | Purpose | SHA-256 |
| --- | --- | --- |
| `docs/reports/NAVIGATOR_HOSTED_INTEGRATION_ACCEPTANCE.md` | hosted integration evidence and cold PDF limitation | `2b4f6dc8bb6f0bdadf24ee73c2f5d9491981abc2f461e7d44efe9e18be13e766` |
| `docs/reports/NAVIGATOR_SECURITY_PDF_AND_REVIEWER_ACCESS_PROPOSAL.md` | advisory assessment and exact Jesse proposal | `85791a5a3391b5f6c191b894a5550afea3db0d36a2898f6d0c646cceb9858449` |
| `docs/reports/NAVIGATOR_MONITOR_DEPLOYMENT_PROCEDURE.md` | corrected primary connection and rollback procedure | `7f90d0ea1f30f426b66216e47e9068ae3ff1e7f4a1a5e4a2b50a28d57d555104` |
| `docs/reports/FINAL_SOFTWARE_COMPLETION_REPORT.md` | consolidated software and acceptance record | `8cad2164d8b8b549415f319993dacb09e12d587890858dc049f6b5dac6853887` |
| `output/navigator-integration/navigator-monitor-hosted-e2e.json` | machine-readable six-group hosted acceptance | `7ee62bd0f9c2a08cecc8f876a1c791ee0c74fe99d587eade7e4584772d08bc05` |
| `output/navigator-integration/vercel-hosted-verification.json` | Vercel protection and signing verification | `fdca0d22d7b3e4df23bfbe3a3d84bebd352ad06eaacb1273ee5549dec69ef57d` |

Source recoverability:

- both feature branches and their exact heads are pushed to the private Threadline GitHub repositories;
- PR 659 preserves the Navigator diff and review discussion;
- Vercel deployment `dpl_HxEaTf48bYvfFDELTBim4QnEbjfF` remains available as the accepted hosted Navigator checkpoint;
- Cloudflare retains the recorded primary and isolated Monitor Worker versions;
- the two isolated Supabase projects remain retained in Sydney;
- credentials and signing secrets remain outside Git in the approved secure local credential arrangement;
- no credential is present in this handover or evidence archive.

## Deployment procedure and primary-connection gate

The corrected deployment procedure is `NAVIGATOR_MONITOR_DEPLOYMENT_PROCEDURE.md`.

Its material correction is that deployment cannot assume only Monitor migrations 026 to 028 are pending. Remote Monitor `main` and the accepted branch differ by 29 migration files. A later authorised deployment must compare the actual primary hosted ledger and apply every missing migration in timestamp order without replaying an applied migration.

The future order is:

1. Jesse approves PR 659 and any protected build correction.
2. The approved Monitor branch is consolidated through the reviewed repository process.
3. A read-only primary migration-ledger comparison and current backup are recorded.
4. Fresh primary integration credentials are created. Isolated credentials are never reused.
5. Monitor and Navigator are deployed with both integration flags disabled.
6. Existing primary Monitor functionality is smoke-tested.
7. A single dedicated synthetic QA family and patient are enabled.
8. The complete hosted acceptance suite is repeated.
9. Wider enablement occurs only after product-owner acceptance.

No step in this sequence is authorised by this handover.

## Rollback

### Isolated Navigator candidate

1. Keep Vercel deployment `dpl_HxEaTf48bYvfFDELTBim4QnEbjfF` until a replacement passes all gates.
2. Do not promote a failed candidate.
3. Restore Navigator commit `2c4f6eb1c33814be48836dac9cc0884c04de74bd` or point the alias back to the accepted deployment.
4. Reverify the HTTP 307 deployment-protection response and authenticated sign-in.
5. Do not alter either isolated database for a dependency or bundling rollback.

### Future primary connection

1. Disable both integration flags.
2. Roll Monitor and Navigator back to the recorded pre-deployment versions.
3. Revoke new primary integration credentials.
4. Do not reverse database migrations by default.
5. If no transfer was accepted, use supplied down scripts only after explicit approval and dependency review.
6. If a transfer was accepted, retain immutable evidence and audit records with the integration disabled.
7. Re-run private-gate, authentication, role-isolation, report, communications and SNAP-5 checks.

## Known limitations and open gates

- PR 659 SonarQube Cloud quality gate is failed and requires Jesse-led resolution or documented exception.
- Cold Vercel PDF generation for a new Navigator release remains unproven until the protected bundling correction is approved and tested.
- Navigator full-suite baseline includes recorded pre-existing registry and fixture-parser failures plus an empty suite. These are not represented as passed.
- SNAP-5 hosted SAT-21 remains unexecuted because the required hosted SQL catalogue was unavailable. Unit, database, RLS and source security coverage passed.
- Australian shared-pool SMS delivery remains dependent on SMTP2GO ticket 421696.
- Instrument licensing, clinical release and public or clinical-use approval remain outside this technical acceptance.

## Handover conclusion

All final software versions, evidence archives, QA instructions and deployment procedures are documented and recoverable. The primary Monitor deployment and both isolated environments were preserved. No Navigator source, protected component, branch merge, infrastructure configuration, database record or primary connection was changed during this handover.

The next authorised work is limited to product-owner acceptance defects, Ken's independent QA defects, Jesse's review of PR 659 and the separately approved security, PDF and deployment activities described above.
