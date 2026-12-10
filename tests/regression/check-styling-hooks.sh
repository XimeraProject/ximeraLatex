#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-styling-hooks.XXXXXXXX)"
echo "Styling-hook fixture outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for variant in default styled; do
  mkdir "$out/$variant"
  (
    cd "$out/$variant"
    cp "$root/tests/regression/styling-fixtures/styling-activity.tex" .
    if [ "$variant" = styled ]; then
      cp "$root/tests/regression/styling-fixtures/xmPrintstyle.sty" .
    fi
    for pass in 1 2; do
      if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error styling-activity.tex > "pdf-$pass.txt" 2>&1; then
        tail -n 100 "pdf-$pass.txt"; exit 1
      fi
    done
    grep -q STYLING-FIXTURE-COMPLETE pdf-2.txt
    if [ "$variant" = styled ]; then
      grep -q STYLING-PRINTSTYLE-LOADED pdf-2.txt
      grep -q STYLING-DEFAULT-IMAGE-WIDTH pdf-2.txt
      grep -q STYLING-EXPLICIT-IMAGE-WIDTH pdf-2.txt
    fi
    python3 - "$variant" <<'PY'
import re, shutil, subprocess, sys
cmd = (["pdftotext", "styling-activity.pdf", "-"] if shutil.which("pdftotext")
       else ["mutool", "draw", "-F", "txt", "-o", "-", "styling-activity.pdf"])
raw = subprocess.check_output(cmd, text=True, encoding="utf-8")
s = "".join(re.sub(r"(?<=[A-Za-z])[-\u00ad\u2010][ \t]*\r?\n\s*(?=[A-Za-z])", "", raw).split())
markers = ("StyledTheoremMarker", "StyledProofMarker", "StyledBlankMarker",
           "StyledGivenMarker", "StyledChoiceLabelMarker", "StyledSelectLabelMarker",
           "StyledHintMarker", "StyledSpeakerMarker", "StyledFoldableMarker",
           "StyledFoldableTitleMarker", "StyledResourceMarker",
           "StyledInteractiveMarker", "StyledListingMarker", "StyledPythonMarker")
body = ("DefinitionBodyMarker", "SecondDefinitionMarker", "OptionalTitleMarker",
        "ProofBodyMarker", "CorrectChoiceBodyMarker", "IncorrectChoiceBodyMarker",
        "VisibleHintMarker", "SolutionBodyMarker", "FeedbackBodyMarker",
        "FreeResponseBodyMarker", "DialogueBodyMarker", "FoldableBodyMarker",
        "ClosedFoldableBodyMarker", "HeadingMarker", "OptionalListingMarker", "StylingEndMarker")
styled = sys.argv[1] == "styled"
missing = [m for m in body if m not in s]
wrong = [m for m in markers if (m in s) != styled]
if missing or wrong or "HiddenHintMarker" in s:
    print(raw)
    raise SystemExit(f"Missing body markers: {missing}; incorrect style markers: {wrong}")
print("PASS: " + sys.argv[1] + " PDF body/style markers")
PY
    mkdir html
    cp ./*.tex html/
    for aux in ./*.oc ./*.ids ./xmPrintstyle.sty; do
      if [ -f "$aux" ]; then cp "$aux" html/; fi
    done
    (
      cd html
      if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s styling-activity.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1; then
        tail -n 100 html.txt; exit 1
      fi
      if grep -q STYLING-PRINTSTYLE-LOADED html.txt; then
        echo "PDF printstyle loaded in HTML"; exit 1
      fi
    )
  )
done
python3 - "$root/tests/regression/compare-matrix.py" "$out" <<'PY'
from pathlib import Path
from html.parser import HTMLParser
import importlib.util, sys
spec = importlib.util.spec_from_file_location("matrix", sys.argv[1])
matrix = importlib.util.module_from_spec(spec)
spec.loader.exec_module(matrix)
out = Path(sys.argv[2])
a, b = [out / v / "html" for v in ("default", "styled")]
if matrix.report_diff(matrix.markup(a/"styling-activity.html"), matrix.markup(b/"styling-activity.html"), "HTML tokens with PDF style"):
    raise SystemExit("PDF styling changed HTML")
for suffix in (".xmjax", ".xmcss", ".ids"):
    x, y = [p / ("styling-activity" + suffix) for p in (a, b)]
    if x.exists() != y.exists() or (x.exists() and x.read_bytes() != y.read_bytes()):
        raise SystemExit("PDF styling changed HTML sidecar " + suffix)
class Probe(HTMLParser):
    def __init__(self):
        super().__init__()
        self.video = 0
        self.choice = 0
        self.images = 0
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        classes = set(attrs.get("class", "").split())
        if "youtube-player" in classes:
            raise AssertionError("Unexpected legacy video placeholder")
        if "xmyoutube" in classes:
            assert tag == "iframe", (tag, attrs)
            assert attrs.get("data-youtube") == "fixture-video", attrs
            assert attrs.get("src") == "https://www.youtube-nocookie.com/embed/fixture-video?enablejsapi=1", attrs
            assert "allowfullscreen" in attrs, attrs
            self.video += 1
        if {"choice", "correct"}.issubset(classes):
            self.choice += 1
        if "image-environment" in classes and attrs.get("aria-labelledby"):
            self.images += 1
p = Probe()
p.feed((b/"styling-activity.html").read_text(encoding="utf-8"))
if (p.video, p.choice, p.images) != (1,3,2):
    raise SystemExit(f"Unexpected HTML contracts: video={p.video}, correct choices={p.choice}, images={p.images}")
print("PASS: PDF printstyle does not affect direct HTML, sidecars or tested online contracts")
PY
echo "Styling-hook fixtures passed: $out"
