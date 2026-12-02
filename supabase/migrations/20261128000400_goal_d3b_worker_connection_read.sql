-- Goal D3B worker privilege closure.
-- The scheduled and manual sync worker reads active connection cursors directly.

grant select on table public.product_connections to service_role;
