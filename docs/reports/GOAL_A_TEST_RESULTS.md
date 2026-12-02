# Goal A test results

Date: 27 November 2026  
Implementation commit: `d389825`  
Branch: `goal-a-complete-clinical-functionality`

## Application quality gate

Command: `pnpm quality`

- Repository quality gate: passed for 557 tracked files.
- Vitest: 23 files passed, 129 tests passed.
- TypeScript: `tsc --noEmit` passed.
- Production build: passed with Vite 8.0.0.
- Coverage thresholds: passed.
- Statements: 48.72% (1,737 of 3,565).
- Branches: 37.98% (1,253 of 3,299).
- Functions: 34.90% (459 of 1,315).
- Lines: 59.61% (1,321 of 2,216).
- Production dependency audit: no known vulnerabilities.

The build retains the existing advisory for the lazy-loaded `fontkit.es` chunk. Report generation remains outside the default application route. Goal A does not add an architectural dependency that warrants further splitting.

## Database behavioural verification

The full database migration and pgTAP suite ran in an isolated local PostgreSQL 16.11 database with Supabase-compatible auth stubs and synthetic data only.

- Migrations applied: 41.
- Database test files: 17.
- Assertions: 364.
- Result: all passed.
- Goal A assertions: 15 passed.

The Goal A suite verifies:

- approved clinician and active patient relationship enforcement
- versioned policy acceptance in the fixture
- append-only clinical information recording and audit events
- explicit impairment setting validation
- answered and missing tolerability states without conversion to zero
- family denial for clinician-only information
- denial of Worker service functions to browser-authenticated roles
- service-only growth context and persistence
- exact dataset checksum and configuration provenance
- raw and derived physical values retained together
- provisional clinical-approval status retained separately from calculation verification

The machine-readable result is retained at `docs/reports/artifacts/goal-a/database-tests.json`. This local test environment is not a penetration test and does not replace an isolated deployed Supabase and Worker verification.

## Regression and repository verification

- Phase 0 repository test: passed.
- Phase 0 validation script: passed.
- Register integrity: 269 unique requirement identifiers retained.
- Goal A register rows: 37.
- Report PDF structural checks: A4, five clinician pages, two family pages, no embedded JavaScript.
- Family report separation check: clinician-only diagnosis, school and medication-response strings absent.
- Screenshot render: current clinician and family components rendered with local synthetic state and visually inspected.

No live test script, external communication, frozen patient record, frozen Supabase project or deployed Worker was used.

