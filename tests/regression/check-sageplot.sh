#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-sageplot.XXXXXXXX)"
echo "Sage plot outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
cd "$out"
for f in ximera.cls ximera.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$f")")" = "$root/$f"
done
kpsewhich sagetex.sty >/dev/null || { echo "SageTeX required for this test"; exit 1; }
cat > probe.tex <<'EOF'
\documentclass{ximera}
\title{Sage plot fixture}
\author{Fixture Author}
\begin{document}
\begin{abstract}Passive plot marker probe.\end{abstract}
\maketitle
BeforePlotMarker.
\sageplot{plot(x^2,(x,-1,1))}
\sageplot[width=3cm]{plot(x^3,(x,-1,1))}
\sageplot[width=3cm][pdf]{plot(x^4,(x,-1,1))}
AfterPlotMarker.
\end{document}
EOF
make4ht -l -c ximera -f html5+dvisvgm_hashes -s probe.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1 || { tail -n 80 html.txt; exit 1; }
python3 - <<'PY'
from pathlib import Path
from html.parser import HTMLParser
class Probe(HTMLParser):
    def __init__(self):
        super().__init__()
        self.plots=[]
        self.active=False
    def handle_starttag(self,t,attrs):
        if t=="script" and dict(attrs).get("type")=="text/x-sage-plot":
            self.active=True
            self.plots.append("")
    def handle_endtag(self,t):
        if t=="script": self.active=False
    def handle_data(self,s):
        if self.active:self.plots[-1]+=s
s=Path("probe.html").read_text()
p=Probe()
p.feed(s)
assert ["".join(x.split()) for x in p.plots]==["plot(x^2,(x,-1,1))","plot(x^3,(x,-1,1))","plot(x^4,(x,-1,1))"],p.plots
assert "BeforePlotMarker" in s and "AfterPlotMarker" in s
assert "width=3cm" not in s
PY
echo "PASS: passive Sage plot markup and optional argument parsing"
