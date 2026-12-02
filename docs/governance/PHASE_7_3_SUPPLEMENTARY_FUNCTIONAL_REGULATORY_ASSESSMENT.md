# Supplementary function-by-function Australian regulatory assessment

Date: 26 November 2026

Status: preliminary independent engineering and product assessment for specialist review. It is not legal advice, a TGA determination, an ARTG inclusion, or authority for clinical use.

## Executive position

The lowest defensible burden is not necessarily the lowest available label. It is the lowest pathway that matches Monitor's actual behaviour, intended use, foreseeable use, interfaces and claims.

The current whole-product purpose is ongoing measurement-based care for paediatric ADHD. Monitor collects structured observations, calculates approved questionnaire scores and growth references, compares longitudinal values, creates monitoring schedules, prepares review material and presents the result to clinicians and families. That purpose creates a credible medical-device qualification under section 41BD of the Therapeutic Goods Act 1989 and a strong Rule 4.6 question.

The preliminary position is:

1. A whole-product non-device or excluded-software position is difficult to defend while Monitor is expressly intended to monitor a condition.
2. Several bounded functions can individually remain non-device or potentially excluded: administration, communications, record management, factual survey capture, transparent published calculations and general scientific reference material.
3. The post-1 November 2026 exempt clinical decision support system pathway may fit a narrow clinician-only recommendation function, especially the current guideline-derived physical-monitoring schedule, if all five exemption criteria are demonstrably met. It does not fit family-facing decision support.
4. Class I under Rule 4.6 is plausible only for monitoring information that cannot indicate immediate or other danger. ADHD symptom and functioning trends without thresholds, inference or safety content may support that position. The current inclusion of blood pressure, heart rate, growth, tolerability and future emotional-wellbeing measures makes Class IIa a credible alternative because those outputs could indicate other danger.
5. Any self-harm or immediate-risk detection, urgent safety triage, automated diagnosis, patient-specific treatment recommendation or autonomous clinical interpretation could require Class IIb or Class III depending on the function and consequence.
6. A Class I ARTG inclusion could be commercially useful and proportionate, but it must not be selected by artificially narrowing the intended purpose or ignoring foreseeable use. Specialist advice must decide whether the implemented product can genuinely remain Class I, whether a separate exempt CDSS function is workable, or whether Class IIa is the correct whole-product route.

No clinically useful function is removed by this assessment. Higher-risk functions are identified for transparent design control, clinical and regulatory review, and genuine product-boundary decisions.

## Method

The owner-supplied Luna analysis was used as a process reference only. Its product conclusions were not transferred to Monitor. The assessment applies four questions to each implemented function:

1. Does the function meet the medical-device definition because of its actual intended medical purpose?
2. If it does, is the function excluded by the Therapeutic Goods (Excluded Goods) Determination 2018?
3. If it is not excluded, does the amended clinical decision support system exemption in item 2.15 of Schedule 4 apply?
4. If neither exclusion nor exemption applies, which classification rule applies, with particular attention to Rules 4.5, 4.6, 4.7 and 4.8?

Actual behaviour, claims, audience, consequence, labelling, reports and foreseeable use are considered together. A disclaimer cannot neutralise a medical purpose that the software actually performs. Multifunction software is not excluded merely because one function meets an exclusion. Any proposed separation must be genuine in intended purpose, labelling, release identity, architecture, access, data flow, quality controls and post-market governance.

## Current legislative anchors

