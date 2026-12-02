# MON-011 expert evaluation readiness assessment

Date: 1 December 2026

## Decision

Threadline Monitor is technically ready to be prepared as an isolated hosted candidate for private synthetic clinical expert evaluation. The current hosted MON-004 candidate does not include MON-010 and must not be represented as the final candidate.

## Experience coverage

| Area | Readiness | Boundary or next evidence |
| --- | --- | --- |
| Clinician onboarding and patient management | Ready | Re-run authenticated hosted journeys, including zero, one and fifty clients. |
| Family and caregiver experience | Ready | Use a dedicated writable family workspace and preserve shared cases as read-only. |
| Youth experience and assent | Technically ready | Run Y-01 to Y-12 hosted and obtain clinical review of wording, confidentiality and response policy. |
| Teacher participation | Ready | Verify a fresh dedicated invitation, expiry, revocation and result visibility without altering curated invitations. |
| Measurement plans and scheduling | Ready | Verify transactional confirmation, failed-save recovery and completion suppression. |
| Longitudinal trajectories | Ready | Verify informant separation, incompatible-instrument separation and mobile presentation. |
| Medication and intervention history | Ready | Clinical experts assess usefulness. No causality claim is permitted. |
| Physical health and tolerability | Ready within factual boundary | Raw trends and structured tolerability are available. BP centiles and abnormal flags remain withheld pending approved methods. |
| Goals, strengths and observations | Ready | Verify lifecycle history, rollback-safe audit events and report presentation. |
| Living Thread | Ready | Confirm story-first clinician and family journeys with dedicated fixtures. |
| Clinical review preparation | Ready | Use dynamic variants and retain clinician authorship and approval. |
| Clinical reports | Ready | Confirm generated artifact byte equivalence and approved artifact access. |
| RCADS-25 Youth and Caregiver | Ready for hosted acceptance | Full local application and database acceptance passed. Hosted and clinical review remain. |
| SNAP-5 | Ready only for governed response import | No score, threshold or equivalence with SWAN is permitted until the authoritative methodology is approved. |
| Navigator evidence import | Ready in isolated integration boundary | Primary connection requires Jesse and product-owner approval. |
| Privacy, permissions, security and audit | Technically ready for synthetic evaluation | Independent privacy, security and accessibility assurance remain production gates. |
| Synthetic reference patients | Ready | Final candidate must include dedicated clean, partial and complex fixtures plus isolated reviewer workspaces. |

## Material limitations shown to reviewers

- Synthetic data only.
- Not approved for patient care or commercial release.
- SNAP-5 is response-only and unscored in Monitor.
- RCADS-25 outputs are factual measurements, not diagnoses, alerts or treatment recommendations.
- No automated patient-specific clinical interpretation or treatment-effect claim.
- SMS receipt, primary Navigator connection and live HealthLink are not part of this evaluation.
- Human usability, screen-reader, clinical safety and product acceptance findings are being collected, not presupposed.

## Evaluation entry criteria

1. The approved isolated candidate is deployed from the recorded commit.
2. Migrations, definitions and fixtures have checksums and recovery evidence.
3. Database, RLS, privilege, regression, dependency and health checks pass.
4. Product-owner clinician and family access is verified.
5. Each reviewer has an isolated writable practice and family workspace.
6. Shared reference cases are read-only.
7. The known limitations are included in reviewer instructions.
8. No external communication is sent without separate approval.

## Exit criteria

- Founder walkthrough completed with decisions recorded.
- Ken's independent package completed with every result classified Passed, Partial, Failed or Not tested.
- Jesse records J-01 to J-08 and protected Navigator decisions.
- Clinical experts complete the structured protocol.
- Material safety, permission, calculation and data-integrity defects are remediated and retested.
- Human evidence is not converted to Verified until its stated acceptance criterion is met.

## Conclusion

The candidate is coherent enough to answer the clinical product questions. Further speculative feature work before evaluation would add risk and delay without resolving the evidence gaps that remain.
