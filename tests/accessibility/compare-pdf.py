#!/usr/bin/env python3
"""Compare observed PDF/UA-2 findings, not PDF bytes or a compliance claim."""
import argparse
from collections import Counter
import json
import re
from pathlib import Path
import sys


def index_rules(validation):
    rules = validation["rules"]
    result = {r["id"]: r for r in rules}
    if len(result) != len(rules):
        raise ValueError("Duplicate rule identifiers")
    return result


def normalized_contexts(rule):
    # Retain context multiplicity and any text outside the volatile object number.
    # Do not erase the object type or structural path.
    return sorted(re.sub(r"\(\d+\s+\d+\s+obj\b", "(PDF-object", c)
                  for c in rule.get("contexts", []))


def common_input_changes(a, b):
    left, right = a.get("external_inputs", {}), b.get("external_inputs", {})
    return sorted(p for p in left.keys() & right.keys() if left[p] != right[p])


def compare(left, right, style_pair=False):
    result = {"baseline_commit": left.get("commit"),
              "candidate_commit": right.get("commit"), "cases": {},
              "incomparable": [], "style_pair": style_pair}
    for field, reason in (
        ("schema", "summary schema differs"),
        ("fixtures_revision", "fixture corpus differs"),
        ("runner_sha256", "runner differs"),
        ("tool_versions", "toolchain versions differ"),
    ):
        if left.get(field) != right.get(field):
            result["incomparable"].append(reason)
    if left.get("schema") != 2 or right.get("schema") != 2:
        result["incomparable"].append("unsupported summary schema (rerun both)")
    if not left.get("commit") or not right.get("commit"):
        result["incomparable"].append("missing source commit")
    if left.get("dirty") or right.get("dirty"):
        result["incomparable"].append("dirty source checkout")
    if style_pair and left.get("commit") != right.get("commit"):
        result["incomparable"].append("style comparison must use the same implementation commit")
    if style_pair:
        pairs = [("theorem-default-to-styled", "ximera-theorem", "ximera-theorem-styled")]
    else:
        pairs = [(name, name, name) for name in sorted(set(left["cases"]) | set(right["cases"]))]
    comparable_statuses = {"pass", "nonconformant", "expected_nonconformant", "unexpected_compliance"}
    for name, left_name, right_name in pairs:
        a, b = left["cases"].get(left_name), right["cases"].get(right_name)
        item = {"status": "incomparable", "reasons": []}
        result["cases"][name] = item
        if not a or not b:
            item["reasons"].append("missing case")
            continue
        if a["status"] == "unsupported" or b["status"] == "unsupported":
            item["status"] = "unsupported"
            item["reasons"].append("style API unavailable on at least one revision")
            continue
        if a.get("source_sha256") != b.get("source_sha256"):
            item["reasons"].append("different authored input")
        if style_pair:
            if a.get("styled") or not b.get("styled") or not b.get("style_sha256"):
                item["reasons"].append("invalid default/styled pair")
        elif (a.get("styled"), a.get("style_sha256")) != (b.get("styled"), b.get("style_sha256")):
            item["reasons"].append("different style input")
        if a.get("negative_control") != b.get("negative_control"):
            item["reasons"].append("different control expectations")
        item["reasons"].extend(result["incomparable"])
        for side, case in (("baseline", a), ("candidate", b)):
            if case["status"] not in comparable_statuses or not case.get("validation"):
                item["reasons"].append(side + " not validated: " + case["status"])
        changed_inputs = common_input_changes(a, b)
        if changed_inputs:
            item["reasons"].append("common external TeX inputs changed: " + ", ".join(changed_inputs))
        if item["reasons"]:
            continue
        va, vb = a["validation"], b["validation"]
        if va["profile"] != vb["profile"]:
            item["reasons"].append("validator profiles differ")
            continue
        x, y = index_rules(va), index_rules(vb)
        common = sorted(x.keys() & y.keys())
        same = [k for k in common if x[k]["failed_checks"] == y[k]["failed_checks"]
                and normalized_contexts(x[k]) == normalized_contexts(y[k])
                and x[k].get("object") == y[k].get("object")
                and x[k].get("test") == y[k].get("test")]
        changed = [k for k in common if k not in same]
        item.update({
            "status": "compared",
            "negative_control": bool(a.get("negative_control")),
            "baseline_status": a["status"], "candidate_status": b["status"],
            "baseline_conformant": va["is_compliant"], "candidate_conformant": vb["is_compliant"],
            "inherited_failures": [x[k] for k in same],
            "introduced_failures": [y[k] for k in sorted(y.keys() - x.keys())],
            "resolved_failures": [x[k] for k in sorted(x.keys() - y.keys())],
            "changed_existing_failures": [
                {"id": k, "before": x[k], "after": y[k],
                 "failed_check_delta": y[k]["failed_checks"] - x[k]["failed_checks"],
                 "removed_contexts": list((Counter(normalized_contexts(x[k])) -
                                           Counter(normalized_contexts(y[k]))).elements()),
                 "added_contexts": list((Counter(normalized_contexts(y[k])) -
                                         Counter(normalized_contexts(x[k]))).elements())}
                for k in changed],
            "external_input_set_changes": {
                "removed": sorted(a.get("external_inputs", {}).keys() - b.get("external_inputs", {}).keys()),
                "added": sorted(b.get("external_inputs", {}).keys() - a.get("external_inputs", {}).keys()),
            },
        })
    # Controls qualify attribution, not whether other observations are retained.
    result["control_warnings"] = []
    for side, summary in (("baseline", left), ("candidate", right)):
        for name, expected in (("article-control", "pass"),
                               ("article-untagged", "expected_nonconformant")):
            case = summary["cases"].get(name)
            if not case or case["status"] != expected:
                result["control_warnings"].append(
                    "%s %s: expected %s, observed %s" %
                    (side, name, expected, case["status"] if case else "missing"))
    return result


