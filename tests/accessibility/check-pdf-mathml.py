#!/usr/bin/env python3
"""Inspect reachable PDF 2.0 MathML structure via qpdf JSON v2.

No glyph decoding or full MathML conformance claim is made. Raw qpdf
objects and structural signatures are retained independently of veraPDF.
"""
import argparse
from collections import Counter
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys

MATHML = "u:http://www.w3.org/1998/Math/MathML"
PDF2 = "u:http://iso.org/pdf2/ssn"
REF = re.compile(r"^\d+ \d+ R$")
COUNTS = {"article-control": 4, "article-amsthm": 5,
          "ximera-core": 2, "ximera-theorem": 7,
          "ximera-theorem-styled": 7, "ximera-theorem-no-title": 7,
          "ximera-theorem-no-title-styled": 7,
          "article-mathml": 9, "ximera-mathml": 9}
RADICAL_CASES = {f"{cls}-radicals-{pkg}" for cls in ("article", "ximera")
                 for pkg in ("traditional", "unicode-math", "lua-unicode-math")}
COUNTS.update({name: 3 for name in RADICAL_CASES})
PROBLEM_MATH_CASES = {f"ximera-problem-math-{kind}-{pkg}"
                      for kind in ("plain", "answer")
                      for pkg in ("traditional", "unicode-math", "lua-unicode-math")}
COUNTS.update({name: 6 for name in PROBLEM_MATH_CASES})
RENDERER_CASES = {f"{cls}-answer-renderer-{kind}" for cls in ("article", "ximera")
                  for kind in ("plain", "boxed", "given")}
COUNTS.update({name: 3 for name in RENDERER_CASES})
PROBLEM_DEPTHS = [1, 1, 2, 2, 2, 0]
ARITY = {"msup": 2, "msub": 2, "msubsup": 3, "mfrac": 2,
         "mroot": 2, "munder": 2, "mover": 2, "munderover": 3}
PROBES = [
    ("superscript", ("msup",)),
    ("subscript", ("msub",)),
    ("fraction", ("mfrac",)),
    ("radical", ("msqrt",)),
    ("indexed radical", ("mroot",)),
    ("summation bounds", ("msubsup", "munderover")),
    ("limit bound", ("msub", "munder")),
    ("integral bounds", ("msubsup", "munderover")),
    ("matrix", ("mtable",)),
]

RADICAL_PROBES = [
    ("ordinary square root", ("msqrt",)),
    ("cube root", ("mroot",)),
    ("variable-index root", ("mroot",)),
]

PROBLEM_PROBES = [
    ("outer superscript", ("msup",)),
    ("outer fraction", ("mfrac",)),
    ("inner square root", ("msqrt",)),
    ("inner indexed radical", ("mroot",)),
    ("inner subscript", ("msub",)),
    ("display integral", ("msubsup", "munderover")),
]

RENDERER_PROBES = [
    ("superscript", ("msup",)),
    ("fraction", ("mfrac",)),
    ("indexed radical", ("mroot",)),
]


