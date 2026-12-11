#!/usr/bin/env python3
"""Synthetic qpdf JSON tests, based on the observed object layout."""
import copy
import importlib.util
from pathlib import Path
import sys
import unittest

sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location(
    "mathml", Path(__file__).with_name("check-pdf-mathml.py"))
m = importlib.util.module_from_spec(spec)
spec.loader.exec_module(m)


def example():
    objs = {"trailer": {"value": {"/Root": "1 0 R"}}}
    def put(i, value):
        objs[f"obj:{i} 0 R"] = {"value": value}
        return f"{i} 0 R"
    put(1, {"/StructTreeRoot": "2 0 R"})
    put(2, {"/Namespaces": ["3 0 R", "4 0 R"], "/K": "5 0 R"})
    put(3, {"/NS": m.PDF2})
    put(4, {"/NS": m.MATHML})
    put(5, {"/S": "/Document", "/NS": "3 0 R",
            "/K": ["6 0 R", "12 0 R", "18 0 R", "24 0 R"]})
    for i in (6, 12, 18, 24):
        put(i, {"/S": "/Formula", "/NS": "3 0 R", "/K": [0, f"{i+1} 0 R", 4]})
        put(i+1, {"/S": "/math", "/NS": "4 0 R", "/K": f"{i+2} 0 R"})
        put(i+2, {"/S": "/msup", "/NS": "4 0 R",
                  "/K": [f"{i+3} 0 R", f"{i+4} 0 R"]})
        put(i+3, {"/S": "/mi", "/NS": "4 0 R", "/K": {"/Type": "/MCR", "/MCID": 1}})
        put(i+4, {"/S": "/mn", "/NS": "4 0 R", "/K": 2})
    return {"qpdf": [{"jsonversion": 2}, objs]}


def obj(data, i):
    return data["qpdf"][1][f"obj:{i} 0 R"]["value"]


