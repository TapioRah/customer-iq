# Cloud integration — v0.3B

## Setup

1. Apply `supabase/migrations/001_initial_schema.sql` once in a new project and run `supabase/verify_schema.sql`. Do not reapply the initial migration to a configured database.
2. Create a confirmed test user in Supabase Authentication and provision a workspace and membership through the administrator's SQL editor.
3. `public/cloud.js` holds the project URL and publishable client key. For another project, replace those two values. Never add a secret key, service-role key, database password or user password to source control.
4. From the repository root run `python -m http.server 8000 --directory public` and open `http://localhost:8000`. Select Cloud workspace. Use HTTPS for a hosted deployment.
5. Sign in with the assigned account and create fictional records in the initially empty workspace. The local demo is independent and is not imported automatically.

## Data and access

Cloud mode uses the Auth password endpoint and sends the publishable key in the `apikey` header. Authenticated Data API requests include the user's access token in the `Authorization: Bearer` header. No elevated key is used. The client loads the user's memberships and selects a permitted workspace. All record queries and updates include the workspace ID. PostgreSQL grants, foreign keys and row policies provide the actual access-control boundary; UI controls are not a security boundary.

Admin and analyst roles have the same record-write capabilities in this increment. Viewers are intended to be read-only. Workspaces and membership assignments are managed through the administrator, not the public client. Records are archived or closed instead of deleted. Sessions are held in memory; a page reload or expiration requires signing in again. There is no automatic token refresh. Only fictional data is permitted.

## Verification

| Check | Result |
| --- | --- |
| JavaScript syntax | Passed |
| Sign-in and workspace loading with mocked API | Passed |
| Customer creation and update with mocked API | Passed |
| Feedback, survey and response creation with mocked API | Passed |
| Sign-out and viewer write-control visibility with mocked API | Passed |
| Live Supabase authentication and persistence | Pending |
| Cross-workspace access denial using real user tokens | Pending |
| Direct API write denial for viewers and anonymous access denial | Pending |
| Hosted deployment and browser compatibility | Pending |

Mocks validate client behaviour and request formation; they cannot establish database policy enforcement. Before public deployment, test with at least two separate workspaces, an admin or analyst and a viewer, and attempt direct cross-workspace reads and writes. Verify that anonymous reads, viewer writes and deletion are denied. Keep repository access private until these checks pass. Disable open account signup if not required by the demonstration. Never share administrator credentials publicly.
