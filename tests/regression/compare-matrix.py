#!/usr/bin/env python3
"""Compare saved matrix outputs without rebuilding or modifying either run.

Use the same toolchain to render both sets. Differences are evidence for review,
not necessarily regressions. No timestamps, IDs, scripts or text are silently
removed. PDF binary metadata is deliberately not compared.
"""
import argparse
import csv
import difflib
import hashlib
import shutil
import subprocess
import sys
import tempfile
from html.parser import HTMLParser
from pathlib import Path

class Markup(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=False)
        self.events = []

    def handle_starttag(self, tag, attrs):
        self.events.append(("start", tag, sorted(attrs, key=lambda a: a[0])))

    def handle_startendtag(self, tag, attrs):
        self.events.append(("empty", tag, sorted(attrs, key=lambda a: a[0])))

    def handle_endtag(self, tag):
        self.events.append(("end", tag))

    def handle_data(self, data):
        self.events.append(("text", data))

    def handle_entityref(self, name):
        self.events.append(("entity", name))

    def handle_charref(self, name):
        self.events.append(("charref", name))

    def handle_comment(self, data):
        self.events.append(("comment", data))

    def handle_decl(self, decl):
        self.events.append(("declaration", decl))

    def handle_pi(self, data):
        self.events.append(("pi", data))

    def unknown_decl(self, data):
        self.events.append(("unknown-declaration", data))

def markup(path):
    parser = Markup()
    parser.feed(path.read_text(encoding="utf-8"))
    parser.close()
    return [repr(event) for event in parser.events]

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def render(path, dest, dpi):
    dest.mkdir()
    subprocess.run(
        ["mutool", "draw", "-r", str(dpi), "-F", "png", "-o",
         str(dest / "page-%06d.png"), str(path)],
        check=True, stdout=subprocess.DEVNULL, stderr=subprocess.PIPE
    )
    pages = sorted(dest.glob("page-*.png"))
    if not pages:
        raise ValueError(f"No rendered pages: {path}")
    return [digest(p) for p in pages]

def pdf_text(path):
    return subprocess.check_output(
        ["mutool", "draw", "-F", "txt", "-o", "-", str(path)],
        stderr=subprocess.PIPE, text=True, encoding="utf-8"
    ).splitlines()

def manifest(root):
    with (root / "manifest.tsv").open(newline="") as f:
        rows = list(csv.DictReader(f, delimiter="\t"))
    result = {row["case"]: row for row in rows}
    if not rows or len(rows) != len(result):
        raise ValueError(f"Empty or duplicate-case manifest: {root}")
    return result

def report_diff(a, b, title):
    if a == b:
        return False
    print(f"  DIFFERENCE: {title}")
    for i, line in enumerate(difflib.unified_diff(a, b, fromfile="baseline", tofile="candidate", n=2)):
        if i >= 24:
            print("  ... additional differences omitted")
            break
        print("  " + line[:600])
    return True

def expected_feature_sidecar_change(old, new):
    """Recognize only the two reviewed compiler-only conditional substitutions.

    Compare bytes, including line endings, and require the rest of each file
    to be unchanged. Both affected definitions contain @ and are removed
    by the existing luaxake-transform-html.lua MathJax filter.
    """
    replacements = (
        (br"\newcommand {\ConfigureQuestionEnv }[2]{",
         br"\ifnumberedProblems ", br"\ifxmShowOnlineProblemNumbers "),
        (br"\newcommand {\maketitle }[0]{",
         br"\ifnotoc \else \tableofcontents ",
         br"\ifxmShowBookTOC \tableofcontents "),
    )
    lines = old.splitlines(keepends=True)
    names = []
    for prefix, before, after in replacements:
        matches = [i for i, line in enumerate(lines)
                   if line.startswith(prefix) and line.count(before) == 1
                   and b"@" in line]
        if len(matches) > 1:
            return ()
        if matches:
            i = matches[0]
            lines[i] = lines[i].replace(before, after, 1)
            names.append(prefix.split(b"{")[1].split(b"}", 1)[0].strip().decode("ascii"))
    if names and b"".join(lines) == new:
        return tuple(names)
    return ()


