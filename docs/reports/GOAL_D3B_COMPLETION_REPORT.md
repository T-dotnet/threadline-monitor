# Goal D3B completion report

Date: 28 November 2026
Branch: `goal-d3-the-thread`

## Outcome

Goal D3B has completed the first genuine SNAP-5 to Monitor service integration in the Threadline ecosystem. The actual SNAP-5 Worker, actual SNAP-5 database, actual Monitor Worker code and actual Monitor database completed a dedicated synthetic journey. No Navigator code or infrastructure was changed.

The final journey passed 32 of 32 checks. It covered family initiation, clinician initiation with family authorisation, invitation preview and redemption, identity mismatch refusal, initial sharing, automatic subsequent sharing, approve-each sharing, scope narrowing and expansion, parent and teacher attribution, duplicate prevention, retry and recovery, withdrawal, source disconnection, reconnection, authority suspension and incompatible-baseline refusal.

This is deployed private synthetic functionality. It is not accepted for clinical use, public release or authoritative SNAP-5 use.

## Strategic differentiators

- Radical Simplicity: connection controls remain in the existing progressively disclosed Settings panel. No new top-level route or routine clinical screen was added.
- Embedded Science: instrument identity, version, definition hash, informant and missing clinical approval remain explicit. Provisional evidence cannot be promoted into a compatible series or baseline.
- Connected Ecosystem: SNAP-5 and Monitor now exchange authorised versioned evidence while preserving independent infrastructure, authentication, authority and audit records.
- Seamless Integration: durable signed synchronisation, idempotency, retries and provenance work without changing standalone operation or creating a shared service.

## Feature-register delta and exclusions

The 42 Goal D3 implementation requirements and all 62 canonical acceptance scenarios are reconciled in the machine-readable registers. Three scenarios now pass using actual applications, one is explicitly blocked by instrument permissions, 28 remain blocked by Navigator approval and 30 retain fixture-only evidence. The canonical Monitor benchmark and all 33 exclusions are unchanged.

No EMR, practice-administration expansion, real clinical use, public access, reverse clinical writeback, real-document transfer, live communication, live HealthLink, Goal D4 or Goal E functionality was introduced.

## Implemented and deployed

### SNAP-5 source

- Versioned connection invitations, grants and source connection records.
- Family-controlled connection creation and revocation.
- Clinician-request redemption that still requires the current family authority.
- Idempotent concurrent request redemption with one issued invitation.
- Signed partner routes, durable nonce replay protection and scoped credentials.
- Response-only provisional registry export snapshots with source and informant attribution.
- Automatic and approve-each transfer modes.
- Grant narrowing and expansion with the grant event ordered before newly eligible items.
- Immutable outbox, acknowledgement, withdrawal and final disconnection delivery.
- Explicit no-correction capability boundary for the current provisional registry.
- Authority withdrawal that emits suspension and withdrawal controls.

### Monitor receiver

- External subject links, connection requests and product connections.
- Family and clinician initiation paths with patient-scoped authority checks.
- Durable inbox, leases, acknowledgements, retry, dead-letter and cursor reconciliation.
- Identity mismatch refusal and independently auditable request fulfilment.
- Response-only received evidence with immutable source snapshots and original informants.
- Clinical review state kept separate from automatic synchronisation.
- Incompatible provisional evidence prevented from joining a confirmed series or baseline.
- Source withdrawal, source disconnection, link revocation and authority suspension propagation.
- Scheduled synchronisation remains configured every 15 minutes.
- Opaque and legacy Supabase server-key handling at the Worker boundary.

## Genuine acceptance evidence

The final acceptance artifact was generated at `2026-11-27T21:27:06.103Z` and contains only hashed record references. It records two dedicated synthetic patients, three source connections and 32 passing checks.

Acceptance classification is intentionally narrow:

