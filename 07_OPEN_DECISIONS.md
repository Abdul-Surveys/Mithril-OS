# Decisions for the CEO

Build with the default until he decides. Keep each one as a setting.

| No. | Decision | Default used in this pack |
|---|---|---|
| 1 | Do all board members see all projects? | Yes, except restricted projects, where they must be added |
| 2 | Do all board members see contract values and payments? | Yes. Revenue shares and salaries are not in the tool |
| 3 | Do project leads see the financials of their own project? | Yes, own project only |
| 4 | Approve the gate sets marked "Proposed" (offers, field service, software, programmes, manufacturing, internal)? | Loaded, and labelled "Proposed" on screen. Only the study gates come from an issued standard |
| 5 | How will PDFs get Century Gothic? | Export on a computer that has the font, then upload. The alternative is a server licence |
| 6 | May the CEO signature stay in Word files sent to clients? | No, signed PDF only |
| 7 | Who may issue when the CEO is away? | Nobody. Issue waits for the CEO |
| 8 | Are the health limits right? | The proposed limits in `seed/health_rules.json` |
| 9 | One space for engineering and manufacturing, or two? | One, with a business-unit filter |
| 10 | Approve the additions to the branding pack? | Used as listed in `brand/BRAND.md` |
| 11 | Must data stay on Mithril's own server? | Follow the company OS hosting. Raise it if client contracts restrict location |
| 12 | How long are project records kept? | Nothing is deleted automatically |

**Known gaps**

- MTH-QMS-STD-001 sets the gates for studies only. It excludes commercial offers and field services.
- MTH-QMS-STD-003 (Commercial Terms) is Rev A, waiting for legal and Shari'ah review. Do not build its terms into the tool yet.
- Codes, leads and dates of current projects are not confirmed in the starter list.
