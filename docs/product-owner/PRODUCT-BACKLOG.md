# Product backlog

| ID | Item | Priority | Status / evidence |
|---|---|---|---|
| REL-01 | Verify current cloud sign-in, workspace and sign-out | Must | Open: owner has not tested login on latest version. |
| REL-02 | Review original Worker settings and preserve rollback version | Must | Open: target environment not accessible here. |
| REL-03 | Validate database RLS and direct API roles | Must | Open for release-wide verification; earlier scoped checks are historical. |
| REL-04 | Deploy tested version at canonical address and smoke test | Must | Open until owner confirms. |
| AI-01 | Classify all submitted records and cite evidence | Must | Implemented; earlier live result and mocked tests. |
| AI-02 | Ask evidence-based questions | Must | Implemented; earlier live example. |
| AI-03 | Generate nonempty evidence-linked proposals | Must | Implemented; empty output fixed and regression tested. |
| AI-04 | Review, edit, approve and reject | Must | Implemented; approval and priority change observed. |
| UX-01 | Readable responsive dashboard and AI workspace | Should | Implemented; owner reported controls working. |
| AI-05 | Benchmark sentiment, evidence and refusal/limitations | Should | Open; labeled synthetic cases proposed. |
| UX-02 | Guided first-use tour | Could | Proposed; README provides current walkthrough. |
| AI-06 | Tenant-scoped AI and durable collaborative backlog | Later | Discovery needed; not implemented. |
| OPS-01 | Global cost controls and monitoring | Later | Existing per-location limits are not a global cap. |

Acceptance criteria: see USER-STORIES.md. Release blockers take precedence over feature expansion.