class PdfObjects:
    def __init__(self, data):
        blocks = data["qpdf"]
        if not isinstance(blocks, list) or not blocks:
            raise ValueError("Missing qpdf object blocks")
        if blocks[0].get("jsonversion") != 2:
            raise ValueError("Require qpdf JSON version 2")
        self.objects = {}
        for block in blocks[1:]:
            for key, value in block.items():
                if key in self.objects:
                    raise ValueError("Duplicate PDF object " + key)
                self.objects[key] = value

    def resolve(self, value):
        seen = set()
        while isinstance(value, str) and REF.fullmatch(value):
            if value in seen:
                raise ValueError("Indirect reference cycle")
            seen.add(value)
            record = self.objects.get("obj:" + value)
            if not isinstance(record, dict) or "value" not in record:
                raise ValueError("Unresolved non-stream object " + value)
            value = record["value"]
        return value

    def dictionary(self, value):
        obj = self.resolve(value)
        if not isinstance(obj, dict):
            raise ValueError("Expected PDF dictionary")
        return obj

    def entries(self, value):
        """Flatten /K arrays, including indirect arrays, not structure nodes."""
        obj = self.resolve(value)
        if isinstance(obj, list):
            for child in obj:
                yield from self.entries(child)
        elif obj is not None:
            yield value, obj

    def namespace(self, obj):
        return self.dictionary(obj["/NS"]).get("/NS") if "/NS" in obj else None

    def structure(self):
        trailer = self.objects["trailer"]["value"]
        catalog = self.dictionary(trailer["/Root"])
        root = self.dictionary(catalog["/StructTreeRoot"])
        namespaces = {self.dictionary(x).get("/NS")
                      for x in self.resolve(root.get("/Namespaces", []))}
        seen = set()

        def walk(value):
            for ref, obj in self.entries(value):
                if isinstance(obj, int) and not isinstance(obj, bool):
                    if obj < 0:
                        raise ValueError("Negative MCID")
                    yield {"content": "MCID", "id": obj}
                elif isinstance(obj, dict) and "/S" in obj:
                    if isinstance(ref, str) and REF.fullmatch(ref):
                        if ref in seen:
                            raise ValueError("Repeated/cyclic structure element " + ref)
                        seen.add(ref)
                    tag = obj["/S"]
                    if not isinstance(tag, str) or not tag.startswith("/"):
                        raise ValueError("Invalid structure type")
                    yield {"tag": tag[1:], "namespace": self.namespace(obj),
                           "ref": ref if isinstance(ref, str) else None,
                           "alt": self.resolve(obj.get("/Alt")),
                           "children": list(walk(obj.get("/K")))}
                elif isinstance(obj, dict) and "/MCID" in obj:
                    mcid = obj["/MCID"]
                    if not isinstance(mcid, int) or isinstance(mcid, bool) or mcid < 0:
                        raise ValueError("Invalid marked-content ID")
                    yield {"content": "MCR", "id": mcid}
                elif isinstance(obj, dict) and obj.get("/Type") == "/OBJR":
                    yield {"content": "OBJR"}
                else:
                    raise ValueError("Unrecognized structure child: " + repr(obj)[:120])
        return namespaces, list(walk(root.get("/K")))


def descendants(nodes):
    for node in nodes:
        if "tag" in node:
            yield node
            yield from descendants(node["children"])


def formula_list_depths(nodes, depth=0):
    """Count nested list-item body ancestors for each reachable Formula."""
    for node in nodes:
        if "tag" not in node:
            continue
        current = depth + int(node["tag"] == "LBody")
        if node["tag"] == "Formula":
            yield current
        yield from formula_list_depths(node["children"], current)


def element_children(node):
    return [x for x in node["children"] if "tag" in x]


def signature(node, ignore_style=False):
    """Ordered tag topology, deliberately not a character/content signature."""
    children = [s for child in element_children(node)
                for s in signature(child, ignore_style)]
    if ignore_style and node["tag"] == "mstyle":
        return children
    return [[node["tag"], children]]


