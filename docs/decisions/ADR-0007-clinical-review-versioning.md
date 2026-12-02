# ADR-0007: Versioned clinical reviews and approved artifacts

Date: 26 November 2026
Status: accepted for the synthetic demonstrator

## Context

Phase 5 requires resumable clinical reviews, factual source reuse, clinician-confirmed decisions, family communication and professional reports. Historical evidence and clinical working content must remain traceable without allowing approved artifacts to change silently.

## Decision

Each review is a patient-scoped, persistent instance pinned to a versioned provisional configuration and a frozen source snapshot. Sections save independently and may be completed in any order. The clinician owns findings and decisions.

Care plans, clinician reports and family summaries have independent version and approval lineage. Approved versions are immutable. An amendment creates a new draft that supersedes the earlier approved version. The family receives only an approved family-audience projection.

Deterministic factual synthesis is used for Phase 5. No external AI service, clinical recommendation engine or prescribing logic is introduced. Provider-independent delivery records remain synthetic until a supported partner interface and separate approval exist.

Exact duplicate measurement correction uses an append-only exclusion ledger. Original measurement results are retained, one result is identified as canonical and the excluded result does not participate in active calculations or review snapshots.

## Consequences

The application can reproduce the information and configuration used for every review, resume drafts safely and demonstrate amendment history. Separate audience approvals are currently required. Whether to combine them into one approval action remains an owner decision. The configuration remains provisional and cannot support clinical-use claims without an appointed clinical authority and formal review.
