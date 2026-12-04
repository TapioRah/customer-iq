# Local demonstration — v0.2

## Implementation decisions

The first executable increment uses a dependency-free browser interface to validate the product workflows before provisioning a backend. HTML provides structure, CSS defines responsive layouts, and JavaScript manages records, calculations and browser storage. The existing phase-one requirements describe the future hosted MVP; their security-related acceptance criteria are not satisfied by this increment.

Records contain fictional accounts, feedback, surveys and scores. The browser stores a JSON snapshot under `customeriq-demo-v02`. No network requests are required by the application. Browser-local storage does not provide authentication, encryption or tenant isolation.

## Calculation rules

- Reporting dates use UTC calendar days. Last 7, 30 and 90 days include today and the preceding 6, 29 and 89 days respectively.
- NPS: 100 × (promoters minus detractors) / valid responses, rounded to the nearest integer. Scores 9–10 are promoters; 0–6 detractors; 7–8 passives.
- CSAT: percentage of valid 1–5 scores of 4 or 5, rounded to the nearest integer. Both metrics show sample size and no value for an empty sample.
- MRR: sum of active account monthly amounts in integer EUR cents. ARR: MRR × 12. Both are current snapshots, not historical period metrics. Churn is unavailable until dated subscription history is implemented.
- Insights count non-closed feedback per category in the selected window and show predefined recommendations with supporting records.

## Verification

JavaScript syntax check passed. A Chromium automation harness loaded the HTML, CSS and JavaScript inline because environment browser policy blocked direct file and localhost navigation. The harness substituted an in-memory implementation of browser storage and intercepted generated CSV blobs instead of downloading them. Results below apply to this harness only.

| Check | Result |
| --- | --- |
| Dashboard renders; seeded 30-day NPS 47, CSAT 87%, 8 feedback records, MRR EUR 7,010 | Pass |
| 7-day reporting period changes response sample size | Pass |
| Create, edit, archive and restore customer | Pass |
| Serialise customer record to storage adapter | Pass (substitute storage) |
| Search customers and generate matching CSV content | Pass (blob intercepted) |
| Record feedback; HTML-like text rendered literally | Pass |
| Create CSAT survey and record valid score | Pass |
| Insights and revenue views render; subscription change updates MRR | Pass |
| Reset demo data restores fixture records | Pass |
| Overview at 390 px viewport has no page-wide horizontal overflow | Pass |
| Uncaught JavaScript errors during above checks | None observed |

## Manual acceptance checks still required

1. Open `public/index.html` on a normal desktop browser (or use a local HTTP server).
2. Add an account, refresh the page, verify that it remains present.
3. Export CSV, open the downloaded file and verify its contents. Formula-like strings are prefixed with an apostrophe in the export; verify spreadsheet behaviour independently.
4. Add and edit feedback; create a survey, record a score, check the dashboard. Test invalid scores and empty fields.
5. Test keyboard navigation, smaller viewports and supported browsers. This is not a full accessibility audit.
6. Reset the demo and check the initial dataset.

No backend security, cross-tenant access, production deployment, external service, or load test has been performed. The next increment should implement the database schema, authentication and policy tests before any private business records can be used.
