#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Typeset the paper to exactly four pages, in Chinese and English.

The LaTeX sources (`paper/main.tex`, `paper/main-zh.tex`) are the content; this
script renders them through headless Chromium so the page count can be tuned
without dropping a sentence.  Citations become author–date in the text, and the
bibliography stays at the end.

    python3 tools/make_paper_4p.py

Writes:
    paper/design-paper-4p.pdf       (English, 4 pages)
    paper/design-paper-4p-zh.pdf    (Chinese, 4 pages)
    paper/build-4p.html / build-4p-zh.html   (the HTML used, for the record)
"""

import html
import os
import re
import subprocess
import sys

from pypdf import PdfReader

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
PAPER = os.path.join(ROOT, "paper")

TARGET_PAGES = 4
MIN_FONT, MAX_FONT = 8.4, 11.8


# ------------------------------------------------------------------ .bib ----
def parse_bib(path):
    text = open(path, encoding="utf-8").read()
    entries = {}
    for match in re.finditer(r"@(\w+)\{([^,]+),(.*?)\n\}", text, re.S):
        kind, key, body = match.group(1), match.group(2).strip(), match.group(3)
        fields = {}
        for field in re.finditer(r"(\w+)\s*=\s*\{(.*?)\}\s*,?\s*\n", body, re.S):
            fields[field.group(1)] = " ".join(field.group(2).split())
        fields["_type"] = kind
        entries[key] = fields
    return entries


def cite(entry, locator=""):
    author = entry.get("author", "")
    surname = author.split(",")[0].strip() if "," in author else author.split()[-1] if author else ""
    year = entry.get("year", "")
    bits = [b for b in (surname, year) if b]
    text = " ".join(bits)
    if locator:
        text += ", " + locator
    return text


def bib_line(entry):
    author = entry.get("author", "")
    title = entry.get("title", "")
    year = entry.get("year", "")
    where = entry.get("location", "") or entry.get("address", "")
    publisher = entry.get("publisher", "")
    journal = entry.get("journal", entry.get("booktitle", ""))
    editor = entry.get("editor", "")
    parts = []
    if author:
        parts.append(author.rstrip(".") + ".")
    extra = entry.get("titleaddon", "")
    shown = f"{title} ({extra})" if extra else title
    parts.append(f"*{shown}*." if shown else "")
    if editor:
        parts.append(f"ed. {editor}.")
    if journal:
        parts.append(f"*{journal}*.")
    imprint = ", ".join([b for b in (where, publisher) if b])
    if imprint:
        parts.append(imprint + (f", {year}." if year else "."))
    elif year:
        parts.append(f"{year}.")
    return " ".join(p for p in parts if p)


# ----------------------------------------------------------------- .tex ----
def split_math(text):
    return text


def convert_inline(text, entries, used):
    text = text.replace("~", " ")

    def do_cite(m):
        locator = (m.group(1) or "").strip("[] ")
        key = m.group(2)
        if key not in used:
            used.append(key)
        return f' <span class="cite">({cite(entries.get(key, {}), locator)})</span>'

    def do_nocite(m):
        key = m.group(1)
        if key not in used:
            used.append(key)
        return ""

    text = re.sub(r"\\nocite\{([^}]+)\}", do_nocite, text)
    text = re.sub(r"\\autocite(?:\[([^\]]*)\])?\{([^}]+)\}", do_cite, text)
    text = re.sub(r"\\texttt\{([^}]*)\}", r'<code>\1</code>', text)
    text = re.sub(r"\\grade\{([^}]*)\}", r'<span class="grade">\1</span>', text)
    text = re.sub(r"\\(?:emph|textit)\{([^}]*)\}", r"<em>\1</em>", text)
    text = re.sub(r"\\textbf\{([^}]*)\}", r"<strong>\1</strong>", text)
    text = re.sub(r"\\url\{([^}]*)\}", r'<span class="url">\1</span>', text)
    text = (text.replace("\\%", "%").replace("\\_", "_").replace("\\&", "&")
                .replace("\\#", "#").replace("\\$", "$")
                .replace("\\,", "\u2009").replace("\\ ", " "))
    text = text.replace("---", "—").replace("--", "–")
    text = text.replace("``", "“").replace("''", "”")
    text = text.replace("`", "‘").replace("'", "’")
    text = re.sub(r"\\[a-zA-Z]+\*?(?:\[[^\]]*\])?\{([^}]*)\}", r"\1", text)
    text = re.sub(r"\\[a-zA-Z]+\*?", "", text)
    text = re.sub(r"[{}]", "", text)
    return " ".join(text.split())


def convert_tex(tex_path, entries, lang_marker=None):
    lang_marker = lang_marker or ["en"]
    src = open(tex_path, encoding="utf-8").read()
    body = src.split(r"\begin{document}", 1)[1].split(r"\end{document}", 1)[0]

    # title block
    title = re.search(r"\{\\LARGE\\bfseries ([^}]*)\}", body)
    subtitle = re.search(r"\{\\large ([^}]*)\}", body)
    author = re.search(r"\{\\normalsize ([^}]*)\}", body)
    link = re.search(r"\\url\{([^}]*)\}", body)

    used = []
    blocks = []

    body = re.sub(r"\\begin\{center\}.*?\\end\{center\}", "", body, flags=re.S)
    body = re.sub(r"\\vspace\{[^}]*\}", "", body)
    body = re.sub(r"\\maketitle", "", body)

    # figure
    def do_figure(m):
        caption = re.search(r"\\caption\{(.*?)\}\s*\\label", m.group(1), re.S)
        cap = convert_inline(caption.group(1), entries, used) if caption else ""
        return f'<figure><img src="schematic.png" alt=""><figcaption>{cap}</figcaption></figure>'

    body = re.sub(r"\\begin\{figure\}(.*?)\\end\{figure\}", do_figure, body, flags=re.S)

    # evidence table
    def do_table(_m):
        import csv
        rows = list(csv.reader(open(os.path.join(PAPER, "evidence.csv"), encoding="utf-8")))
        head, data = rows[0], rows[1:]
        out = ['<table class="evidence"><thead><tr>']
        for cell in head:
            out.append(f"<th>{html.escape(cell)}</th>")
        out.append("</tr></thead><tbody>")
        for row in data:
            out.append("<tr>" + "".join(f"<td>{html.escape(c)}</td>" for c in row) + "</tr>")
        out.append("</tbody></table>")
        out.append('<p class="tabcap">' + ("表一 · Table 1 — " if lang_marker[0] == "zh" else "Table 1 · 表一 — ")
                   + 'The evidence table: every historical claim the game leans on, its source and locator, '
                     'its grade (據 attested / 推斷 inferred / 設 dramatised), and the limit of what that evidence '
                     'can support.</p>')
        return "\n".join(out)

    body = re.sub(r"\\input\{evidence-table\.tex\}", do_table, body)
    body = re.sub(r"\\printbibliography(?:\[[^\]]*\])?", "@@BIB@@", body)

    body = "\n".join(line for line in body.splitlines() if not line.lstrip().startswith("%"))
    for chunk in re.split(r"\n\s*\n", body):
        chunk = chunk.strip()
        if not chunk or chunk in ("@@BIB@@",) and False:
            continue
        if chunk.startswith("\\section{"):
            name = re.search(r"\\section\{(.*?)\}", chunk, re.S).group(1)
            blocks.append(("h2", convert_inline(name, entries, used)))
        elif chunk.startswith("@@"):
            blocks.append(("bib", ""))
        elif chunk.startswith("<figure") or chunk.startswith("<table"):
            blocks.append(("raw", chunk))
        else:
            blocks.append(("p", convert_inline(chunk, entries, used)))

    bibliography = [(key, bib_line(entries.get(key, {}))) for key in used if key in entries]

    return {
        "title": convert_inline(title.group(1), entries, used) if title else "",
        "subtitle": convert_inline(subtitle.group(1), entries, used) if subtitle else "",
        "author": convert_inline(author.group(1), entries, used) if author else "",
        "link": link.group(1) if link else "",
        "blocks": blocks,
        "bib": bibliography,
    }


# ------------------------------------------------------------------ html ----
def render_html(doc, lang, font_pt, margins_mm):
    is_zh = lang == "zh"
    body_font = '"Songti SC", "STSong", "Noto Serif SC", serif' if is_zh else '"Times New Roman", "Georgia", serif'
    label_bib = "引用文獻" if is_zh else "Works Cited"
    parts = []
    parts.append(f"""<!DOCTYPE html>
