#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-core-housekeeping.XXXXXXXX)"
echo "Core housekeeping outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
cd "$out"
for f in ximera.cls ximera.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$f")")" = "$root/$f"
done
cat > probe.tex <<'EOF'
\documentclass{ximera}
\title{Namespace fixture}
\author{Fixture Author}
\license{CC-BY-4.0}
\acknowledgement{AcknowledgementMarker}
\xmTag{TaxonomyMarker}
\begin{document}
\begin{abstract}Namespace and cleanup probe.\end{abstract}
\maketitle
\ifdefined\sageCell\errmessage{Obsolete sageCell still defined}\fi
\ifdefined\sageOutput\errmessage{Obsolete sageOutput still defined}\fi
\makeatletter
\ifdefined\c@hintLevel\errmessage{Obsolete hint depth still defined}\fi
\makeatother
\begin{equation}1+1=2\tag{NativeTagMarker}\end{equation}
\begin{image}ImageBodyMarker.\end{image}
\begin{hint}HintBodyMarker.\end{hint}
\end{document}
EOF
pdflatex -interaction=nonstopmode -halt-on-error probe.tex > pdf.txt 2>&1 || { tail -n 80 pdf.txt; exit 1; }
pdftotext probe.pdf probe.txt
python3 - <<'PY'
from pathlib import Path
s="".join(Path("probe.txt").read_text().split())
for m in ("NativeTagMarker","ImageBodyMarker","HintBodyMarker"):
    assert m in s,m
for m in ("AcknowledgementMarker","TaxonomyMarker"):
    assert m not in s,m
PY
mkdir html
cp probe.tex html/
for f in probe.oc probe.ids; do if [ -f "$f" ]; then cp "$f" html/; fi; done
cd html
make4ht -l -c ximera -f html5+dvisvgm_hashes -s probe.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1 || { tail -n 80 html.txt; exit 1; }
python3 - <<'PY'
from pathlib import Path
s=Path("probe.html").read_text()
assert "ImageBodyMarker" in s and "image-environment" in s
assert "HintBodyMarker" in s
assert "standalone.css" not in s and "standalone.min.js" not in s
PY
echo "PASS: metadata, native equation tag, image/hint contract, obsolete Sage widgets and standalone cleanup"
