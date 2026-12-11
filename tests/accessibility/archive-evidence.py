#!/usr/bin/env python3
"""Preserve local test evidence without modifying Git worktrees or publishing data."""
import argparse
import hashlib
import json
from pathlib import Path
import shutil
import sys

TEMPORARY = [
    "/tmp/ximera-cfg-bake.g9mE3tCW",
    "/tmp/ximera-docstrip.G5kUF6l0",
    "/tmp/ximera-regression-batch.BO62TnNF",
    "/tmp/xm-a11y-answer-renderers.pZmrkPRy",
    "/tmp/xm-a11y-collection-candidate.WU929ohu",
    "/tmp/xm-a11y-collection.jCw5avIY",
    "/tmp/xm-a11y-combined-full.aYf3BAm0",
    "/tmp/xm-a11y-drawing.ckzExYsa",
    "/tmp/xm-a11y-hidden.fvwQhnuQ",
    "/tmp/xm-a11y-html-attribution.6w4dvsd5",
    "/tmp/xm-a11y-html.bvuvVRic",
    "/tmp/xm-a11y-links-notes.LibgaVvU",
    "/tmp/xm-a11y-math-master.6Xkbrzek",
    "/tmp/xm-a11y-math-online.QggzOa06",
    "/tmp/xm-a11y-mathml.Mv8XkXnV",
    "/tmp/xm-a11y-native-newline.FwOXacvG",
    "/tmp/xm-a11y-objects.gcVZKWOW",
    "/tmp/xm-a11y-popover.u7hs1ZsW",
    "/tmp/xm-a11y-problem-math.XwIRli4M",
    "/tmp/xm-a11y-radical-matrix.VjM3NI1u",
    "/tmp/xm-a11y-radicals.LMllFw7h",
    "/tmp/xm-a11y-role-default.FZOv3oG9",
    "/tmp/xm-a11y-role-edge.A6Yut2Ig",
    "/tmp/xm-a11y-role-mechanism.Fp99p9GU",
    "/tmp/xm-a11y-role-nav.28iLat6b",
    "/tmp/xm-a11y-role-newline.52bJEMYF",
    "/tmp/xm-a11y-role-patchtrace.TXHhfZHb",
    "/tmp/xm-a11y-role-sockets.YdfkEbJZ",
    "/tmp/xm-a11y-role-sockets.zc97ZmyW",
    "/tmp/xm-a11y-third.dIooqQq5",
    "/tmp/xm-a11y-title-fixed.7Eip2tbM",
    "/tmp/xm-a11y-visual.0VDew6JK"
]
PERSISTENT = [
    "a11y-final-pdf.hBvYn26Z/results",
    "a11y-final-pdf.hBvYn26Z/comparisons",
    "a11y-final-pdf.hBvYn26Z/matrix.json",
    "a11y-final-pdf.hBvYn26Z/status-matrix.tsv",
    "a11y-final-pdf.hBvYn26Z/status-matrix.json",
    "a11y-final-pdf.hBvYn26Z-console.log",
    "a11y-final-html.mpDWj4Ap",
    "a11y-authored.OHFUb0jI/results",
    "firststeps-comparison/run-senZK7M3",
    "manual-integration-20261211-111259",
]
# Source checkouts and package caches can be reproduced from pinned commits.
# Preserve evidence rather than duplicating their full repositories.
EXCLUDE = {".git", "__pycache__", "node_modules", "worktrees", "source",
           "master-source", "candidate-source", "baseline-source",
           "source-baseline", "source-integration", "classes-baseline",
           "classes-integration", "firststeps-repo", "mac1140-repo"}

def digest(path):
    h = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(chunk)
    return h.hexdigest()

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--output", type=Path, required=True)
    ap.add_argument("--home-base", type=Path, default=Path.home() / "sage-test")
    args = ap.parse_args()
    out = args.output.resolve()
    if out.exists() and any(out.iterdir()):
        ap.error("Require an empty destination")
    out.mkdir(parents=True, exist_ok=True)
    records = []
    entries = [(Path(p), Path("temporary") / Path(p).name) for p in TEMPORARY]
    entries += [(args.home_base / p, Path("persistent") / p) for p in PERSISTENT]
    for src, relative in entries:
        dest = out / relative
        entry = {"original": str(src), "archive": str(relative)}
        try:
            if not src.exists():
                entry["status"] = "missing"
            elif out.is_relative_to(src.resolve()):
                entry.update(status="skipped", reason="destination nested inside source")
            elif src.is_dir():
                # Never follow symlinks or copy nested Git repositories.
                def ignore(folder, names):
                    return [n for n in names if n in EXCLUDE or
                            (Path(folder) / n).is_symlink() or
                            ((Path(folder) / n).is_dir() and
                             (Path(folder) / n / ".git").exists())]
                shutil.copytree(src, dest, ignore=ignore, dirs_exist_ok=True)
                entry["status"] = "copied"
            elif src.is_file():
                dest.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(src, dest)
                entry["status"] = "copied"
            else:
                entry["status"] = "skipped"
        except OSError as exc:
            entry.update(status="copy_error", error=str(exc))
        records.append(entry)
        print(entry["status"], src, flush=True)
    (out / "evidence-index.json").write_text(json.dumps({
        "records": records, "excluded_directory_names": sorted(EXCLUDE),
        "note": "Paths in retained raw reports refer to original execution locations; index maps archived copies. Local evidence, not a publication."
    }, indent=2) + "\n")
    files = sorted(p for p in out.rglob("*") if p.is_file() and p.name != "SHA256SUMS")
    with (out / "SHA256SUMS").open("w") as stream:
        for p in files:
            stream.write(digest(p) + "  " + p.relative_to(out).as_posix() + "\n")
    print("Evidence:", out)
    print("Files hashed:", len(files))
    print("Missing:", sum(x["status"] == "missing" for x in records))
    print("Copy errors:", sum(x["status"] == "copy_error" for x in records))
    return int(any(x["status"] in ("missing", "copy_error", "skipped") for x in records))

if __name__ == "__main__":
    sys.exit(main())
