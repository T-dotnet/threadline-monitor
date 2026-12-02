# Threadline Monitor report designs v0.2: refinement pass

This pass responds to the v0.1 design review. The overall direction is kept and refined for design approval. The Codex implementation handover follows once these are approved.

**Everything about Priya is a synthetic design fixture.** Every page footer says so.

---

## 1. What's in the pack

| File | What it shows |
|---|---|
| `pdf/Clinical_Review_Report_Priya_complex_R2_v1.pdf` | Complex review (24 Feb 2027), approved. 6 pages plus the optional measurement-record appendix. |
| `pdf/Clinical_Review_Report_Priya_short_R1_v2-amended.pdf` | Short review (26 Nov 2026), amended version 2. 4 pages. Uses the per-informant chart layout, with no foundations section and no appendix. |
| `pdf/Clinical_Review_Report_Priya_complex_R2_DRAFT.pdf` | The complex review in draft state. |
| `pdf/Family_Review_Summary_Priya_complex_R2.pdf`, `..._short_R1.pdf` | Family summaries, 2 pages each. |
| `pdf/Design_Spec_Growth_Charts.pdf` | How the growth section renders once CDC 2000 centiles are verified. **The curves are illustrative shapes, not CDC data, and are watermarked as such.** |
| `png/` | 150 dpi previews of every page. |
| `fixtures/` | The full synthetic record and one frozen snapshot per review. |
| `source/` | Templates, print CSS, chart components, view model, renderer, `evidence_library.json` and the web fonts with their licences. |

---

## 2. Changes from v0.1

