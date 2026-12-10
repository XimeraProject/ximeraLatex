#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d "${TMPDIR:-/tmp}/ximera-smoke.XXXXXXXX")"
echo "Smoke-test outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:${TEXINPUTS:-}"
cd "$out"
cp "$root/tests/regression/fixtures/"*.tex .
{
  pdflatex --version
  make4ht --version
  for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg sagetex.sty; do
    kpsewhich "$file"
  done
} > toolchain.txt
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  resolved="$(kpsewhich "$file")"
  test "$(realpath "$resolved")" = "$root/$file" || { echo "Unexpected source of $file: $resolved"; exit 1; }
done
status=0
for doc in video outcomes author-none author-present author-empty author-noauthor author-book chapter activity practice segment book; do
  echo "PDF: $doc"
  for pass in 1 2; do
    if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error -recorder "$doc.tex" > "$doc.pdf-pass-$pass.txt" 2>&1; then
      echo "PDF failure: $doc pass $pass"
      status=1
      break
    fi
  done
done
# Exercise deliberate common-preamble author inheritance in isolation.
mkdir shared-default
cp author-*.tex shared-default/
(
  cd shared-default
  # Omit the explicit collection author so the shared preamble supplies its default.
  sed -i '/^\\author{Book Owner}/d' author-book.tex
  printf '%s\n' '\author{Shared Course Author}' > xmPreamble.tex
  for pass in 1 2; do
    pdflatex -interaction=nonstopmode -halt-on-error -file-line-error -recorder author-book.tex > "author-book.pdf-pass-$pass.txt" 2>&1 || exit 1
  done
) || { echo "Shared-default author test failed"; status=1; }
mkdir html
cp ./*.tex html/
# Preserve PDF-generated outcome buffers and JavaScript variable declarations.
# IfFileExists may resolve a parent-directory file that FancyVerb cannot open.
for aux in ./*.oc ./*.ids; do
  if [ -f "$aux" ]; then cp "$aux" html/; fi
done
cd html
for doc in video outcomes author-none author-present author-empty author-noauthor author-book chapter activity practice segment book; do
  echo "HTML: $doc"
  if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > "$doc.html-build.txt" 2>&1; then
    echo "HTML failure: $doc"
    status=1
  fi
done
if ! python3 - video.html <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import sys
class Videos(HTMLParser):
    def __init__(self):
        super().__init__()
        self.players = []
        self.legacy = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        classes = a.get("class", "").split()
        if "youtube-player" in classes:
            self.legacy.append(a)
        if "xmyoutube" in classes:
            self.players.append((tag, a))
p = Videos()
p.feed(Path(sys.argv[1]).read_text(encoding="utf-8"))
assert not p.legacy and len(p.players) == 1, (p.legacy, p.players)
tag, a = p.players[0]
assert tag == "iframe" and a.get("data-youtube") == "zt9ZJPXPZ0Q", (tag, a)
assert a.get("src") == "https://www.youtube-nocookie.com/embed/zt9ZJPXPZ0Q?enablejsapi=1", a
assert "allowfullscreen" in a, a
print("PASS: API-enabled YouTube iframe contract")
PY
then
  echo "Missing API-enabled YouTube iframe contract"
  status=1
fi
if command -v python3 >/dev/null && { command -v pdftotext >/dev/null || command -v mutool >/dev/null; }; then
  python3 "$root/tests/regression/check-authors.py" "$out" || status=1
else
  echo "Author assertions not run: python3 and either pdftotext or mutool are required"
  status=1
fi
echo "Inspect logs and output under $out; exit status $status"
exit "$status"