def expected_structural_sidecar_change(old, new):
    """Allow only the reviewed extractions of two compiler-only definitions.

    The precise serialized substitutions were checked using TeX's existing
    xmjax export hook. All other bytes must match, including line endings.
    """
    question = br"\newcommand {\ConfigureQuestionEnv }[2]{"
    book = br"\newcommand {\maketitle }[0]{"
    question_enter = (
        br"\stepcounter {problem@Depth}\ifcsname c@depth\Roman {problem@Depth}Count\endcsname \else "
        br"\expandafter \newcounter {depth\Roman {problem@Depth}Count} "
        br"\expandafter \setcounter {depth\Roman {problem@Depth}Count}{0} \fi "
        br"\expandafter \stepcounter {depth\Roman {problem@Depth}Count} "
    )
    question_leave = (
        br"\stepcounter {problem@Depth} \ifcsname c@depth\Roman {problem@Depth}Count\endcsname "
        br"\expandafter \ifnum \expandafter \value {depth\Roman {problem@Depth}Count}>0 "
        br"\expandafter \setcounter {depth\Roman {problem@Depth}Count}{0} \fi \fi "
        br"\addtocounter {problem@Depth}{-2}\par "
    )
    book_old = (
        book + br" \pagestyle {empty} \begin {center} ~\\ \vskip .25\textheight \hrulefill \\ "
        br"\vskip 1em \bfseries {\Huge \@title } \\ \hrulefill \\ \vskip 3em {\Large \@author } "
        br"\vskip 2em {\large \@date } \end {center} \clearpage \ifxmShowBookTOC "
        br"\tableofcontents \clearpage \clearpage \fi \pagestyle {main} \let \maketitle \othermaketitle }"
    )
    lines = old.splitlines(keepends=True)
    names = []
    for i, line in enumerate(lines):
        if line.startswith(question) and line.count(question_enter) == 1 and line.count(question_leave) == 1:
            if r"\ConfigureQuestionEnv" in names:
                return ()
            lines[i] = line.replace(question_enter, br"\xm@enterProblemDepth \xm@ensureProblemDepthCounter \xm@stepProblemNumber ", 1)
            lines[i] = lines[i].replace(question_leave, br"\xm@leaveProblemDepth \par ", 1)
            names.append(r"\ConfigureQuestionEnv")
        elif line.rstrip(b"\r\n") == book_old:
            if r"\maketitle" in names:
                return ()
            lines[i] = line.replace(book_old, book + br"\xm@processBookTitle }", 1)
            names.append(r"\maketitle")
    if names and b"".join(lines) == new:
        return tuple(names)
    return ()


