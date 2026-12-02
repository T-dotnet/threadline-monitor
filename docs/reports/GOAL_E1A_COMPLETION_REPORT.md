# Goal E1A final hosted verification and infrastructure closure

Date: 28 November 2026

## Executive outcome

Goal E1A is complete for every check that does not require the unrecoverable values of existing encrypted secrets. The branch is a clean fast-forward candidate from current remote `main`, all 58 Monitor migrations match the hosted Sydney project, the historical demonstrator freeze is unchanged, and the complete local regression suite passes.

Authenticated hosted role journeys and the fresh 32-check SNAP-5 to Monitor run remain unexecuted. They are blocked by five existing values that are not present in the process or an approved local secret file. Cloudflare confirms the corresponding bindings exist but correctly does not permit their values to be exported. No access control was bypassed and no credential was rotated.

No material application defect was discovered or remediated in E1A. No application code, database migration, Worker deployment, external communication, DNS record or benchmark status was changed.

## Starting checkpoint

- Branch: `goal-d3-the-thread`
- Starting commit: `2b845be8166c6f6415f142865429cdf53cfa142d`
- Worker: `1b893961-b77e-4f21-84b3-b99dc3214e58`
- Remote `main`: `d426b666e23abd9ce53978750cf3d150ca5d7e67`
- Protected untracked `docs/reports.zip`: untouched

## Credential recovery assessment

| Requirement | Finding | E1A disposition |
| --- | --- | --- |
| Monitor public Supabase URL and publishable key | Present in the ignored local application environment | Available without disclosure |
| Monitor Supabase server keys | Existing authenticated Supabase CLI can retrieve the project keys into process memory | Recoverable at execution time without owner transcription |
| SNAP-5 Supabase server keys | Existing authenticated Supabase CLI can retrieve the isolated project keys into process memory | Recoverable at execution time without owner transcription |
| Monitor private-gate password | Encrypted Worker binding exists; value is not exportable and no active browser gate session exists | Owner must supply the existing value through a local-only file or enter it manually |
| Synthetic Monitor account password | Not present in the current process or approved local environment | Owner must supply the existing value through a local-only file |
| Monitor source configuration | `THREAD_SOURCE_CONFIG_JSON` exists as an encrypted Worker binding; value is not exportable | Owner must supply the exact original JSON |
| SNAP-5 partner configuration | `THREAD_PARTNER_CONFIG_JSON` exists on the isolated Worker; value is not exportable | Owner must supply the exact original JSON |
| SNAP-5 receiver configuration | `THREAD_RECEIVER_CONFIG_JSON` exists on the isolated Worker; value is not exportable | Owner must supply the exact original JSON |

The browser was opened to the deployed Monitor URL and showed the functioning private password gate. It did not contain an active gate session or a populated password. Automating a password manager or creating an administrative authentication bypass was not attempted.

### Precise owner action

Create this local-only file outside Git and outside the OneDrive repository:

`C:\Users\olive\.codex\secrets\threadline-monitor-e1a.json`

Use this exact structure, replacing each placeholder with the existing approved value:

```json
{
  "monitorDemoPassword": "existing Monitor private-gate password",
  "monitorSyntheticPassword": "existing shared synthetic account password",
  "monitorSourceConfig": ["paste the exact parsed THREAD_SOURCE_CONFIG_JSON array here"],
  "snapPartnerConfig": ["paste the exact parsed THREAD_PARTNER_CONFIG_JSON array here"],
  "snapReceiverConfig": {"paste": "the exact parsed THREAD_RECEIVER_CONFIG_JSON object here"}
}
```

Do not paste these values into chat. Restrict the file to the current Windows account and tell Codex only that the file is ready. The acceptance process can then read it without echoing values, obtain both projects' server keys through the authenticated CLI, execute the hosted journeys and 32-check harness, and retain only redacted evidence. If the three original HMAC configurations were not retained anywhere outside Cloudflare, they cannot be recovered. A controlled credential rotation would then require separate authorisation because rotation is outside E1A.

## Hosted verification status

Completed:

