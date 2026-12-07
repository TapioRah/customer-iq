# UX design and iteration

**Primary flow:** Analyze → Ask AI (optional) → Action plan → Backlog. The user can explore the overview and core SaaS independently of this flow. Confirmation of fictional input is required before AI requests; users approve each proposed task.

| Observed issue / request | Design response | Validation |
|---|---|---|
| Agent button appeared to do nothing | Nonempty plan validation and local error/status message | Earlier live response produced proposals after fix. |
| Text clipped in narrow tables and inputs | Wider fields, feedback cards and responsive layout | Owner later reported controls worked; accessibility not comprehensively audited. |
| Sidebar inaccessible in a low-height window | Independent vertical scrolling | Implemented; verify at low viewport height. |
| Plain dashboard | Midnight blue palette, SVG charts, readable KPI cards | Local captures; chart labels describe data, and missing history is explicit. |
| Long AI page difficult to scan | Four focused sections and distinct visual hierarchy | Owner requested change and reported latest preview works. |

Accessibility design: semantic headings, visible focus, meaningful labels, live status messages, textual values and chart labels, responsive layouts. Colors supplement rather than replace text. No WCAG conformance claim; formal keyboard, contrast, screen-reader and zoom testing remain future evaluation work.

**Usability validation plan:** Ask a participant to find an onboarding issue, identify evidence, adjust a proposed task and return to it after refresh. Record completion, time, errors, assistance, qualitative friction and improvement ideas. Include desktop, mobile, keyboard and reduced viewport height. Use fictional data; no personal information.
