# MON-015 product-owner review checkpoint

Status: ready for product-owner review, not accepted or frozen.

## Approved report design v2.0 update, 2 December 2026

The five approved report designs are now implemented as distinct clinical, family, GP, transfer or discharge, and school outputs. They retain the normal governed report workflow and immutable artifact storage. School reports now require current purpose-specific family authority and use a restrictive educational content selector. Funnel Sans is embedded as the approved report body typeface.

- Deployed source: `7ae8fdc34c71592a5c0f610883be9f41d28f39fd`
- Worker version: `d3b341b7-fb60-45f1-bae5-0d9f03983ffb`
- Automated verification: 49 files and 285 tests passed
- Approved artifact verification: five of five exact byte matches
- Visual verification: all 11 pages inspected
- Final freeze: still pending product-owner acceptance

## Hosted candidate

- Application: https://threadline-monitor-integration.oliver-136.workers.dev
- Worker: `threadline-monitor-integration`
- Worker version: `e58dc90c-fc56-472e-89b1-d6991584a232`
- Database: isolated Sydney project `qsocjtbeeoosufpxgqfk`
- Starting source: `b9ee62ac589299af9d3acee2414073238948bb63`
- Private gate: retained
- Communications: synthetic-only
- External delivery: none
- Incremental cost: none

## Delivered

- Reviewer-facing labels now use Clients, Threadline, readable instrument names, readable scoring names and Caregiver or Youth role labels where applicable.
- The sign-in state reload is explicit after successful authentication. This resolves the administrator loading screen and removes reliance on an auth-event race.
- Original clinical fixture rows remain immutable. Twelve append-only correction links select six governed physical-health replacements and six governed medication-history replacements.
- Noah's six active physical-health records now carry independently reproduced CDC descriptive centiles, versioned calculation provenance and explicit provisional clinical approval. No threshold or clinical interpretation was added.
- Noah's treatment history now uses a plausible methylphenidate modified-release example with recorded formulation, dose and reasons. It remains synthetic and awaits clinical and owner review.
- Five PDFs were created through the real review, draft, approval and artifact-preservation workflow. They are attached to approved review records for Noah, Priya, Kai and Zoe. Priya's family summary was shared without sending a notification.
- The report generator now resumes a compatible existing draft instead of duplicating the review when a prior run is interrupted.
- Formal report text remains deterministic and clinician-authored. The application does not claim that AI generates clinical decisions.
- SNAP-5 remains response-only and synthetic within the existing permitted connection. Navigator remains an isolated synthetic import with no primary connection.

## Verification

- 47 test files and 278 tests passed.
- Repository quality gate passed for 1,268 tracked files.
- Security gate passed for 105 source files and tracked-secret patterns.
- TypeScript check passed.
- Phase 0 validation passed.
- Production build passed.
- Coverage: 49.24% statements, 39.69% branches, 38.03% functions and 59.85% lines.
- New reviewer-label helper: 100% statements, functions and lines, 66.66% branches.
- Hosted browser verification passed for zero, one and fifty-client clinicians, failed-save recovery, pending clinician restriction, administrator access, clinician experience, family experience and 390-pixel mobile family experience.
- Read-only hosted verification confirmed 12 correction links, six calculated CDC trajectories and approved report histories for four reference patients.

## Engineering limitations

- Formal SonarQube analysis was not executed. The authorised workstation has no Sonar server, scanner, Java runtime or approved hosted Sonar destination. Installing or transmitting the proprietary code would exceed the no-cost and no-external-upload boundary. The repository quality, security, coverage and build gates passed, but this is not represented as a Sonar result.
- The cumulative pgTAP suite could not be rerun because the approved `PGTAP_SQL_PATH` dependency and a compatible portable PostgreSQL runtime were unavailable. The hosted migrations applied successfully, migration-specific static integrity tests passed, and the existing cumulative pgTAP evidence remains historical rather than a fresh MON-015 execution.
- The production build retains a 711 kB lazy report-font chunk. It is separated from the normal interactive route and does not block initial clinician or family rendering. Further PDF engine refactoring would be disproportionate to this finishing cycle.
- Automated accessibility checks and 390-pixel mobile verification passed. No formal accessibility certification or new participant and screen-reader study is claimed.

## Decisions for product-owner review

1. Confirm that the synthetic methylphenidate modified-release example is suitable for expert evaluation, subject to clinical review.
2. Confirm that descriptive CDC centiles with the displayed US-reference and provisional-approval limitations are suitable for expert evaluation.
3. Review the hosted clinician and family journeys and either accept the candidate or identify bounded MON-015 corrections.

The final asset freeze, definitive screenshots and final Claude handover remain deliberately pending product-owner acceptance.
