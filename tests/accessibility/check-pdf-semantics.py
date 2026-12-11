#!/usr/bin/env python3
"""Check narrow, fixture-specific semantic invariants in retained Poppler evidence.

This is a separate assessment from veraPDF. It is not a general PDF parser,
MathML validator, or proof of full accessibility.
"""
import argparse
import hashlib
import json
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

HEADING_CASES = {
    name: [("H1", "First Section"), ("H2", "First Subsection"),
           ("H1", "Second Section")]
    for name in ("article-headings", "article-headings-titlesec",
                 "article-headings-titleps", "ximera-headings")
}
HEADING_CASES.update({
    "article-control": [("H1", "Control heading"), ("H2", "Lists"),
                        ("H1", "Mathematics and footnotes")],
    "article-amsthm": [("H1", "Native amsthm structures")],
    "ximera-core": [("H1", "Reasoning"), ("H1", "Further reading")],
    "ximera-theorem": [("H1", "Theorem-like structures")],
    "ximera-theorem-styled": [("H1", "Theorem-like structures")],
})
TITLE_CASES = {
    "article-control": "Accessible PDF control",
    "article-amsthm": "Standard amsthm tagging control",
    "ximera-minimal": "Minimal Ximera accessibility probe",
    "ximera-title": "Diagnostic Title",
    "ximera-title-pretitle": "Diagnostic Title",
    "ximera-core": "Ximera semantic structure probe",
    "ximera-theorem": "Ximera theorem tagging probe",
    "ximera-theorem-styled": "Ximera theorem tagging probe",
    "ximera-theorem-no-title": "Ximera theorem isolation probe",
    "ximera-theorem-no-title-styled": "Ximera theorem isolation probe",
}
TITLE_CASES.update({name: "Heading diagnostic" for name in
                    ("article-headings", "article-headings-titlesec",
                     "article-headings-titleps", "ximera-headings")})
BODY_CASES = {
    "ximera-minimal": ["MinimalBodyMarker"],
    "ximera-title": ["Diagnostic Title", "TitleBodyMarker"],
    "ximera-title-pretitle": ["Diagnostic Pretitle", "Diagnostic Title",
                              "TitleBodyMarker"],
    "ximera-core": ["ProblemBodyMarker", "QuestionBodyMarker",
                    "FinalParagraphMarker"],
}
for name in ("article-amsthm", "ximera-theorem", "ximera-theorem-styled",
             "ximera-theorem-no-title", "ximera-theorem-no-title-styled"):
    BODY_CASES[name] = ["DefinitionBodyMarker", "ExampleBodyMarker",
                        "TheoremBodyMarker", "ProofBodyMarker", "TheoremEndMarker"]

for kind in ("plain", "answer"):
    for pkg in ("traditional", "unicode-math", "lua-unicode-math"):
        name = f"ximera-problem-math-{kind}-{pkg}"
        TITLE_CASES[name] = "Nested problem mathematical answer probe"
        BODY_CASES[name] = ["OuterMathMarker", "InnerMathMarker", "FinalMathMarker"]

for cls in ("article", "ximera"):
    for kind in ("plain", "boxed", "given"):
        name = f"{cls}-answer-renderer-{kind}"
        TITLE_CASES[name] = "Visible answer renderer probe"
        BODY_CASES[name] = ["SuperscriptMarker", "FractionMarker",
                            "RadicalMarker", "FinalRendererMarker"]

for name in ["article-image-alt","ximera-image-alt-direct","ximera-image-alt-wrapped","ximera-image-xmalt-only","article-image-artifact","ximera-image-artifact"]:
    TITLE_CASES[name] = "Image accessibility probe"
    BODY_CASES[name] = ["BeforeImageMarker", "AfterImageMarker"]
for name in ("article-table-headers", "article-table-noheaders", "ximera-table-headers"):
    TITLE_CASES[name] = "Table accessibility probe"
    BODY_CASES[name] = ["BeforeTableMarker", "AfterTableMarker"]

