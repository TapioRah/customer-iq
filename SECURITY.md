# Security and responsible AI

Scope: portfolio demonstration with fictional data, not a production service or completed security audit.

- Do not enter personal, confidential or real customer information. Confirmation is an instruction, not a technical guarantee that input is synthetic.
- AI is confined to the public local demo. The endpoint accepts bounded JSON and valid record IDs, checks same-origin browser requests and validates structured results. Prompt instructions treat input as data, not authority. Output can still be incorrect. Human approval is required; external actions are not executed.
- Rate-limit bindings mitigate bursts but are not authentication or a global budget limit. Check usage and billing; set AI_ENABLED to false and deploy if inference must be disabled.
- The Supabase URL and publishable client key are designed for public browser use. They do not authorize access by themselves. Never publish service-role/secret keys, passwords, access tokens, account cache or personal identifiers.
- Verify RLS, grants and actual role isolation in the existing database before canonical cutover; UI role controls alone are insufficient. Check signup configuration and anonymous access. Existing release-wide SQL/API verification utilities are included; do not run them on a real production database or with real customer data.
- Static assets define CSP and browser security headers in public/_headers. Confirm response headers after deployment. No inline script exception is added to work around browser warnings.
- Review Git history and current files before any public visibility change. If a secret was exposed, rotate it; deleting the file alone is insufficient.

Report issues privately to the repository owner without posting credentials or personal information. A public issue should contain only reproducible fictional examples. Known limitations: no global usage ceiling, semantic correctness guarantees, live auth verification for this release or full security audit. Future tenant AI requires separate authorization, data processing review and auditability.
