# Goal D2.1 test and verification results

Date: 27 November 2026

## Vector inventory

| Set | Count | Treatment |
|---|---:|---|
| Original Research Pack v1.1 vectors | 40 | Preserved byte-for-byte in `references/research-pack/v1.1/validation/TEST_VECTORS_v1.1.json`. |
| Additional v1.1 acceptance vectors | 31 | Reconciled as numerical, structural or refusal acceptance cases. |
| Alternative methodology example | 1 | CDC-G-04N retained as a comparison example only. It is not an acceptance test for the selected method. |

The additional set contains 11 growth and BMI records, including CDC-G-04N; 6 blood-pressure structural records; 6 heart-rate records; 5 PROMIS structural records; and 4 measurement-error records.

## Independent verification

- Official CDC stature, weight, BMI and extended-BMI files matched the pinned repository datasets after canonical LF normalisation.
- Every loaded NHANES percentile value was checked against NHSR No. 41 Tables 2 and 3.
- Eight ordinary CDC LMS and extended-BMI numerical examples were reproduced within their stated tolerances.
- The CDC 240.0-month upper-bound refusal is enforced.
- The extreme extended-BMI tail case CDC-B-03 exposed a normal-tail precision defect. The implementation was corrected and the expected z-score now reproduces within tolerance.
- ME-01 and ME-02 numerical uncertainty examples were independently reproduced.
- AAP cases test only age-row, nearest-height-column and refusal structure. No restricted values are reproduced.
- PROMIS cases test response validation, complete-response behaviour and refusal. No proprietary item wording or scoring table is loaded.

## Automated repository gate

| Check | Result |
|---|---|
| Vitest | 30 files, 184 tests passed |
| Coverage | 50.36% statements, 40.16% branches, 36.75% functions, 61.88% lines |
| TypeScript | Passed |
| Production build | Passed |
| Repository security check | Passed for 78 source files and 11 Goal D RLS tables |
| Phase 0 validation | Passed |
| Production dependency audit | No known vulnerabilities |

The existing fontkit production chunk advisory remains. It is not introduced by Goal D2.1 and does not change the private demonstrator release position.

## Hosted verification

The Goal D2.1 migration was applied to the independent Sydney Monitor project. Read-only authenticated verification passed for:

- seven governed reference datasets;
- seven governed reference methodologies;
- selected CDC, extended-BMI, NHANES and compatible-difference methods;
- 26 numbered contextual explanations;
- 19 reconciled reference additions;
- 14 family and child content records;
- CEQ-18 through CEQ-39, including NHANES wording in CEQ-32;
- Fleming comparator-only status;
- administrator and unrelated-family denial for the QA Regression patient.

No live write was required for the scientific catalogue verification. Priya and all curated showcase records were not modified. Future boundary-condition writes remain restricted to QA Regression.

The migration parsed and applied successfully to the hosted PostgreSQL database. The added pgTAP file was not executed locally because no local PostgreSQL or Docker runtime is available. Hosted RLS and row-state assertions were instead exercised through authenticated Supabase clients. This limitation is explicit and is not presented as a pgTAP pass.

## Screenshot evidence

| Screenshot | SHA-256 |
|---|---|
| `reference-comparison-evidence.png` | `C6E7B96886F14A1B3532707F8B47154FBD73FC08DB75593458DA5E0DE9816FCD` |
| `instrument-scoring-boundaries.png` | `3522C105EA1081058DE7E0913C650AC12A2A31FA5A4030C81C87B2291BD41899` |
| `physical-reference-provenance.png` | `9E8B9E6241EA1B6BB06EF78150EF483A2B3B3BA4E860824F5492C31B75AC9666` |

Screenshots use unrestricted local synthetic fixtures and the production Threadline UI primitives. They contain no patient data or restricted instrument content.
