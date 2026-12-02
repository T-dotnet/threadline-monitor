# SWAN Scoring Investigation

Threadline Monitor Research Pack v1.1 | 26 November 2026 | Research document, not a clinical approval

## 1. Question

Five sources describe how to score the SWAN (Strengths and Weaknesses of ADHD Symptoms and Normal Behavior Scale) in different ways. Which differences are legitimate scoring conventions, and which would be implementation errors? What should Monitor use as its canonical method?

## 2. Sources compared

| ID | Source | Type | Status in this review |
|---|---|---|---|
| S1 | PhenX Protocol 121502 worksheet (PX121502.pdf, © Dr. James Swanson) and data dictionary | Authoritative distribution of the instrument and scoring | **Primary reference** |
| S2 | Swanson JM et al. (2012) Categorical and dimensional definitions and evaluations of symptoms of ADHD: history of the SNAP and the SWAN rating scales. Int J Educ Psychol Assess 10(1):51-70 | Developer's published account | Supporting (full text blocked by a captcha during this review; abstract only) |
| S3 | Lakes KD, Swanson JM, Riggs M (2012) J Atten Disord 16(6):510-516, doi:10.1177/1087054711413550 | Peer-reviewed psychometric study (preschool) | Supporting |
| S4 | Burton CL et al. (2019) SWAN scale for ADHD trait-based genetic research. J Child Psychol Psychiatry 60(9):988-997, doi:10.1111/jcpp.13032 (accepted manuscript and 2018 preprint) | Peer-reviewed norms and cut-offs (Canadian community sample) | Supporting |
| S5 | NovoPsych SWAN form and scoring report (files supplied by Threadline) | Commercial implementation | Comparator only (aggregator) |
| S6 | Threadline SWAN_INSTRUMENT_SOURCE.md, 20 November 2026 (extract in context pack) | Threadline's intended snap5.org specification | Comparator (intended spec, not code) |
| S7 | snap5.org executable code | Implementation | **Not accessible.** The repo is not visible to this session, and the context pack says code search found no matches. Pending Codex export |

## 3. Findings by scoring characteristic

