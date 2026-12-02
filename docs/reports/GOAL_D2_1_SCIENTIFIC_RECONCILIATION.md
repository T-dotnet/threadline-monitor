# Goal D2.1 scientific reconciliation

Date: 27 November 2026

## Outcome

The final v1.1 scientific handover has been reconciled against the cumulative Goal D2 implementation. The implementation preserves the current simple UX, uses governed progressive disclosure, and does not activate unreviewed scientific content for real-world clinical use.

The three states remain independent:

- `demo_visible` controls private synthetic demonstration visibility.
- `review_status` records scientific or expert review progress.
- `clinical_activation` controls real-world clinical activation.

No handover content is marked clinically endorsed. No real patient data, external PROMIS scoring service or restricted AAP table data was used.

## Final inventory

| Item | Reconciled result |
|---|---|
| Contextual explanations | UC-01 through UC-26 are present as 26 distinct governed use cases. The database also contains seven other established explanation rows outside this numbered inventory. |
| New explanations | 11 supplied records reconciled, including UC-16 through UC-26. |
| Existing explanation amendments | 23 supplied amendments reconciled without replacing newer cumulative behaviour. |
| Reference records | 19 supplied records reconciled. Four source aliases were matched to existing canonical IDs and 15 were inserted or updated under their canonical IDs. |
| Evidence mappings | All 43 supplied mappings are represented in the governed mapping set. The live database contains 109 total mappings across all phases. |
| Family and child content | 14 records loaded. Every record remains `not_activated`; essential safety and confidentiality content is configured as prominent. |
| Expert questions | CEQ-18 through CEQ-39 loaded. CEQ-32 now asks about the selected NHANES source. CEQ-40 was resolved as an internal engineering check and is not exposed as an expert question. |

## Superseding handover

| File | SHA-256 |
|---|---|
| `embedded-science-completion-v1.1.2.json` | `F03FE7EB5121943D8843323E1A8E24A273730933E40974FE629F97F0AA3554AE` |
| `reference-methodology-register-v1.1.json` | `47F8CFE8897BCBCF8B1F29E7436F6BAE42692395A488EC8AE6E1E65A7FD0FBC8` |
| `measurement-test-vectors-v1.1.json` | `5531B220A2E35F932BBFCB5E221355E4C6CA216C027BA2CE2AC8818F15C6B878` |

Earlier versions remain historical evidence only and are not the implementation authority.

## Required reconciliation flags

| Use case | Resolution |
|---|---|
| UC-02 | Matches server-controlled CDC LMS calculations using linear interpolation of L, M and S. CDC-G-04N is labelled as a comparison example and is not an acceptance test. |
| UC-03 | Now describes NHANES 1999-2008 age-group and sex-specific resting pulse brackets, the medication-exclusion caveat, and the restricted AAP table boundary. |
| UC-22 | Matches factual compatible-series differences. It does not display reliable-change or clinical-importance labels for SWAN or WFIRS-P. |
| UC-23 | Matches complete-response interim SWAN scoring, distinct WFIRS-P blank and not-applicable states, and the inactive local-only complete-response PROMIS boundary. |
| UC-24 | Distinguishes population reference comparison from targets, cut-offs and recommendations. It records NHANES as selected and Fleming as comparator-only. |
| UC-25 | Matches implemented clinician-authored co-occurring-condition records and makes no automated diagnosis or attribution. |
| UC-26 | Matches independent family monitoring, explicit sharing, separate provenance and the clear statement that no connected care team is reviewing entries. |

## Residual inconsistencies resolved

- CEQ-32 now addresses NHANES suitability and its medication-exclusion caveat.
- The former Fleming verification dependency has been replaced with completed NHANES Tables 2 and 3 verification.
- Fleming remains a comparator-only Evidence Library record.
- UC-23 now states complete-response, local, form-specific PROMIS scoring only if content, tables, rights and approval are later supplied.
- UC-10 retains three to five minute parent and one to three minute child routine targets. Ten and five minutes are planning ceilings, with explicit clinician-justified exceptions.
- WFIRS-P blank and not-applicable states remain distinct. Neither state is recoded to zero, and no incomplete score is treated as clinically valid without an approved minimum.

## Safeguarding and simplicity

Independent-family and child collection surfaces now present their non-monitoring and emergency boundaries prominently. Detailed scientific rationale, limitations and provenance remain behind progressive disclosure. Default clinical and family screens retain their existing hierarchy and do not add interpretation, alerts or treatment recommendations.

## Outstanding expert gates

The genuine expert questions remain open for clinical, psychometric, licensing or legal review. Important gates include Australian endorsement of the US growth and pulse references, AAP table permission and pairing rules, PROMIS form permissions and tables, WFIRS-P minimum completion and younger-child suitability, RCADS-25 permission scope, SDQ electronic permission, child safeguarding policy and responsible clinical ownership.
