update public.contextual_explanations
set concise_rationale='Regular weight records provide factual context during ADHD care. Monitor stores valid raw measurements and database-calculated age and BMI. Reference centiles remain unavailable unless an authoritative server-controlled calculation is completed.',
    detailed_rationale='Published evidence and Australian and UK guidelines support periodic weight measurement during ADHD treatment. Monitor records raw weight and database-calculated age and BMI. The database does not accept browser-supplied centiles or z-scores. If an authoritative reference calculation is unavailable or ineligible, the valid raw measurement is retained with an explicit limitation. Monitor does not determine whether an individual change is clinically significant. Group-level findings do not predict an individual child''s course.',
    design_decisions=array['Raw measurements remain available when a reference calculation cannot run.','CDC centile display requires an authoritative server-controlled implementation and clinical approval.','Missing measurements are shown as not recorded, never assumed not due.'],
    updated_at=now()
where explanation_key='uc-01-weight-tracking';

update public.contextual_explanations
set concise_rationale='Repeated height and weight records can be reviewed over time. Monitor currently retains raw measurements and database calculation provenance without trusting browser-supplied centiles.',
    detailed_rationale='Repeated height and weight records can add longitudinal context. CDC centiles describe position relative to a US reference population and are not a diagnosis, forecast or expected individual growth path. Monitor currently stores valid raw measurements, database-calculated age and BMI, and an explicit reference-calculation status. Browser-supplied centiles and z-scores are not stored as authoritative results. Server-controlled CDC centiles remain pending independent implementation verification and clinical approval.',
    design_decisions=array['Database-derived age and BMI only in the current release.','CDC reference centiles remain unavailable until server-controlled verification and clinical approval.','No individual trajectory is labelled normal or abnormal.'],
    updated_at=now()
where explanation_key='uc-02-height-and-growth-charts';

update public.contextual_explanations
set detailed_rationale='A versioned instrument fixes its questions, response options and scoring rules. Monitor preserves instrument identity, version, scoring provenance, informant, individual rater identity and original responses. Longitudinal comparison is limited to the same instrument, instrument version, scoring method, subscale, informant role and individual rater. Published evidence supports measurement-guided care generally, but it does not establish that Monitor improves outcomes or that a particular score change was caused by treatment.',
    updated_at=now()
where explanation_key='uc-04-adhd-symptom-scores';

update public.contextual_explanations
set detailed_rationale='Longitudinal views can help a clinician review factual measurement and treatment chronology. Monitor keeps instruments, versions, scoring methods, subscales, informant roles and individual raters distinct. Treatment events are presented as separate dated records in the current release and are not overlaid as causal markers on measurement charts. Monitor does not calculate treatment efficacy, attribute causality or recommend a medication decision.',
    design_decisions=array['Separate dated treatment history and compatible measurement series.','No causal overlay or treatment-effect calculation.'],
    updated_at=now()
where explanation_key='uc-11-medication-history-and-outcome-charts';

insert into public.audit_events(actor_id,action,detail)
select id,'phase75b_contextual_explanations_reconciled',jsonb_build_object('expert_review_pending',true,'synthetic_only',true)
from public.profiles where role='admin';
