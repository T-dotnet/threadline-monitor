# Goal D3 outstanding actions

Date: 28 November 2026

Closure note: actions A1 to A9 were authorised and completed or bounded under Goal D3A. See `GOAL_D3A_COMPLETION_REPORT.md`, `GOAL_D3A_TEST_RESULTS.md` and `GOAL_D3A_OUTSTANDING_ACTIONS.md`. This checkpoint register is retained as the historical starting position.

This register separates work by dependency. It does not authorise implementation, migration, deployment, production enablement, Goal D4, or Goal E.

## A. Engineering work available before Jesse returns

| Priority | Action | Repository | Completion evidence required |
| --- | --- | --- | --- |
| A1 | Implement SNAP-5 redemption of Monitor Connection Request 1.0 codes, including family child selection, scope choice, recent authority confirmation, single-use handling and safe return to Monitor. | SNAP-5 and Monitor | Unit and database tests for issue, expiry, revoke, replay, wrong child, wrong receiver, successful redemption and lost-response retry. |
| A2 | Complete grant-change and approve-each workflows for the SNAP-5 to Monitor direction. Include immutable versions, expansion re-approval, immediate narrowing, pending-item approval, cancellation and activity history. | SNAP-5 and Monitor | Contract, database and UI tests covering D3-AT-12 to D3-AT-14 and D3-AT-30. |
| A3 | Define and implement lawful source correction and withdrawal control events without mutating original submitted SNAP-5 responses. If the source has no valid correction operation, document and test the explicit unsupported boundary rather than inventing one. | SNAP-5 and Monitor | Product-owner-approved semantics, immutable original records, source-event tests and receiver supersession or withdrawal tests. |
| A4 | Add isolated PostgreSQL execution for both D3 migrations and pgTAP suites. Include privilege posture, concurrent invitation redemption, commit races, nonce replay, RLS identities and rollback. | Monitor and SNAP-5 | Clean migration up and down or documented forward rollback, pgTAP results, role matrix and repeatable isolated harness. |
| A5 | Extend Monitor document tests from metadata fixtures to actual synthetic PDF bytes, including hash mismatch, size, MIME, private storage, authenticated download and EICAR adapter boundaries. | Monitor | Automated byte-level tests with no external transmission and no real document. |
| A6 | Complete D3 UI accessibility checks for Monitor and SNAP-5, including keyboard order, focus restoration, status announcements, mobile layout, contrast and reduced-motion behaviour. | Monitor and SNAP-5 | Automated checks where practical, manual checklist, screenshots and documented limitations. |
| A7 | Add explicit dependency and secret-leak scans for the final D3 branches, and reconcile D3 tables into the security checker rather than relying only on the existing 11 Goal D table assertions. | Monitor and SNAP-5 | Zero known production vulnerabilities or documented exceptions, secret scan, D3 table privilege assertions. |
| A8 | Re-run and document the cumulative Monitor database verification inherited from Goal D2.1. The Goal D2.1 migration applied successfully and hosted read-only checks passed, but its pgTAP suite has never executed. | Monitor | Goal D2.1 and D3 pgTAP results in the isolated database, with no change to hosted showcase data. |
| A9 | Investigate and stabilise the family-shell navigation test that failed once in a full concurrent run, then passed alone and in the complete rerun. Do not change product behaviour merely to satisfy the test. | Monitor | Repeated full-suite evidence, root-cause note and a test-only correction if the failure is timing-related. |

### Recommended next assignment

Authorise **Goal D3A: Monitor and SNAP-5 independent integration closure**.

Scope A1 through A9 only. The assignment should end with two updated feature branches, isolated database evidence, expanded automated tests, an accessibility record and a deployment runbook. It must not modify Navigator, deploy either product, provision production credentials, alter canonical benchmark statuses, begin Goal D4, or begin Goal E.

## B. Navigator work requiring Jesse's approval

Jesse is unavailable until 5 December 2026. Navigator remains read-only until review.

| Review | Surface | Required review |
| --- | --- | --- |
| J-01 | Schema and data model | New connection, grant, outbox, inbox, link, prior-screening, version, identity, document-hash, activity, nonce and credential records; RLS; explicit privileges; security-definer RPCs; release trigger; no-purge and manifest controls. |
| J-02 | Evidence model and clinical renderers | Evidence Package 1.1 adapter, eligibility and confidentiality filtering, narrow source-attributed SNAP-5 doctrine exception, new-report section only, renderer purity, onward-authorisation checks. |
| J-03 | Authentication and RLS seams | Partner route boundary, enumerated service-client case, HMAC and nonce handling, and recent authentication for establishment or expansion. |
| J-04 | Sealed-export integrity | Document content hashes, manifest v3 for new releases, continued v2 verification and byte-for-byte preservation of existing sealed reports. |
| J-05 | Paid gates | Account-level Connected Products, ungated connection and prior-screening access, no tier mutation and no premium unlock. |
| J-06 | Build and configuration | Edge Function poller, pg_cron, independent partner secrets and environment boundaries. |
| J-07 | Content mirror | Invitation and notification templates through Content Studio and content pull, never a migration. |
| J-08 | Child state machine | Confirm synchronisation never calls `transition_stage()` and does not change existing child-stage behaviour. |

