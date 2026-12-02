# Goal D4R completion report

Date: 28 November 2026

## Executive outcome

Goal D4R is implemented, cumulatively verified and deployed to the existing private synthetic Monitor environment. Option B now replaces the former data-type-centred patient tabs for clinicians and families. The default experience is Story First, while every governed clinical, evidence, sharing and report capability remains accessible through progressive disclosure.

Worker version `60027f03-1dc4-42f5-a759-081763be3324` is active at `https://threadline-monitor-private.oliver-136.workers.dev`.

Implementation commit: `d6d1cb9`

## Implemented experience

### Clinicians

- The patient record opens on a concise Now chapter.
- The default questions are how the child is doing, what changed, what needs attention, what the team is working towards and what is happening in the child's life.
- Latest results sit beside the previous compatible result, with negative SWAN values preserved.
- Earlier history folds into month chapters and then year disclosures.
- Detailed measurements, treatment, physical health, sleep, tolerability, goals, evidence, reviews, care team, sharing, reports and export remain accessible through four contextual controls.
- Clinician home now shows children needing factual workflow attention instead of response-rate and summary statistics.

### Families

- The family home is a distinct child-story experience, not a reduced clinician screen.
- One relevant family task is prioritised, and newly requested parent questionnaires open the real measurement workflow directly.
- Everyday observations can be added from the story.
- Goals, strengths, observations, sharing, independent monitoring and clinician-connected care remain supported.
- Clinician-only actions and child-confidential clinical contributions do not appear.
- Required safety wording and the independent-monitoring boundary remain visible.

### Shared evidence and measurement improvements

- Compatible series share a time axis, while informants, individual raters, versions and methods retain distinct labels, line styles and an accessible table.
- One treatment-context band provides dates and facts without causal inference.
- Missing responses are not plotted or treated as zero.
- Empty physical-health and tolerability tiles are omitted from the default picture.
- Existing concise clinical review preparation remains source-linked and accessible from the Now chapter.

## Defects resolved

1. Family Due now could expose a secondary action before a newly requested parent questionnaire. The open-request filter now includes the actual `requested` state and remains parent-only.
2. The same family observations could appear in both What changed and life context. The categories are now non-duplicating.
3. Empty physical-health and tolerability tiles added default-screen noise. They now appear only when a record exists.
4. Long measurement request lists temporarily lost their six-item disclosure after the workspace replacement. The existing Show all and Show fewer behaviour is restored in the measurement panel.

## Capability preservation

The 25-row feature-preservation register verifies the relocation and regression evidence for measurement collection, history, baselines, imports, treatment, physical health, sleep, tolerability, goals, observations, review, care team, consent, Connected Products, reports, export, documents and all D4C functions.

No database schema, RLS policy, role permission, instrument content, scoring method, external transport or cross-product contract changed.

## Five strategic pillars

- Story First: the child and current story organise the record.
- Radical Simplicity: default questions, one relevant family task, omitted empty content, folded history and contextual depth replace module-first navigation.
- Embedded Science: methodology, original responses, provenance, limitations and accessible chart data remain available at the point of care.
- Seamless Thread: the Living Line and chapters preserve source-attributed continuity without creating a severity or completeness score.
- Connected Ecosystem: Connected Products and existing D3 contracts remain intact, governed and optional. External interoperability remains independently staged.

## Verification

- 37 test files and 231 application tests passed.
- Coverage enforcement passed at 51.44% statements, 41.21% branches, 38.83% functions and 63.19% lines.
- 58 migrations, 25 pgTAP suites, 647 assertions and 15 embedded privilege and integration controls passed on disposable PostgreSQL 17.12.
- TypeScript, production build, security checks, Phase 0 validation and production dependency audit passed.
- Thirteen real local Chromium cases passed for WREN and ESTUARY at three-month, one-year and three-year depths across clinician desktop, family mobile and expanded evidence layouts.

The checks are engineering evidence, not formal accessibility certification or demonstrated human usability performance.

## Benchmark reconciliation

The canonical 269-row register remains unchanged:

- 196 Verified
- 34 Partial
- 1 Not started
- 2 Decision required
- 2 Deferred
- 1 Blocked
- 33 Excluded

Goal D4R is reconciled in the separate simplicity acceptance register. No canonical status was inflated by design implementation alone.

## Deployment and restrictions

The Worker deployed successfully with the private gate, no-index controls, `COMMUNICATION_MODE=synthetic`, existing Thread sync, synthetic-only documents and instrument activation restrictions unchanged. Root and health endpoints return HTTP 401 without gate access. `robots.txt` blocks crawling. No external communication was sent and no additional charge was incurred.

The known custom-domain zone-authority error remains. Authenticated hosted browser verification was not executed because credentials were unavailable. Goal E, Navigator changes, SNAP-5 changes, I-01 to I-03, expert engagement and real clinical use remain outside Goal D4R.

## Evidence

- `docs/reports/GOAL_D4R_TEST_RESULTS.md`
- `docs/reports/GOAL_D4R_FEATURE_PRESERVATION_REGISTER.csv`
- `docs/reports/GOAL_D4R_SIMPLICITY_ACCEPTANCE_REGISTER.csv`
- `docs/reports/GOAL_D4R_OUTSTANDING_ACTIONS.md`
- `docs/simplicity/PRODUCT_SIMPLICITY_ACCEPTANCE_CONTRACT.md`
- `output/goal-d4r/story-first-browser-verification.json`
- `docs/screenshots/goal-d4r/`

Decisions D-232 through D-238 and the reference and IP provenance registers record the permanent product position.
