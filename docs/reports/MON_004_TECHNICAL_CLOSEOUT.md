# MON-004 technical closeout and deployment readiness

Date: 30 November 2026

Status: Local implementation and verification complete. Isolated hosted deployment is not authorised and has not occurred.

## Exact change boundary

The approved starting commit is `3d6e151ed1684e85ecfff0127c04c0a52e7545dd`. The last implementation evidence commit before this closeout is `5f9f63a75f4b01ead537995d47f80e549ba6abe8` on `mon-004-r2-2`. This closeout adds one further verification and planning commit without changing the hosted environment.

The exact comparison command is:

```text
git diff --stat 3d6e151ed1684e85ecfff0127c04c0a52e7545dd..mon-004-r2-2
```

At closeout publication that comparison contains 66 changed paths, 2,866 text insertions, 25 text deletions and 14 added PNG evidence files. It includes five MON-004 commits only:

1. `140bae5` establishes feature foundations.
2. `df21deb` implements the R2.2 application candidate.
3. `9dd3fda` records verification evidence.
4. `5f9f63a` clarifies the review boundary.
5. The closeout commit corrects coverage collection and publishes deployment-readiness evidence.

The changed paths are grouped as follows:

| Group | Scope |
|---|---|
| Runtime interface | Feature-flag selectors, clinician and family homes, patient workspace, record sheets, goals, measurement plans, structured review presentation and language corrections |
| Domain and state | Thread chapter derivations, goal compatibility, review wording, additive state shapes and feature flag |
| Database | Three additive migrations and two pgTAP suites |
| Provisioning | Paired clinician and family reviewer provisioning, reset rebinding and runbook |
| Verification | Unit and component tests, browser harness, concurrency harness, rollback rehearsal and package scripts |
| Evidence | Reports, registers, JSON results and 14 synthetic screenshots |

`MON_004_CHANGED_FILE_REGISTER.csv` lists the 33 implementation and verification source paths from the implementation checkpoint. The remaining 33 paths are generated reports, closeout plans, JSON evidence, screenshots and the one-line coverage configuration correction. No file outside this exact comparison is part of MON-004.

## Clean draft PR review structure

A draft PR against current `main` is not recommended because it exposes 39 historical commits and 577 files. No existing branch should be rebased, merged or rewritten merely to make the review smaller.

The clean, non-destructive review structure is:

1. Create a temporary remote branch named `review/mon-004-base-3d6e151` that points exactly to `3d6e151ed1684e85ecfff0127c04c0a52e7545dd`.
2. Open a draft PR with base `review/mon-004-base-3d6e151` and head `mon-004-r2-2`.
3. Use the four existing commits as review checkpoints rather than squashing them.
4. Link this closeout, the migration rollback plan, the 24-scenario reconciliation and the 81-row hosted plan in the PR description.
5. Do not merge that review PR. After approval, close it and perform integration through a separately authorised consolidation change against the then-current implementation base.
6. Delete only the temporary review base after the review record is retained. The implementation branch and historical freeze tags remain unchanged.

Until a temporary review base is authorised, the exact read-only comparison is:

https://github.com/Threadline-Org/threadline-monitor/compare/3d6e151ed1684e85ecfff0127c04c0a52e7545dd...mon-004-r2-2

## Coverage correction

The 0/0 result was caused by the coverage exclusion `test/**`. Vitest evaluates coverage globs against absolute paths with substring matching, and this checkout directory is named `monitor-communication-test`. The broad exclusion therefore matched the repository directory itself and removed every source file from the report.

The correction removes only `test/**` from `coverage.exclude`. Vitest already excludes configured test files and setup files. The V8 provider remains in use and the thresholds remain unchanged:

- Statements: 46 percent.
- Branches: 34 percent.
- Functions: 32 percent.
- Lines: 57 percent.

The corrected result is:

| Metric | Covered | Total | Result | Threshold |
|---|---:|---:|---:|---:|
| Statements | 3,209 | 6,664 | 48.15 percent | 46 percent |
| Branches | 2,524 | 6,532 | 38.64 percent | 34 percent |
| Functions | 862 | 2,307 | 37.36 percent | 32 percent |
| Lines | 2,500 | 4,268 | 58.57 percent | 57 percent |

All 44 test files and 267 tests passed during the corrected collection. The thresholds were not reduced, bypassed or conditionally disabled.

## Scenario reconciliation

`MON_004_SCENARIO_RECONCILIATION.csv` is the authoritative 24-row position for this closeout.

- Three scenarios passed the complete local boundary: S11, S19 and S24.
- Eleven scenarios have partial local evidence: S01, S02, S03, S06, S08, S10, S12, S13, S14, S20 and S23.
- Ten exact scenario fixtures have not yet been executed: S04, S05, S07, S09, S15, S16, S17, S18, S21 and S22.
- All 24 still require at least one isolated hosted confirmation. Local evidence is not represented as hosted acceptance.

## Migration rollback boundary

The detailed strategy is in `MON_004_MIGRATION_ROLLBACK_PLAN.md`. The key distinction is:

- A destructive down rehearsal is permitted only on a disposable database containing synthetic test fixtures.
- An operational rollback after hosted writes is a forward-only containment operation. Disable the feature flag, revoke write RPC execution, preserve the three capabilities and their data, and correct forward.
- `personalised_goal_status_events` and the matching `personalised_goal_status_changed` audit records must never be dropped after any hosted event has been written.

## Deployment readiness

The candidate is technically ready for a separately authorised isolated deployment if every precondition in `MON_004_ISOLATED_DEPLOYMENT_PLAN.md` passes. The plan reuses the independent integration Worker configuration and an explicitly confirmed Sydney synthetic Supabase project. It does not connect to the primary Monitor environment.

Expected incremental cost is zero if those retained isolated resources and current account allowances are reused. Deployment must stop before creating a resource, enabling a paid feature or changing a plan that would add cost.

## Hosted acceptance preparation

- `MON_004_HOSTED_VERIFICATION_PLAN.csv` contains exactly 81 verification rows.
- `MON_004_REVIEWER_PROVISIONING_TEST_PLAN.md` defines paired account, practice, patient, isolation, reset and audit verification.
- The feature flag must initially be false, then enabled only on the isolated Worker after database and flag-off smoke checks pass.
- Communications remain synthetic-only and all records remain synthetic.

## Stop conditions

Stop the deployment or verification run immediately if any of the following occurs:

1. The target project or Worker cannot be positively identified as isolated from the primary Monitor environment.
2. A backup or restoration check fails.
3. The migration history differs from the expected sequence.
4. Any migration or RLS assertion fails.
5. A non-synthetic record, external-recipient path or production communication setting is detected.
6. The private gate, role boundary, curated-record protection or reviewer isolation fails.
7. An approved report artifact changes unexpectedly.
8. A cost-bearing action would be required.
9. A secret would need to be exposed in a command, report or repository file.
10. A goal status event or audit record would need to be deleted to continue.

## Decision required

Separate approval is required for the isolated deployment plan. No deployment, hosted migration, hosted write, communication, merge, branch rewrite or paid action was performed during this closeout.
