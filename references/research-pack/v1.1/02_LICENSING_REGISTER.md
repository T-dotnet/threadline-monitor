# Detailed Licensing Register

Threadline Monitor Research Pack v1.1 | 26 November 2026

> Licensing status is separate from technical completeness and clinical approval. "Free to use on paper" never establishes digital, commercial or software rights. This register records what the owners' published terms say. It is not legal advice, and every "confirm" item needs a written answer from the rights holder.

Machine-readable version: `02_licensing_matrix.csv`.

## 1. Key

| Code | Meaning |
|---|---|
| **P** | Permitted by the owner's published terms |
| **PC** | Permitted with stated conditions (see notes) |
| **RP** | Requires written permission from the owner |
| **X** | Prohibited by the owner's published terms |
| **U** | Not addressed by published terms. Confirm in writing; do not assume |
| **D** | Covered by an unsigned discussion draft only |

## 2. Instrument matrix

| Use | SNAP-5 | SWAN | RCADS-25 | SDQ | WFIRS-P | CGI-S/I | Pittsburgh |
|---|---|---|---|---|---|---|---|
| Paper administration | D | P | P (individual clinical) / RP (institutional) | P (non-commercial) | P | P | U |
| Electronic reproduction | D | P¹ | PC (request 810, EHR incorporation) | **X without youthinmind authorisation** | PC (no changes, notice) | P | U |
| Internal software development | D | P¹ | PC (810; internal distribution allowed) | **X²** | PC | P | U |
| Private synthetic demonstration | D | P¹ | PC (810) | **X²** | PC | P | U |
| External demonstration to clinical collaborators | D | P¹ | U (internal distribution only) | **X²** | PC | P | U |
| Research use | D (data sharing separate) | P | **RP (separate research request)** | P on paper, RP electronic | PC | P | U |
| Clinical use | D | P¹ | RP (organisational clinical use is its own category) / PC under 810 | P on paper, RP electronic | PC | P | U |
| Commercial software incorporation | D (draft clause 2.2 permits fees) | **U** | **X? ("Commercial distribution ... prohibited")**, confirm whether a paid SaaS counts | RP | U | P | U |
| Storage in private source repository | D | P | PC (private internal distribution allowed; keep copies current) | RP | PC | P | U |
| Distribution in compiled application bundles | D (no standalone republication, cl. 2.4) | U | **U/X** (public posting prohibited; distribution to customers unclear) | RP | PC | P | U |
| Modification of wording / presentation | D (presentation yes; wording needs approval, cl. 4) | U (keep verbatim) | RP (derivatives need permission) | **X** ("may not be modified in any way") | **X** (wording); presentation U | P (legally); brief forbids | U |
| Scoring algorithms | D | P (published in protocol) | PC (UCLA resources; commercial distribution of scoring resources prohibited) | RP electronic | P (published) | P | No official scoring |
| Normative reference data | D (future norms cl. 5.2) | None in PhenX; Burton norms not openly tabulated | PC (T-score tables; same commercial restriction) | RP (UK and Australian norms published; electronic use RP) | None official | None | None |

¹ PhenX states "This protocol is freely available; permission not required for use." The worksheet carries "© Dr. James Swanson". PhenX guidance says users remain responsible for owners' licence terms on proprietary protocols. Commercial use is not addressed.
² sdqinfo.org: "Users are not permitted to create or distribute electronic versions for any purpose without prior authorization from youthinmind." Read literally, this covers the internal Monitor demo too. **The v1.0 "demo only" status is not sufficient for SDQ.**

## 3. Findings per instrument

