# Goal D3 implementation checkpoint report

Date: 28 November 2026

## 1. Executive summary

Goal D3 has reached a branch-level engineering checkpoint, not completion.

Confirmed remote feature branches:

| Product | Branch | Confirmed remote commit | Position |
| --- | --- | --- | --- |
| Monitor | `goal-d3-the-thread` | `8071b87a27b8a5460a62012906a854801eea5816` | Receiver foundation implemented, locally tested and pushed. Not migrated, deployed, enabled or accepted. |
| SNAP-5 | `goal-d3-the-thread` | `3feae5c8349c061b098476ed2fd505a2e568d8e8` | Source foundation implemented, locally tested and pushed. Not migrated, deployed, enabled or accepted. |
| Navigator | none | Inspected read-only at `692f4468edccf83340d978d9978218a675465763` | No D3 change. J-01 through J-08 await Jesse, who is unavailable until 5 December 2026. |

The implemented code establishes versioned contracts, persistent schema proposals, source outbox and receiver inbox processing, signed partner routes, grant and authority controls, provenance, duplicate prevention, identity handling, synthetic document controls, reconciliation, and progressive-disclosure connection surfaces in Monitor and SNAP-5.

What is working today is limited to local code and automated tests. Monitor passed 208 tests across 32 files. SNAP-5 passed 106 tests. Both passed TypeScript checks and production builds. The two remote branch heads match the confirmed local commits.

What is not working today is the genuine connected product. Neither D3 migration has executed in PostgreSQL, no direction credentials exist, both integrations default to disabled, no D3 code has been deployed, Navigator has no D3 implementation, and no canonical acceptance scenario has passed using actual applications.

The 62 canonical scenarios currently classify as:

| Classification | Count | Meaning |
| --- | ---: | --- |
| Passed using a synthetic fixture or contract stub only | 33 | A local automated test supports part or all of the scenario semantics. This is not cross-product acceptance. |
| Blocked by Navigator approval | 28 | The scenario requires Navigator work that cannot begin before Jesse's review. Some also have local stub evidence. |
| Blocked by another identified dependency | 1 | D3-AT-42 requires SNAP-5 request-code redemption before the actual journey can run. |
| Passed using actual applications | 0 | No claim. |
| Failed | 0 | No actual-app scenario has been executed, so none is classified as a genuine failure. |

Ten additional local engineering controls passed with stubs. They are recorded separately and do not increase the 62-scenario acceptance count.

The canonical 269-row benchmark remains unchanged at 187 Verified, 43 Partial, 1 Not started, 2 Decision required, 2 Deferred, 1 Blocked and 33 Excluded. Local, unexecuted D3 implementation is not sufficient evidence for any upgrade.

## 2. SNAP-5 repository inspection, S-00

S-00 was completed before changing SNAP-5. The inspection baseline was `079e79c76f46754f20a1031b6401da73daa06a64`.

### Architecture and infrastructure

SNAP-5 is a React 19, TypeScript and Vite application served through a Cloudflare Worker with an independent Supabase project. The Worker runs before static assets. Existing infrastructure includes a private demonstration gate, persistent rate limiting, restrictive security headers, crawler blocking, parent and teacher questionnaire paths, clinician referral paths, report generation and transactional email controls.

The inspected Worker is named `snap5-preview`. Goal D3 introduced no new service, project or recurring cost. The feature branch adds a source-side migration, signed partner routes and family connection UI, but no hosted resource has changed.

### Authentication and authority model

- Families do not have conventional SNAP-5 accounts. They hold a random 256-bit parent session token in a secure, HTTP-only, same-site cookie.
- The database stores a domain-separated HMAC digest of the parent token, not the raw token.
- A current completed parent session supplies family authority for the synthetic screening record.
- Parent-return and teacher links are separately purpose-scoped.
- Clinicians use Supabase Auth proof verification, an allowlist and an owned clinician record.
- Clinician access does not create family authority and cannot independently authorise sharing.
- Goal D3 therefore binds source invitations to a current completed parent session. `recentAuthAt` records recent validation of that authority boundary, not external identity proof or a separate family-account reauthentication factor.

### Family and clinician capabilities

Family users can start and resume a parent questionnaire, receive teacher contribution links, submit completed responses, obtain governed reports and use the new local Connected Products surface to create or revoke an invitation and disconnect a connection.

Clinician capability is narrower and referral-oriented. SNAP-5 does not provide the family-account or full clinical-record model assumed in parts of the original handover. The D3 branch does not implement a complete clinician-created connection invitation held for family approval. That portion of S-07 remains partial.

