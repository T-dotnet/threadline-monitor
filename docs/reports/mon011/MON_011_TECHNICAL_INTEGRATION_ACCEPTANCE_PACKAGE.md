# MON-011 technical integration acceptance package

Date: 1 December 2026

Assignees: Jesse for Navigator, Oli for product boundary, Ken for independent acceptance

## Boundary

Monitor can proceed as a standalone expert-evaluation candidate without connecting the primary Navigator environment. The isolated Navigator and SNAP-5 environments remain retained. No Navigator merge, protected-file change, primary connection or provider expenditure is authorised by this package.

## Navigator decisions J-01 to J-08

| ID | Jesse review and acceptance task | Acceptance evidence |
| --- | --- | --- |
| J-01 | Review connection tables, RLS and grants, security-definer RPCs, release trigger and no-purge reconciliation model. | Written schema approval plus passing migration, RLS, privilege, replay and concurrent redemption tests. |
| J-02 | Review the Evidence Package adapter, narrow source-attributed SNAP-5 exception, new report section, no re-render rule and onward-authorisation boundary. | Approved data mapping and byte-identical original PDF transfer evidence. |
| J-03 | Review partner routes, service-client enum, HMAC, nonce, recent-auth and replay controls. | Passing expiry, replay, wrong-audience, wrong-patient and revoked-consent tests. |
| J-04 | Review document hashes and manifest v3 for prior screenings while preserving manifest v2. | Hash, manifest and byte-equivalence evidence for original artifacts. |
| J-05 | Confirm account-level Connected Products without tier-gate mutation and preserve the existing paid gate. | Feature-gate tests and product-owner approval. |
| J-06 | Approve Edge poller, `pg_cron` and protected secret/configuration changes. | Protected-file review, deployment diff and rollback record. |
| J-07 | Approve invitation and notification copy through Content Studio or the established content pull, not an ad hoc migration. | Content version, renderer and delivery-fixture evidence. |
| J-08 | Confirm synchronisation never calls `transition_stage()` and cannot mutate the child state machine. | Code review and negative state-transition test. |

## Existing handover items

- Review draft PR 659 without merging until J-01 to J-08 are resolved.
- Review the narrow Next.js 16.4.5 security upgrade proposal against Navigator's actual configuration.
- Review the cold PDF bundling correction and its regression and rollback instructions.
- Preserve reviewer access through the private application gate without requiring Vercel team membership.
- Preserve both isolated Sydney projects and the current primary Monitor deployment.

## Hosted integration regression

After approval and only in isolated environments:

1. Family creates an explicit transfer authorisation.
2. Concurrent authorisations are deterministic and do not duplicate a connection.
3. Patient identity mismatch is denied without partial import.
4. The original Evidence Report PDF, structured evidence and metadata transfer atomically.
5. Instrument identities, versions, dates and informants remain distinct.
6. Duplicate or replayed deliveries do not create duplicate evidence.
7. Revocation stops future transfer and preserves the immutable audit history.
8. Correction and withdrawal propagate according to the approved contract.
9. The PDF embedded share link is not exposed or broadened.
10. Monitor import preview, clinician confirmation and historical baseline distinction persist.
11. SNAP-5 voluntary response-only progression remains unscored and standalone use remains available.
12. A failed transfer recovers safely without orphaned partial data.

## Primary connection gate

A primary connection requires all J-01 to J-08 decisions, reviewed security and PDF fixes, a passing isolated regression, privacy and security review, exact environment and secret inventory, rollback, product-owner approval and a separately approved deployment window.
