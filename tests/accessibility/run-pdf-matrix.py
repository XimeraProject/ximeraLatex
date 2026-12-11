#!/usr/bin/env python3
"""Run the fixed historical accessibility matrix without switching source branches."""
import argparse
from collections import Counter
import csv
import hashlib
import json
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
REVISIONS = {
    "pre-styling": "c2ee20000f5ce1ca5dea2f12505fbeb54c6cd9c1",
    "post-styling": "0456d986d5563f53964eed89c9c2a70838075521",
    "integration": "1b3da4c87b536873d834086e483ebb484121a09f",
}
OLDER = "52cf7ceef6093c9d442d0084f8f2e29da7796db9"
INSPECTORS = {"semantics": "check-pdf-semantics.py",
              "mathml": "check-pdf-mathml.py",
              "objects": "check-pdf-objects.py",
              "hidden": "check-pdf-hidden.py"}
# Diagnostic-only interventions are not ordinary product fixtures.
DIAGNOSTICS = {"xourse-roles-title-diagnostic", "xourse-roles-native-headings",
               "xourse-roles-tagging-default", "xourse-roles-tagging-styled",
               "xourse-roles-tagging-pretitles", "xourse-roles-tagging-multiline",
               "xourse-roles-tagging-newline", "xourse-roles-navigation-tagged",
               "xourse-roles-navigation-semantic-only"}


def run(command, cwd=ROOT):
    print("+", " ".join(map(str, command)), flush=True)
    return subprocess.run(list(map(str, command)), cwd=cwd, check=False).returncode


def resolve(ref):
    p = subprocess.run(["git", "rev-parse", "--verify", ref + "^{commit}"],
                       cwd=ROOT, capture_output=True, text=True)
    return p.stdout.strip() if p.returncode == 0 else None


