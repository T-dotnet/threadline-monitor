# Goal D3A completion report

Date: 28 November 2026

## Executive outcome

Goal D3A completed the independently achievable Monitor and SNAP-5 engineering in actions A1 to A9. The two products now contain compatible source and receiver implementations for Monitor Connection Request 1.0, immutable sharing grants, approve-each transfer decisions, withdrawal propagation, durable replay protection, private synthetic document handling and recovery controls.

The implementation is committed on feature branches only. It has been built and tested locally against genuine PostgreSQL 17.12 instances. It has not been deployed, migrated to hosted databases, enabled with cross-product credentials or accepted as a genuine hosted cross-product journey. Navigator was not modified.

## Action closure

| Action | Status | Implementation and executed evidence | Remaining limitation |
| --- | --- | --- | --- |
| A1 | Closed for independent engineering | SNAP-5 redeems a Monitor request from a current completed parent session, derives a deterministic single-use invitation for safe retry, enforces the current child and receiver, and returns only a local safe path. PostgreSQL tests cover issue, expiry, revoke, concurrent redemption, replay, wrong child, wrong receiver, establishment and lost-response recovery. | Genuine Worker-to-Worker acceptance needs isolated hosted configuration and credentials. Navigator request redemption remains pending approval. |
| A2 | Closed for independent engineering | Immutable grant versions, narrowing, expansion, automatic and approve-each modes, pending decisions, cancellation and activity records are implemented. PostgreSQL tests execute narrowing, expansion, three grant versions and approve-each release. | Cross-product timing between source enqueue and receiver commit is not accepted until hosted QA. |
| A3 | Closed with an explicit product boundary | Submitted SNAP-5 responses remain immutable. No unsupported clinical correction operation was invented. A new screening is a distinct record. Family withdrawal emits `item.withdrawn`, preserves the original source event and removes current shareability at the receiver. | Navigator correction production is pending J-02. Clinical and privacy approval of withdrawal wording remains external. |
| A4 | Closed | Monitor applies 48 migrations and 24 pgTAP suites with 629 assertions. SNAP-5 applies 11 migrations and passes 10 structural or privilege assertions, one concurrency scenario and eight behavioural scenarios. | Migrations are forward-only. Rollback uses flags, credential rotation and reviewed compensating migrations, never destructive history removal. Hosted migrations were not run. |
| A5 | Closed for Monitor synthetic mode | Tests use actual synthetic PDF bytes and cover SHA-256, byte length, PDF magic, MIME, EICAR rejection, private storage lookup, RLS-authorised download and private no-store response headers. | Navigator is the planned original-document producer. No actual cross-product document transfer was possible before J-04. Real documents remain disabled. |
| A6 | Closed for automated and code-level checks, manual acceptance pending | Monitor connected-product UI passes axe checks for critical and serious findings. SNAP-5 has named status announcements, focus restoration, 50 px controls and reduced-motion CSS. Existing application accessibility tests also pass. | Formal screen-reader, contrast, mobile visual review and accepted screenshots require a seeded runnable integration environment. Automated checks are not accessibility certification. |
| A7 | Closed | Both branches scan tracked files for private-key and Supabase secret patterns. Monitor checks all 11 D3 RLS tables. SNAP-5 checks seven source Thread tables. Production dependency audits report no known vulnerabilities. | No penetration test, independent code review or provisioned credential test was performed. |
| A8 | Closed | The previously unexecuted Goal D2.1 pgTAP suite passes all 17 assertions within the cumulative 629-assertion Monitor run. | No hosted showcase data was read or changed. |
| A9 | Closed | The cause was test-runner saturation from unconstrained jsdom workers and default one-second async queries during lazy page loading. The test harness now uses four workers, a 15-second test budget and a five-second async query budget. Product behaviour is unchanged. Repeated full-suite results are recorded in `GOAL_D3A_TEST_RESULTS.md`. | None for the repository test gate. |

## Material defects found and corrected

1. PostgreSQL 17 treats `grant` as a reserved identifier. Both unexecuted D3 migrations used it as a column name. The schema now uses `grant_snapshot`.
2. Invitation defaults evaluated `clock_timestamp()` twice while a check required exact seven-day equality. Source invitation functions now write one timestamp and derive expiry from it.
3. Concurrent Monitor request redemption could return different invitation tokens. The Worker now derives one deterministic token from the request, draft and independent server key. Database uniqueness plus one bounded retry produces one usable invitation.
4. Source manifests and status assertions previously included withdrawn control events as current items. They now include only current `item.available` or `item.corrected` records without a later withdrawal.
5. Cumulative pgTAP fixtures had stale expectations after later migrations. Expectations were reconciled to the current schema without weakening clinical or permission boundaries.

## Product decisions D-197 to D-209

All 13 approved decisions remain intact. D-198, D-202, D-204 and D-206 gained additional implementation and database evidence. D-197, D-199, D-200, D-201, D-203, D-205, D-207 and D-208 remain consistent with the implementation. D-209 remains wholly dependent on Navigator approval. No approved decision was reversed or expanded.

## Strategic safeguards

- Clinical rigour: source values, instrument identity, original responses and provenance remain distinct. Automatic transfer is not clinical confirmation and baseline selection remains separate.
- Functional completeness: direct SNAP-5 to Monitor source and receiver controls are implemented, including lifecycle, permissions and recovery boundaries.
- Radical simplicity: existing Settings and completed-session surfaces use progressive disclosure. No new top-level navigation was added.
- Seamless interoperability: contracts are versioned and provider-independent while each product retains independent data, credentials and deployment.

## Benchmark reconciliation

The canonical 269-row benchmark remains unchanged at 187 Verified, 43 Partial, 1 Not started, 2 Decision required, 2 Deferred, 1 Blocked and 33 Excluded. Local implementation, isolated database execution and fixture tests do not constitute hosted cross-product acceptance. Supplementary D3 evidence has been updated without upgrading canonical rows.

## Integration acceptance position

No scenario is represented as a genuine deployed cross-product pass. Direct-path scenarios have stronger actual-application and actual-database component evidence, but the source and receiver were not connected through provisioned signed credentials in one isolated environment. Navigator-dependent scenarios retain their blocked classifications.

## Release and deployment position

The branches are prepared for a later deployment-readiness review. Safe deployment requires backups, source-first migration with flags off, receiver migration with flags off, role and bucket verification, independent direction credentials, code deployment while disabled, regression testing, then one-direction QA enablement using dedicated synthetic subjects. Disabling flags and rotating credentials are the first rollback controls. Audit, outbox, inbox and provenance records must not be purged.

## Remaining dependencies

- Jesse's J-01 to J-08 Navigator review after 5 December 2026.
- Isolated hosted credentials, migrations and genuine SNAP-5 to Monitor acceptance.
- Instrument export permission, clinical compatibility, privacy, security and accessibility review.
- Formal synthetic scan-adapter approval before document-byte enablement.

No further independent application engineering remains within A1 to A9. The next work is deployment-readiness and genuine direct-path acceptance after explicit authorisation, without beginning Goal D4 or Goal E.