def math_report(data, case):
    namespaces, tree = PdfObjects(data).structure()
    nodes = list(descendants(tree))
    formulas = [n for n in nodes if n["tag"] == "Formula"]
    errors = []
    if MATHML not in namespaces:
        errors.append("MathML namespace not declared")
    if len(formulas) != COUNTS[case]:
        errors.append(f"Expected {COUNTS[case]} Formula elements, found {len(formulas)}")
    reports = []
    owned_math = set()
    probes = (RADICAL_PROBES if case in RADICAL_CASES else
              PROBLEM_PROBES if case in PROBLEM_MATH_CASES else
              RENDERER_PROBES if case in RENDERER_CASES else
              PROBES if case.endswith("-mathml") else [])
    depths = list(formula_list_depths(tree))
    if case in PROBLEM_MATH_CASES and depths != PROBLEM_DEPTHS:
        errors.append(f"Expected formula LBody depths {PROBLEM_DEPTHS}, found {depths}")
    for i, formula in enumerate(formulas, 1):
        issues = []
        if formula["namespace"] != PDF2:
            issues.append("Formula not in PDF 2.0 standard namespace")
        roots = [n for n in element_children(formula)
                 if n["tag"] == "math" and n["namespace"] == MATHML]
        all_math_nodes = list(descendants(roots))
        tag_counts = Counter(n["tag"] for n in all_math_nodes)
        owned_math.update(id(n) for n in all_math_nodes)
        raw = [s for root in roots for s in signature(root)]
        normalized = [s for root in roots for s in signature(root, ignore_style=True)]
        content_count = sum(c.get("content") in ("MCID", "MCR")
                            for n in all_math_nodes for c in n["children"])
        if len(roots) != 1:
            issues.append(f"Expected one direct MathML math root, got {len(roots)}")
        else:
            root = roots[0]
            math_nodes = list(descendants([root]))
            if any(n["namespace"] != MATHML for n in math_nodes):
                issues.append("Non-MathML structure inside math root")
            if len(math_nodes) <= 1:
                issues.append("Empty MathML structure")
            for n in math_nodes:
                count = len(element_children(n))
                if n["tag"] in ARITY and count != ARITY[n["tag"]]:
                    issues.append(f"{n['tag']} has {count} children, expected {ARITY[n['tag']]}")
            if content_count == 0:
                issues.append("No marked-content reference within MathML")
            if i <= len(probes):
                label, alternatives = probes[i-1]
                if not any(n["tag"] in alternatives for n in math_nodes):
                    issues.append(f"{label}: expected one of {alternatives}")
                if label == "matrix":
                    tables = [n for n in math_nodes if n["tag"] == "mtable"]
                    if len(tables) != 1:
                        issues.append("Expected one matrix table")
                    else:
                        rows = element_children(tables[0])
                        if len(rows) != 2 or any(
                                row["tag"] != "mtr" or
                                [c["tag"] for c in element_children(row)] != ["mtd", "mtd"]
                                for row in rows):
                            issues.append("Expected two matrix rows of two cells")
        if case in RADICAL_CASES and i <= len(RADICAL_PROBES):
            expected = RADICAL_PROBES[i-1][1][0]
            other = "mroot" if expected == "msqrt" else "msqrt"
            if tag_counts[expected] != 1 or tag_counts[other] != 0:
                issues.append(f"Expected exactly one {expected} and no {other}; observed "
                              f"{tag_counts[expected]} and {tag_counts[other]}")
        if case in RENDERER_CASES and case.endswith("-given") and not any(
                tag_counts[t] for t in ("munder", "munderover", "msub", "msubsup")):
            issues.append("No under/subscript operation for given-answer annotation")
        reports.append({"index": i, "probe": probes[i-1][0] if i <= len(probes) else None,
                        "direct_math_roots": len(roots), "mathml_tag_counts": dict(tag_counts),
                        "list_body_depth": depths[i-1],
                        "raw_topology": raw,
                        "style_ignored_topology": normalized,
                        "marked_content_refs": content_count, "errors": issues})
    if any(n["namespace"] == MATHML and id(n) not in owned_math for n in nodes):
        errors.append("MathML elements outside recognized Formula math roots")
    return {"status": "fail" if errors or any(r["errors"] for r in reports) else "pass",
            "formula_count": len(formulas), "errors": errors, "formulas": reports}


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def invoke(args):
    return subprocess.run(args, capture_output=True, text=True,
                          encoding="utf-8", errors="strict", timeout=120)


def compare_pair(cases, a, b, strict):
    if a not in cases or b not in cases:
        return None
    left, right = cases[a], cases[b]
    if "unsupported" in (left["status"], right["status"]):
        return {"status": "unsupported", "reason": "At least one case unsupported"}
    if any(c["status"] not in ("pass", "fail") for c in (left, right)):
        return {"status": "unavailable", "reason": "One or both case observations unavailable"}
    raw_a = [f["raw_topology"] for f in left["formulas"]]
    raw_b = [f["raw_topology"] for f in right["formulas"]]
    norm_a = [f["style_ignored_topology"] for f in left["formulas"]]
    norm_b = [f["style_ignored_topology"] for f in right["formulas"]]
    # Compare actual structural evidence even when assertions failed. A matched
    # failure is not an accessibility pass; unavailable means evidence missing.
    status = ("fail" if "fail" in (left["status"], right["status"]) else
              "pass" if norm_a == norm_b else ("fail" if strict else "review"))
    return {"status": status, "left_status": left["status"], "right_status": right["status"],
            "left_failed_formula_indices": [f["index"] for f in left["formulas"] if f["errors"]],
            "right_failed_formula_indices": [f["index"] for f in right["formulas"] if f["errors"]],
            "raw_topology_equal": raw_a == raw_b,
            "style_ignored_topology_equal": norm_a == norm_b,
            "different_formula_indices": [i+1 for i in range(max(len(norm_a), len(norm_b)))
                if i >= len(norm_a) or i >= len(norm_b) or norm_a[i] != norm_b[i]],
            "strict": strict}


