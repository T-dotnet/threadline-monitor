# Scoring Specifications

Threadline Monitor Research Pack v1.1 | 26 November 2026

Machine-readable scoring files are in `instrument-content/<tier>/scoring/`. This page summarises them and records how each v1.0 scoring question was resolved. **Authoritative rules** come from the owner's source. **Interim configurations** are Threadline choices, clearly labelled, each with a decision ID. Nothing here invents a clinical threshold.

## 1. Resolution of v1.0 scoring questions

| v1.0 ID | Question | v1.1 resolution | Status |
|---|---|---|---|
| A-1 | RCADS rounding at .5 | Not resolvable from UCLA sources. UCLA's two examples (27.8 → 28; 4.67 → 5) fit half-up but don't decide it. **Interim: round half up** (D-SCORE-1). Vector GEN-RCADS25-09 exercises the .5 case | Interim config; ask UCLA |
| A-2 | RCADS-25 Total A+D missing limit | No UCLA rule for the 25-item version (the RCADS-47 rule doesn't transfer). **Interim: compute only when all 25 items are answered** (D-RCADS-5) | Interim config; ask UCLA |
| A-3 | SDQ "6.67 rounded up" | Ambiguous between conventional rounding and ceiling; both give 7 in the official example. **Interim: round half up**, consistent with RCADS (D-SCORE-1) | Interim config |
| A-4 | SDQ impact proration | Not stated. **Interim: impact not computed if any impact item is missing** (unless the gate answer is "No") | Interim config; moot until licensed |
| A-5 | SWAN display precision | **2 decimals (display only)** | Threadline display choice |
| A-6 | WFIRS-P School: one domain or two | The form's scoring box lists Learning and Behaviour under B. Validation literature uses a single "Learning and School" domain (Gajria 2015, six domains). **Spec computes both sub-sections and the combined School domain**, labelled | Resolved by computing both |
| A-7 | WFIRS-P blank items | n/a is excluded by the owner rule. Blank (unanswered) items have no rule. Validation trials used the "mean of non-missing items" (Gajria 2015). **Interim: exclude blank items from means, report counts of blank and n/a, and show totals with their item counts** | Interim config, literature-consistent |
| A-8 | Pittsburgh numeric codes | No official codes. Research registrations use 0-3 and a 0-39 sum (documented, **not adopted**) | Blocked; enquiry 4 |
| new | SWAN missing data (PhenX vs Threadline demo) | Both profiles specified; active profile is D-SWAN-1 | Decision |
| new | RCADS-25 norm eligibility | T-score only if estimated US grade (age − 6) is 3-12 and sex is male/female; otherwise raw score only | UCLA rule plus Threadline handling |

## 2. Per-instrument summary

| Field | SWAN | RCADS-25 Y / CG | SDQ (blocked) | WFIRS-P | CGI-S | CGI-I | Pittsburgh |
|---|---|---|---|---|---|---|---|
| Methodology (source) | PhenX 121502 average per item | UCLA Manual Scoring (sums) + RCADS-25 T-score tables | Goodman 2015 scoring guide | WFIRS instructions 2012 | Guy 1976 | Guy 1976 | None (blocked) |
| Item → scale | 1-9 ADHD-In; 10-18 ADHD-H/Im; all 18 | Dep: 1,4,8,10,13,15,16,19,21,24; Anx: other 15; Total: all 25 | 5 scales × 5 items; total difficulties (4 scales); ext/int | 7 sub-domains (School split); overall | Single | Single | Item level |
| Reverse-scored | None (bidirectional by design) | None | Items 7, 11, 14, 21, 25 | None | n/a | n/a | n/a |
| Missing | PhenX: drop; > half missing = probably not valid. Demo: all required | Prorate; Dep not scored if > 2 missing; Anx if > 3; Total: interim all-25 | Prorate if ≥ 3 of 5 | Interim: exclude blank | 0 = not assessed | 0 = not assessed | n/a |
| Not applicable | n/a | n/a | n/a | n/a excluded from means (owner) | n/a | n/a | n/a |
| Rounding | None (display 2 dp) | Round after proration (interim half-up) | "Rounded up" (interim half-up) | Not specified | n/a | n/a | n/a |
| Valid ranges | Average −3 to +3; total −27 to 27 per domain | Dep 0-30; Anx 0-45; Total 0-75 | Scales 0-10; TD 0-40; impact 0-10 | Item 0-3; mean 0-3; total 0-150 | 1-7 | 1-7 | NONE-SEVERE |
| Normative transform | None authoritative | T-scores by form, sex, US grade band (3-12) | UK bands (withheld) | None | None | None | None |
| Reference population | Canadian community norms exist (Burton 2019) but are not adopted | US school sample | UK and Australian norms exist | Clinical trial pooled samples | Clinician's experience with population | Change since start | n/a |
| Interpretation limits | No cut-offs; factual change only | T-scores for ~9+ only; US norms; no bands; item 18 safety decision | Unlicensed | Owner impairment rule and MID are DSM-IV era, developer-proposed | Rater-dependent | Fixed reference point | Item-level only |

## 3. Test vectors

`validation/TEST_VECTORS_v1.1.json` holds 40 vectors, separated by `kind`:
- **official_worked_example (5):** copied from UCLA and SDQ sources. These are the only vectors with source-backed expected values. One is a RCADS-47 rounding reference only.
- **independently_generated (35):** produced by `tools/reference_scorer.py` from the documented rules and labelled interim configurations. They test the arithmetic, not clinical meaning. The SDQ vectors are kept for when a licence arrives; they contain response codes only, no SDQ wording.

Run `python3 tools/gen_vectors.py out.json` to regenerate. The script asserts that the official examples still reproduce.
