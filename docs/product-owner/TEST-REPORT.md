# Test report · v2.0 release candidate

## Scope and evidence

The uploaded archive labelled v1.3.1 actually contained the earlier v1.1 source. The archived agent fix, combined v1.3 patch (includes v1.2) and v1.3.1 patch were reapplied successfully using their file-version checks. The release package retains this reconstructed source, changes release labels, and splits deployment configuration into canonical and preview targets. No database changes were made.

| Test | Result | Evidence / scope |
|---|---|---|
| Worker automated suite | 9/9 passed | Node test runner; mocked AI bindings. Analysis, valid evidence, plan evidence, invalid classification, confirmation/body limits, origin, rate limit, static routing, empty plan. |
| JS syntax | Passed | `node --check` on all public JS and Worker source. |
| Live v1.1 AI analysis / Ask AI | Observed | Earlier owner screenshots; mixed sentiment misclassified once. |
| Live action proposals, approval and persistence | Observed | Earlier owner screenshots; priority editing confirmed. |
| Latest v1.3.1 preview | Owner reported working | No full independent hosted test or test-by-test evidence. |
| Latest cloud sign-in / workspace / role isolation | Not verified | Owner explicitly did not test sign-in. |
| Latest canonical deployment | Not performed | Requires owner's Cloudflare and GitHub access. |
| AI model quality benchmark | Not performed | Proposed test cases in AI-EVALUATION.md. |

## Release gates — record actual outcomes

- [ ] Preview: signed-out local demo, reporting period, CRM and feedback operations, AI Analyze/Ask/Plan, modify/approve/reject, backlog persistence and sidebar scroll.
- [ ] Preview: assigned test account signs in, workspace and role visible; read-only role cannot write; sign-out works. Validate both workspaces if available.
- [ ] Existing demo database: review `supabase/tests/verify_release_security.sql` and run as administrator only against expected demo setup; use `tools/api-check.html` locally for role checks. Review all failures and do not claim unrun checks passed. Preserve schema and migrations; no schema update required.
- [ ] Cloudflare: verify target account, Worker name, routes, bindings, billing, automatic Git builds and rollback version. Check GitHub repository diff and history for secrets.
- [ ] Canonical: repeat smoke tests using fictional data and inspect browser errors and response headers; verify live AI output. Local storage is origin-specific; preview data does not automatically transfer.
- [ ] Mark release complete only after blockers are resolved and actual results recorded. If release fails, restore previous deployment and reconcile GitHub to prevent automatic redeployment.

Prior scoped database checks do not substitute for current release tests. The packaged SQL test is the previous demo-specific verification utility, not a new migration or production security audit.

A fresh Chromium smoke-test attempt for this exact packaged candidate was blocked by the local environment (`ERR_BLOCKED_BY_ADMINISTRATOR` on localhost) before the application loaded. No new browser result is claimed; preserved v1.3.1 screenshots and the owner's prior preview report remain the available UI evidence. The nine automated Worker tests were rerun successfully on this package.