def evaluate(summary_path, qpdf):
    summary = json.loads(summary_path.read_text())
    if summary.get("schema") != 2 or summary.get("dirty") or not summary.get("commit"):
        raise ValueError("Require a clean identified schema-2 run")
    version = invoke([qpdf, "--version"])
    if version.returncode:
        raise ValueError("qpdf version check failed")
    result = {"commit": summary["commit"], "runner_sha256": summary.get("runner_sha256"),
              "fixtures_revision": summary.get("fixtures_revision"),
              "qpdf_version": version.stdout.strip(), "cases": {}, "pairs": {}}
    for name, case in summary["cases"].items():
        if name not in COUNTS:
            continue
        if case["status"] == "unsupported":
            result["cases"][name] = {"status": "unsupported"}
            continue
        if case["status"] not in ("pass", "nonconformant", "not_validated"):
            result["cases"][name] = {"status": "unavailable", "reason": case["status"]}
            continue
        work = summary_path.parent / name
        pdf = work / "probe.pdf"
        try:
            if digest(pdf) != case.get("pdf_sha256"):
                raise ValueError("PDF hash mismatch")
            proc = invoke([qpdf, "--json=2", "--json-key=qpdf",
                           "--json-stream-data=none", str(pdf)])
            raw = work / "mathml-qpdf.json"
            raw.write_text(proc.stdout, encoding="utf-8")
            (work / "mathml-qpdf.stderr.log").write_text(proc.stderr, encoding="utf-8")
            if proc.returncode:
                raise ValueError(f"qpdf exited {proc.returncode}; inspect retained diagnostics")
            if digest(pdf) != case["pdf_sha256"]:
                raise ValueError("PDF changed during inspection")
            item = math_report(json.loads(proc.stdout), name)
            item["qpdf_json_sha256"] = digest(raw)
            item["pdf_sha256"] = case["pdf_sha256"]
            item["validation_status"] = case["status"]
            result["cases"][name] = item
        except (OSError, ValueError, KeyError, TypeError, RecursionError,
                subprocess.TimeoutExpired) as exc:
            result["cases"][name] = {"status": "unavailable", "reason": str(exc)}
    for a, b, strict in (("article-mathml", "ximera-mathml", False),
                         ("article-radicals-traditional", "ximera-radicals-traditional", False),
                         ("article-radicals-unicode-math", "ximera-radicals-unicode-math", False),
                         ("article-radicals-lua-unicode-math", "ximera-radicals-lua-unicode-math", False),
                         ("ximera-problem-math-plain-traditional", "ximera-problem-math-answer-traditional", True),
                         ("ximera-problem-math-plain-unicode-math", "ximera-problem-math-answer-unicode-math", True),
                         ("ximera-problem-math-plain-lua-unicode-math", "ximera-problem-math-answer-lua-unicode-math", True),
                         ("article-answer-renderer-plain", "ximera-answer-renderer-plain", False),
                         ("article-answer-renderer-boxed", "ximera-answer-renderer-boxed", False),
                         ("article-answer-renderer-given", "ximera-answer-renderer-given", False),
                         ("ximera-theorem", "ximera-theorem-styled", True),
                         ("ximera-theorem-no-title", "ximera-theorem-no-title-styled", True)):
        pair = compare_pair(result["cases"], a, b, strict)
        if pair is not None:
            result["pairs"][a + ":" + b] = pair
    return result


def exit_status(result):
    statuses = [c["status"] for c in result["cases"].values()
                if c["status"] != "unsupported"]
    statuses += [p["status"] for p in result["pairs"].values() if p["status"] != "unsupported"]
    if not statuses or "unavailable" in statuses:
        return 2
    return int(any(s in ("fail", "review") for s in statuses))


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("summary", type=Path)
    ap.add_argument("--output", type=Path, required=True)
    ap.add_argument("--qpdf", default="qpdf")
    args = ap.parse_args()
    qpdf = shutil.which(args.qpdf)
    if not qpdf:
        print("qpdf missing", file=sys.stderr)
        return 2
    try:
        result = evaluate(args.summary.resolve(), qpdf)
        args.output.write_text(json.dumps(result, indent=2) + "\n")
    except (OSError, ValueError, KeyError, TypeError, subprocess.TimeoutExpired) as exc:
        print("INSPECTION ERROR:", exc, file=sys.stderr)
        return 2
    for name, case in result["cases"].items():
        print(f"{name:32} mathml={case['status']} formulas={case.get('formula_count', '-')}")
        for error in case.get("errors", []):
            print("  " + error)
        if case.get("reason"):
            print("  " + case["reason"])
        for formula in case.get("formulas", []):
            for error in formula["errors"]:
                print(f"  formula {formula['index']}: {error}")
    for name, pair in result["pairs"].items():
        print(f"{name}: {pair['status']} {json.dumps(pair)}")
    print("MathML report:", args.output)
    return exit_status(result)


if __name__ == "__main__":
    sys.exit(main())
