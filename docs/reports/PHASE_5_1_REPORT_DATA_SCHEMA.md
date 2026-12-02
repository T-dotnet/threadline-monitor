# Phase 5.1 clinical review report data schema

Date: 26 November 2026

The representative export is `output/json/priya-clinical-review-snapshot-v1.json`. It contains synthetic clinical demonstration data only. It excludes credentials, authentication identities, secrets, infrastructure details and unrelated audit records.

## Top-level mapping

| JSON field | Report purpose | Source and important rules |
|---|---|---|
| `metadata` | Display a synthetic-data and clinical-status disclaimer | Export metadata, not a clinical record |
| `subject` | Report heading and growth-reference context | Synthetic patient record. Do not place date of birth in a browser title |
| `review` | Review type, status, dates and clinician-entered section content | Versioned review instance and sections |
| `longitudinalMeasurements` | Charts, tabular scores and source drill-down | Each record preserves instrument identity, version, informant, date, scoring provenance and original item responses |
| `baselines` | Distinguish historical references from clinician-confirmed treatment baselines | Baseline type must be shown explicitly |
| `medicationHistory` | Factual treatment chronology | Do not infer adherence, response or causation |
| `physicalHealth` | Height, weight, BMI, BP, heart rate and growth centiles | Growth fields carry CDC calculation provenance. BP and heart rate have no automated centiles or interpretation |
| `tolerability` | Structured item-level observations | Threadline-authored observations are not the Pittsburgh instrument and have no composite score |
| `goals` | Agreed goals with longitudinal progress | Preserve goal ownership and measurement type |
| `observations` | Everyday context and corrections | Later versions link to `supersedesId`; never silently replace original records |
| `strengths` | Strengths, interests, priorities and what helps | Preserve informant and date |
| `clinicianFindings` | Clinician-authored findings and decisions | Never generate or alter these findings in the report template |
| `agreedActions` | Actions, supports and responsibilities | Clinician-approved review content |
| `nextReview` | Date and arrangements | Use the approved review date when present |
| `carePlans` | Versioned care-plan content and approval lineage | Approved versions are immutable |
| `reports` | Existing report lifecycle metadata | Templates must preserve audience, version, status, provenance, supersession and approval |

## Measurement object

`instrument.key` and `instrument.version` are a required compatibility boundary. `informant` remains distinct. `scoring.values` contains named derived outputs, while `originalResponses` provides the traceable item-level source. A missing response has an explicit state and must never be rendered or calculated as zero.

The report design must not silently combine different instruments, versions, scoring methods or informants. Longitudinal change is descriptive and must not be presented as proof of treatment effect.

## Physical-health object

Raw fields use the units encoded in their names: centimetres, kilograms, millimetres of mercury and beats per minute. `growthReference` contains the age in months, interpolated LMS parameters, source dataset version, checksum and calculation method. The template may display the recorded centile and source, but it must not add thresholds or clinical interpretation.

## Template integration boundary

Claude's approved designs should map these fields into the existing deterministic report renderer. They must not bypass report generation, clinician approval, immutable versioning, provenance, amendment, revocation or delivery records. Presentation templates are separate from clinical calculations and source data.
