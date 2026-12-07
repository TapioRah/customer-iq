# AI Intelligence — implementation notes (v2.0 release candidate)

## Product objective
Reduce the manual effort needed to review fictional customer feedback and translate it into evidence-based product improvements. Target users: product owners and customer-success teams. This release adds AI to the public browser-local demo only; authenticated Supabase workspaces are deliberately not connected to the AI endpoint.

## User journey and acceptance criteria

| Story | Acceptance criteria |
| --- | --- |
| Analyze feedback | Analyze one custom example or up to eight recent local records; each receives sentiment, themes, urgency and a reason; the summary links to supplied evidence. No fabricated IDs are displayed. |
| Ask a question | Answer from the analyzed snapshot only, expose evidence, state limitations when data is insufficient. |
| Propose actions | Generate a separate model request using the feedback and first-stage findings; proposals include title, description, owner role, priority and valid feedback IDs. |
| Human review | Users can edit, approve or reject individual proposals; only approved tasks enter a browser-local backlog; no external action is executed. |
| Error handling | Invalid input, rate limits, missing bindings or malformed model responses yield explicit errors rather than simulated success. |

## Architecture
Browser -> same-origin POST `/api/ai` -> Cloudflare Worker -> Workers AI (`@cf/meta/llama-3.3-70b-instruct-fp8-fast`, structured JSON) -> server-side validation -> escaped UI. No external API key is required for the AI binding. Analysis snapshots and pending proposals can survive refresh in sessionStorage within the same tab; confirmation resets on refresh. Clear session removes the draft but retains approved tasks. approved tasks and supporting excerpts stay in localStorage. The browser sends the text, category, status and synthetic references, not Supabase tokens or customer names. The model can produce incorrect conclusions; source IDs are validated but semantic support must be reviewed by a person.

## Responsible AI / limitations
Synthetic input only. Users must not provide personal, confidential or real customer data. A warning cannot technically guarantee synthetic content. No access to authenticated workspace data or external systems. The two-stage action workflow is AI-assisted and human-supervised, not an autonomous tool-using agent. It does not predict churn, compute financial metrics or infer statistically valid causes. The question feature is single-turn over a bounded feedback snapshot, not general RAG or persistent chat. The existing deterministic Insights module remains unchanged.

The public endpoint enforces body/record/output limits, same-origin browser requests and per-IP plus shared Cloudflare rate limits. These limits are approximate per Cloudflare location, not a global spending cap or authentication. Set `AI_ENABLED` to `false` and redeploy to stop inference. Verify account billing and free allocation before enabling the public preview; do not enable paid billing just to test. No guarantee of zero cost on a paid plan.

## Verification
v1.1 manual live tests: analysis, question answering, action generation, approval, priority changes before approval and browser persistence succeeded. A neutral label on mixed feedback revealed a quality issue. v1.2 adds more explicit sentiment instructions; accuracy improvement has not yet been measured. Nine mock-binding Worker tests passed, JavaScript syntax checked, and isolated JavaScript state tests passed (existing approvals, editing priority/status, approval, draft storage and rejection). Full Chromium testing was blocked by the test environment; hosted v1.2 acceptance testing is pending. No claim of production readiness.

## Suggested product success measures (not measured)
- Time to review and prioritize eight feedback items vs manual review.
- Human agreement with AI classifications and cited evidence.
- Share of action proposals approved or edited.
- Rate of invalid responses and user-visible errors.

## Next increments
1. Verify real inference and the deployment with representative synthetic feedback.
2. Add authenticated tenant-scoped AI using server-side RLS checks, explicit data-processing controls and auditable workspace-level approval storage.
3. Evaluate evidence fidelity and model accuracy on a labeled synthetic dataset before using real customer information.

## v1.3 visualization update
The AI Intelligence page visualizes sentiment, detected themes and urgency from the current bounded analysis. The dashboard displays browser-local approved tasks and status counts, not cloud workspace tasks. The model and rate-limit configuration remain unchanged. Review classification accuracy and evidence before acting.

## v1.3.1 and release candidate
The four focused views and visual redesign are included. Current deployment instructions are in [JULKAISU-FI.md](../JULKAISU-FI.md); use the preview configuration for testing. The owner reported the updated preview works, but has not tested login. See [test report](product-owner/TEST-REPORT.md) for actual release gates.
