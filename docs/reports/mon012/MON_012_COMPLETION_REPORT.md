# MON-012 functional demonstrator completion

Date: 1 December 2026

## Outcome

MON-012 is complete within the authorised private synthetic demonstrator boundary.

- Applicable authorised functions: 204
- Functionally complete and verified: 204
- Demonstrator completion: 100%
- Canonical benchmark preserved: 203 Verified, 25 Partial, 1 Not started, 1 Decision required, 6 Deferred and 33 Excluded

The demonstrator view does not replace the canonical benchmark. It excludes approved scope exclusions, approved deferrals, unresolved clinical design decisions, production assurance, human acceptance and external dependencies from its denominator.

## Isolated hosted candidate

- Application: `https://threadline-monitor-integration.oliver-136.workers.dev`
- Worker: `threadline-monitor-integration`
- Worker version: `ea0eb55d-1e21-4156-8f66-712ffca0a463`
- Application source baseline: `a4d476394b86533257275f8fc1613cb5cf73ade0`
- Database: isolated Sydney Supabase project `qsocjtbeeoosufpxgqfk`
- Environment: synthetic data only, private gate retained
- Incremental recurring cost: none
- External communications sent: none

The primary Monitor project, primary Worker, Navigator, Empiric and all protected historical tags were unchanged.

## Delivered and verified

The two approved additive RCADS-25 migrations were applied only to the isolated database. Youth and Caregiver definitions were loaded from the controlled restricted package, activated only for synthetic evaluation and retained with version, content hash, scoring version and provenance.

The hosted Youth journey verified guardian authority, assent, sharing acknowledgement, a short-lived one-use link, autosave, resume, 25 explicit responses, submission, raw and T-score derivation, missing-as-zero false, clinician-only result visibility and rejection of link reuse.

The hosted Caregiver journey verified family-authorised request creation, autosave, resume, 25 explicit responses, submission, separate parent attribution, raw and T-score derivation, missing-as-zero false and family access to the caregiver result.

Maya and Noah remain dedicated synthetic reference children with separate longitudinal Youth and Caregiver histories. Historical SWAN identity and provenance remain separate. SNAP-5 scoring remains fail closed.

The retained hosted regression evidence also verifies zero, one and fifty-client states, controlled failed save and successful retry, pending clinician restrictions, dynamic seven-section and eight-section clinical reviews, and unknown-section preservation. Direct hosted authentication passed for clinician, family, administrator and pending-clinician accounts.

## Engineering assurance

| Check | Result |
|---|---|
| Application tests | 45 files and 273 tests passed |
| Coverage | 48.56% statements, 39.10% branches, 37.43% functions, 59.10% lines; enforced thresholds passed |
| Production build | Passed; existing bundle-size advisory only |
| Repository security checks | Passed across 103 source files |
| pgTAP | 33 suites and 778 assertions passed on PostgreSQL 17.12 with verified pgTAP 1.3.3 |
| Hosted RCADS-25 Youth | Passed |
| Hosted RCADS-25 Caregiver | Passed |
| Private gate and security headers | Passed |
| External delivery | Not performed |
| Human usability, screen-reader and clinical acceptance | Not represented as passed |

## Recovery and containment

A pre-deployment logical and storage backup was captured locally before applying migrations: 173 tables, 7 storage objects, database SHA-256 `274d7ccaa5ad6bbbd178cd3f70ec0849096c736021cfa23f944b05bf50c96f26`.

Safe operational rollback is forward containment. Restore the preceding Worker version, disable synthetic instrument availability and retain the additive database structures. This preserves original responses, derived scores, measurement plans, messages, consent records and audit history. Destructive down-migration remains prohibited outside a disposable database.

## Remaining boundaries

Ten requirements await qualified clinical or product-owner decisions. Sixteen await production assurance, independent human acceptance, external approval or named governance ownership. Six remain formally deferred and 33 remain excluded. None is silently treated as implemented or verified.

The candidate is suitable for private synthetic expert evaluation. It is not approved for real-patient use, clinical release or commercial release.