### SNAP-5
- **Owner:** Jim Swanson (Licensor), with contributors listed in the draft's Schedule 2 (Melissa Mulraney and David Coghill, University of Melbourne).
- **Status:** Agreement in principle. *SNAP-5 Digital Implementation Licence v0.3* is a discussion draft ("NOT FOR SIGNATURE").
- **What the draft would grant (if signed as drafted):** a "worldwide, non-exclusive, perpetual and royalty-free licence to reproduce, digitise, display, administer, store, score, report on and otherwise make available" each Licensed Version within Threadline Services, free or for a fee (cl. 2.1-2.2).
- **Draft limits:** no standalone republication (2.4); wording, scoring and translation changes need approval (4.2); legacy versions may be kept for longitudinal comparison (5.4); future norms are included where Licensor controls them (5.2).
- **To confirm:** execution; Schedule 1 (version 1.0 definition); Schedule 2 contributor consents, including whether the University of Melbourne has an interest (cl. 8.1); whether "first digital implementation partner" wording is agreed (6.5).
- **Monitor impact:** use SNAP-5 from the snap5 repo. Commercial Monitor use rests on the draft being signed.

### SWAN
- **Owner:** Dr. James Swanson (© on the PhenX worksheet). **Distributor:** PhenX Toolkit.
- PhenX's own database and documentation are released under CC BY 4.0. The SWAN item content is Swanson's copyright, so the CC licence should not be assumed to cover the items themselves.
- **To confirm with Dr Swanson** (natural alongside SNAP-5): commercial incorporation; distribution in app bundles; presentation adaptations (item-by-item display); whether a SWAN clause should be added to the SNAP-5 licence.

### RCADS-25 (UCLA request 810)
- **Owners:** Bruce F. Chorpita and Susan H. Spence. The v1.0 pack named Chorpita only; **this is corrected here.** Administered by UCLA Child FIRST.
- **Published framework (Permissions Overview):**
  - Instruments are available "at no cost".
  - Written permission is needed for institutional clinical use, any research study, derivatives (including reuse of individual items), translations, and inclusion in a digital platform such as an EHR.
  - **"Commercial distribution of the RCADS instruments" is prohibited**, and this extends to scoring resources, derivatives and items.
  - Public posting is prohibited. Private internal distribution is allowed if users know originals are only available from the UCLA website. Internal copies must be kept current.
- **Request 810 covers:** 25-item, Youth and Caregiver, English, "Electronic Health Record (EHR) Incorporation".
- **Remains to confirm (precisely):**
  1. Is a commercial measurement-based care platform (Monitor) within "EHR Incorporation"?
  2. Does charging for Monitor (or the Evidence Package) count as "commercial distribution", given RCADS content is not sold separately?
  3. Is longitudinal repeated administration covered?
  4. May the T-score tables be reproduced inside Monitor's scoring engine?
  5. May the FHIR content sit in a private repository and be shipped in compiled bundles to clinic customers?
  6. Does each clinic using Monitor need its own "Clinical Measurement (Organizational)" request?
  7. Does research use of Monitor data need a separate research request (the framework says any research study does)?
  8. What attribution wording is required?
  9. Does the gender-neutral caregiver version need a separate request?

### SDQ
- **Owner:** Robert Goodman (© 2005). **Distributor:** youthinmind.
- **Terms:**
  - Paper: "may be downloaded and subsequently photocopied without charge for non-commercial purposes" and "may not be modified in any way".
  - Electronic: "Users are not permitted to create or distribute electronic versions for any purpose without prior authorization from youthinmind."
- **Status: not licensed for any electronic use, including internal demos.**
- **Recommendation:** remove SDQ wording from all Monitor environments (demo included) until youthinmind authorises it. Keep a metadata-only catalogue entry. The context pack already reaches the same conclusion ("SDQ remains metadata-only ... pending digital permission"), and this supersedes the v1.0 "demo only" label.
- The Australian norms (Mellor 2005; Hawes & Dadds 2004; Kremer et al. 2015) are published research data. Their electronic use would also fall under any youthinmind licence.

### WFIRS-P
- **Owner:** University of British Columbia. **Distributor:** CADDRA.
- **Terms (instructions page):** "in the public domain to encourage its use. It can be copied without permission, but the instrument must remain as published without modification." The form footer adds that the full copyright notice must be included in all copies.
- **To confirm with CADDRA/UBC:** commercial software incorporation; whether item-by-item digital display counts as "modification"; current English version. The validation literature used "Version 2" in trials; the Norwegian translation cites "Version 2/2, 2014"; our source says "Version: October 2011".

