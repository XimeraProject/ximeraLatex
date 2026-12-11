#!/usr/bin/env python3
"""Check bounded hidden-answer leakage indicators, separately from visible math.

This is not a PDF sanitization or security guarantee. Inspect reachable
MathML operation tags, qpdf non-stream object strings, and extracted text.
"""
import argparse
import hashlib
import importlib.util
import json
from pathlib import Path
import shutil
import subprocess
import sys

sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location(
    "mathml", Path(__file__).with_name("check-pdf-mathml.py"))
mathml = importlib.util.module_from_spec(spec)
spec.loader.exec_module(mathml)

MARKER = "ZebraQuillCode"
BODY = ("BeforeAnswerMarker", "AfterAnswerMarker")
OPS = {"mfrac", "msup"}
KINDS = ("visible", "dots", "line", "flexline", "flexbox")
CASES = {f"{cls}-hidden-answer-{kind}" for cls in ("article", "ximera")
         for kind in KINDS}


def normalize(text):
    return "".join(c for c in text.casefold() if c.isalnum())


def strings(value):
    if isinstance(value, str):
        yield value
    elif isinstance(value, dict):
        for child in value.values():
            yield from strings(child)
    elif isinstance(value, list):
        for child in value:
            yield from strings(child)


def inspect(data, extracted, visible):
    namespaces, tree = mathml.PdfObjects(data).structure()
    nodes = list(mathml.descendants(tree))
    formulas = [n for n in nodes if n["tag"] == "Formula"]
    tags = [n["tag"] for n in nodes if n["namespace"] == mathml.MATHML]
    found = sorted(OPS & set(tags))
    token = normalize(MARKER)
    text_hit = token in normalize(extracted)
    object_hit = any(token in normalize(s) for s in strings(data))
    normalized = normalize(extracted)
    body_ok = all(normalize(s) in normalized for s in BODY)
    body_ok = body_ok and normalized.find(normalize(BODY[0])) < normalized.find(normalize(BODY[1]))
    roots = [len([c for c in mathml.element_children(f)
                  if c["tag"] == "math" and c["namespace"] == mathml.MATHML])
             for f in formulas]
    topology = [mathml.signature(f) for f in formulas]
    errors = []
    if not body_ok:
        errors.append("Missing or misordered surrounding text controls")
    if visible:
        if not text_hit:
            errors.append("Visible solution sentinel not detected by pdftotext")
        if set(found) != OPS:
            errors.append("Visible solution operation control not detected")
        if len(formulas) != 1 or roots != [1]:
            errors.append("Visible control must contain one Formula and one math root")
    else:
        if text_hit or object_hit:
            errors.append("Hidden solution sentinel detected")
        if found:
            errors.append("Hidden solution operation structure retained: " + ", ".join(found))
        if len(formulas) > 1 or any(n > 1 for n in roots):
            errors.append("Unexpected multiple Formula/math roots in placeholder")
    return {"status": "fail" if errors else "pass", "visible_control": visible,
            "sentinel_in_extracted_text": text_hit, "sentinel_in_object_strings": object_hit,
            "solution_operation_tags": found, "formula_count": len(formulas),
            "direct_math_roots": roots, "raw_topology": topology,
            "surrounding_text_ok": body_ok, "errors": errors}


def invoke(args):
    p = subprocess.run(args, capture_output=True, text=True, encoding="utf-8",
                       errors="strict", timeout=120)
    return p


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def qualify(cases):
    # A negative result cannot be trusted unless the same class's visible
    # positive control demonstrates detection. Preserve original failures.
    for name, case in cases.items():
        if name.endswith("-visible"):
            continue
        cls = name.split("-", 1)[0]
        control = cases.get(cls + "-hidden-answer-visible", {})
        case["positive_control_status"] = control.get("status", "missing")
        if case["status"] == "pass" and control.get("status") != "pass":
            case["status"] = "unavailable"
            case["reason"] = "Visible detection control did not pass"


