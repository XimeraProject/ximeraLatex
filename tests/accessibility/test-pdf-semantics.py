#!/usr/bin/env python3
"""Unit tests for the narrow Poppler structure checks."""
import importlib.util
from pathlib import Path
import sys
import unittest

sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location(
    "semantics", Path(__file__).with_name("check-pdf-semantics.py"))
sem = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sem)

EXPECTED = [("H1", "First Section"), ("H2", "First Subsection"),
            ("H1", "Second Section")]
GOOD = '''Document <ID.002>
  Sect <ID.007>
    H1 <ID.008> "��" (block)
      Span <ID.009> (inline)
        "1 "
      "First Section"
    Sect <ID.012>
      H2 <ID.013> "��" (block)
        Span <ID.014> (inline)
          "1.1 "
        "First Subsection"
  Sect <ID.017>
    H1 <ID.018> "��" (block)
      "2 "
      "Second Section"
'''
FLAT = '''Document <ID.002>
  Part <ID.007>
    P <ID.008> (block):
      "1 "
      "First Section"
  Part <ID.012>
    P <ID.013> (block):
      "1.1 "
      "First Subsection"
  Part <ID.017>
    P <ID.018> (block):
      "2 "
      "Second Section"
'''


class TestSemantics(unittest.TestCase):
    def test_native_headings(self):
        self.assertEqual(sem.heading_checks(sem.parse_tree(GOOD), EXPECTED)["status"], "pass")

    def test_flat_headings(self):
        nodes = sem.parse_tree(FLAT)
        self.assertEqual(sem.heading_checks(nodes, EXPECTED)["status"], "fail")
        self.assertEqual(sem.heading_checks(nodes, EXPECTED, True)["status"], "expected_defect")

    def test_negative_control_changes(self):
        self.assertEqual(sem.heading_checks(sem.parse_tree(GOOD), EXPECTED, True)["status"], "control_changed")

    def test_wrong_nesting(self):
        flat_h2 = GOOD.replace('    Sect <ID.012>\n      H2', '  Sect <ID.012>\n    H2')
        self.assertEqual(sem.heading_checks(sem.parse_tree(flat_h2), EXPECTED)["status"], "fail")

    def test_wrong_text_and_order(self):
        for altered in (GOOD.replace("First Section", "Other"),
                        GOOD.replace("H2", "H1"),
                        GOOD.replace("Second Section", "First Section")):
            self.assertEqual(sem.heading_checks(sem.parse_tree(altered), EXPECTED)["status"], "fail")

    def test_missing_root(self):
        with self.assertRaises(ValueError):
            sem.parse_tree("Syntax warning: no structure")

    def test_metadata(self):
        xml = '''<x:xmpmeta xmlns:x="adobe:ns:meta/">
        <rdf:RDF xmlns:rdf="http://www.w3.org/1999/02/22-rdf-syntax-ns#">
        <rdf:Description xmlns:dc="http://purl.org/dc/elements/1.1/">
        <dc:title><rdf:Alt><rdf:li xml:lang="x-default">Diagnostic Title</rdf:li>
        </rdf:Alt></dc:title></rdf:Description></rdf:RDF></x:xmpmeta>'''
        self.assertEqual(sem.metadata_title(xml), ["Diagnostic Title"])
        self.assertEqual(sem.metadata_title("<x/>"), [])

    def test_collection_role_hierarchy(self):
        tree = GOOD.replace('    Sect <ID.012>\n      H2', '    Sect <ID.012>\n      H2')
        tree = tree.replace('  Sect <ID.017>', '      Sect <ID.018>\n        H3 <ID.019>\n          "Inner Topic"\n  Sect <ID.017>')
        expected = EXPECTED[:2] + [("H3", "Inner Topic"), EXPECTED[2]]
        self.assertEqual(sem.collection_role_checks(sem.parse_tree(tree), expected)["status"], "pass")
        flat = tree.replace('      Sect <ID.018>\n        H3', '    Sect <ID.018>\n      H3')
        self.assertEqual(sem.collection_role_checks(sem.parse_tree(flat), expected)["status"], "fail")

    def test_contents_entries(self):
        tree = '''Document <ID.1>
  TOC <ID.2>
    TOCI <ID.3>
      "First Contents Topic"
    TOCI <ID.4>
      "Second Contents Topic"
'''
        labels = ["First Contents Topic", "Second Contents Topic"]
        self.assertEqual(sem.contents_checks(sem.parse_tree(tree), labels)["status"], "pass")
        self.assertEqual(sem.contents_checks(sem.parse_tree(tree), list(reversed(labels)))["status"], "fail")
        self.assertEqual(sem.contents_checks(sem.parse_tree(tree.replace("TOCI", "P")), labels)["status"], "fail")

    def test_link_note_markers(self):
        tree = """Document <ID.1>
  P <ID.2>
    Link <ID.3>
      "ExternalResourceMarker"
    Link <ID.4>
      "InternalTargetMarker"
  FENote <ID.5>
    P <ID.6>
      "See ExternalResourceMarker at"
      Link <ID.7>
        "https://example.org/"
  FENote <ID.8>
    P <ID.9>
      "OrdinaryNoteMarker"
"""
        self.assertEqual(sem.link_note_checks(sem.parse_tree(tree))["status"], "pass")
        for altered in (tree.replace("Link <ID.3>", "Span <ID.3>"),
                        tree.replace("FENote <ID.8>", "P <ID.8>"),
                        tree.replace("OrdinaryNoteMarker", "WrongNote")):
            self.assertEqual(sem.link_note_checks(sem.parse_tree(altered))["status"], "fail")

    def test_exit_status(self):
        for status, code in (("pass", 0), ("expected_defect", 0), ("fail", 1),
                             ("unavailable", 2), ("control_changed", 2),
                             ("unsupported", 2)):
            self.assertEqual(sem.exit_status({"cases": {"x": {"status": status}}}), code)


if __name__ == "__main__":
    unittest.main(verbosity=2)
