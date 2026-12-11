#!/usr/bin/env python3
"""Historical common-author-API HTML matrix, reusing pinned PDF worktrees."""
import argparse
import hashlib
import json
from pathlib import Path
import subprocess
import sys

HERE = Path(__file__).resolve().parent
PROFILES = ("image-labels", "math-responses")


def run(cmd, logfile):
    print("+", " ".join(map(str, cmd)), flush=True)
    with logfile.open("w") as f:
        p = subprocess.run(list(map(str, cmd)), stdout=f, stderr=subprocess.STDOUT)
    return p.returncode


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("pdf_matrix", type=Path)
    ap.add_argument("--output", type=Path, required=True)
    args = ap.parse_args()
    pdf = args.pdf_matrix.resolve()
    out = args.output.resolve()
    if out.exists() and any(out.iterdir()):
        ap.error("Require empty output directory")
    manifest = json.loads((pdf / "matrix.json").read_text())
    revisions = manifest["revisions"]
    out.mkdir(parents=True, exist_ok=True)
    result = {"revisions": revisions, "profiles": PROFILES,
              "harness_commit": subprocess.check_output(
                  ["git", "-C", str(HERE), "rev-parse", "HEAD"], text=True).strip(),
              "fixture_sha256": {p: hashlib.sha256(
                  (HERE / "html-fixtures" / (p + ".tex")).read_bytes()).hexdigest()
                  for p in PROFILES},
              "runs": {}}
    def save():
        (out / "html-matrix.json").write_text(json.dumps(result, indent=2) + "\n")
    save()
    for rev, sha in revisions.items():
        wt = Path(manifest["runs"][rev]["worktree"]).resolve()
        actual = subprocess.run(["git", "-C", str(wt), "rev-parse", "HEAD"],
                                capture_output=True, text=True)
        if actual.returncode or actual.stdout.strip() != sha:
            raise ValueError("Missing or mismatched historical worktree: " + str(wt))
        result["runs"][rev] = {}
        for profile in PROFILES:
            base = out / rev / profile
            base.parent.mkdir(parents=True, exist_ok=True)
            entry = {"output": str(base)}
            result["runs"][rev][profile] = entry
            entry["build_exit"] = run(["bash", HERE / "run-html.sh", wt, base, profile],
                                      base.parent / (profile + "-build.log"))
            if not (base / "builds.tsv").is_file():
                entry["status"] = "unavailable"
                entry["reason"] = "Build preflight failed; inspect provenance and build log"
                save()
                print(rev, profile, json.dumps(entry), flush=True)
                continue
            entry["static_exit"] = run([sys.executable, HERE / "check-html-semantics.py",
                                        base, "--profile", profile],
                                       base.parent / (profile + "-static.log"))
            report = base / "html-semantics.json"
            if report.is_file():
                d = json.loads(report.read_text())
                entry["backends"] = {k: {"status": v["status"], "checks": v.get("checks", {}),
                                         "html_sha256": v.get("html_sha256")}
                                     for k, v in d.items()}
            else:
                entry["status"] = "unavailable"
                entry["reason"] = "Static report missing"
            save()
            print(rev, profile, json.dumps(entry), flush=True)
    # Report differences by individual check, preserving missing/unavailable cases.
    for profile in PROFILES:
        print("\n==", profile, "==")
        checks = sorted({k for rev in revisions for v in
                         result["runs"][rev][profile].get("backends", {}).values()
                         for k in v.get("checks", {})})
        print("Revision order:", " | ".join(revisions))
        for backend in ("direct", "baked"):
            for check in ["status", *checks]:
                values = []
                for rev in revisions:
                    v = result["runs"][rev][profile].get("backends", {}).get(backend, {})
                    values.append(v.get("status", "unavailable") if check == "status" else
                                  str(v.get("checks", {}).get(check, "unavailable")))
                print(backend, check, " | ".join(values))
    print("HTML matrix:", out / "html-matrix.json")
    unavailable = any(not e.get("backends") or
                      any(v["status"] == "unavailable" for v in e["backends"].values())
                      for profiles in result["runs"].values() for e in profiles.values())
    if unavailable:
        return 2
    return int(any(e["build_exit"] or e.get("static_exit")
                   for profiles in result["runs"].values() for e in profiles.values()))


if __name__ == "__main__":
    sys.exit(main())
