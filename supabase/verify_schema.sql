-- Read-only catalogue checks. Run after the migration in the SQL Editor.
-- Expect 8 rows, all rls_enabled = true, anon_can_read = false,
-- authenticated_can_read = true. Membership and workspace inserts must be false.
select c.relname as table_name, c.relrowsecurity as rls_enabled,
       has_table_privilege('anon', c.oid, 'SELECT') as anon_can_read,
       has_table_privilege('authenticated', c.oid, 'SELECT') as authenticated_can_read,
       has_table_privilege('authenticated', c.oid, 'INSERT') as authenticated_can_insert,
       has_table_privilege('authenticated', c.oid, 'DELETE') as authenticated_can_delete
from pg_class c join pg_namespace n on n.oid=c.relnamespace
where n.nspname='public' and c.relname in ('workspaces','memberships','customers','feedback','surveys','responses','subscriptions','subscription_events')
order by c.relname;
-- This is not a substitute for behavioural tests with separate authenticated identities.
