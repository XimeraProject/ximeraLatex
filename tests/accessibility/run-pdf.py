#!/usr/bin/env python3
"""Reproducible tagged-PDF probes; zero dependencies outside stdlib + CLI tools."""
import argparse
import hashlib
import json
import os
import platform
import re
from pathlib import Path
import shutil
import subprocess
import struct
import zlib
import sys
import time
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[2]
FIXTURES = Path(__file__).resolve().parent / "pdf-fixtures"
CASES = (
    ("article-control", "article-control.tex", False),
    ("article-amsthm", "article-amsthm.tex", False),
    ("article-untagged", "article-untagged.tex", False),
    ("ximera-minimal", "ximera-minimal.tex", False),
    ("ximera-core", "ximera-core.tex", False),
    ("ximera-theorem", "ximera-theorem.tex", False),
    ("ximera-theorem-styled", "ximera-theorem.tex", True),
    ("article-headings", "article-headings.tex", False),
    ("article-headings-titlesec", "article-headings-titlesec.tex", False),
    ("article-headings-titleps", "article-headings-titleps.tex", False),
    ("ximera-headings", "ximera-headings.tex", False),
    ("ximera-title", "ximera-title.tex", False),
    ("ximera-title-pretitle", "ximera-title-pretitle.tex", False),
    ("ximera-theorem-no-title", "ximera-theorem-no-title.tex", False),
    ("ximera-theorem-no-title-styled", "ximera-theorem-no-title.tex", True),
    ("article-mathml", "article-mathml.tex", False),
    ("ximera-mathml", "ximera-mathml.tex", False),
    ("article-radicals-traditional", "article-radicals-traditional.tex", False),
    ("article-radicals-unicode-math", "article-radicals-unicode-math.tex", False),
    ("article-radicals-lua-unicode-math", "article-radicals-lua-unicode-math.tex", False),
    ("ximera-radicals-traditional", "ximera-radicals-traditional.tex", False),
    ("ximera-radicals-unicode-math", "ximera-radicals-unicode-math.tex", False),
    ("ximera-radicals-lua-unicode-math", "ximera-radicals-lua-unicode-math.tex", False),
    ("ximera-problem-math-plain-traditional", "ximera-problem-math-plain-traditional.tex", False),
    ("ximera-problem-math-answer-traditional", "ximera-problem-math-answer-traditional.tex", False),
    ("ximera-problem-math-plain-unicode-math", "ximera-problem-math-plain-unicode-math.tex", False),
    ("ximera-problem-math-answer-unicode-math", "ximera-problem-math-answer-unicode-math.tex", False),
    ("ximera-problem-math-plain-lua-unicode-math", "ximera-problem-math-plain-lua-unicode-math.tex", False),
    ("ximera-problem-math-answer-lua-unicode-math", "ximera-problem-math-answer-lua-unicode-math.tex", False),
    ("article-answer-renderer-plain", "article-answer-renderer-plain.tex", False),
    ("article-answer-renderer-boxed", "article-answer-renderer-boxed.tex", False),
    ("article-answer-renderer-given", "article-answer-renderer-given.tex", False),
    ("ximera-answer-renderer-plain", "ximera-answer-renderer-plain.tex", False),
    ("ximera-answer-renderer-boxed", "ximera-answer-renderer-boxed.tex", False),
    ("ximera-answer-renderer-given", "ximera-answer-renderer-given.tex", False),
    ("article-hidden-answer-visible", "article-hidden-answer-visible.tex", False),
    ("article-hidden-answer-dots", "article-hidden-answer-dots.tex", False),
    ("article-hidden-answer-line", "article-hidden-answer-line.tex", False),
    ("article-hidden-answer-flexline", "article-hidden-answer-flexline.tex", False),
    ("article-hidden-answer-flexbox", "article-hidden-answer-flexbox.tex", False),
    ("ximera-hidden-answer-visible", "ximera-hidden-answer-visible.tex", False),
    ("ximera-hidden-answer-dots", "ximera-hidden-answer-dots.tex", False),
    ("ximera-hidden-answer-line", "ximera-hidden-answer-line.tex", False),
    ("ximera-hidden-answer-flexline", "ximera-hidden-answer-flexline.tex", False),
    ("ximera-hidden-answer-flexbox", "ximera-hidden-answer-flexbox.tex", False),
    ("article-image-alt", "article-image-alt.tex", False),
    ("ximera-image-alt-direct", "ximera-image-alt-direct.tex", False),
    ("ximera-image-alt-wrapped", "ximera-image-alt-wrapped.tex", False),
    ("ximera-image-xmalt-only", "ximera-image-xmalt-only.tex", False),
    ("article-image-artifact", "article-image-artifact.tex", False),
    ("ximera-image-artifact", "ximera-image-artifact.tex", False),
    ("article-table-headers", "article-table-headers.tex", False),
    ("article-table-noheaders", "article-table-noheaders.tex", False),
    ("ximera-table-headers", "ximera-table-headers.tex", False),
    ("article-tikz-alt", "article-tikz-alt.tex", False),
    ("article-tikz-noalt", "article-tikz-noalt.tex", False),
    ("ximera-tikz-alt-direct", "ximera-tikz-alt-direct.tex", False),
    ("ximera-tikz-alt-wrapped", "ximera-tikz-alt-wrapped.tex", False),
    ("ximera-tikz-xmalt-only", "ximera-tikz-xmalt-only.tex", False),
    ("article-tikz-artifact", "article-tikz-artifact.tex", False),
    ("ximera-tikz-artifact", "ximera-tikz-artifact.tex", False),
    ("article-pgfplots-alt", "article-pgfplots-alt.tex", False),
    ("ximera-pgfplots-alt-wrapped", "ximera-pgfplots-alt-wrapped.tex", False),
    ("article-collection-hierarchy", "article-collection-hierarchy.tex", False),
    ("xourse-inclusion", "xourse-inclusion.tex", False),
    ("xourse-cover", "xourse-cover.tex", False),
    ("xourse-toc", "xourse-toc.tex", False),
    ("xourse-roles", "xourse-roles.tex", False),
    ("xourse-roles-title-diagnostic", "xourse-roles-title-diagnostic.tex", False),
    ("article-collection-grouped", "article-collection-grouped.tex", False),
    ("article-collection-newline", "article-collection-newline.tex", False),
    ("xourse-roles-native-headings", "xourse-roles-native-headings.tex", False),
    ("xourse-roles-tagging-default", "xourse-roles-tagging-default.tex", False),
    ("xourse-roles-tagging-styled", "xourse-roles-tagging-styled.tex", False),
    ("xourse-roles-tagging-pretitles", "xourse-roles-tagging-pretitles.tex", False),
    ("xourse-roles-tagging-multiline", "xourse-roles-tagging-multiline.tex", False),
    ("xourse-roles-tagging-newline", "xourse-roles-tagging-newline.tex", False),
    ("xourse-roles-navigation-baseline", "xourse-roles-navigation-baseline.tex", False),
    ("xourse-roles-navigation-tagged", "xourse-roles-navigation-tagged.tex", False),
    ("xourse-roles-navigation-default-depth", "xourse-roles-navigation-default-depth.tex", False),
    ("xourse-roles-navigation-semantic-only", "xourse-roles-navigation-semantic-only.tex", False),
    ("article-links-notes", "article-links-notes.tex", False),
    ("ximera-links-notes-native", "ximera-links-notes-native.tex", False),
    ("ximera-links-notes-wrapper", "ximera-links-notes-wrapper.tex", False),
)


