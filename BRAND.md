# Mithril brand rules

There is one branding pack and no variants. `tokens.json` and `tokens.css` hold the values. If this file and a template disagree, stop and ask.

## Approved

**Colours**

| Use | Hex |
|---|---|
| Brand blue: headings, table headers, rules, page numbers | `004FFF` |
| Body text | `0A0A0A` |
| Secondary text | `6B7785` |
| Table borders | `C8D2E6` |
| Alternate table rows | `EDF2FF` |
| Section rows, total rows, callouts | `DCE6FF` |

Red, amber and green appear only where they carry meaning.

**Fonts.** Century Gothic for cover title, subtitle, H1, H2 and the header company name. Arial for body text and all tables.

**Cover.** White, with no header or footer. Colour logo about 6.6 cm wide at top left, thick blue rule, title 22 pt, subtitle 14 pt, document control table, "Approved for issue" with the CEO signature, and a grey 8 pt confidentiality line.

**Running header (page 2 on).** Blue mark and "Mithril Technologies" at left. "[Doc No.] Rev. X | [Document type]" at right in grey 8 pt. Blue rule under.

**Footer (page 2 on).** Blue rule above. "[Project] – Confidential" at left in grey 8 pt. "Page X of Y" at right in blue bold 8 pt.

**Offers.** Page 2 starts with "1. Offer letter", signed by the CEO. The document ends with "Signed for and on behalf of Mithril Technologies", name, title, date and company stamp line.

**Headings and tables.** H1 is 14 pt blue, numbered, with a thin blue rule. H2 is 11 pt blue. Table header is blue with white bold 9 pt text. Captions go under the table in blue bold 9 pt, for example "Table 2-1  Deliverables".

**Logo.** Keep the clear space. Do not recolour, stretch, rotate, add effects, change proportions or place it on a low-contrast background.

**Retired: do not use.** Full blue cover, blue header band, yellow accent, Calibri templates.

## Not in the approved pack (proposed here)

| Item | Why it was added |
|---|---|
| "Checked by" row on the cover | MTH-QMS-STD-001 requires three sign-off roles; the pack lists two |
| Short layout with no cover: status report, minutes, letter, checklist | A cover on a one-page document wastes a page |
| Status colours for good, watch and bad | Needed on screens; the pack gives no hex values |
| `5A6573` for grey text on tinted rows | `6B7785` on `EDF2FF` is 4.07:1, below the 4.5:1 accessibility minimum |

## Assets

| File | Use |
|---|---|
| `logo/mithril-logo-colour.svg` / `.png` | White backgrounds, covers |
| `logo/mithril-logo-white.svg` / `.png` | Brand-blue background only |
| `logo/mithril-mark-blue.svg` / `.png` | Document header, compact navigation |
| `logo/mithril-mark-white.svg` / `.png` | Mark on brand blue |
| `logo/app-icon-512.png` | App icon |

The logo files were redrawn from the logo inside an issued Mithril PDF, because no original vector was available. Replace them with the designer's files, under the same names, if Mithril has them.

**Fonts are not included.** Century Gothic is a licensed font. Do not put it in the repository or serve it as a web font without a licence. On screen use the font stack in `tokens.css`. For PDF output see `docs/05_DOCUMENT_ENGINE.md`.

**The CEO signature is not included, on purpose.** An image in a repository can be pasted onto anything. `docs/05_DOCUMENT_ENGINE.md` says how to store and apply it.