for name in ["article-tikz-alt","article-tikz-noalt","ximera-tikz-alt-direct","ximera-tikz-alt-wrapped","ximera-tikz-xmalt-only","article-tikz-artifact","ximera-tikz-artifact","article-pgfplots-alt","ximera-pgfplots-alt-wrapped"]:
    TITLE_CASES[name] = "Generated graphic accessibility probe"
    BODY_CASES[name] = ["BeforeDrawingMarker", "AfterDrawingMarker"]

COLLECTION_ROLES = {
    name: [("H1", "Collection Chapter"), ("H2", "Collection Section"),
           ("H3", "Inner Topic"), ("H2", "Collection Practice")]
    for name in ("article-collection-hierarchy", "xourse-roles",
                 "xourse-roles-title-diagnostic", "article-collection-grouped",
                 "article-collection-newline",
                 "xourse-roles-native-headings", "xourse-roles-tagging-default",
                 "xourse-roles-tagging-styled", "xourse-roles-tagging-pretitles",
                 "xourse-roles-tagging-multiline", "xourse-roles-tagging-newline",
                 "xourse-roles-navigation-baseline", "xourse-roles-navigation-tagged",
                 "xourse-roles-navigation-default-depth", "xourse-roles-navigation-semantic-only")
}
CONTENTS_CASES = {"xourse-toc": ["First Contents Topic", "Second Contents Topic"]}
for name in ("article-collection-hierarchy", "xourse-inclusion", "xourse-cover",
             "xourse-toc", "xourse-roles", "xourse-roles-title-diagnostic"):
    TITLE_CASES[name] = "Collection accessibility probe"
BODY_CASES.update({
    "article-collection-hierarchy": ["ChapterBodyMarker", "SectionBodyMarker",
                                    "InnerBodyMarker", "PracticeBodyMarker"],
    "xourse-inclusion": ["CollectionStartMarker", "FirstIncludedMarker",
                         "SecondIncludedMarker", "CollectionEndMarker"],
    "xourse-cover": ["CollectionEndMarker"],
    "xourse-toc": ["FirstContentsMarker", "SecondContentsMarker"],
    "xourse-roles": ["ChapterBodyMarker", "SectionBodyMarker", "InnerBodyMarker",
                     "PracticeBodyMarker", "CollectionEndMarker"],
    "xourse-roles-title-diagnostic": ["ChapterBodyMarker", "SectionBodyMarker",
                                      "InnerBodyMarker", "PracticeBodyMarker",
                                      "CollectionEndMarker"],
})

for name in ("article-collection-grouped", "article-collection-newline", "xourse-roles-native-headings",
             "xourse-roles-tagging-default", "xourse-roles-tagging-styled",
             "xourse-roles-navigation-baseline", "xourse-roles-navigation-tagged",
             "xourse-roles-navigation-default-depth", "xourse-roles-navigation-semantic-only"):
    TITLE_CASES[name] = "Collection accessibility probe"
    BODY_CASES[name] = list(BODY_CASES["xourse-roles"])

for name in ("xourse-roles-tagging-pretitles", "xourse-roles-tagging-multiline", "xourse-roles-tagging-newline"):
    TITLE_CASES[name] = "Collection accessibility probe"
    BODY_CASES[name] = ["ChapterPretitleMarker", "ChapterBodyMarker",
                        "SectionPretitleMarker", "SectionBodyMarker", "InnerBodyMarker",
                        "PracticePretitleMarker", "PracticeBodyMarker", "CollectionEndMarker"]


LINK_NOTE_CASES = {"article-links-notes", "ximera-links-notes-native",
                   "ximera-links-notes-wrapper"}
for name in LINK_NOTE_CASES:
    TITLE_CASES[name] = "Link and footnote probe"
    BODY_CASES[name] = ["BeforeLinkMarker", "AfterLinkMarker",
                        "AfterNoteMarker", "TargetBodyMarker"]

