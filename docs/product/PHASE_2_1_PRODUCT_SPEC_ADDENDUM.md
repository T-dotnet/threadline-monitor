# Product specification addendum: Instrument Library

Date: 26 November 2026

Status: deployed to the private synthetic demonstrator

Monitor provides an administrator-only Instrument Library containing the seven governed target families in the active Measurement Register. Catalogue metadata, licensing records, technical readiness, clinical approval, lifecycle and availability are separate persisted concerns. Ordinary clinicians and families cannot access the catalogue or licensing register.

Deployed questionnaire definitions are immutable, versioned, content-hashed and introduced through source verification, licensing review, automated validation, code review and deployment. The administrator interface is not an authoring system. It provides search, filters, read-only previews through the live renderer, scoring metadata, aggregate usage, audit history and controlled synthetic activation. Technical administrators cannot approve clinical use.

Metadata-only entries contain no instrument wording or scoring rules. Retiring or deactivating a version stops new synthetic collection but preserves historical responses, results, source snapshots and calculation provenance.

The supplied v0.1 product specification under `docs/specification` remains an immutable historical source record. This addendum, the active architecture and the decision log govern the Phase 2.1 implementation.
