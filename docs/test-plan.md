# Test and release plan

All tests below are planned and have not yet been executed.

| ID | Test | Expected result |
| --- | --- | --- |
| T01 | Sign in, sign out, expired session | Valid sessions work; protected records are inaccessible after session expiry |
| T02 | Request workspace B records using a workspace A account | Read and write requests denied |
| T03 | Viewer attempts record update through direct API | Denied by backend policy |
| T04 | Analyst attempts to promote own role | Denied |
| T05 | Create feedback with a customer belonging to another workspace | Rejected |
| T06 | Create, edit and archive a customer; reload application | Changes persist in implemented database mode |
| T07 | Filter feedback by category and status | Returned records match filter and workspace |
| T08 | NPS scores 10, 9, 8, 6, 0 | NPS = 0 (40% promoters minus 40% detractors) |
| T09 | CSAT scores 5, 4, 3, 2 | CSAT = 50% |
| T10 | Active recurring subscriptions of EUR 100 and EUR 200 per month | MRR = EUR 300; ARR = EUR 3,600 |
| T11 | One of four starting customers is inactive at period end | Customer churn = 25% |
| T12 | No valid responses or no starting customers | Relevant metrics unavailable, not zero or division errors |
| T13 | Missing, out-of-range and malformed form inputs | Clear validation; invalid records not stored |
| T14 | Keyboard navigation and mobile viewport | Controls reachable, labelled and usable |
| T15 | Public demo access without account | Synthetic demo visible; shared records not writable |
| T16 | Export cells containing spreadsheet formulas, if export implemented | Values neutralised; no executable formula |

## Usability tasks

Ask representative users to find the dashboard satisfaction metric, enter a feedback record, retrieve an account's feedback and identify a suggested improvement. Record completion, assistance, errors and qualitative feedback. Obtain consent before collecting test notes. No participant results are available yet.

## Release checklist

- [ ] Functional and metric tests executed and recorded.
- [ ] Cross-workspace and role restrictions verified through direct API requests.
- [ ] Mobile and keyboard navigation checked.
- [ ] Synthetic dataset verified; no real customer information included.
- [ ] Repository history and deployment settings reviewed for secrets.
- [ ] Public demo tested without signing in.
- [ ] Documentation and screenshots reflect implemented features only.
- [ ] Known defects and limitations documented.