- private Monitor URL resolves over HTTPS;
- browser navigation reaches the private demonstration gate;
- a fresh E1A probe confirmed `401 Unauthorized` for both the unauthenticated root and `/api/health`;
- a fresh E1A probe confirmed `robots.txt` returns `Disallow: /` and responses retain `X-Robots-Tag: noindex, nofollow`;
- no-index, synthetic-only and production communication locks remain configured; and
- local browser acceptance passed 11 representative clinician, family and administrator views with no serious accessibility violation, horizontal overflow or console error.

Not executed:

- authenticated clinician journeys;
- authenticated family journeys;
- independent family monitoring against hosted services;
- hosted Story First and Thread journeys;
- hosted role-boundary checks; and
- fresh genuine 32-check SNAP-5 to Monitor acceptance.

The previous D3B 32 of 32 evidence remains historical evidence only and was not relabelled as a fresh E1A run.

## Email and SMS restricted-recipient readiness

The dedicated Monitor SMTP2GO API key remains present as an encrypted Worker secret. The Worker is still in `synthetic` mode. The database has independent caps of 25 email attempts and five single-unit SMS attempts per Australia/Sydney day, and the application rejects unallowlisted recipients, prohibited clinical content and SMS content longer than 160 characters.

Before a genuine email test, the product owner must:

1. name and explicitly authorise one synthetic test email recipient;
2. confirm the exact verified `threadline.com.au` sender address;
3. add only that recipient to the Worker allowlist and application allowlist;
4. open a time-bounded `restricted_test` window while retaining the 25-attempt application cap and the provider key cap;
5. queue and send one non-clinical synthetic template through the authenticated administrator flow;
6. verify provider acceptance and recipient receipt; and
7. immediately restore `synthetic` mode and preserve the audited attempt record.

Before a genuine SMS test, the product owner must additionally:

1. name and explicitly authorise one Australian test mobile number;
2. confirm in SMTP2GO whether the account will use its default shared sender, an approved alphanumeric sender ID or a dedicated Australian number;
3. approve the per-message charge before sending;
4. keep the application cap at no more than five one-unit attempts per Australia/Sydney day;
5. send one generic message of no more than 160 characters; and
6. verify the downstream status and actual handset receipt before restoring `synthetic` mode.

SMTP2GO documents that paid plans can send SMS, SMS is charged separately, destinations use country codes, messages over 160 characters consume multiple units, and sender behaviour depends on the chosen sender configuration. Monitor currently records provider acceptance but has no independent delivery-status callback. A restricted receipt check can therefore verify the provider dashboard and recipient device, while automated final delivery reconciliation remains a later callback task.

No external email or SMS was sent in E1A.

Authoritative references checked on 28 November 2026:

