# Goal D3 Engineering Progress and Gate Report

Date: 27 November 2026

Programme goal: Goal D3, The Thread

Status: Engineering foundation implemented locally, final acceptance not complete

## Outcome

The independently achievable Monitor and SNAP-5 engineering foundations have been implemented on dedicated feature branches. Navigator remains unchanged pending Jesse's required review. No hosted database migration, production deployment, secret provisioning, external delivery, or real-data processing occurred.

Goal D3 is not complete. All 62 final acceptance scenarios remain recorded as not passed because they require the actual applications, executed database migrations, provisioned direction-specific credentials, and the authorised Navigator implementation.

## Implemented foundation

### Monitor receiver

- Versioned Thread contracts and source assertions.
- Independent connection, grant, identity-link, inbox, received-version, document, activity, permission, and nonce records.
- RLS, least-privilege RPC boundaries, immutable history, duplicate prevention, and authority-loss handling.
- HMAC-signed source requests with timestamp and durable nonce controls.
- Scheduled and manual pull, paging, retries, dead-letter handling, sequence-gap detection, stale-cursor manifest reconciliation, acknowledgement, revocation delivery, and sync-health reporting.
- Fresh source-authority checks at clinical use boundaries.
- Synthetic-only document retrieval with MIME, size, checksum, private-storage, and authenticated-download controls.
- Progressive-disclosure Your Thread experience in existing Settings navigation.
- Explicit source-profile preview, child confirmation, compatibility confirmation, disconnect, manual sync, evidence provenance, and warning states.

### SNAP-5 source

- Family-bound invitation, connection, grant, permission, outbox, activity, and nonce records.
- Transactional submitted-response outbox.
- Measurement Exchange 1.1 export to Monitor and Evidence Package 1.1 historical-measurement export to Navigator.
- Original numeric responses, instrument identity, version, definition hash, and derived-score provenance without exporting questionnaire wording.
- Signed partner preview, establishment, change-feed, item, acknowledgement, status, manifest, disconnect, and revoke routes.
- Direction-specific interim SWAN permissions and disabled-by-default integration controls.
- Progressive-disclosure Connected Products experience in the existing family summary.

### Governance and architecture

- All 13 Goal D3 product decisions are recorded in the decision log.
- Authoritative interface mappings and acceptance scenarios are retained verbatim with checksums.
- Technical architecture, interoperability, implementation planning, reference, and IP provenance records are updated.
- The Navigator baseline was inspected read-only at the authorised commit. No Navigator file or hosted resource was changed.

## Strategic differentiators

| Differentiator | Current support |
| --- | --- |
| Radical simplicity | Connection controls use progressive disclosure inside existing settings and family-summary surfaces. No new primary navigation was introduced. |
| SNAP-5 ecosystem | The source publishes explicit, versioned, provisional interim SWAN records while preserving SNAP-5 identity and avoiding any claim that interim SWAN is authoritative SNAP-5. |
| Research-led innovation | Versioned contracts, immutable source snapshots, explicit provenance, independent instrument identity, and controlled compatibility confirmation preserve later methodology evolution. |
| Seamless interoperability | Provider-independent signed contracts, durable outbox and inbox processing, manifest reconciliation, revocation, and acknowledgement establish the internal Thread pattern without a premature shared service. |

## Verification completed

### Monitor

- TypeScript type check: passed.
- Production build: passed.
- Vitest: 32 files and 208 tests passed.
- Coverage: 49.71% statements, 39.83% branches, 36.78% functions, and 61.02% lines.
- Repository quality gate: passed for 683 tracked files.
- Security check: passed for 82 source files and 11 Goal D RLS tables.
- Phase 0 tests and validation: passed.
- Goal D3 domain and Worker tests: passed.
- PostgreSQL and pgTAP suite: prepared but not executed because no isolated PostgreSQL or Docker runtime is available.

### SNAP-5

- TypeScript type check: passed.
- Node test suite: 106 tests passed.
- Goal D3 focused tests: 3 tests passed as part of the full suite.
- Production Worker and client builds: passed.
- Wrangler emitted a local log-file permission warning after attempting to write outside the workspace. The build completed successfully.

## Functional boundaries and unresolved work

- Monitor-generated request codes cannot yet be redeemed in SNAP-5. SNAP-5 currently supports source-generated invitations.
- Grant changes and approve-each pending-item decisions do not yet have the complete source workflow and user interface required by the acceptance scenarios.
- SNAP-5 correction and withdrawal source events are not implemented because existing submitted responses are immutable. Monitor receiver behaviour exists and still requires an authorised source producer and actual-app verification.
- SNAP-5 has no persisted authorised report bytes for Thread export. The current source permission correctly denies report content rather than reconstructing or silently exporting a generated report.
- Formal interim SWAN licensing and release approval remain external governance dependencies.
- Navigator J-01 through J-08 require Jesse's review before any Navigator implementation or deployment.
- The Monitor and SNAP-5 database migrations have not been applied or syntax-verified by PostgreSQL.
- No direction-specific credentials have been provisioned and both integration flags remain disabled.
- No cross-product scenario has been executed against hosted applications.

## Required gate sequence

1. Obtain Jesse's review for Navigator J-01 through J-08.
2. Validate both migrations and pgTAP assertions in an isolated PostgreSQL environment, or obtain explicit approval to use backed-up synthetic hosted projects.
3. Complete the remaining request-code, grant-change, approve-each, correction, and withdrawal source workflows.
4. Provision independent direction-specific credentials without enabling public access.
5. Execute all 62 scenarios through the actual applications and record real evidence.
6. Perform the required independent security, privacy, clinical safety, accessibility, and integration review before any deployment approval.

## Release position

The work is suitable for branch-level engineering review only. It is not accepted, deployed, or enabled. The private demonstration gate, synthetic-data restriction, clinical caveats, production communications locks, instrument restrictions, and independent infrastructure boundaries remain unchanged.
