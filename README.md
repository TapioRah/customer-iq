# CustomerIQ

**Customer Experience & Intelligence Platform**

> Portfolio project · Cloud integration increment · Version 0.3B

CustomerIQ brings customer accounts, feedback, survey responses and recurring-revenue metrics into a shared interface. The application offers a self-contained local demonstration and an authenticated cloud workspace.

![CustomerIQ overview](screenshots/dashboard.png)

## Run the demonstration

Download or clone the repository. Open `public/index.html` for the local demo. The local demo uses fictional records and browser storage, without an account or external service. Settings → Reset demo data resets only the local data.

For cloud testing, serve the public directory from the repository root with `python -m http.server 8000 --directory public` (Python 3 required) and open `http://localhost:8000`. Select **Cloud workspace** and sign in with a test account assigned to a workspace by the database administrator. The cloud workspace starts empty unless records have already been added. Do not enter real customer information.

## Current capabilities

| Module | Local and cloud interface |
| --- | --- |
| Overview | Date-filtered feedback counts, NPS and CSAT; current MRR |
| Customers | Create, edit, archive, restore, search, filter and export accounts |
| Feedback | Record and edit feedback, categorise, track status, search and export |
| Surveys | Create NPS or CSAT surveys, manually record scores, close or reopen |
| Insights | Rule-based grouping of unresolved topics and suggested follow-up actions |
| Revenue | Current MRR, ARR run rate and account revenue distribution |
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
- [Mobile layout preview](screenshots/mobile.png)

## Status and limitations

Cloud integration has been implemented and exercised against mocked API responses in Chromium. Live authentication, persistence, role enforcement and tenant isolation require verification against the configured database. The database administrator creates accounts and memberships; self-service registration is not implemented. Historical revenue, churn, external survey collection and production hosting remain pending. The insights module uses transparent category rules. This is a demonstration, not a production-ready service. Do not use real customer data.