- D3-AT-03 passed using actual applications.
- D3-AT-04 passed using actual applications.
- D3-AT-45 passed using actual applications.
- D3-AT-44 is blocked by instrument permissions and an approved compatible scoring methodology.
- Direct SNAP-5 to Monitor analogues of replay, concurrency, grant, failure, withdrawal, disconnection and authority scenarios passed, but scenarios that specify Navigator or all three products remain blocked or fixture-only.
- No contract stub replaced SNAP-5 or Monitor in the 32-check journey.
- Teacher rounds beyond the first were created as valid synthetic registry assignments because the provisional registry UI permits one initial teacher invitation per assessment. Their completion used the actual SNAP-5 assignment APIs.
- Monitor routes were exercised through the actual local Worker module against hosted services because the existing private-gate password is not retrievable from Cloudflare. The hosted Monitor partner endpoint and hosted SNAP-5 partner endpoint were both exercised directly.

## Safety and governance

- Both environments remain private and synthetic only.
- Anonymous application and API access returns HTTP 401.
- Monitor `robots.txt` returns HTTP 200 and continues to disallow indexing.
- Partner requests use independent direction-specific HMAC credentials.
- The final Monitor inbound credential is registered in the persistent, audited integration registry with a seven-day synthetic validity window enforced at the nonce boundary.
- SNAP-5 inbound scopes are limited to connection establishment, sync read, acknowledgement and connection revocation. No content scope is granted.
- Real document transfer remains disabled. The ungranted content route returned HTTP 403.
- No item wording, score, report, real document or external communication was transferred.
- Automatic synchronisation does not create clinical confirmation or a treatment baseline.
- The authoritative SNAP-5 definition, scoring, licence and export permissions remain unavailable.

Research and clinical governance remain unchanged. The direct pathway provides research-ready version and provenance controls, but it does not establish an approved measurement protocol, causal treatment interpretation, professional registration verification or clinical release. Decisions D-216 to D-220 and the Goal D3B provenance and reference entries record the new boundaries.

## Defects found and remediated

1. The source establishment replay response omitted parts of the original claim. The source now returns the complete claimed invitation, grant and connection for safe replay.
2. Scope expansion could publish newly eligible items before the new grant event. Grant change now precedes item release.
3. Monitor's sync service role lacked the narrow connection-cursor read required by the Worker. A specific service-role read grant was added.
4. PL/pgSQL variable names collided with returned columns in item commit paths. Variables were disambiguated.
5. Source disconnection referenced an obsolete column name and did not preserve a valid link-revocation actor. Both were corrected.
6. Duplicate item delivery did not advance the receiver cursor. Duplicate commit now advances the cursor and reconciles the historical committed case.
7. Monitor omitted `connection.suspended` from control-event dispatch. Authority suspension is now committed explicitly.
8. Monitor treated opaque Supabase server keys as bearer JWTs. Service headers now support opaque server keys without an invalid Authorization header.
9. Hosted receiver credential rotation initially lacked the governed credential metadata required by nonce replay protection. The final inbound credential was registered through the audited administrator workflow.

## UX and screenshots

The existing visual structure and Threadline design system were unchanged. The Connected Products panel remains progressively disclosed in Settings. A local browser regression check against the real Monitor Supabase environment confirmed family and clinician shells render with the synthetic-only label. The screenshots captured during verification show the family Settings and clinician Home states.

The dedicated D3B QA fixtures are service-acceptance records, not curated showcase patients. They were not promoted into a visual demonstration dataset. The direct exchange is therefore evidenced by the redacted acceptance artifact and persistent database records rather than a patient-facing showcase screen.

## Benchmark

The canonical 269-row benchmark remains:

| Status | Count |
| --- | ---: |
| Verified | 187 |
| Partial | 43 |
| Not started | 1 |
| Decision required | 2 |
| Deferred | 2 |
| Blocked | 1 |
| Excluded | 33 |
| Total | 269 |

No canonical status was upgraded. Goal D3B proves supplementary connected-product behaviour, but the related canonical rows retain licensing, Navigator, clinical, privacy, security or formal acceptance dependencies.

## Completion status

Direct SNAP-5 to Monitor engineering is complete for the currently authorised provisional, response-only synthetic pathway. Goal D3B is ready for product owner review.

Navigator J-01 to J-08 remain pending Jesse's approval. Goal D4 and Goal E have not commenced.
