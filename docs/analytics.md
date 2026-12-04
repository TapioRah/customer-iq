# Customer analytics and revenue — v0.6

## Data sources

The existing PostgreSQL schema is unchanged. The authenticated client loads customers, feedback, surveys, responses, subscriptions and subscription_events for its selected workspace. Existing role policies govern each request. The browser-local demo remains independent and contains no historical subscription records.

## Customer experience

Reporting windows contain the selected number of UTC calendar days, including today. The comparison window is the immediately preceding equally long period. NPS = 100 × (promoters − detractors) / valid NPS responses. Promoters score 9–10; passives 7–8; detractors 0–6. CSAT = 100 × scores 4 or 5 / valid CSAT responses. Empty samples show an em dash rather than zero. Feedback closed share measures the current status of items received during the window, not time-to-resolution. Activity buckets partition the selected reporting window without overlaps.

## Recurring revenue

Current MRR is the sum of current active customer amounts; ARR is current MRR × 12. Neither is recognised revenue. Values are stored in euro cents. Historical snapshots use the last effective subscription event by UTC end of day. Active events contribute their monthly amount; cancelled events contribute zero. Multiple subscriptions are aggregated at customer level before cohort calculation.

The opening snapshot is the day before the selected reporting window; the closing snapshot is today. Opening paying customers form the retention cohort. Expansion and contraction are positive magnitudes of changes in retained customer MRR. Lost MRR is opening revenue from customers with zero closing MRR. New/reactivated MRR is closing MRR for customers with zero opening MRR. Opening + new/reactivated + expansion − contraction − lost = closing MRR.

- NRR = (opening + expansion − contraction − lost) / opening × 100.
- GRR = (opening − contraction − lost) / opening × 100.
- Customer churn = lost paying customers / opening paying customers × 100.

Retention and churn are unavailable when the opening denominator is zero. Snapshot-based calculations do not capture offsetting changes between endpoints. Historical coverage counts customers with recorded events through the closing date. Missing opening history is treated as absence from the opening cohort, not proof of actual acquisition. New/reactivated movements are not distinguished further. Historical and current MRR may differ because editing a customer does not automatically create subscription history in this increment. For this reason they are displayed separately.

## Verification

JavaScript syntax checks and Chromium tests with mocked API responses passed: local analytics and period selection, cloud history retrieval and display, retention calculations, empty opening cohort, customer creation, and clearing history on sign-out. The mock fixture had EUR 200 opening MRR, EUR 20 expansion, EUR 100 lost MRR, EUR 50 new MRR and EUR 170 closing MRR; NRR 60%, GRR 50%, customer churn 50%. No browser errors were observed during these tests. These tests do not establish live API connectivity, full security enforcement or actual workspace data completeness.

For live testing, sign in to the assigned demo workspace, open Analytics, change reporting periods, then open Revenue and verify the opening/closing movement reconciliation. Check both workspaces independently. Verify viewer access remains read-only. Sign out after testing. If history is missing, verify the seed script was executed in the database, not merely uploaded to version control.
