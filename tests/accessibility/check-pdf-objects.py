#!/usr/bin/env python3
"""Fixture-level Figure/Alt and Table row/header checks using qpdf JSON."""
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
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)

ALT = "A red square on the left and a blue square on the right."
IMAGE_CASES = {"article-image-alt", "ximera-image-alt-direct",
               "ximera-image-alt-wrapped", "ximera-image-xmalt-only",
               "article-image-artifact", "ximera-image-artifact"}
TIKZ_ALT = "A line segment rises from the origin to the point two comma one."
PLOT_ALT = "The graph of y equals x squared is an upward-opening parabola with vertex at the origin."
TIKZ_CASES = {"article-tikz-alt","article-tikz-noalt","ximera-tikz-alt-direct","ximera-tikz-alt-wrapped","ximera-tikz-xmalt-only","article-tikz-artifact","ximera-tikz-artifact"}
PLOT_CASES = {"article-pgfplots-alt", "ximera-pgfplots-alt-wrapped"}
GRAPHIC_CASES = IMAGE_CASES | TIKZ_CASES | PLOT_CASES
TABLE_CASES = {"article-table-headers", "article-table-noheaders",
               "ximera-table-headers"}


def pdf_string(value):
    if not isinstance(value, str):
        return None
    if value.startswith("u:"):
        return value[2:]
    if value.startswith("b:"):
        raw = bytes.fromhex(value[2:])
        if raw.startswith((b"\xfe\xff", b"\xff\xfe")):
            return raw.decode("utf-16")
        # For this ASCII-only fixture, other encodings need review.
        return raw.decode("ascii")
    return None


def table_rows(node):
    for child in m.element_children(node):
        if child["tag"] == "TR":
            yield child
        elif child["tag"] in ("THead", "TBody", "TFoot"):
            yield from table_rows(child)


LINK_CASES = {"article-links-notes", "ximera-links-notes-native",
              "ximera-links-notes-wrapper"}


def link_annotations(pdf, nodes):
    """Check fixture link annotations, structure ownership, and named targets."""
    catalog = pdf.dictionary(pdf.objects["trailer"]["value"]["/Root"])
    pages = []
    def walk_pages(ref):
        obj = pdf.dictionary(ref)
        if obj.get("/Type") == "/Page":
            pages.append((ref, obj))
        elif obj.get("/Type") == "/Pages":
            for child in pdf.resolve(obj["/Kids"]):
                walk_pages(child)
        else:
            raise ValueError("Unexpected page tree node")
    walk_pages(catalog["/Pages"])

    def name(value):
        value = pdf.resolve(value)
        if isinstance(value, str) and value.startswith("/"):
            return value[1:]
        return pdf_string(value)

    destinations = {}
    def walk_names(ref):
        obj = pdf.dictionary(ref)
        pairs = pdf.resolve(obj.get("/Names", []))
        if len(pairs) % 2:
            raise ValueError("Odd destination name tree")
        for i in range(0, len(pairs), 2):
            key = name(pairs[i])
            if key is None or key in destinations:
                raise ValueError("Invalid or duplicate destination name")
            destinations[key] = pairs[i + 1]
        for child in pdf.resolve(obj.get("/Kids", [])):
            walk_names(child)

    names = pdf.dictionary(catalog.get("/Names", {}))
    if "/Dests" in names:
        walk_names(names["/Dests"])
    for key, value in pdf.dictionary(catalog.get("/Dests", {})).items():
        destinations[key.lstrip("/")] = value

    # Recover OBJR targets from the raw /K entries of reachable Link nodes.
    # Do not attribute OBJRs belonging to nested independent Link elements.
    owners = {}
    def owned_objects(value):
        for _, obj in pdf.entries(value):
            if isinstance(obj, dict):
                if obj.get("/Type") == "/OBJR":
                    yield obj.get("/Obj")
                elif "/S" in obj and obj["/S"] != "/Link":
                    yield from owned_objects(obj.get("/K"))
    for node in nodes:
        if node["tag"] == "Link" and node["ref"]:
            for ref in owned_objects(pdf.dictionary(node["ref"]).get("/K")):
                owners[ref] = owners.get(ref, 0) + 1

    errors, records = [], []
    page_refs = {ref for ref, _ in pages}
    for page_number, (_, page) in enumerate(pages, 1):
        for ref in pdf.resolve(page.get("/Annots", [])):
            annot = pdf.dictionary(ref)
            if annot.get("/Subtype") != "/Link":
                continue
            action = pdf.dictionary(annot.get("/A", {}))
            kind = action.get("/S", "/GoTo" if "/Dest" in annot else None)
            target, resolves = None, None
            if kind == "/URI":
                target = pdf_string(pdf.resolve(action.get("/URI")))
            elif kind == "/GoTo":
                dest = pdf.resolve(action.get("/D", annot.get("/Dest")))
                if isinstance(dest, str):
                    target = name(dest)
                    dest = pdf.resolve(destinations.get(target))
                if isinstance(dest, dict):
                    dest = pdf.resolve(dest.get("/D"))
                resolves = isinstance(dest, list) and bool(dest) and isinstance(dest[0], str) and dest[0] in page_refs
                if not resolves:
                    errors.append(f"Unresolved internal link {ref}")
            else:
                errors.append(f"Unexpected link action {kind}")
            if owners.get(ref, 0) != 1:
                errors.append(f"Link annotation {ref} does not have exactly one reachable Link owner")
            records.append({"page": page_number, "ref": ref, "action": kind,
                            "target": target, "destination_resolves": resolves,
                            "structure_owners": owners.get(ref, 0)})
    if sum(r["action"] == "/URI" and r["target"] == "https://example.org/"
           for r in records) < 2:
        errors.append("Expected external link and URL-footnote link")
    if not any(r["action"] == "/GoTo" and r["destination_resolves"] for r in records):
        errors.append("Expected a resolvable internal link")
    return {"status": "fail" if errors else "pass", "errors": errors,
            "link_annotations": records}


