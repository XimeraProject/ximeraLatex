#!/usr/bin/env bash
# Check generated markup, not remote player execution or grading.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-youtube-api.XXXXXXXX)"
echo "YouTube API outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
cd "$out"
for f in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$f")")" = "$root/$f"
done
cp "$root/tests/regression/fixtures/video.tex" activity.tex
cat > book.tex <<'EOF'
\documentclass{xourse}
\title{Collection video contract}
\author{Fixture Author}
\begin{document}
\maketitle
\activity{video}
\end{document}
EOF
for doc in activity book; do
  mkdir "$doc"
  cp "$doc.tex" "$doc/probe.tex"
  (
    cd "$doc"
    if [ "$doc" = book ]; then
        cp ../activity.tex video.tex
        pdflatex -interaction=nonstopmode -halt-on-error video.tex > video-prep.txt 2>&1 || { tail -n 80 video-prep.txt; exit 1; }
    fi
    pdflatex -interaction=nonstopmode -halt-on-error probe.tex > pdf.txt 2>&1 || { tail -n 80 pdf.txt; exit 1; }
    mkdir html
    cp probe.tex html/
    if [ "$doc" = book ]; then cp video.tex html/; fi
    for f in probe.ids probe.oc video.ids video.oc; do if [ -f "$f" ]; then cp "$f" html/; fi; done
    cd html
    make4ht -l -c ximera -f html5+dvisvgm_hashes -s probe.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1 || { tail -n 80 html.txt; exit 1; }
  )
done
python3 - <<'PY'
from pathlib import Path
from html.parser import HTMLParser
class Probe(HTMLParser):
    def __init__(self):
        super().__init__()
        self.frames=[]
        self.links=[]
    def handle_starttag(self,t,attrs):
        a=dict(attrs)
        c=a.get("class","").split()
        assert "youtube-player" not in c
        if "xmyoutube" in c:self.frames.append((t,a))
        if t=="a" and "activity" in c and "card" in c:self.links.append(a)
for name in ("activity","book"):
    p=Probe()
    p.feed(Path(name+"/html/probe.html").read_text())
    if name=="activity":
        assert len(p.frames)==1,p.frames
        t,a=p.frames[0]
        assert t=="iframe" and a.get("data-youtube")=="zt9ZJPXPZ0Q",a
        assert a.get("src")=="https://www.youtube-nocookie.com/embed/zt9ZJPXPZ0Q?enablejsapi=1",a
        assert "allowfullscreen" in a,a
    else:
        assert not p.frames,p.frames
        assert len(p.links)==1 and p.links[0].get("href") in ("video","video.html"),p.links
# The collection PDF includes the authored activity, including its printed video link.
import shutil
import subprocess
for name in ("activity","book"):
    path = name+"/probe.pdf"
    if shutil.which("pdftotext"):
        cmd = ["pdftotext",path,"-"]
    else:
        cmd = ["mutool","draw","-F","txt","-o","-",path]
    pdf = "".join(subprocess.check_output(cmd,text=True).split())
    assert "zt9ZJPXPZ0Q" in pdf, (name,"missing printed video ID")
print("PASS: activity iframe API attributes, collection activity card, and PDF video links")
PY
echo "NOTE: This test does not verify remote player behavior or UF grading."