NODE = re.compile(r"^(\s*)([A-Za-z][A-Za-z0-9_-]*)\s+<ID\.[^>]+>")
QUOTED = re.compile(r'^\s*"(.*)"\s*$')


def parse_tree(text):
    """Read the indentation and quoted text of pdfinfo -struct-text output."""
    nodes = []
    stack = []
    for line in text.splitlines():
        match = NODE.match(line)
        if match:
            indent = len(match[1])
            while stack and stack[-1]["indent"] >= indent:
                stack.pop()
            node = {"tag": match[2], "indent": indent,
                    "parent": stack[-1] if stack else None,
                    "children": [], "text": [], "ordered": []}
            if stack:
                stack[-1]["children"].append(node)
                stack[-1]["ordered"].append(node)
            nodes.append(node)
            stack.append(node)
            continue
        match = QUOTED.match(line)
        if match and stack:
            indent = len(line) - len(line.lstrip())
            while stack and stack[-1]["indent"] >= indent:
                stack.pop()
            if not stack:
                raise ValueError("Text outside structure")
            stack[-1]["text"].append(match[1])
            stack[-1]["ordered"].append(match[1])
    roots = [n for n in nodes if n["parent"] is None]
    if len(roots) != 1 or roots[0]["tag"] != "Document":
        raise ValueError("Missing or ambiguous Document structure root")
    return nodes


def text_of(node):
    return " ".join(" ".join(text_of(x) if isinstance(x, dict) else x
                             for x in node["ordered"]).split())


def ancestors(node):
    while node["parent"] is not None:
        node = node["parent"]
        yield node


def heading_checks(nodes, expected, negative=False):
    headings = [n for n in nodes if re.fullmatch(r"H[1-9][0-9]*", n["tag"])]
    actual = [(n["tag"], text_of(n)) for n in headings]
    matches = len(actual) == len(expected) and all(
        a[0] == e[0] and (a[1] == e[1] or a[1].endswith(" " + e[1]))
        for a, e in zip(actual, expected))
    # Verify a nested H2 belongs to the preceding H1's Sect, rather than
    # merely counting tags; check all tested headings are inside Sect.
    sections = [next((a for a in ancestors(n) if a["tag"] == "Sect"), None)
                for n in headings]
    hierarchy = bool(headings) and all(s is not None for s in sections)
    if hierarchy:
        for i, n in enumerate(headings):
            if n["tag"] == "H2":
                previous = next((j for j in range(i-1, -1, -1)
                                 if headings[j]["tag"] == "H1"), None)
                if previous is None or not any(
                        a is sections[previous] for a in ancestors(sections[i])):
                    hierarchy = False
            elif n["tag"] == "H1" and any(
                    a["tag"] == "Sect" for a in ancestors(sections[i])):
                hierarchy = False
    paragraph_hits = [label for _, label in expected if any(
        n["tag"] == "P" and (text_of(n) == label or
                             text_of(n).endswith(" " + label)) for n in nodes)]
    if negative:
        # This control demonstrates the known defect, not a passing accessible PDF.
        status = ("expected_defect" if not headings and
                  len(paragraph_hits) == len(expected) else "control_changed")
    else:
        status = "pass" if matches and hierarchy else "fail"
    return {"status": status, "expected": expected, "actual": actual,
            "hierarchy_ok": hierarchy, "paragraph_heading_hits": paragraph_hits}


