#!/usr/bin/env bash
# Minimal common API probe, deliberately independent of pending refactor features.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-baseline-smoke.XXXXXXXX)"
echo "Baseline smoke outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
cd "$out"
for f in ximera.cls ximera.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$f")")" = "$root/$f"
done
cat > probe.tex <<'EOF'
\documentclass{ximera}
\title{Baseline smoke}
\author{Fixture Author}
\begin{document}
\begin{abstract}A minimal shared API probe.\end{abstract}
\maketitle
SharedProbeText.
\pdfOnly{PDFOnlyProbeText.}
\htmlOnly{HTMLOnlyProbeText.}
\begin{problem}
Compute $1+1=\answer{2}$.
\end{problem}
\end{document}
EOF
for pass in 1 2; do
  pdflatex -interaction=nonstopmode -halt-on-error -file-line-error -recorder probe.tex > "pdf-$pass.txt" 2>&1 || { tail -n 80 "pdf-$pass.txt"; exit 1; }
done
pdftotext probe.pdf probe.txt
python3 - <<'PY'
from pathlib import Path
s = "".join(Path("probe.txt").read_text().split())
assert "SharedProbeText" in s and "PDFOnlyProbeText" in s
assert "HTMLOnlyProbeText" not in s
PY
mkdir html
cp probe.tex html/
for f in probe.oc probe.ids; do
  if [ -f "$f" ]; then cp "$f" html/; fi
done
cd html
make4ht -l -c ximera -f html5+dvisvgm_hashes -s probe.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1 || { tail -n 80 html.txt; exit 1; }
python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
class Text(HTMLParser):
    def __init__(self):
        super().__init__()
        self.parts = []
    def handle_data(self, text):
        self.parts.append(text)
p = Text()
p.feed(Path("probe.html").read_text())
s = "".join("".join(p.parts).split())
assert "SharedProbeText" in s and "HTMLOnlyProbeText" in s
assert "PDFOnlyProbeText" not in s
PY
echo "PASS: minimal common PDF and HTML author API"
