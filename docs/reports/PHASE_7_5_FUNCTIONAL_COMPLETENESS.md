# Phase 7.5 functional completeness reconciliation

Date: 26 November 2026

## Outcome

All 269 canonical requirements were retained and reconciled. Every one of the 91 baseline Partial or Not started rows has a Phase 7.5 classification and a row-level explanation in `PHASE_7_5_OUTSTANDING_REQUIREMENTS.csv`.

| Status | Phase 7.4 baseline | Phase 7.5 |
|---|---:|---:|
| Verified | 124 | 124 |
| Partial | 53 | 57 |
| Not started | 38 | 30 |
| Excluded | 33 | 36 |
| Decision required | 11 | 12 |
| Deferred | 9 | 9 |
| Blocked | 1 | 1 |

The movement is deliberately conservative. Four requirements moved from Not started to Partial because Phase 7.5 supplies an executable or independently usable foundation but not independent outcome evidence. Three requirements in the domain explicitly titled diagnostic and service features deliberately outside Monitor moved to Excluded. Requirement 14.06 moved to Decision required because its acceptance condition must be defined as either an exact navigation count or a maximum navigation budget.

## Outstanding classification

| Classification | Rows | Interpretation |
|---|---:|---|
| Clinical approval dependency | 28 | Requires appointed clinical authority, approved protocols or psychometric review |
| Usability deficiency | 16 | Requires independent accessibility, task or burden evidence, or further restrained presentation work |
| External integration dependency | 15 | Requires a partner interface, agreement, sandbox, compliance process or live approval |
| Instrument licensing dependency | 9 | Requires authoritative content, scoring and reproduction rights |
| Genuine engineering gap | 6 | Bounded engineering or operational evidence remains achievable |
| Regulatory or governance dependency | 4 | Requires accountable owners, specialist advice or approved operating model |
| Incomplete user journey | 4 | Internal foundation exists but operational or independent evidence is incomplete |
| Deliberately excluded functionality | 4 | Outside Monitor's focused intended purpose |
| Deliberately deferred functionality | 3 | Sequenced beyond the frozen synthetic demonstrator |
| Overlapping acceptance requirement | 1 | Preserved canonical row shares evidence with another requirement |
| Product owner decision | 1 | Acceptance condition needs owner definition |

## Engineering gaps addressed

- External teacher participation notice and child assent or sharing context are enforced by the database RPC, not only the UI.
- Risk-based security invariants verify RLS coverage, hardened `security definer` search paths, private-gate headers and locked observability.
- Professional clinical and family PDF generation is exercised through multi-page, multi-informant, evidence, physical-health and draft paths.
- Restricted communications now have unit coverage for authentication, allowlisting, sensitive-content rejection, batch bounds, provider acceptance and fail-closed empty-recipient behaviour.
- A coherent synthetic evaluation set covers flagship longitudinal, independent family, initial baseline, active treatment monitoring and continuing-care states.
- Operational, recovery, evaluation, accessibility, security and stage-specific release gates have executable procedures and honest limitations.

## Preserved boundaries

The reconciliation does not make clinical approval, licensing, regulatory, external integration, independent usability, penetration-test or commercial-readiness claims. It does not introduce a general inbox, full diagnostic assessment, speculative research platform or live HealthLink connection.
