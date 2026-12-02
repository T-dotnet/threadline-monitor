# Phase 0: current application compared with Review v5

2 December 2026. This is a source and interface baseline, not clinical or release acceptance.

## What was checked

All 44 canonical v5 issue groups have a current disposition in [the comparison matrix](v5-current-app-matrix.csv). The original facet types and evidence limits are retained.

| Current disposition | Groups |
| --- | ---: |
| Fresh supporting live evidence, bounded to the tested facet | 29 |
| Source condition retained; required live state not exercised | 13 |
| Partially improved; retrieval weakness remains | 1 |
| Access recovered and currently working | 1 |

The live checks covered clinician Home, client retrieval, the Anika practice record, Overview, Story, Care, the plan editor, contextual recording, Evidence, review history, Sharing, keyboard focus, a 390 by 844 mobile viewport, family Home, the weekly task path, note entry composition and Help. No new questionnaire was available on the practice record for the unanswered, missing-response or resume cases. No new clinical record, plan change, questionnaire request, review approval, share or permission change was submitted.

Signing in and refreshing are not guaranteed read-only database operations: the owning application source registers sessions and runs scheduling RPCs. The inspection therefore does not establish an immutable live-data snapshot.

## Environment and drift

- Canonical v5 source: `1a01761b1473b67af1eb08d7fce609b4a707a883`.
- Current candidate source: `79b242f77feacdf115b378bc5f65d9a2d17b7240`, on `mon-015-release-corrections` and the supplied `ux-dan-experience-redesign` branch when inspected.
- The current candidate is 13 commits ahead of the v5 source. Changes include instruments, family loading, authentication and reports. That does not establish that the 44 UX findings are resolved.
- Live observation target: `threadline-monitor-integration.oliver-136.workers.dev`. Both the integration app and dedicated UX preview exposed the same main module, `index-DrTK5UHg.js`. The dedicated preview was separately signed into as clinician.
- Exact source-to-deployment parity remains unverified. A local baseline build generated a different module name, which may reflect build or environment differences and does not prove stale deployment.
- The integration health endpoint reported healthy runtime configuration, reachable database and `synthetic-only` data mode.
- The historical frozen demonstrator, curated records, protected tags and deployed Worker were not changed.

## Findings that determine the IA

Care needs a useful starting point and topic-specific destinations. Clinical information and services currently lead with the same mixed medication content. A long, equally weighted mobile menu precedes the selected content. The plan's saved stage is hidden and its editor also appears in Evidence. Clinical coverage is presented as many status pills beside a generic form with an unclear connection to those labels.

The record needs separate purposes: Overview for the current situation, Story for dated contributions including the current chapter, Care for plans and recorded care, Evidence for requests and measurement/source material, Reviews for the review workflow and history, and Sharing for collaboration and access. This is a proposed structure to implement and test, not representative-user validation.

Home needs to expose work rather than require interpretation of general record destinations. Start review currently reaches Overview. Family Home names a weekly task without reaching its editor, counts extra tasks without exposing them, and presents a strength more prominently than the child's identity. Goal editors can make summary pages grow indefinitely. A message acknowledgement is distinct from opening and reading its body.

Interaction foundations matter before broader implementation. The observation sheet's visible modal boundary does not contain keyboard focus in the baseline. Menus remain open. Required fields and narrative space are inconsistent. Dirty closure can discard entries and the save path accepts later edits outside the submitted payload. More serious write acknowledgement and refresh ambiguity remain in the data layer and require an engineering contract, beyond this frontend-only assignment.

## Baseline technical checks

The unchanged candidate passed 288 tests in 49 Vitest files, the repository's one Phase 0 Node test, its Phase 0 validator, TypeScript and production build. Node 26 required `NODE_OPTIONS=--no-experimental-webstorage` to avoid its experimental localStorage conflicting with the test setup. The suite's synthetic localhost HTTP test server required local server access. No live write harness or database test was run.

The build retains a warning for the lazy PDF font engine chunk exceeding 500 kB. This is not a measurement of initial-page transfer or interaction performance. Existing tests do not establish v5 UX acceptance.

## Capability, governance and strategic boundaries

The feature-register delta for the baseline audit is zero. Existing account approval, suspension, password recovery, legal and policy gates, administration, invitations, external respondents, imports, exports, source attribution and report governance remain required capabilities. Their existing register statuses are not re-certified by this audit. The UX implementation needs its own preservation and verification record.

- **Story First:** keep identity, strengths, current contributions and earlier history findable, with dates and source context.
- **Radical Simplicity:** give pages clear jobs, keep summaries bounded and disclose detail on request. Navigation counts and time targets remain evaluation heuristics.
- **Embedded Science:** preserve instrument, scoring, missingness, compatible-series and provenance boundaries. Clarify displayed facts without adding interpretation.
- **Seamless Thread:** restore browser location and return context; retain narrative and goal history. Product connection does not imply clinical oversight.
- **Connected Ecosystem:** retain existing connection and consent controls and independent operation. No new integration, supported interface or partner endorsement is claimed.

No research participant data, real patient information, instrument wording or external application assets were introduced. No new clinical-content approval, SNAP-5 scoring, clinical recommendation, interoperability capability, database migration, security policy, deployment or release authority follows from this phase. The benchmark denominator and clinical governance records are unchanged.

## Remaining dependencies and decisions

The current environment configuration has not been supplied. A local ignored `.env.local` path was prepared, with blank values. The visible local app is an explicitly labelled, in-memory synthetic UX sandbox using the actual edited components. It cannot establish authenticated backend behaviour or durable persistence.

A fresh read of the UX Principles and Acceptance Framework returned 403. The original Clinical Product Brochure metadata returned 404. The separate current style guide was not recovered; implementation uses the incumbent Threadline tokens and approved shared components, with the supplied scope and retained value-proposition pillars. Document access remains a dependency, not a reason to stop safe frontend work.

The following still need controlled isolated end-to-end verification: exact family task identity and resume, questionnaire date/missing-response persistence, same-day ordering, simultaneous scheduled and one-off requests, unknown write outcomes and refresh recovery, report sharing/revocation and the complete care cycle. Clinical expert feedback from Dave and Mel, representative-user findability checks, physical-device and assistive-technology checks remain pending.

No new approval is required for the owner-authorised branch UX work. Clinical-content, database, security, production publishing and release decisions stay with their owners. The next reviewable delivery is a frontend draft PR with per-finding coverage and explicit outstanding work.

## Evidence and provenance

Raw baseline screenshots, DOM observations, keyboard/style measurements and check manifests are retained in the local review workspace under `rebuild-plan/phase-0/evidence`. The matrix names the corresponding capture IDs. Raw captures and restricted clinical materials are not included in the application PR. The canonical [Review v5](https://threadline-experience-audit.lagpostadi.chatgpt.site/) remains unchanged.

The baseline and UX decisions are new review work grounded in the existing Monitor source. No source, assets or data were copied from another Threadline repository or from Yonder. The authorised implementation decisions and provenance additions are recorded separately in the branch governance log.
