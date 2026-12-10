#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-default-files.XXXXXXXX)"
echo "Default file outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
for variant in default absent options shared-off author-css-off custom nearest xourse tikzexport; do
  for backend in pdf html; do
    (
      dir="$out/$variant/$backend"
      mkdir -p "$dir/child/grandchild"
      cd "$dir"
      cp "$root/tests/regression/feature-fixtures/default-files.tex" child/grandchild/probe.tex
      if [ "$variant" != absent ]; then
        printf '%s\n' '\typeout{DEFAULT-PREAMBLE-MARKER}' '\makeatother' > xmPreamble.tex
        printf '%s\n' '\typeout{DEFAULT-PRINTSTYLE-MARKER}' '\makeatother' > xmPrintstyle.sty
        printf '%s\n' '/* DEFAULT-CSS-MARKER */' '#probe > span { width: 50%; content: "< & > \\ % # é"; }' '@media (min-width: 30em) { .probe { color: red; } }' > xmCSS.css
      fi
      case "$variant" in
        options)
          sed -i 's/\\documentclass{ximera}/\\documentclass[nodefaultpreamble,nodefaultprintstyle,nodefaultcss]{ximera}/' child/grandchild/probe.tex ;;
        shared-off)
          printf '%s\n' '\xmLoadPrintstylefalse\xmLoadCSSfalse' >> xmPreamble.tex ;;
        author-css-off)
          sed -i '/\\title/i\\\xmLoadCSSfalse' child/grandchild/probe.tex ;;
        custom)
          mv xmPreamble.tex custom-preamble.tex
          mv xmPrintstyle.sty custom-printstyle.sty
          mv xmCSS.css custom-style.css
          printf '%s\n' '\def\xmDefaultPrintstyle{custom-printstyle.sty}' '\def\xmDefaultCSS{custom-style.css}' >> custom-preamble.tex
          sed -i '1i\\\def\\xmDefaultPreamble{custom-preamble.tex}' child/grandchild/probe.tex ;;
        nearest)
          printf '%s\n' '/* NEAR-CSS-MARKER */' > child/grandchild/xmCSS.css ;;
        xourse)
          sed -i 's/\\documentclass{ximera}/\\documentclass{xourse}/' child/grandchild/probe.tex ;;
        tikzexport)
          sed -i 's/\\documentclass{ximera}/\\documentclass[tikzexport]{ximera}/' child/grandchild/probe.tex ;;
      esac
      cd child/grandchild
      if [ "$backend" = pdf ]; then
        pdflatex -halt-on-error -interaction=nonstopmode probe.tex > build.txt 2>&1 || { tail -80 build.txt; exit 1; }
      else
        make4ht -l -c ximera -f html5+dvisvgm_hashes -s probe.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > build.txt 2>&1 || { tail -80 build.txt; exit 1; }
      fi
      grep -q DEFAULT-FILES-COMPLETE probe.log
      python3 - "$variant" "$backend" <<'PY'
import sys
from pathlib import Path
from html.parser import HTMLParser
variant, backend = sys.argv[1:]
log = Path("probe.log").read_text(errors="replace")
preamble = variant not in ("absent", "options")
printstyle = backend == "pdf" and variant not in ("absent", "options", "shared-off", "tikzexport")
css = backend == "html" and variant not in ("absent", "options", "shared-off", "author-css-off")
assert ("DEFAULT-PREAMBLE-MARKER" in log) == preamble, (variant, backend, "preamble")
assert ("DEFAULT-PRINTSTYLE-MARKER" in log) == printstyle, (variant, backend, "printstyle")
if preamble and printstyle:
    assert log.index("DEFAULT-PREAMBLE-MARKER") < log.index("DEFAULT-PRINTSTYLE-MARKER")
assert ("Loading Ximera defaultCSS " in log) == css, (variant, backend, "css")
if backend == "html":
    class Styles(HTMLParser):
        def __init__(self):
            super().__init__()
            self.blocks = []
            self.active = False
        def handle_starttag(self, tag, attrs):
            if tag == "style" and dict(attrs).get("data-xm-default-css") == "true":
                self.blocks.append("")
                self.active = True
        def handle_endtag(self, tag):
            if tag == "style":
                self.active = False
        def handle_data(self, data):
            if self.active:
                self.blocks[-1] += data
    p = Styles()
    raw = Path("probe.html").read_text()
    assert "standalone.min.js" not in raw and "standalone.css" not in raw, variant
    p.feed(raw)
    if css:
        assert raw.index("data-xm-default-css") < raw.index("class='preamble'") if "class='preamble'" in raw else raw.index("data-xm-default-css") < raw.index('class="preamble"'), variant
    assert len(p.blocks) == int(css), (variant, p.blocks)
    if css and variant == "nearest":
        assert "NEAR-CSS-MARKER" in p.blocks[0]
        assert "DEFAULT-CSS-MARKER" not in p.blocks[0]
    elif css:
        for text in ("DEFAULT-CSS-MARKER", "#probe > span", "50%", '< & >', "\\\\ % # é", "@media"):
            assert text in p.blocks[0], (text, p.blocks[0])
print(f"PASS: {variant} ({backend})")
PY
    )
  done
done
