#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-localization.XXXXXXXX)"
echo "Localization outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
for doc in localization localization-no-babel; do
  mkdir -p "$out/$doc/pdf" "$out/$doc/html"
  for backend in pdf html; do
    (
      cd "$out/$doc/$backend"
      cp "$root/tests/regression/feature-fixtures/$doc.tex" .
      if [ "$backend" = pdf ]; then
        pdflatex -halt-on-error -interaction=nonstopmode "$doc.tex" > build.txt 2>&1 || { tail -80 build.txt; exit 1; }
      else
        make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > build.txt 2>&1 || { tail -80 build.txt; exit 1; }
      fi
      grep -q LOCALIZATION-FIXTURE-COMPLETE "$doc.log"
      python3 - "$doc" "$backend" <<'PY'
import sys
from pathlib import Path
from html.parser import HTMLParser
doc, backend = sys.argv[1:]
log = Path(doc + ".log").read_text(encoding="utf-8", errors="replace")
if doc == "localization-no-babel":
    assert "XM-NO-BABEL=Theorem" in log
    assert "Package Localization Warning" not in log
else:
    groups = {
      ("initial", "restored", "canadien", "foreign"): ("Problème", "Théorème", "Indice", "Retour"),
      ("scoped", "dutch"): ("Probleem", "Stelling", "Hint", "Feedback"),
      ("missing", "american", "english", "afterforeign"): ("Problem", "Theorem", "Hint", "Feedback"),
      ("portuguese", "brazil", "portuges", "brazilian"): ("Problema", "Teorema", "Dica", "Opinião"),
    }
    for cases, (problem, theorem, hint, feedback) in groups.items():
        for case in cases:
            for key, value in (("problem",problem),("theorem",theorem),("lower",theorem),("hint",hint),("feedback",feedback)):
                marker = f"XM-LOC-{case}-{key}={value}"
                assert marker in log, marker
    assert "Package Localization Warning: No Ximera dictionary xmDictionary-ngerman.trsl" in log.replace("\n", "")
    for alias in ("american", "canadien", "portuges", "brazilian"):
        assert f"No Ximera dictionary xmDictionary-{alias}.trsl" not in log.replace("\n", "")
    if backend == "html":
        class Labels(HTMLParser):
            def __init__(self):
                super().__init__()
                self.labels = []
            def handle_starttag(self, tag, attrs):
                a = dict(attrs)
                if "titletext" in a:
                    self.labels.append(a["titletext"].strip())
        p = Labels()
        p.feed(Path(doc + ".html").read_text(encoding="utf-8"))
        for label in ("Problème", "Probleem", "Theorem"):
            assert label in p.labels, (label, p.labels)
print(f"PASS: {doc} ({backend})")
PY
    )
  done
done
