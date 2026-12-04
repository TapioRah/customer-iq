# Requirements and acceptance criteria

Status: proposed, pending implementation and verification.

Priority: Must = required for the first hosted MVP; Should = subsequent increment; Could = optional extension.

| ID | Priority | Requirement | Acceptance criterion |
| --- | --- | --- | --- |
| R01 | Must | Authentication | A registered user can sign in and out; unauthenticated requests cannot read workspace records. |
| R02 | Must | Workspace isolation | Members can access only authorised workspaces; direct requests to another workspace are denied by backend policy. |
| R03 | Must | Roles | Admin can manage members; analyst can modify business records; viewer has read-only access. |
| R04 | Must | Customers | Authorised users can create, list, edit and archive accounts within their workspace. |
| R05 | Must | Feedback | Users can add feedback, select a category and status, associate an account and filter records. |
| R06 | Must | Dashboard | Counts, satisfaction measures and revenue metrics reflect the selected workspace and reporting period; empty data is handled explicitly. |
| R07 | Must | Synthetic demonstration | The demo uses fictional customers; public visitors cannot modify the shared demonstration dataset. |
| R08 | Must | Experience metrics | Valid NPS and CSAT scores can be recorded and aggregated using the definitions below. |
| R09 | Must | Recurring revenue | Monthly subscription amounts and dated changes produce reproducible MRR, ARR and customer churn metrics. |
| R10 | Should | Surveys | Admin or analyst can create a survey and review responses; any external response endpoint receives separate abuse protection and access review. |
| R11 | Should | Insights | Feedback themes can be grouped using documented rules; suggested actions link to supporting records and require human review. |
| R12 | Should | CSV export | An authorised user can export permitted records; spreadsheet formula injection is prevented. |
| R13 | Could | External integrations | Optional integrations use server-side credentials, bounded permissions and explicit administrator configuration. |

## Metric definitions

| Metric | Definition |
| --- | --- |
| NPS | Percentage of promoters (9–10) minus percentage of detractors (0–6), among valid 0–10 responses. Scores 7–8 are passives. Range: -100 to 100. |
| CSAT | Percentage of valid 1–5 satisfaction responses with a score of 4 or 5. |
| MRR | Sum of active recurring subscription amounts normalised to monthly EUR at the reporting snapshot. Excludes one-time charges. |
| ARR | Snapshot MRR multiplied by 12. This is a run rate, not recognised annual revenue. |
| Customer churn | Customers active at period start who are inactive at period end, divided by customers active at period start. |

Use a documented UTC reporting window and a single currency in the MVP. Return unavailable values rather than dividing by zero. Display sample size alongside experience metrics. Do not mix survey response types.

## Non-functional requirements

- Enforce data access on the server/database, not only in the interface.
- Keep privileged credentials out of browser bundles and version control.
- Use semantic controls, visible keyboard focus, readable contrast and labelled form inputs.
- Support desktop and mobile layouts and clear loading, empty and error states.
- Validate input lengths, score ranges, money values and workspace ownership.
- Use synthetic data for public demonstration; avoid collecting personal data from visitors in the first public release.
- Document known limitations and any failed tests before release.
