# Phase 2.1 Instrument Library reconciliation

Date: 26 November 2026

Status: implemented and awaiting owner acceptance

## Scope conclusion

The v1.1 Instrument Library and Measurement Governance Specification is compatible with the completed Phase 2 foundation. Phase 2.1 adds an administrative governance layer and broader response-schema readiness without changing submitted measurements, SWAN identity, original responses, source snapshots, scoring provenance, patient access rules or the approved clinician and family information architecture.

## Requirement coverage

| Requirement | Phase 2.1 result |
|---|---|
| Dedicated Instrument Library | Administrator-only catalogue and detail experience implemented |
| Seven target families | SNAP-5, SWAN, RCADS-25, SDQ, WFIRS-P, CGI-S / CGI-I and Pittsburgh Side Effects registered |
| Vanderbilt excluded | No target catalogue or licensing entry; historical references retained |
| Persistent licensing records | Independent Monitor table with version, owner, source, permission, scope, restrictions, questions, owner and verification date |
| Separate statuses | Technical, licensing, clinical, lifecycle and availability fields persist independently |
| Controlled versions | Code-deployed definitions retain version, release date, hash, sources and activation state |
| Read-only previews | Actual configurable renderer reused in non-editable mode |
| Governed activation | Server-side administrator RPC validates technical, licensing and lifecycle gates, requires a reason and audits the change |
| Administrative audit | Licensing review and availability changes create immutable audit events |
| RCADS-25 readiness | Request 810 metadata, authoritative source links, youth and caregiver distinction and outstanding permission gates recorded; content remains unavailable |
| No unrestricted authoring | No API, RPC or UI can create or rewrite definitions or scoring methods |
| Metadata-only catalogue | Six unresolved families have no exposed questionnaire content |
| Existing Phase 2 behaviour | Preserved by additive migration and regression suite |
| Production bundle advisory | Resolved with route-level lazy chunks and no new application framework |

## Deliberate limitations

- Only interim SWAN has a deployed definition and is available for private synthetic testing.
- RCADS-25 authoritative digital files have not been imported. No wording, response options, scoring tables or norms are present.
- Supporting permission document upload is deferred until restricted-storage retention, malware scanning and access policies are approved.
- Technical administrators can record licensing reviews and synthetic availability. They cannot record clinical approval or clinical activation.
- Clinical programme availability, default schedules and ordinary-clinician measurement-plan selection remain future work.
- Conditional questionnaire logic is not yet implemented. The schema and renderer cover the other required base response forms.
- Aggregate usage is family-level and deliberately excludes patient identifiers.

## Material decisions still required

1. Confirm whether UCLA request 810 covers longitudinal Monitor use and the intended scoring and norm implementation.
2. Nominate an appropriately authorised clinical approving authority and approve the clinical review workflow before any instrument is marked clinically approved.
3. Approve retention, access, malware scanning and deletion controls for restricted licensing documents before upload is enabled.
4. Confirm wider distribution and adapted digital presentation rights for SWAN beyond the current private synthetic demonstrator.

Phase 3 must not commence until this Phase 2.1 completion is reviewed and accepted.