def write_probe_image(path):
    """Deterministic RGB PNG, 16x8: two adjacent 8x8 color squares."""
    def chunk(kind, data):
        return (struct.pack(">I", len(data)) + kind + data +
                struct.pack(">I", zlib.crc32(kind + data) & 0xffffffff))
    row = b"\x00" + b"\xff\x00\x00" * 8 + b"\x00\x00\xff" * 8
    path.write_bytes(b"\x89PNG\r\n\x1a\n" +
                     chunk(b"IHDR", struct.pack(">IIBBBBB", 16, 8, 8, 2, 0, 0, 0)) +
                     chunk(b"IDAT", zlib.compress(row * 8)) + chunk(b"IEND", b""))


def invoke(args, cwd=None, env=None, timeout=150):
    try:
        result = subprocess.run(args, cwd=cwd, env=env, text=True,
                                stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                                timeout=timeout, check=False, encoding="utf-8", errors="replace")
        return result.returncode, result.stdout, result.stderr
    except subprocess.TimeoutExpired as exc:
        def decode(value):
            return value.decode("utf-8", errors="replace") if isinstance(value, bytes) else (value or "")
        return 124, decode(exc.stdout), decode(exc.stderr) + "\n" + str(exc)
    except OSError as exc:
        return 127, "", str(exc)


