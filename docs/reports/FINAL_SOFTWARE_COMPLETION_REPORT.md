# Final software completion report

Date: 29 November 2026

Starting Monitor baseline: `064d7740801db16270b7c97b1b6f1e137c29de6c`

Monitor branch: `feat/navigator-evidence-import`

Navigator branch: `feat/monitor-evidence-export`

SNAP-5 branch: `goal-d3-the-thread`

## Executive outcome

All independently achievable software completion work for the private synthetic expert-evaluation boundary is complete. The primary Monitor application remains available at `https://monitor.threadline.com.au`. The primary environment was not connected to Navigator and no branch was merged into `main`.

Phase 1 Navigator evidence transfer is implemented in isolated branches and persistent private synthetic services. The isolated Navigator preview is deployed on Vercel, protected by Vercel Authentication and connected only to the isolated Monitor Worker and isolated Sydney Supabase projects. Genuine hosted Navigator-to-Monitor acceptance passed. Genuine SNAP-5 integration regression passed. A dedicated hosted teacher journey passed automatic saving, cross-session resumption and submission. Monitor application, database, security, role-isolation, mobile, accessibility and report verification passed. Email remains operational. Australian SMS delivery remains the single provider-controlled communications gap under SMTP2GO ticket 421696.

## Delivered functionality

### Navigator to Monitor

- Two independent family consents for PDF and structured evidence transfer.
- Single-use, time-bounded transfer authorisation with HMAC request and response authentication.
- Released-assessment filtering, confidential-field minimisation and source attribution.
- Byte-identical transfer of the original Evidence Report PDF.
- Structured evidence and historical instrument definitions where available and permitted.
- Patient matching, explicit clinician confirmation, immutable source snapshots and audit records.
- Revocation, duplicate and replay prevention, concurrent request isolation and failure recovery.
- Cross-patient package and document binding enforcement.
- Feature flags disabled by default.

The final genuine hosted acceptance imported 150 structured items and one historical definition. It retained parent, teacher, child and document source identities. The 1,068,965-byte PDF matched SHA-256 `210062a3898e7c65242490babb1ebf4b4af791fac87fa41bc269821915dcfc97` before and after transfer. The final acceptance run used only the persistent Vercel Navigator preview and isolated hosted Monitor Worker. No local application process was running.

The preview has a stable Ed25519 signing key stored locally with Windows DPAPI and configured as a sensitive Vercel environment variable. Synthetic package version 3 was released through the hosted preview. Its public verification page returned HTTP 200 and reported the content address, signature and revocation checks as passing, with the package marked authentic. The private key is not present in Git, reports or the evidence archive.

### SNAP-5 to Monitor

The time-bounded partner credentials were rotated in both directions with unrelated secrets preserved. All 32 genuine checks passed against actual hosted services, including consent, connection establishment, identity mismatch rejection, concurrency, replay and signature rejection, provenance, informants, duplicate prevention, retry recovery, correction, withdrawal, revocation, reconnect, authority suspension, scope denial and incompatible baseline refusal.

### Monitor acceptance

- Clinician, family and administrator authentication and role boundaries passed.
- Independent family monitoring and Story First experiences passed.
- Dedicated teacher invitation, automatic save, resume and submission passed.
- Five approved professional reports were retrieved through the application boundary and matched their recorded bytes and checksums.
- Twenty email and eight SMS templates remain present at version 3. All SMS templates remain within one GSM-7 unit after substitution.
- The custom domain returns a private-gate 401 without credentials, HSTS, restrictive security headers and `noindex, nofollow`. `robots.txt` disallows all crawling.
- The five approved PDF artifacts rendered without clipping, overlap, broken glyphs or unreadable charts.

## Defects resolved

1. Monitor could reuse an existing evidence import across patients during duplicate lookup. A database binding guard now rejects cross-patient package and document reuse.
2. A failed import could leave a staged original PDF. Failure cleanup now removes both committed and staged paths.
3. Navigator response signatures could differ after JSON transport omitted undefined object properties. Canonical JSON now follows transport semantics.
4. Structured Navigator evidence could retain nested email addresses or private share links. Recursive confidentiality filtering now removes them.
5. The Monitor live SNAP-5 regression script referenced the sibling repository from the wrong relative location. The path is corrected.
6. The requested teacher evidence no longer depends on a curated one-way token. A separate QA fixture provides a governed, reproducible journey.

## Verification results

| Product or boundary | Result |
| --- | --- |
| Monitor Vitest | 42 files, 255 tests passed |
| Monitor TypeScript | Passed |
| Monitor production build | Passed; existing `fontkit.es` chunk advisory retained |
| Monitor database | PostgreSQL 17.12, 75 migrations, 15 structural checks, 26 pgTAP suites, 665 assertions passed |
| Monitor quality gate | Passed for 1,100 tracked files |
| Monitor security check | Passed for 93 source files, tracked secret patterns and governed tables |
| Monitor dependency audit | No known production vulnerabilities |
| Hosted Monitor browser | 17 captured checks passed; dedicated teacher save, resume and submission passed |
| Hosted report integrity | 5 of 5 artifacts byte matched |
| SNAP-5 tests | 88 of 88 passed |
| SNAP-5 database | 24 migrations, 12 structural assertions and all concurrency and behavioural checks passed |
| SNAP-5 security source check | Passed for 201 files and seven Thread tables |
| SNAP-5 dependency audit | No known production vulnerabilities |
| SNAP-5 production build | Passed |
| Navigator focused integration | 8 of 8 tests passed |
| Navigator TypeScript and build | Passed |
| Navigator full test set | 1,019 passed, 4 skipped, 10 failed plus one empty suite; three failures passed separately with the required Chrome path or timeout, while seven registry or seed-parser drift assertions and one empty suite remain pre-existing |
| Navigator to Monitor acceptance | 6 of 6 groups passed using the persistent Vercel Navigator preview and isolated hosted Monitor Worker |
| SNAP-5 to Monitor acceptance | 32 of 32 checks passed using actual hosted services |