def collection_role_checks(nodes, expected):
    """Proposed semantic hierarchy for this no-part collection fixture."""
    headings = [n for n in nodes if re.fullmatch(r"H[1-9][0-9]*", n["tag"])]
    actual = [(n["tag"], text_of(n)) for n in headings]
    matches = len(actual) == len(expected) and all(
        a[0] == e[0] and (a[1] == e[1] or a[1].endswith(" " + e[1]))
        for a, e in zip(actual, expected))
    sections = [next((a for a in ancestors(n) if a["tag"] == "Sect"), None)
                for n in headings]
    hierarchy = bool(headings) and all(s is not None for s in sections)
    if hierarchy:
        for i, n in enumerate(headings):
            level = int(n["tag"][1:])
            if level == 1:
                hierarchy &= not any(a["tag"] == "Sect" for a in ancestors(sections[i]))
            else:
                previous = next((j for j in range(i-1, -1, -1)
                                 if int(headings[j]["tag"][1:]) < level), None)
                hierarchy &= (previous is not None and
                              int(headings[previous]["tag"][1:]) == level - 1 and
                              any(a is sections[previous] for a in ancestors(sections[i])))
    paragraph_hits = [label for _, label in expected if any(
        n["tag"] == "P" and (text_of(n) == label or text_of(n).endswith(" " + label))
        for n in nodes)]
    return {"status": "pass" if matches and hierarchy else "fail",
            "expected": expected, "actual": actual, "hierarchy_ok": bool(hierarchy),
            "paragraph_heading_hits": paragraph_hits}


def link_note_checks(nodes):
    """Narrow marker-based semantic checks, independent of validator status."""
    link_text = [text_of(n) for n in nodes if n["tag"] == "Link"]
    notes = [n for n in nodes if n["tag"] in ("FENote", "Note")]
    note_text = [text_of(n) for n in notes]
    expected_links = ["ExternalResourceMarker", "InternalTargetMarker"]
    # The native and wrapper versions intentionally include a URL note;
    # footnote label/return links and the URL itself are additional links.
    links_ok = all(sum(marker in text for text in link_text) == 1
                   for marker in expected_links)
    # The URL note repeats the external link label as ordinary text.
    # Use unique body markers to avoid treating a repeated label as a note.
    ordinary = [text for text in note_text if "OrdinaryNoteMarker" in text]
    url = [text for text in note_text if "ExternalResourceMarker" in text
           and "example.org" in text]
    notes_ok = len(notes) == 2 and len(ordinary) == 1 and len(url) == 1
    return {"status": "pass" if links_ok and notes_ok else "fail",
            "links_ok": links_ok, "notes_ok": notes_ok,
            "link_text": link_text, "note_text": note_text}


def contents_checks(nodes, labels):
    tocs = [n for n in nodes if n["tag"] == "TOC"]
    entries = [text_of(n) for n in nodes if n["tag"] == "TOCI" and
               any(a["tag"] == "TOC" for a in ancestors(n))]
    positions = [next((i for i, entry in enumerate(entries) if label in entry), -1)
                 for label in labels]
    good = bool(tocs) and all(p >= 0 for p in positions) and positions == sorted(set(positions))
    return {"status": "pass" if good else "fail", "toc_count": len(tocs),
            "expected": labels, "entries": entries}


def metadata_title(text):
    root = ET.fromstring(text)
    ns = {"dc": "http://purl.org/dc/elements/1.1/",
          "rdf": "http://www.w3.org/1999/02/22-rdf-syntax-ns#"}
    return [(" ".join((x.text or "").split())) for x in
            root.findall(".//dc:title/rdf:Alt/rdf:li", ns)]


def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()


def evidence(work, case, key):
    record = case.get("inspection", {}).get(key, {})
    path = work / ("pdfinfo-" + key + ".txt")
    if record.get("status") != "captured" or not record.get("sha256"):
        raise ValueError("Missing authenticated " + key + " capture; rerun current runner")
    if digest(path) != record["sha256"]:
        raise ValueError("Modified " + key + " evidence")
    return path.read_text(encoding="utf-8")


