# Goal D3B test results

Date: 28 November 2026

## Genuine integration

| Suite | Result | Evidence |
| --- | ---: | --- |
| Direct SNAP-5 to Monitor synthetic journey | 32 of 32 passed | Actual SNAP-5 Worker and database, actual Monitor Worker module and database |
| Hosted partner signature replay | Passed | First request 200, replay 409 |
| Wrong signature | Passed | HTTP 401 |
| Concurrent clinician-request redemption | Passed | Two safe 201 responses, one persistent invitation |
| Identity mismatch | Passed | Establishment refused before linking |
| Duplicate sync | Passed | Received-item count remained one |
| Informant separation | Passed | Parent and teacher retained separately |
| Approve-each | Passed | Pending until family approval, then synchronised |
| Grant narrowing and expansion | Passed | Immutable versions 3 and 4, eligible history released only after expansion |
| Retry and recovery | Passed | One controlled failure followed by one recovered commit |
| Withdrawal | Passed | Received record withdrawn with provenance retained |
| Disconnection and reconnection | Passed | Disconnected source propagated, new connection established |
| Authority withdrawal | Passed | Source emitted suspension and withdrawal; receiver status became `suspended_authority` |
| Provisional baseline safeguard | Passed | Incompatible unscored evidence rejected |

The acceptance harness deliberately sent one invalid application token. The resulting PostgREST 401 diagnostic is expected and supports the unauthorised-access check.

## Application and build gates

| Repository | Gate | Result |
| --- | --- | --- |
| Monitor | Vitest | 33 files, 214 tests passed |
| Monitor | TypeScript and production build | Passed |
| Monitor | Security check | 82 source files, tracked-secret patterns, 11 Goal D tables and 11 Goal D3 tables passed |
| Monitor | Production dependency audit | No known vulnerabilities |
| SNAP-5 | Node test runner | 88 tests passed |
| SNAP-5 | TypeScript and production build | Passed |
| SNAP-5 | D3 security check | 201 files and 7 Thread tables passed |
| SNAP-5 | Production dependency audit | No known vulnerabilities |

SNAP-5's build emitted a non-fatal local Wrangler log-file `EPERM` diagnostic, then completed both Worker and client builds with exit code 0. It did not affect build artifacts or deployed services.

## Database verification

### Monitor

- PostgreSQL 17.12 embedded native.
- 57 cumulative migrations applied.
- 15 D3B structural assertions passed.
- 24 pgTAP suites passed.
- 629 pgTAP assertions passed.
- Includes the previously outstanding cumulative Goal D2.1 suite.
- pgTAP 1.3.3 source checksum: `7be61f3cacc0e85547eae17a4829438029d149e05a1b2cacb7f2727c46326bd6`.
- Hosted migration ledger matches local through `20261128001000`.

### SNAP-5

- PostgreSQL 17.12 embedded native.
- 24 cumulative migrations applied.
- 12 structural assertions passed.
- Concurrent redemption passed with one issued invitation and deterministic replay.
- 11 behavioural assertions passed.
- Hosted migration ledger matches local through `20261128000500`.

## Permissions and isolation

- Monitor and SNAP-5 application roots and protected APIs return HTTP 401 anonymously.
- Monitor `robots.txt` returns HTTP 200.
- Partner nonce tables are inaccessible to application users.
- Source Thread functions remain service-only.
- Receiver control functions remain service-only.
- RLS remains enabled on connection, evidence and document records.
- No service-role table access was added beyond the narrow Monitor connection-cursor read required by the scheduled Worker.
- The direct read of SNAP-5 export-permission metadata by the acceptance process was refused with HTTP 403 as designed. Permission enforcement was instead verified from the immutable transferred snapshot and native database tests.

## Accessibility

Automated accessibility foundations and cumulative application tests passed. Browser regression checks confirmed usable family Settings and clinician Home views. Formal manual screen-reader, keyboard, contrast and mobile acceptance remains an external review dependency and is not represented as complete.

## Not executed as genuine acceptance

- Navigator-dependent scenarios.
- All-three-product journeys.
- Authoritative SNAP-5 score or compatible-series confirmation.
- Real document transfer.
- Live clinical information.
- External communication delivery.
- A 45-day elapsed-time hosted outage. Recovery and no-loss mechanics remain fixture and database verified.
- Formal penetration testing or independent security assurance.
