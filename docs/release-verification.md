# Release verification and deployment

## Evidence available before release

- Eight public tables were created with RLS enabled. The anonymous role had no SELECT grants and the authenticated role had SELECT grants.
- Live sign-in and cloud customer persistence were demonstrated. The selected customer RLS test reported PASS. Cloud analytics and revenue views were observed in the live test workspace.
- Subscription migration 002 reported 9/9 BluePeak and 27/27 Northstar accounts with history, and zero mismatches. The selected transactional synchronisation test reported PASS.
- These are scoped checks, not a penetration test or a production certification. The release-wide test and hosted smoke test remain pending until run in the target environment.

## Release gate

1. Run `supabase/tests/verify_release_security.sql` in its entirety as the database administrator. It requires the two existing demo workspaces and one member in each of the expected test roles. It creates temporary positive-control fixtures, checks grants, all eight tables' read isolation, viewer write denial and selected writer operations, and rolls everything back. Check the entire query for errors, not just the final message. A failure is a release blocker.
2. Open `tools/api-check.html` locally and run the test for admin, viewer and analyst separately. Credentials are sent only to the configured project; the tool does not store passwords or tokens. This exercises direct anonymous and authenticated API reads. The SQL test covers selected write permissions. A full HTTP write test and a security audit remain out of scope.
3. In Supabase Auth disable public sign-ups and anonymous sign-ins. Keep the existing confirmed test users and email/password provider. Never publish account passwords, secret keys, database passwords or personal user identifiers. The browser publishable key is intentionally public and is not an authorisation boundary.
4. Deploy only the contents of `public/` as static assets via Cloudflare Workers or Pages direct upload. Do not deploy the repository, SQL, documentation or test utility. `_headers` configures browser security headers, including a project-specific CSP. Inline styles are permitted for chart rendering; inline scripts are not permitted. Verify the headers on the deployed site.
5. In a private browser window open the deployed home page without an account. Test local navigation, add/edit a fictional customer and reset the demo. Check that the local mode does not request the cloud API. Open cloud mode separately and check sign-in, assigned workspace, record updates, reconciliation and sign-out. Do not publish test credentials.
6. Record the observed results, update the README with the verified live URL, and only then make the repository public after checking the entire Git history for secrets or personal data. The local demo uses synthetic data and separate browser storage; it does not expose cloud records. Historical subscription analytics are available in the authenticated mode, not the local demo.

## Constraints

This release does not implement billing, public registration, self-service membership, MFA enforcement, production monitoring, or a full audit. Do not store real customer data. Current interface previews use the Tapio SaaS branding. They were rendered from the release source with fictional local data and an isolated browser storage test substitute, not from a live authenticated session. See [interface previews](interface-previews.md). The release candidate retains v0.8 application logic and adds deployment headers and test utilities. JavaScript syntax is checked; the new live tests and hosted verification are not yet run.
