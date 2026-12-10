#!/usr/bin/env bash
# Build a tiny disposable course through the real LuaXake bake pipeline.
# No wrapper symlink changes, frost, serve, or publish.
set -euo pipefail
if [ "$#" -ne 1 ]; then echo "Usage: check-baked-fixtures.sh BASELINE_WORKTREE"; exit 2; fi
candidate="$(cd "$(dirname "$0")/../.." && pwd)"
baseline="$(cd "$1" && pwd)"
out="$(mktemp -d -t ximera-baked-fixtures.XXXXXXXX)"
echo "Baked fixture outputs: $out"
for variant in baseline candidate; do
  if [ "$variant" = baseline ]; then root="$baseline"; else root="$candidate"; fi
  (
    export TEXINPUTS="$root:$root/src/localization//:"
    export LUAINPUTS="$root/luaxake//:"
    unset XM_SETTINGSFILE
    for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
      test "$(realpath "$(kpsewhich "$file")")" = "$root/$file" || { echo "Wrong TeX source: $file"; exit 1; }
    done
    for file in luaxake-transform-html.lua luaxake-bake.lua; do
      test "$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")" = "$root/luaxake/$file" || { echo "Wrong Lua source: $file"; exit 1; }
    done
    mkdir "$out/$variant"
    cd "$out/$variant"
    cp "$root/tests/regression/fixtures/"*.tex .
    # Book dependency discovery compiles its handful of children as needed.
    if ! texlua "$root/luaxake/luaxake" bake --compile pdf,html --noclean -j 1 --configfile "$root/ximera.cfg" options.tex recovered.tex book.tex > bake.txt 2>&1; then
      tail -n 100 bake.txt
      exit 1
    fi
    for doc in options recovered book; do
      test -s "$doc.html" || { echo "Missing final baked HTML: $doc ($variant)"; tail -n 100 bake.txt; exit 1; }
    done
    echo "PASS: $variant bake produced fixture HTML"
  )
done
python3 - "$candidate/tests/regression/compare-matrix.py" "$out" <<'PY'
import importlib.util
import sys
from pathlib import Path
spec = importlib.util.spec_from_file_location("matrix", sys.argv[1])
matrix = importlib.util.module_from_spec(spec)
spec.loader.exec_module(matrix)
out = Path(sys.argv[2])
a, b = out / "baseline", out / "candidate"
failed = False
for doc in ("options", "recovered", "book"):
    print(doc)
    paths = [folder / (doc + ".html") for folder in (a, b)]
    for path in paths:
        content = path.read_text(encoding="utf-8")
        for token in (r"\ifnumberedProblems", r"\ifxmShowOnlineProblemNumbers",
                      r"\ifnotoc", r"\ifxmShowBookTOC", r"\ifxmShowXourseTOC"):
            if token in content:
                print(f"  Unexpected compiler conditional in baked HTML: {token} ({path})")
                failed = True
        if doc == "recovered" and "fixtureRGB" not in content:
            print(f"  Missing recovered color macro: {path}")
            failed = True
    if matrix.report_diff(matrix.markup(paths[0]), matrix.markup(paths[1]), "baked HTML token stream"):
        failed = True
    else:
        print("  MATCH")
if failed:
    raise SystemExit("Baked fixture differences require review")
print("PASS: all three final baked HTML token streams match")
PY
