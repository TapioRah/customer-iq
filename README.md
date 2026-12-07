# Tapio SaaS · Customer IQ

**AI-powered customer experience & revenue intelligence**  
Portfolio release candidate **v2.0** · Designed by Tapio Rahkonen

Customer IQ connects customer feedback, survey responses, account health and recurring revenue to product decisions. Its public demo adds a generative AI workflow that turns fictional feedback into evidence-linked insights and human-reviewed actions. This is a working portfolio prototype, not a commercial production service.

[Open the tested AI preview](https://customer-iq-ai-preview.rahkonentapio.workers.dev/) · [Canonical Customer IQ site](https://customer-iq.rahkonentapio.workers.dev/) (v2.0 cutover subject to the release gate)

![Midnight dashboard, v1.3 local demonstration](docs/screenshots/08-dashboard-v13.png)

## Try the product

1. Open the public preview; no account is necessary. Explore Overview, Analytics, Customers, Feedback, Surveys, Insights and Revenue.
2. Open **AI Intelligence → Analyze**, select **Use sample text**, confirm that all input is fictional and click **Analyze with AI**.
3. Read the summary, classifications and supporting feedback. Open **Ask AI** and ask what the roadmap should prioritize.
4. Open **Action plan**, generate proposals, review evidence, edit priority or owner, approve or reject individual tasks.
5. Open **Backlog** to edit approved items and change status. Refresh to see browser-local persistence.

Please use synthetic data only. AI results may be wrong. The separate cloud workspace requires an assigned test account; no public credentials or self-service signup are provided. Cloud records are deliberately not sent to AI.

![AI Intelligence, v1.3.1 local interface test with simulated response](docs/screenshots/09-ai-analyze-v131.png)

![Action plan, v1.3.1 local interface test with simulated response](docs/screenshots/10-ai-action-plan-v131.png)

## Product capabilities

| Area | Capability |
|---|---|
| Overview | KPI cards, reporting periods, feedback activity, NPS distribution, MRR by account and local AI backlog snapshot |
| Analytics | NPS/CSAT, response counts, comparison and feedback topics |
| CRM & feedback | Create/edit/archive accounts, feedback categorization and status, search and CSV export |
| Surveys | NPS/CSAT survey management and manual response recording |
| Insights | Deterministic evidence-based priority scoring, separate from generative AI |
| Revenue | MRR/ARR; cloud mode also supports recorded subscription history, NRR, GRR and churn |
| AI Intelligence | Feedback classification, summaries, evidence-linked questions, a two-stage task proposal workflow, human approval and editable backlog |
| Cloud workspace | Supabase Auth, assigned workspace and role-aware controls; access isolation depends on database grants and RLS |

## Product management portfolio

The product is an independent, AI-assisted development project; the following artifacts document the product decisions and proposed validation plan, not claims of commercial SaaS experience or customer research.

| Artifact | Description |
|---|---|
| [Product vision](docs/product-owner/PRODUCT-VISION.md) | Problem, target users and outcomes |
| [Product strategy](docs/product-owner/PRODUCT-STRATEGY.md) | Value proposition, scope and trade-offs |
| [Roadmap](docs/product-owner/ROADMAP.md) | Delivered increments and next opportunities |
| [Product backlog](docs/product-owner/PRODUCT-BACKLOG.md) | Prioritized release and future work |
| [User stories & acceptance criteria](docs/product-owner/USER-STORIES.md) | Testable behavior |
| [Prioritization](docs/product-owner/PRIORITIZATION.md) | Illustrative WSJF and MoSCoW decisions |
| [Product KPIs](docs/product-owner/PRODUCT-KPIS.md) | Metric definitions and validation goals |
| [AI evaluation](docs/product-owner/AI-EVALUATION.md) | Live evidence, proposed benchmark, known failures |
| [Product evolution](docs/product-owner/PRODUCT-EVOLUTION.md) | Historical screenshots and iteration rationale |
| [UX design](docs/product-owner/UX-DESIGN.md) | Usability decisions and design constraints |
| [Architecture](docs/product-owner/ARCHITECTURE.md) | Data boundaries and deployment |
| [Security](SECURITY.md) | Responsible AI, authorization and release constraints |
| [Test report](docs/product-owner/TEST-REPORT.md) | Automated results, observed manual evidence and outstanding release gates |
| [Changelog](CHANGELOG.md) | Version history |

## Engineering & deployment

HTML/CSS/JavaScript · SVG data visualizations · Supabase Auth/PostgreSQL/Data API · Cloudflare Workers and Workers AI · GitHub.

- `public/`: client interface. Only these files are served as static assets.
- `src/worker.mjs`: same-origin `/api/ai`, structured model responses and server-side validation.
- `tests/worker.test.mjs`: automated tests with simulated AI bindings.
- `wrangler.jsonc`: canonical Worker `customer-iq`; `wrangler.preview.jsonc`: separate `customer-iq-ai-preview`.
- `supabase/tests/` and `tools/`: existing release verification utilities. Keep original database schema and migrations in the repository; this increment has no database migration.

Run `node --test tests/*.mjs` from the repository root. Serve `public/` with a local web server to try the static demo; real AI requires the configured Worker. Deployment instructions in Finnish: [JULKAISU-FI.md](JULKAISU-FI.md). See the [AI implementation notes](docs/ai-intelligence.md).

## Evidence and limits

The earlier public preview successfully returned live analysis, an evidence-linked answer and actionable proposals. Approval, priority editing and browser persistence were observed. The owner reported that the latest preview controls worked; cloud login on the latest release remains unverified. Automated tests use mocked responses and do not establish model accuracy, production authorization or reliability. Approved tasks and draft data are browser-local, not synchronized across devices or origins. The two-stage workflow is human-supervised and does not execute external actions. No real data, real customer outcomes, paid subscriptions or production certification are claimed. See the test report for the release gate.