def localname(tag):
    return tag.rsplit("}", 1)[-1]


def child(parent, name):
    return next((e for e in parent if localname(e.tag) == name), None)


def text_of(node):
    return " ".join("".join(node.itertext()).split()) if node is not None else ""


def number(node, key):
    value = node.get(key)
    if value is None or not value.isdigit():
        raise ValueError("Missing/invalid count: " + key)
    return int(value)


def parse_verapdf(path):
    """Read exactly one complete machine-readable PDF/UA-2 validation report."""
    root = ET.parse(path).getroot()
    reports = [e for e in root.iter() if localname(e.tag) == "validationReport"]
    if len(reports) != 1:
        raise ValueError("Expected exactly one validationReport; found %s" % len(reports))
    report = reports[0]
    if report.get("isCompliant") not in ("true", "false"):
        raise ValueError("Missing isCompliant in validationReport")
    if not re.search(r"PDF/UA[- ]2\b", report.get("profileName", ""), re.I):
        raise ValueError("Not a PDF/UA-2 report: %s" % report.get("profileName"))
    details = child(report, "details")
    if details is None:
        raise ValueError("Missing validation details")
    summary = child(root, "batchSummary")
    if summary is None or number(summary, "totalJobs") != 1:
        raise ValueError("Missing or incomplete batch summary")
    for key in ("failedToParse", "encrypted", "outOfMemory", "veraExceptions"):
        if number(summary, key):
            raise ValueError("Validator batch error: " + key)
    totals = child(summary, "validationReports")
    if totals is None or number(totals, "failedJobs") or (
            number(totals, "compliant") + number(totals, "nonCompliant") != 1):
        raise ValueError("Incomplete validation batch")
    compliant = report.get("isCompliant") == "true"
    if number(totals, "compliant") != int(compliant):
        raise ValueError("Batch and document compliance disagree")
    counts = {key: number(details, xml_key) for key, xml_key in (
        ("passed_rules", "passedRules"), ("failed_rules", "failedRules"),
        ("passed_checks", "passedChecks"), ("failed_checks", "failedChecks"))}
    rules = []
    seen = set()
    for rule in details:
        if localname(rule.tag) != "rule" or rule.get("status") != "failed":
            continue
        ident = {key: rule.get(key, "") for key in
                 ("specification", "clause", "testNumber")}
        if not all(ident.values()):
            raise ValueError("Incomplete failed rule identifier")
        # In actual veraPDF XML object is a child element, not an attribute.
        ident["object"] = text_of(child(rule, "object")) or rule.get("object", "")
        ident["id"] = ":".join(ident[k] for k in ("specification", "clause", "testNumber"))
        if ident["id"] in seen:
            raise ValueError("Duplicate rule identifier: " + ident["id"])
        seen.add(ident["id"])
        ident["failed_checks"] = number(rule, "failedChecks")
        ident["description"] = text_of(child(rule, "description"))
        ident["test"] = text_of(child(rule, "test"))
        checks = [x for x in rule if localname(x.tag) == "check" and x.get("status") == "failed"]
        ident["contexts"] = [text_of(child(x, "context")) for x in checks]
        ident["checks"] = [{"context": text_of(child(x, "context")),
                            "detail_xml": ET.tostring(x, encoding="unicode")} for x in checks]
        ident["reported_checks"] = len(checks)
        if not ident["failed_checks"] or len(checks) != ident["failed_checks"]:
            raise ValueError("Truncated/inconsistent failed-check details: " + ident["id"])
        rules.append(ident)
    if len(rules) != counts["failed_rules"] or sum(
            r["failed_checks"] for r in rules) != counts["failed_checks"]:
        raise ValueError("Failed-rule totals disagree with report details")
    if compliant != (counts["failed_rules"] == 0 and counts["failed_checks"] == 0):
        raise ValueError("Compliance contradicts failure totals")
    if counts["passed_checks"] + counts["failed_checks"] == 0:
        raise ValueError("No checks executed")
    return {"is_compliant": compliant, "profile": report.get("profileName"),
            **counts, "rules": rules}


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def corpus_digest(directory):
    entries = [(p.name, digest(p)) for p in sorted(directory.iterdir()) if p.is_file()]
    return hashlib.sha256(json.dumps(entries).encode()).hexdigest()


