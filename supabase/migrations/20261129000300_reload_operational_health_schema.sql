-- Ensure PostgREST exposes the newly added zero-argument health function.
notify pgrst, 'reload schema';
