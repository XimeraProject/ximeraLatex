#!/usr/bin/env bash
# Direct option-state probe; does not depend on later public style hooks.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-option-gates.XXXXXXXX)"
echo "Option gateway outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
cd "$out"
for f in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$f")")" = "$root/$f"
done
# Fields: label, options, expected notes, answers, hints, breaks, marks, given
while IFS='|' read -r label opts expected; do
  mkdir "$label"
  (
    cd "$label"
    cat > probe.tex <<EOF
\\documentclass[$opts]{ximera}
\\title{Option gateway probe}
\\author{Fixture Author}
\\begin{document}
\\begin{abstract}Gateway state.\\end{abstract}
\\maketitle
\\typeout{XM-GATE: \\ifxmShowInstructorNotes T\\else F\\fi\\ifxmShowAnswers T\\else F\\fi\\ifxmShowHints T\\else F\\fi\\ifxmBreakAfterProblem T\\else F\\fi\\ifxmShowCorrectChoiceMarks T\\else F\\fi\\ifxmDecorateGivenAnswers T\\else F\\fi}
\\begin{instructorNotes}InstructorProbeText.\\end{instructorNotes}
\\begin{problem}Answer: \$\\answer{27}\$.\\end{problem}
\\end{document}
EOF
    pdflatex -interaction=nonstopmode -halt-on-error -file-line-error probe.tex > pdf.txt 2>&1 || { tail -n 80 pdf.txt; exit 1; }
    python3 - "$expected" <<'PY'
from pathlib import Path
import re, sys
s=Path("pdf.txt").read_text()
m=re.search(r"^XM-GATE:\s*([TF]{6})\s*$",s,re.M)
assert m and "".join(m.group(1).split()) == sys.argv[1], (m.group(1) if m else None,sys.argv[1])
PY
    pdftotext probe.pdf probe.txt
    python3 - "$expected" <<'PY'
from pathlib import Path
import sys
s="".join(Path("probe.txt").read_text().split())
assert ("InstructorProbeText" in s) == (sys.argv[1][0]=="T")
PY
  )
  echo "PASS: $label ($expected)"
done <<'EOF'
default||TTTFTT
handout|handout|FFFFFF
handout-hints|handout,hints|FFTFFF
handout-newpage|handout,newpage|FFFTFF
newpage-alone|newpage|TTTFTT
show|instructornotes|TTTFTT
hide|noinstructornotes|FTTFTT
handout-show|handout,instructornotes|TFFFFF
handout-hide|handout,noinstructornotes|FFFFFF
conflict|instructornotes,noinstructornotes|FTTFTT
reverse-conflict|noinstructornotes,instructornotes|FTTFTT
explicit-show|instructornotes=show|TTTFTT
explicit-hide|instructornotes=hide|FTTFTT
export|handout,tikzexport|TTTFTT
export-hide|handout,tikzexport,noinstructornotes|FTTFTT
EOF
echo "Option gateway probe passed: $out"