def recorded_inputs(recorder, work):
    if not recorder.is_file():
        raise ValueError("Missing LuaLaTeX recorder")
    cwd = work
    inputs = set()
    for line in recorder.read_text(errors="replace").splitlines():
        if line.startswith("PWD "):
            cwd = Path(line[4:])
        if line.startswith("INPUT "):
            p = Path(line[6:])
            inputs.add((p if p.is_absolute() else cwd / p).resolve())
    return inputs


def loaded_class(inputs, checkout, name):
    return {p for p in inputs if p.name == name} == {(checkout / name).resolve()}


def validation_status(validation, rc, negative=False):
    if rc not in (0, 1) or (rc == 0) != validation["is_compliant"]:
        return "validator_error"
    if negative:
        return "expected_nonconformant" if not validation["is_compliant"] else "unexpected_compliance"
    return "pass" if validation["is_compliant"] else "nonconformant"


def tool_version(command):
    if not shutil.which(command[0]):
        return None
    rc, out, err = invoke(command, timeout=25)
    return {"exit_code": rc, "output": (out + err).strip()}


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--checkout", type=Path, default=ROOT,
                    help="Ximera source checkout, possibly historical")
    ap.add_argument("--output", type=Path, required=True,
                    help="New or empty directory; logs and PDFs are retained")
    ap.add_argument("--compile-only", action="store_true",
                    help="Do not validate; never reports a PASS")
    ap.add_argument("--verapdf", default="verapdf", help="Executable or absolute path to veraPDF")
    ap.add_argument("--allow-dirty", action="store_true", help="Diagnostic only; dirty runs cannot be compared")
    ap.add_argument("--case", choices=[x[0] for x in CASES], action="append",
                    help="Selected cases (default all)")
    args = ap.parse_args()
    checkout = args.checkout.resolve()
    output = args.output.resolve()
    if not checkout.is_dir():
        ap.error("Checkout does not exist: %s" % checkout)
    if output.exists() and any(output.iterdir()):
        ap.error("Output directory must be empty: %s" % output)
    if output.is_relative_to(checkout):
        ap.error("Output directory must be outside the source checkout")
    git_rc, sha, git_err = invoke(["git", "-C", str(checkout), "rev-parse", "HEAD"])
    status_rc, status_text, _ = invoke(["git", "-C", str(checkout), "status", "--porcelain", "--untracked-files=all"])
    if git_rc or status_rc:
        ap.error("Checkout must be a readable Git worktree")
    if status_text.strip() and not args.allow_dirty:
        ap.error("Checkout is dirty; commit/stash changes or use --allow-dirty for diagnostics")
    output.mkdir(parents=True, exist_ok=True)
    repo_files = ["ximera.cls"]
    missing = [x for x in repo_files if not (checkout / x).is_file()]
    engine = shutil.which("lualatex")
    validator = shutil.which(args.verapdf)
    if validator:
        validator = str(Path(validator).resolve())
    if engine:
        engine = str(Path(engine).absolute())
    pdfinfo = shutil.which("pdfinfo")
    versions = {"lualatex": tool_version(["lualatex", "--version"]),
                "verapdf": tool_version([validator, "--version"]) if validator else None,
                "platform": platform.platform(), "python": platform.python_version(),
                "texlive": tool_version(["tlmgr", "--version"]),
                "pdfinfo": tool_version(["pdfinfo", "-v"])}
    if validator:
        versions["verapdf_profiles"] = tool_version([validator, "-l"])
    summary = {
        "schema": 2, "checkout": str(checkout),
        "dirty": bool(status_text.strip()), "git_status": status_text,
        "runner_sha256": digest(Path(__file__)),
        "executables": {"lualatex": engine, "verapdf": validator},
        "commit": sha.strip() if git_rc == 0 else None,
        "git_error": git_err.strip() if git_rc else None,
        "tool_versions": versions,
        "fixtures_revision": corpus_digest(FIXTURES),
        "compile_only": args.compile_only,
        "inspection_scope": "Poppler structure/text and metadata diagnostics only; not a conformance assertion",
        "cases": {},
    }
    selected = [c for c in CASES if args.case is None or c[0] in args.case]
    for index, (case_id, fixture, styled) in enumerate(selected, 1):
        started = time.monotonic()
        label = f"[{index}/{len(selected)}] {case_id}"
        print(f"{label}: preparing", flush=True)
        try:
            work = output / case_id
            work.mkdir()
            source = FIXTURES / fixture
            shutil.copyfile(source, work / "probe.tex")
            if styled:
                shutil.copyfile(FIXTURES / "xmPrintstyle-accessibility.sty",
                                work / "xmPrintstyle.sty")
            negative = case_id == "article-untagged"
            info = {"fixture": fixture, "styled": styled, "negative_control": negative,
                    "style_sha256": digest(work / "xmPrintstyle.sty") if styled else None,
                    "source_sha256": hashlib.sha256(source.read_bytes()).hexdigest(),
                    "status": None, "compilation": [], "validation": None}
            summary["cases"][case_id] = info
            if case_id.startswith("xourse-"):
                if not (checkout / "xourse.cls").is_file():
                    info.update(status="dependency_missing", error="Selected xourse.cls missing")
                    continue
                children = sorted(FIXTURES.glob("collection-*.tex"))
                for child in children:
                    shutil.copyfile(child, work / child.name)
                info["fixture_child_sha256"] = {p.name: digest(p) for p in children}
                if case_id in ("xourse-roles-title-diagnostic", "xourse-roles-native-headings",
                                   "xourse-roles-tagging-default", "xourse-roles-tagging-styled",
                                   "xourse-roles-tagging-pretitles", "xourse-roles-tagging-multiline", "xourse-roles-tagging-newline",
                                   "xourse-roles-navigation-tagged", "xourse-roles-navigation-semantic-only") and not missing and not all(
                        hook in (checkout / "ximera.cls").read_text(errors="replace") for hook in
                        ("xmActivityPretitleFormat", "xmActivityTitleFormat", "xmChapterPretitleFormat",
                         "xmChapterTitleFormat", "xmSectionPretitleFormat", "xmSectionTitleFormat")):
                    info.update(status="unsupported", error="Revision predates diagnostic title hooks")
                    continue
            if "-image-" in case_id:
                asset = work / "probe-image.png"
                write_probe_image(asset)
                info["fixture_asset_sha256"] = digest(asset)
            if styled and not missing and not all(hook in (checkout / "ximera.cls").read_text(errors="replace") for hook in (
                    "xmBeforeProblemStyle", "xmBeforeTheoremStyle", "xmBeforeProofStyle", "xmTheoremNumberStyle")):
                info["status"] = "unsupported"
                info["error"] = "Selected revision predates required styling hooks"
                continue
            if not engine:
                info["status"] = "dependency_missing"
                info["error"] = "lualatex missing"
                continue
            if not case_id.startswith("article-") and missing:
                info["status"] = "dependency_missing"
                info["error"] = "Ximera class files missing: %s" % missing
                continue
            env = dict(os.environ)
            # Do not inherit custom checkout paths from a previous course build.
            for key in ("TEXINPUTS", "LUAINPUTS", "TEXMFOUTPUT", "TEXMFHOME",
                        "TEXMFVAR", "TEXMFCONFIG", "TEXMFCNF", "XM_SETTINGSFILE"):
                env.pop(key, None)
            env["TEXINPUTS"] = ".:" if case_id.startswith("article-") else (
                ".:" + str(checkout) + ":" + str(checkout / "src" / "localization") + "//:")
            env["LUAINPUTS"] = ".:" if case_id.startswith("article-") else (
                ".:" + str(checkout) + "//:")
            # Isolate default per-user TeX files (e.g. xmPrintstyle.sty and xmPreamble.tex).
            env["TEXMFHOME"] = str(work / "empty-texmf")
            env["TEXMFOUTPUT"] = str(work)
            env["LC_ALL"] = "C.UTF-8"
            info["environment"] = {k: env[k] for k in ("TEXINPUTS", "LUAINPUTS", "TEXMFHOME", "TEXMFOUTPUT", "LC_ALL")}
            cmd = [engine, "-recorder", "-no-shell-escape", "-interaction=nonstopmode",
                   "-halt-on-error", "-file-line-error", "probe.tex"]
            info["command"] = cmd
            for pass_num in (1, 2):
                print(f"{label}: LuaLaTeX pass {pass_num}/2", flush=True)
                rc, out, err = invoke(cmd, cwd=work, env=env)
                (work / ("latex-%s.stdout.log" % pass_num)).write_text(out)
                (work / ("latex-%s.stderr.log" % pass_num)).write_text(err)
                info["compilation"].append(rc)
                if rc != 0:
                    info["status"] = "compile_error"
                    info["error"] = "LuaLaTeX pass %s returned %s" % (pass_num, rc)
                    match = re.search(r"automatic begin\s*\((\d+)\)\s*and\s*en\s*d\s*\((\d+)\)", out + "\n" + err)
                    if match:
                        begin, end = map(int, match.groups())
                        info["paragraph_hook_imbalance"] = {"begin": begin, "end": end, "difference": begin - end}
                    break
            if info["status"]:
                continue
            pdf = work / "probe.pdf"
            if not pdf.is_file() or pdf.stat().st_size == 0:
                info["status"] = "compile_error"
                info["error"] = "No nonempty PDF generated"
                continue
            info["pdf_sha256"] = hashlib.sha256(pdf.read_bytes()).hexdigest()
            try:
                inputs = recorded_inputs(work / "probe.fls", work)
            except ValueError as exc:
                info["status"] = "dependency_mismatch"
                info["error"] = str(exc)
                continue
            if not case_id.startswith("article-") and not loaded_class(inputs, checkout, "ximera.cls"):
                info["status"] = "dependency_mismatch"
                info["error"] = "Recorder did not resolve exactly the selected ximera.cls"
                continue
            if case_id.startswith("xourse-") and not loaded_class(inputs, checkout, "xourse.cls"):
                info.update(status="dependency_mismatch", error="Recorder did not resolve selected xourse.cls")
                continue
            if case_id == "xourse-inclusion" or case_id.startswith("xourse-roles"):
                required = ("collection-body-a.tex", "collection-body-b.tex") if case_id == "xourse-inclusion" else (
                    "collection-chapter.tex", "collection-section.tex", "collection-practice.tex")
                if case_id in ("xourse-roles-tagging-pretitles", "xourse-roles-tagging-multiline", "xourse-roles-tagging-newline"):
                    required = tuple("collection-pretitle-" + kind + ".tex"
                                     for kind in ("chapter", "section", "practice"))
                if case_id in ("xourse-roles-navigation-baseline", "xourse-roles-navigation-tagged",
                               "xourse-roles-navigation-default-depth", "xourse-roles-navigation-semantic-only"):
                    required = tuple("collection-navigation-" + kind + ".tex"
                                     for kind in ("chapter", "section", "practice"))
                if any((work / name).resolve() not in inputs for name in required):
                    info.update(status="dependency_mismatch", error="Recorder missing required included activity")
                    continue
            if case_id.startswith("article-") and (any(p.name == "ximera.cls" for p in inputs) or
                    not any(p.name == "article.cls" for p in inputs)):
                info["status"] = "dependency_mismatch"
                info["error"] = "Article control class provenance mismatch"
                continue
            if any(p.name == "xmPreamble.tex" for p in inputs):
                info["status"] = "dependency_mismatch"
                info["error"] = "Unexpected course preamble"
                continue
            style_inputs = {p for p in inputs if p.name == "xmPrintstyle.sty"}
            if style_inputs != ({(work / "xmPrintstyle.sty").resolve()} if styled else set()):
                info["status"] = "dependency_mismatch"
                info["error"] = "Unexpected/missing printstyle: " + str(sorted(map(str, style_inputs)))
                continue
            log = (work / "probe.log").read_text(errors="replace") if (work / "probe.log").exists() else ""
            if styled and "ACCESSIBILITY-CUSTOM-PRINTSTYLE-LOADED" not in log:
                info["status"] = "dependency_mismatch"
                info["error"] = "Style fixture load marker not found"
                continue
            # Preserve concrete package provenance, including the paths used;
            # compare shared inputs by content in the comparator.
            packages = {}
            for path in sorted(inputs):
                if path.suffix in (".sty", ".cls", ".def", ".lua", ".ltx", ".cfg", ".fd", ".tex", ".fmt") and path.is_file():
                    if path.is_relative_to(work) or path.is_relative_to(checkout):
                        continue
                    key = str(path)
                    packages[key] = digest(path)
            info["external_inputs"] = packages
            (work / "external-inputs.json").write_text(json.dumps(packages, indent=2) + "\n")
            print(f"{label}: collecting PDF evidence", flush=True)
            info["inspection"] = {}
            if pdfinfo:
                for key, options in (("general", []), ("metadata", ["-meta"]),
                                     ("structure", ["-struct"]), ("structure-text", ["-struct-text"])):
                    command = [pdfinfo, *options, "probe.pdf"]
                    rc, out, err = invoke(command, cwd=work)
                    (work / ("pdfinfo-" + key + ".txt")).write_text(out)
                    (work / ("pdfinfo-" + key + ".stderr.log")).write_text(err)
                    info["inspection"][key] = {"status": "captured" if rc == 0 else "tool_error",
                                               "exit_code": rc, "command": command,
                                               "sha256": digest(work / ("pdfinfo-" + key + ".txt"))}
            else:
                info["inspection"]["status"] = "optional_dependency_missing"
            if args.compile_only:
                info["status"] = "not_validated"
                continue
            if not validator:
                info["status"] = "dependency_missing"
                info["error"] = "veraPDF CLI missing; PDF compiled but not validated"
                continue
            if (versions["verapdf_profiles"] or {}).get("exit_code") != 0 or not re.search(
                    r"\bua2\b", (versions["verapdf_profiles"] or {}).get("output", ""), re.I):
                info["status"] = "dependency_missing"
                info["error"] = "veraPDF does not advertise ua2 profile"
                continue
            validation_cmd = [validator, "--format", "xml", "--flavour", "ua2",
                              "--maxfailuresdisplayed", "-1", "--maxfailures", "-1", "probe.pdf"]
            print(f"{label}: veraPDF validation", flush=True)
            rc, out, err = invoke(validation_cmd, cwd=work, timeout=240)
            (work / "verapdf.xml").write_text(out)
            (work / "verapdf.stderr.log").write_text(err)
            info["validation_command"] = validation_cmd
            info["validation_exit_code"] = rc
            try:
                info["validation"] = parse_verapdf(work / "verapdf.xml")
                info["status"] = validation_status(info["validation"], rc, negative)
                if info["status"] == "validator_error":
                    info["error"] = "veraPDF exit status/report inconsistent"
            except (ET.ParseError, OSError, ValueError) as exc:
                info["status"] = "validator_error"
                info["error"] = str(exc)
        finally:
            elapsed = round(time.monotonic() - started, 2)
            record = summary["cases"].get(case_id)
            if record is not None:
                record["elapsed_seconds"] = elapsed
            status = (record or {}).get("status") or "interrupted_or_internal_error"
            print(f"{label}: {status} ({elapsed:.2f}s)", flush=True)
    (output / "summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    for name, data in summary["cases"].items():
        print("%-27s %s%s" % (name, data["status"],
                             ": " + data["error"] if data.get("error") else ""))
    print("Summary:", output / "summary.json")
    evaluated = [c for c in summary["cases"].values() if c["status"] != "unsupported"]
    return 0 if evaluated and all(
        c["status"] == ("not_validated" if args.compile_only else
                        "expected_nonconformant" if c["negative_control"] else "pass")
        for c in evaluated) else 1


if __name__ == "__main__":
    sys.exit(main())