### CGI-S / CGI-I
- US Government work (Guy 1976, DHEW Publication No. (ADM) 76-338). Public domain.
- **No licence constraint.** The constraints are clinical: clinician-only rating, no automation.

### Pittsburgh Side-Effects Rating Scale
- **Developer:** William E. Pelham, Jr (attribution printed on derived Vanderbilt follow-up forms: "Adapted from the Pittsburgh side effects scale, developed by William E. Pelham, Jr, PhD. Available for downloading at no cost in expanded format at http://ccf.FIU.edu").
- No copyright notice or terms appear on the FIU form. A University of Pittsburgh resource page describes the FIU CCF tools as "free to download and use", but that is a third-party description, not the owner's terms.
- **Status: U for every category.** Ask FIU CCF / Dr Pelham.

## 4. Reference datasets for physical health

| Dataset | Owner | Published terms | Commercial software use | Status |
|---|---|---|---|---|
| CDC 2000 growth charts (LMS files) and CDC 2022 extended BMI | US CDC | US Government work | Public domain in the US; attribution good practice | **P** |
| WHO Child Growth Standards (0-5) / WHO Reference 2007 (5-19) | WHO | WHO Anthro software licence: may be freely distributed "but not in part nor for sale or for use in conjunction with any commercial or promotional purpose" (applies to the software). The data-table terms were not confirmed | **U**: confirm with WHO before commercial use of the data tables | U |
| AAP 2017 BP percentile tables (Flynn et al., Pediatrics 2017;140:e20171904) | American Academy of Pediatrics | Journal copyright | Digital reproduction needs AAP permission | **RP** |
| NHBPEP Fourth Report (2004) BP tables and regression coefficients | US NHLBI | US Government work | Public domain | P (superseded clinically by AAP 2017) |
| Fleming et al. 2011 heart-rate centiles (Lancet 377:1011-18) | Elsevier / authors | Journal copyright | Reproducing centile values: confirm | U |

## 5. Separation applied in this pack

| Tier | Folder | Contents |
|---|---|---|
| A: Reproduction rights confirmed by published terms | `instrument-content/tier-A-confirmed/` | CGI-S, CGI-I (public domain); WFIRS-P (verbatim with notice); SWAN (PhenX: permission not required; commercial use still U) |
| B: Licensed with scope limits | `instrument-content/tier-B-licensed-scope-limited/` | RCADS-25 Youth and Caregiver (request 810; commercial scope unconfirmed) |
| C: Restricted / unresolved | `instrument-content/tier-C-restricted/` | SDQ (**metadata-only**: wording withheld because electronic versions are prohibited without authorisation); Pittsburgh (full wording held, terms unknown, do not render) |
| External | n/a | SNAP-5 (snap5 repo; draft licence) |

Codex may incorporate **Tier A** into development and synthetic demos now (subject to the SWAN commercial confirmation before any paid release). **Tier B** may be used internally under request 810 until UCLA answers the questions above. **Tier C** must not be committed, rendered or shipped. `restricted-sources/` must never be committed.

## 6. Sources

- sdqinfo.org home page and b1.html (downloading notes)
- rcads.ucla.edu/permissionsoverview and /node/16 (Digital Platform Incorporation)
- phenxtoolkit.org/protocols/view/121502, /help/guidance, /resources/download
- WFIRS-Parent_with_Instructions_May_2012.pdf (CADDRA/UBC)
- Guy W (1976) ECDEU Assessment Manual, DHEW (ADM) 76-338
- ccf.fiu.edu/research/_assets/side-effects.pdf; Vanderbilt follow-up forms citing Pelham; yfrp.pitt.edu ADHD resources page
- SNAP-5_Digital_Licence_v0.3.docx (context pack, confidential draft)
- WHO AnthroPlus / Anthro manuals (licence text); cdc.gov/growthcharts; Flynn et al. 2017; Fleming et al. 2011
