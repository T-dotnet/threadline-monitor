# MON-015 report fidelity resolution matrix

Date: 2 December 2026

Scope: Approved essential corrections from the final design-fidelity review. All artifacts use synthetic records and the existing governed generation, approval, immutable storage and retrieval workflow.

| Reference | Resolution | Evidence | Status |
|---|---|---|---|
| C1 | Noah's original 4 November and 25 November medication rows remain preserved. Append-only correction links now replace their current-record meaning with 20 mg each morning confirmation entries. A clinical review sheet records the proposed corrected example for qualified approval. | Migration `20261202000200_mon015_report_fidelity_corrections.sql`, audit event and clinical example review sheet | Complete, clinical approval pending |
| C2 | Sleep entries now use the retained raw response level and no longer repeat `Parent reported Answered`. | Clinical report pages 3 and 4 | Complete |
| C3 | Repetitive treatment-effect wording was consolidated. The report retains one direct limitation and one provenance statement. | Clinical report page 5 | Complete |
| C4 | Page one now includes three progress summary tiles, current treatment, latest concern, physical status, outstanding information and review decisions. | Clinical report page 1 | Complete |
| C5 | CGI-I values are shown as whole-number discrete clinician observations with anchors, not as a continuous chart. | Clinical report page 2 | Complete |
| C6 | SWAN parent and teacher series remain separately identifiable in combined subscale charts. Numbered treatment markers supply chronology only, with an explicit no-causation statement. | Clinical report page 2 | Complete |
| F1 | The family summary now includes strengths and the outstanding teacher questionnaire. | Family review summary | Complete |
| F2 | Empty treatment decisions are omitted. Repetitive family wording was removed. | Family review summary | Complete |
| F3 | The urgent-help panel includes verified Lifeline and Kids Helpline contacts together with existing emergency and healthdirect wording. | Family review summary; Reference Register | Complete |
| G1 | Monitoring labels are human-readable, parent and teacher roles remain explicit, CGI-I is whole-numbered and the descriptive direction statement does not claim treatment effect. | GP progress letter | Complete |
| G2 | The GP sign-off includes a provider-number field. It states `Not applicable in synthetic evaluation` because no authorised identifier exists for the synthetic clinician. | GP progress letter; Decision D-294 | Complete within synthetic boundary |
| T1 | Empty physical-health data is omitted rather than producing contradictory text. | Transfer of care summary | Complete |
| T2 | A single measurement is presented as a dated observation with the rater role, not as a range. | Transfer of care summary | Complete |
| T3 | Treatment at transfer is explicit. Kai's artifact states that no medication is recorded. | Transfer of care summary | Complete |
| T4 | Age and date of birth are shown, count grammar is correct and the artifact fits one page. | Transfer of care summary | Complete |

## Straightforward optional improvements completed

- GP title changed to `GP Progress Letter`.
- Human-readable Australian dates are used throughout.
- Physical chart axes use rounded values.
- WFIRS-P domains are presented separately.
- Tolerability categories use readable lowercase labels and preserve informant identity.
- School wording, clinician and next-review details were refined without changing information-sharing boundaries.

## Artifact integrity

The final manifest and `artifact-verification.json` record five approved artifacts. Every downloaded file matches the bytes stored in the isolated report service. Earlier approved artifacts remain immutable and retrievable.

MON-015 remains open pending product-owner design acceptance and final asset freeze.
