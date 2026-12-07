# User stories & acceptance criteria

| ID | As a… I want… so that… | Given / when / then acceptance criteria |
|---|---|---|
| US-01 | CX analyst, to record feedback so I can identify recurring problems | Given a fictional account, when I create or edit feedback, then its category, date and status appear in the list and relevant metrics update. |
| US-02 | PO, to interpret customer indicators so I can prioritize | Given survey and account records, when I choose a reporting period, then feedback and response metrics reflect it; current MRR is labeled separately. Missing historical data is not invented. |
| US-03 | Analyst, to analyze feedback using AI so review is quicker | Given one fictional example or up to eight recent local items and confirmation, when I analyze, then every record has a valid classification and reason, with source references. Missing confirmation, invalid model output or quota errors must not be reported as success. |
| US-04 | PO, to ask a question grounded in evidence | Given a completed analysis, when I ask a question, then the response uses the same snapshot, cites available source IDs, and states insufficiency when needed. |
| US-05 | PO, to generate actionable proposals | Given a completed analysis, when I generate a plan, then at least one proposal contains title, description, owner role, priority and valid evidence, or an explicit error appears. Nothing is executed externally. |
| US-06 | PO, to retain decision authority | Given a proposal, when I edit/approve/reject it, then only approved items enter the backlog. I can edit approved items and set Open, In Progress or Completed. Approved items survive refresh in the same browser and origin. |
| US-07 | Evaluator, to navigate a readable interface | Given a narrow or low-height viewport, when I navigate, then I can reach each section; AI workflows have focused views and readable text. |
| US-08 | Assigned cloud user, to access only my workspace | Given a valid assigned account, when I sign in, then only authorized data is returned by the database and viewer write attempts are denied. On sign-out, the local session is cleared. This is a release gate, not a confirmed latest-version outcome. |
| US-09 | Privacy-conscious user, to understand AI boundaries | Given the AI demo, when I use it, then synthetic-only instructions appear and confirmation is required. AI is absent from the authenticated cloud navigation. |

These are requirements derived from the product implementation and observed iteration; they are not elicited from external customers. Full acceptance requires live release verification.
