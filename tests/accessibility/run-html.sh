#!/usr/bin/env bash
# Generate the same authored HTML fixture through direct TeX4ht and real bake.
# No serve, publication, installation, or browser/runtime claim.
set -euo pipefail
if [ "$#" -lt 2 ] || [ "$#" -gt 3 ]; then
  echo "Usage: run-html.sh CHECKOUT NEW_OUTPUT_DIRECTORY [online-semantics|image-labels|online-popover|math-responses]" >&2
  exit 2
fi
harness="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$1" && pwd)"
out="$(realpath -m "$2")"
profile="${3:-online-semantics}"
case "$profile" in
  online-semantics|image-labels|online-popover|math-responses) ;;
  *) echo "Unknown fixture profile: $profile" >&2; exit 2 ;;
esac
fixture="$harness/html-fixtures/$profile.tex"
if [[ "$out" == "$root" || "$out" == "$root/"* ]]; then
  echo "Output must be outside source checkout" >&2; exit 2
fi
if [ -n "$(git -C "$root" status --porcelain)" ]; then
  echo "Require clean source checkout" >&2; exit 2
fi
mkdir -p "$out"
if [ -n "$(ls -A "$out")" ]; then
  echo "Require empty output directory" >&2; exit 2
fi
export TEXINPUTS="$root:$root/src/localization//:"
export LUAINPUTS="$root/luaxake//:"
unset XM_SETTINGSFILE
{
  git -C "$root" rev-parse HEAD
  git -C "$harness" rev-parse HEAD
  printf 'fixture_profile=%s\n' "$profile"
  sha256sum "$fixture" "$harness/run-html.sh"
  pdflatex --version
  make4ht --version
  texlua --version
  for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
    actual="$(realpath "$(kpsewhich "$file")")"
    printf '%s\n' "$actual"
    test "$actual" = "$root/$file" || exit 2
    sha256sum "$actual"
  done
  for file in luaxake-transform-html.lua luaxake-bake.lua; do
    actual="$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")"
    printf '%s\n' "$actual"
    test "$actual" = "$root/luaxake/$file" || exit 2
    sha256sum "$actual"
  done
} > "$out/provenance.txt" 2>&1
printf 'backend\tstatus\texit\n' > "$out/builds.tsv"
failed=0
for backend in direct baked; do
  mkdir "$out/$backend"
  cp "$fixture" "$out/$backend/probe.tex"
  echo "Building $backend"
  if (
    cd "$out/$backend"
    if [ "$backend" = direct ]; then
      pdflatex -recorder -interaction=nonstopmode -halt-on-error -file-line-error probe.tex > pdf.txt 2>&1 || exit $?
      make4ht -l -c ximera -f html5+dvisvgm_hashes -s probe.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1 || exit $?
    else
      texlua "$root/luaxake/luaxake" bake --compile pdf,html --noclean -j 1 --configfile "$root/ximera.cfg" probe.tex > bake.txt 2>&1 || exit $?
    fi
    test -s probe.html
  ); then
    printf '%s\tcompiled\t0\n' "$backend" >> "$out/builds.tsv"
  else
    code=$?
    printf '%s\tcompile_error\t%s\n' "$backend" "$code" >> "$out/builds.tsv"
    failed=1
  fi
done
cat "$out/builds.tsv"
echo "Retained HTML artifacts: $out"
exit "$failed"
