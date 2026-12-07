# Product evolution · from customer analytics to AI-supported decisions

This retrospective uses preserved screenshots, not generated substitutes. Local interface captures are explicitly distinguished from evidence of live inference. No external usability study or customer validation is implied.

## 01 · Core Customer IQ / Tapio SaaS (v1.0)

**Objective:** Bring customer records, feedback, survey responses and recurring-revenue metrics into a single workspace. The early dashboard established data definitions and operational flows before adding AI. The authenticated mode and browser-local demo were intentionally separated.

![Original light dashboard](../screenshots/01-original-dashboard.png)

[Original analytics](../screenshots/01-original-analytics.png) · [Original sign-in screen](../screenshots/01-original-sign-in.png)

Source: archived December 5 project screenshot pack, locally rendered synthetic demo; sign-in screen does not prove authentication.

## 02 · Live AI analysis and question answering (v1.1)

**Objective:** Move beyond rule-based priority scores to model-assisted review. The first deployment returned a generic error; the model was switched to Llama 3.3 70B Fast. The successful example identified onboarding, support and pricing, but classified mixed feedback as neutral. This exposed a quality improvement opportunity.

![First successful live AI analysis](../screenshots/02-first-live-ai.png)

![Live Ask AI answer with evidence and limitations](../screenshots/03-ask-ai-live.png)

Source: owner screenshots of live preview tests, December 7. A single example is not a benchmark.

## 03 · Human-supervised action workflow

**Objective:** Translate evidence into editable proposals rather than just a text answer. During testing the endpoint returned HTTP 200 with an empty task list. The structured response was changed to require a primary action; the server rejects an empty plan and the UI presents errors near the initiating control. The next live example produced three proposals.

![Live task proposal workflow](../screenshots/04-action-agent-live.png)

![Human approval and backlog](../screenshots/05-human-approval-live.png)

![Accepted task after refresh](../screenshots/06-persistence-live.png)

Source: owner screenshots of live preview. Persistence was observed in the same browser and origin. Approval is not automatic execution.

## 04 · Workflow refinement (v1.2)

**Objective:** Improve task management and feedback quality. The release added editable approved tasks, status values, browser-tab draft persistence, clearer errors and an explicit mixed-versus-neutral instruction. These are implementation decisions, not proven accuracy improvements.

## 05 · Midnight Dashboard (v1.3)

**Objective:** Improve visual hierarchy, chart legibility and navigation. The owner requested a modern dark theme and independently scrollable navigation. The combined update added responsive KPI cards, line/donut charts and task summaries. Missing revenue history remains explicitly unavailable; current MRR by account is shown instead.

![Early dark theme design iteration](../screenshots/07-midnight-theme-preview.png)

![Combined dashboard revision](../screenshots/08-dashboard-v13.png)

Source: preserved local screenshot captures of design iterations using synthetic records. The early dark theme was an intermediate design, not a separately installed owner release.

## 06 · Focused AI workspace (v1.3.1)

**Objective:** Reduce the cognitive load of a single long page. The owner reported that the AI Intelligence view was visually difficult to read. Four focused views (Analyze, Ask AI, Action plan, Backlog), a clearer confirmation area, evidence cards and readable labels address the reported friction.

![Focused Analyze view](../screenshots/09-ai-analyze-v131.png)

![Focused Action plan view](../screenshots/10-ai-action-plan-v131.png)

Source: local UI tests with simulated AI responses, not new live-model evidence. The owner subsequently reported that the latest preview features and controls worked, but did not test sign-in.

## 07 · Release candidate v2.0

The release package consolidates the latest known implementation, documentation and rollback-aware deployment instructions. It does not claim that the canonical cutover or cloud login has already succeeded. The technical scope remains an independent synthetic-data portfolio prototype. Next: verify login and role isolation, publish from the existing repository, test the canonical origin, and measure usability and AI quality.