- [Therapeutic Goods (Medical Devices) Regulations 2002, compilation effective 1 November 2026](https://www.legislation.gov.au/F2002B00237/2026-11-01/2026-11-01/text/original/epub/OEBPS/document_1/document_1.html): Rule 4.5 covers diagnosis and screening, Rule 4.6 covers information used to monitor a condition or a person's parameters, Rule 4.7 covers treatment or intervention recommendations, and Rule 4.8 covers therapy provided through information.
- [Therapeutic Goods (Excluded Goods) Determination 2018](https://www.legislation.gov.au/F2018L01350/latest/text): items 14D, 14F, 14G, 14I, 14J, 14K, 14L and 14M address surveys, communications, administration, alerts, workflow, middleware, calculators and electronic health records.
- [TGA patient survey exclusion guidance](https://www.tga.gov.au/resources/guidance/understanding-patient-survey-software-exclusion): a digitised established survey may calculate and present a predetermined score to a clinician when the software does not itself infer, diagnose or recommend. Consumer-facing interpretation is materially different.
- [TGA CDSS guidance, updated 10 November 2026](https://www.tga.gov.au/resources/guidance/understanding-clinical-decision-support-system-software-regulation): exempt CDSS must meet all five criteria and must support a health professional rather than a patient or non-health-professional recipient.
- [TGA CDSS amendment notice](https://www.tga.gov.au/news/news-articles/clinical-decision-support-system-exemption-amendments): the clarification amendments commenced on 1 November 2026 and did not expand the exemption.
- [TGA software-based medical-device guidance](https://www.tga.gov.au/resources/guidance/understanding-how-we-regulate-software-based-medical-devices): qualification and classification depend on intended purpose and actual function.

## Function assessment

### F01. Accounts, practice membership, patient relationships and administration

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Creates accounts, records administrative clinician approval, optional practice membership, patient-scoped relationships and invitations, and enforces access. Practice membership never grants patient access. |
| Intended purpose | Identity, access and operational administration. |
| Potential provision | Non-device administrative software; alternatively excluded health-process administration under item 14G or workflow under item 14J. |
| Preferred interpretation | Non-device or excluded supporting function because it does not assess health information or recommend care. |
| Alternative interpretation | It becomes part of the regulated product quality and access system when supplied inseparably with a medical-device function. |
| Supporting evidence | Role and relationship RLS, audited approval states and patient-scoped invitations. Items 14G and 14J expressly address administration, schedules and clinical workflow when there is no medical-purpose analysis. |
| Potential design changes | Keep professional approval distinct from registration verification. Keep patient authority explicit and auditable. Do not use practice membership as a clinical-access shortcut. |
| Specialist questions | Can this remain a non-device supporting subsystem in the same release, or should it be documented as part of the device software system and quality boundary? |

### F02. Patient record, evidence import and source-linked chronology

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Stores patient details, immutable imported evidence, medication and intervention events, observations, goals, physical measurements, source dates and provenance. It does not diagnose or prescribe. |
| Intended purpose | Preserve and present authorised clinical information for ongoing care. |
| Potential provision | Electronic health record exclusion item 14M; middleware exclusion item 14K for pure transmission; otherwise a supporting part of a Rule 4.6 monitoring product. |
| Preferred interpretation | Record storage, provenance and faithful display can remain an excluded or non-device function when considered alone. |
| Alternative interpretation | Item 14M is unavailable to the integrated product because Monitor's stated purpose includes monitoring a condition. The record may therefore sit inside the regulated product boundary. |
| Supporting evidence | Original source snapshots are immutable, historical evidence is not made current, and imported priorities do not become clinical goals automatically. Item 14M expressly excludes an EHR only when it is not intended to monitor or make treatment recommendations. |
| Potential design changes | Preserve a clean distinction between source facts and derived monitoring outputs. Label imports, historical dates and baseline status. Keep adapter logic independent from clinical logic. |
| Specialist questions | Is functional separation inside one product sufficient, or must the record subsystem have a separately stated intended purpose and release identity? |

### F03. Questionnaire rendering, completion, missingness and raw responses

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Renders versioned definitions, validates response types, autosaves, resumes and requires an answer or explicit missing state. Informants and original responses remain distinct. |
| Intended purpose | Collect structured patient, family, teacher, child or clinician-reported information. |
| Potential provision | Patient survey or PROM exclusion item 14D; non-device data capture; Rule 4.5 if the software itself screens or diagnoses; Rule 4.6 if the questionnaire function is intended to monitor a condition. |
| Preferred interpretation | Pure collection and faithful transfer can remain excluded or non-device, especially when the clinician interprets the information. |
| Alternative interpretation | The integrated longitudinal use and Monitor's expressed monitoring purpose may prevent reliance on item 14D for the whole engine. Consumer-facing interpretation would further weaken the exclusion. |
| Supporting evidence | TGA guidance gives excluded examples for digitised established questionnaires that provide responses and predetermined scores to a health professional without inference. Current Monitor does not state a diagnosis or severity classification. |
| Potential design changes | Keep collection, scoring and interpretation as separate controlled stages. Show definition and scoring identity. Do not infer diagnosis, severity class, treatment response or urgency from an answer. |
| Specialist questions | Can item 14D apply to a code-controlled questionnaire module embedded in a Rule 4.6 platform, and what product separation evidence would be required? |

### F04. Published questionnaire scoring

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Deterministically applies a versioned mean, sum, threshold count or direct-value method, blocks insufficient required responses and preserves calculation provenance. Interim SWAN currently uses domain means only. |
| Intended purpose | Reproduce an authorised published scoring method and present the numerical result. |
| Potential provision | Calculator exclusion item 14L; survey exclusion item 14D; exempt CDSS only if the output becomes a clinician recommendation; Rule 4.5 or 4.6 if the software makes an inference or monitoring interpretation. |
| Preferred interpretation | An authorised, faithfully implemented, transparent published score is a calculator or survey output when the software does not turn it into a diagnosis, severity category, treatment recommendation or risk conclusion. |
| Alternative interpretation | A score used by the integrated product to monitor progression may form part of the Rule 4.6 device even if the arithmetic engine is individually excluded. A threshold count labelled as a clinical state could become screening or interpretation under Rule 4.5. |
| Supporting evidence | Item 14L covers calculators using relevant published clinical standards or authoritative sources, or outputs the user can validate. TGA patient-survey guidance permits predetermined scoring where the clinician remains the interpreter. |
| Potential design changes | Display scoring source, version, formula or logic, answered denominator, missingness and reproducible inputs. Keep interpretive labels out of the scoring definition unless separately approved and classified. |
| Specialist questions | Does each planned instrument score qualify under 14D, 14L or neither? Does a published severity band remain a calculation, or is it an inference? How should clinician-entered CGI ratings be treated? |

### F05. Baseline establishment

| Field | Assessment |
|---|---|
| Actual implemented behaviour | A clinician explicitly confirms whether a historical result is a historical reference or treatment baseline. The software does not select a baseline automatically. |
| Intended purpose | Establish the reference point used in later review. |
| Potential provision | Clinical workflow item 14J; EHR item 14M; part of Rule 4.6 when used for monitoring change. |
| Preferred interpretation | Clinician-authored record and workflow function. The software does not make the clinical decision. |
| Alternative interpretation | Because later comparisons depend on the baseline, the function may be part of the regulated monitoring system and its usability becomes safety-critical. |
| Supporting evidence | Baseline type, actor, time and note are stored and auditable. Historical evidence is not silently promoted. |
| Potential design changes | Retain explicit clinician confirmation, visible baseline type and reversible correction through auditable versioning. |
| Specialist questions | Should baseline confirmation be inside the device quality boundary even if the decision itself is clinician-authored? |

### F06. Longitudinal numerical comparison and trajectories

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Plots compatible instrument, version, scoring method, domain and informant series separately. It shows values and factual changes. It does not infer cause or prove treatment effect. |
| Intended purpose | Let clinicians and families review change over time during ongoing monitoring. |
| Potential provision | Rule 4.6 is the direct candidate. EHR item 14M may cover passive display only if the function is not intended to monitor. Calculator item 14L may cover arithmetic deltas but not the whole monitoring use. |
| Preferred interpretation | If regulated, Class I under Rule 4.6 is arguable for non-urgent symptom and function information that cannot indicate danger, with no thresholds, alerts or interpretation. |
| Alternative interpretation | Class IIa under Rule 4.6 if the information could indicate other danger. Class IIb if it could indicate immediate danger. The platform's physical-health, tolerability and emotional-wellbeing scope makes this a material whole-product issue. |
| Supporting evidence | Current code never joins incompatible versions or informants, omits missing values and states that change is descriptive. Rule 4.6 classification turns on whether the information could indicate immediate danger, other danger or neither. |
| Potential design changes | Retain factual values, uncertainty and provenance. Define, by data domain, whether any output can indicate danger. Keep urgent-risk domains outside a Class I claim unless the specialist accepts them. |
| Specialist questions | Do ADHD symptom, functional impairment, tolerability, growth, blood pressure, heart rate and emotional-wellbeing domains have different Rule 4.6 classes? Does one integrated product take the highest applicable class? |

### F07. BMI, CDC growth reference and growth charts

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Calculates BMI from height and weight, age in months, z-scores and percentiles from pinned CDC 2000 data and the CDC 2022 extended BMI method. It displays provenance and descriptive 3rd, 50th and 97th curves without clinical thresholds or recommendations. |
| Intended purpose | Provide a traceable reference calculation for recorded paediatric growth values. |
| Potential provision | Calculator exclusion item 14L; part of Rule 4.6 monitoring; potentially Rule 4.5 if the software classifies weight status or screens for a condition. |
| Preferred interpretation | Transparent published calculator under item 14L while it presents only source-linked numerical references and does not classify, diagnose, flag or recommend. |
| Alternative interpretation | Because CDC describes growth charts as monitoring tools and Monitor uses them longitudinally, the function may be Rule 4.6. It could be Class IIa if the information could indicate other danger. |
| Supporting evidence | [CDC growth-chart data files](https://www.cdc.gov/growthcharts/cdc-data-files.htm) provide LMS parameters. [CDC extended BMI data](https://www.cdc.gov/growthcharts/extended-bmi-data-files.htm) provides LMS and sigma methods. CDC states that growth charts contribute to an overall clinical impression and are not a sole diagnostic instrument. |
| Potential design changes | Preserve exact source version, checksums, formula, parameters, valid age and sex scope and explicit non-interpretive wording. Independently verify interpolation and boundary behaviour. Do not add weight-status categories, abnormality flags or advice without renewed review. |
| Specialist questions | Does the Australian context or use of US reference data affect the intended purpose or clinical evidence? Is current interpolation consistent with the authoritative implementation? Does the output qualify under 14L inside a monitoring platform? |

### F08. Physical-health values and tolerability observations

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Clinicians record height, weight, blood pressure, heart rate and structured tolerability observations. Values are shown factually. Non-zero tolerability severity receives warning-colour emphasis and review preparation sets an attention flag. No physiological threshold is applied. |
| Intended purpose | Preserve relevant physical-health and treatment-experience information for clinical review. |
| Potential provision | EHR item 14M for faithful record display; Rule 4.6 monitoring; Rule 4.5 if a future threshold identifies a condition; alert item 14I only for a sole information-only health-professional alert. |
| Preferred interpretation | Recording and faithful display remain factual. Visual emphasis that merely mirrors the entered severity is not a new clinical inference, but it belongs in the regulatory and safety boundary. |
| Alternative interpretation | The selection and emphasis of non-zero severity may be viewed as patient-specific monitoring or prioritisation. Blood pressure, heart rate or marked tolerability information could indicate other danger, supporting Class IIa under Rule 4.6. Immediate-risk content could support Class IIb. |
| Supporting evidence | No thresholds, reference ranges, diagnostic statements or treatment advice are generated. The source severity remains visible. TGA alert guidance distinguishes information-only alerts from software that screens, monitors or directs action. |
| Potential design changes | Make visual emphasis explicitly source-derived, not an algorithmic risk flag. Keep urgent monitoring out of scope. If thresholds are later introduced, require separate clinical, safety and regulatory approval. |
| Specialist questions | Does source-derived colour emphasis constitute interpretation? Which physical and tolerability outputs could legally indicate other danger even without a threshold? |

### F09. Guideline-derived physical-monitoring schedule

| Field | Assessment |
|---|---|
| Actual implemented behaviour | From medication start or dose-change dates and the latest physical record, the software calculates due or upcoming height, weight, blood-pressure and heart-rate checks. It cites AADPA sections 5.7.6 or 5.7.7 and presents schedule details to the clinician. |
| Intended purpose | Prompt a clinician about guideline-derived monitoring completeness. |
| Potential provision | Excluded administration or workflow under items 14G or 14J if it is purely a clinician-selected schedule; exempt CDSS item 2.15 if it makes a transparent recommendation to a health professional; Rule 4.7 if it recommends an intervention and is not exempt; Rule 4.6 if treated as monitoring state or parameters. |
| Preferred interpretation | The current automatic date calculation is best treated as a clinician-only recommendation candidate for the amended CDSS exemption, not as a mere calendar. It must satisfy all five criteria and the exemption conditions. |
| Alternative interpretation | If the dates are regarded as the software specifying a monitoring intervention rather than assisting a clinician, Rule 4.7 may apply. If a clinician manually selects every schedule, items 14G or 14J may be stronger. |
| Supporting evidence | The amended item 2.15 requires a recommendation solely to assist a health professional, no medical-image or device-signal processing, no replacement of judgement, no software diagnosis or treatment decision, and displayed guidelines, calculations or logic that the clinician can readily verify. Current UI shows the due date and AADPA basis but has not been specialist-assessed for sufficient verification. |
| Potential design changes | Label the output as a guideline-derived prompt, show the calculation rule and source version, provide clinician confirm, dismiss and override actions, preserve the decision and prevent automatic treatment changes. Keep it out of family decision support. |
| Specialist questions | Is arranging a measurement a treatment or intervention under Rule 4.7? Does AADPA source display meet limb (e)? Is a CDSS exemption preferable to Class I or IIa inclusion for this function? |

### F10. Clinician-selected measurement plans and reminders

| Field | Assessment |
|---|---|
| Actual implemented behaviour | A clinician selects instrument, informant, cadence and due timing. The system materialises requests and sends date-based in-app or controlled communication reminders with duplicate and completion suppression. |
| Intended purpose | Execute the clinician's chosen monitoring plan and reduce missed collection. |
| Potential provision | Administration item 14G, workflow item 14J, communication item 14F and information-only alert item 14I; Rule 4.7 if the software selects the schedule based on clinical data. |
| Preferred interpretation | Excluded workflow and communications when the clinician chooses the plan and reminders depend only on dates and request status. |
| Alternative interpretation | Automatic cadence selection or patient-specific schedule recommendations can become CDSS or a Rule 4.7 function. Condition-derived overdue prioritisation may become Rule 4.6. |
| Supporting evidence | Current plan customisation records that the clinician customised the schedule. Reminders are suppressed after completion, cancellation or expiry and do not contain clinical interpretation. |
| Potential design changes | Keep date reminders separate from health-state alerts. Record whether cadence was clinician-selected, protocol-defaulted or software-recommended. Require confirmation for any protocol default. |
| Specialist questions | Can a code-controlled protocol default remain workflow if the clinician confirms it? What wording differentiates a calendar reminder from a clinical recommendation? |

### F11. Action-oriented home and overdue states

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Shows counts of overdue and outstanding requests and missing informants based on workflow status and dates. It does not rank clinical deterioration or detect risk. |
| Intended purpose | Operational workflow management. |
| Potential provision | Items 14G, 14I and 14J; Rule 4.6 if future prioritisation uses health-state data. |
| Preferred interpretation | Excluded workflow function because current signals are administrative and date-based. |
| Alternative interpretation | A future score-based attention queue, deterioration flag or safety alert would be monitoring or decision support and may set the product's classification. |
| Supporting evidence | `collectionReadiness` counts request states and informants only. It does not inspect clinical values. |
| Potential design changes | Keep administrative urgency visually and semantically distinct from clinical urgency. Any clinical alert needs a separate feature identity and release gate. |
| Specialist questions | Does the wording "What needs attention" imply clinical interpretation despite the date-only implementation? |

### F12. Deterministic review preparation and longitudinal factual synthesis

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Selects recent source facts, states numerical before-and-after values, lists missing information and marks non-zero tolerability for attention. It does not generate diagnosis, causation or treatment advice. |
| Intended purpose | Help a clinician prepare for a structured review without replacing judgement. |
| Potential provision | EHR or workflow exclusion; Rule 4.6 monitoring; exempt CDSS only if the output is treated as a recommendation. |
| Preferred interpretation | Factual compilation and arithmetic comparison can remain non-recommendatory, but the selection logic is safety-relevant and should remain inside the controlled regulatory boundary. |
| Alternative interpretation | Automated selection of what deserves attention may be clinical interpretation or decision support. If it influences care priority, Rule 4.6 or 4.7 may apply. |
| Supporting evidence | Each fact names its source record. Changes state that they are descriptive and do not establish treatment effect. Clinician findings and decisions are entered separately. |
| Potential design changes | Show why each item appears, allow source drilldown, distinguish "recent", "missing" and "source-reported severity" from risk, and prevent automatic clinical conclusions. |
| Specialist questions | At what point does deterministic selection or summarisation become a recommendation under item 2.15? |

### F13. Clinician-authored findings, decisions and agreed actions

| Field | Assessment |
|---|---|
| Actual implemented behaviour | The clinician records findings, decisions, agreed actions, responsibilities and the next review date. The software stores and presents those decisions without generating them. |
| Intended purpose | Document the clinician-led review and care plan. |
| Potential provision | EHR item 14M, workflow item 14J and communication item 14F. |
| Preferred interpretation | Non-device or excluded record and workflow function. The clinical decision belongs to the clinician. |
| Alternative interpretation | Validation, forced choices or future recommendations could make the software a decision-support or treatment-recommendation function. |
| Supporting evidence | Free-text fields and explicit approval preserve human authorship. No automatic prescription, medication or treatment choice exists. |
| Potential design changes | Continue recording author, approver and source. Do not auto-populate clinical decisions from scores. |
| Specialist questions | Are any completeness rules sufficiently directive to be treated as decision support? |

### F14. Automated report preparation, approval and family summary

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Deterministically assembles source-linked facts, clinician-authored decisions, numerical tables, charts and limitations into draft reports. Clinicians can edit drafts, approve immutable versions and separately share family summaries. |
| Intended purpose | Prepare an accurate factual record and communication after a clinician-led review. |
| Potential provision | EHR item 14M, communications item 14F, workflow item 14J; Rule 4.6 where monitoring outputs are reproduced; CDSS if generated text becomes a clinical recommendation. |
| Preferred interpretation | Factual report preparation is a supporting record and communication function. The report inherits the regulatory status of any monitoring outputs it contains, but report assembly does not add a new diagnosis or treatment recommendation. |
| Alternative interpretation | Generated narrative that selects significance, states improvement or deterioration, or advises next action would be clinical interpretation and may invoke Rules 4.6 or 4.7. |
| Supporting evidence | Drafts state their limitations, changes are descriptive, clinical decisions are clinician-authored and approval is required before sharing. |
| Potential design changes | Keep generated prose source-linked and inspectable. Preserve clinician edit and approval. Prohibit causal, diagnostic, risk and treatment language unless separately approved. |
| Specialist questions | Is the current family narrative a passive summary or patient-facing decision support? Does the report need device labelling or an ARTG identifier if the platform is regulated? |

### F15. Evidence Library and contextual scientific explanations

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Stores citations, evidence summaries, limitations, feature mappings and concise contextual explanations. Content is governed and progressively disclosed. It does not combine a patient's values with a source to produce a recommendation. |
| Intended purpose | General scientific transparency and product-method context. |
| Potential provision | General reference information, ordinarily non-device; exempt CDSS or regulated decision support if future content becomes patient-specific. |
| Preferred interpretation | Non-device general information and governance content. |
| Alternative interpretation | A contextual explanation placed beside a patient result could be perceived as interpretation if wording refers to that patient's state or recommended action. |
| Supporting evidence | Current `EvidenceInfo` shows a fixed rationale and source titles only. Literature suggestions never become endorsed evidence automatically. |
| Potential design changes | Keep explanations general, source-linked and audience-reviewed. Do not dynamically transform them into patient-specific advice. |
| Specialist questions | What interface proximity or wording would turn general context into patient-specific clinical decision support? |

### F16. Communications, export and synthetic secure messaging

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Sends or simulates minimum-content transactional communications, exports structured records and prepares synthetic secure messages from approved reports. No live HealthLink transmission occurs. |
| Intended purpose | Transfer authorised information and support workflow. |
| Potential provision | Communications item 14F and middleware item 14K. |
| Preferred interpretation | Excluded supporting functions when they transmit without changing clinical meaning. |
| Alternative interpretation | Transformation, filtering or routing based on clinical meaning could place the adapter within the medical-device function. |
| Supporting evidence | Versioned payloads preserve provenance and delivery state. Synthetic acknowledgement does not claim human review. |
| Potential design changes | Keep transport logic provider-independent and clinically neutral. Validate exact fidelity. Do not mark accepted transport as clinical action. |
| Specialist questions | What labelling and technical-file boundary is required for regulated report content sent through an excluded communication adapter? |

### F17. Independent family monitoring

| Field | Assessment |
|---|---|
| Actual implemented behaviour | A family can create an independent child record, start an eligible parent questionnaire, add observations, strengths and goals, and review a family-facing history. The UI states that this is not clinician-directed care or an urgent service. |
| Intended purpose | Support family-led longitudinal tracking before or outside formal clinician connection. |
| Potential provision | Patient survey item 14D for collection-only functions; consumer self-management item 14A only if every criterion is met and the condition is not serious; Rule 4.6 for monitoring; Rule 4.5 if interpreted as screening. The CDSS exemption is unavailable for patient or family decision support. |
| Preferred interpretation | Raw collection and personal record functions may remain excluded, but the family-facing monitoring purpose needs a separate assessment from clinician-directed care. |
| Alternative interpretation | Longitudinal presentation to a family may be Rule 4.6 monitoring. If scores, risk states or severity interpretations are presented directly, Rule 4.5 or a higher Rule 4.6 class may apply. |
| Supporting evidence | Current family experience does not diagnose, recommend treatment or claim continuous monitoring. TGA CDSS guidance states that decision support delivered directly to patients or other non-health professionals does not qualify for the exemption. |
| Potential design changes | Keep urgent-risk interpretation absent, separate raw facts from clinical interpretations, show the source and limits of scores and make clinician connection optional. Do not rely on safety wording alone if the behaviour is therapeutic. |
| Specialist questions | Is paediatric ADHD a serious condition for item 14A? Can family tracking of ADHD symptoms remain Class I under Rule 4.6? What family-facing score detail is permissible under 14D? |

### F18. Emotional wellbeing and concerning responses

| Field | Assessment |
|---|---|
| Actual implemented behaviour | RCADS-25 exists as metadata only and is not active. No self-harm or crisis instrument, threshold, risk classifier, safety alert or automated escalation is implemented. The platform can technically store child and family responses once an approved definition exists. |
| Intended purpose | Future measurement of emotional wellbeing as one domain of ongoing care, subject to rights and clinical approval. |
| Potential provision | Item 14D for collection and established scoring without inference; Rule 4.5 for screening or diagnosis; Rule 4.6 for monitoring; Rule 4.7 if the software recommends action. Immediate-danger output could be Class IIb under Rule 4.6 or Class III for direct diagnosis or screening under Rule 4.5. |
| Preferred interpretation | Keep inactive until the exact definition, scoring, audience, response handling and safety model are approved. Collection and transparent scoring alone may remain lower burden, but concerning-response handling cannot be left implicit. |
| Alternative interpretation | A score or single answer that indicates self-harm or acute danger can make the information an immediate-danger output even if the software uses a published threshold. Direct consumer interpretation materially increases risk. |
| Supporting evidence | No questionnaire wording or scoring is deployed. Child content remains unavailable. The safety case already treats an assumed monitored disclosure as critical. |
| Potential design changes | Define whether the product merely records the original response, highlights it, notifies a clinician or directs emergency action. Establish response times, support hours, consent and safeguarding before activation. Treat any urgent-risk detection as a separately classified capability. |
| Specialist questions | Does raw presentation of a concerning response constitute immediate-danger information under Rule 4.6? When does an established score become screening under Rule 4.5? Which audience and escalation model is required? |

### F19. Instrument Library and governance controls

| Field | Assessment |
|---|---|
| Actual implemented behaviour | Stores technical, licensing, clinical and activation states separately, previews definitions read-only, and requires audited activation. It does not let administrators author unrestricted questionnaires or scoring. |
| Intended purpose | Quality and release governance for measurement definitions. |
| Potential provision | Non-device administration; part of the medical-device quality and change-control system if Monitor is regulated. |
| Preferred interpretation | Non-clinical administration function that supplies essential release evidence and control. |
| Alternative interpretation | If administrators could change scoring or clinical logic at runtime, it would become a configurable manufacturing or design function with significant change-control consequences. |
| Supporting evidence | Definitions remain code-controlled, immutable, versioned and content-hashed. Clinical approval cannot be simulated by technical administration. |
| Potential design changes | Add a regulatory status and intended-purpose impact record to each clinically meaningful capability. Prevent activation until the relevant regulatory assessment is approved. |
| Specialist questions | Which definition changes require a new ARTG entry, variation, updated declaration or conformity evidence? |

## Pathway comparison

Costs below are 2026 Australian dollars. Official TGA fees are current from 1 July 2026. Commercial ranges are order-of-magnitude planning allowances, not quotations. They exclude ordinary product development, hosting, insurance, GST and major new clinical studies unless noted. Specialist and conformity-body quotes are required.

| Pathway | Regulatory rationale | Required boundary and likely product change | Core obligations | Approximate cost | Commercial advantages | Commercial disadvantages and future implications |
|---|---|---|---|---|---|---|
| Non-medical-device | Software does not have a therapeutic or other medical-device purpose and only records, transmits or administrates information. | Would require the whole actual product to stop being intended for monitoring, which conflicts with Monitor's name, behaviour and strategic purpose. Not recommended as a whole-product strategy. | General consumer, privacy, clinical-service, contract and safety obligations still apply. Maintain evidence for the qualification decision and claims control. | TGA fee: A$0. Planning allowance: about A$10,000 to A$40,000 initially and A$5,000 to A$20,000 yearly for specialist review, claims control and change assessment. | Lowest direct burden and fastest changes. | Weak fit to actual product, risk of misleading claims, no ARTG trust signal and fragile as monitoring features expand. |
| Excluded software | A function meets a specific item 14A to 14O exclusion. Excluded goods are not medical devices. | Strong for discrete communications, administration, workflow, record, survey and calculator functions. Weak for the integrated whole because many exclusions expressly prohibit a monitoring purpose. Genuine modular separation may be needed. | Document each exclusion criterion, control claims and reassess every change. Other legal, privacy, clinical and safety duties remain. | TGA fee: A$0. Planning allowance: about A$15,000 to A$50,000 initially and A$5,000 to A$25,000 yearly. | Low burden and useful for clearly bounded support modules. | Multifunction risk, no ARTG signal, and future clinical logic can invalidate the exclusion. Artificial splitting is not defensible. |
| Exempt CDSS | The function is a medical device but meets all five item 2.15 criteria for a transparent recommendation solely to a health professional. | Candidate for the guideline-derived monitoring schedule and similar clinician-only prompts. Requires transparent logic, professional recipient, confirm or override, no autonomous diagnosis or treatment decision, and no family-facing recommendation. | Essential Principles, appropriate conformity procedures, technical and clinical evidence, change control, adverse-event reporting, records, TGA inspection readiness and sponsor notification within 20 working days of importation or supply. No ARTG inclusion is required while the exemption applies. | No ARTG application or annual charge identified for the exemption. Planning allowance: about A$30,000 to A$100,000 initially and A$15,000 to A$50,000 yearly. | Retains useful transparent clinician support without ARTG inclusion. | Still a regulated medical device, no ARTG listing signal, criteria are strict, family-facing support is excluded and future opacity or automation can end the exemption. |
| Class I under Rule 4.6 | Regulated monitoring software whose information cannot indicate immediate or other danger. | Requires a credible domain boundary. Factual non-urgent symptom and function monitoring may fit. Physical health, marked tolerability and emotional-wellbeing risk need separate specialist assessment or separate higher-risk capability boundaries. | Australian sponsor and manufacturer responsibilities, Essential Principles, technical documentation, risk management, clinical evidence, software verification, labelling, Australian Declaration of Conformity, ARTG inclusion, complaints, vigilance, post-market monitoring, corrective action and change control. | Official floor: A$651 ARTG application plus A$121 annual charge. A level 1 audit, if applied, is A$4,926. Planning allowance: about A$40,000 to A$120,000 initially and A$20,000 to A$60,000 yearly. | ARTG presence can strengthen procurement confidence and provides a proportionate regulated foundation. Class I non-sterile, non-measuring devices generally use self-certification. | Requires disciplined quality and evidence systems. Any danger-indicating output or treatment recommendation can raise classification. False Class I positioning creates enforcement and safety risk. |
| Class IIa | Rule 4.6 information could indicate other danger, or another applicable rule produces Class IIa. | Can retain broader physical-health, tolerability and emotional-wellbeing monitoring if supported by evidence, risk controls and the final intended purpose. | Class I obligations plus appropriate third-party or TGA conformity evidence, stronger QMS, clinical evaluation, software lifecycle, risk, human factors, cybersecurity, supplier and post-market controls. | Official ARTG floor: A$1,244 application plus A$1,305 annual charge. A level 1 audit is A$4,926 when applicable. TGA direct conformity assessment starts with A$1,603 application; a full-QMS initial assessment is A$36,249 and surveillance A$10,526, before other assessment, consultancy, testing and certification costs. Planning allowance: about A$150,000 to A$400,000 initially and A$50,000 to A$150,000 yearly. | Stronger commercial assurance and less pressure to remove clinically valuable non-urgent safety-relevant domains. Better foundation for broader clinical markets. | Higher cost, lead time and change-control burden. Research-led feature changes require formal regulatory impact assessment. |
| Class IIb or Class III | Rule 4.6 immediate-danger monitoring can be IIb. Rule 4.5 direct diagnosis or screening can be IIb or III depending on the condition. Rule 4.7 treatment recommendations can also raise class. | Triggered by urgent risk detection, self-harm triage, autonomous diagnosis, high-consequence treatment recommendation, or similar outputs. Avoid accidental activation, but do not suppress a clinically justified future capability solely to avoid regulation. | More demanding conformity, clinical evidence, risk management, usability, cybersecurity, post-market and vigilance. Exact route depends on the rule and device kind. | Official ARTG fees: IIb A$1,244 plus A$1,305 yearly; III A$1,603 plus A$1,662 yearly. Conformity and clinical-evidence costs dominate. Planning allowance: about A$250,000 to A$700,000 or more initially for IIb, and A$500,000 or more for Class III, with substantial ongoing assurance. | Supports genuinely valuable high-risk clinical functions and stronger regulated claims when justified. | Highest cost, time and evidence burden. Major implications for architecture, quality system, support hours, incident response and research change velocity. |

Official fees are sourced from the [TGA fees and charges summary from 1 July 2026](https://www.tga.gov.au/sites/default/files/2026-06/fees-charges-summary-1-july-2026.pdf). Class I obligations are summarised in the [TGA Declaration of Conformity guidance](https://www.tga.gov.au/resources/guidance/completing-declaration-conformity-class-1-medical-devices) and [post-market guidance](https://www.tga.gov.au/resources/guidance/understanding-your-post-market-responsibilities-medical-devices).

## Can current functionality be retained in Class I or lower?

### Functions with a credible Class I or lower position

- Identity, patient relationships, administration and practice membership.
- Communications, export and transport that preserve meaning.
- Faithful record storage, source provenance and clinician-authored decisions.
- Pure questionnaire collection and transparent published scoring without inference.
- Transparent BMI and CDC calculations without categories, thresholds or advice.
- Date-based workflow reminders selected by the clinician.
- General Evidence Library information without patient-specific application.
- Factual report assembly with clinician edit and approval.
- ADHD symptom and functioning trends that do not indicate danger, subject to specialist agreement on the exact intended use and claims.

### Current functions that may prevent a whole-product Class I conclusion

- Blood pressure and heart-rate monitoring, because the information may indicate other danger.
- Growth and BMI monitoring, depending on the claim, audience and whether abnormality or weight status is inferred.
- Marked tolerability observations and source-derived attention emphasis.
- Guideline-derived physical-monitoring schedules, because the software calculates a patient-specific clinical prompt from treatment events.
- Emotional-wellbeing measures once activated, especially any response or score associated with acute risk.
- Family-facing longitudinal monitoring if outputs go beyond raw collection and factual history.

The product can preserve these functions without immediate removal. The recommended course is to keep the current private synthetic release unchanged, add explicit regulatory capability boundaries and obtain Tajanka's view on whether:

1. the whole integrated platform is properly Class IIa under Rule 4.6;
2. a Class I monitoring scope can include the current factual physical and tolerability data because no danger inference is generated;
3. the guideline-derived schedule can be a separately controlled exempt CDSS function; and
4. family monitoring should have a separate intended purpose, audience and regulatory route.

## Higher-class triggers and value-preserving alternatives

| Trigger | Potential consequence | Lower-burden alternative that retains value |
|---|---|---|
| Software labels a questionnaire result as a diagnosis or clinical severity state | Rule 4.5, potentially IIa, IIb or III | Present the authorised score, denominator, published method and source for clinician interpretation. |
| Software combines scores, physical values and history into a deterioration conclusion | Rule 4.6, likely IIa and possibly IIb | Show separate source-linked trends and factual changes without a danger or causal inference. |
| Self-harm or urgent-risk detection and escalation | Rule 4.6 IIb or Rule 4.5 higher class | Preserve the original response and an approved safety message. Add automated triage only when the higher-class pathway, support model and clinical evidence are authorised. |
| Software recommends a medication, dose or treatment change | Rule 4.7, likely IIa or higher | Let clinicians record their decision. Show general guideline context without applying it to select treatment. |
| Software automatically sets a clinical monitoring schedule from treatment history | Exempt CDSS candidate or Rule 4.7 | Show transparent guideline-derived suggested dates, require clinician confirmation and permit override with audit. |
| Family receives a patient-specific interpretation or recommendation | CDSS exemption unavailable; Rule 4.5, 4.6 or 4.7 may apply | Provide source values, plain-language factual explanation and clinician-approved summary without automated patient-specific advice. |
| Growth output adds categories, abnormality flags or treatment advice | Rule 4.5, 4.6 or 4.7 | Retain the percentile, z-score, reference source and provenance only. |
| AI selects significance, predicts outcome or recommends action | Qualification and classification may rise, with added opacity risk | Retain deterministic, source-linked synthesis and clinician approval. Assess any future AI feature separately. |

## Permanent regulatory architecture

Regulatory strategy is now an architectural control, not a one-time launch document. Every clinically meaningful capability must record:

- stable capability identifier and version;
- actual output and intended purpose;
- intended user and recipient;
- disease, condition, parameter and population;
- source data and whether the function calculates, compares, infers, recommends or acts;
- exclusion, exemption or classification hypothesis;
- danger and treatment-consequence assessment;
- clinical, rights, regulatory and evidence approval states;
- labelling and claims boundary;
- applicable tests, hazards, post-market signals and change impact;
- release status and rollback rule.

Activation must be prevented when the required clinical, licensing or regulatory state is absent. Changes to recipients, thresholds, scoring, norms, urgency, patient-specific interpretation, AI, treatment recommendations, disease scope or marketing claims require renewed assessment before release.

A module is not treated as legally separate merely because it is a separate TypeScript file or database table. Any future product separation must be demonstrated through separate intended purpose, labelling, build and version identity, access, user journey, quality records, technical file, change control and post-market responsibilities.

## Prioritised questions for Tajanka

1. Does the implemented whole product qualify as a medical device because of its explicit ongoing monitoring purpose, even where individual survey, calculator and record functions are excluded?
2. For current ADHD symptom and functioning outputs, can Rule 4.6(c) Class I be defended because the information is not intended to indicate danger?
3. Do blood pressure, heart rate, growth, tolerability or emotional-wellbeing data make the integrated product Class IIa under Rule 4.6(b), even without thresholds or interpretation?
4. Does raw display of a concerning response make information capable of indicating immediate danger under Rule 4.6(a), or is an automated inference or alert required?
5. Can questionnaire rendering and transparent established scoring remain excluded under items 14D or 14L when embedded in a longitudinal monitoring platform?
6. Does the implemented AADPA-derived physical-monitoring schedule meet the amended item 2.15 exemption, and what additional logic display, confirmation and labelling are needed?
7. Is a clinician-confirmed protocol default workflow, exempt CDSS or a treatment or intervention recommendation under Rule 4.7?
8. Can independent family monitoring be Class I under Rule 4.6, and what information may be shown directly without becoming screening or patient-facing decision support?
9. Would a genuine Class I core plus separate exempt or Class IIa capability be accepted, and what degree of product, release and quality-system separation is required?
10. Is an Australian Class I ARTG strategy commercially and legally preferable to relying on multiple exclusions, given Monitor's roadmap and foreseeable use?
11. Which software changes would require a new ARTG entry, variation or updated conformity evidence?
12. What final intended-purpose and claims wording accurately captures Monitor without artificially narrowing its real behaviour?

## Interim governance decision

- Continue the private synthetic demonstrator without a regulatory or clinical-use claim.
- Do not represent Monitor as non-device, excluded, exempt, Class I, Class IIa, ARTG-included or clinically approved until specialist advice is accepted.
- Treat Class I ARTG inclusion as an acceptable and potentially advantageous target, not a failure state.
- Treat Class IIa as a credible, proportionate alternative if retaining physical, tolerability and emotional-wellbeing monitoring makes Class I indefensible.
- Keep urgent-risk detection, diagnosis, treatment recommendation and autonomous interpretation disabled unless separately authorised and supported by the applicable higher-class pathway.
- Preserve all current clinically useful functionality while the specialist review determines the correct route.

