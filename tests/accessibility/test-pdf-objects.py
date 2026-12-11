#!/usr/bin/env python3
"""Synthetic image/table object checks."""
import importlib.util
from pathlib import Path
import sys
import unittest

sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location(
    "objects", Path(__file__).with_name("check-pdf-objects.py"))
o = importlib.util.module_from_spec(spec)
spec.loader.exec_module(o)


def fixture(children):
    objs = {"trailer": {"value": {"/Root": "1 0 R"}},
            "obj:1 0 R": {"value": {"/StructTreeRoot": "2 0 R"}},
            "obj:2 0 R": {"value": {"/K": {"/S": "/Document",
                                           "/K": children}}}}
    return {"qpdf": [{"jsonversion": 2}, objs]}


def node(tag, children=None, **attrs):
    result = {"/S": "/" + tag, **attrs}
    if children is not None:
        result["/K"] = children
    return result


class TestObjects(unittest.TestCase):
    def test_image_alt(self):
        d = fixture([node("Figure", 1, **{"/Alt": "u:" + o.ALT})])
        self.assertEqual(o.inspect(d, "article-image-alt")["status"], "pass")

    def test_missing_alt(self):
        d = fixture([node("Figure", 1), node("P", 2, **{"/Alt": "u:" + o.ALT})])
        self.assertEqual(o.inspect(d, "ximera-image-xmalt-only")["status"], "fail")

    def test_artifact(self):
        self.assertEqual(o.inspect(fixture([node("P", 1)]),
                                   "article-image-artifact")["status"], "pass")
        self.assertEqual(o.inspect(fixture([node("Figure", 1)]),
                                   "article-image-artifact")["status"], "fail")

    def test_table(self):
        row = lambda a, b: node("TR", [node(a, 1), node(b, 2)])
        d = fixture([node("Table", [node("THead", row("TH", "TH")),
                                    node("TBody", [row("TD", "TD"), row("TD", "TD")])])])
        self.assertEqual(o.inspect(d, "article-table-headers")["status"], "pass")

    def test_header_missing(self):
        row = node("TR", [node("TD", 1), node("TD", 2)])
        d = fixture([node("Table", [row, row, row])])
        self.assertEqual(o.inspect(d, "article-table-noheaders")["status"], "fail")

    def test_tikz_alt(self):
        d = fixture([node("Figure", 1, **{"/Alt": "u:" + o.TIKZ_ALT})])
        for name in ("article-tikz-alt", "ximera-tikz-alt-direct",
                     "ximera-tikz-alt-wrapped"):
            self.assertEqual(o.inspect(d, name)["status"], "pass")
        self.assertEqual(o.inspect(d, "article-pgfplots-alt")["status"], "fail")

    def test_pgfplots_alt(self):
        d = fixture([node("Figure", 1, **{"/Alt": "u:" + o.PLOT_ALT})])
        self.assertEqual(o.inspect(d, "ximera-pgfplots-alt-wrapped")["status"], "pass")

    def test_tikz_missing_figure(self):
        d = fixture([node("P", 1)])
        self.assertEqual(o.inspect(d, "article-tikz-noalt")["status"], "fail")
        self.assertEqual(o.inspect(d, "ximera-tikz-xmalt-only")["status"], "fail")
        self.assertEqual(o.inspect(d, "ximera-tikz-artifact")["status"], "pass")

    def test_link_annotations(self):
        d = fixture(["3 0 R"])
        objs = d["qpdf"][1]
        objs["obj:1 0 R"]["value"].update({
            "/Pages": "4 0 R", "/Names": {"/Dests": {"/Names": [
                "u:target", ["5 0 R", "/Fit"]]}}})
        objs["obj:3 0 R"] = {"value": node("Link", [
            {"/Type": "/OBJR", "/Obj": ref} for ref in ("6 0 R", "7 0 R", "8 0 R")])}
        objs["obj:4 0 R"] = {"value": {"/Type": "/Pages", "/Kids": ["5 0 R"]}}
        objs["obj:5 0 R"] = {"value": {"/Type": "/Page", "/Annots": ["6 0 R", "7 0 R", "8 0 R"]}}
        for ref in ("6 0 R", "7 0 R"):
            objs["obj:" + ref] = {"value": {"/Subtype": "/Link", "/A": {
                "/S": "/URI", "/URI": "u:https://example.org/"}}}
        objs["obj:8 0 R"] = {"value": {"/Subtype": "/Link", "/A": {
            "/S": "/GoTo", "/D": "u:target"}}}
        self.assertEqual(o.inspect(d, "article-links-notes")["status"], "pass")
        objs["obj:8 0 R"]["value"]["/A"]["/D"] = "u:missing"
        self.assertEqual(o.inspect(d, "article-links-notes")["status"], "fail")
        objs["obj:8 0 R"]["value"]["/A"]["/D"] = "u:target"
        objs["obj:3 0 R"]["value"]["/K"].pop()
        self.assertEqual(o.inspect(d, "article-links-notes")["status"], "fail")

    def test_alt_encoding(self):
        self.assertEqual(o.pdf_string("b:feff" + o.ALT.encode("utf-16-be").hex()), o.ALT)


if __name__ == "__main__":
    unittest.main(verbosity=2)
