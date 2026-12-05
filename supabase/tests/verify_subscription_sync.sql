-- Transactional integration test. Requires an existing analyst membership.
-- Run the whole script in SQL Editor as the database administrator.
BEGIN;
DO $$
DECLARE member record;
BEGIN
  SELECT user_id,workspace_id INTO member FROM public.memberships WHERE role='analyst' ORDER BY workspace_id,user_id LIMIT 1;
  IF NOT FOUND THEN RAISE EXCEPTION 'An analyst test membership is required'; END IF;
  PERFORM set_config('request.jwt.claim.sub',member.user_id::text,true);
  PERFORM set_config('ciq.test_workspace',member.workspace_id::text,true);
END $$;
SET LOCAL ROLE authenticated;
DO $$
DECLARE
  wid uuid := current_setting('ciq.test_workspace')::uuid;
  cid uuid := gen_random_uuid();
  sid uuid;
  amount bigint;
  state text;
  n integer;
BEGIN
  IF auth.uid() IS NULL OR NOT EXISTS (SELECT 1 FROM public.memberships WHERE workspace_id=wid AND user_id=auth.uid() AND role='analyst') THEN
    RAISE EXCEPTION 'Test identity is invalid';
  END IF;
  INSERT INTO public.customers(id,workspace_id,name,industry,mrr) VALUES(cid,wid,'Temporary sync test','Technology',123400);
  SELECT id INTO STRICT sid FROM public.subscriptions WHERE workspace_id=wid AND customer_id=cid;
  SELECT monthly_amount_cents,status INTO STRICT amount,state FROM public.subscription_events WHERE workspace_id=wid AND subscription_id=sid ORDER BY effective_at DESC LIMIT 1;
  IF amount<>123400 OR state<>'Active' THEN RAISE EXCEPTION 'Initial event incorrect'; END IF;
  UPDATE public.customers SET mrr=150000 WHERE id=cid AND workspace_id=wid;
  SELECT monthly_amount_cents,status INTO STRICT amount,state FROM public.subscription_events WHERE workspace_id=wid AND subscription_id=sid ORDER BY effective_at DESC LIMIT 1;
  IF amount<>150000 OR state<>'Active' THEN RAISE EXCEPTION 'Price change event incorrect'; END IF;
  UPDATE public.customers SET status='Archived' WHERE id=cid AND workspace_id=wid;
  SELECT monthly_amount_cents,status INTO STRICT amount,state FROM public.subscription_events WHERE workspace_id=wid AND subscription_id=sid ORDER BY effective_at DESC LIMIT 1;
  IF amount<>0 OR state<>'Cancelled' THEN RAISE EXCEPTION 'Archive event incorrect'; END IF;
  UPDATE public.customers SET status='Active' WHERE id=cid AND workspace_id=wid;
  SELECT monthly_amount_cents,status INTO STRICT amount,state FROM public.subscription_events WHERE workspace_id=wid AND subscription_id=sid ORDER BY effective_at DESC LIMIT 1;
  IF amount<>150000 OR state<>'Active' THEN RAISE EXCEPTION 'Restore event incorrect'; END IF;
  UPDATE public.customers SET name='Renamed test',mrr=mrr WHERE id=cid AND workspace_id=wid;
  SELECT count(*) INTO n FROM public.subscription_events WHERE workspace_id=wid AND subscription_id=sid;
  IF n<>4 THEN RAISE EXCEPTION 'Expected 4 events, got %',n; END IF;
  IF has_table_privilege('authenticated','public.subscriptions','INSERT') OR has_table_privilege('authenticated','public.subscription_events','INSERT') THEN
    RAISE EXCEPTION 'Direct history insert privilege remains';
  END IF;
  BEGIN
    INSERT INTO public.subscription_events(workspace_id,subscription_id,effective_at,monthly_amount_cents,status)
      VALUES(wid,sid,clock_timestamp()+interval '1 day',1,'Active');
    RAISE EXCEPTION 'Direct history insert was allowed';
  EXCEPTION WHEN insufficient_privilege THEN NULL;
  END;
END $$;
ROLLBACK;
SELECT 'PASS: selected subscription synchronisation tests completed' AS test_result;
