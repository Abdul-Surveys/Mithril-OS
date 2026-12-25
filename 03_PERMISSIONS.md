# Permissions

Access is the user's company role plus their role on each project. No role gives access by default: if a rule is not written here, refuse.

## Company roles

| Action | CEO | Board | Finance | BD | Employee | External |
|---|---|---|---|---|---|---|
| See the project list | All | All | All | Offers and own | Own projects and non-restricted titles | Own projects |
| Open a normal project | Yes | Yes | Commercial part | Offers and own | Own projects | Own projects |
| Open a restricted project | Yes | If added | If added | If added | If added | If added |
| See financials | Yes | Yes (decision 2) | Yes | Offers they work on | No | No |
| Create a project | Yes | Yes | No | Offers | No | No |
| Add a board decision | Yes | Yes | No | No | No | No |
| Record the final board decision | Yes | No | No | No | No | No |
| Approve a document for issue | **Yes** | No | No | No | No | No |
| See the audit log | Yes | Projects they lead | No | No | No | No |
| Change templates, gates, health limits | Yes | No | No | No | No | No |

A system administrator manages accounts and settings. That role does **not** give access to project content, financials, or the signature.

## Project roles

| Action | Lead | Engineer | Checker | BD | Controller | Viewer |
|---|---|---|---|---|---|---|
| Edit project data and plan | Yes | No | No | No | Dates and folders | No |
| Manage the team | Yes | No | No | No | No | No |
| Create and edit tasks | All | Own, and new ones | Own | Own | Own | No |
| Add register items | Yes | Yes | Yes | Yes | Yes | No |
| Close a review comment | Respond only | Respond only | **Yes** | No | No | No |
| Create a document draft | Yes | Yes | Yes | Offers | Yes | No |
| Check a document | No, if they prepared it | No | **Yes** | No | No | No |
| Publish an internal document | Yes | No | No | No | No | No |
| Submit a gate | Yes | No | No | No | No | No |
| Approve timesheets | Yes, not own | No | No | No | No | No |
| See project financials | Yes (decision 3) | No | No | If given | No | No |

## Fixed rules

1. The preparer, checker and approver of a document are three separate actions. The checker is never the preparer.
2. Only the CEO approves a controlled document for issue. The project lead publishes internal ones (routes are in `05_DOCUMENT_ENGINE.md`). If the CEO prepared the document, another person still checks it. Delegation needs a written, dated entry with an end date. The CEO's signature image is never used for a delegate.
3. An external user sees only projects they are on, until their end date. They cannot see the client list, other people's hours or any money.
4. A user who loses access loses it at once: open sessions, file links, search results and email digests included.
5. File links are short-lived and checked against the user at each request.
6. A person without access gets "not found", not "not allowed", so that restricted project names do not leak.
7. Counts, totals, exports, autocomplete and created documents follow the same rules. A report made by someone without financial access leaves the commercial section out.
8. A sign-in with a second factor is required for the CEO, board, finance and administrators.

## Tests required

For each endpoint, test every role in the tables above, plus: no login, a former member, an expired external user, a member of a different project, and a guessed ID. A missing test blocks release.
