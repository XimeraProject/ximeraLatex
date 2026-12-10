#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-validator.XXXXXXXX)"
echo "Grouped validator outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
cd "$out"
cat > probe.tex <<'EOF'
\documentclass{ximera}
\title{Grouped validator compatibility}
\author{Fixture Author}
\begin{document}
\begin{abstract}Validation fixture.\end{abstract}
\maketitle
\begin{validator}
FirstGroupMarker. $1=\answer{1}$.
\end{validator}
\begin{validator}[\PackageError{fixture}{GroupCodeMustNotExecute}{}]
SecondGroupMarker. $2=\answer[validator=fixtureCheck]{2}$.
\end{validator}
\end{document}
EOF
pdflatex -interaction=nonstopmode -halt-on-error probe.tex > pdf.txt 2>&1 || { tail -n 80 pdf.txt; exit 1; }
grep -q 'Grouped validator environment is temporarily disabled' probe.log
pdftotext probe.pdf probe.txt
grep -q FirstGroupMarker probe.txt
grep -q SecondGroupMarker probe.txt
mkdir html
cp probe.tex html/
for f in probe.oc probe.ids; do if [ -f "$f" ]; then cp "$f" html/; fi; done
cd html
make4ht -l -c ximera -f html5+dvisvgm_hashes -s probe.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1 || { tail -n 80 html.txt; exit 1; }
grep -q 'Grouped validator environment is temporarily disabled' probe.log
python3 - <<'PY'
from pathlib import Path
from html.parser import HTMLParser
class Probe(HTMLParser):
    def handle_starttag(self,t,attrs):
        assert "validator" not in dict(attrs).get("class","").split()
s=Path("probe.html").read_text()
Probe().feed(s)
assert "FirstGroupMarker" in s and "SecondGroupMarker" in s
assert "GroupCodeMustNotExecute" not in s
assert "function validator" not in s
# TeX4ht may retain the authored math answer commands for MathJax.
import re
commands = re.findall(r"\\answer\s*(?:\[[^\]]*\])?\s*\{[12]\}", s)
assert s.count("answer respondable") >= 2 or len(commands)==2, commands
if len(commands)==2:
    assert any("validator=fixtureCheck" in command for command in commands), commands
PY
echo "PASS: legacy group syntax warns, preserves body, and does not emit group validation code"
