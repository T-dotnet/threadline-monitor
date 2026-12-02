# Goal D test results

Date: 27 November 2026

## Isolated database verification

- PostgreSQL: 16.11
- migrations applied: 44
- pgTAP suites: 20
- assertions: 497
- Goal D assertions: 72
- result: pass

Goal D assertions cover organisation lifecycle, explicit patient authority, invitation scope, safe operational events, support access, governance locks, session revocation, health and recovery persistence, correction scope, anonymous denial and offboarding audit behaviour.

Machine-readable evidence: `output/goal-d/database-tests.json`.

## Backup and restoration

- backup format: PostgreSQL custom format
- checksum: `8c1c6378a669e7990bb276347014850272949de0446c062e667a9113815b694e`
- restoration assertions: 15
- restored migrations: 44
- restored tables: 100
- restored RLS tables: 100
- restored policies: 99
- restored audit records: 2
- restored approved report artifacts: 1
- result: pass

Machine-readable evidence: `output/goal-d/backup-restoration.json`.

## Application and repository verification

- Vitest files: 28 passed
- Vitest tests: 155 passed
- statements: 50.02%
- branches: 39.35%
- functions: 35.86%
- lines: 61.23%
- TypeScript: pass
- production build: pass
- local security gate: pass across 73 source files and 11 Goal D RLS tables
- production dependency audit: no known vulnerabilities
- Phase 0 validation: pass
- Phase 0 Node test: 1 passed
- repository quality gate: pass across 619 tracked files
- `git diff --check`: pass

Coverage remains above the enforced repository thresholds. The new Goal D domain module achieved 86.20% statements, 70.90% branches, 95% functions and 100% lines. No material cumulative coverage reduction was identified.

The build retains a 711.14 kB lazy `fontkit` chunk warning. Report libraries and font support are dynamically imported and do not load in the default application shell. The warning was not suppressed and approved report typography was not reduced.

## Assurance boundaries

No deployed environment was changed or tested. No external communication, identity-provider exchange, monitoring transmission, payment, destructive retention or live partner request occurred.
