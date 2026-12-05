# CustomerIQ

**Customer Experience & Intelligence Platform**

> Portfolio project · Customer analytics, recurring revenue and evidence-based priorities · Version 0.8

CustomerIQ brings customer accounts, feedback, survey responses and recurring-revenue metrics into a shared interface. The application offers a self-contained local demonstration and an authenticated cloud workspace.

![CustomerIQ overview](screenshots/dashboard.png)

## Run the demonstration

Download or clone the repository. Open `public/index.html` for the local demo. The local demo uses fictional records and browser storage, without an account or external service. Settings → Reset demo data resets only the local data.

For cloud testing, open `public/cloud.html` directly if the browser permits local file access to the API. Alternatively, serve the public directory from the repository root with `python -m http.server 8000 --directory public` (Python 3 required) and open `http://localhost:8000`. Select **Cloud workspace** and sign in with a test account assigned to a workspace by the database administrator. The cloud workspace starts empty unless records have already been added. Do not enter real customer information.

## Current capabilities

| Module | Local and cloud interface |
| --- | --- |
| Overview | Date-filtered feedback counts, NPS and CSAT; current MRR |
| Analytics | NPS and CSAT distributions, prior-period comparison, feedback activity and unresolved topics |
| Customers | Create, edit, archive, restore, search, filter and export accounts |
| Feedback | Record and edit feedback, categorise, track status, search and export |
| Surveys | Create NPS or CSAT surveys, manually record scores, close or reopen |
| Insights | Transparent priority scoring, supporting feedback and account follow-up |
| Revenue | Current MRR, ARR, account revenue distribution and recorded history: NRR, GRR, churn, MRR movements and account-level reconciliation |
| Settings | Local sample reset or authenticated workspace selection |

## Technology and architecture

HTML, CSS and JavaScript provide the interface. Local mode uses browser storage. Cloud mode uses Supabase Auth and the PostgreSQL Data API with a publishable key and a signed-in user's access token. Row Level Security policies and explicit database grants provide the intended access-control boundary. Admin and analyst roles are designed to write records; viewers have read-only access. Workspace membership is provisioned by the administrator. Sessions are held in memory; refreshing the entire page requires signing in again.

## Documentation

- [Product vision and discovery](docs/product-vision.md)
- [Requirements and acceptance criteria](docs/requirements.md)
- [Proposed architecture and data model](docs/architecture.md)
- [Delivery roadmap and prioritised backlog](docs/roadmap.md)
- [Test and release plan](docs/test-plan.md)
- [Local demonstration](docs/local-demo.md)
- [Database foundation](docs/database-foundation.md)
- [Cloud integration and verification](docs/cloud-integration.md)
- [Demonstration dataset](docs/demo-data.md)
- [Analytics and revenue definitions](docs/analytics.md)
- [Insight rules and reconciliation](docs/insights.md)
- [Subscription synchronisation](docs/subscription-sync.md)
- [Mobile layout preview](screenshots/mobile.png)

## Status and limitations

Local and cloud application flows have been implemented. Live sign-in and customer creation were confirmed during project setup; selected customer-table row-level security tests were reported as passed. The analytics increment was tested against mocked API responses in Chromium. Live analytics and revenue views were observed in the cloud workspace during project testing. Full API-level authorisation checks and hosted deployment still require verification. Historical revenue covers recorded subscription events only. Migration 002 adds automatic event creation for cloud customer changes and a dated reconciliation baseline; it does not reconstruct past revenue. Apply and verify the migration before using v0.8. Local mode has no subscription history. Membership is provisioned by the administrator; self-service registration is not implemented. Insights use transparent scoring rules. Reconciliation identifies missing or mismatched subscription history without rewriting it. This is a demonstration, not a production-ready service. Do not use real customer data.
