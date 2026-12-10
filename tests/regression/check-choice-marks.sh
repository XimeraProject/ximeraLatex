#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d "${TMPDIR:-/tmp}/ximera-choice-marks.XXXXXXXX")"
echo "Choice-mark test outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:${TEXINPUTS:-}"
for file in ximera.cls ximera.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for case in default handout; do
  mkdir "$out/$case"
  (
    cd "$out/$case"
    cp "$root/tests/regression/feature-fixtures/choice-marks.tex" .
    if [ "$case" = handout ]; then
      sed -i 's/\\documentclass{ximera}/\\documentclass[handout]{ximera}/' choice-marks.tex
      # printf preserves literal TeX backslashes; sed's append command does not.
      { head -n 1 choice-marks.tex; printf '%s\n' '\def\fixtureHandout{1}'; tail -n +2 choice-marks.tex; } > choice-marks.tmp
      mv choice-marks.tmp choice-marks.tex
    fi
    if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error choice-marks.tex > pdf.txt 2>&1; then
      tail -n 60 pdf.txt
      exit 1
    fi
    grep -q CHOICE-MARK-FIXTURE-COMPLETE pdf.txt
    mkdir html
    cp choice-marks.tex choice-marks.ids html/
    cd html
    if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s choice-marks.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1; then
      tail -n 60 html.txt
      exit 1
    fi
    python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
class Choices(HTMLParser):
    def __init__(self):
        super().__init__()
        self.correct = []
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        classes = attrs.get("class", "").split()
        if tag == "span" and "choice" in classes:
            self.correct.append("correct" in classes)
p = Choices()
p.feed(Path("choice-marks.html").read_text(encoding="utf-8"))
expected = [True, False, False, True, False] + [True, False] * 5
if p.correct != expected:
    raise SystemExit(f"HTML correctness: {p.correct!r}, expected {expected!r}")
print("PASS: HTML correctness independent of print visibility")
PY
  )
  echo "PASS: $case PDF feature assertions and HTML choice correctness"
done
echo "Choice-mark fixture passed: $out"
