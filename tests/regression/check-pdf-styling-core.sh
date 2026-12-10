#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-core-styling.XXXXXXXX)"
echo "Core PDF style outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
for f in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$f")")" = "$root/$f"
done
cd "$out"
cat > probe.tex <<'EOF'
\documentclass{ximera}
\title{PDF style probe}
\author{Fixture Author}
\begin{document}
\begin{abstract}StyleAbstractBody.\end{abstract}
\maketitle
\begin{problem}
ProblemBodyMarker. $1+1=\answer{2}$.
\begin{hint}HintBodyMarker.\end{hint}
\begin{solution}SolutionBodyMarker.\end{solution}
\begin{feedback}[attempt]FeedbackBodyMarker.\end{feedback}
\end{problem}
\begin{definition}[Named]DefinitionBodyMarker.\end{definition}
\begin{proof}ProofBodyMarker.\end{proof}
\begin{freeResponse}[true]ResponseBodyMarker.\end{freeResponse}
\begin{instructorNotes}InstructorBodyMarker.\end{instructorNotes}
\typeout{STYLE-CORE-DONE}
\end{document}
EOF
for v in default styled; do
  mkdir "$v"
  cp probe.tex "$v/"
  (
    cd "$v"
    if [ "$v" = styled ]; then
      cat > xmPrintstyle.sty <<'EOF'
\typeout{STYLE-CORE-LOADED}
\renewcommand{\xmBeforeProblemStyle}{\par StyledProblemMarker.\par}
\renewcommand{\xmBeforeHintStyle}{\par StyledHintMarker.\par}
\renewcommand{\xmBeforeTheoremStyle}[1]{\par StyledTheoremMarker.\par}
\renewcommand{\xmBeforeProofStyle}{\par StyledProofMarker.\par}
\renewcommand{\xmBeforeFreeResponseStyle}{\par StyledResponseMarker.\par}
\renewcommand{\xmBeforeInstructorNotesStyle}{\par StyledInstructorMarker.\par}
EOF
    fi
    for pass in 1 2; do
      pdflatex -interaction=nonstopmode -halt-on-error -file-line-error probe.tex > "pdf-$pass.txt" 2>&1 || { tail -n 100 "pdf-$pass.txt"; exit 1; }
    done
    grep -q STYLE-CORE-DONE pdf-2.txt
    pdftotext probe.pdf probe.txt
    python3 - "$v" <<'PY'
from pathlib import Path
import sys
s="".join(Path("probe.txt").read_text().split())
for m in ("StyleAbstractBody", "ProblemBodyMarker", "HintBodyMarker",
          "SolutionBodyMarker", "FeedbackBodyMarker", "DefinitionBodyMarker",
          "ProofBodyMarker", "ResponseBodyMarker", "InstructorBodyMarker"):
    assert m in s, m
for m in ("StyledProblemMarker", "StyledHintMarker", "StyledTheoremMarker",
          "StyledProofMarker", "StyledResponseMarker", "StyledInstructorMarker"):
    assert (m in s) == (sys.argv[1]=="styled"), m
PY
    mkdir html
    cp probe.tex html/
    for f in probe.oc probe.ids xmPrintstyle.sty; do
      if [ -f "$f" ]; then cp "$f" html/; fi
    done
    cd html
    make4ht -l -c ximera -f html5+dvisvgm_hashes -s probe.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1 || { tail -n 100 html.txt; exit 1; }
    ! grep -q STYLE-CORE-LOADED html.txt
    ! grep -q 'StyledProblemMarker\|StyledHintMarker\|StyledTheoremMarker' probe.html
  )
done
python3 - "$root/tests/regression/compare-matrix.py" "$out" <<'PY'
from pathlib import Path
import importlib.util, sys
spec=importlib.util.spec_from_file_location("matrix",sys.argv[1])
matrix=importlib.util.module_from_spec(spec)
spec.loader.exec_module(matrix)
a,b=[Path(sys.argv[2])/v/"html" for v in ("default","styled")]
assert not matrix.report_diff(matrix.markup(a/"probe.html"),matrix.markup(b/"probe.html"),"HTML tokens with PDF style")
for ext in (".xmjax",".xmcss",".ids"):
    x,y=a/("probe"+ext),b/("probe"+ext)
    assert x.exists()==y.exists() and (not x.exists() or x.read_bytes()==y.read_bytes()),ext
PY
echo "PASS: scoped PDF style markers, body retention, and HTML isolation"
