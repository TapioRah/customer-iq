# Demonstration dataset

## Purpose

The dataset supports realistic customer experience and recurring-revenue demonstrations using fictional account names and synthetic records. No real customer or personal data is required. The account names are illustrative and are not intended to identify real organisations.

## Setup

After applying the initial schema and creating the Northstar Demo and BluePeak Demo workspaces, run `supabase/seed/001_demo_data.sql` in the SQL Editor as the database administrator. The script checks the expected workspace IDs and names, inserts records in a transaction, and returns total counts by workspace. It does not create authentication users, change memberships or grant permissions.

The script uses stable record identifiers and ignores existing IDs on repeat execution. Existing manually created records are not deleted or overwritten. Dates are relative to the first successful insertion; rerunning does not refresh existing records or restore changes. The seed is for a dedicated demonstration database, not production.

## Intended additions

| Record type | Northstar Demo | BluePeak Demo | Total |
| --- | ---: | ---: | ---: |
| Customer accounts | 24 | 8 | 32 |
| Feedback entries | 72 | 24 | 96 |
| Surveys | 2 | 2 | 4 |
| Survey responses | 144 | 48 | 192 |
| Subscriptions | 24 | 8 | 32 |
| Subscription events | 72 | 24 | 96 |

The dataset includes active and archived accounts, open and resolved feedback, NPS and CSAT scores, and subscription increases and cancellations. Feedback and responses cover the preceding 89 calendar days. Subscription event dates are 85, 55 and 15 days before insertion. Amounts are stored in euro cents.

## Verification

Compare the final query totals with the intended additions, accounting for records already present. Sign in as an authorised user in each workspace and verify that the expected accounts, feedback and survey responses appear. Confirm that a viewer cannot edit records and that neither workspace exposes the other workspace's records. The subscription history is prepared for a later analytics increment; the current interface calculates MRR from active customer records rather than historical events. Manual changes to current subscription amounts are not yet synchronised to event history.

## Test status

The seed was reviewed against the initial database schema and the existing application field mappings. Execution in the configured Supabase project and visual verification remain pending. A successful customer-table policy test is not a full security audit; broader table and API tests remain necessary before public release.
