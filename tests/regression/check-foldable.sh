#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-foldable.XXXXXXXX)"
echo "Foldable test outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
cd "$out"
cp "$root/tests/regression/feature-fixtures/foldable.tex" .
pdflatex -halt-on-error -interaction=nonstopmode foldable.tex > pdf.txt 2>&1 || { tail -n 80 pdf.txt; exit 1; }
grep -q FOLDABLE-FIXTURE-PASS pdf.txt
grep -q 'Deprecated expandable environment' pdf.txt
make4ht -l -c ximera -f html5+dvisvgm_hashes -s foldable.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1 || { tail -n 80 html.txt; exit 1; }
grep -q FOLDABLE-FIXTURE-PASS foldable.log
python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import subprocess, shutil
class Probe(HTMLParser):
    def __init__(self):
        super().__init__()
        self.states = []
        self.stack = []
        self.titles = []
        self.summary = False
        self.classes = []
        self.ids = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        classes = a.get("class", "").split()
        if tag == "details" and "xm-disclosure" in classes:
            self.states.append("open" in a)
            self.stack.append(a["id"])
            self.ids.append(a["id"])
        if tag == "summary" and self.stack:
            self.titles.append("")
            self.summary = True
        if tag == "div" and "xm-disclosure-content" in classes:
            self.classes.append(classes)
    def handle_data(self, data):
        if self.summary:
            self.titles[-1] += data
    def handle_endtag(self, tag):
        if tag == "summary":
            self.summary = False
        if tag == "details" and self.stack:
            self.stack.pop()
p = Probe()
p.feed(Path("foldable.html").read_text())
assert p.states == [True,False,True,True,True,False,True,True,True,True,True,True,True], p.states
assert len(set(p.ids)) == 13 and not p.stack, p.ids
assert [" ".join(t.split()) for t in p.titles] == ["An alternative explanation"]*4 + ["Examples, a=b"] + ["Additional content"]*3 + ["Additional content","Legacy title, a=b","Nested legacy title","Additional content","Additional content"], p.titles
assert p.classes == [["xm-disclosure-content"]]*13, p.classes
cmd = ["pdftotext","foldable.pdf","-"] if shutil.which("pdftotext") else ["mutool","draw","-F","txt","-o","-","foldable.pdf"]
pdf = "".join(subprocess.check_output(cmd,text=True).split())
for marker in ("BodyOne","BodyTwo","BodyNested","OuterBody","BodyThree","BodyFour","BodyFive","BodySix","BodySeven","LegacyEmptyBody","LegacyTitleBody","LegacyNestedBody","LegacyClassOnlyBody","LegacyNoArgumentBody"):
    assert marker in pdf, marker
print("PASS: independent state, titles, classes, nesting, IDs and all PDF bodies")
PY
for args in 'title=One, Two' 'unknown=value' 'initial=maybe' 'class=example' 'initial=open,initial=closed' 'initial=' 'title=,title=again'; do
  printf '%s\n' '\documentclass{ximera}' '\begin{document}' "\begin{foldable}[$args]Body\end{foldable}" '\end{document}' > invalid.tex
  if pdflatex -halt-on-error -interaction=nonstopmode invalid.tex > invalid.txt 2>&1; then
    echo "Unexpected success: $args"; exit 1
  fi
  grep -q 'Package ximera Error: Foldable:' invalid.txt
done
echo "PASS: invalid foldable options rejected"