def evaluate(summary_path, qpdf, pdftotext):
    summary = json.loads(summary_path.read_text())
    if summary.get("schema") != 2 or summary.get("dirty") or not summary.get("commit"):
        raise ValueError("Require a clean identified schema-2 run")
    versions = {}
    for name, cmd in (("qpdf", [qpdf, "--version"]),
                      ("pdftotext", [pdftotext, "-v"])):
        p = invoke(cmd)
        if p.returncode:
            raise ValueError(name + " version check failed")
        versions[name] = (p.stdout + p.stderr).strip()
    result = {"commit": summary["commit"], "fixtures_revision": summary.get("fixtures_revision"),
              "runner_sha256": summary.get("runner_sha256"), "tool_versions": versions,
              "cases": {}}
    for name, case in summary["cases"].items():
        if name not in CASES:
            continue
        if case["status"] not in ("pass", "nonconformant", "not_validated"):
            result["cases"][name] = {"status": "unavailable", "reason": case["status"]}
            continue
        work = summary_path.parent / name
        pdf = work / "probe.pdf"
        try:
            if digest(pdf) != case.get("pdf_sha256"):
                raise ValueError("PDF hash mismatch")
            q = invoke([qpdf, "--json=2", "--json-key=qpdf", "--json-stream-data=none", str(pdf)])
            t = invoke([pdftotext, "-enc", "UTF-8", str(pdf), "-"])
            raw, txt = work / "hidden-qpdf.json", work / "hidden-pdftotext.txt"
            raw.write_text(q.stdout, encoding="utf-8")
            txt.write_text(t.stdout, encoding="utf-8")
            (work / "hidden-qpdf.stderr.log").write_text(q.stderr, encoding="utf-8")
            (work / "hidden-pdftotext.stderr.log").write_text(t.stderr, encoding="utf-8")
            if q.returncode or t.returncode:
                raise ValueError(f"Inspection command exit qpdf={q.returncode}, pdftotext={t.returncode}")
            if digest(pdf) != case["pdf_sha256"]:
                raise ValueError("PDF changed during inspection")
            item = inspect(json.loads(q.stdout), t.stdout, name.endswith("-visible"))
            item.update(pdf_sha256=case["pdf_sha256"], qpdf_sha256=digest(raw),
                        extracted_text_sha256=digest(txt), validation_status=case["status"])
            result["cases"][name] = item
        except (OSError, ValueError, KeyError, TypeError, RecursionError,
                subprocess.TimeoutExpired) as exc:
            result["cases"][name] = {"status": "unavailable", "reason": str(exc)}
    qualify(result["cases"])
    return result


def exit_status(result):
    statuses = [c["status"] for c in result["cases"].values()]
    if not statuses or "unavailable" in statuses:
        return 2
    return int("fail" in statuses)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("summary", type=Path)
    ap.add_argument("--output", type=Path, required=True)
    args = ap.parse_args()
    qpdf, pdftotext = shutil.which("qpdf"), shutil.which("pdftotext")
    if not qpdf or not pdftotext:
        print("qpdf and pdftotext required", file=sys.stderr)
        return 2
    try:
        result = evaluate(args.summary.resolve(), qpdf, pdftotext)
        args.output.write_text(json.dumps(result, indent=2) + "\n")
    except (OSError, ValueError, KeyError, TypeError, subprocess.TimeoutExpired) as exc:
        print("INSPECTION ERROR:", exc, file=sys.stderr)
        return 2
    for name, case in result["cases"].items():
        print(f"{name:34} hidden-check={case['status']}")
        if "formula_count" in case:
            print("  formulas:", case["formula_count"], "roots:", case["direct_math_roots"],
                  "solution tags:", case["solution_operation_tags"],
                  "sentinel text/objects:", case["sentinel_in_extracted_text"],
                  case["sentinel_in_object_strings"])
        for error in case.get("errors", []):
            print("  " + error)
        if case.get("reason"):
            print("  " + case["reason"])
    print("Hidden answer report:", args.output)
    return exit_status(result)


if __name__ == "__main__":
    sys.exit(main())
