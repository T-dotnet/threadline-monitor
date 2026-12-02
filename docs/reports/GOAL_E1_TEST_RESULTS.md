# Goal E1 test results

Date: 28 November 2026

## Fixture integrity

Command: `node scripts/verify-goal-e-pack.mjs`

- Result: passed
- Checks: 32
- Manifest SHA-256: `265BF20EFC8670C51BFE0AB8307DB24FD7CE1B559094B725B2E6BB209D3356AE`
- Document fingerprints: 3 of 3 matched
- Cases: 8 isolated synthetic records
- Starting states: 21
- Acceptance scripts: 47
- Traceability rows: 384

The Python `--rebuild` generator check was not executed because the environment has no usable Python runtime. This limitation is explicit in `output/goal-e1/pack-verification.json`.

## Measurement fixture verification

Test file: `test/goal-e-fixtures.test.ts`

- 32 SWAN fixture records checked with `scoreResponses` from the production measurement engine.
- All complete records matched the expected domain scores and answered counts.
- The incomplete SWAN record was refused and no domain score was created.
- 11 WFIRS-P records were inspected.
- Ten complete records matched configured mean, total, count-rated-2-or-3 and numeric answered-count outputs.
- The one blank record was refused under approved outcome A.
- No blank was treated as zero or not applicable.

## Application tests

- Test files: 38 passed
- Tests: 235 passed
- Failures: 0
- Duration: 66.33 seconds for the recorded pre-release run

## Database tests

- Engine: PostgreSQL 17.12 embedded native
- Migrations applied: 58
- pgTAP source: official 1.3.3
- pgTAP source SHA-256: `7BE61F3CACC0E85547EAE17A4829438029D149E05A1B2CACB7F2727C46326BD6`
- pgTAP suites: 25 passed
- pgTAP assertions: 647 passed
- Embedded control assertions: 15 passed
- Hosted database contacted: no

## Browser acceptance

Command: `node scripts/verify-goal-e1-browser.mjs`

- Browser: local Google Chrome through DevTools Protocol
- Cases: 11 passed
- Roles: clinician, family and administrator
- Goal E cases: Priya, Anika, Noah and Kai
- Desktop and mobile: covered
- Critical or serious axe findings after remediation: 0
- Horizontal overflow: 0 cases
- Console errors: 0
- Keyboard focus observed: all cases
- Human usability claim: none
- Formal accessibility conformance claim: none

Machine-readable evidence: `output/goal-e1/browser-acceptance.json`.

## Security, quality and build

- Repository quality gate: passed.
- Security scan: passed for 90 source files, tracked-secret patterns and governed tables.
- Coverage enforcement: passed.
- Statements: 51.47%.
- Branches: 41.24%.
- Functions: 38.88%.
- Lines: 63.20%.
- TypeScript: passed after correction of a test-only state-key notation defect found by the first gate run.
- Production build: passed.
- Production bundle advisory: `fontkit.es` remains above 500 kB. It is an existing lazy report-generation dependency and is not loaded into the default Story First route.
- Dependency audit, Phase 0 validation and post-deployment controls are repeated in the final gate.

## Hosted and ecosystem checks not executed

- Authenticated hosted clinician, family and administrator journeys: credentials unavailable to the test process.
- Fresh 32-check SNAP-5 to Monitor L2 rerun: secure environment variables unavailable.
- Navigator journeys: Navigator approval and safe executable environment unavailable.
- SNAP-5 L3: authoritative definition, scoring and licence unavailable.
- Human E-01 to E-03 timing and task study: participants not supplied.
- Clinical components of 15 scripts: clinical advisors not appointed for this acceptance.

## Post-deployment controls

- Implementation commit: `1ef2e0e80b5160280bdd2d6f155f2be6de2844d2`.
- Worker version: `1b893961-b77e-4f21-84b3-b99dc3214e58`.
- Unauthenticated root: `401 Unauthorized`.
- Unauthenticated `/api/health`: `401 Unauthorized`.
- `robots.txt`: `Disallow: /`.
- `X-Robots-Tag`: `noindex, nofollow`.
- Worker communication mode: `synthetic`.
- Custom domain: not activated because Cloudflare zone inference remains unresolved.

The prior 32 of 32 direct SNAP-5 to Monitor evidence remains in `docs/reports/GOAL_D3B_LIVE_ACCEPTANCE.json`. It was not relabelled as a fresh Goal E1 run.