### Subject identity and linkage

`rating_sessions` is the child-scoped screening record. It stores a first name and age but is not a stable cross-product patient identity. D3 creates a random, opaque, source-scoped `source_subject_ref`. It never uses the source primary key, name or date of birth as the cross-product reference.

Names and dates are consistency-check and prefill data only. Receiver record selection stays explicit. Monitor stores an independent link from its local patient to the source-scoped subject reference. Material mismatch, link conflict and relayed-origin conflict are represented as refusal or suspension conditions.

### Instrument definitions and scoring

The active private demonstration instrument is interim SWAN, version `phenx-px121502`. It is loaded from governed Supabase instrument tables and contains 18 items, two domains, seven response values and domain-mean scoring.

No authoritative SNAP-5 definition was present. The producer therefore emits `swan`, its actual version, definition hash, informant, original numeric responses and score provenance. It does not label SWAN as SNAP-5, export questionnaire wording or assume equivalence with SNAP-IV or SNAP-5.

Export permission remains provisional. The code seeds a synthetic interim entry with item wording denied. Formal response and score export rights remain a release dependency.

### Completion and release semantics

- Rater responses begin `in_progress`.
- Submission is atomic and requires all required answers.
- Submitted responses are immutable.
- Parent or teacher completion is recorded only after the applicable submitted response exists.
- Reports use completed records and the pinned instrument version.
- Draft and incomplete responses are not eligible for D3 release.
- Each submitted parent or teacher response is independently attributed.
- The D3 source trigger writes an outbox record when a response transitions to submitted. Existing eligible completed records are enqueued at connection establishment.

### Integration changes implemented

- Source-side invitation, connection, immutable grant, activity, durable nonce, export-permission and outbox tables.
- Measurement Exchange 1.1 production for Monitor.
- Evidence Package 1.1 `historical_measurement` production for Navigator.
- Signed preview, establishment, changes, item, acknowledgement, revoke, status and manifest routes.
- Transactional response outbox and no-purge design for unacknowledged events.
- Direction-specific configuration and an integration flag defaulting to false.
- Family Connected Products progressive disclosure on the existing summary page.
- Explicit text that the current instrument is interim synthetic SWAN and not authoritative SNAP-5.

### Actual repository versus Claude's original assumptions

1. SNAP-5 was not available to Claude, so the supplied mappings correctly required Codex S-00 inspection rather than treating assumptions as fact.
2. Families use session authority rather than family accounts.
3. SNAP-5 has clinician authentication, but not the broad clinician connection workflow assumed by the abstract design.
4. `rating_sessions` is a screening record, not a cross-product identity.
5. The available instrument is interim SWAN, not authoritative SNAP-5.
6. SNAP-5 generates reports on demand and does not persist authorised original report bytes. The D3 branch denies report-byte export instead of reconstructing an "original" document.
7. No Measurement Exchange producer, Evidence Package producer, durable connection registry, signed partner feed or transactional integration outbox existed at the inspected baseline.
8. The actual release boundary is submitted immutable responses. D3 follows that boundary rather than inventing release semantics.

Detailed S-00 evidence remains in `GOAL_D3_S00_REPOSITORY_INSPECTION.md`.

## 3. Reconciliation of all 42 implementation requirements

The complete row-level register is `GOAL_D3_IMPLEMENTATION_REGISTER.csv`. It records status, implementation evidence, test evidence, push state, deployment state, acceptance state, remaining work and dependencies for M-01 to M-19, N-01 to N-14 and S-00 to S-08.

Summary:

| Product | Requirements | Current evidence-based position |
| --- | ---: | --- |
| Monitor | 19 | 15 implemented and pushed with varying local evidence; M-08, M-17 and M-18 remain partial; M-13 has receiver behaviour but lacks a source producer. None is deployed or accepted. |
| Navigator | 14 | All 14 pending Jesse. No file changed and no test was added. |
| SNAP-5 | 9 | S-00 verified; S-01, S-02, S-03, S-05 and S-08 implemented and pushed; S-04, S-06 and S-07 remain partial. None is deployed or accepted. |
| Total | 42 | Every requirement is retained in the machine-readable register. |

No requirement is described simply as complete where database execution, hosted behaviour or actual-product acceptance is absent.

## 4. Reconciliation of acceptance scenarios

`GOAL_D3_ACCEPTANCE_RESULTS.csv` contains all 62 canonical scenarios and ten additional local engineering controls.

The canonical results are conservative:

