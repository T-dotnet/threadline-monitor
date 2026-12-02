# MON-004 final engineering verification

Date: 30 November 2026

Branch: `mon-004-r2-2`

Starting candidate: `58620cda87b812183a4496febb8afc77d6863d69`
Environment: retained isolated Sydney synthetic evaluation environment

## Outcome

The RP15 defect is resolved. Repeated and concurrent reviewer provisioning now reconciles the existing active workspace under a reviewer-specific transaction lock. It does not duplicate the account, practice, writable patient, practice membership, patient relationship or curated-reference relationships. Existing reviewer records remain intact and every reconciliation is audited.

The isolated application remained available throughout. Only the additive RP15 database migration was applied to the isolated database. The Worker was not redeployed because no application bundle changed. Primary Monitor, primary Supabase, Navigator, communications and curated presentation records were not changed.

MON-004 remains pending independent QA, independent UX evaluation and product-owner acceptance.

## Defect resolution

### RP15 reviewer provisioning idempotency

- The original one-time provisioning function is retained as a private creation primitive.
- A governed wrapper serialises calls by reviewer, returns an existing active workspace when present and repairs only required active relationships.
- Direct authenticated access to the one-time primitive is revoked.
- The management script creates a paired family relationship only when it is absent, revoked or inconsistent. An unchanged relationship is neither rewritten nor re-audited.
- A 14-assertion pgTAP suite covers identifiers, counts, retained records, audit events and privileges.
- Two concurrent service calls against the isolated hosted database returned identical workspace, practice and writable-patient identifiers and left one active workspace.

## Verification results

| Area | Result | Evidence |
|---|---|---|
| Application and security regression | Passed | 44 test files, 267 tests, enforced coverage, TypeScript, production build, security checks and Phase 0 validation |
| Cumulative database verification | Passed | Embedded PostgreSQL 17.12, 83 migrations, 31 pgTAP suites, 752 assertions |
| Database concurrency | Passed | Four concurrent-operation groups, including reviewer provisioning |
| RP15 hosted sequential rerun | Passed | Same workspace, practice and writable patient; retained goal present |
| RP15 hosted concurrent rerun | Passed | Two calls reconciled one active workspace without an external invitation |
| Zero, one and fifty clients | Passed technically | Dedicated hosted accounts rendered exact counts |
| Pending clinician | Passed | Approval-pending view, no patient functionality |
| Administrator | Passed | Governed administration sections available without implicit patient access |
| Controlled failed save | Passed technically | Offline save reported failure, retained field value and succeeded on retry |
| Dynamic review configurations | Passed | Seven, eight and unknown-section hosted fixtures rendered correctly |
| Feature flag false | Passed technically | Local production build against the isolated synthetic service restored the previous clinician and family interfaces |
| Forward containment | Passed locally | Mutation privileges were removed in disposable PostgreSQL while goal, progress, lifecycle, message and audit tables remained, and representative history was unchanged |
| Manual screen-reader testing | Not tested | No genuine experienced screen-reader tester was available. Automated accessibility evidence is not represented as manual assistive-technology evidence. |

The production build retains the existing large `fontkit` PDF chunk advisory. This assignment introduced no new application bundle dependency or advisory.

## Registers

### 81 hosted requirements

- Passed: 54
- Partial: 16
- Not tested: 11
- Failed: 0

The remaining Not tested and Partial rows include hosted backup restoration, exact long-history and informant fixtures, some family content states, unopened-section completion, and genuine manual or participant evidence. They are not reported as passed.

### 24 representative scenarios

- Passed: 2
- Partial: 15
- Not tested: 7
- Failed: 0

S13 dynamic review templates is Passed. S14 failed-save recovery and S15 zero, one and fifty clients are Partial because their technical checks passed but the specified human recovery, ordering or perceived-performance evidence remains outstanding.

### Reviewer provisioning

- Passed: 23
- Not tested: 1
- Failed: 0

The remaining Not tested item requires an approved independent reviewer session rather than further engineering simulation.

### UX and brand-promise framework

The prior 44-row assessment remains 13 Passed and 31 Partial overall. Its technical observations were strengthened by the new edge-state screenshots, but human usability rows remain Not tested and were not upgraded.

## Restoration and operational containment

The no-cost safe approach is available through the existing disposable embedded PostgreSQL runtime. It can replay all migrations and test a forward-containment procedure without touching the retained hosted environment.

The safe operational response is:

1. Keep the last verified application bundle available.
2. Set the feature flag false in a replacement build or restore the retained flag-off Worker version.
3. Revoke authenticated execution of the affected mutation functions if containment is required.
4. Preserve all additive tables, rows, goal lifecycle events, read receipts and audit history.
5. Diagnose and prepare a forward-only corrective migration in a disposable database.
6. Verify the correction before changing isolated traffic.

Dropping the additive tables is not an operational rollback. It would destroy goal lifecycle and message-read history. Any destructive down-migration rehearsal is restricted to a disposable database with synthetic fixtures and is not authorised against the retained environment.

A full Supabase backup restoration exercise remains unexecuted. It would require a second hosted project or an approved export-and-restore target. No additional project was created and no cost was incurred.

## pgTAP dependency

The approved pgTAP 1.3.3 source already present at `tmp/pgtap-1.3.3.sql.in` was used. Its SHA-256 matched the repository-pinned value `7be61f3cacc0e85547eae17a4829438029d149e05a1b2cacb7f2727c46326bd6`. No substitute dependency was introduced.

## Environment and delivery boundaries

- Isolated application: `https://threadline-monitor-integration.oliver-136.workers.dev`
- Isolated Worker: `threadline-monitor-integration`
- Isolated Supabase project: `qsocjtbeeoosufpxgqfk`, Sydney
- Private gate: preserved
- Synthetic data only: preserved
- Communications: synthetic only
- Incremental cost: zero
- Primary deployment: unchanged
- Navigator: unchanged
- External reviewer invitations: none
- Real email or SMS: none

Dedicated technical QA credentials are stored outside Git at `C:\Users\olive\.codex\secrets\mon004-technical-qa-accounts.json`. The file must be shared with Ken only through the approved secure channel. It must not be copied into Drive, GitHub or reports.

## Remaining acceptance work

1. Ken performs the independent assignment in `MON_004_KEN_INDEPENDENT_QA_ASSIGNMENT.md`.
2. Independent UX participants complete the human tasks in the 44-point framework.
3. The product owner reviews the isolated candidate and decides acceptance.
4. If backup restoration evidence is required before acceptance, approve a no-cost local logical-export rehearsal or a separately costed hosted disposable target.

No primary deployment, merge, communication, destructive cleanup or additional infrastructure was performed.
