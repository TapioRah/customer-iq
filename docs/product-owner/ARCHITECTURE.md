# Architecture

```mermaid
flowchart LR
  B[Browser local demo] --> S[Static assets: HTML CSS JS]
  B --> L[Local and session storage]
  B -->|Same-origin fictional input| W[Cloudflare Worker /api/ai]
  W --> V[Input validation and rate limits]
  V --> M[Workers AI model]
  M --> O[Structured result validation]
  O --> B
  C[Separate cloud workspace] --> A[Supabase Auth]
  C -->|User access token + publishable key| D[PostgreSQL Data API / RLS]
```

The local demo sends a bounded text snapshot with synthetic F identifiers, category and status; AI does not receive authenticated workspace records. For the plan step, the prior analysis is supplied with the source snapshot. Outputs are escaped and schema-checked; evidence references are restricted to submitted IDs. Semantic correctness still requires human review. Approved tasks persist in localStorage; drafts in sessionStorage. Neither is shared across origins/devices or stored in Supabase.

Cloud mode uses browser-side Supabase authentication and requests scoped by user identity. The public browser key is intentionally publishable, not an administrative secret. Row-level policies and grants must enforce tenant and role boundaries independently of UI controls. Session tokens are held in memory. Public signup is out of scope. Existing schema/migrations stay in the original repository; this AI release requires no SQL change.

Worker config exposes only `public/` as static assets and routes `/api/*` to the Worker. Two configurations target preview and canonical deployment. Rate limits are approximate per Cloudflare location; not a hard spend cap. No API key for Workers AI is embedded; the platform binding is used. Deployment, credentials and database policy verification require the owner's access.