def compare_case(left, right, name, row, dpi, allow_feature_migration=False, allow_structural_migration=False,
                 diagnose_changed_inputs=False, report=report_diff):
    doc = row["fixture"]
    a, b = left / name, right / name
    changed = False
    # Fixture equality is required: do not compare different authored inputs.
    sources_a = {p.name: digest(p) for p in a.glob("*.tex")}
    sources_b = {p.name: digest(p) for p in b.glob("*.tex")}
    if sources_a != sources_b:
        print("  Fixture inputs differ; comparison not valid as an equivalence test.")
        if not diagnose_changed_inputs:
            return True
        changed = True
        print("  Diagnostic only: comparing outputs despite differing fixture inputs.")
        for key in sorted(sources_a.keys() | sources_b.keys()):
            if sources_a.get(key) != sources_b.get(key):
                if key in sources_a and key in sources_b:
                    report((a / key).read_text(encoding="utf-8").splitlines(),
                           (b / key).read_text(encoding="utf-8").splitlines(),
                           "Fixture input: " + key)
                else:
                    print("  Fixture added or removed:", key)
    with tempfile.TemporaryDirectory(prefix="ximera-compare-") as tmp:
        tmp = Path(tmp)
        pa, pb = a / f"{doc}.pdf", b / f"{doc}.pdf"
        ra, rb = render(pa, tmp / "a", dpi), render(pb, tmp / "b", dpi)
        if ra != rb:
            changed = True
            print(f"  PDF raster differs (pages {len(ra)} -> {len(rb)})")
            print("  Changed common pages:", [i+1 for i,(x,y) in enumerate(zip(ra,rb)) if x!=y])
        changed |= report(pdf_text(pa), pdf_text(pb), "PDF extracted text")
    ha, hb = a / "html", b / "html"
    changed |= report(markup(ha / f"{doc}.html"), markup(hb / f"{doc}.html"), "HTML token stream")
    # Keep scripts and generated styling sidecars, and rendered image assets.
    # Byte differences in SVG or CSS may be harmless but must be inspected.
    suffixes = {".xmjax", ".xmcss", ".css", ".svg", ".png", ".jpg", ".jpeg", ".js", ".ids"}
    def assets(folder):
        return {str(p.relative_to(folder)): digest(p) for p in folder.rglob("*")
                if p.is_file() and p.suffix.lower() in suffixes}
    aa, ab = assets(ha), assets(hb)
    different = sorted(k for k in aa.keys() | ab.keys() if aa.get(k) != ab.get(k))
    if allow_feature_migration or allow_structural_migration:
        unexpected = []
        for k in different:
            expected = ()
            if k == f"{doc}.xmjax" and k in aa and k in ab:
                old, new = (ha / k).read_bytes(), (hb / k).read_bytes()
                if allow_feature_migration:
                    expected = expected_feature_sidecar_change(old, new)
                elif allow_structural_migration:
                    expected = expected_structural_sidecar_change(old, new)
            if expected:
                phase = "feature" if allow_feature_migration else "structural"
                print(f"  EXPECTED {phase} migration in {k}: {', '.join(expected)}")
            else:
                unexpected.append(k)
        different = unexpected
    if different:
        changed = True
        print("  Changed HTML sidecars/assets:", ", ".join(different))
        if diagnose_changed_inputs:
            for key in different:
                if key in aa and key in ab and Path(key).suffix.lower() in {".xmjax", ".xmcss", ".css", ".svg", ".js", ".ids"}:
                    report((ha / key).read_text(encoding="utf-8", errors="backslashreplace").splitlines(),
                           (hb / key).read_text(encoding="utf-8", errors="backslashreplace").splitlines(),
                           "HTML sidecar/asset: " + key)
    return changed

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("baseline", type=Path)
    parser.add_argument("candidate", type=Path)
    parser.add_argument("--dpi", type=int, default=144)
    parser.add_argument("--cases", nargs="+", help="Compare just these named cases")
    migration = parser.add_mutually_exclusive_group()
    migration.add_argument("--allow-feature-migration", action="store_true",
                           help="Allow only the two reviewed compiler-only feature xmjax substitutions")
    migration.add_argument("--allow-structural-migration", action="store_true",
                           help="Allow only the two reviewed compiler-only structural xmjax extractions")
    args = parser.parse_args()
    if not shutil.which("mutool"):
        parser.error("mutool is required")
    if args.dpi < 1:
        parser.error("--dpi must be positive")
    left, right = args.baseline.resolve(), args.candidate.resolve()
    ma, mb = manifest(left), manifest(right)
    names = args.cases or sorted(ma.keys() | mb.keys())
    failures = 0
    for name in names:
        print(name)
        if name not in ma or name not in mb:
            print("  Missing case from one manifest.")
            failures += 1
            continue
        if ma[name] != mb[name] or ma[name]["pdf"] != "PASS" or ma[name]["html"] != "PASS":
            print("  Nonmatching or unsuccessful manifest entry.")
            failures += 1
            continue
        try:
            changed = compare_case(left, right, name, ma[name], args.dpi, args.allow_feature_migration, args.allow_structural_migration)
        except (OSError, ValueError, subprocess.CalledProcessError) as exc:
            print("  ERROR:", exc)
            if isinstance(exc, subprocess.CalledProcessError) and exc.stderr:
                print(exc.stderr.decode(errors="replace") if isinstance(exc.stderr, bytes) else exc.stderr)
            changed = True
        if changed:
            failures += 1
        else:
            print("  MATCH")
    print(f"{len(names)-failures}/{len(names)} cases match; {failures} require review")
    return bool(failures)

if __name__ == "__main__":
    sys.exit(main())