- zero passed using actual applications;
- 33 passed using a synthetic fixture or contract stub only;
- 28 blocked by Navigator approval;
- one blocked by the missing SNAP-5 request-code redemption workflow;
- zero genuine failures because no genuine cross-product run has occurred.

Instrument permissions are recorded as secondary blockers for D3-AT-02, D3-AT-03, D3-AT-04, D3-AT-35, D3-AT-44, D3-AT-45, D3-AT-47 and D3-AT-49. A local rejection or compatibility fixture does not resolve those rights.

The ten additional local controls cover signature tamper detection, signature age, disabled-by-default integration, manual-sync authentication, RLS-before-service processing, manifest recovery, remote revoke delivery, SNAP-5 signature coverage, partner-route bounds and static source-migration restrictions.

## 5. Approved product decisions

| Decision | Implementation status | Verification status | Deviation or qualification |
| --- | --- | --- | --- |
| PD-1 | Receiver and source contracts preserve original source-attributed results. Navigator display is not implemented. | Monitor rejection and provenance fixtures only. | Cannot pass until Navigator and instrument permissions are available. |
| PD-2 | Seven-day, single-use, revocable and supersedable invitation structures exist. | Seven-day contract fixture passed. Concurrent redemption, revoke and regenerate are not database-tested. | No change to decision. |
| PD-3 | Actual SNAP-5 routes were implemented. Stubs are explicitly non-final. | Source and receiver unit tests passed; no actual-app acceptance. | Fully respected. No stub is counted as genuine acceptance. |
| PD-4 | Monitor can receive authorised synthetic documents. | Metadata and boundary fixtures passed. No byte transfer occurred. | SNAP-5 has no persisted original report bytes, so that source correctly denies report export. Navigator remains the expected document source. |
| PD-5 | Contracts support all eligible by default and selected item lists. | Expansion and eligibility fixtures passed. | Complete selected-item UI and source workflow remain pending. |
| PD-6 | Persistent connection, automatic and approve-each modes are represented. | Retry and durable-state fixtures passed. | Approve-each operational workflow is incomplete. |
| PD-7 | Only SNAP-5 to Navigator, SNAP-5 to Monitor and Navigator to Monitor are represented. | Route and architecture review passed locally. | Cross-product credential isolation has not been executed. |
| PD-8 | Monitor and SNAP-5 have progressive-disclosure connection settings and activity models. | TypeScript and builds passed. | Navigator is missing and no formal cross-product accessibility or UX acceptance occurred. |
| PD-9 | Monitor stages independent-family imports as family-provided history. | D3-AT-03 fixture passed. | Actual persistence and later clinician-join journey remain pending. |
| PD-10 | Monitor can create a connection request; clinician issue cannot satisfy family authority. | Contract rejects clinician-issued invitation without family authorisation. | SNAP-5 request-code redemption and full clinician initiation are incomplete. |
| PD-11 | Compatible-series confirmation and baseline confirmation are separate actions. | D3-AT-44 and D3-AT-45 fixtures passed. | Clinical approval of compatibility remains external. |
| PD-12 | Monitor and SNAP-5 connection surfaces do not depend on paid access. | Code inspection and builds only. | Navigator gate test is pending Jesse. |
| PD-13 | Required only in Navigator. No Navigator change occurred. | Not tested. | Pending J-02 and J-04 plus instrument permission. |

The material implementation deviation is limited and evidence-based: SNAP-5 cannot export original report bytes because it does not persist them. The branch denies that content rather than presenting a regenerated report as an original. Other gaps are incomplete work, not silent changes to approved decisions.

## 6. Engineering assurance

### Executed checks

| Check | Monitor result | SNAP-5 result | Qualification |
| --- | --- | --- | --- |
| Application tests | 32 files, 208 tests passed | 106 tests passed | Local automated evidence only. |
| Goal D3 focused tests | 17 receiver/domain tests and 7 Worker tests passed | 3 source tests passed | Contract and fixture evidence, not actual-product acceptance. |
| TypeScript | Passed | Passed | Executed at confirmed feature-branch commits. |
| Production build | Passed | Worker and client builds passed | SNAP-5 Wrangler could not write its local log outside the sandbox, but Vite completed successfully with exit code 0. |
| Monitor coverage | 49.71% statements, 39.83% branches, 36.78% functions, 61.02% lines | Not collected for D3 | Coverage is repository-wide, not proof of cross-product behaviour. |
| Monitor quality gate | Passed for 689 tracked files before the five checkpoint files were staged | No equivalent combined gate | A staged-file quality check is recorded before the documentation commit. |
| Repository security check | Passed for 82 Monitor source files and 11 existing Goal D RLS tables | No fresh D3 security script result | The check does not establish live D3 RLS correctness. |
| Dependency scan | No new dependency or lockfile change in D3 | No new dependency or lockfile change in D3 | No fresh D3 production audit was recorded. Goal D2.1's prior Monitor audit found no known vulnerabilities. A fresh scan remains A7. |
| Phase 0 integrity | Phase 0 test and validation passed | Not applicable | Existing history remains intact. |