def inspect(data, name):
    pdf = m.PdfObjects(data)
    _, tree = pdf.structure()
    nodes = list(m.descendants(tree))
    if name in LINK_CASES:
        return link_annotations(pdf, nodes)
    errors = []
    if name in GRAPHIC_CASES:
        figures = [n for n in nodes if n["tag"] == "Figure"]
        descriptions = [pdf_string(n.get("alt")) for n in figures]
        artifact = name.endswith("-artifact")
        if artifact:
            if figures:
                errors.append("Decorative image unexpectedly exposed as Figure")
        else:
            if len(figures) != 1:
                errors.append(f"Expected one Figure, got {len(figures)}")
            expected_alt = TIKZ_ALT if name in TIKZ_CASES else PLOT_ALT if name in PLOT_CASES else ALT
            if descriptions != [expected_alt]:
                errors.append("Expected authored description on Figure /Alt")
            if len(figures) == 1 and not any(
                    c.get("content") in ("MCID", "MCR")
                    for n in m.descendants(figures) for c in n["children"]):
                errors.append("Figure has no reachable marked-content reference")
        result = {"figure_count": len(figures), "figure_alt": descriptions,
                  "artifact_expected": artifact}
    elif name in TABLE_CASES:
        tables = [n for n in nodes if n["tag"] == "Table"]
        rows = [[c["tag"] for c in m.element_children(row)]
                for table in tables for row in table_rows(table)]
        expected = [["TH", "TH"], ["TD", "TD"], ["TD", "TD"]]
        if len(tables) != 1:
            errors.append(f"Expected one Table, got {len(tables)}")
        if rows != expected:
            errors.append(f"Expected header/data rows {expected}, got {rows}")
        result = {"table_count": len(tables), "rows": rows}
    else:
        raise ValueError("Unknown object fixture")
    return {"status": "fail" if errors else "pass", "errors": errors, **result}


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def evaluate(summary_path, qpdf):
    summary = json.loads(summary_path.read_text())
    if summary.get("schema") != 2 or summary.get("dirty") or not summary.get("commit"):
        raise ValueError("Require a clean identified schema-2 run")
    version = subprocess.run([qpdf, "--version"], capture_output=True,
                             text=True, timeout=30, check=True)
    result = {"commit": summary["commit"], "runner_sha256": summary.get("runner_sha256"),
              "fixtures_revision": summary.get("fixtures_revision"),
              "qpdf_version": version.stdout.strip(), "cases": {}}
    for name, case in summary["cases"].items():
        if name not in GRAPHIC_CASES | TABLE_CASES | LINK_CASES:
            continue
        if case["status"] not in ("pass", "nonconformant", "not_validated"):
            result["cases"][name] = {"status": "unavailable", "reason": case["status"]}
            continue
        work = summary_path.parent / name
        pdf = work / "probe.pdf"
        try:
            if digest(pdf) != case.get("pdf_sha256"):
                raise ValueError("PDF hash mismatch")
            proc = subprocess.run([qpdf, "--json=2", "--json-key=qpdf",
                                   "--json-stream-data=none", str(pdf)],
                                  capture_output=True, text=True, encoding="utf-8",
                                  errors="strict", timeout=120)
            raw = work / "object-qpdf.json"
            raw.write_text(proc.stdout, encoding="utf-8")
            (work / "object-qpdf.stderr.log").write_text(proc.stderr, encoding="utf-8")
            if proc.returncode:
                raise ValueError(f"qpdf exited {proc.returncode}; inspect logs")
            if digest(pdf) != case["pdf_sha256"]:
                raise ValueError("PDF changed during inspection")
            item = inspect(json.loads(proc.stdout), name)
            item.update(pdf_sha256=case["pdf_sha256"], qpdf_json_sha256=digest(raw),
                        validation_status=case["status"])
            result["cases"][name] = item
        except (OSError, ValueError, KeyError, TypeError, RecursionError,
                subprocess.TimeoutExpired) as exc:
            result["cases"][name] = {"status": "unavailable", "reason": str(exc)}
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
    qpdf = shutil.which("qpdf")
    if not qpdf:
        print("qpdf required", file=sys.stderr)
        return 2
    try:
        result = evaluate(args.summary.resolve(), qpdf)
        args.output.write_text(json.dumps(result, indent=2) + "\n")
    except (OSError, ValueError, KeyError, TypeError, subprocess.SubprocessError) as exc:
        print("INSPECTION ERROR:", exc, file=sys.stderr)
        return 2
    for name, case in result["cases"].items():
        print(f"{name:32} objects={case['status']}")
        print("  " + json.dumps({k: v for k, v in case.items()
                                 if k not in ("status", "pdf_sha256", "qpdf_json_sha256")},
                                ensure_ascii=False))
    print("Object report:", args.output)
    return exit_status(result)


if __name__ == "__main__":
    sys.exit(main())