Newly confirmed matters for Jesse:

- SNAP-5 currently has no family accounts. A current completed parent session supplies family authority, so Navigator must not assume an account-based source authority model.
- The available source instrument is interim SWAN, not authoritative SNAP-5. Navigator must preserve the actual instrument key, version and definition hash.
- SNAP-5 does not persist report bytes. Navigator cannot assume a SNAP-5 original-report content endpoint exists.
- Monitor uses a Cloudflare Worker scheduled puller. Navigator's proposed Edge Function and pg_cron receiver must still produce equivalent contract and security behaviour without forcing shared infrastructure.
- Monitor-generated request-code redemption is not yet present in SNAP-5. Navigator review should confirm its own request and invitation journeys remain compatible with the final Connection Request 1.0 flow.
- The proposed Navigator doctrine exception, report changes and content copy remain clinical-safety surfaces and require repository-specific approval even though the contracts are already fixed.

## C. Hosted deployment, configuration and genuine acceptance

1. Confirm current backups for both independent synthetic Supabase projects and document restore identifiers.
2. Validate migrations in an isolated database before either hosted project.
3. Apply source migration first with integration disabled, then receiver migration with integration disabled.
4. Verify schema, RLS, privileges, triggers, indexes, bucket privacy and rollback commands using dedicated QA identities.
5. Provision a unique credential identifier and at least 256 bits of independent secret material for each direction. Never reuse application, Supabase, private-gate or communication credentials.
6. Store source and receiver secrets only in their respective platform secret stores. Keep all D3 flags false.
7. Deploy code to existing private synthetic environments without enabling sync. Run all existing regression suites and private-gate checks.
8. Enable one direction at a time for dedicated QA patients only, beginning with SNAP-5 to Monitor after permissions are confirmed.
9. Execute the 62 canonical scenarios in actual applications. Record timestamps, application versions, database migration versions, screenshots, audit records and artifact checksums.
10. Roll back by disabling integration flags first, rotating direction credentials, stopping schedules, preserving audit and inbox records, and applying only reviewed compensating migrations. Do not purge unacknowledged outbox or received provenance.
11. Do not promote any scenario from fixture-only evidence until its actual-app result is independently observed.

## D. External governance and assurance dependencies

| Dependency | Current position | Required resolution |
| --- | --- | --- |
| Interim SWAN rights | Synthetic implementation exists; response and score export authority is still provisional. | Written permission record and final export-permission entry. |
| Authoritative SNAP-5 | No authoritative definition or public integration source is present. | Consortium or owner-approved definition, version, licence and export rules. |
| Clinical compatibility | Engineering can compare definition and scoring metadata but cannot approve clinical comparability. | Clinical owner approval for each compatible-series rule and explanatory copy. |
| Privacy and consent | Contracts encode current authority, minimisation, withdrawal and audit, but no D3-specific privacy review has accepted the actual flows. | Privacy impact review, consent wording review, retention and family-authority review. |
| Security | Local tests are useful but no D3 penetration test or executed database privilege review exists. | Independent review of partner auth, nonce use, SSRF, storage, secrets, replay, races and denial-of-service controls. |
| Accessibility | Existing design system is reused; D3 surfaces have no formal accessibility result. | Keyboard, screen-reader, contrast, mobile and cognitive-load review. |
| Branding and content | Threadline branding is preserved and no redesign occurred. Cross-product Thread copy is not approved in Navigator. | Product and Jesse content review through the governed Navigator workflow. |
| Document scanning | Synthetic EICAR adapter boundary exists only locally. | Security acceptance of the adapter, file limits and failure policy before document bytes are enabled. |
| Clinical safety and regulation | Imported evidence remains historical or awaiting review, not a treatment effect or automatic recommendation. | Clinical safety owner review and confirmation that final behaviour remains within the accepted regulatory strategy. |

## Stop conditions

- No Navigator change before Jesse's review.
- No hosted migration or deployment under this checkpoint assignment.
- No production or public enablement.
- No real patient data or external message delivery.
- No change to the historical demonstrator freeze.
- No Goal D4 or Goal E work.
