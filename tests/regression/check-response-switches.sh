#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d "${TMPDIR:-/tmp}/ximera-response-switches.XXXXXXXX")"
echo "Response-switch test outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:${TEXINPUTS:-}"
for file in ximera.cls ximera.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for case in default handout; do
  mkdir "$out/$case"
  (
    cd "$out/$case"
    cp "$root/tests/regression/feature-fixtures/response-switches.tex" .
    if [ "$case" = handout ]; then
      sed -i 's/\\documentclass{ximera}/\\documentclass[handout,wordchoicegiven,numbers]{ximera}/' response-switches.tex
    fi
    if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error response-switches.tex > pdf.txt 2>&1; then
      tail -n 60 pdf.txt
      exit 1
    fi
    grep -q RESPONSE-FIXTURE-COMPLETE pdf.txt
    python3 - "$case" <<'PY'
import shutil, subprocess, sys
case = sys.argv[1]
if shutil.which("pdftotext"):
    cmd = ["pdftotext", "response-switches.pdf", "-"]
elif shutil.which("mutool"):
    cmd = ["mutool", "draw", "-F", "txt", "-o", "-", "response-switches.pdf"]
else:
    raise SystemExit("PDF text extractor not available")
s = "".join(subprocess.check_output(cmd, text=True, encoding="utf-8").split())
visible = ["PresetGivenMarker", "PresetCorrectMarker", "VisiblePromptMarker",
           "DecoratedGivenMarker", "PlainGivenMarker", "OverrideGivenMarker", "BareGivenMarker", "OuterGivenMarker", "OuterGivenEndMarker", "RestoredDefaultMarker", "GivenLabelMarker",
           "OrdinaryLabelMarker", "VisibleResponseMarker", "OnlyCorrectMarker",
           "AllCorrectMarker", "AllIncorrectMarker", "2NumberedTitleMarker",
           "UnnumberedTitleMarker", "OnlineCorrectMarker", "EndMarker"]
hidden = ["HiddenPromptMarker", "HiddenNestedPromptMarker", "HiddenResponseMarker",
          "HiddenNestedResponseMarker", "HiddenDefaultMarker", "HiddenLegacyFalseMarker", "HiddenAfterOverrideMarker", "OnlyIncorrectMarker", "3UnnumberedTitleMarker",
          "OnlinePromptMarker", "OnlineResponseMarker", "OnlineIncorrectMarker"]
for marker in ("PresetPromptMarker","PresetResponseMarker","PresetIncorrectMarker","1InitialTitleMarker"):
    # Initial title is numbered only for the numbers preset.
    show = (case == "handout") if marker == "1InitialTitleMarker" else (case == "default")
    (visible if show else hidden).append(marker)
for marker in visible:
    if marker not in s:
        raise SystemExit(f"Missing PDF marker: {marker}")
for marker in hidden:
    if marker in s:
        raise SystemExit(f"Unexpected PDF marker: {marker}")
print("PASS: PDF prompt collection, response formatting, word choices and normal title numbering")
PY
    # Verify both the default interactive choices and the historical explicit
    # wordchoicegiven option. Later PDF feature changes must affect neither.
    (
      mkdir html
      cp response-switches.tex response-switches.ids html/
      cd html
      if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s response-switches.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1; then
        tail -n 60 html.txt
        exit 1
      fi
      python3 - "$case" <<'PY'
import sys
from html.parser import HTMLParser
from pathlib import Path
class Contents(HTMLParser):
    def __init__(self):
        super().__init__()
        self.data = []
        self.choice = []
        self.free = 0
    def handle_data(self, data):
        self.data.append(data)
    def handle_starttag(self, tag, attrs):
        classes = dict(attrs).get("class", "").split()
        if tag == "span" and "choice" in classes:
            self.choice.append("correct" in classes)
        if tag == "div" and "free-response" in classes:
            self.free += 1
p = Contents()
p.feed(Path("response-switches.html").read_text(encoding="utf-8"))
s = "".join("".join(p.data).split())
for marker in ("OnlinePromptMarker","OnlineResponseMarker","PresetCorrectMarker","OnlineCorrectMarker"):
    if marker not in s:
        raise SystemExit(f"Missing HTML marker: {marker}")
explicit = sys.argv[1] == "handout"
for marker in ("PresetIncorrectMarker", "OnlineIncorrectMarker"):
    if (marker in s) == explicit:
        raise SystemExit(f"Incorrect HTML visibility for {marker}: explicit wordchoicegiven={explicit}")
expected = [] if explicit else [True, False, True, False]
if "given=false" in s or "[true]" in s or p.choice != expected or p.free != 3:
    raise SystemExit(f"Unexpected HTML choice/free-response markup: {p.choice}, {p.free}")
print("PASS: HTML prompt, free-response and choice behavior independent of print switches")
PY
    )
  )
  echo "PASS: $case"
done
echo "Response-switch fixture passed: $out"

# A preamble-configured default is independent of the explicit option.
mkdir "$out/preamble-default"
(
  cd "$out/preamble-default"
  cat > preamble-default.tex <<'TEX'
\documentclass{ximera}
\xmFreeResponseDefaultGivenfalse
\xmShowFreeResponsesfalse
\title{Response preamble default}
\begin{document}
\begin{freeResponse}HiddenPreambleDefaultMarker.\end{freeResponse}
\begin{freeResponse}[given=true]VisiblePreambleOverrideMarker.\end{freeResponse}
\begin{freeResponse}HiddenPreambleAfterMarker.\end{freeResponse}
\xmFreeResponseDefaultGiventrue
\begin{freeResponse}VisibleRestoredDefaultMarker.\end{freeResponse}
\end{document}
TEX
  pdflatex -interaction=nonstopmode -halt-on-error -file-line-error preamble-default.tex > pdf.txt 2>&1 || { tail -n 60 pdf.txt; exit 1; }
  python3 - <<'PY'
import shutil, subprocess
cmd = (["pdftotext", "preamble-default.pdf", "-"] if shutil.which("pdftotext")
       else ["mutool", "draw", "-F", "txt", "-o", "-", "preamble-default.pdf"])
s = "".join(subprocess.check_output(cmd, text=True).split())
for marker in ("VisiblePreambleOverrideMarker", "VisibleRestoredDefaultMarker"):
    assert marker in s, marker
for marker in ("HiddenPreambleDefaultMarker", "HiddenPreambleAfterMarker"):
    assert marker not in s, marker
print("PASS: free-response preamble default and explicit override")
PY
)
