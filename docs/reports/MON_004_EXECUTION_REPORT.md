# MON-004 R2.2 implementation candidate

Date: 30 November 2026

Status: Implemented local candidate, not accepted, not deployed

Authoritative branch point: `3d6e151ed1684e85ecfff0127c04c0a52e7545dd`

Branch: `mon-004-r2-2`

Implementation commit: `df21deb`

Verification evidence checkpoint: `9dd3fda330ebca4bc0920290f7df4787d9a550eb`

Feature flag: `VITE_THREAD_CHAPTERS=true`, off by default

## Executive result

The approved R2.2 Threadline experience has been implemented as an isolated, feature-flagged candidate. The work adds the Story First clinician and family surfaces, simplified patient navigation, active-care recording, transactional measurement-plan confirmation, structured review presentation, adaptive goal capture, append-only goal lifecycle, persistent per-user message read state, language corrections, and paired reviewer family provisioning.

No hosted application, database, curated record, external communication service, or established branch was changed. The primary and isolated hosted baselines remain unchanged. The original expert evaluation tag remains unchanged.

This candidate is not accepted, not deployed, and not ready for external distribution. The 81 hosted-verification rows, human usability tasks, manual assistive-technology checks, and product-owner acceptance remain outstanding.

## Repository and draft review structure

The branch is published at `origin/mon-004-r2-2`. Local and remote both resolve to the verification evidence checkpoint above.

No pull request was opened. Remote `main` is `d426b666e23abd9ce53978750cf3d150ca5d7e67`, which is also the merge base, and the approved implementation branch is 39 commits ahead. GitHub therefore presents a 577-file comparison that includes substantial verified historical work predating MON-004. Opening that as a nominally scoped MON-004 pull request would be misleading. The prepared review comparison is:

https://github.com/Threadline-Org/threadline-monitor/compare/main...mon-004-r2-2

Before creating a draft pull request, the product owner should approve either consolidating the verified historical branch chain into `main` or selecting another established integration base. No merge or branch rewriting was attempted.

## Work-package status

| Work package | Status | Delivered evidence | Remaining evidence |
|---|---|---|---|
| WP1 Foundations | Complete locally | Flag, authoritative review-date helper, care state, action derivations, goal compatibility, disclosure and save feedback primitives, tokens | Hosted flag-off and flag-on verification |
| WP2 Clinician navigation, home and Overview | Implemented candidate | Ready, Waiting on others, Coming up, seven-row cap, three dates, simplified Overview and real physical-check derivation | Curated scenario verification and human task testing |
| WP3 Evidence and Story | Implemented candidate | Existing source-separated evidence and Story retained within the new workspace; long-history browser fixtures | Full S07 to S10 curated fixtures and manual 320 px/200 percent verification |
| WP4 Active care | Implemented candidate | Care sections, data-driven opening state, Record menu and sheets, existing physical-monitoring rules retained | Complete curated treatment and before-treatment scenarios |
| WP5 Measurement plans | Complete locally | Explicit stage selection, no preselection, person-grouped preview, atomic confirmation RPC, no request issuance, audit, privilege, race and rollback tests | Isolated hosted migration and service verification after approval |
| WP6 Structured reviews | Implemented candidate | Configuration-driven grouping, unopened-section disclosure, draft isolation notice, existing report approval and artifact paths unchanged | Byte-equality run on an authorised isolated hosted candidate |
| WP7a Goal interface | Complete locally | Three plain goal types, adaptive update forms, legacy count compatibility, numeric value shape and Earlier goals | Representative human task testing |
| WP7b Goal lifecycle | Complete locally | Append-only events, valid transitions, immutable history, privilege, concurrency, audit and rollback verification | Isolated hosted migration after approval |
| WP8 Family experience | Implemented candidate | Today, goals, Story, care-state text, next review date, persistent read state and mobile navigation | Full family curated scenarios and human usability testing |
| WP9 Corrections and provisioning | Implemented candidate | PF-4 and PF-6 corrections, paired family reviewer account, writable-Anika-only relationship and reset rebinding | Hosted provisioning execution remains prohibited in this assignment |
| WP10 Verification and handover | Complete for local boundary | Unit, component, database, concurrency, rollback, browser, axe, type, build, security and dependency evidence | Hosted and human evidence listed below |

