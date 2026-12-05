# Tapio SaaS

**Customer Experience & Revenue Intelligence Platform**

> Portfolio project · Customer analytics, recurring revenue and evidence-based priorities · Version 1.0 release candidate

Tapio SaaS brings customer accounts, feedback, survey responses and recurring-revenue metrics into a shared interface. The application offers a self-contained local demonstration and an authenticated cloud workspace.

![Tapio SaaS overview — public demonstration](screenshots/dashboard.png)

[Analytics preview](screenshots/analytics.png) · [Mobile preview](screenshots/mobile.png) · [Sign-in screen](screenshots/sign-in.png)

The current interface screenshots were captured from the release source in Chromium using fictional local sample data and an isolated browser storage test substitute. The sign-in fields are empty. These previews are not evidence of live cloud authentication or a production security audit.

## Live demonstration

[![Live demo](https://img.shields.io/badge/LIVE_DEMO-2456A6?style=for-the-badge)](https://customer-iq.rahkonentapio.workers.dev/)

The public demonstration requires no account and uses fictional browser-local data. Select **Sign in** to open the separate cloud workspace, which requires an assigned account.

Earlier development documentation may retain the former project name, CustomerIQ. Repository and deployment identifiers remain unchanged. Northstar Demo is a fictional sample workspace, not the product name.

## Run the demonstration

Download or clone the repository. Open `public/index.html` for the local demo. The local demo uses fictional records and browser storage, without an account or external service. Settings → Reset demo data resets only the local data.

For cloud testing, open `public/cloud.html` directly if the browser permits local file access to the API. Alternatively, serve the public directory from the repository root with `python -m http.server 8000 --bind 127.0.0.1 --directory public` (Python 3 required) and open `http://localhost:8000`. Select **Sign in** and sign in with a test account assigned to a workspace by the database administrator. The cloud workspace starts empty unless records have already been added. Do not enter real customer information.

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
- [Interface previews](docs/interface-previews.md)

- [Release and security verification](docs/release-verification.md)

## Status and limitations

Local and cloud application flows have been implemented. Live sign-in and customer creation were confirmed during project setup; selected customer-table row-level security tests were reported as passed. The analytics increment was tested against mocked API responses in Chromium. Live analytics and revenue views were observed in the cloud workspace during project testing. Full API-level authorisation checks and hosted application flows beyond the reported sign-in still require verification. Historical revenue covers recorded subscription events only. Migration 002 adds automatic event creation for cloud customer changes and a dated reconciliation baseline; it does not reconstruct past revenue. During project testing, the migration reported 36/36 accounts with history and zero mismatches; the selected transactional subscription tests passed. Release-wide SQL and direct API read checks are supplied for verification, but results are not yet confirmed. The static application has been deployed to Cloudflare Workers; hosted cloud sign-in was reported as working before the branding update; the updated interface still requires a browser check. Local mode has no subscription history. Membership is provisioned by the administrator; self-service registration is not implemented. Insights use transparent scoring rules. Reconciliation identifies missing or mismatched subscription history without rewriting it. This is a demonstration, not a production-ready service. Do not use real customer data.
