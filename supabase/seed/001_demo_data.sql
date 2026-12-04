-- CustomerIQ: fictional demonstration records for two existing workspaces.
-- Run as the database administrator. No real customer or user information.
-- Stable IDs make repeat execution non-destructive; existing records are retained.
BEGIN;

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.workspaces WHERE id = '9c19b9ca-6e05-4d81-8e90-0c1a8b97c201' AND name = 'Northstar Demo')
     OR NOT EXISTS (SELECT 1 FROM public.workspaces WHERE id = '8b24c620-7a41-4f82-9c31-5e4d7a93b202' AND name = 'BluePeak Demo') THEN
    RAISE EXCEPTION 'Expected demonstration workspaces are missing. No data has been added.';
  END IF;
END $$;

CREATE TEMP TABLE ciq_seed_accounts ON COMMIT DROP AS
SELECT v.*, md5('customeriq-demo-v1/customer/' || v.workspace_id::text || '/' || v.n)::uuid AS customer_id,
       md5('customeriq-demo-v1/subscription/' || v.workspace_id::text || '/' || v.n)::uuid AS subscription_id
FROM (VALUES
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 1, 'Asterline Systems', 'Technology', 'Active', 249000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 2, 'Fablewood Retail', 'Retail', 'Active', 89000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 3, 'Silverfern Logistics', 'Logistics', 'Active', 179000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 4, 'Cedarpoint Studio', 'Design', 'Active', 69000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 5, 'Velaform Industries', 'Manufacturing', 'Active', 320000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 6, 'Ambercrest Services', 'Professional services', 'Active', 119000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 7, 'Orchidwave Digital', 'Technology', 'Active', 189000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 8, 'Westpine Learning', 'Education', 'Active', 79000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 9, 'Juniperstone Health', 'Healthcare', 'Active', 229000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 10, 'Copperbay Commerce', 'Retail', 'Active', 129000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 11, 'Meadowgrid Energy', 'Energy', 'Active', 279000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 12, 'Lumenpath Consulting', 'Professional services', 'Active', 159000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 13, 'Frostvale Mobility', 'Logistics', 'Active', 99000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 14, 'Cloudmere Software', 'Technology', 'Active', 349000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 15, 'Oakbridge Works', 'Manufacturing', 'Active', 199000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 16, 'Brambleline Media', 'Media', 'Active', 59000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 17, 'Evercove Hospitality', 'Hospitality', 'Active', 109000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 18, 'Sablebrook Analytics', 'Technology', 'Active', 259000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 19, 'Pineglass Finance', 'Financial services', 'Active', 299000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 20, 'Coralfield Services', 'Professional services', 'Active', 139000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 21, 'Mapleforge Retail', 'Retail', 'Active', 69000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 22, 'Mistpeak Learning', 'Education', 'Archived', 49000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 23, 'Dawnridge Studio', 'Design', 'Archived', 59000::bigint),
  ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid, 24, 'Ironpetal Supply', 'Manufacturing', 'Archived', 99000::bigint),
  ('8b24c620-7a41-4f82-9c31-5e4d7a93b202'::uuid, 1, 'Bluehaven Dynamics', 'Technology', 'Active', 219000::bigint),
  ('8b24c620-7a41-4f82-9c31-5e4d7a93b202'::uuid, 2, 'Quartzleaf Consulting', 'Professional services', 'Active', 149000::bigint),
  ('8b24c620-7a41-4f82-9c31-5e4d7a93b202'::uuid, 3, 'Rivermoss Logistics', 'Logistics', 'Active', 129000::bigint),
  ('8b24c620-7a41-4f82-9c31-5e4d7a93b202'::uuid, 4, 'Seabright Retail', 'Retail', 'Active', 79000::bigint),
  ('8b24c620-7a41-4f82-9c31-5e4d7a93b202'::uuid, 5, 'Topazfield Manufacturing', 'Manufacturing', 'Active', 269000::bigint),
  ('8b24c620-7a41-4f82-9c31-5e4d7a93b202'::uuid, 6, 'Windgrove Digital', 'Technology', 'Active', 179000::bigint),
  ('8b24c620-7a41-4f82-9c31-5e4d7a93b202'::uuid, 7, 'Pearlway Services', 'Professional services', 'Active', 99000::bigint),
  ('8b24c620-7a41-4f82-9c31-5e4d7a93b202'::uuid, 8, 'Moonvale Media', 'Media', 'Archived', 59000::bigint)
) AS v(workspace_id,n,name,industry,status,base_cents);

INSERT INTO public.customers (id,workspace_id,name,industry,status,mrr,created_at)
SELECT customer_id,workspace_id,name,industry,status,
       CASE WHEN status='Archived' THEN 0 ELSE base_cents END,
       (current_date-100)::timestamptz
FROM ciq_seed_accounts
ON CONFLICT (id) DO NOTHING;

-- Feedback covers different categories, resolution states and reporting periods.
INSERT INTO public.feedback (id,workspace_id,customer_id,category,body,status,feedback_date,created_at)
SELECT md5('customeriq-demo-v1/feedback/' || a.customer_id::text || '/' || g.i)::uuid,
       a.workspace_id,a.customer_id,t.category,t.body,
       (ARRAY['Open','In progress','Closed','Closed'])[(a.n+g.i)%4+1],
       current_date-((a.n*7+g.i*11)%89),
       (current_date-((a.n*7+g.i*11)%89))::timestamptz
