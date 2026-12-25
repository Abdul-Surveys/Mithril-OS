# Product specification

## Users

| User | Main question | Home page |
|---|---|---|
| CEO | What needs my decision or signature today? | Board view with approvals |
| Board member | Are our projects healthy, and what must we decide? | Board view |
| Project lead (often a partner) | Will my project finish on time, on hours, at the right quality? | Project page |
| Engineer or specialist | What do I do today? | My work |
| Independent checker | What is waiting for my check? | My work, checks tab |
| Business development | Which offers are due, and what follow-ups are open? | Offers list |
| Finance | Which milestones can be invoiced, and what is unpaid? | Commercial view |
| Freelancer or outside partner | What is my task and where are my files? | My work, own projects only |

Mithril works as partner-engineers who lead projects, plus employees and freelancers. One person can hold different roles on different projects.

## Requirements

**M** = must have for first release. **S** = should have, second release. **C** = could have, later.

### Portfolio and board

| ID | Requirement | |
|---|---|---|
| PF-01 | Show every project the user may see, with stage, lead, health, forecast finish, slip and next gate | M |
| PF-02 | Lead with exceptions: projects off track, overdue gates, decisions needed. Healthy projects come after | M |
| PF-03 | Filter by business unit, client, type, lead, stage and health; save a filter as a view | M |
| PF-04 | Board decision list: question, recommendation, options, due date, each member's position, final decision | M |
| PF-05 | Create the monthly board report from live data with the BRD template | M |
| PF-06 | Programmes roll up child projects and show the worst child, not an average | S |
| PF-07 | Capacity: assigned hours against available hours per person per week, 12 weeks ahead | S |
| PF-08 | Compare scenarios: move a project or a person and see the effect before saving | C |

### Projects and gates

| ID | Requirement | |
|---|---|---|
| PR-01 | Create a project in under three minutes: name, client, type, lead, dates. The type sets gates, folders, registers and default documents | M |
| PR-02 | Project page shows health with reasons, current gate, next actions, documents, registers, team and recent activity | M |
| PR-03 | Gates follow `seed/gate_templates.json`. A gate opens only when the one before it has passed | M |
| PR-04 | Each gate criterion is met with evidence, or waived in writing by the gate's approver | M |
| PR-05 | A gate decision is pass, pass with conditions, or return, always with a reason. Conditions become actions with owners and dates | M |
| PR-06 | A study cannot pass G1 without a named checker who is not the lead | M |
| PR-07 | The baseline locks at G1, or at the first gate after planning for other types. It then changes only through an approved scope change | M |
| PR-08 | A gate template change applies to new projects only | M |
| PR-09 | Close-out needs plan against actual, client feedback, lessons and follow-on work | S |

### Work

| ID | Requirement | |
|---|---|---|
| WK-01 | Tasks, milestones and deliverables with one owner, dates, priority, hours and status | M |
| WK-02 | List, board and timeline views of the same data | M |
| WK-03 | Dependencies with critical path; moving a task shows what else moves before saving. Refuse circular links | S |
| WK-04 | "My work": overdue, today, this week, waiting for my check, waiting for others | M |
| WK-05 | "Blocked" needs a reason and tells the project lead | M |
| WK-06 | Weekly timesheet by project and task; the lead approves; nobody approves their own | M |
| WK-07 | Comments with @mentions on tasks, documents, gates and register items | M |
| WK-08 | Task templates by project type | S |

### Registers

| ID | Requirement | |
|---|---|---|
| RG-01 | The ten registers in `seed/register_types.json`, with stable IDs such as DEP-01 | M |
| RG-02 | An assumption labelled [IN] offers to create the linked client data request | M |
| RG-03 | Changing an assumption lists every document that cites its ID | S |
| RG-04 | Review comments block G3 until closed or left open with a reason | M |
| RG-05 | Import and export with `templates/excel/MTH-TPL-PRG_Project_Registers.xlsx`. Show a preview and row errors before saving | S |
| RG-06 | Predictions remind the owner at the check date, compare the result, and create a corrective action if the gap is above the stated uncertainty | S |

### Documents and files

| ID | Requirement | |
|---|---|---|
| DC-01 | Create a document from a template, filled from project data. Full rules in `05_DOCUMENT_ENGINE.md` | M |
| DC-02 | Give the next document number automatically, with no gaps caused by failures and no duplicates under load | M |
| DC-03 | Controlled documents move through draft, check, CEO approval, issued. Internal ones are published by the lead. Both are locked after issue | M |
| DC-04 | Project folders created from the type; uploads with versions, preview and full-text search | M |
| DC-05 | Transmittal record for each issue: what, to whom, when, by whom | M |
| DC-06 | Document register: every document, current revision, state and date; export to Excel | M |
| DC-07 | Issue checklist completed on screen, stored with the revision | M |
| DC-08 | Mark on screen and in the file any copy that is draft or superseded | M |

### Commercial (restricted)

| ID | Requirement | |
|---|---|---|
| CM-01 | Contract value, approved changes, payment milestones, invoices, receipts and costs | S |
| CM-02 | A passed gate marks its linked payment milestone "ready to invoice" and tells finance | S |
| CM-03 | Keep each currency separate. A combined total shows the exchange rate, its date and its source | S |
| CM-04 | **Never calculate interest or a late-payment percentage on a debt.** This is company policy. Late payment is followed up through reminders only | M |
| CM-05 | Reminder steps are configurable. Do not load terms from MTH-QMS-STD-003 until it is approved | S |

### Reporting, notifications and search

| ID | Requirement | |
|---|---|---|
| RP-01 | Health is calculated from `seed/health_rules.json`; each status shows the rule and the numbers behind it | M |
| RP-02 | A lead may override health with a written reason. The page shows both the calculated and the overridden status | M |
| RP-03 | Status report (PSR) filled from live data; the lead edits the text and publishes | M |
| RP-04 | Quality measures from MTH-QMS-STD-001: client comments, on-time issue, hours against budget, open inputs after issue, check findings, prediction accuracy, follow-on conversion, client feedback | S |
| NT-01 | Tell people in the app and by email about work assigned, mentions, checks, approvals, gates and overdue items. One daily digest by default | M |
| NT-02 | Emails carry a link, never an approve button. Decisions are made in the app after login | M |
| SR-01 | One search across projects, tasks, documents and registers, limited to what the user may see | M |
| AU-01 | Audit log of every change to status, approval, permission, baseline and money: who, when, before, after | M |

### AI help (later, off by default)

| ID | Requirement | |
|---|---|---|
| AI-01 | Draft a status summary, minutes or task list from data the user can already see. Mark it as a draft and show its sources | C |
| AI-02 | Point out stale text, blank fields, or numbers that differ between documents before a check | C |
| AI-03 | AI never approves, signs, passes a gate, changes a baseline or contacts a client | M |

## Quality targets (proposed)

| Area | Target |
|---|---|
| Speed | Pages usable in 2 s and server reads under 300 ms at the 95th percentile, with 500 projects, 50,000 tasks and 50 users at once |
| Weak connections | Works on a slow mobile link; unsent form text is kept and can be retried |
| Editing at the same time | A stale save is refused and shows the other person's change |
| Files | Resumable upload to at least 200 MB; type check and virus scan before others can open it |
| Recovery | Daily backup, restore tested, at most 24 hours of data lost |
| Dates | Stored in UTC, shown in Africa/Cairo by default; the week start is a setting |

## Not in scope

Accounting, payroll, the partners' revenue-share calculation, a client portal, live chat, and replacing SAP or any client system.
