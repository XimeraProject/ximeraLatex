#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-structural-roles.XXXXXXXX)"
echo "Structural fixture outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for doc in structural-book structural-problems; do
  mkdir "$out/$doc"
  (
    cd "$out/$doc"
    cp "$root/tests/regression/structural-fixtures/"*.tex .
    for pass in 1 2; do
      if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error "$doc.tex" > "pdf-$pass.txt" 2>&1; then
        tail -n 80 "pdf-$pass.txt"; exit 1
      fi
    done
    grep -q "STRUCTURAL-.*-COMPLETE" pdf-2.txt
    if [ "$doc" = structural-book ]; then
      python3 - <<'PY'
from pathlib import Path
s = Path("structural-book.toc").read_text()
# Each title is still represented in the ToC even if its formatter omitted it.
if s.count("Structural child") != 6:
    raise SystemExit("Expected six child ToC entries:\n" + s)
print("PASS: six child ToC entries retained")
PY
    fi
    mkdir html
    cp ./*.tex html/
    for aux in ./*.oc ./*.ids; do
      if [ -f "$aux" ]; then cp "$aux" html/; fi
    done
    (
      cd html
      if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1; then
        tail -n 80 html.txt; exit 1
      fi
    )
    python3 - "$doc" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import sys
class Structure(HTMLParser):
    def __init__(self):
        super().__init__()
        self.cards = []
        self.parts = []
        self.problems = []
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        classes = set(attrs.get("class", "").split())
        if tag == "a" and {"activity", "card"}.issubset(classes):
            self.cards.append((classes - {"activity", "card"}, attrs.get("href"), attrs.get("data-options")))
        if tag == "h1" and {"card", "part"}.issubset(classes):
            self.parts.append(attrs.get("id"))
        if tag == "div" and "problem-environment" in classes:
            self.problems.append((attrs.get("id"), attrs.get("numbered", "").strip()))
doc = sys.argv[1]
p = Structure()
p.feed(Path("html", doc + ".html").read_text(encoding="utf-8"))
if doc == "structural-book":
    roles = [set(), {"chapter"}, {"section"}, {"practice"}, {"section"}, set()]
    expected = [(r, "structural-child", "") for r in roles]
    if p.cards != expected or p.parts != ["part1"]:
        raise SystemExit(f"Unexpected cards or parts: {p.cards!r} {p.parts!r}")
else:
    numbers = ["1", "1.1", "1.2", "2", "2.1", "3"]
    expected = [(f"problem{i}", n) for i, n in enumerate(numbers, 1)]
    if p.problems != expected:
        raise SystemExit(f"Unexpected problem numbering or IDs: {p.problems!r}")
print("PASS: " + doc + " PDF assertions and HTML structure")
PY
  )
done
# Additional xourse inclusion boundary checks with nonempty author-defined keys.
mkdir "$out/inclusion-boundaries"
(
  cd "$out/inclusion-boundaries"
  cat > inclusion.tex <<'TEX'
\documentclass[notoc,nonewpage,instructornotes=hide]{xourse}
\title{Inclusion boundary fixture}
\author{Before cover}
\date{}
\newcounter{fixtureCover}
\newcounter{fixtureBetween}
\newcounter{fixturePractice}
\newcounter{fixturePaths}
\newcounter{fixtureBody}
\newcounter{fixtureOuter}
\newcommand{\checkcount}[2]{%
  \ifnum\value{#1}=#2\relax\else\errmessage{Wrong count #1}\fi}
\makeatletter
\define@key{activity}{probe}{\def\fixtureKey{#1}}
\define@key{practice}{probe}{\def\fixtureKey{#1}}
\newcommand{\assertauthor}[1]{%
  \def\fixtureExpected{#1}%
  \ifx\@author\fixtureExpected\else\errmessage{Wrong author}\fi}
\newcommand{\assertabstract}[1]{%
  \def\fixtureExpected{#1}%
  \ifx\theabstract\fixtureExpected\else\errmessage{Wrong abstract}\fi}
\newcommand{\assertkey}[1]{%
  \def\fixtureExpected{#1}%
  \ifx\fixtureKey\fixtureExpected\else\errmessage{Wrong inclusion key}\fi}
\newcommand{\assertrestored}{%
  \ifx\input\otherinput\else\errmessage{Input not restored}\fi
  \ifx\xm@renderRoleTitle\xm@ordinaryRoleTitle\else\errmessage{Role escaped}\fi
  \assertauthor{Live author}\assertabstract{Collection abstract}}
\makeatother
\pdfOnly{%
  \let\fixtureSavedCover\xmBookTitleFormat
  \renewcommand{\xmBookTitleFormat}[3]{%
    \stepcounter{fixtureCover}\fixtureSavedCover{#1}{#2}{#3}}
  \renewcommand{\xmBetweenActivities}{\stepcounter{fixtureBetween}\par}
  \renewcommand{\xmPracticePathFormat}[1]{\stepcounter{fixturePaths}}
  \renewcommand{\xmPracticeTitleFormat}[4]{\stepcounter{fixturePractice}#4}
}
\begin{document}
\begin{abstract}Collection abstract\end{abstract}
\maketitle
\pdfOnly{%
  \checkcount{fixtureCover}{1}
  \ifxmShowXourseTOC\errmessage{notoc failed}\fi
  \ifxmBreakAfterActivity\errmessage{nonewpage failed}\fi
  \ifxmShowInstructorNotes\errmessage{forwarding failed}\fi
}
\author{Live author}
\activity[probe=first]{first.tex}
\pdfOnly{\assertrestored}
\practice[probe=second]{second.tex}
\pdfOnly{\assertrestored}
\input{outer.tex}
\activity[probe=third]{third.tex}
\pdfOnly{%
  \assertrestored
  \checkcount{fixtureBetween}{2}
  \checkcount{fixturePractice}{1}
  \checkcount{fixturePaths}{1}
  \checkcount{fixtureBody}{3}
  \checkcount{fixtureOuter}{1}
}
\typeout{XOURSE-INCLUSION-COMPLETE}
\end{document}
TEX
  cat > first.tex <<'TEX'
\documentclass{ximera}
% A braced preamble input must be suppressed during inclusion.
\input{deliberately-missing-preamble.tex}
\title{First}
\begin{document}
\assertauthor{Live author}
\assertabstract{}
\assertkey{first}
\begin{abstract}Child abstract\end{abstract}
\maketitle
\input{body.tex}
\end{document}
TEX
  cat > second.tex <<'TEX'
\documentclass{ximera}
\title{Second}
\author{Private author}
\begin{document}
\assertauthor{Private author}
\assertabstract{}
\assertkey{second}
\maketitle
\input{body.tex}
\end{document}
TEX
  cat > third.tex <<'TEX'
\documentclass{ximera}
\title{Third}
\begin{document}
\assertauthor{Live author}
\assertabstract{}
\assertkey{third}
\maketitle
\input{body.tex}
\end{document}
TEX
  printf '%s\n' '\stepcounter{fixtureBody}\typeout{XOURSE-CHILD-BODY}ChildBodyMarker.' > body.tex
  printf '%s\n' '\stepcounter{fixtureOuter}\typeout{XOURSE-OUTER-INPUT}OuterInputMarker.' > outer.tex
  for pass in 1 2; do
    if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error inclusion.tex > "pdf-$pass.txt" 2>&1; then
      tail -n 80 "pdf-$pass.txt"; exit 1
    fi
  done
  grep -q '^XOURSE-INCLUSION-COMPLETE$' pdf-2.txt
  test "$(grep -c '^XOURSE-CHILD-BODY$' pdf-2.txt)" = 3
  test "$(grep -c '^XOURSE-OUTER-INPUT$' pdf-2.txt)" = 1
  echo "PASS: xourse nonempty keys, preamble/body input boundaries, live author and abstract restoration, local practice renderer and activity spacing"
  mkdir html
  cp ./*.tex html/
  for aux in ./*.oc ./*.ids; do
    if [ -f "$aux" ]; then cp "$aux" html/; fi
  done
  (
    cd html
    if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s inclusion.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1; then
      tail -n 80 html.txt; exit 1
    fi
    grep -q '^XOURSE-INCLUSION-COMPLETE$' inclusion.log
    if grep -q '^XOURSE-CHILD-BODY$' inclusion.log; then
      echo "Unexpected online child input"; exit 1
    fi
    grep -q '^XOURSE-OUTER-INPUT$' inclusion.log
    python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
class Cards(HTMLParser):
    def __init__(self):
        super().__init__()
        self.cards = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        classes = set(a.get("class", "").split())
        if tag == "a" and {"activity", "card"} <= classes:
            self.cards.append((classes - {"activity", "card"}, a.get("href"), a.get("data-options")))
p = Cards()
p.feed(Path("inclusion.html").read_text(encoding="utf-8"))
expected = [(set(), "first.tex", "probe=first"),
            ({"practice"}, "second.tex", "probe=second"),
            (set(), "third.tex", "probe=third")]
assert p.cards == expected, p.cards
print("PASS: xourse HTML cards preserve nonempty options and exclude child inputs")
PY
  )
)
echo "Structural-role fixtures passed: $out"
