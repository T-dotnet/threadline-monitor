# Blockers and owner decisions

These decisions are required before Phase 1 or the named later gate. Recommended options are included to make review concrete.

## Required before Phase 1

1. Approve creation of the private `Threadline-Org/threadline-monitor` GitHub repository and the initial push from this local repository.
2. Approve the standalone React, Vite, Worker, and Supabase direction in ADR-0002.
3. Confirm whether Threadline may copy and adapt specific source files from Navigator's private `packages/ui`, or whether Monitor must independently recreate the tokens and behaviours from approved design specifications.
4. Confirm whether an Australian Supabase region is required and acceptable, or select another hosting and data-residency approach. No hosted environment should be provisioned until this is answered.
5. Name the clinical owner who can approve instrument content, scoring, schedules, report language, and safety limits.

## Required before instrument implementation

6. Decide whether Monitor's initial core is SWAN, a future SNAP-5 definition, or a clearly synthetic test instrument. The current reference repository provides interim SWAN, not SNAP-5.
7. Obtain written permission and intended-use confirmation for the chosen instrument, including repeated monitoring, item wording, scoring, respondents, recall period, and distribution.
8. Approve whether domain means may be stored and displayed. The current `snap5` implementation calculates means only for fully complete SWAN response sets.

## Required before integration claims

9. Assign owners for a versioned Navigator export schema and a SNAP-5 structured export endpoint. Neither exists as a supported external contract today.
10. Decide the patient matching ceremony and external identifier namespaces. Name-only matching must remain prohibited.
11. Obtain HealthLink profile, sender eligibility, recipient directory, acknowledgement, sandbox, and commercial details before choosing a message type or enabling transport.

## Required before any clinical or real-data release

12. Approve guardian, child assent, confidentiality, clinician verification, and shared-care policies.
13. Complete privacy, security, clinical safety, regulatory classification, retention, deletion, backup, and incident-response reviews.
14. Approve contemporary Australian clinical schedules, checklists, growth references, and report wording.

## Recommended defaults for review

- Build Phase 1 with a synthetic non-clinical test instrument until rights and clinical approval are complete.
- Reimplement reference patterns independently, with selective source reuse only after written approval.
- Use a local Supabase stack first. Delay all paid and hosted provisioning.
- Make the first vertical slice one patient, one guardian, one clinician connection, one scoped request, one persisted synthetic response, and one access audit trail.

