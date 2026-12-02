# Goal D2 test results

Date: 27 November 2026

## Clean cumulative database verification

- PostgreSQL: 16.11
- migrations applied: 45
- pgTAP suites: 21
- assertions: 544
- Goal D2 assertions: 47
- result: pass

Goal D2 database coverage includes RLS, append-only sleep records, explicit missing-response states, duplicate prevention, diary activation, rights-gated optional layers, child age and assent controls, remote-collection denial, care-mode transition preservation, provisional programme stages, report templates, review snapshots and audit events.

Machine-readable evidence: `output/goal-d2/database-tests-clean-after-hosted-fix.json`.

## Application verification

- Vitest files: 29 passed
- Vitest tests: 164 passed
- statements: 49.50%
- branches: 39.10%
- functions: 36.06%
- lines: 61.05%
- TypeScript: pass
- production build: pass
- Phase 0 validation: pass
- local security gate: pass across 77 source files and 11 Goal D RLS tables
- production dependency audit: no known vulnerabilities
- Worker dry run with CSV module rules: pass
- `git diff --check`: pass

The build retains a warning for the lazy `fontkit` chunk. Report generation remains dynamically imported, so the chunk does not load with the ordinary application shell. The warning is recorded rather than hidden.

## Clinical and domain verification

- server-controlled growth regression vectors: pass;
- AAP simplified blood-pressure screening comparison: pass;
- RCH age-guide heart-rate comparison: pass;
- sleep response-state and diary summaries with no missing-data imputation: pass;
- PROMIS and CSHQ availability gates: pass;
- parent and child burden budgets and exception handling: pass;
- instrument atomicity and optional-measure rotation: pass;
- child age, source, assent and remote-collection boundaries: pass;
- five report document identities and audience-specific rendering: pass; and
- report provenance, immutable approval and family access regressions: pass.

## Hosted verification

- Worker version: `87be4948-9efc-470b-91fa-ae325624c34b`
- live Goal D2 verification: pass
- write boundary: dedicated synthetic `QA Regression` patient only
- new sleep observation: persisted
- seven-night diary activation and entry: persisted
- child participation profile and bounded contribution: persisted
- fresh-session persistence: confirmed
- active monitoring profile: version 3, provisional, seven stages
- optional sleep catalogue shells: three present and unavailable
- active report templates: five version 2 templates present and provisional
- administrator patient access: denied
- unrelated family patient access: denied
- unrestricted communication delivery: disabled
- private gate without credentials: 401
- no-index response header: present
- `robots.txt`: all crawlers disallowed

Machine-readable evidence: `output/goal-d2/live-verification.json`.

## Report verification

Five representative synthetic PDFs were generated from the approved renderer and visually inspected. All pages of the Clinical Review and Family Review documents and the title pages of the remaining three reports were rendered to images for inspection. No layout defect was identified. The manifest records SHA-256 checksums, byte lengths, document types, renderer identity and the local-only delivery boundary.

Artifact evidence: `docs/reports/artifacts/goal-d2/manifest.json`.

## Backup and recovery verification

- two completed managed Supabase backups observed;
- latest completed backup less than 24 hours old before migration;
- backup region: `ap-southeast-2`;
- point-in-time recovery: not enabled;
- prior isolated custom-format restoration: 15 assertions passed;
- hosted manual CLI dump: not performed because Docker is unavailable.

The result supports rollback planning but does not establish that a hosted provider restoration exercise has been completed.

## Assurance boundaries

No real data, unrestricted communication, live partner transmission, payment, production clinical release or independent penetration test occurred. Automated accessibility checks are engineering evidence, not a formal accessibility audit. The local security gate is not Sonar or a penetration test. Instrument and clinical configuration approval remain separate from technical verification.
