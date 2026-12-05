-- Release verification. Run the entire script as database administrator.
-- Test fixtures and mutations are rolled back; no credentials are included.
BEGIN;
DO $$
DECLARE a uuid; b uuid; av uuid; aa uuid; ba uuid; t text; w uuid; c uuid; sn uuid;
BEGIN
  SELECT id INTO STRICT a FROM public.workspaces WHERE name='Northstar Demo';
  SELECT id INTO STRICT b FROM public.workspaces WHERE name='BluePeak Demo';
  SELECT user_id INTO STRICT av FROM public.memberships WHERE workspace_id=a AND role='viewer';
  SELECT user_id INTO STRICT aa FROM public.memberships WHERE workspace_id=a AND role='admin';
  SELECT user_id INTO STRICT ba FROM public.memberships WHERE workspace_id=b AND role='analyst';
  IF a=b OR av=aa OR av=ba OR aa=ba THEN RAISE EXCEPTION 'Test identities must be distinct'; END IF;
  PERFORM set_config('ciq.a',a::text,true); PERFORM set_config('ciq.b',b::text,true);
  PERFORM set_config('ciq.viewer',av::text,true); PERFORM set_config('ciq.admin',aa::text,true); PERFORM set_config('ciq.analyst',ba::text,true);
  FOREACH t IN ARRAY ARRAY['workspaces','memberships','customers','feedback','surveys','responses','subscriptions','subscription_events'] LOOP
    IF NOT EXISTS (SELECT 1 FROM pg_class c JOIN pg_namespace n ON n.oid=c.relnamespace WHERE n.nspname='public' AND c.relname=t AND c.relrowsecurity) THEN RAISE EXCEPTION 'RLS missing: %',t; END IF;
    IF has_table_privilege('anon',format('public.%I',t),'SELECT, INSERT, UPDATE, DELETE') OR has_any_column_privilege('anon',format('public.%I',t),'SELECT, INSERT, UPDATE') THEN RAISE EXCEPTION 'Anonymous access: %',t; END IF;
    IF has_table_privilege('authenticated',format('public.%I',t),'DELETE, TRUNCATE') THEN RAISE EXCEPTION 'Destructive grant: %',t; END IF;
  END LOOP;
  FOREACH t IN ARRAY ARRAY['workspaces','memberships','subscriptions','subscription_events'] LOOP
    IF has_table_privilege('authenticated',format('public.%I',t),'INSERT, UPDATE') OR has_any_column_privilege('authenticated',format('public.%I',t),'INSERT, UPDATE') THEN RAISE EXCEPTION 'Unexpected write grant: %',t; END IF;
  END LOOP;
  -- Positive fixtures in both tenants, including triggered subscription history.
  FOREACH w IN ARRAY ARRAY[a,b] LOOP
    INSERT INTO public.customers(workspace_id,name,industry,mrr) VALUES(w,'Temporary release check','Technology',10000) RETURNING id INTO c;
    INSERT INTO public.feedback(workspace_id,customer_id,category,body) VALUES(w,c,'Support','Temporary release check');
    INSERT INTO public.surveys(workspace_id,title,type) VALUES(w,'Temporary release check','NPS') RETURNING id INTO sn;
    INSERT INTO public.responses(workspace_id,survey_id,survey_type,score) VALUES(w,sn,'NPS',9);
    IF w=a THEN PERFORM set_config('ciq.ca',c::text,true); ELSE PERFORM set_config('ciq.cb',c::text,true); END IF;
    IF NOT EXISTS (SELECT 1 FROM public.subscriptions s JOIN public.subscription_events e ON e.workspace_id=s.workspace_id AND e.subscription_id=s.id WHERE s.customer_id=c AND s.workspace_id=w) THEN RAISE EXCEPTION 'Missing history fixture'; END IF;
  END LOOP;
END $$;
SET LOCAL ROLE anon;
DO $$ DECLARE t text; BEGIN
  FOREACH t IN ARRAY ARRAY['workspaces','memberships','customers','feedback','surveys','responses','subscriptions','subscription_events'] LOOP
    BEGIN EXECUTE format('SELECT 1 FROM public.%I LIMIT 1',t); RAISE EXCEPTION 'Anonymous query allowed: %',t;
    EXCEPTION WHEN insufficient_privilege THEN NULL; END;
  END LOOP;
