# MON-011 final readiness audit

Date: 1 December 2026

Baseline branch: `mon-010-final-readiness`

Baseline commit: `1af25db87a943013448de4308711b6237618cc79`

Audit branch: `mon-011-readiness-audit`

Hosted baseline: MON-004 remains unchanged

## Executive conclusion

MON-010 can progress to a controlled hosted acceptance candidate without another pre-deployment feature assignment. The existing implementation is sufficiently complete and appropriately bounded for meaningful synthetic clinical expert evaluation. It is not ready for real-patient use or commercial release.

The minimum critical path is:

1. Approve the isolated hosted-candidate plan.
2. Review the three MON-010 commits and apply the two additive RCADS-25 migrations to the approved isolated database.
3. Load the authorised restricted definitions and dedicated synthetic fixtures outside Git.
4. Run database, RLS, privilege, regression and flag-off checks before activation.
5. Run the published authenticated hosted acceptance package.
6. Complete independent product, QA, integration and clinical reviews.
7. Resolve or explicitly approve the remaining clinical, founder, external and scope decisions before any later release gate.

No primary deployment, Navigator connection, real communication, real-patient data or additional expenditure is part of this recommendation.

## Repository and documentation consistency

The baseline commit matches the MON-010 completion evidence and the canonical 269-row register. The source benchmark contains 199 Verified, 29 Partial, 1 Not started, 1 Decision required, 6 Deferred and 33 Excluded requirements. Its 31 unresolved rows match the MON-011 resolution matrix exactly.

MON-010 supplied:

- 45 application test files and 273 passing tests.
- Coverage above the enforced thresholds.
- 86 migrations, 33 pgTAP suites and 778 passing database assertions.
- 11 passing disposable end-to-end RCADS-25 checks using the actual application and database services.
- Passing TypeScript, production build, quality, security, dependency and Phase 0 checks.
- No hosted migration or deployment.

## Canonical reconciliation

Executed evidence supports four status changes without weakening acceptance criteria:

| ID | Previous | New | Basis |
| --- | --- | --- | --- |
| 01.06 | Partial | Verified | The genuine hosted 32-check direct SNAP-5 response import already passed the authorised consent, identity, provenance and instrument-identity boundary. SNAP-5 scoring remains separately restricted. |
| 03.12 | Partial | Verified | Youth and Caregiver planning, completion, autosave, missingness, authoritative raw and T-score calculation, norms, provenance, trajectories, review, report inputs and family RLS passed actual disposable application and database acceptance. Product-owner permission for the defined evaluation scope is recorded. |
| 07.12 | Partial | Verified | The selected RCADS-25 wellbeing measures now provide factual, informant-separated histories and review summaries with tested raw and T-scores and no automated patient-specific interpretation. |
| 15.05 | Partial | Verified | Genuine isolated hosted acceptance established voluntary opt-in, approved-data transfer, consent and continued standalone alternatives. |

The resulting position is:

- 203 Verified.
- 25 Partial.
- 1 Not started.
- 1 Decision required.
- 6 Deferred.
- 33 Excluded.

This is not the target of 230 Verified. Twenty-seven active requirements still require evidence or decisions that cannot legitimately be manufactured by repository work.

## Resolution categories

| Primary category | Original 31 | Closed now | Remaining |
| --- | ---: | ---: | ---: |
| Engineering work outstanding | 2 | 2 | 0 |
| Hosted verification outstanding | 4 | 2 | 2 |
| Independent QA outstanding | 5 | 0 | 5 |
| Clinical decision or approval required | 4 | 0 | 4 |
| Founder or operational decision required | 4 | 0 | 4 |
| External dependency or integration approval | 6 | 0 | 6 |
| Candidate for formal deferral, subject to approval | 6 | 0 | 6 |

## Remaining requirements

The authoritative row-level result is `MON_011_REMAINING_REQUIREMENTS_RESOLUTION_MATRIX.csv`. It records the current implementation, evidence, exact Verified conditions, remaining task, owner, dependency, release impact and acceptance criterion for all 31 rows.

The remaining active requirements are:

- Hosted verification: 04.05 and 13.10.
- Independent QA: 10.13, 13.11, 14.01, 14.04 and 15.02.
- Clinical decision or approval: 03.05, 03.06, 06.11 and 13.13.
- Founder or operational decision: 05.18, 10.14, 13.09 and 13.16.
- External dependency or integration approval: 10.11, 10.12, 12.11, 13.12, 15.09 and 15.19.
- Candidate for formal deferral after human review: 03.09, 03.11, 03.13, 03.15, 06.09 and 07.04.

## Genuine engineering gaps

There is no unconditional Monitor application engineering gap that must be completed before hosted expert evaluation.

Conditional engineering may arise from:

- defects found during hosted or independent acceptance;
- an approved clinical method for SNAP-5 scoring, youth ADHD self-report, paediatric BP centiles, abnormal flags or chart reference lines;
- a decision to add a licensed oppositional, sleep, SDQ or tolerability instrument;
- an approved production integration or messaging pathway.

None of those decisions is inferred or pre-implemented.

## Expert evaluation blockers

The only material technical blocker is the absence of a hosted MON-010 candidate. The safe response is the controlled deployment and acceptance plan, not another feature-development cycle.

The following do not block a bounded private synthetic evaluation:

- SNAP-5 scoring, because response-only import remains explicit and fail closed.
- Live SMS, because real delivery is a production messaging gate and synthetic workflows remain reviewable.
- Production PIA, regulatory determination, external security assurance, restoration rehearsal and support service model.
- HealthLink, SmartForms, enterprise SSO and terminology mapping.
- Appointment of the clinical safety owner, provided the exercise remains synthetic and the limitation is disclosed. Appointment is essential before real-patient use.

## Safety and scope boundary

The evaluation candidate must continue to state that it is synthetic, not clinically approved and not suitable for patient care. It must preserve validated wording, scoring, physical monitoring rules, governed notices, sharing rules, RLS, audit history, fail-closed instrument activation and production communication locks.

## Recommendation

Approve the hosted release-candidate plan after code review. Do not commission another general engineering phase. Use the four acceptance packages to collect the human evidence that the remaining requirements actually require. Remediate only evidenced defects and approved decision outcomes.