- [SMTP2GO SMS API](https://developers.smtp2go.com/reference/send-sms)
- [SMTP2GO API regions](https://developers.smtp2go.com/reference/general-api-resources)
- [SMTP2GO SMS overview](https://support.smtp2go.com/hc/en-gb/articles/6352101968409-SMS-Messaging-Overview)

## Custom domain options

No DNS or Cloudflare change was attempted.

Cloudflare Custom Domains require an active Cloudflare zone containing the hostname. The current parent zone is externally managed, so Wrangler cannot infer a zone for `monitor.threadline.com.au`. Cloudflare's current documentation states that partial CNAME setup requires Business or Enterprise and delegated subdomain setup requires Enterprise.

Under the owner's restrictions, the supported choices are:

1. **Retain the current workers.dev URL.** This is the only zero-change option and is suitable for the private demonstrator.
2. **Use the existing DNS or hosting provider as an HTTPS reverse proxy or redirect if that provider already offers the capability.** This preserves the parent nameservers but introduces another TLS and proxy dependency and is not a native Cloudflare Worker Custom Domain.
3. **Revisit a native Worker Custom Domain later.** This requires either moving the parent zone to Cloudflare, purchasing a plan that supports partial setup, or obtaining an Enterprise subdomain arrangement. Each conflicts with at least one current restriction and therefore requires a future owner decision.

A plain external CNAME to the workers.dev hostname is not recorded as a supported production solution because it does not establish the required Cloudflare zone ownership and managed Custom Domain certificate path.

Authoritative references checked on 28 November 2026:

- [Cloudflare Custom Domains](https://developers.cloudflare.com/workers/configuration/routing/custom-domains/)
- [Cloudflare DNS setup availability](https://developers.cloudflare.com/dns/zone-setups/)
- [Cloudflare subdomain setup](https://developers.cloudflare.com/dns/zone-setups/subdomain-setup/)
- [Cloudflare workers.dev routing](https://developers.cloudflare.com/workers/configuration/routing/workers-dev/)

## Cumulative engineering verification

| Check | Result |
| --- | --- |
| Application tests | 38 files and 235 tests passed |
| Coverage | 51.43% statements, 41.20% branches, 38.83% functions, 63.17% lines |
| Isolated database | 58 migrations, 25 pgTAP suites and 647 assertions passed |
| Hosted migration history | All 58 local and remote versions match through `20261128001100` |
| TypeScript and production build | Passed |
| Local browser acceptance | 11 of 11 representative cases passed |
| Goal E pack integrity | 32 checks passed; manifest checksum unchanged |
| Repository quality gate | Passed |
| Security check | Passed for 90 source files and governed tables |
| Production dependency audit | No known vulnerabilities |
| Phase 0 test and validation | Passed |

The existing lazy `fontkit` reporting chunk remains above the Vite advisory threshold. The application suite still emits one non-failing React test warning about a missing list key inside `QuestionItemRenderer`. Neither finding is a newly discovered material hosted defect.

## Portable fixture regeneration

The portable Python regeneration command was not executed. `py`, `python` and `python3` do not resolve to an approved usable runtime on this machine. No runtime was installed because E1A permits this check only when a compatible runtime is already available. Node checksum and document fingerprint verification passed all 32 checks.

## AS-47 reconciliation

The identifier `AS-47` is unchanged. Its active acceptance title is now `Five-pillar acceptance review`, evaluated against:

1. Story First.
2. Radical Simplicity.
3. Embedded Science.
4. Seamless Thread.
5. Connected Ecosystem.

The owner-supplied Goal E v1.1 fixture remains byte-identical and retains its historical four-pillar wording for provenance. The active generated acceptance register applies the superseding five-pillar interpretation. Canonical benchmark identifiers and statuses are unchanged.

## Merge-readiness assessment

- Remote `main` is the exact merge base and ancestor of the branch.
- Before the E1A documentation commit, the branch was 14 commits ahead and zero commits behind.
- No content conflict exists because the proposed merge is a fast-forward.
- All local and hosted Monitor migration versions match.
- The local and remote annotated tag `expert-demonstrator-freeze-2026-11-27` still peels to `48a69a62ebebb052967ec58f8bfffa90e8f7208d`.
- The accepted historical Worker reference remains unchanged.
- The untracked `docs/reports.zip` remains untouched and must not be added during consolidation.

The branch is structurally mergeable but final merge authorisation should remain conditional on either completing the credentialed hosted checks or explicitly accepting them as outstanding.

### Exact proposed merge procedure

After separate product-owner authorisation:

1. Confirm remote `main` still resolves to `d426b666e23abd9ce53978750cf3d150ca5d7e67`. If it has advanced, fetch and repeat the conflict and regression assessment.
2. Confirm `goal-d3-the-thread` resolves to the accepted E1A commit and the only untracked file is the protected `docs/reports.zip`.
3. Confirm the freeze tag still peels to `48a69a62ebebb052967ec58f8bfffa90e8f7208d` locally and remotely.
4. Check out `main` and update it with `git pull --ff-only origin main`.
5. Fast-forward only with `git merge --ff-only goal-d3-the-thread`.
6. Repeat application tests, database tests, TypeScript, build, quality, security and migration-history checks on the resulting `main` worktree.
7. Push with `git push origin main` only if all gates pass and no unexpected file is staged or untracked.
8. Verify remote `main` matches local `main`; do not move or recreate the historical freeze tag.

## Remaining owner actions

1. Create the local-only five-value credential file and notify Codex that it is ready.
2. If the three HMAC configuration values no longer exist outside Cloudflare, decide whether to authorise a controlled integration credential rotation.
3. Name and authorise an exact email recipient before any external email test.
4. Name and authorise an exact Australian mobile recipient and the small per-message cost before any SMS test.
5. Decide whether completion of credentialed hosted checks is required before the separate merge authorisation.

No Navigator work, Software Factory work, feature development, redesign or merge was undertaken.