The first fresh full Monitor quality run produced one family-shell test failure because the expected `Measures` tab did not appear within the test wait. The isolated test immediately passed, and the second complete quality run passed all 208 tests with the coverage shown above. No application code changed between runs. This is treated as a possible timing flake, not concealed and not counted as a product acceptance failure. Stabilisation is listed as A9.

### Database and pgTAP

- Monitor D3 migration: written, not parsed or executed by PostgreSQL.
- Monitor D3 pgTAP: 54 assertions prepared, not executed.
- SNAP-5 D3 migration: written, not parsed or executed by PostgreSQL.
- SNAP-5 D3 database tests: static SQL assertions only, not pgTAP.
- Reason: no local PostgreSQL or Docker runtime is available, and this checkpoint did not authorise hosted migration.

The cumulative Monitor database limitation from Goal D2.1 remains open. Goal D2.1's migration applied successfully to the Sydney hosted project and authenticated read-only catalogue and RLS checks passed, but its pgTAP suite has never executed. D3 adds a second unexecuted pgTAP suite. Both must run in an isolated database under A4 and A8.

### RLS and privilege isolation

The migrations specify RLS, explicit grants, security-definer boundaries with empty search paths, private storage, service-only partner RPCs and authenticated visibility checks. The Worker test confirms RLS visibility is checked before service-role processing. These are design and stub results only. PostgreSQL has not confirmed object creation, effective privileges, policy behaviour or role isolation.

### Consent and authority

Contract tests enforce recent authority for establishment or expansion and reject clinician issue without family authorisation. Receiver fixtures suspend on authority loss. Source SQL binds invitations to a completed parent session. Actual expiration, revocation, family approval, loss of authority and audit records have not run against persistent services.

### Concurrent invitation redemption

The SNAP-5 establishment RPC uses row locking and idempotency logic. No concurrent PostgreSQL request was executed. Status: implemented, not verified.

### Synchronisation recovery

Fixture and Worker-stub tests passed for retry, dead letter, sync health, sequence gaps, stale-cursor manifest reconciliation and remote revoke delivery. No scheduled Worker, network outage, crash or 45-day persistent retention scenario has run in hosted services.

### Duplicate prevention

The receiver fixture passed direct and relayed origin deduplication while retaining two provenance routes. Database uniqueness and concurrent arrival ordering remain unexecuted.

### Identity mismatch handling

Local fixtures passed material-versus-minor difference, link conflict and relayed-origin conflict cases. Persistent resolution, clinician reason and source identity-change events remain unexecuted.

### Original document transfer

Only synthetic metadata and boundary validation were tested. No PDF bytes moved between applications, no object was written to the private bucket, no authenticated download was compared with the source checksum and no EICAR bytes traversed the adapter.

### Correction and withdrawal propagation

The Monitor receiver fixture passed correction supersession and derivative-review behaviour. Neither SNAP-5 nor Navigator produces the full authorised correction and withdrawal sequence. No relay propagation occurred. Withdrawal acceptance is not claimed.

### Accessibility

The D3 interfaces reuse established Threadline components and progressive disclosure. TypeScript and builds passed, but no formal D3 keyboard, screen-reader, contrast, mobile, reduced-motion or cognitive-load acceptance was executed. Accessibility remains A6 and a release dependency.

## 7. Monitor canonical benchmark

No canonical status changes are proposed.

| Status | Before D3 | D3 checkpoint | Delta |
| --- | ---: | ---: | ---: |
| Verified | 187 | 187 | 0 |
| Partial | 43 | 43 | 0 |
| Not started | 1 | 1 | 0 |
| Decision required | 2 | 2 | 0 |
| Deferred | 2 | 2 | 0 |
| Blocked | 1 | 1 | 0 |
| Excluded | 33 | 33 | 0 |
| Total | 269 | 269 | 0 |

