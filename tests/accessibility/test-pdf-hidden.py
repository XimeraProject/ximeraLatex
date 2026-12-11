#!/usr/bin/env python3
"""Synthetic tests for hidden-answer detection; no TeX tools needed."""
import importlib.util
from pathlib import Path
import sys
import unittest

sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location(
    "hidden", Path(__file__).with_name("check-pdf-hidden.py"))
h = importlib.util.module_from_spec(spec)
spec.loader.exec_module(h)


def fixture(solution=False, sentinel=False):
    m = h.mathml
    objs = {"trailer": {"value": {"/Root": "1 0 R"}}}
    def put(i, value):
        objs[f"obj:{i} 0 R"] = {"value": value}
        return f"{i} 0 R"
    put(1, {"/StructTreeRoot": "2 0 R"})
    put(2, {"/Namespaces": ["3 0 R", "4 0 R"], "/K": "5 0 R"})
    put(3, {"/NS": m.PDF2})
    put(4, {"/NS": m.MATHML})
    put(5, {"/S": "/Document", "/NS": "3 0 R", "/K": "6 0 R"})
    put(6, {"/S": "/Formula", "/NS": "3 0 R", "/K": "7 0 R"})
    put(7, {"/S": "/math", "/NS": "4 0 R", "/K": "8 0 R"})
    if solution:
        put(8, {"/S": "/mfrac", "/NS": "4 0 R", "/K": ["9 0 R", "10 0 R"]})
        put(9, {"/S": "/msup", "/NS": "4 0 R", "/K": ["11 0 R", "12 0 R"]})
        for i in (10, 11, 12):
            put(i, {"/S": "/mi", "/NS": "4 0 R", "/K": i})
    else:
        put(8, {"/S": "/mo", "/NS": "4 0 R", "/K": 1})
    if sentinel:
        objs["obj:8 0 R"]["value"]["/ActualText"] = "u:" + h.MARKER
    return {"qpdf": [{"jsonversion": 2}, objs]}


class TestHidden(unittest.TestCase):
    def test_hidden_clean(self):
        self.assertEqual(h.inspect(fixture(), " ".join(h.BODY), False)["status"], "pass")

    def test_retained_solution_structure(self):
        r = h.inspect(fixture(solution=True), " ".join(h.BODY), False)
        self.assertEqual(r["status"], "fail")
        self.assertEqual(r["solution_operation_tags"], ["mfrac", "msup"])

    def test_sentinel_channels(self):
        for d, text in ((fixture(sentinel=True), " ".join(h.BODY)),
                        (fixture(), " ".join(h.BODY) + " Zebra Quill Code")):
            self.assertEqual(h.inspect(d, text, False)["status"], "fail")

    def test_visible_control(self):
        text = h.BODY[0] + " " + h.MARKER + " " + h.BODY[1]
        self.assertEqual(h.inspect(fixture(solution=True), text, True)["status"], "pass")
        self.assertEqual(h.inspect(fixture(), text, True)["status"], "fail")

    def test_surrounding_text(self):
        self.assertEqual(h.inspect(fixture(), " ".join(reversed(h.BODY)), False)["status"], "fail")

    def test_positive_control_required(self):
        cases = {"article-hidden-answer-dots": {"status": "pass"}}
        h.qualify(cases)
        self.assertEqual(cases["article-hidden-answer-dots"]["status"], "unavailable")
        cases = {"article-hidden-answer-visible": {"status": "pass"},
                 "article-hidden-answer-dots": {"status": "pass"}}
        h.qualify(cases)
        self.assertEqual(h.exit_status({"cases": cases}), 0)


if __name__ == "__main__":
    unittest.main(verbosity=2)
