# CDC growth reference datasets

Retrieved: 26 November 2026

These public-domain US Government datasets support the candidate CDC growth reference implementation for synthetic Phase 5.1 development. They do not establish clinical approval and are not treatment rules.

| File | Official source | SHA-256 |
| --- | --- | --- |
| `wtage.csv` | `https://www.cdc.gov/growthcharts/data/zscore/wtage.csv` | `3406c9d125bcb69c062a9e84eb8c0209bfe9346542bdc1d308643750dcc241b7` |
| `statage.csv` | `https://www.cdc.gov/growthcharts/data/zscore/statage.csv` | `45130d2a9d7c50c54a47e7ba626b66c61d4554bc2d901198cedd9419a53f7251` |
| `bmiagerev.csv` | `https://www.cdc.gov/growthcharts/data/zscore/bmiagerev.csv` | `cbeea0e8d500ee15c652f3fdc45bcd02cb9c15d4d1e86f4d8048bbfea8d166e5` |
| `bmi-age-2022.csv` | `https://www.cdc.gov/growthcharts/data/extended-bmi/bmi-age-2022.csv` | `7f416a213157a5209bb6cbfd1b19292510248f3f31fe43c9ff63f6d8e39f7890` |

Implementation uses linear interpolation between the official age nodes. Height and weight use the CDC 2000 LMS method. BMI uses the CDC 2000 LMS method through the 95th percentile and the December 2022 half-normal extension above it. Calculation records retain the dataset identifier, version, checksum, age in months, interpolated parameters and method.

Blood-pressure centiles and heart-rate reference bands are not included. Monitor continues to display raw values only for those measures pending permitted reference data and clinical review.
