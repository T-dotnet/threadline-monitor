# Goal D4A test results

Date: 28 November 2026

## Monitor cumulative gates

| Gate | Result |
| --- | --- |
| Vitest | 34 files and 220 tests passed. |
| Coverage | 51.30% statements, 41.55% branches, 38.89% functions and 62.81% lines. Repository thresholds passed. |
| TypeScript | `tsc --noEmit` passed. |
| Production build | Vite production build passed. The existing report-font chunk advisory remains non-fatal. |
| Repository quality | Passed for 720 tracked files after replacing a pre-existing fixed test-database password with a runtime-generated value. |
| Security | Passed for 85 source files, tracked-secret patterns, 11 Goal D tables and 11 Goal D3 tables. |
| Dependency audit | No known production dependency vulnerabilities. |
| Phase 0 | Node boundary test and Phase 0 validation passed. |
| PostgreSQL | PostgreSQL 17.12 applied 57 migrations in an isolated disposable instance. |
| Database assertions | 15 structural and privilege assertions passed. |
| pgTAP | 24 suites and 629 assertions passed, including all 17 Goal D2.1 assertions. |
| Accessibility | D4 component and cumulative automated accessibility tests passed. Formal representative-user testing is not claimed. |

The database harness used the documented official pgTAP 1.3.3 source SQL with SHA-256 `7be61f3cacc0e85547eae17a4829438029d149e05a1b2cacb7f2727c46326bd6`.

## Browser verification

The built application was served locally and exercised with the installed Chromium browser. The browser rendered actual D4A React components with a representative synthetic state at desktop and mobile widths.

Verified views:

- family home at a mobile width;
- clinician home at a desktop width;
- Your Thread settings at a desktop width;
- Living Line sizing and responsive behaviour;
- new-information attribution and clinical-status boundaries;
- invitation identity-refusal copy;
- accessible disconnection confirmation sheet.

Screenshots:

- `docs/screenshots/goal-d4a/family-home-mobile.png`
- `docs/screenshots/goal-d4a/clinician-home-desktop.png`
- `docs/screenshots/goal-d4a/thread-settings-desktop.png`

The authenticated deployed family and clinician sessions were not re-executed because the private-gate and synthetic-account credentials were not present in the current process. This check is not marked as passed. The deployed unauthenticated gate, security headers and indexing controls were verified read-only.

## SNAP-5 regression and test-count reconciliation

Current SNAP-5 commit: `59c1a4574e0f3c871422e9ae66c101b8d4e1f6b4`.

| Gate | Result |
| --- | --- |
| Node tests | 88 passed. |
| Equivalent supported coverage run | 88 passed; 87.25% lines, 80.51% branches and 87.97% functions across the active included source. |
| Production build | TypeScript, Worker and client builds passed. Wrangler emitted its known optional local-log permission diagnostic. |
| D3 security | Passed for 201 files and seven Thread tables. |
| Dependency audit | No known production dependency vulnerabilities. |

The previous 108-test result was recorded at D3A commit `9c89afc`. Commit `041c17f` then merged D3A with the independently approved registry-only line at `d0e01b4`. That line retired the legacy SWAN questionnaire, parent API and legacy report implementation, removed tests for those deleted paths, and added registry, private-review and production-gate tests. The current 88-test total therefore covers a different and smaller active product surface. It is not presented as a numerical continuation of the 108-test suite.

The checked-in SNAP-5 coverage command contains the Node option `--test-coverage-include-all`, which is unsupported by the installed Node 24.22.3 runtime. No SNAP-5 file was changed during D4A. An equivalent supported command without that obsolete option produced the coverage result above.

## Direct integration regression

Monitor's D4A change does not modify Worker Thread routes, database migrations, partner credentials, synchronisation logic or SNAP-5. Deployment retained `THREAD_SYNC_ENABLED=true`, `THREAD_DOCUMENT_MODE=synthetic_only` and the existing independent bindings.

The credentialed 32-check Goal D3B live acceptance harness could not be re-executed because its ephemeral service credentials and three governed configuration JSON values were not retained in the current process. The prior 32 of 32 result remains historical evidence only. Static application tests, cumulative database tests and both product security suites passed, but they are not represented as a new genuine cross-product acceptance run.

## Live deployment checks

- Worker version `8833ad5f-ed0d-4f4b-9351-77ebc0c5cd0d` is active at 100%.
- The workers.dev root returns HTTP 401 without gate access.
- Security headers include HSTS, CSP, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff` and `X-Robots-Tag: noindex, nofollow`.
- `robots.txt` returns HTTP 200 with `Disallow: /`.
- `/api/health` remains behind the private gate and returns HTTP 401 without access.
- No external communication was sent.
- No database migration, secret change or recurring charge was introduced.
- The custom-domain trigger remains partially blocked because Cloudflare cannot infer the parent zone for `monitor.threadline.com.au`.

