# Final Independent Review Remediation Report

Date: 29 November 2026

Status: completed within the authorised engineering boundary

## Baseline

- Primary application: `https://monitor.threadline.com.au`
- Deployed source commit: `73b57b4644f7a4d77d17b9f9dffe4d40d1134957`
- Evaluation tag: `expert-evaluation-v1.3-2026-11-29`
- Worker version: `0076f613-ebc3-45fb-8f94-22bf34b3ef4c`
- Data mode: synthetic only
- Private gate: preserved and verified
- Original demonstrator freeze tag: preserved without movement

The source commit was created before deployment. The exact commit was deployed, the gate and dependency-aware health endpoint were verified, and the tag was then applied to that source commit.

## Independent reconciliation input

The owner-supplied Final Programme Reconciliation was reviewed in full. The seven presentation findings were reproduced against the implementation or their supplied evidence, resolved at their shared presentation or data-derivation boundary and covered by regression tests.

- `1_Final_Programme_Reconciliation.pdf` SHA-256: `20762049608172F02A16FB33E7F29E21B21458A63FF07EFAE6F96B68FB580C4F`
- `Threadline_Monitor_Final_Delivery_2026-11-29.zip` SHA-256: `57C9D7AC29AB1B06FEEF65294F077D8A135F4FFE886037B434DDE089D3E380B1`

## Presentation findings

All seven findings are resolved. The complete root-cause and verification register is `FINAL_PRESENTATION_FINDINGS_RESOLUTION.csv`.

1. PF-1 removes internal rater identifiers and resolves human display names.
2. PF-2 derives the family care connection and review arrangement from actual relationships and scheduled reviews.
3. PF-3 uses a human teacher questionnaire heading.
4. PF-4 maps instrument and methodology keys to governed display names.
5. PF-5 replaces raw calculation JSON with concise provenance.
6. PF-6 applies readable tolerability labels and structured detail lines.
7. PF-7 offsets terminal chart labels to avoid collisions.

The final hosted browser run produced 17 screenshots and one additional teacher completion check. All 18 checks passed. The teacher journey used a fresh, timestamped, dedicated QA patient and verified invitation display, automatic saving, cross-session resumption and submission. No curated invitation or patient was modified.

## Reviewer provisioning

The database now supports a repeatable administrative process that creates:

- one separate practice per reviewer;
- one separate writable synthetic copy of Anika per reviewer;
- read-only access to the shared curated reference records;
- audited provisioning and reset actions;
- revocation of the prior relationship when a workspace is reset.

Thirteen dedicated isolation assertions passed. No external reviewer was provisioned because the reviewer list has not been approved. The provisioning script and safe reset procedure are ready in `scripts/manage-expert-reviewers.mjs` and `docs/operations/EXPERT_REVIEWER_PROVISIONING_RUNBOOK.md`.

## SNAP-5 continuity and SAT-21

The existing Monitor credential expiry was extended from 5 December 2026 to 28 February 2027. The shared secret was not rotated, unrelated credentials were not changed and the action is audited.

SAT-21 was not executed because the current authorised access did not expose a read-only SNAP-5 database catalogue export and the local CLI export path requires Docker. The test remains ready at `supabase/tests/sql/sat-21-catalogue.sql`. It is not counted as passed.

The remaining owner-assisted procedure is:

1. Sign in to the Supabase dashboard for SNAP-5 project `ifhghwmasvwpuvipastf`.
2. Run the read-only SAT-21 catalogue query from the repository SQL file.
3. Export only the single JSON result.
4. Store it outside Git and run `npm run test:security -- hosted <catalogue.json>` in the SNAP-5 repository.

## Operational readiness

Monitor now exposes a public, non-sensitive health probe that validates runtime configuration, database reachability and synthetic-only mode. The deployed probe returned HTTP 200 after deployment.

A no-cost UptimeRobot activation request was accepted for five-minute checks with alerts to `support@threadline.com.au`. The monitor is not represented as active until the monitored inbox confirms the activation email.

The evaluation support and incident escalation runbook is complete. The proposed support owner, one-business-day target, training-pack status, claims boundary, feedback path and post-evaluation integration deferrals remain recorded as proposed pending owner confirmation.

## SMS status

`THREADLINE` remains pending Australian Sender ID registration under SMTP2GO ticket `421696`. No dedicated number was purchased and auto-recharge remains disabled. SMS delivery is not marked verified because an authorised recipient has not confirmed receipt.

## Navigator boundary and cost

Navigator source and environments were not modified. Both isolated Sydney integration projects and the primary Monitor deployment were preserved.

The isolated Navigator preview is in the `threadline-projects` Vercel team on the Hobby plan and has no Git connection. A Pro subscription is not technically required to keep the preview deployed. Vercel describes Hobby as personal and non-commercial, so the preview should not be distributed for company expert evaluation until Vercel confirms the use is permitted or the product owner separately approves Pro. No subscription expenditure was incurred.

## Verification results

| Gate | Result |
|---|---|
| TypeScript and production build | Passed |
| Application tests | 42 files, 259 tests passed |
| Database and pgTAP | 79 migrations, 28 suites, 690 assertions passed |
| Repository security gate | Passed |
| Production dependency audit | No known vulnerabilities |
| Phase 0 validation | Passed |
| Hosted browser | 17 screenshots and 18 total checks passed |
| Invalid private-gate password | Rejected with HTTP 401 |
| Valid private-gate session | HTTP 200 |
| Dependency-aware health probe | HTTP 200 |
| Required security headers | Passed |

## Canonical reconciliation

No canonical status was inflated. The v1.3 register preserves:

- 197 Verified
- 34 Partial
- 1 Not started
- 2 Decision required
- 2 Deferred
- 0 Blocked
- 33 Excluded

The evidence column records where remediation strengthened an existing requirement without changing its classification. External uptime monitoring remains Partial until activation. Support ownership remains Partial until the proposed owner decisions are confirmed.

## Expert Evaluation Evidence v1.3

- Archive: `docs/reports/artifacts/Threadline_Monitor_Expert_Evaluation_Evidence_v1.3.zip`
- SHA-256: recorded in the adjacent `.sha256` sidecar file
- Files represented in the package manifest: 124 source evidence files plus the generated manifest
- Credentials and private keys: excluded
- Primary Monitor source: `73b57b4644f7a4d77d17b9f9dffe4d40d1134957`
- Primary Monitor Worker: `0076f613-ebc3-45fb-8f94-22bf34b3ef4c`

## Remaining owner actions

1. Confirm the UptimeRobot activation email received by `support@threadline.com.au`.
2. Confirm the six proposed operating decisions in the support runbook.
3. Approve the expert reviewer list before any external reviewer accounts are provisioned.
4. Provide a read-only SAT-21 database export through the four-step procedure above if fresh hosted catalogue evidence is required before evaluation.
5. Decide whether to obtain Vercel confirmation for the existing Hobby use or approve the separate Pro cost before distributing the isolated Navigator preview.
6. Continue SMTP2GO ticket `421696` and authorise one restricted SMS receipt test only after Sender ID approval.

No other owner action is required to access and review the primary Monitor application.
