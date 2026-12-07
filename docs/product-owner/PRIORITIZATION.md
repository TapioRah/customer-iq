# Prioritization

Use MoSCoW to distinguish release gates from optional improvements. Must: cloud verification, canonical deployment, evidence validation and explicit human approval. Should: evaluation coverage and readable UX. Could: guided tour. Won't in this release: tenant AI, external execution or commercial billing.

## Illustrative WSJF (planning estimates only)

WSJF = (user/business value + time criticality + risk reduction/opportunity enablement) / job size. Relative scales 1–8; not measured effort, customer votes or historical estimates. Mandatory release blockers override the numeric ranking.

| Candidate | Value | Criticality | Risk reduction | Size | WSJF |
|---|---:|---:|---:|---:|---:|
| Cloud login and role verification | 8 | 8 | 8 | 3 | 8.00 |
| Canonical cutover and rollback plan | 8 | 8 | 5 | 3 | 7.00 |
| AI evaluation benchmark | 8 | 5 | 8 | 5 | 4.20 |
| First-use tour | 5 | 3 | 2 | 3 | 3.33 |
| Tenant-scoped AI discovery | 8 | 2 | 8 | 8 | 2.25 |

Revisit with actual usage observations and implementation estimates. Do not rank work purely on the score when privacy, correctness or release safety requires a gate.
