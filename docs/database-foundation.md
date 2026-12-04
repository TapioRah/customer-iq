# Database foundation — increment 0.3A

Status: migration prepared; hosted execution and role-isolation tests pending. The local v0.2 application is unchanged and does not connect to the database yet.

## Setup

1. Create a dedicated Free Supabase project in an available EU region. Use a unique database password and keep it outside version control.
2. In the SQL Editor, execute `supabase/migrations/001_initial_schema.sql` once on a new project. The migration is transactional and intentionally fails rather than overwriting existing tables.
3. Run `supabase/verify_schema.sql` in a new query. Expect eight rows, row-level security enabled on all eight, anonymous SELECT denied, authenticated SELECT granted, and all authenticated DELETE grants denied. Insert grants must be false for workspaces and memberships and true for the six business tables. Grants alone do not prove row-level isolation.
4. Authentication users and workspace memberships are provisioned in the next increment. No accounts or fixtures are created by this migration.

## Data model

```mermaid
erDiagram
    WORKSPACES ||--o{ MEMBERSHIPS : contains
    WORKSPACES ||--o{ CUSTOMERS : contains
    CUSTOMERS ||--o{ FEEDBACK : receives
    WORKSPACES ||--o{ SURVEYS : contains
    SURVEYS ||--o{ RESPONSES : receives
    CUSTOMERS ||--o{ SUBSCRIPTIONS : holds
    SUBSCRIPTIONS ||--o{ SUBSCRIPTION_EVENTS : records
```

All business records carry a workspace UUID. Composite foreign keys enforce workspace consistency. The survey type is part of the response reference and determines the valid score range. Subscription amounts are integer EUR cents. Historical subscription events are append-only for normal application roles; the current local MRR is a separate snapshot, and historical aggregation is not implemented.

## Access model

| Operation | Admin | Analyst | Viewer | Anonymous |
| --- | --- | --- | --- | --- |
| Read own workspace and business records | Yes | Yes | Yes | No |
| Insert business records | Yes | Yes | No | No |
| Update customers, feedback and survey title/status | Yes | Yes | No | No |
| Delete business records | No | No | No | No |
| Change workspace membership through API | No | No | No | No |

The initial admin and analyst roles have the same business permissions. Membership administration is restricted to the database administrator until a controlled onboarding workflow is built. No self-service role changes, tenant-key updates or public survey submissions are exposed.

## Acceptance checks before integration

Use at least two workspaces and separate test identities. Confirm that an analyst can insert and edit permitted records in their own workspace, a viewer cannot write, an outsider cannot read or modify another workspace, and anonymous API calls are denied. Attempt cross-workspace foreign keys, invalid scores, writes to closed surveys, tenant-key changes, membership self-promotion and deletion. Check that each is rejected. Test direct API requests with the publishable key and each user's token, not with a privileged key or SQL Editor administrator session.

## Configuration and security

The project URL and publishable key identify the client project; access must still be constrained by database policies and authenticated sessions. Never publish the database password, secret key, service-role key, access token or connection string. Only fictional business information belongs in this project. Keep the existing repository private until integration and security checks are complete.

References: [Row Level Security](https://supabase.com/docs/guides/database/postgres/row-level-security), [API keys](https://supabase.com/docs/guides/getting-started/api-keys).
