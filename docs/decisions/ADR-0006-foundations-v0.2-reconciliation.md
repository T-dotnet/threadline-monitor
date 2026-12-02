# ADR-0006: Reconcile Foundations and Reference Pack v0.2 additively

Date: 26 November 2026

Status: Accepted

## Context

The v0.2 pack combines current owner decisions, discovery drafts, original research, and historical product concepts. Some historical wording conflicts with later approved engineering decisions, especially the proposal that Monitor directly share The Thread data model with Navigator.

## Decision

Preserve the pack unchanged under `docs/foundations/v0.2` and preserve authorised originals under `references`. Keep active architecture, planning, decision, reference, and provenance documents separate and newer.

Explicit owner decisions and verified Phase 0 findings govern implementation. Monitor remains a standalone product with independent infrastructure. Evidence continuity is implemented through versioned contracts rather than a shared production database.

The Threadline Style Guide governs visual design. No Yonder material may be obtained or inspected.

## Consequences

Historical documents remain auditable without silently becoming active requirements. Phase 1 must resolve the material gaps recorded in `docs/phase-0/FOUNDATIONS_V0.2_RECONCILIATION.md` before implementation resumes.