| Feedback | What changed |
|---|---|
| **Branding** | The master Threadline logo stands alone. "THREADLINE MONITOR" is removed from under the logo, and there are no Monitor lockups. "Threadline Monitor · Clinical Review Report" appears only in the running header from page 2. The logo file is the existing master (`logo-colored.svg`: mark plus outlined Poppins Light wordmark, #06302C), the same asset used as the unchanged base in the November product-logo work. It is not the Evidence Report's serif treatment and not redrawn. |
| **Typography and colours** | Production spec is **Fraunces Light** (page titles and the next-review date only) and **Inter** (everything else, including light section titles and uppercase tracked labels). Tokens: heading #0B4636, body #0A1F1B, emerald #108560, light green #E6F4ED, page #F5F7F6, muted #52635D, structural borders at 8% black, and one 24 px top-right corner on feature panels. The renders use the real Fraunces and Inter (SIL OFL, from Fontsource) rather than local substitutes. These values come from my October reading of the live style guide; **Codex should verify them against its UI audit.** |
| **Page 1 scanability** | "At a glance" becomes **Progress since the last review**: up to four number tiles (for example **1.22 → 0.67**). Each tile names its instrument, informant, comparison dates and scale direction. Below them are four short context rows: Current treatment, Reported concerns, Physical, Outstanding. Decisions, next review and approval stay on page 1. |
| **Combined parent and teacher chart** | The complex report shows **inattention** and **hyperactivity-impulsivity** each as one chart, with parent and teacher on it. Parent is a solid line with circles; teacher is a dashed line with diamonds. A new teacher starts a new, unjoined series with hollow markers. This is allowed only when both informants used the same instrument form and scoring (rule C-1b). The short report keeps the separate per-informant panels, so both layouts can be compared. The layout is a per-report option. |
| **Physical health prominence** | Now **Physical health and growth**. Height-for-age and weight-for-age charts are plotted against age, half-width each, at the top of the section. The table adds the monitoring-plan basis per occasion, followed by blood pressure and heart rate charts. A reserved strip in each growth chart reads "CDC 2000 centile curves appear here once verified in Monitor". `Design_Spec_Growth_Charts.pdf` shows the target state. |
| **Optional appendix** | The measurement record is a per-report option (`include_measurement_record`). It is on in the complex example and off in the short one. |
| **Expand and contract** | Sections, tiles, charts, foundations and appendix all switch on or off from data and options. Sections renumber automatically. Short: 4 pages. Complex: 6 pages plus the appendix. |
| **Family: repeated labels** | Removed. The family summary uses plain headings only. |
| **Family: next review** | The dark green block is now a light-green panel with one top-right corner and the date in Fraunces Light. |
| **Family: goals** | Larger goal text, a larger rating track and larger logged-measure charts. |
| **Draft automatically, approve clinically** | See section 3. |
| **Evidence transparency** | Optional **Clinical and scientific foundations** section, chosen dynamically from `evidence_library.json` according to the instruments, protocol and data actually in the report. Each reference shows its type and what it informs. Threadline-developed content is listed separately. A fixed statement says these sources inform the functionality and are not a clinical validation of Monitor. The family summary has a single family-resources link instead. Both URLs are placeholders until confirmed. |
| **RCADS** | **Raw scores only** (Total Anxiety 0 to 45, Total Depression 0 to 30). No T-scores and no school grade derived from age. |
| **Pittsburgh** | Replaced by the **Threadline tolerability check (draft 0.1)**: 10 structured parent observations, with response levels Not noticed, A little, Quite a bit and A lot. It is Threadline content, not a published scale, and not scored. **The item wording and response labels need clinical-owner approval.** |
| **Absent physical measures** | No longer assumed "not due". Each occasion carries its planned measures and plan basis. Blank cells read "not scheduled" (the plan says not due) or "not recorded" (planned but missing). |

---

## 3. Narrative workflow: draft automatically, approve clinically

| Content | Origin | How the report shows it |
|---|---|---|
| Progress tiles and context rows | Generated (fixed rules) | "Generated from recorded data · checked at approval" |
| Family "How Priya is going" | **Automatically drafted** from authorised, family-shareable evidence, then reviewed, edited and approved by the clinician | Generated sentences, then an optional "From Dr Lowe" note, then: "Prepared from what you, Priya and school shared with us, then checked, edited and approved by Dr Hannah Lowe" |
| Clinical findings | Clinician-authored, or a draft explicitly confirmed by the clinician | "Clinician-authored" |
| Treatment decisions | Clinician-authored | "Clinician-authored" box on page 1 |
| Family-facing decision wording | Drafted where appropriate, then approved | Each decision carries `family_text` |
| Final report | Clinician-approved | Approval line; immutable snapshot |

**The generator's limits.** It may only restate what the family's own data shows:
- logged values with their comparison month;
- tolerability observations, split into "new" and "also before medication".

It names its comparison period. It never uses "improved", "worse", "due to" or "responding", and adds no advice. Plans and reassurance ("we'll keep an eye on...") come only from the clinician's note. The narrative's `origin` field records `generated`, `generated_then_edited` or `clinician`, so the attribution line is always accurate.

---

## 4. Conditional rendering rules (v0.2)

New and changed rules are marked **(v0.2)**. All others are as in v0.1.

| Rule | Condition | Behaviour |
|---|---|---|
| B-1 Tiles (v0.2) | Up to 4, in priority order: parent symptom, teacher symptom (same rater only), functioning, goal logs | A tile appears only with 2+ comparable values. Shows instrument, informant, dates and direction. |
| B-2 Rater change (v0.2) | The teacher differs from the previous review | No tile. A note in the context rows: "New teacher... not compared". |
| B-5 Context rows (v0.2) | Treatment, concerns, physical, outstanding | Each row is omitted if empty. Concerns come from the latest tolerability check, flagged "also before medication" where relevant. |
| C-1a By-informant panels | Default; also used when informants used different forms | One chart per informant. |
| C-1b Combined chart (v0.2) | Same instrument, form and scoring for every series on the chart | One chart per subscale. Informants and raters are separate series, never joined or averaged. |
| C-3 Wellbeing (v0.2) | Any RCADS-25 administration | Raw totals only. |
| E-1 Tolerability (v0.2) | Any Threadline tolerability check | Matrix of observations reported at least once, with a shaded pre-medication column, parent comments and teacher concerns below. |
| F-1 Physical cells (v0.2) | Value missing | "not scheduled" if the monitoring plan excluded it, otherwise "not recorded". |
| F-2 Growth charts (v0.2) | Any growth measure on 3+ occasions, or verified centiles exist | Height-for-age and weight-for-age, each needing 2+ points. |
| F-3 Centiles (v0.2) | Values carry a verified reference ID, version and checksum | Curves and a centile column appear; otherwise the reserved strip and a note. |
| S-1 Appendix (v0.2) | `include_measurement_record` | Full request table on its own page. |
| EV-1 Foundations (v0.2) | `include_foundations`, and at least one matching library entry | References filtered by `applies_if` (protocol and data present). |
| FAM-4 Narrative (v0.2) | Always | Generated sentences, the clinician note if present, and an attribution that matches `origin`. |
| FAM-5 Family resources (v0.2) | Always | One link in the footer, with no bibliography. |

---

## 5. Data mapping changes Codex needs to make

I have not assumed any of these exist. Codex should map them to the actual snapshot and database fields.

| Area | Fields the templates need |
|---|---|
| **Rater identity** | `rater_id`, `rater_name` and `informant_role` on every administration. Needed to break lines across teacher changes and to compare tiles only within one rater. |
| **Roles** | `reviewing_clinician`, `findings_author`, `approver`, `amended_by` and `draft_prepared_by`, each a separate field. |
| **Family-facing wording** | `family_text` per decision; `family_clinician_note`; `family_narrative.origin`, `edited_by` and `approved_by`. |
| **Per-item sharing** | `share_family` on every qualitative item, decision and action, plus `sharing_note`. `sharing.teacher_scores_to_family` at the review level. |
| **Structured decisions** | `type`, `text`, `family_text`, `share_family`. |
| **Structured actions** | `who` (role or person), `what`, and `due` (a date or "Ongoing"). |
| **Monitoring schedule basis** | Per request: `requested`, `due`, `received`, `not_expected` reason, `late` note and `basis`. Per physical occasion: `planned[]` and `plan_basis`. |
| **Physical calculation provenance** | Per derived value: `method` (for example BMI from same-occasion height and weight), reference dataset ID, version, checksum and calculated-at. Centiles are stored, never silently recomputed. |
| **Medication context** | On each tolerability check and physical occasion ("Before medication", dose). |
| **Report options** | `symptom_layout`, `include_foundations`, `include_measurement_record`. |
| **Evidence** | Evidence Library entries with `applies_if`, citation, DOI, type and what each informs; the library URL; the family resources URL. |
| **School calendar** | Holiday periods, for "not expected" requests and chart bands. |

---

## 6. Still open

| Item | Owner |
|---|---|
| Confirm tokens and type scale against the live style guide and Codex's UI audit, including whether child plum (#6B4E78) and the amber status colour are acceptable, or which semantic tokens should replace them | Codex, Oliver |
| Approve the Threadline tolerability check wording and response labels | Clinical owner (Dom) |
| Approve the fixed family safety line ("contact your GP, or call 000") | Clinical owner |
| Evidence Library and family-resources URLs | Oliver |
| CGI anchor wording ("mentally ill") in clinical reports, D-CGI-1 | Dom |
| Centile display, BP and HR references, D-PHYS-1 to D-PHYS-4 | Dom, Dave |
| SNAP-5 slot: the symptom chart component is instrument-agnostic and needs the SNAP-5 variant and scoring spec | Dave, snap5 repo |

---

## 7. Verification done

- Every score comes from the v1.1 reference scorer. RCADS raw scores are recomputed without T-tables.
- Every page was checked visually, including in greyscale.
- PDF text was scanned for causal or evaluative language. The only matches are the published CGI anchors and the report's own disclaimers.
- Family summaries were checked to contain no item flagged clinician-only.
- Fonts embed as Inter and Fraunces TrueType subsets.
