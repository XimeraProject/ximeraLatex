#!/usr/bin/env bash
# Capture current behavior before changing feature implementation.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="${1:-$(mktemp -d "${TMPDIR:-/tmp}/ximera-matrix.XXXXXXXX")}"
mkdir -p "$out"
out="$(cd "$out" && pwd)"
if [ -e "$out/manifest.tsv" ]; then echo "Refusing to overwrite existing matrix: $out"; exit 1; fi
echo "Matrix outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:${TEXINPUTS:-}"
{
  git -C "$root" rev-parse HEAD
  pdflatex --version
  make4ht --version
  locale
  for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg sagetex.sty; do
    kpsewhich "$file"
  done
} > "$out/toolchain.txt"
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file" || { echo "Wrong package source: $file"; exit 1; }
done
printf 'case\tfixture\toptions\tpdf\thtml\n' > "$out/manifest.tsv"
status=0
run_case() {
  local name="$1" doc="$2" options="$3" extra="${4:-}" pdf=PASS html=PASS
  if [[ -n "${XM_MATRIX_CASES:-}" && " ${XM_MATRIX_CASES} " != *" $name "* ]]; then return 0; fi
  local dir="$out/$name"
  mkdir -p "$dir"
  cp "$root/tests/regression/fixtures/"*.tex "$dir/"
  # Same document filename and title in every case; only options/setup differ.
  python3 - "$dir/$doc.tex" "$options" "$extra" <<'PY'
import pathlib, re, sys
p = pathlib.Path(sys.argv[1])
s = p.read_text()
options, extra = sys.argv[2:]
if options:
    s, count = re.subn(r"^\\documentclass\{(ximera|xourse)\}", lambda m: r"\documentclass[" + options + "]{" + m[1] + "}", s, count=1, flags=re.M)
    if count != 1:
        raise SystemExit("Unexpected fixture class line")
if extra:
    s = s.replace(r"\begin{document}", extra + "\n" + r"\begin{document}", 1)
p.write_text(s)
PY
  (
    cd "$dir"
    # For book cases produce child outcome/ID buffers as in the smoke runner.
    if [ "$doc" = book ]; then
      for child in chapter activity practice segment; do
        pdflatex -interaction=nonstopmode -halt-on-error -file-line-error "$child.tex" > "$child.prep.txt" 2>&1 || exit 1
      done
    fi
    for pass in 1 2; do
      pdflatex -interaction=nonstopmode -halt-on-error -file-line-error -recorder "$doc.tex" > "$doc.pdf-pass-$pass.txt" 2>&1 || exit 1
    done
  ) || pdf=FAIL
  if [ "$pdf" = FAIL ]; then
    echo "PDF failure in $name; compiler output follows:"
    for log in "$dir/"*.prep.txt "$dir/"*.pdf-pass-*.txt; do
      if [ -f "$log" ]; then echo "--- $log"; tail -n 35 "$log"; fi
    done
    printf '%s\t%s\t%s\tFAIL\tSKIP\n' "$name" "$doc" "$options" >> "$out/manifest.tsv"
    status=1
    # Do not attempt HTML when the prerequisite PDF sidecars may be incomplete.
    if [ "$name" = default ] && [ "${XM_MATRIX_KEEP_GOING:-0}" != 1 ]; then echo "Default control failed; stopping matrix."; exit 1; fi
    return 0
  fi
  mkdir "$dir/html"
  cp "$dir/"*.tex "$dir/html/"
  for aux in "$dir/"*.oc "$dir/"*.ids; do
    if [ -f "$aux" ]; then cp "$aux" "$dir/html/"; fi
  done
  (
    cd "$dir/html"
    make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > "$doc.html-build.txt" 2>&1
  ) || html=FAIL
  if [ "$html" = FAIL ]; then echo "--- $dir/html/$doc.html-build.txt"; tail -n 60 "$dir/html/$doc.html-build.txt"; fi
  printf '%s\t%s\t%s\t%s\t%s\n' "$name" "$doc" "$options" "$pdf" "$html" >> "$out/manifest.tsv"
  echo "$name: PDF $pdf / HTML $html"
  if [ "$pdf" = FAIL ] || [ "$html" = FAIL ]; then
    status=1
    if [ "$name" = default ] && [ "${XM_MATRIX_KEEP_GOING:-0}" != 1 ]; then echo "Default control failed; stopping matrix."; exit 1; fi
  fi
}
run_case default options ""
for option in handout hints newpage numbers noauthor nooutcomes instructornotes noinstructornotes wordchoicegiven onlineProblemNumbers xake tikzexport; do
  run_case "$option" options "$option"
done
run_case handout-hints options handout,hints
run_case handout-newpage options handout,newpage
run_case handout-instructor options handout,instructornotes
run_case handout-noinstructor options handout,noinstructornotes
run_case handout-tikzexport options handout,tikzexport
run_case forwarded options 12pt,twoside
run_case book-default book ""
run_case book-notoc book notoc
run_case book-nonewpage book nonewpage
run_case book-handout book handout
run_case recovered recovered ""
run_case recovered-numbered recovered onlineProblemNumbers
echo "Matrix manifest: $out/manifest.tsv"
exit "$status"
