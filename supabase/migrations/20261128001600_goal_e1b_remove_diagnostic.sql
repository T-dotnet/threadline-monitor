-- Remove the temporary reviewer-scoped Goal E1B diagnostic when present.
drop function if exists public.goal_e1b_acceptance_diagnostic();
