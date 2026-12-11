#!/usr/bin/env python3
"""Review per-word PDF bounding boxes in selected differing matrix pages.

Requires Poppler pdftotext. This is a diagnostic, not a pass/fail or
pixel-equivalence check. Non-text graphics, color, font appearance and
overprinting require separate visual review.
"""
import argparse
import collections
import csv
import difflib
from pathlib import Path
import subprocess
import xml.etree.ElementTree as ET


def pdf_path(matrix, case):
    with (matrix / "manifest.tsv").open(newline="") as handle:
        rows = [r for r in csv.DictReader(handle, delimiter="\t")
                if r["case"] == case]
    if len(rows) != 1 or rows[0]["pdf"] != "PASS":
        raise ValueError(f"Missing, duplicate or unsuccessful PDF case: {case}")
    return matrix / case / (rows[0]["fixture"] + ".pdf")


def words(path, number):
    xml = subprocess.check_output(
        ["pdftotext", "-f", str(number), "-l", str(number),
         "-bbox", "-enc", "UTF-8", str(path), "-"], timeout=60
    )
    root = ET.fromstring(xml)
    pages = root.findall(".//{*}page")
    if len(pages) != 1:
        raise ValueError(f"Expected one extracted page: {path}, page {number}")
    page = pages[0]
    size = tuple(float(page.attrib[k]) for k in ("width", "height"))
    items = [(w.text or "", tuple(float(w.attrib[k])
              for k in ("xMin", "yMin", "xMax", "yMax")))
             for w in page.findall(".//{*}word")]
    return size, items


def describe(left, right):
    matcher = difflib.SequenceMatcher(
        None, [w[0] for w in left], [w[0] for w in right], autojunk=False
    )
    groups = collections.defaultdict(list)
    text_changes = []
    for op, i, j, k, l in matcher.get_opcodes():
        if op != "equal":
            text_changes.append((op, [w[0] for w in left[i:j]],
                                 [w[0] for w in right[k:l]]))
            continue
        for (word, a), (_, b) in zip(left[i:j], right[k:l]):
            delta = tuple(round(y - x, 2) for x, y in zip(a, b))
            groups[delta].append(word)
    return groups, text_changes


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("before", type=Path)
    parser.add_argument("after", type=Path)
    parser.add_argument("pages", nargs="+", help="case:page[,page...]")
    args = parser.parse_args()
    for selection in args.pages:
        case, numbers = selection.split(":", 1)
        before, after = pdf_path(args.before, case), pdf_path(args.after, case)
        for number in map(int, numbers.split(",")):
            size_a, a = words(before, number)
            size_b, b = words(after, number)
            groups, edits = describe(a, b)
            print(f"\n{case} page {number}: {len(a)} -> {len(b)} words")
            print(f"  page size (pt): {size_a} -> {size_b}")
            print(f"  extracted word-sequence edits: {len(edits)}")
            for op, old, new in edits:
                print(f"    {op}: {old!r} -> {new!r}")
            for delta, sample in sorted(groups.items(), key=lambda x: -len(x[1])):
                print(f"  delta (xmin,ymin,xmax,ymax) pt {delta}: "
                      f"{len(sample)} words; e.g. {' '.join(sample[:10])}")
            print("  Identical boxes do not establish identical appearance.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
