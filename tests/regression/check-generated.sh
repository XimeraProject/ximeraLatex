#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d "${TMPDIR:-/tmp}/ximera-docstrip.XXXXXXXX")"
echo "Docstrip work directory: $out"
cp -r "$root/src" "$out/"
cp "$root/ximera.dtx" "$root/ximera.ins" "$out/"
cd "$out"
tex -interaction=nonstopmode -halt-on-error ximera.ins > generation.txt 2>&1 || { cat generation.txt; exit 1; }
status=0
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  if diff -u "$root/$file" "$out/$file"; then
    echo "MATCH $file"
  else
    echo "DIFF $file"
    status=1
  fi
done
# Exercise the root driver independently; do not trust a stale checked-in installer.
mkdir "$out/from-dtx"
cp -r "$root/src" "$out/from-dtx/"
cp "$root/ximera.dtx" "$out/from-dtx/"
(
  cd "$out/from-dtx"
  tex -interaction=nonstopmode -halt-on-error ximera.dtx > generation.txt 2>&1 || { cat generation.txt; exit 1; }
)
for file in ximera.ins ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  if diff -u "$root/$file" "$out/from-dtx/$file"; then
    echo "MATCH from ximera.dtx: $file"
  else
    echo "DIFF from ximera.dtx: $file"
    status=1
  fi
done
echo "Docstrip check exit status $status"
exit "$status"
