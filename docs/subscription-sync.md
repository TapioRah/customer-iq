# Subscription synchronisation — v0.8

## Design

The customer register is the current recurring-revenue source of truth. This increment supports one subscription per customer. A PostgreSQL trigger appends an event on creation, price change, archive or restore when the recorded amount or status changes. Amounts are euro cents. Archived accounts contribute zero. Ordinary name changes and unchanged amounts do not add events. The trigger runs within the customer transaction. Direct history inserts are revoked for browser roles; customer write policies remain in force. The trigger is in a restricted schema, uses a fixed search path and does not expose a callable application endpoint. Workspace keys are inherited from the customer record.

## Deployment

1. Apply `supabase/migrations/001_initial_schema.sql` and the demonstration seed only on a fresh demo database. On an existing seeded database, skip these steps.
2. Apply `supabase/migrations/002_subscription_sync.sql` as database administrator. Review the final workspace counts; mismatched_accounts should be zero. Do not rerun the old seed after migration 002. The migration rejects existing multiple subscriptions or future events rather than merging them.
3. Run `supabase/tests/verify_subscription_sync.sql` as administrator with an analyst membership already provisioned. The test rolls back temporary records. Check the entire query for errors.
4. Open v0.8 cloud mode, change a fictional account's amount, check revenue reconciliation, archive and restore it. Check viewer restrictions separately.

## Interpretation and limitations

The migration appends a current baseline only for missing or different records. It preserves all existing events. Reconciliation is marked with source=reconciliation, not backdated. Periods containing corrections can distort NRR, GRR, churn and new/expansion figures; treat those movements as demo data adjustments, not observed commercial performance. The browser flags periods containing these events. Local mode has no historical subscriptions. Reports use UTC end-of-day snapshots; rapid successive updates receive distinct millisecond timestamps. No billing, invoicing or payment integration is included. This is a demonstration, not production-ready financial reporting.

## Verification status

JavaScript syntax and package checks are performed for this increment. The SQL integration test is supplied for live execution; the migration and trigger have not been executed against a live PostgreSQL instance by the package author. Confirm in Supabase before publication. Earlier selected customer RLS checks are not a complete security audit.
