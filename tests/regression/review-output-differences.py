#!/usr/bin/env python3
"""Generate unabridged diagnostic reports from existing matrix and bake outputs.

This is a migration review, NOT an equivalence gate. No input or output file
is modified. A differing authored fixture is always reported and cannot
be treated as a match. The strict compare-matrix CLI remains unchanged.
"""
import argparse
import contextlib
import difflib
import importlib.util
from pathlib import Path
import shutil
import subprocess

spec = importlib.util.spec_from_file_location("matrix", Path(__file__).with_name("compare-matrix.py"))
matrix = importlib.util.module_from_spec(spec)
spec.loader.exec_module(matrix)


def full_diff(a, b, title):
    if a == b:
        return False
    print("\nDIFFERENCE:", title)
    for line in difflib.unified_diff(a, b, fromfile="baseline", tofile="candidate", n=3, lineterm=""):
        print(line)
    return True


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline_matrix", type=Path)
    parser.add_argument("candidate_matrix", type=Path)
    parser.add_argument("baked", type=Path, help="Existing check-baked-fixtures output directory")
    parser.add_argument("output", type=Path, help="New report directory")
    args = parser.parse_args()
    if not shutil.which("mutool"):
        parser.error("mutool is required")
    left, right = args.baseline_matrix.resolve(), args.candidate_matrix.resolve()
    ma, mb = matrix.manifest(left), matrix.manifest(right)
    a, b = args.baked / "baseline", args.baked / "candidate"
    if not a.is_dir() or not b.is_dir():
        parser.error("Both baked output directories must exist")
    out = args.output
    out.mkdir(parents=True, exist_ok=False)
    (out / "matrix").mkdir()
    (out / "baked").mkdir()
    for root, name in ((left, "baseline"), (right, "candidate")):
        for file in ("manifest.tsv", "toolchain.txt"):
            if (root / file).exists():
                shutil.copyfile(root / file, out / (name + "-" + file))
    summary = []
    errors = 0
    for name, row in mb.items():
        with (out / "matrix" / (name + ".txt")).open("w", encoding="utf-8") as f, contextlib.redirect_stdout(f):
            print("Matrix case:", name)
            if ma.get(name) != row or row["pdf"] != "PASS" or row["html"] != "PASS":
                print("Missing, different or unsuccessful manifest entry:", ma.get(name), row)
                status = "ERROR"
            else:
                try:
                    changed = matrix.compare_case(left, right, name, row, 144,
                                                  diagnose_changed_inputs=True, report=full_diff)
                    status = "REVIEW" if changed else "MATCH"
                except (OSError, ValueError, subprocess.CalledProcessError) as exc:
                    print("ERROR:", exc)
                    status = "ERROR"
            print("Status:", status)
        summary.append(("matrix", name, status))
        errors += status == "ERROR"

    # Include included activities as well as the three top-level bake fixtures.
    files_a = {p.relative_to(a) for p in a.rglob("*.html")}
    files_b = {p.relative_to(b) for p in b.rglob("*.html")}
    for rel in sorted(files_a | files_b):
        target = out / "baked" / rel.with_suffix(".txt")
        target.parent.mkdir(parents=True, exist_ok=True)
        with target.open("w", encoding="utf-8") as f, contextlib.redirect_stdout(f):
            print("Baked HTML:", rel)
            if rel not in files_a or rel not in files_b:
                print("HTML file added or removed")
                status = "REVIEW"
            else:
                try:
                    old, new = a / rel, b / rel
                    changed = full_diff(matrix.markup(old), matrix.markup(new), "Full baked HTML token stream")
                    # In addition to token differences, show each MathJax
                    # definition on its own line for a readable macro audit.
                    def math_blocks(path):
                        parser = matrix.Markup()
                        parser.feed(path.read_text(encoding="utf-8"))
                        parser.close()
                        active = False
                        result = []
                        for event in parser.events:
                            if event[0] == "start" and event[1] == "script":
                                active = dict(event[2]).get("type") == "math/tex"
                            elif event[0] == "end" and event[1] == "script":
                                active = False
                            elif event[0] == "text" and active:
                                result.extend(event[1].splitlines())
                        return result
                    full_diff(math_blocks(old), math_blocks(new), "Baked MathJax script lines")
                    status = "REVIEW" if changed else "MATCH"
                except (OSError, ValueError) as exc:
                    print("ERROR:", exc)
                    status = "ERROR"
            print("Status:", status)
        summary.append(("baked", str(rel), status))
        errors += status == "ERROR"
    if not files_a or not files_b:
        summary.append(("baked", "missing-html", "ERROR"))
        errors += 1
    with (out / "summary.tsv").open("w", encoding="utf-8") as f:
        f.write("kind\tcase\tstatus\n")
        for row in summary:
            f.write("\t".join(row) + "\n")
    print((out / "summary.tsv").read_text(), end="")
    print("Diagnostic report directory:", out)
    print("REVIEW means differences require inspection; it does not mean a regression failed.")
    return int(bool(errors))


if __name__ == "__main__":
    raise SystemExit(main())
