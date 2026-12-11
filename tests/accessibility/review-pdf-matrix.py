#!/usr/bin/env python3
"""Summarize retained historical PDF evidence without compiling anything."""
import argparse
from collections import defaultdict
import json
from pathlib import Path
import re


def read(path):
    return json.loads(path.read_text())


def first_errors(folder):
    for name in ("latex-1.stdout.log", "latex-1.stderr.log",
                 "latex-2.stdout.log", "latex-2.stderr.log", "probe.log"):
        path = folder / name
        if not path.is_file():
            continue
        lines = path.read_text(errors="replace").splitlines()
        for i, line in enumerate(lines):
            if re.search(r"^!|^.*\.tex:\d+:|^.*\.cls:\d+:|^.*\.sty:\d+:|automatic begin\s*\(", line):
                return " ".join(x.strip() for x in lines[i:i+4])[:650]
    return "(no matching diagnostic line; inspect logs)"


def main():
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("matrix", type=Path)
    args = p.parse_args()
    root = args.matrix.resolve()
    manifest = read(root / "matrix.json")
    revs = list(manifest["revisions"])
    short = ["older", "pre", "post", "integration", "master", "fixes"]
    if len(revs) != len(short):
        short = revs
    table = read(root / "status-matrix.json")
    rows = table["rows"]
    print("Revision order:", ", ".join(short))
    print("=== STATUS TRANSITIONS AND NONPASS CASES ===")
    for layer in ("validation", "semantics", "mathml", "objects", "hidden"):
        print("\n---", layer, "---")
        for row in rows:
            if row["layer"] != layer:
                continue
            states = [row[r] for r in revs]
            if len(set(states)) == 1 and states[0] == "pass":
                continue
            print(row["scope"], row["case"], " | ".join(states))
    print("\n=== COMPILATION ERRORS BY CASE AND SIGNATURE ===")
    errors = defaultdict(lambda: defaultdict(list))
    for rev, label in zip(revs, short):
        folder = root / "results" / rev
        summary = read(folder / "summary.json")
        for case, item in summary["cases"].items():
            if item["status"] != "compile_error":
                continue
            diagnostic = {"error": item.get("error"),
                          "paragraph_hook_imbalance": item.get("paragraph_hook_imbalance"),
                          "first_log_error": first_errors(folder / case)}
            # Worktree paths differ even when the TeX error is identical.
            key = json.dumps(diagnostic, ensure_ascii=False).replace(str(folder), "$RESULTS")
            key = key.replace(str(root / "worktrees" / rev), "$CHECKOUT")
            errors[case][key].append(label)
    for case, signatures in errors.items():
        print(case)
        for signature, revisions in signatures.items():
            print(" ", ",".join(revisions), signature)
    print("\n=== SEMANTIC FAILURE DETAILS (GROUPED EXACT CHECK RECORDS) ===")
    details = defaultdict(lambda: defaultdict(list))
    for rev, label in zip(revs, short):
        report = read(root / "results" / rev / "semantics.json")
        for name, item in report["cases"].items():
            if item["status"] not in ("fail", "expected_defect", "control_changed"):
                continue
            checks = {k: v for k, v in item["checks"].items() if v["status"] != "pass"}
            details[name][json.dumps(checks, ensure_ascii=False, sort_keys=True)].append(label)
    for name, signatures in details.items():
        print(name)
        for signature, revisions in signatures.items():
            print(" ", ",".join(revisions), signature)
    print("\n=== VALIDATOR COMPARISON COUNTS ===")
    for path in sorted((root / "comparisons").glob("*.json")):
        report = read(path)
        counts = defaultdict(int)
        for case in report["cases"].values():
            counts[case["status"]] += 1
            if case["status"] == "compared":
                for key in ("introduced_failures", "resolved_failures", "changed_existing_failures"):
                    counts[key] += len(case[key])
        print(path.stem, dict(counts),
              "warnings:", report.get("incomparable", []) + report.get("control_warnings", []))


if __name__ == "__main__":
    main()
