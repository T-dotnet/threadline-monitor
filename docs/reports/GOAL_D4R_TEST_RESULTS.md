# Goal D4R test results

Date: 28 November 2026

## Cumulative quality gates

| Gate | Result |
|---|---|
| Application tests | 37 files, 231 tests passed |
| Coverage | 51.44% statements, 41.21% branches, 38.83% functions, 63.19% lines; enforced thresholds passed |
| Database migrations | 58 cumulative migrations applied to disposable PostgreSQL 17.12 |
| Database tests | 25 pgTAP suites, 647 assertions passed using checksum-pinned pgTAP 1.3.3 |
| Embedded database controls | 15 privilege, RLS and integration assertions passed |
| TypeScript | `tsc --noEmit` passed |
| Production build | Vite production build passed |
| Repository quality gate | Passed for 774 tracked files |
| Security check | Passed for 90 source files, tracked-secret patterns, 11 Goal D tables and 11 Goal D3 tables |
| Production dependency audit | No known vulnerabilities |
| Phase 0 regression | Validation passed |
| Story First browser verification | 13 of 13 WREN and ESTUARY cases passed |

## Story First functional verification

- Compatible latest and previous results retain the full SWAN negative range.
- Parent and teacher contributions, individual raters, instrument versions and scoring methods remain separate.
- Family tasks include only family-audience actions and parent-response requests. A new requested questionnaire takes precedence over a secondary action.
- The family task opens the real measurement panel directly and preserves resumable questionnaire behaviour.
- Clinician Now answers the approved questions and omits empty physical-health and tolerability tiles.
- The clinician home presents patients needing factual workflow attention and removes response-rate and decorative summary tiles.
- Long request lists remain behind the existing six-item progressive disclosure.
- Existing report export, child creation and account navigation tests were updated to the Story First paths and passed.

## Browser verification

The real React components were rendered in local Chromium using isolated WREN and ESTUARY synthetic state. Each fixture was exercised at three-month, one-year and three-year history depths. Clinician views used a 1440 by 1000 desktop viewport and family views used a 390 by 844 mobile viewport.

All 13 cases had:

- no critical or serious axe violation;
- no horizontal page overflow;
- a level-one heading and meaningful question-led outline;
- sequential keyboard focus on visible controls;
- no former patient tab pattern;
- responsive chapter folding at longer history depths.

The thirteenth case opened the consolidated ESTUARY trajectory and its accessible data table on desktop. It verified the chart alternative, source labels and single treatment-context band.

Machine-readable evidence is stored at `output/goal-d4r/story-first-browser-verification.json`. Screenshots are stored at `docs/screenshots/goal-d4r/`.

This is engineering evidence only. It is not a formal accessibility-conformance claim or demonstrated human usability performance.

## Deployment verification

| Check | Result |
|---|---|
| Database change | None |
| Worker deployment | Version `60027f03-1dc4-42f5-a759-081763be3324` active at the private workers.dev origin |
| Private gate | Root and `/api/health` return HTTP 401 without access |
| Crawler control | `robots.txt` returns HTTP 200 with `Disallow: /`; protected responses return `X-Robots-Tag: noindex, nofollow` |
| Delivery control | `COMMUNICATION_MODE=synthetic` retained; no external communication sent |
| Thread controls | Thread sync and synthetic-only document mode retained |
| Custom domain | Existing Cloudflare zone-authority error 10082 remains; workers.dev deployment succeeded |

No database migration was required. The last recorded completed Sydney physical backup and prior isolated restoration evidence remain the recovery basis. Worker rollback can restore version `679a2116-839e-4bed-9745-b0999f5f4675` if required.

## Unexecuted checks

Authenticated hosted browser journeys were not executed because the private-gate and synthetic account credentials were not available to this process. No credential was rotated, bypassed or reproduced. The exact future action is to provide those existing values through the approved secure credential mechanism, then execute read-only journeys or writes only against a dedicated QA patient.

The production build retains the existing lazy report-font chunk advisory. No new runtime dependency or architecture was introduced.
