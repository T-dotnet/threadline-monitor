# Goal D2.1 instrument scoring and governance matrix

Date: 27 November 2026

| Instrument family | Technical position | Missing-response rule | Rights and clinical gate | Demonstrator availability |
|---|---|---|---|---|
| Interim SWAN | PhenX px121502 items with domain means only. No total, threshold, norm or SNAP-aligned transform. | All required responses must be present under the retained conservative configuration. Missing is never zero. | Authorised interim synthetic use. Clinical review of the missing-data profile remains open. | Active for synthetic use. |
| SNAP-5 | Instrument-independent engine and contracts are ready. No authoritative definition is loaded. | Not defined. | Authoritative versioned definition and permission required. | Unavailable. |
| WFIRS-P | Domain means are supported with original responses retained. | Blank and explicit not-applicable are separate states. Both are excluded from numeric means and separately reported. No minimum-completion claim is made. | Demonstration permission and commercial scope require confirmation. Younger-child suitability and clinical interpretation remain open. | Synthetic demonstration only. |
| CGI-S and CGI-I | Clinician-entered ordinal values only. Monitor does not generate a rating. | `0` means not assessed where the governed definition permits it. | Wording and reference-point review remain open. | Active for synthetic clinician entry. |
| PROMIS paediatric and parent-proxy sleep forms | Generic local table-scoring boundary is implemented and tested with unrestricted synthetic fixtures. | Complete response only. No prorating. Incomplete forms are not scored. | Exact form content, form-specific official tables, licence and clinical approval required. No external scoring transmission is permitted. | Metadata shell only. |
| RCADS-25 | Universal engine can represent the form and its versioned method. No unapproved definition is loaded. | Developer rules must be pinned per scale and version before activation. | UCLA request 810 must be reviewed for private demonstration, commercial, EHR and longitudinal scope. | Metadata only, pending permission review. |
| SDQ | Universal engine can represent the form and method. | No active scoring method. | Electronic use requires Youthinmind authorisation. | Unavailable. |
| CSHQ | Generic questionnaire support exists. | No active scoring method. | Authoritative definition and reproduction rights unresolved. | Unavailable. |
| Threadline tolerability check | Structured item-level factual observations. No composite score by design. | Missing, not asked and reported states remain explicit. | Threadline-authored content remains subject to clinical review. | Active for synthetic use. |
| Pittsburgh side-effects measure | No content or scoring definition is loaded. | Not defined. | Rights and authoritative version unresolved. | Unavailable. |

## Longitudinal rules

- Different instruments, versions, scoring methods, informants and raters are never silently combined.
- Raw differences are shown only for compatible series.
- SWAN and WFIRS-P do not receive reliable-change or clinical-significance classifications.
- PROMIS score uncertainty may be added only when an authorised form-specific table provides an authoritative standard error.
- Proposed University of Melbourne work on monitoring-interval reliability remains a research question, not an agreed collaboration or product claim.
