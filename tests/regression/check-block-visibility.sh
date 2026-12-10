#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d "${TMPDIR:-/tmp}/ximera-visibility.XXXXXXXX")"
echo "Visibility test outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:${TEXINPUTS:-}"
for file in ximera.cls ximera.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for case in default handout handout-hints-instructor instructor explicit-show explicit-hide handout-show handout-hide legacy-hide conflict; do
  mkdir "$out/$case"
  (
    cd "$out/$case"
    cp "$root/tests/regression/feature-fixtures/block-visibility.tex" .
    case "$case" in
      default) ;;
      handout) sed -i 's/\\documentclass{ximera}/\\documentclass[handout]{ximera}/' block-visibility.tex ;;
      handout-hints-instructor) sed -i 's/\\documentclass{ximera}/\\documentclass[handout,hints,instructornotes]{ximera}/' block-visibility.tex ;;
      instructor) sed -i 's/\\documentclass{ximera}/\\documentclass[instructornotes]{ximera}/' block-visibility.tex ;;
      explicit-show) sed -i 's/\\documentclass{ximera}/\\documentclass[instructornotes=show]{ximera}/' block-visibility.tex ;;
      explicit-hide) sed -i 's/\\documentclass{ximera}/\\documentclass[instructornotes=hide]{ximera}/' block-visibility.tex ;;
      handout-show) sed -i 's/\\documentclass{ximera}/\\documentclass[handout,instructornotes=show]{ximera}/' block-visibility.tex ;;
      handout-hide) sed -i 's/\\documentclass{ximera}/\\documentclass[handout,instructornotes=hide]{ximera}/' block-visibility.tex ;;
      legacy-hide) sed -i 's/\\documentclass{ximera}/\\documentclass[noinstructornotes]{ximera}/' block-visibility.tex ;;
      conflict) sed -i 's/\\documentclass{ximera}/\\documentclass[instructornotes=hide,instructornotes=show]{ximera}/' block-visibility.tex ;;
    esac
    if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error block-visibility.tex > pdf.txt 2>&1; then
      tail -n 60 pdf.txt
      exit 1
    fi
    grep -q VISIBILITY-FIXTURE-COMPLETE pdf.txt
    python3 - "$case" <<'PY'
import shutil, subprocess, sys
case = sys.argv[1]
if shutil.which("pdftotext"):
    cmd = ["pdftotext", "block-visibility.pdf", "-"]
elif shutil.which("mutool"):
    cmd = ["mutool", "draw", "-F", "txt", "-o", "-", "block-visibility.pdf"]
else:
    raise SystemExit("PDF text extractor not available")
s = "".join(subprocess.check_output(cmd, text=True, encoding="utf-8").split())
visible = ["Visible"+x+"Marker" for x in ("Hint","Solution","Feedback","Intro","Notes")]
visible += ["Custom"+x+"Label" for x in ("Hint","Solution","Feedback","Intro","Notes")] + ["EndMarker"]
hidden = ["HiddenNested"+x+"Marker" for x in ("Hint","Solution","Feedback","Notes")]
hidden += ["Online"+x+"Marker" for x in ("Hint","Solution","Feedback","Notes")]
expected = {
    "default": (True, True, True, True, True),
    "handout": (False, False, False, False, False),
    "handout-hints-instructor": (True, False, False, True, True),
    "instructor": (True, True, True, True, True),
    "explicit-show": (True, True, True, True, True),
    "explicit-hide": (True, True, True, False, False),
    "handout-show": (False, False, False, True, True),
    "handout-hide": (False, False, False, False, False),
    "legacy-hide": (True, True, True, False, False),
    "conflict": (True, True, True, False, False),
}[case]
for feature, show in zip(("Hint","Solution","Feedback","Intro","Notes"), expected):
    (visible if show else hidden).append("Preset"+feature+"Marker")
for marker in ("PresetAttemptMarker", "PresetCustomMarker"):
    (visible if expected[2] else hidden).append(marker)
for m in visible:
    if m not in s:
        raise SystemExit(f"Missing PDF marker: {m}")
for m in hidden:
    if m in s:
        raise SystemExit(f"Unexpected PDF marker: {m}")
print("PASS: PDF presets, independent visibility, hooks and nesting")
PY
    # Exercise explicit instructor visibility and preset independence in HTML.
    if [ "$case" != handout-hints-instructor ]; then
      mkdir html
      cp block-visibility.tex block-visibility.ids html/
      cd html
      if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s block-visibility.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1; then
        tail -n 60 html.txt
        exit 1
      fi
      python3 - "$case" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import sys
class Contents(HTMLParser):
    def __init__(self):
        super().__init__()
        self.data = []
        self.feedback = []
    def handle_data(self, data):
        self.data.append(data)
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "div" and "feedback" in attrs.get("class", "").split():
            self.feedback.append(attrs.get("data-feedback"))
p = Contents()
p.feed(Path("block-visibility.html").read_text(encoding="utf-8"))
s = "".join("".join(p.data).split())
for feature in ("Hint","Solution","Feedback"):
    for prefix in ("Preset","Online"):
        if prefix+feature+"Marker" not in s:
            raise SystemExit(f"Missing HTML marker: {prefix}{feature}Marker")
show_notes = sys.argv[1] not in ("explicit-hide", "handout-hide", "legacy-hide", "conflict")
for marker in ("PresetIntroMarker","PresetNotesMarker","OnlineNotesMarker"):
    if (marker in s) != show_notes:
        raise SystemExit(f"Wrong HTML visibility for {marker}: expected {show_notes}")
if p.feedback != ["correct","attempt","script","correct"]:
    raise SystemExit(f"Unexpected HTML feedback conditions: {p.feedback!r}")
if "returntrue;" not in s:
    raise SystemExit("Custom feedback JavaScript condition missing")
if "VisibleHintMarker" in s:
    raise SystemExit("PDF-only probe leaked into HTML")
print("PASS: HTML interactive content and feedback conditions")
PY
    fi
  )
  echo "PASS: $case"
done
echo "Block visibility fixture passed: $out"