FROM ciq_seed_accounts a CROSS JOIN generate_series(1,3) AS g(i)
JOIN (VALUES
 (0,'Onboarding','A short setup checklist would help new administrators.'),
 (1,'Support','Please provide clearer updates while a support request is open.'),
 (2,'Usability','Filtering feedback by account makes weekly reviews easier.'),
 (3,'Performance','Larger reports sometimes take too long to open.'),
 (4,'Pricing','We would like a clearer comparison of subscription options.'),
 (5,'Other','A monthly summary would help our management meetings.'),
 (6,'Support','The support team resolved our latest issue quickly.'),
 (7,'Onboarding','More examples during the first week would be useful.'),
 (8,'Usability','The dashboard is clear, but saved filters would save time.'),
 (9,'Performance','Exporting a large dataset should show a progress indicator.'),
 (10,'Pricing','Annual billing options would help our budget planning.'),
 (11,'Usability','The recent interface changes have improved navigation.')
) AS t(k,category,body) ON t.k=(a.n+g.i*3)%12
ON CONFLICT (id) DO NOTHING;

CREATE TEMP TABLE ciq_seed_surveys ON COMMIT DROP AS
SELECT w.workspace_id,t.type,t.title,w.response_count,
       md5('customeriq-demo-v1/survey/' || w.workspace_id::text || '/' || t.type)::uuid AS survey_id
FROM (VALUES
 ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201'::uuid,72),
 ('8b24c620-7a41-4f82-9c31-5e4d7a93b202'::uuid,24)
) AS w(workspace_id,response_count)
CROSS JOIN (VALUES ('NPS','Customer loyalty pulse'),('CSAT','Service satisfaction pulse')) AS t(type,title);

INSERT INTO public.surveys (id,workspace_id,title,type,status,created_at)
SELECT survey_id,workspace_id,title,type,'Active',(current_date-100)::timestamptz
FROM ciq_seed_surveys
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.responses (id,workspace_id,survey_id,survey_type,score,response_date,created_at)
SELECT md5('customeriq-demo-v1/response/' || s.survey_id::text || '/' || g.i)::uuid,
       s.workspace_id,s.survey_id,s.type,
       CASE WHEN s.type='NPS' THEN (ARRAY[10,9,8,7,9,10,6,9,5,10,9,8,10,7,9,4])[((g.i*5)%16)+1]
            ELSE (ARRAY[5,4,5,3,5,4,2,5,4,5,4,3,5,5,4,1])[((g.i*7)%16)+1] END,
       current_date-((g.i*11)%89), (current_date-((g.i*11)%89))::timestamptz
FROM ciq_seed_surveys s CROSS JOIN LATERAL generate_series(1,s.response_count) AS g(i)
ON CONFLICT (id) DO NOTHING;

-- Historical subscription events for later revenue analysis.
-- Amounts are integer euro cents, matching the current application.
INSERT INTO public.subscriptions (id,workspace_id,customer_id,created_at)
SELECT subscription_id,workspace_id,customer_id,(current_date-100)::timestamptz
FROM ciq_seed_accounts
ON CONFLICT (id) DO NOTHING;

INSERT INTO public.subscription_events (id,workspace_id,subscription_id,effective_at,monthly_amount_cents,status,created_at)
SELECT md5('customeriq-demo-v1/event/' || a.subscription_id::text || '/' || g.i)::uuid,
       a.workspace_id,a.subscription_id,
       (current_date-(ARRAY[85,55,15])[g.i])::timestamptz,
       CASE WHEN g.i=3 AND a.status='Archived' THEN 0
            WHEN g.i=1 THEN a.base_cents*8/10
            WHEN g.i=2 THEN a.base_cents*9/10 ELSE a.base_cents END,
       CASE WHEN g.i=3 AND a.status='Archived' THEN 'Cancelled' ELSE 'Active' END,
       (current_date-(ARRAY[85,55,15])[g.i])::timestamptz
FROM ciq_seed_accounts a CROSS JOIN generate_series(1,3) AS g(i)
ON CONFLICT (id) DO NOTHING;

COMMIT;

-- Totals include existing manually created records.
SELECT w.name AS workspace,
  (SELECT count(*) FROM public.customers c WHERE c.workspace_id=w.id) AS customers,
  (SELECT count(*) FROM public.feedback f WHERE f.workspace_id=w.id) AS feedback,
  (SELECT count(*) FROM public.surveys s WHERE s.workspace_id=w.id) AS surveys,
  (SELECT count(*) FROM public.responses r WHERE r.workspace_id=w.id) AS responses,
  (SELECT count(*) FROM public.subscriptions s WHERE s.workspace_id=w.id) AS subscriptions,
  (SELECT count(*) FROM public.subscription_events e WHERE e.workspace_id=w.id) AS subscription_events,
  (SELECT coalesce(sum(c.mrr),0)/100.0 FROM public.customers c WHERE c.workspace_id=w.id AND c.status='Active') AS current_mrr_eur
FROM public.workspaces w
WHERE w.id IN ('9c19b9ca-6e05-4d81-8e90-0c1a8b97c201','8b24c620-7a41-4f82-9c31-5e4d7a93b202')
ORDER BY w.name;
