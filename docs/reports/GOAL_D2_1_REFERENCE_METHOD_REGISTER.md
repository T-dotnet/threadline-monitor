# Goal D2.1 clinical reference methodology and dataset register

Date: 27 November 2026

## Dataset register

| Dataset | Status | Use boundary |
|---|---|---|
| CDC `statage.csv` | Verified against the official CDC download | Selected for stature-for-age LMS calculation from 24.0 to under 240.0 months. |
| CDC `wtage.csv` | Verified against the official CDC download | Selected for weight-for-age LMS calculation from 24.0 to under 240.0 months. |
| CDC `bmiagerev.csv` | Verified against the official CDC download | Selected LMS source for BMI-for-age. |
| CDC `bmi-age-2022.csv` | Verified against the official CDC download | Selected extended-BMI parameters above the 95th centile. |
| NHANES NHSR No. 41, Tables 2 and 3 | Every loaded age-group, sex and percentile value independently checked against the authoritative PDF | Selected for provisional descriptive resting-pulse brackets in the private synthetic demonstration. |
| AAP 2017 blood pressure tables | Metadata and lookup structure only | Restricted values are not loaded. Current UI is limited to the pre-existing simplified screening comparison and does not claim an exact centile or classification. |
| Fleming 2011 heart-rate data | Comparator only | Retained in the Evidence Library. Not used by the calculation service. |

## Source integrity

Official CDC downloads matched the pinned repository datasets after canonical LF line-ending normalisation. The application records raw and normalised checksums so the source bytes and calculation input can both be reproduced.

The canonical NHANES table JSON SHA-256 is:

`353b183bdb464c32fa488f638f340cfbf544291b19b9e3d89fc89ea4369ecebe`

## Selected methods

| Method | Version | Technical status | Clinical status | Important boundary |
|---|---|---|---|---|
| CDC stature and weight LMS | `cdc-lms-linear-interp-v1` | Verified | Provisional | Linearly interpolate L, M and S between adjacent age nodes. No competing mode is active. |
| CDC BMI LMS and extended BMI | `cdc-lms-linear-interp-v1+cdc-extended-bmi-2022` | Verified | Provisional | Same-date height and weight. Values at 240.0 months or older are refused. |
| NHANES resting pulse bracket | `nhanes-rpr-2011-bracket-v1` | Verified | Provisional | Published grouped percentiles only. No invented exact centile, classification or therapeutic range. |
| AAP blood pressure table structure | `aap2017-table-comparison-v1` | Structural only | Not reviewed | Completed-year age row and nearest published height-centile column can be tested with unrestricted fixtures. Restricted values remain absent. |
| Local PROMIS complete-response table boundary | `local-complete-response-table-v1` | Structural only | Not reviewed | No form content or table is active. No prorating and no external transmission. |
| Compatible raw difference | `compatible-raw-difference-v1` | Verified | Provisional | Same instrument, version, scoring method, informant and individual rater only. No change interpretation. |

## Historical integrity

Every calculation stores method version, reference identity and source checksums with the derived result. A future method change requires a new version and does not silently overwrite historical results.

## Clinical limitations

- CDC and NHANES are US population references and are not clinical targets.
- The NHANES normative sample excluded conditions and medicines known to affect pulse.
- AAP restricted table values and exact-centile logic are not present.
- Australian clinical endorsement remains required before real-world activation.
- Raw height, weight, blood pressure and heart-rate values remain available even where a comparison is ineligible.