def evaluate(summary_path):
    summary = json.loads(summary_path.read_text())
    if summary.get("schema") != 2 or summary.get("dirty") or not summary.get("commit"):
        raise ValueError("Require a clean, identified schema-2 run")
    result = {"commit": summary["commit"], "runner_sha256": summary.get("runner_sha256"),
              "fixtures_revision": summary.get("fixtures_revision"),
              "pdfinfo_version": summary.get("tool_versions", {}).get("pdfinfo"),
              "cases": {}}
    for name, case in summary["cases"].items():
        if name not in HEADING_CASES and name not in TITLE_CASES and name not in BODY_CASES:
            continue
        item = {"validation_status": case["status"], "checks": {}}
        result["cases"][name] = item
        if case["status"] == "unsupported":
            item["status"] = "unsupported"
            continue
        if case["status"] not in ("pass", "nonconformant", "not_validated"):
            item.update(status="unavailable", reason=case["status"],
                        paragraph_hook_imbalance=case.get("paragraph_hook_imbalance"))
            continue
        work = summary_path.parent / name
        try:
            if digest(work / "probe.pdf") != case.get("pdf_sha256"):
                raise ValueError("PDF hash mismatch")
            nodes = parse_tree(evidence(work, case, "structure-text"))
            checks = item["checks"]
            if name in HEADING_CASES:
                checks["headings"] = heading_checks(
                    nodes, HEADING_CASES[name], name == "article-headings-titlesec")
            if name in COLLECTION_ROLES:
                checks["collection_roles"] = collection_role_checks(nodes, COLLECTION_ROLES[name])
            if name in LINK_NOTE_CASES:
                checks["link_notes"] = link_note_checks(nodes)
            if name in CONTENTS_CASES:
                checks["contents"] = contents_checks(nodes, CONTENTS_CASES[name])
            if name in TITLE_CASES:
                titles = metadata_title(evidence(work, case, "metadata"))
                checks["metadata_title"] = {
                    "status": "pass" if TITLE_CASES[name] in titles else "fail",
                    "expected": TITLE_CASES[name], "actual": titles}
            if name in BODY_CASES:
                # A marker must occur in tagged paragraph content, not merely in
                # raw extracted PDF text. Preserve marker order for these probes.
                body = " ".join(text_of(n) for n in nodes if n["tag"] == "P" and
                                not any(a["tag"] == "P" for a in ancestors(n)))
                positions = [body.find(m) for m in BODY_CASES[name]]
                checks["tagged_body_order"] = {
                    "status": "pass" if all(p >= 0 for p in positions) and
                    positions == sorted(set(positions)) else "fail",
                    "markers": BODY_CASES[name], "positions": positions}
            statuses = {c["status"] for c in checks.values()}
            item["status"] = ("fail" if "fail" in statuses else
                              "control_changed" if "control_changed" in statuses else
                              "expected_defect" if "expected_defect" in statuses else "pass")
        except (OSError, ValueError, ET.ParseError) as exc:
            item.update(status="unavailable", reason=str(exc))
    return result


def exit_status(result):
    statuses = [c["status"] for c in result["cases"].values()
                if c["status"] != "unsupported"]
    if not statuses or any(s in ("unavailable", "control_changed") for s in statuses):
        return 2
    return int("fail" in statuses)


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("summary", type=Path)
    ap.add_argument("--output", type=Path)
    args = ap.parse_args()
    try:
        result = evaluate(args.summary.resolve())
    except (OSError, ValueError, KeyError, TypeError) as exc:
        print("INVALID SUMMARY:", exc, file=sys.stderr)
        return 2
    for name, case in result["cases"].items():
        print(f"{name:32} semantic={case['status']}  validation={case['validation_status']}")
        if case.get("reason"):
            print("  " + case["reason"])
        for check, data in case["checks"].items():
            if data["status"] != "pass":
                print("  " + check + ": " + json.dumps(data, ensure_ascii=False))
    if args.output:
        args.output.write_text(json.dumps(result, indent=2) + "\n")
    return exit_status(result)


if __name__ == "__main__":
    sys.exit(main())
