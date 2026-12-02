# Goal D3A outstanding actions

Date: 28 November 2026

Actions A1 to A5 and A7 to A9 are closed for independent repository engineering. A6 is closed for automated and code-level work, with formal manual accessibility acceptance dependent on a seeded runnable environment. No further application implementation is authorised under Goal D3A.

## Navigator approval queue

J-01 to J-08 remain unchanged and require Jesse's review. The review must include the newly confirmed deterministic Monitor-request retry semantics, the explicit SNAP-5 no-correction boundary, current-item manifest filtering after withdrawal and the fact that family authority comes from a completed current parent session rather than a SNAP-5 family account.

## Deployment-readiness queue

1. Confirm current backups and exact independent project identifiers.
2. Re-run the isolated harnesses from clean checkouts.
3. Apply the SNAP-5 source migrations first with integration disabled.
4. Verify source RLS, function privileges, indexes and outbox immutability using dedicated QA identities.
5. Apply the Monitor receiver migration with integration disabled.
6. Verify receiver RLS, private bucket posture, function privileges, inbox leases and anonymous function allowlist.
7. Provision new per-direction credential IDs and at least 256-bit independent secrets in each platform secret store.
8. Deploy code while all D3 flags remain false.
9. Run cumulative private-gate and standalone regression checks.
10. Enable only SNAP-5 to Monitor for dedicated synthetic QA subjects.
11. Execute direct-path acceptance with timestamps, versions, screenshots, database evidence and checksums.
12. Disable integration flags first if rollback is required. Rotate credentials next. Preserve all audit and provenance history and use reviewed compensating migrations only.

## External dependencies

- Interim SWAN export permission and future authoritative SNAP-5 definition, licence and export rules.
- Clinical approval of compatibility and explanatory copy.
- D3-specific privacy, consent, family-authority and retention review.
- Independent security review of HMAC handling, nonces, SSRF, storage, races and denial-of-service controls.
- Formal accessibility review and accepted mobile screenshots.
- Synthetic document scan-adapter acceptance.
- Navigator J-01 to J-08.

## Exact recommended next assignment

After Jesse's Navigator decision, authorise a bounded Goal D3B deployment-readiness and direct SNAP-5 to Monitor acceptance assignment. It should validate source-first and receiver-second migrations in independent synthetic environments, provision direction-specific credentials, keep integration disabled until regression checks pass, then execute the direct-path scenarios against dedicated QA subjects. It must not begin Goal D4 or Goal E.
