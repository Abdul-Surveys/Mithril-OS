# Document engine

This part gives Mithril the most value and carries the most risk. Build it with tests first.

## Templates

`templates/manifest.json` lists each template with every field, table loop and image tag it needs. Use it to build the form and to check that the data is complete.

| Tag | Meaning |
|---|---|
| `{{name}}` | Text. A line break in the value becomes a line break in Word |
| `{{#rows}}…{{/rows}}` | Repeats the table row |
| `{{%signature_ceo}}` | Signature image, only at issue |
| Paragraph style `Guidance` | Hint for the author, removed from the output |

`tools/fill_template.py` is a working reference in Python. It was run on all Word templates with the data in `templates/sample-data/`. In a JavaScript stack, `docxtemplater` with `{{` `}}` delimiters uses similar tags, but this was **not** tested here. Check its image module and licence before choosing it.

The PowerPoint and Excel templates use plain `{{name}}` tags. In PowerPoint the document number and project tags sit in the slide layout. In Excel, fill cells and keep every formula. Never replace a formula with its result.

## Create

1. Reserve the number in one database transaction: `MTH-[project]-[client]-[type]-[seq]`. For internal documents leave out the client part, or keep existing numbers such as MTH-QMS-STD-001.
2. Collect the data. Each value keeps its source: project, register, plan or typed by a person.
3. Refuse to create a final file with missing fields. A draft may have them, shown in the list of missing fields.
4. Fill the template and treat all values as plain text. A value containing `{{`, XML or a formula must appear as typed and never run. Prefix spreadsheet text that starts with `=`, `+`, `-` or `@`.
5. Make the PDF, then store both files with their SHA-256.
6. Update the contents page before making the PDF (MSR and STD). The template marks it for update; a server converter does not always do this by itself, so test it.

## Two routes

| Route | Used for | Rule |
|---|---|---|
| Controlled | Everything sent to a client, plus charter, board report, close-out report and company standards | Separate checker, then CEO approval |
| Internal | Status report, minutes and checklist kept inside Mithril | The project lead publishes. The file is then locked |

`seed/document_types.json` gives the default route for each type. Sending an internal document to a client moves it to the controlled route first. A user can make the route stricter, never looser.

## States (controlled route)

| From | To | Who | Condition |
|---|---|---|---|
| Draft | In check | Preparer | Checker named, no missing fields |
| In check | Draft | Checker | Returned with comments |
| In check | Checked | Checker | Checklist complete; comments closed or left open with a reason |
| Checked | In approval | Lead | Gate criteria ready |
| In approval | Draft | CEO | Returned with a reason |
| In approval | Issued | CEO | Second factor confirmed, content hash equal to the checked version |
| Issued | Superseded | System | A newer revision is issued |
| Issued | Withdrawn | CEO | Reason recorded |

Any change to the file after the check cancels the check and the approval.

## Revisions

- A, B, C are drafts, or a review issue where the contract asks for one. 0 is the first final issue. 1, 2 and later follow client comments.
- If the purchase order sets another path, the project setting follows the order.
- The date on the document is the real issue date, set by the system at issue.
- Each reissue needs a change note and a new row in the revision history.

## CEO signature

- The image is **not** in this pack. The CEO uploads it once in Settings.
- Store it encrypted, away from normal files. No API, page or administrator can download it.
- It is applied only by the issue step, on the server, after the CEO's own second-factor approval of that exact revision.
- Drafts print "[Not signed: draft]".
- A client receives the signed PDF. The editable Word file sent to a client holds no signature image unless the CEO allows it for that issue (decision 6).
- Record the approver, time, revision and content hash. This is an internal control. It is not a certified electronic signature, so do not describe it as one.

## Fonts

Headings use Century Gothic, a licensed font that is not in this pack. A server without it will substitute another font, and MTH-QMS-STD-001 requires Century Gothic and Arial in the issued PDF.

Before an issue, read the embedded fonts from the PDF. If either is missing, block the issue and say why. Offer the manual route: download the Word file, export the PDF on a computer with the fonts, upload it, and run the same check. See decision 5.

## Tests required

1. All 11 Word templates fill from `sample-data` with no `{{` left and open in Word without a repair message.
2. A missing field blocks the final file and names the field.
3. 100 parallel requests give 100 different numbers.
4. The checker cannot be the preparer. A non-CEO cannot issue, including by calling the API directly.
5. Changing one character after the check cancels the approval.
6. An issued revision cannot be edited or deleted by any role, or directly in the database.
7. A 200-row table, a very long title and Arabic text render correctly.
8. A picture comparison of each template's first two pages catches layout changes.
9. No endpoint returns the signature image.
