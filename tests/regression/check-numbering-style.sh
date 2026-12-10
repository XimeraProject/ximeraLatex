#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-numbering-style.XXXXXXXX)"
echo "Numbering and style fixture outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
for f in ximera.cls ximera.4ht xourse.cls xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$f")")" = "$root/$f"
done
cd "$out"
cat > numbering.tex <<'EOF'
\documentclass[onlineProblemNumbers]{ximera}
\title{Shared hierarchical numbering}
\xmShowAnswersfalse
\newcounter{fixtureBefore}
\newcounter{fixtureBegin}
\newcounter{fixtureEnd}
\newcounter{fixtureAfter}
\newcounter{fixtureNumber}
\newcounter{fixtureTitle}
\makeatletter
\newcommand{\checkNumber}[1]{%
  \edef\actual{\xmReadProblemNumber}%
  \edef\actual{\expandafter\detokenize\expandafter{\actual}}%
  \edef\expected{\detokenize{#1}}%
  \ifx\actual\expected\else\errmessage{Expected #1, got \actual}\fi
}
\makeatother
\newcommand{\checkCount}[2]{%
  \ifnum\value{#1}=#2\relax\else\errmessage{Wrong #1 count}\fi
}
\begin{document}
\begin{abstract}One counter system for both backends.\end{abstract}
\maketitle
\begin{problem}[3in]
\pdfOnly{\checkNumber{1}} TopMarker $ \answer{101}$.
\begin{question}
\pdfOnly{\checkNumber{1.1}} LevelTwo $ \answer{102}$.
\begin{exercise}
\pdfOnly{\checkNumber{1.1.1}} LevelThree $ \answer{103}$.
\begin{exploration}
\pdfOnly{\checkNumber{1.1.1.1}} LevelFour $ \answer{104}$.
\begin{problem}
\pdfOnly{\checkNumber{1.1.1.1.1}} LevelFive $ \answer{105}$.
\begin{question}
\pdfOnly{\checkNumber{1.1.1.1.1.1}} LevelSix $ \answer{106}$.
\end{question}
\end{problem}
\end{exploration}
\end{exercise}
\end{question}
\begin{exercise}
\pdfOnly{\checkNumber{1.2}} SiblingMarker $ \answer{107}$.
\end{exercise}
\pdfOnly{\checkNumber{1}} ParentAgain $ \answer{109}$.
\end{problem}
\begin{exploration}
\pdfOnly{\checkNumber{2}} TopSiblingMarker $ \answer{108}$.
\end{exploration}
\pdfOnly{%
  {%
    \renewcommand{\xmBeforeProblemStyle}{\stepcounter{fixtureBefore}}%
    \xmSetProblemNumberFormat{1}{\Roman}%
    \xmSetProblemNumberFormat{2}{\alph}%
    \xmSetProblemNumberFormat{3}{\roman}%
    \renewcommand{\xmProblemNumberStyle}{\stepcounter{fixtureNumber}\textit{\xmReadProblemNumber}}%
    \renewcommand{\xmProblemBodyBegin}{\stepcounter{fixtureBegin}\begingroup\slshape}%
    \renewcommand{\xmProblemBodyEnd}{\endgroup\stepcounter{fixtureEnd}}%
    \renewcommand{\xmAfterProblemStyle}{\stepcounter{fixtureAfter}}%
    \begin{problem}\checkNumber{III} RomanBodyMarker $ \answer{110}$.
      \begin{question}\checkNumber{III.a} MixedNumberMarker $ \answer{111}$.
        \begin{exercise}\checkNumber{III.a.i} ThirdFormatMarker $ \answer{112}$.
          \begin{exploration}\checkNumber{III.a.i.1} DefaultDepthMarker $ \answer{113}$.\end{exploration}
        \end{exercise}
      \end{question}
    \end{problem}%
  }%
  \checkCount{fixtureBefore}{4}\checkCount{fixtureNumber}{4}%
  \checkCount{fixtureBegin}{4}\checkCount{fixtureEnd}{4}\checkCount{fixtureAfter}{4}%
  {%
    \renewcommand{\xmProblemNumberStyle}{}%
    \begin{problem}\checkNumber{4} HiddenNumberMarker $ \answer{114}$.\end{problem}%
  }%
  \begin{problem}\checkNumber{5} RestoredNumberMarker $ \answer{115}$.\end{problem}%
  \setcounter{fixtureBefore}{0}\setcounter{fixtureNumber}{0}%
  \setcounter{fixtureBegin}{0}\setcounter{fixtureEnd}{0}\setcounter{fixtureAfter}{0}%
  {%
    \renewcommand{\xmBeforeTheoremStyle}[1]{\stepcounter{fixtureBefore}}%
    \renewcommand{\xmTheoremNumberStyle}[3]{\stepcounter{fixtureNumber}\Roman{#3}}%
    \renewcommand{\xmTheoremTitleStyle}[2]{\stepcounter{fixtureTitle}\textup{(#2)}}%
    \renewcommand{\xmTheoremBodyBegin}[1]{\stepcounter{fixtureBegin}\begingroup\normalfont}%
    \renewcommand{\xmTheoremBodyEnd}[1]{\endgroup\stepcounter{fixtureEnd}}%
    \renewcommand{\xmAfterTheoremStyle}[1]{\stepcounter{fixtureAfter}}%
    \begin{definition}[TheoremTitleMarker]\label{fixture:def} TitledBodyMarker.
      \begin{explanation}UnnumberedBodyMarker.\end{explanation}
      AfterNestedMarker.
    \end{definition}
    \begin{definition}UntitledBodyMarker.\end{definition}
  }%
  \checkCount{fixtureBefore}{3}\checkCount{fixtureNumber}{2}\checkCount{fixtureTitle}{1}%
  \checkCount{fixtureBegin}{3}\checkCount{fixtureEnd}{3}\checkCount{fixtureAfter}{3}%
  Reference: \ref{fixture:def}.
}
\typeout{NUMBERING-STYLE-COMPLETE}
\end{document}
EOF
compile() {
  for pass in 1 2; do
    if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error "$1.tex" > "$1-pdf-$pass.txt" 2>&1; then
      tail -n 100 "$1-pdf-$pass.txt"; exit 1
    fi
  done
}
compile numbering
grep -q NUMBERING-STYLE-COMPLETE numbering-pdf-2.txt
python3 - <<'PY'
from pathlib import Path
import shutil, subprocess
cmd = ["pdftotext","numbering.pdf","-"] if shutil.which("pdftotext") else ["mutool","draw","-F","txt","-o","-","numbering.pdf"]
s = "".join(subprocess.check_output(cmd,text=True).split())
for marker in ("ProblemIII","DefinitionI","TheoremTitleMarker","UnnumberedBodyMarker","MixedNumberMarker","DefaultDepthMarker","HiddenNumberMarker","RestoredNumberMarker","AfterNestedMarker"):
    assert marker in s, marker
assert "3in" not in s
print("PASS: recursive PDF numbers, Roman styling, native theorem hooks and hidden number styling")
PY
for variant in enabled disabled mixed; do
  mkdir "$variant"
  (
    cd "$variant"
    cp ../numbering.tex .
    for f in ../numbering.oc ../numbering.ids; do
      if [ -f "$f" ]; then cp "$f" .; fi
    done
    if [ "$variant" = disabled ]; then
      sed -i 's/\\documentclass\[onlineProblemNumbers\]{ximera}/\\documentclass{ximera}/' numbering.tex
    fi
    if [ "$variant" = mixed ]; then
      printf '%s\n' '\xmSetProblemNumberFormat{1}{\Roman}' '\xmSetProblemNumberFormat{2}{\alph}' > xmPreamble.tex
    fi
    if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s numbering.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1; then
      tail -n 100 html.txt; exit 1
    fi
    python3 - "$variant" <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import sys
class Probe(HTMLParser):
    def __init__(self):
        super().__init__()
        self.nums=[]; self.ids=[]; self.data=[]
    def handle_starttag(self, tag, attrs):
        a=dict(attrs); classes=set(a.get("class","").split())
        if tag=="div" and "problem-environment" in classes and classes & {"problem","question","exercise","exploration"}:
            self.nums.append(a.get("numbered")); self.ids.append(a.get("id"))
    def handle_data(self,data):
        self.data.append(data)
p=Probe(); p.feed(Path("numbering.html").read_text())
nums=["1","1.1","1.1.1","1.1.1.1","1.1.1.1.1","1.1.1.1.1.1","1.2","2"]
if sys.argv[1]=="mixed":
    nums=["I","I.a","I.a.1","I.a.1.1","I.a.1.1.1","I.a.1.1.1.1","I.b","II"]
expected=[" "+n for n in nums] if sys.argv[1]!="disabled" else [""]*len(nums)
assert p.nums==expected,(p.nums,expected)
assert all(p.ids) and len(set(p.ids))==len(nums),p.ids
assert "3in" not in "".join(p.data)
print("PASS: "+sys.argv[1]+" HTML numbering attributes and independent problem IDs")
PY
  )
done
cat > book.tex <<'EOF'
\documentclass[notoc,nonewpage]{xourse}
\usepackage{etoolbox}
\title{Chapter reset fixture}
\makeatletter
\pretocmd{\xm@processChapterTitle}{%
  \ifcsname c@depthICount\endcsname\setcounter{depthICount}{0}\fi
}{}{\errmessage{Cannot patch chapter reset}}
\makeatother
\begin{document}
\maketitle
\chapterstyle
\activity{chapter-one}
\sectionstyle
\activity{section-one}
\chapterstyle
\activity{chapter-two}
\typeout{CHAPTER-NUMBERING-COMPLETE}
\end{document}
EOF
for entry in chapter-one:201 section-one:202 chapter-two:203; do
  name="${entry%%:*}"
  value="${entry#*:}"
  expected=1
  if [ "$name" = section-one ]; then expected=2; fi
  cat > "$name.tex" <<EOF
\\documentclass{ximera}
\\title{$name}
\\begin{document}
\\begin{abstract}Chapter reset fixture.\\end{abstract}
\\maketitle
\\begin{problem}\\edef\\actual{\\xmReadProblemNumber}\\edef\\expected{$expected}\\ifx\\actual\\expected\\else\\errmessage{Unexpected chapter problem number}\\fi Answer: \$\\answer{$value}\$.\\end{problem}
\\end{document}
EOF
done
compile book
grep -q CHAPTER-NUMBERING-COMPLETE book-pdf-2.txt
echo "PASS: PDF chapter reset and continued numbering across activities"
# Explicitly retain the historical label-box glue without advancing counters
# in the styling hook. The fixed space preceding the hook is not in this box.
cat > spacing.tex <<'EOF'
\documentclass{ximera}
\newcommand{\checkspacing}[2]{%
  \setbox0=\hbox{\sffamily\bfseries\xmProblemNumberStyle}%
  \setbox2=\hbox{\sffamily\bfseries#2#1\space}%
  \ifdim\wd0=\wd2\relax\else
    \errmessage{Historical problem label spacing differs for #1}%
  \fi
  \edef\actualnumber{\xmReadProblemNumber}%
  \edef\expectednumber{#1}%
  \ifx\actualnumber\expectednumber\else
    \errmessage{Problem number changed when measuring style for #1}%
  \fi
}
\begin{document}
\begin{problem}
  \checkspacing{1}{\space\space\space}First problem.
  \begin{question}
    \checkspacing{1.1}{\space\space\space}First question.
  \end{question}
  \begin{question}
    \checkspacing{1.2}{\space\space}Second question.
  \end{question}
\end{problem}
\begin{problem}
  \checkspacing{2}{\space\space}Second problem.
  \begin{question}
    \checkspacing{2.1}{\space\space}Reset question.
  \end{question}
\end{problem}
\typeout{HISTORICAL-PROBLEM-SPACING-PASS}
\end{document}
EOF
compile spacing
grep -q HISTORICAL-PROBLEM-SPACING-PASS spacing.log
echo "PASS: historical PDF number-label spacing at new and existing depths"
echo "Numbering and style fixtures passed: $out"
