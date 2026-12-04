-- CustomerIQ database foundation. Apply once to a new Supabase project.
-- Membership provisioning is restricted to the database administrator in this increment.
begin;

create table public.workspaces (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(btrim(name)) between 1 and 120),
  created_at timestamptz not null default now()
);
create table public.memberships (
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','analyst','viewer')),
  primary key (workspace_id, user_id)
);
create index memberships_user_idx on public.memberships(user_id, workspace_id);

create table public.customers (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 1 and 120),
  industry text not null check (char_length(btrim(industry)) between 1 and 120),
  status text not null default 'Active' check (status in ('Active','Archived')),
  mrr bigint not null default 0 check (mrr between 0 and 10000000000),
  created_at timestamptz not null default now(),
  unique (workspace_id, id)
);
create table public.feedback (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  customer_id uuid not null,
  category text not null check (category in ('Onboarding','Support','Usability','Performance','Pricing','Other')),
  body text not null check (char_length(btrim(body)) between 1 and 1000),
  status text not null default 'Open' check (status in ('Open','In progress','Closed')),
  feedback_date date not null default current_date,
  created_at timestamptz not null default now(),
  foreign key (workspace_id, customer_id) references public.customers(workspace_id,id)
);
create index feedback_workspace_date_idx on public.feedback(workspace_id, feedback_date);
create index feedback_customer_idx on public.feedback(workspace_id, customer_id);

create table public.surveys (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  title text not null check (char_length(btrim(title)) between 1 and 120),
  type text not null check (type in ('NPS','CSAT')),
  status text not null default 'Active' check (status in ('Active','Closed')),
  created_at timestamptz not null default now(),
  unique (workspace_id,id,type)
);
create table public.responses (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  survey_id uuid not null,
  survey_type text not null,
  score integer not null,
  response_date date not null default current_date,
  created_at timestamptz not null default now(),
  foreign key (workspace_id,survey_id,survey_type) references public.surveys(workspace_id,id,type),
  check ((survey_type = 'NPS' and score between 0 and 10) or (survey_type = 'CSAT' and score between 1 and 5))
);
create index responses_workspace_date_idx on public.responses(workspace_id,response_date);
create index responses_survey_idx on public.responses(workspace_id,survey_id,survey_type);

-- Prepare historical subscription records; current MRR continues to use customers.mrr.
create table public.subscriptions (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  customer_id uuid not null,
  created_at timestamptz not null default now(),
  unique (workspace_id,id),
  foreign key (workspace_id,customer_id) references public.customers(workspace_id,id)
);
create index subscriptions_customer_idx on public.subscriptions(workspace_id,customer_id);
create table public.subscription_events (
  id uuid primary key default gen_random_uuid(),
  workspace_id uuid not null references public.workspaces(id) on delete cascade,
  subscription_id uuid not null,
  effective_at timestamptz not null,
  monthly_amount_cents bigint not null check (monthly_amount_cents between 0 and 10000000000),
  status text not null check (status in ('Active','Cancelled')),
  created_at timestamptz not null default now(),
  check (status <> 'Cancelled' or monthly_amount_cents = 0),
  foreign key (workspace_id,subscription_id) references public.subscriptions(workspace_id,id),
  unique (workspace_id,subscription_id,effective_at)
);

-- Every tenant table is protected, including for direct API requests.
-- Clear any platform default grants, then grant only required operations.
do $$
declare t text;
begin
  foreach t in array array['workspaces','memberships','customers','feedback','surveys','responses','subscriptions','subscription_events'] loop
    execute format('alter table public.%I enable row level security',t);
    execute format('revoke all on table public.%I from public, anon, authenticated',t);
    execute format('grant select on table public.%I to authenticated',t);
  end loop;
end $$;

create policy membership_read_self on public.memberships for select to authenticated
  using (user_id = (select auth.uid()));
create policy workspace_read_member on public.workspaces for select to authenticated
  using (exists (select 1 from public.memberships m where m.workspace_id = workspaces.id and m.user_id = (select auth.uid())));

-- Tenant keys and record IDs cannot be updated through the API.
-- No DELETE grants: archive or close records instead.
grant insert on public.customers, public.feedback, public.surveys, public.responses, public.subscriptions, public.subscription_events to authenticated;
grant update (name,industry,status,mrr) on public.customers to authenticated;
grant update (customer_id,category,body,status,feedback_date) on public.feedback to authenticated;
grant update (title,status) on public.surveys to authenticated;

-- A user's own membership is visible to the policy subquery; membership cannot be changed through the API.
do $$
declare t text;
begin
  foreach t in array array['customers','feedback','surveys','responses','subscriptions','subscription_events'] loop
    execute format('create policy tenant_read on public.%I for select to authenticated using (exists (select 1 from public.memberships m where m.workspace_id = %I.workspace_id and m.user_id = (select auth.uid())))',t,t);
    execute format('create policy tenant_insert on public.%I for insert to authenticated with check (exists (select 1 from public.memberships m where m.workspace_id = %I.workspace_id and m.user_id = (select auth.uid()) and m.role in (''admin'',''analyst'')))',t,t);
  end loop;
  foreach t in array array['customers','feedback','surveys'] loop
    execute format('create policy tenant_update on public.%I for update to authenticated using (exists (select 1 from public.memberships m where m.workspace_id = %I.workspace_id and m.user_id = (select auth.uid()) and m.role in (''admin'',''analyst''))) with check (exists (select 1 from public.memberships m where m.workspace_id = %I.workspace_id and m.user_id = (select auth.uid()) and m.role in (''admin'',''analyst'')))',t,t,t);
  end loop;
end $$;

-- A response must belong to an active survey when inserted. Closed surveys remain readable.
create policy response_active_survey on public.responses as restrictive for insert to authenticated
  with check (exists (select 1 from public.surveys s where s.workspace_id = responses.workspace_id and s.id = responses.survey_id and s.type = responses.survey_type and s.status = 'Active'));
commit;