| Characteristic | PhenX (S1) | Published literature (S2-S4) | NovoPsych (S5) | Threadline intended spec (S6) | Assessment |
|---|---|---|---|---|---|
| **Response coding** | far below = 3, below = 2, slightly below = 1, average = 0, slightly above = -1, above = -2, far above = -3 | S3: "3 = far below average" to "-3 = far above average", positive ratings indicate psychopathology. S4 reversed the original form coding so that high values indicate high ADHD traits. | Same as PhenX (3 to -3) | +3 to -3, difficulty positive | **Consistent.** Some studies store strengths as positive (hence S4's "reversal"). This is a legitimate convention, provided direction is stated. Monitor should store raw labels and apply the PhenX direction. |
| **Score direction** | Weaknesses positive, strengths negative | Same (S3, S4) | Higher = more difficulty | Same | Consistent. |
| **Sum vs average** | Subscale = sum of items / number of items ("Average Rating-Per-Item"). The sheet also has Total and Average for all 18 items. | S3: reports means; total method not stated. S4: ranges of -54 to 54 and -27 to 27 imply **sums**; cut-offs applied to **age-, sex- and respondent-standardised z-scores** | **Sums** (-54 to 54, -27 to 27) | Domain means | **Legitimate convention difference, not an error.** PhenX defines the average. Sums appear in S4 and S5. The two are linear transforms only when no items are missing. With missing items they diverge, because PhenX divides by completed items. |
| **Subscales** | Inattention 1-9 (ADHD-In), Hyperactivity/Impulsivity 10-18 (ADHD-H/Im), plus all-18 total and average | Same two dimensions | Same | Two domain means; **no overall score** | Consistent. Threadline omits the overall score. That is a valid subset of PhenX, not a defect. |
| **Missing responses** | "If omitted, the item is dropped, not set to 0. If more than half the items are omitted, then the use of the scale score is probably not valid." | S4: complete cases only ("Complete information was available for 15,560 participants"); no rule stated | Not stated | **All 18 items required at submission** | Threadline's rule is **stricter than PhenX, not contradictory**. It avoids the issue by forbidding missingness. Error risk: any code that treats missing as 0 would bias averages towards "average". Check for this in the code export. |
| **Normative populations** | None | S4: Spit for Science, Ontario Science Centre, Toronto; n = 15,560 aged 6-17 (parent report ages 6-15, n = 12,797); slightly higher SES; sibling-enriched; norms by age, sex and respondent (30 groups) | Percentiles "based on Burton et al., 2019" | None | Norms exist but are Canadian, science-museum based and not open tables in the main paper (supplementary or ACT software). No Australian SWAN norms were located. |
| **Clinical cut-offs** | None | S4 published: parent z-score cut-offs Total > 0.74 (sens 82.3%, spec 81.1%), IA > 0.60, HI > 0.72. Swanson's earlier 1.65 SD rule gave 36% sensitivity and 100% specificity in S4's clinic sample. **2018 preprint:** raw-sum cut-offs Combined > 6, IA > 4, HI > 2 | Raw-sum cut-offs Total ≥ 7, IA ≥ 5, HI ≥ 3, "consistent with a diagnosis of ADHD" | None | **Important discrepancy.** NovoPsych's raw cut-offs match the **preprint** (> 6 / > 4 / > 2, i.e. ≥ 7 / ≥ 5 / ≥ 3). The **published** paper's main text uses standardised z-score cut-offs. NovoPsych's labels are therefore based on an earlier, unstandardised version of the analysis. Also, the cut-offs discriminate **community-reported diagnosis**, which is not response to treatment. |
| **Treatment responsiveness** | Not addressed | PATS 10-month continuation (preschoolers on methylphenidate): "SNAP and SWAN scores remained stable" while CGI-S, CGI-I and C-GAS improved (open-label maintenance, so stability is the expected pattern). No study located that validates SWAN change scores or an MCID. | Not addressed | Not addressed | **Gap.** SWAN is designed as a population-dimensional trait measure. Its use as a repeated treatment-monitoring measure is plausible but not validated. |
| **Test-retest / longitudinal** | Not addressed | S3: 3-month r = .66 total (English .76; Spanish .57), preschool, parent only. S4 cites prior ICC .84-.90 and r .72-.90 | Cites r .71-.76 | Not addressed | Moderate-to-good stability. No reliable change index published (an RCI could be derived from SEM, but that would be a Threadline derivation; see D-SWAN-3). |
| **SNAP alignment variant** | PhenX web page describes setting negative ratings to 0 before averaging, to align with the SNAP average | S3: "Setting negative ratings to zero makes the modified SWAN similar to the SNAP scale" | Not used | Explicitly not implemented | Legitimate documented variant. Must be labelled as a different score if ever used. |

## 4. Classification of differences

**Legitimate conventions (not errors):**
1. Sum versus average-per-item, when the method is labelled and applied consistently.
2. Storing strengths as positive and reversing for analysis, when the direction is declared.
3. Reporting domain means without an overall score (Threadline subset).
4. Requiring complete responses (Threadline) versus dropping omitted items (PhenX).
5. The SNAP-aligned (negatives set to 0) variant, when labelled as distinct.

**Would be implementation errors in Monitor:**
1. Scoring missing items as 0 ("average"), which neither PhenX nor any published source does.
2. Dividing by 9 or 18 when items are missing (inconsistent with PhenX's "dropped, not set to 0").
3. Mixing sum-scale and mean-scale values on one longitudinal chart, or across informants.
4. Applying NovoPsych or preprint raw-sum cut-offs (≥ 7 / ≥ 5 / ≥ 3) and labelling results "elevated" or "consistent with a diagnosis". These are not in the authoritative protocol and are superseded in the published paper.
5. Applying Burton z-score cut-offs without the age-, sex- and respondent-specific standardisation tables, which are not openly available.
6. Averaging parent and teacher ratings together. Threadline's measurement register forbids this and no source supports it.
7. Reverse-coding the response options (e.g. far above = +3) without flagging it.

**Cannot be determined yet:** whether the snap5.org or Monitor code contains any of the above (pending Codex export, S7).

## 5. Recommended canonical approach for Monitor

| Element | Recommendation | Basis |
|---|---|---|
| Storage | Store each raw response label, not only computed scores. Store the instrument definition version, informant and administration date. | Measurement register; brief |
| Coding | PhenX: far below = 3 ... far above = -3 | S1 |
| Primary score | **Average Rating-Per-Item** per domain (ADHD-In, ADHD-H/Im). Optional all-18 average, shown only if Threadline wants it (PhenX includes it). | S1 |
| Missing data | **Demo:** keep Threadline's "all items required" (S6). **Production profile:** PhenX rule (drop omitted items; flag a scale as "probably not valid" when more than half its items are omitted), so that partially completed teacher forms are not discarded. Choosing between these is decision D-SWAN-1. | S1, S6 |
| Display | Averages to 2 decimal places (a display choice, not an authoritative rule). Label the scale "-3 (strength) to +3 (difficulty)". | Threadline configuration |
| Interpretation | **No cut-offs, percentiles, bands or "elevated" labels.** | S1; brief |
| Longitudinal | Plot per informant, never pooled. Show factual change only. No "clinically meaningful change" labels until an MCID or RCI is approved (D-SWAN-3). | Measurement register |
| Variants | Do not implement SNAP-aligned scoring unless approved (D-SWAN-2). If approved, store it as a separate derived score. | S1, S3 |
| Versioning | Scoring methodology id `swan-phenx-121502-avg-v1`. Any change gets a new id. Never rescore history silently. | Brief |

## 6. Verified scoring test vectors

`validation/TEST_VECTORS_v1.1.json`, entries GEN-SWAN-01 to GEN-SWAN-07. Each vector gives expected outputs under both the PhenX profile and the Threadline demo profile:
- All average (0), all maximum difficulty (+3), all maximum strength (-3), and a mixed pattern
- One omitted item (PhenX averages over 8)
- Five of nine omitted (PhenX: "probably_not_valid"; demo: rejected)
- Four of nine omitted (PhenX: valid)

**There are no official SWAN worked examples.** PhenX gives none. NovoPsych's example report is an aggregator output and is not used. All SWAN vectors are therefore independently generated and test arithmetic only.

## 7. Reconciliation checklist for the Codex export

1. Is coding far below = 3 ... far above = -3? Is any option reversed?
2. Is the score per domain an average? What is the denominator?
3. Can a submission have missing items? If so, are they excluded (correct) or treated as 0 (error)?
4. Is an overall score, a sum, a percentile, a cut-off or an "elevated" label anywhere in code, copy or reports?
5. Are parent and teacher scores kept separate in storage, charts and summaries?
6. Do the definition text and option labels match PX121502 exactly ("slightly below" / "slightly above"; lower case)?
7. Is the scoring methodology versioned, with raw responses retained?
8. Does Monitor's SWAN implementation match snap5.org's, or are there two scorers that could drift?
9. Run GEN-SWAN-01 to 07 against both implementations.

**Do not modify the existing SNAP-5 or snap5.org implementation as part of this reconciliation.**

## 8. Answer to the context pack's observation

The context pack is right that the **intended** Threadline specification (S6) already rejects NovoPsych's sums and cut-offs and uses PhenX domain means. My v1.0 concern was that the code *might* follow NovoPsych, since NovoPsych files were the only SWAN materials in the Drive folder. S6 makes that less likely. It is still unverified until the code is exported (checklist §7).
