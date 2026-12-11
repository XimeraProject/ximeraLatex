#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-answers.XXXXXXXX)"
echo "Answer collection fixture outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
fixtures="$root/tests/regression/answer-fixtures"
compile() {
  if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error "$1.tex" > "$1-$2.txt" 2>&1; then
    tail -n 100 "$1-$2.txt"; exit 1
  fi
}
mkdir "$out/enabled" "$out/disabled" "$out/html-enabled" "$out/html-disabled"

# The package must install its own hooks at every supported load point.
# In particular the ordinary title dispatcher must not retain a stale copy.
for load in document shared-preamble printstyle; do
  mkdir "$out/load-$load"
  (
    cd "$out/load-$load"
    case "$load" in
      document) declaration='\usepackage{ximera-answers}' ;;
      shared-preamble) printf '%s\n' '\RequirePackage{ximera-answers}' > xmPreamble.tex; declaration='' ;;
      printstyle) printf '%s\n' '\RequirePackage{ximera-answers}' > xmPrintstyle.sty; declaration='' ;;
    esac
    cat > child.tex <<'EOF'
\documentclass{ximera}
\title{Child title}
\begin{document}
\begin{abstract}Child abstract.\end{abstract}
\maketitle
\begin{problem}
Answer: $\answer{101}$.
\begin{hint}Auxiliary $\answer{991}$.
  \begin{feedback}Nested auxiliary $\answer{992}$.\end{feedback}
\end{hint}
\begin{solution}Auxiliary $\answer{993}$.\end{solution}
\begin{freeResponse}Auxiliary $\answer{994}$.\end{freeResponse}
\begin{instructorNotes}Auxiliary $\answer{995}$.\end{instructorNotes}
\begin{instructorIntro}Auxiliary $\answer{996}$.\end{instructorIntro}
\suppress Auxiliary $\answer{997}$.\endsuppress
After exclusions: $\answer{102}$.
\end{problem}
\end{document}
EOF
    {
      printf '%s\n' '\documentclass[notoc,nonewpage]{xourse}' "$declaration"
      cat <<'EOF'
\title{Load order fixture}
\xmCollectAnswerstrue
\xmShowHintstrue
\xmShowSolutionstrue
\xmShowFeedbacktrue
\xmShowFreeResponsestrue
\xmShowInstructorNotestrue
\begin{document}
\maketitle
\activity{child.tex}
\chapterstyle
\activity{child.tex}
\sectionstyle
\practice{child.tex}
\xmPrintAnswerAppendix
\end{document}
EOF
    } > load-order.tex
    compile load-order 1
    python3 - <<'PY'
from pathlib import Path
actual=["".join(s.split()) for s in Path("load-order.xmanswers").read_text().splitlines() if s.strip()]
expected=[rf"\xmAnswerRecord{{{loc}}}{{{n}}}{{{i}}}{{{v}}}" for loc,n in [("1",1),("2",2),("2.1",3)] for i,v in [(1,101),(2,102)]]
assert actual==expected,(actual,expected)
PY
    echo "PASS: $load package load, ordinary/chapter/practice title locations and nested scope exclusions"
  )
done
# Accepted answer keys must still compile without the optional package.
mkdir "$out/absent"
(
  cd "$out/absent"
  cat > absent.tex <<'EOF'
\documentclass{ximera}
\title{No collector}
\makeatletter
\ifdefined\xm@setAnswerLocation\errmessage{Collector location callback leaked into class}\fi
\ifdefined\xm@beginAnswerProblem\errmessage{Collector problem callback leaked into class}\fi
\ifdefined\xm@excludeAnswerScope\errmessage{Collector exclusion callback leaked into class}\fi
\makeatother
\begin{document}
\begin{abstract}No optional collector loaded.\end{abstract}
\maketitle
\begin{problem}Answer: $\answer[collect=false,appendix={5}]{5}$.\end{problem}
\end{document}
EOF
  compile absent 1
  test ! -e absent.xmanswers
  echo "PASS: ordinary answer syntax without collector callbacks or output"
)