Every row remains as recorded in `docs/strategy/FEATURE_RECONCILIATION.csv`. `GOAL_D3_BENCHMARK_DELTA.csv` records the evidence for each unchanged count. The 33 approved exclusions are preserved. D3-specific blockers remain in the D3 registers rather than being used to rewrite the canonical benchmark prematurely.

## 8. Outstanding work

The full categorised action register is `GOAL_D3_OUTSTANDING_ACTIONS.md`.

### A. Work available independently of Jesse

- SNAP-5 redemption of Monitor request codes.
- Grant-change and approve-each workflow closure for SNAP-5 to Monitor.
- Approved correction and withdrawal source semantics or an explicit unsupported boundary.
- Isolated PostgreSQL execution for D3 and outstanding Goal D2.1 pgTAP.
- Actual synthetic document-byte tests.
- D3 accessibility review.
- Fresh dependency, secret and D3 privilege scans.

Recommended next assignment: **Goal D3A: Monitor and SNAP-5 independent integration closure**, limited to A1 through A9 in the outstanding-actions register.

### B. Navigator work requiring Jesse

J-01 through J-08 remain exactly as supplied. Newly confirmed review inputs are the SNAP-5 parent-session authority model, interim SWAN identity, absence of persisted source reports, Monitor Worker poller architecture, incomplete request-code redemption and the clinical-safety nature of Navigator content and report changes.

### C. Hosted deployment and acceptance

Backups, isolated migration rehearsal, disabled-first hosted migrations, D3-specific RLS verification, per-direction credentials, code deployment with flags false, one-direction-at-a-time enablement, all 62 actual-app scenarios and controlled rollback remain pending.

### D. External dependencies

Instrument rights, authoritative SNAP-5 content, clinical compatibility, privacy and consent review, independent security assurance, accessibility, cross-product content approval, scan-adapter security acceptance and clinical-safety review remain open.

## 9. Deployment readiness without deployment

The branches are not deployment-ready until A1 through A9 and Jesse-dependent design review are resolved. A safe deployment sequence would be:

1. Record current Monitor and SNAP-5 application, Worker, Supabase migration and backup identifiers.
2. Export schema metadata and confirm a restorable physical backup for each independent synthetic project.
3. Execute both migrations and all database assertions in an isolated PostgreSQL environment.
4. Review SQL output, effective grants, RLS matrices, security-definer ownership, trigger behaviour, bucket privacy, index uniqueness, concurrent redemption and rollback procedure.
5. Apply the SNAP-5 source migration first with `THREAD_INTEGRATION_ENABLED=false`.
6. Verify existing questionnaires, reports, referral paths, private gate, no-index controls and communications locks.
7. Apply the Monitor receiver migration with `THREAD_SYNC_ENABLED=false`, `THREAD_DOCUMENT_MODE=synthetic_only` and the synthetic scan adapter.
8. Verify all existing Monitor clinical, family, administrator, reporting, communication and scientific functions. Use dedicated QA patients only.
9. Create independent direction-specific credential identifiers and secrets. Do not reuse private-gate, Supabase, communication or application-authentication credentials.
10. Store secrets only in the relevant Cloudflare, Supabase or approved platform secret store. Keep source allowlists exact and integrations disabled.
11. Deploy branch code to private synthetic environments with flags false. Repeat all repository tests, health, gate, crawler and security-header checks.
12. Enable only SNAP-5 to Monitor for dedicated QA patients after interim SWAN permission is formally recorded. Observe queues, audit and rollback.
13. After Jesse-approved Navigator implementation passes its own gates, enable each remaining direction separately.
14. Execute all 62 scenarios with actual applications. Preserve source and receiver evidence, checksums and timestamps.
15. If rollback is needed, disable flags first, rotate direction credentials, stop schedules, preserve outbox, inbox, provenance and audit records, restore prior application versions, and use reviewed compensating migrations. Never purge unacknowledged events to make rollback appear clean.

No migration, credential, deployment or hosted change was performed for this checkpoint.

## 10. Deliverables and integrity

Created under `docs/reports/`:

- `GOAL_D3_CHECKPOINT_REPORT.md`
- `GOAL_D3_IMPLEMENTATION_REGISTER.csv`
- `GOAL_D3_ACCEPTANCE_RESULTS.csv`
- `GOAL_D3_BENCHMARK_DELTA.csv`
- `GOAL_D3_OUTSTANDING_ACTIONS.md`

The existing untracked `docs/reports.zip` was not read, modified, staged or removed. Application code was not changed. Navigator was not changed. No branch was merged. No deployment occurred. Goal D4 and Goal E were not commenced.
