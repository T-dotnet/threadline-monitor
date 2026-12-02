# Physical Health Reference Specification

Threadline Monitor Research Pack v1.1 | 26 November 2026 | Machine-readable: `08_physical_health_spec.json`

> Describes datasets and calculation methods only. It sets **no clinical thresholds and no automated flags**. Centile display itself is a gated clinical decision (feature register rows 06.07-06.11 are "Review / Decision").

## 1. What Australian guidance asks for

| Requirement | Source |
|---|---|
| Before medication: height and weight "measured and recorded against the normal range for age and sex"; heart rate and BP "measured with an appropriately sized cuff and compared with centile for age and height" | AADPA 2022 rec 5.1.2 |
| Height every 6 months; weight 3 and 6 months after starting, then 6-monthly; "plot height and weight on a growth chart" | AADPA 5.7.6 |
| Heart rate and BP "compared with the normal range for age before and after each dose change and every 6 months" | AADPA 5.7.7 |
| Referral if BP consistently above age-based normal values, or for children and adolescents above the 95th centile for age and height | AADPA 5.1.4 (clinician action; not a Monitor rule) |
| Growth charts in Australia: WHO standards for 0-2 years (all jurisdictions agreed in 2012); **CDC charts for 2-18 years in most jurisdictions**; Northern Territory uses WHO for 2-18; WA uses WHO up to 5 | RCH Child Growth resources (2013), citing NHMRC Australian Dietary Guidelines 2013 |
| "Direct comparisons of children's growth between WHO and CDC growth charts should not be made" | RCH health professional Q&A (2013) |

AADPA names no specific growth, BP or heart-rate reference. Choosing one is a Threadline clinical decision (D-PHYS-1 to D-PHYS-4).

## 2. Comparison of reference systems (ages 5-14 relevant to Monitor)

| | CDC 2000 (+ 2022 extended BMI) | WHO Reference 2007 (5-19) | Comment |
|---|---|---|---|
| Population | US national surveys 1963-1994 | Reconstructed 1977 NCHS/WHO data merged with WHO under-5 sample | Neither is Australian |
| Australian use | Recommended for 2-18 by NHMRC (2013 Dietary Guidelines); used by RCH and most states | Used for 2-18 in NT | **CDC is the Australian default** |
| Indicators | Stature-, weight- and BMI-for-age, 2-20 years | Height-for-age 5-19; weight-for-age 5-10 only; BMI-for-age 5-19 | WHO has no weight-for-age after 10 |
| Method | LMS, half-month age nodes | LMS (BCPE), monthly nodes 61-228 months | Same z-score formula |
| High BMI | 2022 extended BMI-for-age (above 95th percentile; BMI up to 60) | Standard LMS | Use CDC extended above the 95th |
| Machine-readable data | CSV/XLS LMS files (cdc.gov/growthcharts) | XLSX tables per indicator; R package "anthroplus" | Both available |
| Licence | US Government, public domain | WHO software licence forbids commercial use of the software; data terms to confirm | CDC is lower risk |

**Recommended strategy (candidate, D-PHYS-1):**
- Use **CDC 2000** for height-, weight- and BMI-for-age, ages 2-18, with **CDC 2022 extended BMI** above the 95th percentile. This matches Australian practice.
- Store the reference id with every computed value.
- Never mix CDC and WHO within one child's series.
- Optionally add WHO 2007 as a per-clinic setting (for NT), subject to WHO's commercial terms.

## 3. Calculation methods

### 3.1 Inputs
- Date of birth (or age in months at measurement, if Monitor does not store DOB; snap5.org collects age only) and measurement date.
- Sex (the CDC/WHO references are male/female only; handling other values is decision D-PHYS-5).
- Height in cm (standing), weight in kg, systolic/diastolic BP in mmHg, heart rate in bpm.
- Measurement context: who measured, device or cuff size if available, position, on or off medication, time since dose.
- **Age precision matters.** CDC nodes are half-months, so age in years alone is too coarse for centiles. Store age at measurement in months, to at least 0.1-month precision if possible.

### 3.2 LMS z-score (CDC and WHO)
For measurement X with age- and sex-specific parameters L, M, S (linear interpolation between age nodes):

- If L ≠ 0: z = ((X / M)^L − 1) / (L × S)
- If L = 0: z = ln(X / M) / S
- Percentile = 100 × Φ(z), where Φ is the standard normal CDF
- Inverse (value at z): X = M × (1 + L × S × z)^(1/L) (or M × e^(S × z) when L = 0)

**CDC age convention:** CDC LMS files give values at half-month midpoints (e.g. 24.5 months). Interpolating between nodes is a Codex implementation choice. Document it and test it against CDC's own SAS program output (§5).

**WHO 2007 caveat:** WHO's own tools apply restricted extrapolation beyond ±3 SD for weight- and BMI-for-age. If WHO is adopted, follow WHO's documented method for |z| > 3.

### 3.3 BMI
BMI = weight (kg) / height (m)². Only compute from height and weight taken on the same occasion, or within a configurable pairing window (D-PHYS-6). Store which pair was used.