class TestMathML(unittest.TestCase):
    def test_structure(self):
        r = m.math_report(example(), "article-control")
        self.assertEqual(r["status"], "pass")
        self.assertEqual(r["formula_count"], 4)
        self.assertEqual(r["formulas"][0]["marked_content_refs"], 2)

    def test_wrong_namespace(self):
        d = example()
        obj(d, 9)["/NS"] = "3 0 R"
        self.assertEqual(m.math_report(d, "article-control")["status"], "fail")

    def test_missing_root(self):
        d = example()
        obj(d, 6)["/K"] = [0, 4]
        self.assertEqual(m.math_report(d, "article-control")["status"], "fail")

    def test_wrong_arity(self):
        d = example()
        obj(d, 8)["/K"] = ["9 0 R"]
        self.assertEqual(m.math_report(d, "article-control")["status"], "fail")

    def test_no_marked_content(self):
        d = example()
        obj(d, 9).pop("/K")
        obj(d, 10).pop("/K")
        self.assertEqual(m.math_report(d, "article-control")["status"], "fail")

    def test_cycle(self):
        d = example()
        obj(d, 8)["/K"] = ["8 0 R"]
        with self.assertRaises(ValueError):
            m.math_report(d, "article-control")

    def test_indirect_array(self):
        d = example()
        d["qpdf"][1]["obj:99 0 R"] = {"value": obj(d, 8)["/K"]}
        obj(d, 8)["/K"] = "99 0 R"
        self.assertEqual(m.math_report(d, "article-control")["status"], "pass")

    def test_style_wrapper(self):
        d = example()
        d["qpdf"][1]["obj:99 0 R"] = {"value": {
            "/S": "/mstyle", "/NS": "4 0 R", "/K": "8 0 R"}}
        obj(d, 7)["/K"] = "99 0 R"
        a = m.math_report(example(), "article-control")
        b = m.math_report(d, "article-control")
        pair = m.compare_pair({"a": a, "b": b}, "a", "b", True)
        self.assertEqual(pair["status"], "pass")
        self.assertFalse(pair["raw_topology_equal"])

    def test_order_changes(self):
        d = example()
        obj(d, 8)["/K"].reverse()
        a = m.math_report(example(), "article-control")
        b = m.math_report(d, "article-control")
        self.assertEqual(m.compare_pair({"a": a, "b": b}, "a", "b", True)["status"], "fail")
        self.assertEqual(m.compare_pair({"a": a, "b": b}, "a", "b", False)["status"], "review")

    def test_radical_control(self):
        d = example()
        obj(d, 5)["/K"] = ["6 0 R", "12 0 R", "18 0 R"]
        obj(d, 8)["/S"] = "/msqrt"
        obj(d, 8)["/K"] = "9 0 R"
        obj(d, 14)["/S"] = "/mroot"
        obj(d, 20)["/S"] = "/mroot"
        case = "article-radicals-unicode-math"
        self.assertEqual(m.math_report(d, case)["status"], "pass")
        # A valid radical with the wrong index relationship must fail.
        obj(d, 14)["/S"] = "/msqrt"
        obj(d, 14)["/K"] = "15 0 R"
        report = m.math_report(d, case)
        self.assertEqual(report["status"], "fail")
        self.assertEqual(report["formulas"][1]["mathml_tag_counts"]["mroot"] if
                         "mroot" in report["formulas"][1]["mathml_tag_counts"] else 0, 0)

    def test_multiple_math_roots_retained(self):
        d = example()
        obj(d, 6)["/K"].append("25 0 R")
        obj(d, 5)["/K"].remove("24 0 R")
        report = m.math_report(d, "article-control")
        self.assertEqual(report["status"], "fail")
        self.assertEqual(report["formulas"][0]["direct_math_roots"], 2)
        self.assertEqual(len(report["formulas"][0]["raw_topology"]), 2)
        self.assertNotIn("MathML elements outside recognized Formula math roots", report["errors"])

    def test_formula_list_depths(self):
        def node(tag, *children):
            return {"tag": tag, "children": list(children)}
        formula = node("Formula")
        tree = [node("Document",
                     node("L", node("LI", node("LBody",
                         formula, formula,
                         node("L", node("LI", node("LBody",
                             formula, formula, formula)))))),
                     formula)]
        self.assertEqual(list(m.formula_list_depths(tree)), m.PROBLEM_DEPTHS)
        self.assertEqual(list(m.formula_list_depths([formula])), [0])

    def test_failed_pair_retains_evidence(self):
        d = example()
        obj(d, 8)["/K"] = "9 0 R"
        report = m.math_report(d, "article-control")
        pair = m.compare_pair({"a": report, "b": report}, "a", "b", True)
        self.assertEqual(pair["status"], "fail")
        self.assertTrue(pair["raw_topology_equal"])
        self.assertEqual(pair["left_failed_formula_indices"], [1])
        self.assertEqual(pair["right_failed_formula_indices"], [1])
        self.assertEqual(m.exit_status({"cases": {"a": report}, "pairs": {"p": pair}}), 1)
        self.assertEqual(m.compare_pair({"a": report, "b": {"status": "unavailable"}},
                                        "a", "b", True)["status"], "unavailable")

    def test_renderer_probe_operations(self):
        d = example()
        obj(d, 5)["/K"] = ["6 0 R", "12 0 R", "18 0 R"]
        obj(d, 14)["/S"] = "/mfrac"
        obj(d, 20)["/S"] = "/mroot"
        self.assertEqual(m.math_report(d, "article-answer-renderer-plain")["status"], "pass")
        self.assertEqual(m.math_report(d, "article-answer-renderer-given")["status"], "fail")

    def test_bad_reference(self):
        d = example()
        obj(d, 8)["/K"] = ["999 0 R"]
        with self.assertRaises(ValueError):
            m.math_report(d, "article-control")


if __name__ == "__main__":
    unittest.main(verbosity=2)
