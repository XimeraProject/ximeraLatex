#!/usr/bin/env python3
"""Bounded authored-document tagged-PDF smoke check; never edit source repos."""
import argparse
import hashlib
import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("pdf_runner", HERE / "run-pdf.py")
pdf = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pdf)
METADATA = r"\DocumentMetadata{lang=en,pdfstandard=ua-2,tagging=on,tagging-setup={math/setup=mathml-SE}}" + "\n"
SOURCES = {
    "firststeps": ("f27873ff1773f70c1ecebd58c9481facad7e8b05", (
        ("first-activity", "aFirstFolder/aFirstActivity.tex", False),
        ("first-xourse", "aFirstXourse.tex", False))),
    "mac1140": ("dafdea201507f96b2e061aa68b7b506c4f0039c7", (
        ("reasoning", "UniversalObjectsandProperties/mathematicalModeling/whatIsMathematicalReasoning.tex", True),))
}
REVISIONS = ("integration", "fixes-candidate")


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("pdf_matrix", type=Path)
    ap.add_argument("--firststeps", type=Path, required=True, help="Git repo containing pinned author commit")
    ap.add_argument("--mac1140", type=Path, required=True, help="Git repo containing pinned author commit")
    ap.add_argument("--output", type=Path, required=True)
    ap.add_argument("--verapdf", default="verapdf")
    args = ap.parse_args()
    out = args.output.resolve()
    if out.exists() and any(out.iterdir()):
        ap.error("Output directory must be empty")
    repos = {name: getattr(args, name).resolve() for name in SOURCES}
    for name, repo in repos.items():
        ref = SOURCES[name][0]
        if out.is_relative_to(repo):
            ap.error("Output must be outside author repos")
        subprocess.run(["git", "-C", str(repo), "cat-file", "-e", ref + "^{commit}"], check=True)
    manifest = json.loads((args.pdf_matrix / "matrix.json").read_text())
    classdirs = {}
    for rev in REVISIONS:
        wt = Path(manifest["runs"][rev]["worktree"]).resolve()
        sha = subprocess.check_output(["git", "-C", str(wt), "rev-parse", "HEAD"], text=True).strip()
        if sha != manifest["revisions"][rev] or subprocess.check_output(
                ["git", "-C", str(wt), "status", "--porcelain"], text=True).strip():
            ap.error("Wrong or dirty class worktree: " + str(wt))
        if out.is_relative_to(wt):
            ap.error("Output must be outside class repo")
        classdirs[rev] = wt
    tools = {n: shutil.which(n) for n in ("lualatex", "pdfinfo", "kpsewhich")}
    tools["verapdf"] = shutil.which(args.verapdf)
    if not all(tools.values()):
        ap.error("Missing CLI tools: " + str(tools))
    out.mkdir(parents=True, exist_ok=True)
    report = {"author_revisions": {n: x[0] for n, x in SOURCES.items()},
              "class_revisions": {r: manifest["revisions"][r] for r in REVISIONS},
              "tool_versions": {n: pdf.tool_version([cmd, "-v" if n == "pdfinfo" else "--version"])
                                for n, cmd in tools.items()},
              "harness_commit": subprocess.check_output(
                  ["git", "-C", str(HERE), "rev-parse", "HEAD"], text=True).strip(),
              "cases": {}}

    def save():
        (out / "authored-pdf.json").write_text(json.dumps(report, indent=2) + "\n")
    save()
    for rev, wt in classdirs.items():
        for repo_name, (ref, targets) in SOURCES.items():
            src = out / rev / repo_name / "source"
            src.mkdir(parents=True)
            archive = src.parent / "source.tar"
            subprocess.run(["git", "-C", str(repos[repo_name]), "archive", "--format=tar",
                            "-o", str(archive), ref], check=True)
            subprocess.run(["tar", "-xf", str(archive), "-C", str(src)], check=True)
            archive.unlink()
            for name, rel, from_root in targets:
                case = out / rev / repo_name / name
                case.mkdir()
                target = src / rel
                raw = target.read_bytes()
                item = {"source": rel, "source_sha256": hashlib.sha256(raw).hexdigest(),
                        "status": "unavailable", "compilation": []}
                report["cases"][rev + "/" + name] = item
                try:
                    if b"\\DocumentMetadata" in raw:
                        raise ValueError("Source already contains DocumentMetadata; do not overwrite")
                    # Prefix metadata only. Preserve the document name, relative
                    # files and course preamble. No edits to author content.
                    target.write_bytes(METADATA.encode() + raw)
                    item["tagged_source_sha256"] = pdf.digest(target)
                    cwd = src if from_root else target.parent
                    input_file = str(target.relative_to(cwd))
                    env = dict(os.environ)
                    for key in ("TEXINPUTS", "LUAINPUTS", "TEXMFOUTPUT", "TEXMFHOME", "XM_SETTINGSFILE"):
                        env.pop(key, None)
                    env["TEXINPUTS"] = ".:" + str(wt) + ":" + str(wt / "src/localization") + "//:"
                    env["LUAINPUTS"] = str(wt) + "//:"
                    for cls in ("ximera.cls", "xourse.cls"):
                        rc, stdout, stderr = pdf.invoke([tools["kpsewhich"], cls], cwd=cwd, env=env)
                        if rc or Path(cwd, stdout.strip()).resolve() != (wt / cls).resolve():
                            raise ValueError("Incorrect class resolution: " + cls)
                    cmd = [tools["lualatex"], "-recorder", "-no-shell-escape",
                           "-interaction=nonstopmode", "-halt-on-error", "-file-line-error", input_file]
                    for i in (1, 2):
                        rc, stdout, stderr = pdf.invoke(cmd, cwd=cwd, env=env, timeout=300)
                        (case / f"latex-{i}.stdout.log").write_text(stdout)
                        (case / f"latex-{i}.stderr.log").write_text(stderr)
                        item["compilation"].append(rc)
                        if rc:
                            item["status"] = "compile_error"
                            break
                    for ext in (".log", ".fls"):
                        p = cwd / (target.stem + ext)
                        if p.is_file():
                            shutil.copyfile(p, case / ("probe" + ext))
                    if item["status"] == "compile_error":
                        continue
                    inputs = pdf.recorded_inputs(case / "probe.fls", cwd)
                    if not pdf.loaded_class(inputs, wt, "ximera.cls"):
                        raise ValueError("Recorder did not resolve selected ximera.cls")
                    if name == "first-xourse" and not pdf.loaded_class(inputs, wt, "xourse.cls"):
                        raise ValueError("Recorder did not resolve selected xourse.cls")
                    produced = cwd / (target.stem + ".pdf")
                    if not produced.is_file() or not produced.stat().st_size:
                        raise ValueError("Missing PDF")
                    dest = case / "probe.pdf"
                    shutil.copyfile(produced, dest)
                    item["pdf_sha256"] = pdf.digest(dest)
                    for key, opts in (("general", []), ("metadata", ["-meta"]),
                                      ("structure-text", ["-struct-text"])):
                        rc, stdout, stderr = pdf.invoke([tools["pdfinfo"], *opts, str(dest)])
                        (case / ("pdfinfo-" + key + ".txt")).write_text(stdout)
                        (case / ("pdfinfo-" + key + ".stderr.log")).write_text(stderr)
                    rc, stdout, stderr = pdf.invoke([tools["verapdf"], "--format", "xml",
                         "--flavour", "ua2", "--maxfailuresdisplayed", "-1",
                         "--maxfailures", "-1", str(dest)], timeout=300)
                    (case / "verapdf.xml").write_text(stdout)
                    (case / "verapdf.stderr.log").write_text(stderr)
                    item["validation"] = pdf.parse_verapdf(case / "verapdf.xml")
                    item["status"] = pdf.validation_status(item["validation"], rc)
                except (OSError, ValueError, KeyError, pdf.ET.ParseError) as exc:
                    item["error"] = str(exc)
                finally:
                    target.write_bytes(raw)
                    save()
                    print(rev, name, item["status"], item.get("compilation"), item.get("error", ""),
                          "failed rules:", [r["id"] for r in (item.get("validation") or {}).get("rules", [])],
                          flush=True)
    print("Authored document report:", out / "authored-pdf.json")
    return int(any(x["status"] != "pass" for x in report["cases"].values()))


if __name__ == "__main__":
    sys.exit(main())