# Real course preambles and printstyles may leave @ with catcode 12.
mkdir "$out/preamble-catcode"
(
  cd "$out/preamble-catcode"
  cat > xmPreamble.tex <<'EOF'
\makeatletter
\author{Shared preamble author}
\makeatother
EOF
  cat > catcode.tex <<'EOF'
\documentclass{xourse}
\makeatletter
\def\expectedAuthor{Shared preamble author}
\ifx\@author\expectedAuthor\else
  \errmessage{Shared preamble author was not captured}
\fi
\makeatother
\begin{document}
Preamble catcode test.
\end{document}
EOF
  compile catcode preamble
  cat > xmPrintstyle.sty <<'EOF'
\makeatletter
\author{Shared printstyle author}
\makeatother
EOF
  sed -i 's/Shared preamble author/Shared printstyle author/' catcode.tex
  compile catcode printstyle
  echo "PASS: shared preamble and printstyle may leave @ nonletter"
)
(
  cd "$out/enabled"
  cp "$fixtures/"*.tex .
  cp "$fixtures/answers-sage.sout.fixture" answers-sage.sagetex.sout
  cp "$fixtures/answers-replay.sout.fixture" answers-replay.sagetex.sout
  for doc in answers answers-book answers-sage answers-replay; do
    compile "$doc" 1
    compile "$doc" 2
  done
  grep -q ANSWER-FIXTURE-COMPLETE answers-2.txt
  grep -q ANSWER-BOOK-FIXTURE-COMPLETE answers-book-2.txt
  grep -q 'ANSWER-SAGE-COUNTER-BEFORE=4' answers-sage-2.txt
  grep -q 'ANSWER-SAGE-COUNTER-AFTER=4' answers-sage-2.txt
  python3 - <<'PY'
from pathlib import Path
import re
def records(doc):
    return ["".join(s.split()) for s in Path(doc+".xmanswers").read_text().splitlines() if s.strip()]
def rec(location, problem, ordinal, value):
    return rf"\xmAnswerRecord{{{location}}}{{{problem}}}{{{ordinal}}}{{{value}}}"
expected = [
    rec(1,1,1,"37"), rec(1,1,2,r"\frac{7}{12}"),
    rec(1,1,4,"(x-2)(x+3)"), rec(1,1,9,"x^2+C"),
    rec(1,1,10,"x^2"), rec(1,1,12,"41"), rec(1,"1.1",1,"55"),
    rec(1,1,13,"63"), rec(1,1,14,"73"), rec(1,1,15,"79"), rec(1,2,1,"91"),
]
for doc, expected in [
    ("answers", expected),
    ("answers-book", [rec(1,1,1,"101"),rec("1.1",2,1,"102"),rec("1.1",3,1,"103")]),
    ("answers-sage", [rec(1,1,1,r"\frac{7}{12}"),rec(1,1,2,"19")]),
    ("answers-replay", [
        rec(1,1,1,"7"),rec(1,1,2,"7"),rec(1,1,3,"11"),
        rec(1,1,4,"13"),rec(1,1,5,"17"),rec(1,1,6,"31"),
        rec(1,1,7,"37"),rec(1,1,8,"23"),rec(1,1,9,"29"),
        rec(1,1,10,r"\ln(x)+\frac{\log_{2}(x)}{3}"),
        rec(1,1,11,r"\text{DNE}"),
        rec(1,1,12,r"\text{\ensuremath{\frac{3}{4}}}"),
        rec(1,1,13,"x^2"),
    ]),
]:
    actual = records(doc)
    if actual != expected:
        raise SystemExit(f"{doc}: expected {expected!r}, got {actual!r}")
    print("PASS:", doc, "exact ordered records")
script = Path("answers-sage.sagetex.sage").read_text()
calls = re.findall(r"_st_\.inline\((\d+),",script)
assert calls == ["0","1","2","3"], calls
print("PASS: Sage inline calls are emitted exactly once, in original order")
replay = Path("answers-replay.sagetex.sage").read_text()
calls = re.findall(r"_st_\.inline\((\d+),\s*latex\(([^)]*)\)\)", replay)
assert calls == list(zip(map(str,range(6)), ["rootIndex"]+["radicand"]*4+["following"])), calls
assert "REPLAY-SAGE-COUNTER=6" in Path("answers-replay-2.txt").read_text()
print("PASS: indexed-root replay preserves Sage call ordering and counter")
PY
)
# A fresh SageTeX generation pass has no cache. In particular, the
# non-display branches of an indexed root must not warn using an absent
# local ordinal, and must still emit every original Sage invocation.
mkdir "$out/replay-uncached"
(
  cd "$out/replay-uncached"
  cp "$fixtures/answers-replay.tex" .
  test ! -e answers-replay.sagetex.sout
  compile answers-replay 1
  python3 - "$out/enabled" <<'PY'
from pathlib import Path
import re,sys
base=Path(sys.argv[1])
name="answers-replay"
def records(p):
    return ["".join(s.split()) for s in p.read_text().splitlines() if s.strip()]
expected=records(base/(name+".xmanswers"))
# The two unavailable Sage answers leave their original ordinal gaps.
expected=[s for s in expected if not s.startswith((r"\xmAnswerRecord{1}{1}{6}",r"\xmAnswerRecord{1}{1}{7}"))]
assert records(Path(name+".xmanswers"))==expected
def calls(p):
    return re.findall(r"_st_\.inline\((\d+),\s*latex\(([^)]*)\)\)",p.read_text())
assert calls(Path(name+".sagetex.sage"))==calls(base/(name+".sagetex.sage"))
log=Path(name+"-1.txt").read_text()
assert "REPLAY-SAGE-COUNTER=6" in log
assert log.count("Package ximera Warning: Missing or paused Sage answer omitted")==2, log
print("PASS: uncached indexed-root replay preserves sequence, ordinals and single candidate warnings")
PY
)
(
  cd "$out/disabled"
  sed 's/\\xmCollectAnswerstrue/\\xmCollectAnswersfalse/' "$fixtures/answers.tex" > answers.tex
  compile answers 1
  test ! -e answers.xmanswers
  echo "PASS: collection disabled creates no answer file"
)
for variant in enabled disabled; do
  (
    cd "$out/html-$variant"
    if [ "$variant" = enabled ]; then
      cp "$fixtures/answers.tex" .
    else
      sed 's/\\xmCollectAnswerstrue/\\xmCollectAnswersfalse/' "$fixtures/answers.tex" > answers.tex
    fi
    if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s answers.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1; then
      tail -n 100 html.txt; exit 1
    fi
    test ! -e answers.xmanswers
  )
