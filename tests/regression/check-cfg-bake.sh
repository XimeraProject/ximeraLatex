#!/usr/bin/env bash
# Exercise the actual LuaXake course CSS/metadata path, without frost or serve.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-cfg-bake.XXXXXXXX)"
echo "CFG bake outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
export LUAINPUTS="$root/luaxake//:"
unset XM_SETTINGSFILE
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for file in luaxake-transform-html.lua luaxake-bake.lua; do
  test "$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")" = "$root/luaxake/$file"
done
cd "$out"
mkdir child
cat > xmCSS.css <<'CSS'
/* CFG-BAKE-CSS */
#probe > span { width: 50%; content: "< & > \\ % # é"; }
@media (min-width: 30em) { .probe { color: red; } }
CSS
cat > child/probe.tex <<'TEX'
\documentclass{ximera}
\title{CFG bake title}
\begin{document}
\begin{abstract}CFG bake abstract.\end{abstract}
\maketitle
CFG bake body.
\youtube{zt9ZJPXPZ0Q}
\begin{minipage}{0.5\textwidth}
Minipage marker.
\end{minipage}
\end{document}
TEX
cat > book.tex <<'TEX'
\documentclass{xourse}
\title{CFG bake collection}
\begin{document}
\maketitle
\part{CFG bake part}
\activity{child/probe}
\end{document}
TEX
if ! texlua "$root/luaxake/luaxake" bake --compile pdf,html --noclean -j 1 --configfile "$root/ximera.cfg" book.tex child/probe.tex > bake.txt 2>&1; then
  tail -n 100 bake.txt
  exit 1
fi
python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
class Styles(HTMLParser):
    def __init__(self):
        super().__init__()
        self.styles = []
        self.active = None
        self.events = []
        self.abstracts = 0
        self.videos = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        classes = a.get("class", "").split()
        assert "youtube-player" not in classes, a
        if "xmyoutube" in classes:
            self.videos.append((tag, a))
        if tag == "div" and "preamble" in a.get("class", "").split():
            self.events.append("preamble")
        if tag == "div" and "abstract" in a.get("class", "").split():
            self.abstracts += 1
        if tag == "style":
            self.active = len(self.styles)
            self.styles.append([a, ""])
            if a.get("data-xm-default-css") == "true":
                self.events.append("course-css")
    def handle_endtag(self, tag):
        if tag == "style":
            self.active = None
    def handle_data(self, data):
        if self.active is not None:
            self.styles[self.active][1] += data
for path in ("book.html", "child/probe.html"):
    raw = Path(path).read_text(encoding="utf-8")
    assert "standalone.css" not in raw and "standalone.min.js" not in raw, path
    p = Styles()
    p.feed(raw)
    css = [body for a, body in p.styles if a.get("data-xm-default-css") == "true"]
    assert len(css) == 1, (path, css)
    for line in Path("xmCSS.css").read_text(encoding="utf-8").splitlines():
        assert line in css[0], (path, line, css[0])
    assert p.events == ["course-css", "preamble"], (path, p.events)
    assert p.abstracts == int(path == "child/probe.html"), (path, p.abstracts)
    assert len(p.videos) == int(path == "child/probe.html"), (path, p.videos)
    if path == "child/probe.html":
        tag, a = p.videos[0]
        assert tag == "iframe" and a.get("data-youtube") == "zt9ZJPXPZ0Q", (tag, a)
        assert a.get("src") == "https://www.youtube-nocookie.com/embed/zt9ZJPXPZ0Q?enablejsapi=1", a
        assert "allowfullscreen" in a, a
        assert any("minipage" in body and "50%" in body
                   for a, body in p.styles
                   if a.get("data-xm-default-css") != "true"), p.styles
    else:
        assert "CFG bake title" in raw and "CFG bake abstract." in raw, path
    print("PASS:", path, "literal course CSS, separate preamble, abstract and no legacy asset links")
PY
echo "PASS: real LuaXake cfg bake contract"
