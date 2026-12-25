# Mithril project module: instructions for the coding agent

Read this file first, then the files in `docs/` in number order.

## Mission

Build the project management module **inside Mithril's existing company OS**. The CEO, board members and employees use it to follow every project, do their work, and create project documents in Mithril's branding, with a clear record of who checked and approved each one.

It succeeds when:

1. A board member knows within one minute which projects need attention and why.
2. An employee opens one page and knows what to do today.
3. A project lead creates a correct, branded, numbered document in under five minutes.
4. Nothing reaches a client without a named checker and the CEO's approval.

## Step 0: inspect before you build

The author of this pack had **no access to the company OS code**. Nothing here states its stack, because it is not known. Before writing any feature code, inspect the repository and write `docs/pm/DISCOVERY.md` covering:

- languages, frameworks, database, hosting, background jobs, file storage, email
- how login, users, roles and permissions work now
- existing tables for users, clients, files, tasks, finance and notifications
- shared UI components, navigation, routing and design tokens
- test setup, CI, migrations and backups
- what already overlaps with this module, and for each item: reuse, extend or replace
- where this pack conflicts with what you found, and what you propose

Then stop and show the CEO the discovery note and your plan. Do not start phase 1 until he agrees.

If the company OS is not in the repository you were given, say so and stop. Do not create a separate application.

## Rules

1. **Reuse the host.** Use its login, users, clients, files, navigation and components. Add no second login and no second user table.
2. **Follow the host's stack.** `docs/02_DATA_MODEL.sql` is a reference for meaning and rules, not a demand for PostgreSQL.
3. **Permissions are enforced on the server**, on every read, write, search, export, count and file link. Hiding a button is not access control.
4. **Issued documents never change.** A correction is a new revision.
5. **People approve; software does not.** No code path, scheduled job or AI feature may pass a gate, approve or sign a document, or send anything to a client by itself.
6. **Unknown is a status.** Missing data shows as Unknown, never as green or zero. No blended health percentage.
7. **Rules live in configuration.** Load gates, registers, health limits and document types from `seed/`. Do not hard-code them.
8. **Never invent business data.** `CONFIRM` in a seed file means ask the user in the import screen.
9. **Plain English** in every label and message. Many users do not have English as a first language. Build for Arabic and right-to-left from the start, even if English ships first.
10. **Do not weaken a test to make it pass.** Report a failure as a failure.
11. **No client data in prompts to outside AI services,** and no production data in development.
12. **Small changes.** One task per pull request, about 400 changed lines at most.

## Risk tiers (from Mithril's software governance framework)

| Tier | In this module | Needs |
|---|---|---|
| T1 | Permissions, approvals, signature, issue lock, audit log, database migrations on real data | Tests written first, 90% line coverage, 80% mutation score, CEO or named expert sign-off |
| T2 | Finance figures, document creation, timesheets, notifications, imports | All automated checks and one human reviewer |
| T3 | Layout, filters, dashboards | Automated checks, light review |

A new dependency, a permission change or a CI change is reviewed as T1. Record the module-to-tier map in `GOVERNANCE.md` in the host repository.

## What is in this pack

| Path | Content |
|---|---|
| `docs/01_PRODUCT_SPEC.md` | Requirements with IDs |
| `docs/02_DATA_MODEL.sql` | Reference schema; loads cleanly on PostgreSQL 16 |
| `docs/03_PERMISSIONS.md` | Who sees and does what |
| `docs/04_SCREENS.md` | Screens, behaviour, accessibility |
| `docs/05_DOCUMENT_ENGINE.md` | Creating, checking, signing and issuing documents |
| `docs/06_BUILD_PLAN.md` | Phases and acceptance tests |
| `docs/07_OPEN_DECISIONS.md` | Decisions for the CEO, with the default to use |
| `brand/` | Brand rules, tokens, logos |
| `templates/` | Word, Excel, PowerPoint and email templates, `manifest.json`, sample data |
| `seed/` | Gates, registers, document types, health limits, people, starter projects |
| `design/prototype.html` | Clickable reference for layout and tone, with invented data |
| `tools/fill_template.py` | Working reference for filling the Word templates |

**If files disagree,** the order is: the CEO's latest instruction, issued Mithril standards, this file, `docs/`, then `design/`.

## Done means

- The acceptance tests of the phase pass, and you show the output.
- Permission tests cover every role against every endpoint you added.
- Screens work at 360 px and 1440 px, by keyboard, and with no serious accessibility findings.
- Migrations run forward and back on a copy of the database.
- You list what you did not do and anything you are unsure about.
