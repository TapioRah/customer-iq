# Insight prioritisation and revenue reconciliation

Version 0.7 adds deterministic decision support to both demonstration modes. It does not infer sentiment or predict churn. No external analysis service is required.

## Prioritisation

Only feedback received within the selected UTC reporting period and not currently Closed is considered. Each record contributes one point, and records at least 14 calendar days old contribute two additional points. Topics and accounts are ordered by score, then volume, then name. The 14-day threshold is illustrative, not an SLA. Evidence is shown with account, date, current status and original feedback text. Suggested actions are predefined by topic and require human review. Feedback received before the selected period is excluded even if still open.

## Reconciliation

Current account MRR is the customer register amount for active accounts and zero for archived accounts. Recorded MRR is the sum of the latest effective subscription snapshots at the UTC day boundary. A missing historical snapshot is displayed as unavailable rather than zero. Difference equals current minus recorded MRR when history is available. The comparison is read-only and respects the existing cloud workspace scope. No historical events are fabricated or backfilled. Historical retention metrics still use recorded events only. Automatic subscription event capture is not implemented.

## Acceptance checks

- Changing the reporting period updates the priority counts and supporting evidence.
- Closing an unresolved item removes it from the selected-period priorities after refresh.
- Account and topic priorities reflect the documented formula.
- Local mode works without subscription history.
- Cloud Revenue displays matching, mismatched and missing account histories separately.
- Viewing reconciliation does not modify database records.
- Verify sign-in, workspace isolation and role restrictions again before hosted deployment.
