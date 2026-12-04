# Delivery roadmap and prioritised backlog

This is a proposed sequence, not a delivery commitment. Each increment requires its own verification before being marked complete.

| Increment | Deliverables | Exit criteria |
| --- | --- | --- |
| 0 — Discovery | Vision, requirements, architecture and test plan | Planning documents reviewed |
| 1 — Local interface | Navigation, overview, customers and feedback using fixtures | Core screens function locally; no external credentials required |
| 2 — Data and identity | Database migrations, authentication, workspace roles and isolation | Persistence and access-control tests pass |
| 3 — Business metrics | Experience metrics and subscription history | Metric fixture tests pass; dashboard matches records |
| 4 — Extended workflow | Surveys, feedback insights and export | Feature-specific acceptance tests pass |
| 5 — Release | Hosted demo, screenshots, setup guide, limitations and portfolio update | Release checklist reviewed; public access and secret scan verified |

## Initial backlog

| ID | Story | Priority | Dependency | Status |
| --- | --- | --- | --- | --- |
| B01 | Define navigation and reusable interface components | Must | Discovery | Planned |
| B02 | Build synthetic fixture dataset and dashboard | Must | B01 | Planned |
| B03 | Build customer and feedback workflows | Must | B01 | Planned |
| B04 | Create relational schema and migrations | Must | Architecture | Planned |
| B05 | Implement authentication and tenant policies | Must | B04 | Planned |
| B06 | Connect interface to persistent records | Must | B03, B05 | Planned |
| B07 | Implement tested metric functions | Must | B02, B04 | Planned |
| B08 | Implement survey management | Should | B05, B06 | Planned |
| B09 | Implement feedback grouping and review | Should | B06 | Planned |
| B10 | Implement secure CSV export | Should | B05, B06 | Planned |
| B11 | Run security, usability and release checks | Must | B05–B07 | Planned |
| B12 | Publish demo and update portfolio | Must | B11 | Planned |

## Definition of done

Acceptance criteria are met, relevant tests are executed and recorded, documentation reflects actual behaviour, no secrets are committed, and known limitations are recorded. Planned or mocked functionality must be labelled as such.