done
python3 - "$root/tests/regression/compare-matrix.py" "$out" <<'PY'
import importlib.util,sys
from pathlib import Path
spec=importlib.util.spec_from_file_location("matrix",sys.argv[1])
m=importlib.util.module_from_spec(spec);spec.loader.exec_module(m)
a,b=[Path(sys.argv[2])/("html-"+v) for v in ("enabled","disabled")]
if m.report_diff(m.markup(a/"answers.html"),m.markup(b/"answers.html"),"collection HTML"):
    raise SystemExit("HTML changed with PDF collection switch")
for suffix in (".xmjax",".xmcss",".ids"):
    x,y=[p/("answers"+suffix) for p in (a,b)]
    if x.exists()!=y.exists() or (x.exists() and x.read_bytes()!=y.read_bytes()):
        raise SystemExit("HTML sidecar changed: "+suffix)
print("PASS: enabling PDF collection does not alter direct HTML or tested sidecars")
PY
if [ "${XM_TEST_REAL_SAGE:-0}" = 1 ]; then
  command -v sage >/dev/null
  (
    cd "$out/enabled"
    compile answers-sage-real 1
    sage answers-sage-real.sagetex.sage > sage-real.txt 2>&1 || { tail -n 100 sage-real.txt; exit 1; }
    compile answers-sage-real 2
    grep -q 'ANSWER-SAGE-REAL-COUNTER=3' answers-sage-real-2.txt
    python3 - <<'PY'
from pathlib import Path
import re
sout=Path("answers-sage-real.sagetex.sout").read_text()
# SageTeX 3.5 writes a comment and newline before each cached value.
sout=re.sub(r"%[^\n]*(?:\n|$)", "", sout)
values=[int(re.search(r"\\newlabel\{@sageinline"+str(i)+r"\}\{\{\s*(\d+)\s*\}",sout).group(1)) for i in range(3)]
assert values[1]==values[0]+1 and values[2]==values[0]+2, values
record="".join(Path("answers-sage-real.xmanswers").read_text().split())
assert record==rf"\xmAnswerRecord{{1}}{{1}}{{1}}{{{values[1]}}}",record
script=Path("answers-sage-real.sagetex.sage").read_text()
assert re.findall(r"_st_\.inline\((\d+),",script)==["0","1","2"]
print("PASS: actual instantiated Sage value matches appendix record and sequence")
PY
  )
else
  echo "SKIP: actual Sage execution (set XM_TEST_REAL_SAGE=1 to enable)"
fi
echo "Answer collection fixtures passed: $out"
