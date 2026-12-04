# Architecture and data model

Status: proposed architecture. No services have been provisioned and no controls are verified.

## System context

```mermaid
flowchart LR
    U[Workspace user] --> W[React web application]
    W --> A[Authentication service]
    W --> D[Database API with access policies]
    A --> D
    D --> P[(PostgreSQL)]
    W --> S[Optional server-side integration]
    S --> D
```

## Technology decisions

| Layer | Proposed technology | Rationale |
| --- | --- | --- |
| Interface | React, TypeScript, Tailwind CSS | Modular, typed web interface |
| Identity | Supabase Auth | Managed identity and session handling |
| Database | PostgreSQL via Supabase | Relational records, constraints and access policies |
| Hosting | Cloudflare | Static web deployment with optional server-side functions |
| Version control | GitHub | Source history, documentation and review |

Before implementation, validate supported runtime versions, service limits, configuration and costs. The initial local interface can use synthetic fixture data before connecting a hosted database.

## Proposed relational model

| Entity | Key fields | Purpose |
| --- | --- | --- |
| workspaces | id, name, created_at | Organisation boundary |
| memberships | workspace_id, user_id, role | Workspace membership; composite unique key |
| customers | id, workspace_id, name, status | Customer account |
| feedback | id, workspace_id, customer_id, category, body, status, created_at | Feedback and follow-up |
| surveys | id, workspace_id, title, type, status | NPS or CSAT survey definition |
| responses | id, workspace_id, survey_id, score, submitted_at | Survey response |
| subscriptions | id, workspace_id, customer_id, created_at | Subscription identity |
| subscription_events | id, workspace_id, subscription_id, effective_at, monthly_amount_cents, status | Dated subscription state for historical calculations |

Use UUID primary keys for domain records, integer cents for money, time-zone-aware timestamps and database constraints for score ranges and allowed states. Enforce workspace consistency with composite foreign keys or equivalent database constraints. Subscription history is append-only for normal business roles; historical reports use the latest effective event at the snapshot boundary.

## Access-control design

- Admin: manage membership and business records within an authorised workspace.
- Analyst: manage business records, without changing membership or security settings.
- Viewer: read permitted workspace records only.
- Unauthenticated visitors: no access to private workspace data; an optional public demo uses a separate synthetic read-only dataset.

Enable row-level security on every tenant-owned table before exposing data. Derive membership and roles from authenticated identity and trusted database records. Prevent self-promotion and workspace reassignment; implement controlled bootstrap and membership-management operations. Validate cross-workspace references and test direct API requests. Privileged service credentials must remain server-side.

## Data protection and deployment

Use HTTPS for hosted access, minimal permissions, input validation and environment-specific configuration. Do not store real customer data in demo fixtures, logs or source control. Optional external integrations must validate authorisation, avoid transmitting unnecessary data and enforce request limits. Treat demo configuration and production configuration as separate concerns.

## Open decisions

- Public demo strategy: local fixture mode versus separate hosted read-only workspace.
- Membership onboarding and account recovery flow.
- Survey publication and response validation design.
- Operational logging, monitoring and retention policy.