def collect_statuses(out, manifest):
    """Retain per-case outcomes by layer, without treating missing checks as passes."""
    layers = ("validation", *INSPECTORS)
    data = {}
    names = set()
    for revision in manifest["revisions"]:
        folder = out / "results" / revision
        data[revision] = {}
        for layer in layers:
            path = folder / ("summary.json" if layer == "validation" else layer + ".json")
            if not path.is_file():
                continue
            report = json.loads(path.read_text())
            if report.get("commit") != manifest["revisions"][revision]:
                raise ValueError("Report commit mismatch: " + str(path))
            cases = report["cases"]
            data[revision][layer] = cases
            names.update(cases)
    rows = []
    for name in sorted(names):
        for layer in layers:
            # A layer can be genuinely inapplicable to a fixture. Include it
            # only if at least one report actually contains that fixture.
            if not any(name in d.get(layer, {}) for d in data.values()):
                continue
            row = {"case": name, "scope": ("diagnostic" if name in DIAGNOSTICS else
                   "native-control" if name.startswith("article-") else "product"),
                   "layer": layer}
            for rev, d in data.items():
                item = d.get(layer, {}).get(name)
                validation = d.get("validation", {}).get(name, {})
                row[rev] = (item.get("status", "unavailable") if item else
                            "unsupported" if validation.get("status") == "unsupported" else
                            "unavailable")
            rows.append(row)
    with (out / "status-matrix.tsv").open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=["case", "scope", "layer", *data], delimiter="\t")
        writer.writeheader()
        writer.writerows(rows)
    counts = {}
    for rev in data:
        counts[rev] = {layer: dict(Counter(row[rev] for row in rows if row["layer"] == layer))
                       for layer in layers}
    (out / "status-matrix.json").write_text(json.dumps({"rows": rows, "counts": counts}, indent=2) + "\n")
    for rev, counts_by_layer in counts.items():
        print(rev, json.dumps(counts_by_layer, sort_keys=True))
    return counts


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--output", type=Path, required=True,
                    help="New/empty directory outside checkout; detached worktrees are retained")
    ap.add_argument("--include-older", action="store_true")
    ap.add_argument("--master-ref", help="Optional fetched master ref or SHA, e.g. upstream/master")
    ap.add_argument("--candidate-ref", help="Exact final fixes candidate commit/ref")
    ap.add_argument("--inspect", action="store_true", help="Run all four semantic/object inspectors")
    ap.add_argument("--verapdf", default="verapdf", help="CLI executable or absolute path")
    ap.add_argument("--compile-only", action="store_true")
    args = ap.parse_args()
    out = args.output.resolve()
    if out.is_relative_to(ROOT) or (out.exists() and any(out.iterdir())):
        ap.error("Choose a new or empty output directory outside the repository")
    refs = dict(REVISIONS)
    if args.include_older:
        refs = {"older-baseline": OLDER, **refs}
    if args.master_ref:
        refs["upstream-master"] = args.master_ref
    if args.candidate_ref:
        refs["fixes-candidate"] = args.candidate_ref
    revisions = {name: resolve(ref) for name, ref in refs.items()}
    missing = [f"{name}: {refs[name]}" for name, sha in revisions.items() if not sha]
    if missing:
        ap.error("Missing commits; fetch upstream and origin first: " + ", ".join(missing))
    out.mkdir(parents=True, exist_ok=True)
    manifest = {"revisions": revisions, "harness_commit": resolve("HEAD"),
                "inspectors_requested": args.inspect, "diagnostic_cases": sorted(DIAGNOSTICS),
                "harness_sha256": {p.name: hashlib.sha256(p.read_bytes()).hexdigest()
                                   for p in [Path(__file__), HERE / "run-pdf.py", HERE / "compare-pdf.py",
                                             *(HERE / name for name in INSPECTORS.values())]},
                "runs": {}, "comparisons": {}}
    manifest_path = out / "matrix.json"

    def save():
        manifest_path.write_text(json.dumps(manifest, indent=2) + "\n")

    save()
    for name, sha in revisions.items():
        wt = out / "worktrees" / name
        results = out / "results" / name
        wt.parent.mkdir(parents=True, exist_ok=True)
        code = run(["git", "worktree", "add", "--detach", wt, sha])
        entry = {"worktree": str(wt), "results": str(results), "worktree_exit": code}
        manifest["runs"][name] = entry
        if code == 0:
            cmd = [sys.executable, HERE / "run-pdf.py", "--checkout", wt,
                   "--output", results, "--verapdf", args.verapdf]
            if args.compile_only:
                cmd.append("--compile-only")
            entry["runner_exit"] = run(cmd)
            save()
            if args.inspect:
                entry["inspectors"] = {}
                for layer, script in INSPECTORS.items():
                    summary = results / "summary.json"
                    report = results / (layer + ".json")
                    if not summary.is_file():
                        entry["inspectors"][layer] = {"exit": 2, "reason": "summary missing"}
                    else:
                        code = run([sys.executable, HERE / script, summary, "--output", report])
                        entry["inspectors"][layer] = {"exit": code, "report": str(report),
                                                       "report_exists": report.is_file()}
                    save()
        save()
    if not args.compile_only:
        pairs = [("pre-styling", "post-styling", False),
                 ("post-styling", "integration", False),
                 ("post-styling", "post-styling", True),
                 ("integration", "integration", True)]
        if args.include_older:
            pairs.insert(0, ("older-baseline", "pre-styling", False))
        if args.master_ref:
            pairs.append(("upstream-master", "integration", False))
        if args.candidate_ref:
            pairs.extend([("integration", "fixes-candidate", False),
                          ("fixes-candidate", "fixes-candidate", True)])
            if args.master_ref:
                pairs.append(("upstream-master", "fixes-candidate", False))
        (out / "comparisons").mkdir()
        for a, b, style in pairs:
            name = a + ("-style-pair" if style else "-to-" + b)
            left = out / "results" / a / "summary.json"
            right = out / "results" / b / "summary.json"
            if not left.is_file() or not right.is_file():
                manifest["comparisons"][name] = {"status": "incomplete", "exit": 2}
                save()
                continue
            cmd = [sys.executable, HERE / "compare-pdf.py", left, right,
                   "--output", out / "comparisons" / (name + ".json")]
            if style:
                cmd.append("--style-pair")
            code = run(cmd)
            manifest["comparisons"][name] = {"exit": code}
            save()
    try:
        manifest["status_counts"] = collect_statuses(out, manifest)
    except (OSError, ValueError, KeyError, TypeError) as exc:
        manifest["status_collection_error"] = str(exc)
    save()
    print("Matrix summary:", manifest_path)
    print("Status table:", out / "status-matrix.tsv")
    print("Retained detached worktrees; remove with git worktree remove <path> when finished.")
    if any(r["worktree_exit"] or "runner_exit" not in r for r in manifest["runs"].values()):
        return 2
    inspection_entries = [i for r in manifest["runs"].values() for i in r.get("inspectors", {}).values()]
    if "status_collection_error" in manifest or any(i["exit"] == 2 or not i.get("report_exists") for i in inspection_entries):
        return 2
    if any(c["exit"] == 2 for c in manifest["comparisons"].values()):
        return 2
    return int(any(r["runner_exit"] for r in manifest["runs"].values()) or
               any(c["exit"] for c in manifest["comparisons"].values()) or
               any(i["exit"] for i in inspection_entries))


if __name__ == "__main__":
    sys.exit(main())
