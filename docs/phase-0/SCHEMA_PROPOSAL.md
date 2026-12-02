# Schema proposal

Status: Logical model only. No database migration has been created.

## Design rules

- Raw evidence is immutable after submission.
- Corrections append a new version linked with `supersedes_id`.
- Every collection occasion pins the exact instrument version and question definition.
- Source reporter, actual contributor, data-entry actor, assistance, and ingestion provenance are separate fields.
- Missing, nil, not applicable, outstanding, expired, and zero are distinct.
- Derived results never replace raw item responses.
- External identifiers are namespaced and cannot match patients by name alone.
- Every patient-owned row has an explicit patient foreign key, even when reachable through another table.

## Bounded table groups

### Identity and authority

`profiles`, `patients`, `guardian_relationships`, `clinician_profiles`, `practices`, `practice_memberships`, `care_relationships`, `consent_grants`, `contributor_grants`, `invitation_tokens`.

### Evidence and import

`evidence_packages`, `evidence_package_versions`, `evidence_items`, `evidence_documents`, `external_identifiers`, `import_runs`, `import_conflicts`.

### Instruments and collection

`instrument_definitions`, `instrument_versions`, `instrument_domains`, `instrument_items`, `instrument_response_options`, `collection_requests`, `response_sets`, `item_responses`, `derived_results`.

### Care record

`treatment_events`, `adherence_observations`, `tolerability_observations`, `physical_observations`, `goals`, `goal_observations`, `everyday_observations`, `care_events`.

### Review and output

`review_drafts`, `review_sections`, `signed_reviews`, `reports`, `report_versions`, `report_claim_sources`, `sharing_grants`, `download_tokens`.

### Operations and integration

`schedules`, `outbox_messages`, `integration_events`, `integration_attempts`, `audit_events`.

## Required invariants

1. Published instrument versions and their items cannot be updated or deleted.
2. Submitted response sets cannot be updated or deleted.
3. A response item's instrument version must match its response set.
4. A derived result records algorithm identifier, version, inputs, value, units, and computed timestamp.
5. Import uniqueness uses source namespace, record ID, source version, and item ID.
6. A released report is immutable. A correction creates a new version.
7. Revoked contributor access fails both application authorisation and RLS tests.
8. Audit events are append-only and exclude clinical payloads unless specifically approved.

