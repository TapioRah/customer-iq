# Product strategy

| Strategic choice | Rationale |
|---|---|
| Start with feedback-to-action | Clear, demonstrable workflow for product and CX teams rather than a broad general-purpose chatbot. |
| Keep deterministic metrics separate | NPS/CSAT/revenue are calculated from records; generative AI interprets bounded text, avoiding invented metrics. |
| Evidence before recommendations | Source IDs let users compare model output with the original feedback. IDs alone do not prove semantic accuracy. |
| Human review by design | Approve/edit/reject before a proposal becomes a task; no automatic external execution. |
| Public demo with fictional data | Low-friction portfolio evaluation, without exposing authenticated tenant records. |
| Incremental delivery | Build on existing SaaS and infrastructure; test a separate Worker before canonical cutover. |

**Value proposition:** A single workspace for customer signals and product action planning, with explainable evidence links and an editable backlog. Potential differentiators are workflow simplicity and human oversight; no competitive advantage or market demand has been established.

**Adoption hypothesis:** A short, guided fictional example helps a new user discover value; a structured backlog encourages follow-through. Future onboarding and usability research should verify this. The MVP excludes real tenant AI, integrations and paid billing. Commercial feasibility, retention and willingness to pay remain untested.
