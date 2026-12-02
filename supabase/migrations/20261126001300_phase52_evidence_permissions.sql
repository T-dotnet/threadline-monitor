revoke all on public.evidence_references, public.evidence_features, public.evidence_feature_mappings, public.contextual_explanations, public.evidence_suggestions from anon, authenticated;
grant select on public.evidence_references, public.evidence_features, public.evidence_feature_mappings, public.contextual_explanations, public.evidence_suggestions to authenticated;
