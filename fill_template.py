#!/usr/bin/env python3
"""Reference renderer for the Mithril Word templates.

Usage:  python fill_template.py TEMPLATE.docx DATA.json OUT.docx [--signature sig.png] [--allow-blank]
        python fill_template.py --tags TEMPLATE.docx

Tag syntax
  {{name}}                         text; a newline in the value becomes a line break
  {{#rows}}{{a}} | {{b}}{{/rows}}  table row repeated for each item of data["rows"]
  {{%signature_ceo}}               image; stays "Not signed" unless --signature is given
Paragraphs in the "Guidance" style are author hints and are removed.
Missing tags stop the run, so a document can never be issued with blank fields.
Needs python-docx. The production engine may be different; it must pass the same tests.
"""
import copy, json, re, sys
from docx import Document
from docx.shared import Cm
from docx.table import _Row
from docx.text.paragraph import Paragraph
from docx.oxml.ns import qn

TAG = re.compile(r"\{\{([%#/]?)(\w+)\}\}")


def roots(doc):
    yield doc.element.body
    for s in doc.sections:
        for part in (s.header, s.footer, s.first_page_header, s.first_page_footer):
            if not part.is_linked_to_previous:
                yield part._element


def tags(doc):
    """Return {'fields': [...], 'images': [...], 'loops': {name: [fields]}}."""
    out, loops, seen = {"fields": [], "images": []}, {}, set()
    for root in roots(doc):
        loop = None
        for t in root.iter(qn("w:t")):
            for kind, name in TAG.findall(t.text or ""):
                if kind == "#":
                    loop = name
                    loops.setdefault(name, [])
                elif kind == "/":
                    loop = None
                elif loop:
                    if name not in loops[loop]:
                        loops[loop].append(name)
                elif (kind, name) not in seen:
                    seen.add((kind, name))
                    out["images" if kind == "%" else "fields"].append(name)
    out["loops"] = loops
    return out


def set_text(run, text):
    """Write text into a run, keeping tabs and line breaks valid."""
    run.text = text  # python-docx maps \n to <w:br/> and \t to <w:tab/>


def fill_paragraph(p, ctx, missing, signature):
    for run in p.runs:
        if "{{" not in "".join(t.text or "" for t in run._r.iter(qn("w:t"))):
            continue
        text = run.text
        if "{{%signature_ceo}}" in text:
            if signature:
                run.text = ""
                run.add_picture(signature, width=Cm(4))
            else:
                run.text = "[Not signed: draft]"
            continue

        def sub(m):
            if m.group(1) in "#/" and m.group(1):
                return ""
            if m.group(2) not in ctx or ctx[m.group(2)] in (None, ""):
                missing.add(m.group(2))
                return m.group(0)
            return str(ctx[m.group(2)])

        set_text(run, TAG.sub(sub, text))


def render(template, data, out, signature=None, allow_blank=False):
    doc, missing = Document(template), set()
    for root in roots(doc):
        for p in list(root.iter(qn("w:p"))):
            style = p.find(qn("w:pPr") + "/" + qn("w:pStyle"))
            if style is not None and style.get(qn("w:val")) == "Guidance":
                p.getparent().remove(p)
        for tr in list(root.iter(qn("w:tr"))):
            m = re.search(r"\{\{#(\w+)\}\}", "".join(t.text or "" for t in tr.iter(qn("w:t"))))
            if not m:
                continue
            key = m.group(1)
            if key not in data:
                missing.add(key)
                continue
            # keep the template's alternate shading going down the repeated rows
            anchor = tr
            for i, item in enumerate(data[key]):
                new = copy.deepcopy(tr)
                anchor.addnext(new)
                anchor = new
                ctx = {**data, **{k: ("–" if v in (None, "") else v) for k, v in item.items()}}
                for p in new.iter(qn("w:p")):
                    fill_paragraph(Paragraph(p, doc), ctx, missing, signature)
                if i % 2:
                    for tc in new.iter(qn("w:tcPr")):
                        shd = tc.find(qn("w:shd"))
                        if shd is None:
                            shd = tc.makeelement(qn("w:shd"), {qn("w:val"): "clear", qn("w:color"): "auto"})
                            tc.find(qn("w:tcBorders")).addnext(shd)
                        shd.set(qn("w:fill"), "EDF2FF")
            tr.getparent().remove(tr)
        for p in list(root.iter(qn("w:p"))):
            fill_paragraph(Paragraph(p, doc), data, missing, signature)
    if missing and not allow_blank:
        raise SystemExit("Missing values: " + ", ".join(sorted(missing)))
    title = data.get("document_title")
    if title:
        doc.core_properties.title = str(title)
    doc.core_properties.comments = ""
    doc.save(out)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--tags"]:
        print(json.dumps(tags(Document(a[1])), indent=2))
        sys.exit()
    if len(a) < 3:
        sys.exit(__doc__)
    sig = a[a.index("--signature") + 1] if "--signature" in a else None
    render(a[0], json.load(open(a[1], encoding="utf-8")), a[2], sig, "--allow-blank" in a)
