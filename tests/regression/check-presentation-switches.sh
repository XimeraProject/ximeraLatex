#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d "${TMPDIR:-/tmp}/ximera-presentation-switches.XXXXXXXX")"
echo "Presentation-switch test outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:${TEXINPUTS:-}"
for file in ximera.cls ximera.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for case in default legacy-presets; do
  mkdir "$out/$case"
  (
    cd "$out/$case"
    cp "$root/tests/regression/feature-fixtures/presentation-switches.tex" .
    if [ "$case" = legacy-presets ]; then
      sed -i 's/\\documentclass{ximera}/\\documentclass[handout,newpage,noauthor,onlineProblemNumbers]{ximera}/' presentation-switches.tex
      # printf preserves literal TeX backslashes; sed's append command does not.
      { head -n 1 presentation-switches.tex; printf '%s\n' '\def\fixtureCombinedPreset{1}'; tail -n +2 presentation-switches.tex; } > presentation-switches.tmp
      mv presentation-switches.tmp presentation-switches.tex
    fi
    if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error presentation-switches.tex > pdf.txt 2>&1; then
      tail -n 60 pdf.txt
      exit 1
    fi
    grep -q PRESENTATION-FEATURE-FIXTURE-COMPLETE pdf.txt
    mkdir html
    cp presentation-switches.tex presentation-switches.ids html/
    cd html
    if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s presentation-switches.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1; then
      tail -n 60 html.txt
      exit 1
    fi
    python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
class Presentation(HTMLParser):
    def __init__(self):
        super().__init__()
        self.authors = []
        self.numbers = []
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "meta" and attrs.get("name") == "author":
            self.authors.append(attrs.get("content", "").strip())
        if tag == "div" and "problem-environment" in attrs.get("class", "").split():
            self.numbers.append(attrs.get("numbered", "").strip())
p = Presentation()
p.feed(Path("presentation-switches.html").read_text(encoding="utf-8"))
if p.authors != ["Feature Fixture Author"]:
    raise SystemExit(f"Unexpected author metadata: {p.authors!r}")
if p.numbers != ["1", "1.1", ""]:
    raise SystemExit(f"Unexpected online problem numbering: {p.numbers!r}")
print("PASS: author metadata and independent online numbering")
PY
  )
  echo "PASS: $case PDF feature assertions and HTML metadata/numbering"
done
echo "Presentation-switch fixture passed: $out"