def exit_status(result):
    if (result["incomparable"] or result["control_warnings"] or
            any(c["status"] == "incomparable" for c in result["cases"].values()) or
            not any(c["status"] == "compared" for c in result["cases"].values())):
        return 2
    return int(any(c["introduced_failures"] or c["resolved_failures"] or
                   c["changed_existing_failures"] or
                   c["baseline_status"] != c["candidate_status"]
                   for c in result["cases"].values() if c["status"] == "compared"))


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("baseline", type=Path)
    ap.add_argument("candidate", type=Path)
    ap.add_argument("--style-pair", action="store_true",
                    help="Compare default and styled theorem cases on the same revision")
    ap.add_argument("--output", type=Path, help="Optional detailed JSON diff")
    args = ap.parse_args()
    try:
        result = compare(json.loads(args.baseline.read_text()),
                         json.loads(args.candidate.read_text()), args.style_pair)
    except (KeyError, TypeError, ValueError, OSError) as exc:
        print("INVALID SUMMARY:", exc, file=sys.stderr)
        return 2
    if args.output:
        args.output.write_text(json.dumps(result, indent=2) + "\n")
    for warning in result["incomparable"] + result["control_warnings"]:
        print("COMPARABILITY WARNING:", warning)
    for name, case in result["cases"].items():
        if case["status"] != "compared":
            print(name + ": " + case["status"].upper() + " (" + "; ".join(case["reasons"]) + ")")
            continue
        print("%s: %s -> %s; inherited=%d introduced=%d resolved=%d changed=%d" %
              (name, case["baseline_status"], case["candidate_status"],
               len(case["inherited_failures"]), len(case["introduced_failures"]),
               len(case["resolved_failures"]), len(case["changed_existing_failures"])))
        for k in ("introduced_failures", "resolved_failures", "changed_existing_failures"):
            for rule in case[k]:
                print("  %s: %s" % (k, rule["id"]))
    return exit_status(result)


if __name__ == "__main__":
    sys.exit(main())
