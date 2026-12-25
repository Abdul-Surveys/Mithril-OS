# Screens

`design/prototype.html` shows the intended layout and tone. Use the company OS components where they exist and apply `brand/tokens.css`. If the company OS has its own look, keep the module consistent with it and raise the difference in `DISCOVERY.md`.

## 1. Board view

Order on the page:

1. Decisions and approvals waiting for this user
2. Projects off track: the reason in one line, the recovery action, its owner and date
3. All projects as a table: code, name, client, lead, stage, health, forecast finish, slip
4. Next 30 days: gates, document issues, offer deadlines

Button: Create board report.

## 2. Project page

Header: code, name, client, lead, checker, stage and health. Tabs: Overview, Plan, Documents, Registers, Files, Team, Commercial (only if allowed), Activity.

Overview shows the gates as a row of steps with the current one open, its criteria and what is missing. Under it: health by dimension, each with its reason and numbers, then next actions and recent activity.

## 3. My work

Groups: Overdue, Today, This week, Waiting for my check, Waiting for others. Update status and log hours without leaving the page. This is the page to perfect on a phone.

## 4. Create document

1. Choose the type. Show only types that fit the project.
2. Review the filled fields. Missing ones come first. Each field shows where its value came from.
3. Preview the real PDF, not an imitation.
4. Save as Rev A and choose the checker.

## 5. Document page

Current revision, state, preview, history, comments, checklist and transmittals. The one main button is the next step for this user: Send for check, Accept check, or Approve and issue.

## 6. Approval (CEO)

Shows what is being approved: number, revision, client, checker, checklist result, open comments, change since the last revision and the full PDF. The CEO confirms with a second factor. No bulk approval.

## 7. Others

Offers list, registers, timesheet, capacity, commercial view, search, settings and the first-time import.

## Behaviour

- Every list, chart and form has designed states for loading, empty, no permission, error and offline. An empty page says what to do next.
- A status always has an icon and a word. Colour alone is not enough.
- Main actions use brand blue. Red is only for danger and off-track status.
- Text is at least 16 px in forms and 14 px in tables. Touch targets are at least 44 px.
- Tables turn into stacked rows on a phone, showing code, health and the next step first.
- Meets WCAG 2.2 AA: keyboard use, visible focus, labels, contrast, reduced motion.
- Use logical CSS properties (`margin-inline-start`) so Arabic works. Keep codes, numbers and English names left-to-right inside Arabic text.
- Dates look like 25 Dec 2026. Never 25/12/26.
- Confirm only actions that cannot be undone. Offer Undo for the rest.
- Messages say what happened and what to do: "The checker cannot be the person who prepared the document. Choose someone else."
