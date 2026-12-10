#!/usr/bin/env python3
"""Check focused author and ordinary footnote contracts in smoke artifacts."""
import re
import shutil
import subprocess
import sys
from html.parser import HTMLParser
from pathlib import Path

root = Path(sys.argv[1])
failures = []

def check(condition, message):
    if not condition:
        failures.append(message)

def pdf_text(path):
    try:
        if shutil.which("pdftotext"):
            command = ["pdftotext", "-layout", str(path), "-"]
        elif shutil.which("mutool"):
            command = ["mutool", "draw", "-F", "txt", "-o", "-", str(path)]
        else:
            raise OSError("Neither pdftotext nor mutool is available")
        return subprocess.check_output(command, text=True, encoding="utf-8")
    except (OSError, subprocess.CalledProcessError) as exc:
        failures.append(f"{path}: {exc}")
        return ""

def pdf_case(path, notes, numbers):
    text = pdf_text(path)
    lines = re.findall(r"Author\(s\):[ \t]*(.+)", text)
    lines = [line.strip() for line in lines]
    check(lines == notes, f"{path}: author notes {lines!r}, expected {notes!r}")
    actual = re.findall(r"Ordinary footnote\.\s*(\d+)", text)
    check(actual == numbers, f"{path}: ordinary footnote marks {actual!r}, expected {numbers!r}")

for name, notes in [
    ("author-none", []),
    ("author-present", ["Ximera regression fixture"]),
    ("author-empty", []),
    ("author-noauthor", []),
]:
    pdf_case(root / f"{name}.pdf", notes, ["1"])
pdf_case(root / "author-book.pdf", ["Book Owner", "Ximera regression fixture", "Book Owner"], ["1", "2", "3", "4"])
pdf_case(root / "shared-default" / "author-book.pdf",
         ["Shared Course Author", "Ximera regression fixture", "Shared Course Author"],
         ["1", "2", "3", "4"])

class Document(HTMLParser):
    def __init__(self):
        super().__init__()
        self.authors = []
        self.footnote_labels = []
        self.footnote_ids = []
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "meta" and attrs.get("name") == "author":
            self.authors.append(attrs.get("content", ""))
        if tag == "button" and (attrs.get("aria-label") or "").startswith("Footnote "):
            self.footnote_labels.append(attrs["aria-label"])
        if tag == "span" and re.fullmatch(r"footnote[ivxlcdm]+", attrs.get("id") or ""):
            self.footnote_ids.append(attrs["id"])

for name, author in [
    ("author-none", ""),
    ("author-present", "Ximera regression fixture"),
    ("author-empty", ""),
    ("author-noauthor", "Suppressed Activity Author"),
]:
    path = root / "html" / f"{name}.html"
    try:
        markup = path.read_text(encoding="utf-8")
    except OSError as exc:
        failures.append(f"{path}: {exc}")
        continue
    doc = Document()
    doc.feed(markup)
    actual = [a.strip() for a in doc.authors]
    if author:
        check(actual == [author], f"{path}: unexpected author metadata {actual!r}")
    else:
        check(all(not a for a in actual), f"{path}: unexpected author metadata {actual!r}")
    check(doc.footnote_labels == ["Footnote 1"], f"{path}: unexpected footnote labels {doc.footnote_labels!r}")
    check(doc.footnote_ids == ["footnotei"], f"{path}: unexpected footnote IDs {doc.footnote_ids!r}")
    check("Author(s):" not in markup, f"{path}: unexpected PDF author note in HTML")

if failures:
    print("\n".join(f"FAIL: {message}" for message in failures))
    sys.exit(1)
print("PASS: author attribution, ordinary footnote numbering and HTML author/footnote assertions")