The package sequence varied only where parallel independent work reduced risk. WP7b database work proceeded independently after its explicit Gate 1 approval. WP3 and WP8 reused existing governed evidence and sharing components instead of duplicating them.

## Functional delivery

### Clinician

- Action-oriented home with truthful Ready, Waiting on others and Coming up groups.
- One row per client, seven-row work-group cap, and three nearest recorded review dates.
- Physical check due state derived from the existing monitoring rules.
- Patient record with Overview, Care, Evidence, Story and Sharing.
- Overview organised around Now, Next, Later, goals, perspectives and Latest.
- Thread strip shown only for multi-period records.
- Record menu with treatment, side effects, physical health, clinical information, intervention, observation and goal sheets.
- Measurement-plan setup that requires an explicit stage and confirms atomically without sending requests.
- Review steps grouped from configuration, with unopened facts disclosed and draft separation stated.

### Family

- Mobile-first Today, goals, observations, next review, shared-summary state, Story and Help.
- Care connection derived from active relationships, not patient mode.
- Existing authorised teacher-result visibility remains unchanged.
- Message read state persists per user. It never means acknowledgement, understanding, completed action or clinical review.
- Next review comes only from `patients.next_review_date`.

### Goals

- Existing `{count:n}` values still render with the goal unit.
- New numeric progress is stored as `{kind:"numeric",value:n}`.
- Unknown shapes fall back to a dated, attributed update statement.
- Lifecycle events are append-only. The original goal and all progress remain unchanged.
- Achieved and closed goals move to Earlier goals. Paused goals remain current and can resume.

### Reviewer provisioning

- Each reviewer receives a clinician account, separate family account, isolated practice, and isolated writable Anika copy.
- The family account is related only to that writable copy.
- Shared curated references remain clinician-readable and database-enforced read-only.
- Reset revokes the prior family relationship and rebinds the paired family account to the replacement writable copy.
- No invitation is sent automatically and credentials remain in the approved secure local credential file only.

## Database changes

| Migration | Purpose | Authorisation and integrity |
|---|---|---|
| `20261130000100_mon004_measurement_plan_confirmation.sql` | Atomic confirmation of a selected plan stage and items | Lead clinician only; patient-scoped advisory lock; validates stage, item, instrument, informant and cadence; one plan/version/item transaction; audit states no request issued |
| `20261130000200_mon004_message_read_receipts.sql` | Persistent per-user message read-through state | Existing patient access required; authenticated clinician/family only; user and thread lock; idempotent upsert; read-only direct table privilege; audit expressly denies acknowledgement/action/review meaning |
| `20261130000300_mon004_goal_lifecycle.sql` | Append-only goal status events | Existing patient writer guard, including permitted family writer; row lock; transition matrix; immutable events; monotonic sequence; original goal and progress preserved |

No migration was applied to a hosted database.

## Verification results

| Gate | Result |
|---|---|
| Unit and component tests | 44 files, 267 tests passed |
| Embedded PostgreSQL migrations | 82 migrations applied in disposable PostgreSQL 17.12 |
| pgTAP | 30 suites, 738 assertions passed |
| MON-004 database assertions | 48 assertions passed, comprising 20 capability and 28 behaviour checks |
| Concurrent operations | 3 of 3 passed: plan confirmation, message read, goal transition |
| Migration rollback | 3 of 3 passed; original goal and progress tables preserved |
| Browser automation | 14 of 14 synthetic desktop/mobile cases passed |
| Automated accessibility | No serious axe violations in the 14 browser cases |
| Layout | No horizontal overflow at tested 390, 1440 and 1000 pixel viewports |
| Keyboard automation | Focusable controls enumerated in every browser case |
| TypeScript | Passed |
| Production build | Passed |
| Repository quality gate | Passed for 1,174 tracked files before final evidence files |
| Security scan | Passed for source, secret patterns, Goal D and Goal D3 tables |
| Production dependency audit | No known vulnerabilities |
| External delivery | Not used |
| Hosted writes | None |

### Coverage instrumentation correction

