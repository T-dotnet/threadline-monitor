# Phase 7.2 simplicity audit

Date: 26 November 2026

## Outcome

The approved UX direction is preserved. Monitor keeps action first, patient second and administration contextual. Clinicians see Home, Patients and Settings. Families see Home and Settings. Administrators receive governance tools only in their own experience. The benchmark wording that refers to four clinician and three family items does not match the current, simpler implementation, so requirement 14.06 remains unverified pending owner reconciliation.

## Workflow findings

| Area | Finding | Resolution or disposition |
|---|---|---|
| Entry | Sign-in, clinician request, family registration and recovery were previously incomplete | Phase 7.1 provides a single branded entry surface with progressive disclosure |
| Clinician home | Dense patient administration would obscure action | Default remains a concise next-action list with patient details one step away |
| Family home | Multiple-child and invitation tasks could compete | Child cards remain primary; creation and invitations use restrained secondary panels |
| Patient record | Measurement, treatment, thread and authority are deep capabilities | Five patient tabs contain complexity without adding global navigation |
| Long histories | Repeated synthetic acceptance runs made requests and reports visually dense | Default overview now shows six prioritised requests and four latest reports, with explicit full-history controls |
| Care team | Practice affiliation could imply broad access | All access actions remain patient-scoped and explicit |
| Export | Portability could require a separate module | One Profile action creates a versioned JSON record and audit event |
| Evidence | Scientific depth could clutter clinical work | Evidence Library stays in settings and contextual rationale uses expandable disclosures |
| Instruments | Licensing states could distract users | Governance detail remains administrator-only; unavailable forms never appear as usable |
| Communications | Provider configuration could enter routine screens | Administration and cost controls stay separate from notification preferences |
| Integrations | Synthetic mechanics could be mistaken for live service | Each workflow labels simulated transport and preserves standalone use |

No additional required clinical field was added during Phase 7.2. The structured export reuses existing records and therefore creates no duplicate entry. Mobile layouts retain stacked cards, scrollable patient tabs and touch targets from the Threadline primitives. Progressive disclosure changes presentation only. Every stored request and report remains available.

## Remaining UX refinements

Formal task timing, independent accessibility review, assistive-technology testing, recovery usability with real email delivery, mobile testing across representative devices, empty-state review, error-message review and production support content remain open. These should be evidence-led refinements, not a redesign.
