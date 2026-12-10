#!/usr/bin/env bash
# Independent HaLLMos compile and HTML contract test; no remote script execution.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-hallmos.XXXXXXXX)"
echo "HaLLMos outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
cd "$out"
for f in ximera.cls ximera.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$f")")" = "$root/$f"
done
cat > probe.tex <<'EOF'
\documentclass{ximera}
\title{HaLLMos fixture}
\author{Fixture Author}
\begin{document}
\begin{abstract}Embed fixture.\end{abstract}
\maketitle
BeforeHallmosMarker.
{\begin{hallmosEnv}[ignored]HallmosFirstMarker.\end{hallmosEnv}}
\hallmos{HallmosSecondMarker.}
\begin{hallmosEnv}HallmosThirdMarker.\end{hallmosEnv}
AfterHallmosMarker.
\end{document}
EOF
for variant in default styled; do
  mkdir "$variant"
  cp probe.tex "$variant/"
  (
    cd "$variant"
    if [ "$variant" = styled ]; then
      cat > xmPrintstyle.sty <<'EOF'
\renewcommand{\xmBeforeHallmosStyle}{\par StyledHallmosMarker.\par}
EOF
    fi
    pdflatex -interaction=nonstopmode -halt-on-error probe.tex > pdf.txt 2>&1 || { tail -n 80 pdf.txt; exit 1; }
    pdftotext probe.pdf probe.txt
    python3 - "$variant" <<'PY'
from pathlib import Path
import sys
s = "".join(Path("probe.txt").read_text().split())
for m in ("BeforeHallmosMarker", "HallmosFirstMarker", "HallmosSecondMarker", "HallmosThirdMarker", "AfterHallmosMarker"):
    assert m in s, m
assert s.count("StyledHallmosMarker") == (3 if sys.argv[1]=="styled" else 0)
PY
    mkdir html
    cp probe.tex html/
    for f in probe.oc probe.ids xmPrintstyle.sty; do
      if [ -f "$f" ]; then cp "$f" html/; fi
    done
    cd html
    make4ht -l -c ximera -f html5+dvisvgm_hashes -s probe.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1 || { tail -n 80 html.txt; exit 1; }
    python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
class Probe(HTMLParser):
    def __init__(self):
        super().__init__()
        self.loaders = 0
        self.figures = []
        self.blocks = 0
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "script" and a.get("src") == "https://hallmos.com/embed.js":
            self.loaders += 1
        if "hallmos-embed" in a.get("class","").split():
            self.figures.append((tag,a))
        if tag == "blockquote":
            self.blocks += 1
s = Path("probe.html").read_text()
p = Probe()
p.feed(s)
assert p.loaders == 1, p.loaders
assert len(p.figures) == 3 and all(t=="figure" and "data-height" not in a for t,a in p.figures), p.figures
assert p.blocks == 3, p.blocks
assert "StyledHallmosMarker" not in s
for m in ("BeforeHallmosMarker", "HallmosFirstMarker", "HallmosSecondMarker", "HallmosThirdMarker", "AfterHallmosMarker"):
    assert m in s, m
PY
  )
done
echo "PASS: HaLLMos command/environment, scoped style, body retention and single HTML loader"
