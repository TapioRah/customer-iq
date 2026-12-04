# CustomerIQ

**Customer Experience & Intelligence Platform**

> Portfolio project · Local demonstration · Version 0.2

CustomerIQ brings customer accounts, feedback, survey responses and recurring-revenue metrics into a shared interface. The current increment demonstrates core customer experience workflows with fictional records and a browser-local data store.

![CustomerIQ overview](screenshots/dashboard.png)

## Run the demonstration

Download or clone the repository. Open `public/index.html` in a modern browser. No package installation, account, API key or external service is required. Keep all three files in `public/` together. Browser handling of storage on file URLs varies; if needed, serve the public directory locally, for example with `python -m http.server 8000 --directory public` from the repository root and open `http://localhost:8000`.

Use fictional information only. Settings → Reset demo data restores the initial sample records.

## Current capabilities

| Module | Local demonstration |
| --- | --- |
| Overview | Date-filtered feedback counts, NPS and CSAT; current MRR |
| Customers | Create, edit, archive, restore, search, filter and export accounts |
| Feedback | Record and edit feedback, categorise, track status, search and export |
| Surveys | Create NPS or CSAT surveys, manually record scores, close or reopen |
| Insights | Rule-based grouping of unresolved topics and suggested follow-up actions |
| Revenue | Current MRR, ARR run rate and account revenue distribution |
| Settings | Local sample workspace and reset controls |

## Technology and architecture

The current increment uses HTML, CSS and JavaScript with browser-local storage and no network dependencies. The proposed hosted architecture (React, TypeScript, PostgreSQL, Supabase and Cloudflare) remains a subsequent development phase, not an implemented integration.

## Documentation

- [Product vision and discovery](docs/product-vision.md)
- [Requirements and acceptance criteria](docs/requirements.md)
- [Proposed architecture and data model](docs/architecture.md)
- [Delivery roadmap and prioritised backlog](docs/roadmap.md)
- [Test and release plan](docs/test-plan.md)
- [Version 0.2 implementation and verification notes](docs/local-demo.md)
- [Mobile layout preview](screenshots/mobile.png)

## Status and limitations

This version is a local functional prototype, not a production SaaS service. Authentication, role enforcement, workspace isolation, hosted database, historical subscription events, churn and external survey collection remain pending. The insights module uses transparent category rules, not a language model. No real customer information should be entered. A hosted deployment has not yet been verified.
