# Goal D3A test results

Date: 28 November 2026

## Executed results

| Repository | Check | Result |
| --- | --- | --- |
| Monitor | Vitest application and Worker suite | 33 files, 213 tests passed in the final run. Two additional complete repeat runs are recorded below. |
| Monitor | Production build | TypeScript check and Vite production build passed. Existing report-font chunk advisory remains. |
| Monitor | Native PostgreSQL | PostgreSQL 17.12 applied all 48 migrations. |
| Monitor | pgTAP | 24 suites, 629 assertions passed. Goal D2.1 passed 17 of 17. Goal D3 passed 54 of 54. Goal D3A passed 14 of 14. |
| Monitor | Security | Source checks, tracked-secret patterns and RLS declarations for 11 Goal D plus 11 Goal D3 tables passed. |
| Monitor | Production dependency audit | No known vulnerabilities found. |
| Monitor | Coverage gate | Passed: 50.25% statements, 40.57% branches, 37.20% functions and 61.83% lines. |
| Monitor | Phase 0 validation | Passed. |
| SNAP-5 | Node application and Worker suite | 108 tests passed. |
| SNAP-5 | Production build | TypeScript and both Worker and client production builds passed. Wrangler could not write its optional sandbox log on the first run, but build output completed with exit code 0. |
| SNAP-5 | Native PostgreSQL | PostgreSQL 17.12 applied all 11 migrations. Ten structural, privilege and replay assertions passed. |
| SNAP-5 | Database behaviour | Concurrent redemption left one issued invitation. Eight lifecycle, authority, receiver, retry, grant, approval and withdrawal checks passed. |
| SNAP-5 | Security | Tracked-secret patterns, dynamic execution patterns, seven D3 RLS tables and default privilege revocation passed. |
| SNAP-5 | Production dependency audit | No known vulnerabilities found. |

Machine-readable database results are generated under `output/goal-d3a/` and are intentionally ignored as local test output.

## Database assurance details

Monitor used official pgTAP 1.3.3 source SQL with SHA-256 `7BE61F3CACC0E85547EAE17A4829438029D149E05A1B2CACB7F2727C46326BD6`. The source archive URL and checksum are recorded in provenance. PostgreSQL was native, isolated and disposable. No hosted database was contacted.

SNAP-5 concurrent redemption exercised two independent database connections. The accepted behaviour was one current issued invitation and one replay of the same deterministic invitation token. Durable partner nonce testing accepted the first signed-request nonce and rejected the replay.

## A1 behavioural matrix

| Case | Evidence | Result |
| --- | --- | --- |
| Issue | `create_thread_request_invitation` on a completed current parent session | Passed |
| Expiry | Expired invitation preview | Passed, `gone` |
| Revoke | Parent revocation followed by preview | Passed, `gone` |
| Concurrent redemption | Two database clients and one deterministic hash | Passed, one issued invitation |
| Lost response retry | Same request and hash | Passed, same invitation with `replayed=true` |
| Wrong child | Different parent digest | Passed, `unauthorized` |
| Wrong receiver | Navigator preview of Monitor invitation | Passed, `not_found` |
| Establishment | First claim plus same-claim retry | Passed, `created` then `replayed` |

## A5 byte matrix

| Case | Result |
| --- | --- |
| Matching synthetic PDF, SHA-256, size and MIME | Accepted |
| Hash mismatch | Rejected |
| PDF MIME with non-PDF bytes | Rejected |
| EICAR test string | Rejected |
| Missing application bearer token | HTTP 401 |
| RLS-authorised private download | HTTP 200 with matching bytes and `private, no-store` |

## Accessibility evidence

Monitor's connected-product panel has automated axe coverage with colour contrast excluded because jsdom cannot calculate rendered colour. The existing Goal D operations accessibility suite also passes. SNAP-5 code checks verify named status announcements, programmatic focus, keyboard-native controls, minimum control height and reduced-motion CSS.

The following were not executed and are not claimed: screen-reader testing with representative users, rendered colour contrast, browser zoom reflow, mobile screenshots from a seeded integration environment and formal WCAG certification.

## A9 repeatability

The stabilisation is test-only. Application code and navigation timing were not changed. The final evidence set must show three consecutive complete Monitor suite passes after the fix:

| Run | Result |
| --- | --- |
| 1 | 33 files and 213 tests passed |
| 2 | 33 files and 213 tests passed |
| 3 | 33 files and 213 tests passed |

## Not executed

- Hosted migrations or RLS probes.
- Deployed Worker tests.
- Provisioned credential exchange between two running products.
- Genuine direct or Navigator-relayed cross-product acceptance.
- Real documents, real patient data or external communications.
- Penetration testing, Sonar analysis or independent accessibility certification.