### 3.4 Blood pressure percentiles
- **AAP 2017** (Flynn et al., Pediatrics 2017;140:e20171904) gives normative tables for normal-weight children (BMI < 85th percentile). Percentiles are derived by quantile regression, by age, sex and **height percentile**. This fits AADPA's "centile for age and height".
- Lookup needs the child's height percentile, so it depends on §3.2. The tables give 50th, 90th, 95th and 95th + 12 mmHg values, not continuous percentiles. Monitor can show "below 90th / 90th-95th / ≥ 95th" bands only by table lookup.
- **Rights:** AAP copyright. Get permission before digital reproduction (draft enquiry 6).
- **Alternative:** the NHBPEP Fourth Report (2004) published regression coefficients for continuous BP percentiles (public domain), but they are superseded by AAP 2017 and include overweight children.
- **Recommendation (candidate, D-PHYS-3):** AAP 2017 once permission is granted. Until then, show raw BP with date and context, and no percentile.

### 3.5 Heart rate
- No Australian guideline reference range. AADPA asks only for comparison with "the normal range for age".
- Fleming et al. (Lancet 2011;377:1011-18) give centiles derived from 69 studies of healthy children (143,346 heart-rate observations). An Australian tertiary paediatric emergency department study (PMC4518754) found heart-rate medians considerably higher than Fleming's, and suggested its own centiles for acutely unwell children.
- **Recommendation (candidate, D-PHYS-4):** show raw heart rate with trend and the child's own baseline. Defer any reference band until clinically approved and rights are confirmed.

### 3.6 Growth velocity
- AADPA asks clinicians to consider action "if a child or adolescent's growth rate measured by height has significantly decreased over time", but defines no threshold or velocity reference.
- **Recommendation (candidate, D-PHYS-7):** do not compute height-velocity centiles. Show the height-for-age z-score trajectory over time. A decline is visible without imposing a threshold. Consider a velocity reference later, with clinical input.

## 4. Datasets to import (Codex)

| Dataset | Official location | Files | Version / checksum |
|---|---|---|---|
| CDC 2000 stature-for-age | cdc.gov/growthcharts (Data Tables: selected percentiles and LMS parameters) | stature-for-age 2-20 years file | Record retrieval date and SHA-256 at import |
| CDC 2000 weight-for-age | same | weight-for-age 2-20 years file | same |
| CDC 2000 BMI-for-age | same | BMI-for-age 2-20 years file | same |
| CDC 2022 extended BMI | cdc.gov/growthcharts/extended-bmi-data-files.htm | "Selected percentiles and z-scores with LMS and sigma parameters" CSV | same |
| CDC SAS program (validation oracle) | cdc.gov growth-chart-training, computer programs | cdc-source-code.sas, CDCref_d.sas7bdat | same |
| AAP 2017 BP tables | Pediatrics 2017 (Tables 4 and 5) | Transcribe after permission | Paper DOI |
| WHO 2007 (optional) | who.int/tools/growth-reference-data-for-5to19-years | hfa, wfa, bfa LMS xlsx | same |

The research workspace cannot download these files (outbound network blocked), so **no dataset values appear in this pack.** Codex should import them in its own environment, store them as versioned reference data, and pin the checksums.

## 5. Validation tests

**Official worked examples:** none are published in the CDC or WHO data files themselves. CDC's SAS program is the recommended oracle.

**Required tests (Codex to generate after import):**
1. **Self-consistency:** for every age node in each CDC file, the tabulated P3, P5, ..., P97 values must give z = Φ⁻¹(p) within 0.001 when passed through the LMS formula. This checks parsing and interpolation using CDC's own numbers.
2. **Oracle comparison:** compute z-scores for a synthetic grid (ages 60-180 months, both sexes, values at z = -2 ... +2) and compare with CDC SAS program output (tolerance 0.01).
3. **Extended BMI:** above the 95th percentile, use the extended method. Check continuity at the 95th.
4. **Method tests in this pack:** GEN-LMS-01 to 04 and GEN-BMI-01 (`validation/TEST_VECTORS_v1.1.json`) cover the formula branches (L = 0, L > 0, L < 0, X = M) with synthetic parameters.
5. **BP lookup (after AAP permission):** each table cell round-trips by age, sex and height percentile. Height percentile boundaries are handled explicitly.

## 6. Versioning

- Reference dataset id, version, retrieval date and checksum stored with each computed centile.
- Never recompute historical centiles silently when a reference changes. Store a new derived value with the new reference id.
- Raw measurements are the record. Centiles are derived and can be regenerated.

## 7. Limitations and approval dependencies

- All references are non-Australian. CDC is the Australian convention, not an Australian-derived norm.
- BP and heart rate vary with measurement technique, cuff size, anxiety and timing relative to stimulant dose. Context fields matter more than precision.
- Centile display, reference choice, sex handling and any "outside range" visual cue are clinical decisions (D-PHYS-1 to D-PHYS-7), and feature-register rows 06.07-06.11 remain "Decision".
- No automated abnormal flags (row 06.11) until approved.