END $$;
RESET ROLE;
SET LOCAL ROLE authenticated;
DO $$
DECLARE r text; u uuid; own uuid; other uuid; cid uuid; foreign_cid uuid; t text; n bigint; sn uuid; newc uuid;
BEGIN
  FOREACH r IN ARRAY ARRAY['viewer','admin','analyst'] LOOP
    u:=current_setting('ciq.'||r)::uuid;
    own:=current_setting(CASE WHEN r='analyst' THEN 'ciq.b' ELSE 'ciq.a' END)::uuid;
    other:=current_setting(CASE WHEN r='analyst' THEN 'ciq.a' ELSE 'ciq.b' END)::uuid;
    cid:=current_setting(CASE WHEN r='analyst' THEN 'ciq.cb' ELSE 'ciq.ca' END)::uuid;
    foreign_cid:=current_setting(CASE WHEN r='analyst' THEN 'ciq.ca' ELSE 'ciq.cb' END)::uuid;
    PERFORM set_config('request.jwt.claim.sub',u::text,true);
    PERFORM set_config('request.jwt.claims',json_build_object('sub',u,'role','authenticated')::text,true);
    IF auth.uid() IS DISTINCT FROM u THEN RAISE EXCEPTION 'Incorrect test identity'; END IF;
    IF NOT EXISTS (SELECT 1 FROM public.memberships WHERE user_id=u AND workspace_id=own AND role=r) OR EXISTS (SELECT 1 FROM public.memberships WHERE user_id<>u OR workspace_id<>own) THEN RAISE EXCEPTION 'Membership isolation: %',r; END IF;
    IF NOT EXISTS (SELECT 1 FROM public.workspaces WHERE id=own) OR EXISTS (SELECT 1 FROM public.workspaces WHERE id<>own) THEN RAISE EXCEPTION 'Workspace isolation: %',r; END IF;
    FOREACH t IN ARRAY ARRAY['customers','feedback','surveys','responses','subscriptions','subscription_events'] LOOP
      EXECUTE format('SELECT count(*) FROM public.%I WHERE workspace_id=$1',t) INTO n USING own;
      IF n=0 THEN RAISE EXCEPTION 'Missing positive read control: % %',r,t; END IF;
      EXECUTE format('SELECT count(*) FROM public.%I WHERE workspace_id<>$1',t) INTO n USING own;
      IF n<>0 THEN RAISE EXCEPTION 'Cross-tenant read: % %',r,t; END IF;
    END LOOP;
    UPDATE public.customers SET name='Temporary changed fixture' WHERE id=foreign_cid;
    GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'Cross-tenant update: %',r; END IF;
    BEGIN INSERT INTO public.customers(workspace_id,name,industry) VALUES(other,'Temporary cross-tenant check','Technology'); RAISE EXCEPTION 'Cross-tenant insert: %',r; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
    IF r='viewer' THEN
      UPDATE public.customers SET name='Temporary changed fixture' WHERE id=cid;
      GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'Viewer customer update'; END IF;
      UPDATE public.feedback SET status='Closed' WHERE workspace_id=own;
      GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'Viewer feedback update'; END IF;
      UPDATE public.surveys SET status='Closed' WHERE workspace_id=own;
      GET DIAGNOSTICS n=ROW_COUNT; IF n<>0 THEN RAISE EXCEPTION 'Viewer survey update'; END IF;
      BEGIN INSERT INTO public.customers(workspace_id,name,industry) VALUES(own,'Temporary viewer check','Technology'); RAISE EXCEPTION 'Viewer customer insert'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
      BEGIN INSERT INTO public.feedback(workspace_id,customer_id,category,body) VALUES(own,cid,'Support','Temporary viewer check'); RAISE EXCEPTION 'Viewer feedback insert'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
      BEGIN INSERT INTO public.surveys(workspace_id,title,type) VALUES(own,'Temporary viewer check','NPS'); RAISE EXCEPTION 'Viewer survey insert'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
      SELECT id INTO STRICT sn FROM public.surveys WHERE workspace_id=own AND title='Temporary release check';
      BEGIN INSERT INTO public.responses(workspace_id,survey_id,survey_type,score) VALUES(own,sn,'NPS',9); RAISE EXCEPTION 'Viewer response insert'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
    ELSE
      INSERT INTO public.customers(workspace_id,name,industry,mrr) VALUES(own,'Temporary writer check','Technology',20000) RETURNING id INTO newc;
      UPDATE public.customers SET mrr=25000 WHERE id=newc; GET DIAGNOSTICS n=ROW_COUNT; IF n<>1 THEN RAISE EXCEPTION 'Writer customer update: %',r; END IF;
      INSERT INTO public.feedback(workspace_id,customer_id,category,body) VALUES(own,newc,'Support','Temporary writer check');
      INSERT INTO public.surveys(workspace_id,title,type) VALUES(own,'Temporary writer check','NPS') RETURNING id INTO sn;
      INSERT INTO public.responses(workspace_id,survey_id,survey_type,score) VALUES(own,sn,'NPS',9);
      IF NOT EXISTS (SELECT 1 FROM public.subscriptions s JOIN public.subscription_events e ON e.workspace_id=s.workspace_id AND e.subscription_id=s.id WHERE s.customer_id=newc AND e.monthly_amount_cents=25000) THEN RAISE EXCEPTION 'Writer history trigger: %',r; END IF;
      UPDATE public.surveys SET status='Closed' WHERE id=sn;
      BEGIN INSERT INTO public.responses(workspace_id,survey_id,survey_type,score) VALUES(own,sn,'NPS',9); RAISE EXCEPTION 'Closed survey accepted response'; EXCEPTION WHEN insufficient_privilege THEN NULL; END;
    END IF;
  END LOOP;
  RAISE NOTICE 'PASS: all release security assertions completed';
END $$;
ROLLBACK;
SELECT 'PASS: release security checks completed' AS test_result;
