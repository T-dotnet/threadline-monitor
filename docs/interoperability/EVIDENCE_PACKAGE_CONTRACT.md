# Evidence Package contract

Version: 1.0 with legacy 0.1 compatibility

Date: 27 November 2026

Status: Monitor receiver and executable reference producer implemented for legacy 0.1 and synthetic Evidence Package 1.0. Navigator and SNAP-5 do not implement a supported external producer contract. Live cross-product integration remains unauthorised.

## Version 1.0 envelope

Evidence Package 1.0 represents a sealed source snapshot for governed import. Its envelope contains:

- `schemaVersion` set to `1.0`;
- a stable package ID, package kind, source system, source record ID and source version;
- export timestamp;
- subject external ID and namespace;
- sharing-authorisation reference, grant timestamp, granting role and scope;
- seal version, manifest hash, seal timestamp and optional guideline version;
- SHA-256 item-manifest checksum;
- one or more evidence items.

The required sharing scope is `monitor.evidence.import`. The package kind is `sealed_evidence_package`.

## Version 1.0 evidence item

Each item contains a stable source item ID and version, governed evidence category, draft, final or superseded status, recorded timestamp, informant, provenance, collection state, verification state and payload. An observation timestamp and superseded source-item ID are optional.

Supported categories are:

- developmental and clinical background;
- presenting concern;
- perspective;
- historical measurement;
- strength;
- support strategy;
- family priority;
- candidate goal;
- historical observation;
- document metadata;
- outstanding information;
- clinician finding.

Informants remain distinct as parent, teacher, child, clinician or document sources. Provenance records manual entry, questionnaire import, teacher submission, observation note, document upload or synthetic seed origin.

Where applicable, an item also records:

- instrument key, version, display name and definition hash;
- scoring-methodology key and version;
- original item responses with explicit collected state and raw value;
- source-document ID, filename, media type, checksum and recorded timestamp.

Allowed collected states are `answered`, `nil`, `not_applicable` and `not_collected`. Missing responses are not treated as zero.

## Legacy 0.1 compatibility

Monitor continues to accept the legacy 0.1 envelope used by the original synthetic fixture. It contains the stable package and source identifiers, export time, subject identifier and namespace, consent reference and scope, SHA-256 item checksum and evidence items.

Legacy support is a compatibility boundary, not the current cross-product contract and not evidence that Navigator or SNAP-5 implements a supported producer.

## Import rules

1. Reject unsupported schema versions.
2. Validate the item checksum before staging.
3. For version 1.0, require the Monitor import sharing scope and validate the sealed-package fields.
4. Never match a patient by name alone. Require the exact external identifier and namespace confirmation shown in preview.
5. Show import content, patient match, authority and conflicts before clinician confirmation.
6. Use source namespace, record, version and item ID for idempotency and duplicate prevention.
7. Preserve the original sealed package or immutable source snapshot separately from imported projections.
8. Preserve original dates, informants, raw responses, missingness, instrument identity, version and scoring provenance.
9. Materialise historical evidence without automatically converting it to a treatment baseline.
10. Create superseding versions rather than overwriting changed evidence.
11. Record authority, importer, mapping decisions, conflicts, duplicate outcome and import result in audit events.
12. A revoked upstream connection stops future access. Retained clinical records follow approved retention policy rather than automatic deletion.

## Implemented and external boundaries

- Monitor: legacy 0.1 and Evidence Package 1.0 parsing, validation, preview, exact patient matching, authority confirmation, immutable source preservation, duplicate prevention, historical materialisation and audit are implemented. Goal C adds an executable reference producer and signed local HTTP contract tests for valid, invalid, duplicate, mismatched, interrupted, corrected and withdrawn exchanges.
- Navigator: no supported producer, export interface or operational authorisation is implemented. The current workflow uses a synthetic Navigator fixture.
- SNAP-5: no authoritative SNAP-5 definition or supported Evidence Package producer is available to Monitor. The separate synthetic Measurement Exchange pathway uses interim SWAN and must not imply equivalence with SNAP-5.
- HealthLink: the implemented internal synthetic report-messaging workflow is separate from inbound Evidence Package import. No external transmission or partner acceptance is claimed.

This contract preserves independent infrastructure and does not authorise a shared database, shared credentials, unsupported endpoint or live data exchange.

## Goal C producer reference

`src/domain/exchange-producers.ts` is the canonical producer reference and `test/goal-c-interoperability.test.ts` is the executable cross-boundary test. The reference calculates the item checksum and sealed manifest descriptor from canonical JSON. It is not a public API and carries no operational partner credential.

The precise Navigator handover is recorded in `docs/interoperability/GOAL_C_CROSS_PRODUCT_HANDOVER.md`. At inspected Navigator commit `692f4468edccf83340d978d9978218a675465763`, the existing evidence model and release-seal machinery do not emit this contract.