<html lang="{'zh-Hant' if is_zh else 'en'}"><head><meta charset="utf-8">
<title>{html.escape(doc['title'])}</title>
<style>
  @page {{ size: A4; margin: {margins_mm}mm; }}
  html, body {{ margin: 0; padding: 0; }}
  body {{ font-family: {body_font}; font-size: {font_pt}pt; line-height: 1.42; color: #1a1a1a;
         text-align: justify; hyphens: auto; }}
  h1 {{ font-size: {font_pt * 2.1:.1f}pt; text-align: center; margin: 0 0 2pt; letter-spacing: .5px; }}
  .subtitle {{ text-align: center; font-size: {font_pt * 1.22:.1f}pt; margin: 0 0 3pt; color: #333; }}
  .byline {{ text-align: center; font-size: {font_pt * .95:.1f}pt; color: #333; margin: 0 0 1pt; }}
  .link {{ text-align: center; font-size: {font_pt * .85:.1f}pt; color: #555; margin: 0 0 8pt; }}
  h2 {{ font-size: {font_pt * 1.16:.1f}pt; margin: {font_pt * .9:.1f}pt 0 {font_pt * .35:.1f}pt;
        font-weight: 700; }}
  p {{ margin: 0 0 {font_pt * .42:.1f}pt; }}
  code {{ font-family: "SF Mono", Menlo, monospace; font-size: {font_pt * .88:.1f}pt; }}
  .grade {{ font-family: "DM Sans", "Helvetica Neue", sans-serif; font-size: {font_pt * .95:.1f}pt; }}
  .cite {{ color: #333; }}
  .url {{ font-family: "SF Mono", Menlo, monospace; font-size: {font_pt * .85:.1f}pt; }}
  figure {{ margin: {font_pt * .6:.1f}pt 0; page-break-inside: avoid; text-align: center; }}
  figure img {{ width: 82%; max-width: 100%; }}
  figcaption {{ font-size: {font_pt * .82:.1f}pt; color: #333; text-align: left; margin-top: 2pt; }}
  table.evidence {{ width: 100%; border-collapse: collapse; font-size: {font_pt * .70:.1f}pt;
                    line-height: 1.28; margin: 2pt 0 3pt; }}
  table.evidence th, table.evidence td {{ border: .4pt solid #888; padding: 1.6pt 2.4pt;
                    vertical-align: top; text-align: left; }}
  table.evidence th {{ background: #f1ead9; }}
  .tabcap {{ font-size: {font_pt * .78:.1f}pt; color: #333; margin: 0 0 {font_pt * .5:.1f}pt; }}
  .bib h2 {{ margin-top: {font_pt * .9:.1f}pt; }}
  .bib ol {{ margin: 0; padding-left: 1.1em; }}
  .bib li {{ font-size: {font_pt * .84:.1f}pt; line-height: 1.32; margin-bottom: 1.6pt; text-align: left; }}
</style></head><body>""")
    parts.append(f'<h1>{doc["title"]}</h1>')
    if doc["subtitle"]:
        parts.append(f'<div class="subtitle">{doc["subtitle"]}</div>')
    if doc["author"]:
        parts.append(f'<div class="byline">{doc["author"]}</div>')
    if doc["link"]:
        parts.append(f'<div class="link"><span class="url">{doc["link"]}</span></div>')

    for kind, value in doc["blocks"]:
        if kind == "h2":
            parts.append(f"<h2>{value}</h2>")
        elif kind == "p":
            parts.append(f"<p>{value}</p>")
        elif kind == "raw":
            parts.append(value)
        elif kind == "bib":
            parts.append('<div class="bib"><h2>%s</h2><ol>' % label_bib)
            for _key, line in doc["bib"]:
                parts.append(f"<li>{line}</li>")
            parts.append("</ol></div>")
    parts.append("</body></html>")
    return "\n".join(parts)


def pages_of(pdf_path):
    return len(PdfReader(pdf_path).pages)


def build(tex_name, out_name, lang):
    entries = parse_bib(os.path.join(PAPER, "references.bib"))
    doc = convert_tex(os.path.join(PAPER, tex_name), entries, [lang])
    html_path = os.path.join(PAPER, f"build-4p{'-zh' if lang == 'zh' else ''}.html")
    pdf_path = os.path.join(PAPER, out_name)

    font, margins = (10.0, 16.0)
    best = None
    for attempt in range(24):
        html_doc = render_html(doc, lang, font, margins)
        open(html_path, "w", encoding="utf-8").write(html_doc)
        subprocess.run(["node", os.path.join(HERE, "print_pdf.mjs"), html_path, pdf_path], check=True)
        pages = pages_of(pdf_path)
        print(f"  {lang} · font {font:.1f}pt · margins {margins:.0f}mm → {pages} pages")
        if pages == TARGET_PAGES:
            best = (font, margins, pages)
            break
        if pages > TARGET_PAGES:
            if font > MIN_FONT:
                font = round(font - 0.15, 2)
            elif margins > 12:
                margins -= 1.0
            else:
                break
        else:
            if font < MAX_FONT:
                font = round(font + 0.1, 2)
            else:
                break
    if best is not None:
        # use the room we have: grow until it would spill onto a fifth page
        grown = (best[0], best[1], best[2])
        for _ in range(10):
            trial = round(grown[0] + 0.15, 2)
            if trial > MAX_FONT:
                break
            html_doc = render_html(doc, lang, trial, grown[1])
            open(html_path, "w", encoding="utf-8").write(html_doc)
            subprocess.run(["node", os.path.join(HERE, "print_pdf.mjs"), html_path, pdf_path], check=True)
            pages = pages_of(pdf_path)
            print(f"  {lang} · font {trial:.2f}pt → {pages} pages")
            if pages == TARGET_PAGES:
                grown = (trial, grown[1], pages)
            else:
                break
        best = grown

    # the last attempt may have been the one that spilled: write the good one
    html_doc = render_html(doc, lang, best[0], best[1])
    open(html_path, "w", encoding="utf-8").write(html_doc)
    subprocess.run(["node", os.path.join(HERE, "print_pdf.mjs"), html_path, pdf_path], check=True)
    print(f"  final: {best[0]:.2f}pt / {best[1]:.0f}mm → {pages_of(pdf_path)} pages")
    print(f"{out_name}: {best[2]} pages at {best[0]}pt / {best[1]:.0f}mm")
    return best


def main() -> int:
    print("English:")
    build("main.tex", "design-paper-4p.pdf", "en")
    print("Chinese:")
    build("main-zh.tex", "design-paper-4p-zh.pdf", "zh")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
