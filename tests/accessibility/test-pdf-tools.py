#!/usr/bin/env python3
"""Unit tests without TeX or veraPDF; XML shaped like official CLI examples."""
import copy
import importlib.util
from pathlib import Path
import sys
import tempfile
import unittest

sys.dont_write_bytecode = True
HERE = Path(__file__).resolve().parent


def load(filename, name):
    spec = importlib.util.spec_from_file_location(name, HERE / filename)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


runner = load("run-pdf.py", "a11y_pdf_runner")
compare = load("compare-pdf.py", "a11y_pdf_compare")


def xml(compliant=False, context="root/document[0]/StructTreeRoot[0](8 0 obj PDStructTreeRoot)"):
    checks = "" if compliant else f"""
    <rule specification="ISO 14289-2:2024" clause="8.2" testNumber="3"
      status="failed" passedChecks="0" failedChecks="1">
      <description>Example missing association</description>
      <object>PDStructTreeRoot</object><test>fixtureTest</test>
      <check status="failed"><context>{context}</context></check>
    </rule>"""
    c = int(compliant)
    return f"""<?xml version="1.0"?>
<report xmlns="http://www.verapdf.org/MachineReadableReport"><jobs><job>
<validationReport profileName="PDF/UA-2 validation profile" isCompliant="{str(compliant).lower()}">
<details passedRules="10" failedRules="{1-c}" passedChecks="20" failedChecks="{1-c}">
{checks}</details></validationReport></job></jobs>
<batchSummary totalJobs="1" failedToParse="0" encrypted="0" outOfMemory="0" veraExceptions="0">
<validationReports compliant="{c}" nonCompliant="{1-c}" failedJobs="0">1</validationReports>
</batchSummary></report>"""


def parse(text):
    with tempfile.TemporaryDirectory() as directory:
        p = Path(directory) / "report.xml"
        p.write_text(text)
        return runner.parse_verapdf(p)


def case(v, negative=False):
    return {"status": runner.validation_status(v, 0 if v["is_compliant"] else 1, negative),
            "source_sha256": "fixture", "styled": False, "style_sha256": None,
            "negative_control": negative, "validation": v, "external_inputs": {}}


def summary(v):
    return {"schema": 2, "commit": "dummy", "dirty": False,
            "runner_sha256": "same", "fixtures_revision": "same",
            "tool_versions": {"lualatex": "same", "verapdf": "same"},
            "cases": {"probe": case(v), "article-control": case(parse(xml(True))),
                      "article-untagged": case(parse(xml()), True)}}


class TestTools(unittest.TestCase):
    def test_parse(self):
        v = parse(xml())
        self.assertEqual(v["failed_rules"], 1)
        self.assertEqual(v["failed_checks"], 1)
        self.assertEqual(v["rules"][0]["id"], "ISO 14289-2:2024:8.2:3")
        self.assertEqual(v["rules"][0]["object"], "PDStructTreeRoot")
        self.assertTrue(parse(xml(True))["is_compliant"])

    def test_invalid_reports(self):
        for broken in (xml().replace("PDF/UA-2", "PDF/A-2"),
                       xml().replace('failedToParse="0"', 'failedToParse="1"'),
                       xml().replace('failedChecks="1"', 'failedChecks="2"'),
                       xml().replace('failedRules="1"', 'failedRules="0"'),
                       xml().replace('isCompliant="false"', 'isCompliant="true"'),
                       xml().replace('totalJobs="1"', 'totalJobs="2"'),
                       xml().replace('failedJobs="0"', 'failedJobs="1"'),
                       xml().replace('testNumber="3"', ''),
                       xml().replace('passedChecks="20"', '')):
            with self.subTest(broken=broken), self.assertRaises(ValueError):
                parse(broken)

    def test_status(self):
        fail, ok = parse(xml()), parse(xml(True))
        self.assertEqual(runner.validation_status(fail, 1, True), "expected_nonconformant")
        self.assertEqual(runner.validation_status(ok, 0, True), "unexpected_compliance")
        self.assertEqual(runner.validation_status(ok, 1), "validator_error")
        self.assertEqual(runner.validation_status(fail, 6), "validator_error")

    def test_comparison(self):
        a, b = summary(parse(xml())), summary(parse(xml(True)))
        diff = compare.compare(a, b)
        self.assertEqual(len(diff["cases"]["probe"]["resolved_failures"]), 1)
        self.assertEqual(compare.exit_status(diff), 1)
        self.assertEqual(len(compare.compare(b, a)["cases"]["probe"]["introduced_failures"]), 1)
        self.assertEqual(compare.exit_status(compare.compare(a, a)), 0)

    def test_contexts(self):
        a = summary(parse(xml()))
        b = summary(parse(xml().replace("8 0 obj", "42 0 obj")))
        self.assertEqual(compare.exit_status(compare.compare(a, b)), 0)
        c = summary(parse(xml().replace("StructTreeRoot[0]", "StructTreeRoot[1]")))
        diff = compare.compare(a, c)
        self.assertEqual(len(diff["cases"]["probe"]["changed_existing_failures"]), 1)
        self.assertEqual(compare.exit_status(diff), 1)
        self.assertEqual(compare.normalized_contexts({"contexts": ["a", "a"]}), ["a", "a"])

    def test_incomparable(self):
        a = summary(parse(xml()))
        for key, value in (("dirty", True), ("runner_sha256", "other"),
                           ("tool_versions", {"lualatex": "different"})):
            b = copy.deepcopy(a)
            b[key] = value
            self.assertEqual(compare.exit_status(compare.compare(a, b)), 2)
        b = copy.deepcopy(a)
        b["cases"]["probe"]["status"] = "compile_error"
        self.assertEqual(compare.exit_status(compare.compare(a, b)), 2)
        b = copy.deepcopy(a)
        del b["cases"]["article-control"]
        self.assertEqual(compare.exit_status(compare.compare(a, b)), 2)

    def test_style_pair(self):
        a = summary(parse(xml(True)))
        a["cases"]["ximera-theorem"] = case(parse(xml(True)))
        a["cases"]["ximera-theorem-styled"] = case(parse(xml()))
        a["cases"]["ximera-theorem-styled"].update(styled=True, style_sha256="style")
        diff = compare.compare(a, a, style_pair=True)
        self.assertEqual(compare.exit_status(diff), 1)
        self.assertEqual(len(diff["cases"]["theorem-default-to-styled"]["introduced_failures"]), 1)

    def test_recorder(self):
        with tempfile.TemporaryDirectory() as directory:
            d = Path(directory)
            p = d / "probe.fls"
            p.write_text(f"PWD {d}\nINPUT ./ximera.cls\nINPUT /wrong/ximera.cls\n")
            self.assertFalse(runner.loaded_class(runner.recorded_inputs(p, d), d, "ximera.cls"))
            p.write_text(f"PWD {d}\nINPUT ./ximera.cls\n")
            self.assertTrue(runner.loaded_class(runner.recorded_inputs(p, d), d, "ximera.cls"))


if __name__ == "__main__":
    unittest.main(verbosity=2)
