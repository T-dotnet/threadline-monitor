# Goal C cross-product implementation handover

Date: 27 November 2026

Status: Precise implementation handover only. Navigator and SNAP-5 were inspected read-only and were not modified or deployed.

## Monitor executable references

- `src/domain/exchange-producers.ts` produces Evidence Package 1.0, Measurement Exchange 1.0 and correction or withdrawal controls.
- `src/domain/partner-api-security.ts` signs and verifies scoped partner requests.
- `src/domain/synthetic-contract-receiver.ts` provides the isolated receiver behaviour used by real local HTTP contract tests.
- `test/goal-c-interoperability.test.ts` is the executable acceptance reference for successful, invalid, mismatched, duplicate, unsupported, unauthorised, expired, interrupted and withdrawn transfers.

These are reference implementations for supported future adapters. They do not create a public Monitor endpoint or authorise a live transfer.

## Navigator producer handover

Reference repository commit inspected: `692f4468edccf83340d978d9978218a675465763`.

Relevant existing Navigator implementation:

- `apps/navigator/src/lib/outputs/evidence-model.ts` assembles item-level evidence with source, reporter, dates, collected state, raw values, lifecycle and provenance.
- `apps/navigator/src/lib/outputs/release-seal.ts` and `apps/navigator/src/lib/crypto/seal-signing.ts` provide release-seal foundations.
- `apps/navigator/src/lib/outputs/sealed-pdf-package.ts` packages approved PDF output.
- `apps/navigator/src/lib/package/index.ts` supports Navigator package assembly.

No Evidence Package 1.0 producer, `packageKind` envelope or `monitor.evidence.import` transfer scope was found at the inspected commit.

Required Navigator work, subject to separate authorisation:

1. Add a server-side Evidence Package 1.0 adapter next to the existing sealed output pipeline. Do not place partner credentials in browser code.
2. Map each exported item to a stable source item ID and version, governed category, status, original observation and recording dates, informant, provenance, explicit collected state, verification and raw payload.
3. Preserve instrument key, version, definition hash, scoring-method identity and version, original responses and missingness when permission permits export.
4. Create a stable source record ID and monotonically controlled source version. Corrections must supersede a prior item or package rather than rewrite it.
5. Require an explicit sharing authorisation containing `monitor.evidence.import`, subject identifier and namespace. Show minimum-necessary content before parent or clinician confirmation.
6. Calculate the SHA-256 item checksum and sealed manifest descriptor using the Monitor producer reference. Retain the generated package as immutable export evidence.
7. Submit through a separately provisioned server-side partner adapter using signed requests, nonce, timestamp and idempotency key. Retry only with a new nonce and the same idempotency key.
8. Run Monitor's executable producer and receiver scenarios unchanged. Add Navigator-owned tests proving its model-to-contract mapping and correction behaviour.

No source document bytes should be included by default. Document metadata and checksum are sufficient unless content transfer is separately authorised, licensed and security reviewed.

## SNAP-5 producer handover

Reference repository commit inspected: `079e79c76f46754f20a1031b6401da73daa06a64`.

No Measurement Exchange implementation, Monitor import scope or export adapter was found at the inspected commit.

Required SNAP-5 work, subject to separate authorisation:

1. Add a server-side Measurement Exchange 1.0 producer after a response is final and the user voluntarily selects Monitor transfer.
2. Preserve the actual instrument identity and version. The current synthetic environment uses interim SWAN and must emit `swan`, not `snap-5`.
3. Include definition hash, original response state and raw value, informant identity, measured, submitted and exported dates, scoring-method identity and version, answered counts and explicit `missingAsZero: false`.
4. Require an authority containing `monitor.measurement.import`, plus an exact external patient identifier and namespace chosen through an authorised linking flow.
5. Retain an immutable export record and stable source record version. Use transfer controls for corrections and withdrawals. Withdrawal must not silently delete a clinical record already retained by Monitor.
6. Use server-side signed partner requests with scoped credentials, expiry, revocation, replay protection and idempotency.
7. Run the Monitor executable exchange suite and add SNAP-5-owned tests for the exact producer mapping.

Authoritative SNAP-5 content, rights and a supported live product agreement remain mandatory before any authoritative SNAP-5 exchange claim.

## Shared restrictions

- No shared database, credentials, authentication tenant or deployment dependency.
- No fuzzy patient matching or matching by name alone.
- No automatic conversion of historical evidence into a treatment baseline.
- No silent combination of instrument versions or informants.
- No live transfer until privacy, security, product, clinical and contractual gates are satisfied.
