# Threadline Monitor: Instrument and Clinical Measurement Research Pack v1.1

26 November 2026 | Prepared in response to the "Research Pack v1.1" brief | Supersedes Instrument Content Pack v1.0 (wording unchanged)

> **Status.** Research findings and candidate specifications for Codex and Threadline's clinical reviewers.
> - No clinical approval is implied.
> - Protocols are research-informed candidates, not clinical instructions.
> - Licensing is recorded separately from technical completeness.
> - No patient data. No Yonder material.

## Start here: the ten findings that matter most

1. **SDQ cannot be used electronically at all without a licence, not even in a demo.** sdqinfo.org: "Users are not permitted to create or distribute electronic versions for any purpose without prior authorization from youthinmind." The SDQ is now **metadata-only** in this pack: wording withheld and source PDFs removed.
2. **RCADS commercial use is unresolved.** UCLA prohibits "Commercial distribution of the RCADS instruments" (including scoring resources). Request 810 covers "EHR Incorporation". Whether a paid platform counts needs UCLA's written answer (enquiry 2). Copyright holders are **Chorpita and Spence** (corrected).
3. **The SWAN concern is reduced but not closed.** Threadline's intended specification already uses PhenX domain means, with no cut-offs. NovoPsych's "≥ 7 / ≥ 5 / ≥ 3" cut-offs come from the 2018 preprint; the published Burton (2019) paper uses age- and sex-standardised z-score cut-offs. The executable code is still unverified (checklist in 03, §7).
4. **AADPA sets a physical-health schedule, and it is not "everything at every review".** Height every 6 months. Weight at 3 and 6 months after starting, then 6-monthly. HR and BP before and after each dose change and every 6 months (recs 5.7.6, 5.7.7). This corrects the historical Alpha assumption.
5. **The "January 2026" AADPA file is the 2022 first edition**, NHMRC-approved until July 2027. No newer edition was found.
6. **CDC 2000 growth references (with the CDC 2022 extended BMI) are the Australian default for ages 2-18** (NHMRC Dietary Guidelines / RCH) and are public domain. WHO 2007 is an option, with unconfirmed commercial terms.
7. **BP centiles "for age and height" (AADPA 5.1.2) point to the AAP 2017 tables, which need AAP permission.** Until then, show raw BP.
8. **Only WFIRS-P has published change thresholds** (MID 0.25 in mean score; about 11-13 total points; remission below 0.65). These are developer-proposed. For SNAP-5, SWAN, RCADS-25 and Pittsburgh, the evidence supports showing factual change, not "meaningful change" labels.
9. **RCADS-25 T-scores cover roughly ages 9 and up only**, using US norms. Monitor's ages 5-8 get raw scores.
10. **39 decisions are routed to named reviewers.** Item 18 safety routing should use the drafted SG-01 safeguarding policy, which still needs Dom's sign-off.

## Contents

| # | File | Brief section |
|---|---|---|
| | README.md (this file); CHANGELOG_v1.0_to_v1.1.md | Master README |
| 01 | `01_INSTRUMENT_REGISTER.md` + `01_instrument_register.csv` | Updated Instrument Register (§1) |
| 02 | `02_LICENSING_REGISTER.md` + `02_licensing_matrix.csv` | Detailed Licensing Register (§3) |
| 03 | `03_SWAN_SCORING_INVESTIGATION.md` | SWAN Scoring Investigation (§2) |
| 04 | `04_SCORING_SPECIFICATIONS.md` + `instrument-content/*/scoring/*.json` | Scoring Specifications (§4) |
| 05 | `validation/TEST_VECTORS_v1.1.json` + `tools/` | Validation Test Vectors (§4) |
| 06 | `06_LONGITUDINAL_SUITABILITY_MATRIX.md` + `06_longitudinal_matrix.csv` | Longitudinal Suitability Matrix (§5) |
| 07 | `07_PROPOSED_ADHD_MONITORING_PROTOCOLS.md` + `07_monitoring_protocol.json` | Proposed ADHD Monitoring Protocols (§6) |
| 08 | `08_PHYSICAL_HEALTH_REFERENCE_SPEC.md` + `08_physical_health_spec.json` | Physical Health Reference Specification (§7) |
| 09 | `09_CLINICAL_DECISIONS_REGISTER.md` + `09_clinical_decisions.csv` | Clinical Decisions Register (§8) |
| 10 | `10_DRAFT_LICENSING_ENQUIRIES.md` | Draft Licensing Enquiries (§3) |
| 11 | `11_COMPETITIVE_BENCHMARK_REVIEW.md` | Competitive benchmarking (§9) |
| 12 | `12_SOURCE_REGISTER.md` | Source Register |
| | `checksums.sha256` | Updated checksums |

## Rights-separated instrument content

| Folder | What Codex may do |
|---|---|
| `instrument-content/tier-A-confirmed/` (SWAN, WFIRS-P, CGI-S, CGI-I) | Use in development and synthetic demos. Commit to the private repo. SWAN commercial release waits for Dr Swanson's written OK; WFIRS-P must be shown verbatim with the full UBC notice |
| `instrument-content/tier-B-licensed-scope-limited/` (RCADS-25 Y/CG) | Internal development under request 810. Hold before commercial release, external demos or repo commits until UCLA answers |
| `instrument-content/tier-C-restricted/` (SDQ metadata-only; Pittsburgh) | Do not render, commit or ship |
| `instrument-content/external/` (SNAP-5) | Reference only. Import from the snap5 repo |
| `instrument-content/restricted-sources/` | Original source files for verification. **Never commit** |

## How to use the machine-readable files

- **Scoring:** implement exactly what each `scoring/*.json` file states. Any entry under `interimConfigurations` carries a decision ID and must be configurable, not hard-coded.
- **Test vectors:** `kind: official_worked_example` vectors come from sources. `kind: independently_generated` vectors test arithmetic only. Run all of them in CI. `python3 tools/gen_vectors.py out.json` reproduces the file exactly.
- **Protocol:** `07_monitoring_protocol.json` can seed clinician-editable schedule templates. Each measure carries `basis` (guideline / pathway_practice / threadline_candidate) and its references.
- **Physical health:** `08_physical_health_spec.json` defines inputs, formulas and the reference strategy. Import the CDC datasets yourself and pin checksums. This workspace could not download them.

## What remains open

- SWAN code export and reconciliation (D-SWAN-4)
- Five licence enquiries to send now (D-LIC-1), plus two conditional ones (AAP if its BP tables are chosen; WHO if its growth reference is chosen)
- Clinical owner appointment (D-OWNER-1)
- The other 36 decisions in the register
- Cyra's original August review was not located. Her role is psychometric reviewer (Upwork contractor), not clinical owner.

## Method note

Every substantive claim is traced to a source in `12_SOURCE_REGISTER.md`. "Not located" means not found in this review, not proven absent. Two full texts could not be read (Swanson 2012, blocked by a captcha; Burton's supplementary norm tables, not open), and the affected cells say so. All machine-readable content was checked by script: JSON validity, wording unchanged since v1.0, vectors reproducible, and checksums.
