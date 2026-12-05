-- CustomerIQ v0.8: one recurring subscription per customer.
-- Apply after the initial schema and demonstration seed. No historical events are rewritten.
BEGIN;
LOCK TABLE public.customers, public.subscriptions, public.subscription_events IN SHARE ROW EXCLUSIVE MODE;

-- Refuse ambiguous existing data rather than silently merging subscriptions.
DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM public.subscriptions GROUP BY workspace_id, customer_id HAVING count(*) > 1) THEN
    RAISE EXCEPTION 'Multiple subscriptions per customer exist. Review before migration.';
  END IF;
  IF EXISTS (SELECT 1 FROM public.subscription_events WHERE effective_at > clock_timestamp()) THEN
    RAISE EXCEPTION 'Future subscription events exist. Review before migration.';
  END IF;
END $$;
CREATE UNIQUE INDEX IF NOT EXISTS ciq_one_subscription_per_customer
  ON public.subscriptions(workspace_id, customer_id);
ALTER TABLE public.subscription_events ADD COLUMN IF NOT EXISTS source text NOT NULL DEFAULT 'legacy'
  CHECK (source IN ('legacy','reconciliation','customer_change'));

-- The browser cannot write subscription history directly. Customer RLS remains the write boundary.
REVOKE INSERT ON public.subscriptions, public.subscription_events FROM PUBLIC, anon, authenticated;
CREATE SCHEMA IF NOT EXISTS ciq_internal;
REVOKE ALL ON SCHEMA ciq_internal FROM PUBLIC, anon, authenticated;

-- This privileged function is only a trigger, with no user-controlled SQL or search path.
CREATE OR REPLACE FUNCTION ciq_internal.sync_customer_subscription()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE
  sid uuid;
  last_event public.subscription_events%ROWTYPE;
  amount bigint;
  event_status text;
  event_source text := 'customer_change';
  event_time timestamptz;
BEGIN
  amount := CASE WHEN NEW.status = 'Active' THEN NEW.mrr ELSE 0 END;
  event_status := CASE WHEN NEW.status = 'Active' THEN 'Active' ELSE 'Cancelled' END;
  IF TG_OP = 'UPDATE' THEN
    IF OLD.status = NEW.status AND OLD.mrr = NEW.mrr THEN
      event_source := 'reconciliation';
    END IF;
  END IF;
  INSERT INTO public.subscriptions(workspace_id, customer_id)
    VALUES (NEW.workspace_id, NEW.id)
    ON CONFLICT (workspace_id, customer_id) DO NOTHING;
  SELECT id INTO STRICT sid FROM public.subscriptions
    WHERE workspace_id = NEW.workspace_id AND customer_id = NEW.id;
  SELECT * INTO last_event FROM public.subscription_events
    WHERE workspace_id = NEW.workspace_id AND subscription_id = sid
    ORDER BY effective_at DESC LIMIT 1;
  IF FOUND AND last_event.monthly_amount_cents = amount AND last_event.status = event_status THEN
    RETURN NEW;
  END IF;
  -- Millisecond ordering is consistent with the browser's timestamp precision.
  event_time := date_trunc('milliseconds', clock_timestamp());
  IF last_event.effective_at IS NOT NULL AND event_time <= last_event.effective_at THEN
    event_time := date_trunc('milliseconds', last_event.effective_at) + interval '1 millisecond';
  END IF;
  INSERT INTO public.subscription_events(workspace_id, subscription_id, effective_at, monthly_amount_cents, status, source)
    VALUES (NEW.workspace_id, sid, event_time, amount, event_status, event_source);
  RETURN NEW;
END $$;
REVOKE ALL ON FUNCTION ciq_internal.sync_customer_subscription() FROM PUBLIC, anon, authenticated;
DROP TRIGGER IF EXISTS ciq_sync_customer_subscription ON public.customers;
CREATE TRIGGER ciq_sync_customer_subscription
  AFTER INSERT OR UPDATE OF mrr, status ON public.customers
  FOR EACH ROW EXECUTE FUNCTION ciq_internal.sync_customer_subscription();

-- Establish current baseline for existing accounts. Matched records receive no new event.
-- Reconciliation is dated now; it is not evidence of acquisition or expansion.
UPDATE public.customers SET mrr = mrr;
COMMIT;

-- Verify latest recorded values, without modifying data.
SELECT w.name AS workspace,
  count(c.id) AS customers,
  count(e.id) AS accounts_with_history,
  count(c.id) FILTER (WHERE e.id IS NULL OR e.monthly_amount_cents IS DISTINCT FROM
    CASE WHEN c.status='Active' THEN c.mrr ELSE 0 END OR e.status IS DISTINCT FROM
    CASE WHEN c.status='Active' THEN 'Active' ELSE 'Cancelled' END) AS mismatched_accounts
FROM public.workspaces w
LEFT JOIN public.customers c ON c.workspace_id=w.id
LEFT JOIN public.subscriptions s ON s.workspace_id=c.workspace_id AND s.customer_id=c.id
LEFT JOIN LATERAL (SELECT ev.id, ev.monthly_amount_cents, ev.status FROM public.subscription_events ev
  WHERE ev.workspace_id=s.workspace_id AND ev.subscription_id=s.id ORDER BY effective_at DESC LIMIT 1) e ON true
GROUP BY w.id,w.name ORDER BY w.name;
