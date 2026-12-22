# Tapio SaaS · Customer IQ

**AI-Powered Customer Experience & Revenue Intelligence Platform**

**Version 2.0.1** · Independent Product Development & Product Ownership Portfolio · Designed by Tapio Rahkonen

Customer IQ is an AI-powered SaaS portfolio project that connects customer feedback, survey responses, account health, and recurring revenue to data-driven product decisions.

The platform combines customer relationship management, customer experience analytics, revenue intelligence, and generative AI into a unified product experience. Its AI capabilities transform synthetic customer feedback into evidence-linked insights, prioritized recommendations, and human-reviewed development actions.

The project demonstrates end-to-end product development, product ownership, AI-assisted software development, SaaS architecture, user experience design, and continuous product improvement.

**[🚀 Launch Live Demo](https://customer-iq.rahkonentapio.workers.dev/)** · [AI Preview Environment](https://customer-iq-ai-preview.rahkonentapio.workers.dev/)

**No registration or login required to explore the public demo.**

![Customer IQ Midnight Dashboard](docs/screenshots/08-dashboard-v13.png)

## Try the product

1. Open the public demo and explore Overview, Analytics, Customers, Feedback, Surveys, Insights, and Revenue.
2. Open **AI Insights → Analyze**, select **Use sample text**, confirm that all input is fictional, and click **Analyze with AI**.
3. Review the generated summary, classifications, and supporting feedback.
4. Open **Ask AI** and ask what the product roadmap should prioritize.
5. Open **Action plan**, generate recommendations, review evidence, edit priority or owner, and approve or reject individual tasks.
6. Open **Backlog** to manage approved tasks, edit details, and update task status.
7. Refresh the application to observe browser-local data persistence.

Please use synthetic data only. AI-generated results require human review.

The separate cloud workspace supports authenticated users and assigned organizational workspaces. Cloud records are deliberately excluded from AI processing.

![AI Intelligence – v1.3.1 interface test with simulated response](docs/screenshots/09-ai-analyze-v131.png)

![AI Action Agent – v1.3.1 interface test with simulated response](docs/screenshots/10-ai-action-plan-v131.png)

## Product capabilities

| Area | Capability |
|---|---|
| Overview | KPI cards, reporting periods, feedback activity, NPS distribution, MRR by account, and local AI backlog snapshot |
| Analytics | NPS, CSAT, response counts, comparisons, and customer feedback topics |
| CRM & Feedback | Account management, feedback categorization, status management, search, and CSV export |
| Surveys | NPS and CSAT survey management and manual response recording |
| Insights | Deterministic evidence-based priority scoring |
| Revenue Intelligence | MRR and ARR; cloud mode also supports recorded subscription history, NRR, GRR, and churn |
| AI Insights | Generative AI-powered customer feedback analysis, classification, and summaries |
| Ask AI | Evidence-linked questions and product recommendations |
| AI Action Plan | Two-stage AI task proposal workflow with human approval |
| AI Backlog | Approved recommendations, editable priorities, ownership, and status management |
| Cloud Workspace | Supabase authentication, assigned workspaces, and role-aware controls |
| Deployment | GitHub source control and Cloudflare Workers hosting |

## AI-powered product management workflow

Customer IQ demonstrates how artificial intelligence can support product management throughout the decision-making process.

**Customer Feedback → AI Analysis → Evidence-Based Insights → Action Proposals → Human Approval → Product Backlog**

The workflow is designed around human-in-the-loop AI principles. Artificial intelligence supports analysis and prioritization, while users retain control over final decisions.

AI functionality is intentionally limited to the public demonstration environment using synthetic data. Extending AI capabilities to authenticated cloud workspaces is a potential future development opportunity.

## Product management portfolio

This independent, AI-assisted development project demonstrates practical application of product management methods, product discovery, prioritization, requirements management, user experience design, and AI product development.

The following artifacts document product decisions, development priorities, architectural considerations, and proposed validation methods.

| Artifact | Description |
|---|---|
| [Product Vision](docs/product-owner/PRODUCT-VISION.md) | Product purpose, target users, and desired outcomes |
| [Product Strategy](docs/product-owner/PRODUCT-STRATEGY.md) | Value proposition, scope, and strategic trade-offs |
| [Product Roadmap](docs/product-owner/ROADMAP.md) | Delivered increments and future opportunities |
| [Product Backlog](docs/product-owner/PRODUCT-BACKLOG.md) | Prioritized requirements and future development |
| [User Stories & Acceptance Criteria](docs/product-owner/USER-STORIES.md) | User needs and testable requirements |
| [Prioritization](docs/product-owner/PRIORITIZATION.md) | Illustrative WSJF and MoSCoW prioritization |
| [Product KPIs](docs/product-owner/PRODUCT-KPIS.md) | Success metrics, definitions, and validation goals |
| [AI Evaluation](docs/product-owner/AI-EVALUATION.md) | AI testing, proposed benchmarks, and known limitations |
| [Product Evolution](docs/product-owner/PRODUCT-EVOLUTION.md) | Development history, screenshots, and iteration rationale |
| [UX Design](docs/product-owner/UX-DESIGN.md) | User experience decisions and design principles |
| [Architecture](docs/product-owner/ARCHITECTURE.md) | Technical architecture, data boundaries, and deployment |
| [Security](SECURITY.md) | Responsible AI, authorization, and security considerations |
| [Test Report](docs/product-owner/TEST-REPORT.md) | Automated tests, manual verification, and release criteria |
| [Changelog](CHANGELOG.md) | Product development and version history |

## Product ownership & development competencies

The project demonstrates practical application of:

- Product vision and strategy
- Product roadmap development
- Backlog management and prioritization
- Requirements engineering
- User stories and acceptance criteria
- WSJF and MoSCoW prioritization
- Customer experience management
- Data-driven product development
- SaaS product architecture
- Generative AI integration
- AI agent workflows
- Human-in-the-loop AI
- Responsible AI and data privacy
- User-centered design
- Software testing and quality assurance
- Continuous product improvement
- AI-assisted software development
- Software release management and deployment

## Technology stack

| Technology | Purpose |
|---|---|
| HTML, CSS, JavaScript | Application interface and functionality |
| SVG | Data visualizations |
| Supabase Auth | User authentication |
| PostgreSQL | Relational cloud database |
| Supabase Data API | Cloud data integration |
| Row-Level Security | Workspace-level data access policies |
| Cloudflare Workers | Application hosting and server-side API |
| Cloudflare Workers AI | Generative AI inference |
| GitHub | Source control, documentation, and release management |
| Node.js | Automated testing and development utilities |
| Wrangler | Cloudflare development and deployment tooling |

## Engineering & deployment

- `public/`: Client application and static assets.
- `src/worker.mjs`: Same-origin `/api/ai`, structured model responses, and server-side validation.
- `tests/worker.test.mjs`: Automated tests with simulated AI bindings.
- `wrangler.jsonc`: Production Worker configuration.
- `wrangler.preview.jsonc`: Separate AI preview Worker configuration.
- `supabase/tests/`: Database verification utilities.
- `tools/`: Development and release verification utilities.
- `docs/`: Product management documentation, technical documentation, and development history.

Run automated tests from the repository root:

`node --test tests/*.mjs`

The static demo can be served using a local web server. Live AI functionality requires the configured Cloudflare Worker.

Additional documentation:

- [Deployment instructions (Finnish)](JULKAISU-FI.md)
- [AI implementation notes](docs/ai-intelligence.md)
- [Security documentation](SECURITY.md)

## Deployment environments

The application is hosted on Cloudflare Workers, with source code, documentation, and version history maintained in GitHub.

| Environment | URL |
|---|---|
| Production | [Customer IQ Live Demo](https://customer-iq.rahkonentapio.workers.dev/) |
| Staging | [Customer IQ AI Preview](https://customer-iq-ai-preview.rahkonentapio.workers.dev/) |

The separate staging environment supports development and testing before changes are introduced into the public portfolio release.

Deploy to the preview environment:

`npx wrangler deploy --config wrangler.preview.jsonc`

Deploy to the production environment:

`npx wrangler deploy --config wrangler.jsonc`

## Testing & validation

The project includes nine automated AI API tests using simulated AI bindings.

Automated test coverage includes:

- AI analysis and evidence filtering
- Valid source identification in AI answers
- Evidence validation for action proposals
- Rejection of invalid classifications
- Input validation and fictional data confirmation
- Cross-origin request restrictions
- AI quota enforcement
- Static route handling
- Rejection of empty action plans

Previous manual validation in the preview environment has included:

- Live AI feedback analysis
- Evidence-linked AI answers
- AI-generated action proposals
- Human approval of proposed actions
- Task priority editing
- Browser-local data persistence
- Application navigation and controls

### Version 2.0.1 validation

- All nine automated tests passed.
- The updated preview environment was verified.
- The updated production application was confirmed to be accessible.
- Existing application functionality and architecture were preserved by the language update.

Cloud authentication and end-to-end cloud workspace operation were not revalidated as part of this release.

Automated tests do not establish model accuracy, comprehensive authorization, production reliability, or security certification.

AI-generated results require human review. Approved AI tasks and draft data are stored locally in the browser and are not synchronized across devices or environments.

## Latest release — Version 2.0.1

Released: December 22, 2026

This release focuses on usability, language quality, and consistency across the application.

### Improvements

- Improved English grammar and terminology throughout the user interface.
- Renamed AI Intelligence to AI Insights.
- Refined AI action plan terminology.
- Improved dashboard and analytics descriptions.
- Clarified cloud workspace instructions.
- Improved validation messages, labels, and status messages.
- Clarified AI data handling and human review instructions.
- Standardized American English across the updated interface.

This release preserves the existing application architecture and underlying functionality.

For the complete development history, see the [Changelog](CHANGELOG.md).

## Project scope

Customer IQ is an independent, functional SaaS portfolio prototype created through AI-assisted development and iterative product management.

It is not a commercial production service. Customer data, feedback examples, and business metrics used in the public demonstration are synthetic. Proposed KPIs and prioritization examples are illustrative rather than measured commercial outcomes.

## About the author

**Tapio Rahkonen**

Product Ownership · Digital Business · Artificial Intelligence · SaaS · Information Technology · Leadership

This project brings together product management, technology, customer understanding, and AI-assisted development to demonstrate how modern digital products can be designed, developed, evaluated, and continuously improved.

[GitHub Profile](https://github.com/TapioRah)
