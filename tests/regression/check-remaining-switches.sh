#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-remaining-switches.XXXXXXXX)"
echo "Remaining-switch test outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
pdf() {
  local doc="$1"
  if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error "$doc.tex" > pdf.txt 2>&1; then
    tail -n 80 pdf.txt; exit 1
  fi
}
html() {
  local doc="$1"
  mkdir html
  cp ./*.tex html/
  for aux in ./*.oc ./*.ids ./xmPreamble.tex ./xmPrintstyle.sty; do
    if [ -f "$aux" ]; then cp "$aux" html/; fi
  done
  (
    cd html
    if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1; then
      tail -n 80 html.txt; exit 1
    fi
  )
}
for case in default legacy override; do
  mkdir "$out/book-$case"
  (
    cd "$out/book-$case"
    cp "$root/tests/regression/feature-fixtures/remaining-book.tex" "$root/tests/regression/feature-fixtures/remaining-child.tex" .
    if [ "$case" != default ]; then
      sed -i 's/\\documentclass{xourse}/\\documentclass[notoc,nonewpage,handout]{xourse}/' remaining-book.tex
    fi
    if [ "$case" = legacy ]; then
      printf '%s\n' '\def\fixtureLegacyHidden{1}' > xmPreamble.tex
    fi
    if [ "$case" = override ]; then
      printf '%s\n' '\xmShowXourseTOCtrue\xmBreakAfterActivitytrue\xmShowPracticePathstrue' > xmPrintstyle.sty
    fi
    pdf remaining-book
    grep -q REMAINING-BOOK-COMPLETE pdf.txt
    if [ "$case" = default ]; then
      html remaining-book
      python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
class Cards(HTMLParser):
    def __init__(self):
        super().__init__()
        self.cards = []
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        classes = attrs.get("class", "").split()
        if tag == "a" and {"activity", "card"}.issubset(classes):
            self.cards.append("practice" in classes)
p = Cards()
p.feed(Path("html/remaining-book.html").read_text(encoding="utf-8"))
if p.cards != [False, True]:
    raise SystemExit(f"Unexpected HTML activity/practice cards: {p.cards!r}")
print("PASS: HTML inclusion cards independent of print switches")
PY
    fi
    echo "PASS: book-$case"
  )
done
for case in default no-printstyle legacy-review; do
  mkdir "$out/activity-$case"
  (
    cd "$out/activity-$case"
    cp "$root/tests/regression/feature-fixtures/remaining-activity.tex" .
    printf '%s\n' '\typeout{REMAINING-PRINTSTYLE-LOADED}' > xmPrintstyle.sty
    if [ "$case" = no-printstyle ]; then
      printf '%s\n' '\xmLoadPrintstylefalse\xmUseExpandableHintsfalse' > xmPreamble.tex
    elif [ "$case" = legacy-review ]; then
      printf '%s\n' '\xmLoadPrintstylefalse' > xmPreamble.tex
      { printf '%s\n' '\def\xmPrintHtmlOnlyAlsoInPdf{1}\def\fixtureLegacyReview{1}\def\xmNotHintAsExpandable{1}'; cat remaining-activity.tex; } > remaining-activity.tmp
      mv remaining-activity.tmp remaining-activity.tex
    fi
    pdf remaining-activity
    grep -q REMAINING-ACTIVITY-COMPLETE pdf.txt
    grep -q StoredOutcomeMarker remaining-activity.oc
    if [ "$case" = default ]; then
      grep -q REMAINING-PRINTSTYLE-LOADED pdf.txt
    elif grep -q REMAINING-PRINTSTYLE-LOADED pdf.txt; then
      echo "Unexpected printstyle load"; exit 1
    fi
    python3 - <<'PY'
import re, shutil, subprocess
if shutil.which("pdftotext"):
    cmd = ["pdftotext", "remaining-activity.pdf", "-"]
elif shutil.which("mutool"):
    cmd = ["mutool", "draw", "-F", "txt", "-o", "-", "remaining-activity.pdf"]
else:
    raise SystemExit("PDF text extractor not available")
raw = subprocess.check_output(cmd, text=True, encoding="utf-8")
# These synthetic marker words contain no intentional hyphens. TeX may
# hyphenate them at a line break, depending on line width.
# Normalize only alphabetic line-break hyphenation in this marker probe;
# leave the raw extraction available in diagnostics and the matrix untouched.
s = "".join(re.sub(r"(?<=[A-Za-z])[-\u00ad\u2010][ \t]*\r?\n\s*(?=[A-Za-z])", "", raw).split())
visible = ("VisibleOutcomeBlockMarker", "StoredOutcomeMarker", "VisibleCommandMarker",
           "VisibleEnvironmentMarker", "LinkNoteMarker", "VisibleLinkMarker",
           "HiddenNoteLinkMarker", "LegacyHiddenNoteMarker", "VisibleAltMarker",
           "AltFormatMarker", "StyledPromptMarker", "UnstyledPromptMarker",
           "HeadingFormatMarker", "VisibleHeadingMarker", "HiddenHeadingBodyMarker",
           "OnlineAccordionBodyMarker", "OnlineAccordionHeading", "OnlineLinkMarker", "OuterProblemBodyMarker",
           "InnerQuestionBodyMarker", "ActivityEndMarker")
hidden = ("HiddenOutcomeBlockMarker", "HiddenCommandMarker", "HiddenEnvironmentMarker",
          "LegacyHiddenAltMarker", "HiddenAltMarker", "HiddenHeadingMarker",
          "OnlineAltMarker", "OnlineCommandMarker", "OnlineEnvironmentMarker")
missing = [m for m in visible if m not in s]
unexpected = [m for m in hidden if m in s]
if missing or unexpected:
    print("Extracted PDF text:\n" + raw)
    raise SystemExit(f"Missing PDF markers: {missing}; unexpected PDF markers: {unexpected}")
print("PASS: PDF outcome display, review mode, link/alt, decoration, numbering and nested content")
PY
    html remaining-activity
    if grep -q REMAINING-PRINTSTYLE-LOADED html/remaining-activity.log; then
      echo "Unexpected HTML printstyle load"; exit 1
    fi
    python3 - "$case" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import sys
class Contents(HTMLParser):
    def __init__(self):
        super().__init__()
        self.data = []
        self.outcome_blocks = 0
        self.alternate = False
        self.expandable = False
        self.online_link = False
    def handle_data(self, data):
        self.data.append(data)
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        classes = attrs.get("class", "").split()
        if "outcomeContent" in classes:
            self.outcome_blocks += 1
        if tag == "div" and {"problem-environment", "hint"}.issubset(classes):
            self.alternate = True
        if tag == "h3" and "xmhint" in classes:
            self.expandable = True
        if tag == "a" and attrs.get("href") == "https://example.invalid/online":
            self.online_link = True
p = Contents()
p.feed(Path("html/remaining-activity.html").read_text(encoding="utf-8"))
s = "".join("".join(p.data).split())
for m in ("VisibleOutcomeBlockMarker", "StoredOutcomeMarker", "OnlineAltMarker",
          "OnlineLinkMarker", "OnlineCommandMarker", "OnlineEnvironmentMarker",
          "OnlineAccordionHeading", "OnlineHintMarker", "ActivityEndMarker"):
    if m not in s:
        raise SystemExit(f"Missing HTML marker: {m}")
if "HiddenOutcomeBlockMarker" in s or "VisibleCommandMarker" in s:
    raise SystemExit("Suppressed outcome list or PDF-only probe leaked into HTML")
if p.outcome_blocks != 1 or not p.online_link:
    raise SystemExit("Outcome wrapper count or online link target changed")
expected = sys.argv[1] != "default"
if p.alternate != expected or p.expandable == expected:
    raise SystemExit(f"Unexpected HTML hint adapter: alternate={p.alternate}, expandable={p.expandable}")
print("PASS: HTML outcome visibility, accessibility, review independence and hint adapter")
PY
    echo "PASS: activity-$case"
  )
done
echo "Remaining-switch fixtures passed: $out"