The invalid 0/0 result was caused by the broad `test/**` exclusion matching the absolute checkout directory name `monitor-communication-test`. Removing only that exclusion restored V8 collection. All thresholds remain unchanged and passed: 48.15 percent statements, 38.64 percent branches, 37.36 percent functions and 58.57 percent lines. All 44 test files and 267 tests passed during collection. See `MON_004_COVERAGE_RESULT.json`.

### Accessibility limits

Axe, semantics, focus enumeration, 390 px reflow and overflow checks were automated. Manual NVDA, 200 percent zoom, 320 px reflow, touch-target inspection and representative-user cognitive accessibility testing were not executed. No WCAG conformance claim is made.

## Scenario reconciliation

Detailed results are in `MON_004_SCENARIO_RESULTS.csv`. S19 and S24 have complete local application/database evidence. S11 has complete derivation evidence. S10 has representative long-history browser evidence at the tested viewports but not the required 320 px or 200 percent manual checks. Other scenarios are Partial or Not tested where the exact approved fixture, hosted service behaviour, or human observation was unavailable. Local fixture and component evidence is not counted as hosted acceptance.

## UX and value reconciliation

- `MON_004_UX_CHECKLIST_MAPPING.csv` maps all 44 permanent checks to observed evidence.
- `MON_004_USER_VALUE_TASKS.csv` retains all 15 tasks as Not tested because they require owner, clinician, family or assistive-technology participation.
- `MON_004_ELEMENT_LEDGER.csv` records the kept, removed, merged and disclosed elements for every changed screen family.
- The browser evidence is in `docs/screenshots/mon-004/` and `output/mon-004/story-first-browser-verification.json`.

## Functional preservation

- Validated questionnaire wording, response scales and scoring were not changed.
- Growth calculations and physical-monitoring rules were not changed.
- Report generation, approval, immutable artifacts, versioning and family sharing semantics were not changed.
- Existing teacher-result visibility and role checks were not changed.
- Governed notices were not changed.
- Existing instrument and integration restrictions remain unchanged.
- Feature flag off restores the pre-MON-004 interface routes. The new database tables are additive and do not alter existing records.
- No curated synthetic patient record was written.

## Canonical benchmark

The 269-requirement canonical benchmark is preserved. The already approved WP0 evidence change for 10.18 remains:

- Verified: 197
- Partial: 34
- Not started: 1
- Decision required: 2
- Deferred: 2
- Blocked: 0
- Excluded: 33

MON-004 local implementation does not upgrade any further canonical status. The 33 exclusions, two deferrals and all canonical identifiers remain unchanged. The source reconciliation remains `docs/reports/GOAL_E1_BENCHMARK_RECONCILIATION.csv`; the one accepted pre-implementation delta is recorded in `MON_004_BENCHMARK_DELTA.csv`.

## Rollback

1. Keep `VITE_THREAD_CHAPTERS` absent or false to restore the prior interface.
2. After any hosted write, use forward-only containment: revoke affected RPC execution and preserve all tables, records and audit events.
3. Never drop `personalised_goal_status_events` or its audit history after hosted lifecycle events exist.
4. Destructive function and table removal is permitted only in the disposable rollback rehearsal.
5. Do not alter `personalised_goals`, `goal_progress`, approved reports or curated records.
6. Follow `MON_004_MIGRATION_ROLLBACK_PLAN.md` for operational rollback.

## Remaining risks and decisions

1. The candidate has no hosted service evidence. A separately authorised isolated deployment, migration and 81-row live verification are required.
2. Human usability and cognitive-accessibility tasks remain outstanding.
3. Manual screen-reader and zoom evidence remains outstanding.
4. The coverage collector is corrected without weakening thresholds. Future runs must retain the corrected exclusion and the existing thresholds.
5. Reviewer provisioning is implemented but not executed because this assignment prohibits hosted writes.
6. The existing large `fontkit` production chunk remains a Vite advisory. It is pre-existing and does not block this local candidate.

## Recommended next approval

Authorise an isolated synthetic candidate deployment with the flag enabled, the three migrations applied in order, a pre-deployment backup, the 81 live-verification rows, reviewer provisioning against dedicated QA accounts, manual accessibility passes, and product-owner walkthrough. Do not connect it to the primary environment until independent acceptance is complete.