The SNAP-5 hosted SAT-21 denial harness remains unexecuted because it requires a separately exported hosted SQL catalogue. The catalogue cannot be obtained through the public API and no database credential was introduced solely for that check. Its unit coverage passed within the 88-test suite, and the database, RLS and source security suites passed. This is recorded as unexecuted, not passed.

## Versions and branches

| Item | Identifier |
| --- | --- |
| Primary Monitor URL | `https://monitor.threadline.com.au` |
| Primary Monitor Worker | `70f3c792-162e-4201-ab9d-0352292a6265` |
| Primary Monitor rollback Worker | `abd2bca4-6eae-470b-b7a2-bfb1fe6c2a21` |
| SNAP-5 Worker | `0c97aa5a-e034-4f83-9b63-af73cc2c1742` |
| SNAP-5 rollback Worker | `dd99e13f-df97-44dd-8295-fa4c0ed95886` |
| Isolated Navigator integration Monitor Worker | `841798b5-daa1-4608-920d-14c81f08660e` |
| Private Navigator preview | `https://threadline-navigator-integration.vercel.app` |
| Navigator Vercel deployment | `dpl_HxEaTf48bYvfFDELTBim4QnEbjfF` |
| Navigator Vercel project | `threadline-navigator-integration` |
| Navigator commit | `2c4f6eb1c33814be48836dac9cc0884c04de74bd` |
| SNAP-5 commit | `59c1a4574e0f3c871422e9ae66c101b8d4e1f6b4` |
| Monitor evidence-source commit | `ece715e8e6fa8f8d1a3b07360f8ad35d842caa09` |

Draft pull requests:

- Monitor: `https://github.com/Threadline-Org/threadline-monitor/pull/1`
- Navigator: `https://github.com/Threadline-Org/threadline-navigator/pull/659`

## Infrastructure cost

Two isolated Sydney Supabase Micro projects were created under approval E-1. The confirmed incremental recurring cost is US$20 per month plus applicable taxes. No other recurring charge was incurred. The primary Monitor and SNAP-5 environments remain independent. No new Cloudflare paid service, SMS number, auto-recharge or unrestricted communication channel was enabled.

## Expert evaluation evidence

`Threadline_Monitor_Expert_Evaluation_Evidence_v1.2.zip` includes presentation-grade hosted screenshots, all five application-generated professional reports, reference patient and reviewer mappings, password-free access instructions, genuine SNAP-5 and hosted Navigator integration evidence, application versions and environment-specific provenance. The delivery checksum is recorded alongside the archive.

The five approved report PDFs were rendered in full. No clipping, overlap, broken glyph, unreadable chart, missing footer or page-number defect was found. Their recorded bytes and SHA-256 values also match the artifacts retrieved through the approved application boundary.

## Benchmark reconciliation

The canonical 269-row register remains 197 Verified, 34 Partial, 1 Not started, 2 Decision required, 2 Deferred and 33 Excluded. The new evidence closes stale technical evidence for Navigator, SNAP-5, teacher participation, PDF integrity and pgTAP, but does not justify upgrading requirements whose remaining gate is licensing, clinical approval, specialist assurance, product agreement or primary deployment authorisation. The exact evidence delta is recorded in `FINAL_SOFTWARE_COMPLETION_BENCHMARK_DELTA.csv`.

## Remaining owner actions

1. Ask Jesse to review Navigator draft pull request 659. No protected existing Navigator file was changed. Preview deployment itself required no protected-file change.
2. Ask Jesse to approve any future fix to protected build configuration needed to make cold PDF generation reliable on Vercel. The current hosted acceptance used an immutable PDF pre-cached in the isolated environment because the Vercel function bundle did not include `@sparticuz/chromium/bin` during a cold render.
3. Review the isolated acceptance evidence, then separately authorise or decline the prepared primary Navigator connection procedure.
4. Continue SMTP2GO ticket 421696. When Australian shared-pool SMS routing is enabled, authorise one restricted-recipient SMS receipt test.
5. Review and approve a separate Next.js security update. Navigator uses Next 16.4.1, while the official November 2026 security release fixes seven advisories in 16.4.5. No dependency upgrade was performed in this assignment.
6. Retain or delete the two isolated Sydney Micro projects after the Navigator review window. Retaining both costs US$20 per month plus taxes.

No further routine engineering action is required before these owner-controlled boundaries. The application remains restricted to synthetic private expert evaluation and is not approved for clinical use or public release.

