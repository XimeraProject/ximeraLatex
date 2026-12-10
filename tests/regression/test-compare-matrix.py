#!/usr/bin/env python3
"""Positive and negative tests for the narrow, opt-in xmjax migration allowance."""
import importlib.util
from pathlib import Path

spec = importlib.util.spec_from_file_location("matrix", Path(__file__).with_name("compare-matrix.py"))
matrix = importlib.util.module_from_spec(spec)
spec.loader.exec_module(matrix)
check = matrix.expected_feature_sidecar_change
problem = br"\newcommand {\ConfigureQuestionEnv }[2]{\stepcounter {problem@Depth} \ifnumberedProblems \noNumberedProblemsfalse \else \noNumberedProblemstrue \fi }" + b"\n"
title = br"\newcommand {\maketitle }[0]{\@title \ifnotoc \else \tableofcontents \clearpage \fi }" + b"\n"
unchanged = br"\newcommand {\courseMath }[1]{#1+1}" + b"\n"
new_problem = problem.replace(br"\ifnumberedProblems ", br"\ifxmShowOnlineProblemNumbers ")
new_title = title.replace(br"\ifnotoc \else \tableofcontents ", br"\ifxmShowBookTOC \tableofcontents ")
assert check(problem + unchanged, new_problem + unchanged) == (r"\ConfigureQuestionEnv",)
assert set(check(title + problem + unchanged, new_title + new_problem + unchanged)) == {r"\ConfigureQuestionEnv", r"\maketitle"}
assert not check(problem + unchanged, new_problem + unchanged.replace(b"+1", b"+2"))
assert not check(problem, new_problem.replace(b"false", b"true"))
assert not check(title, new_title.replace(br"\clearpage ", b""))
assert not check(problem, new_problem + b"\n")
assert not check(problem, b"")
assert not check(problem + problem, new_problem + new_problem)
assert not check(problem.replace(b"@", b""), new_problem.replace(b"@", b""))
assert not check(problem.replace(b"ConfigureQuestionEnv", b"courseMacro"), new_problem.replace(b"ConfigureQuestionEnv", b"courseMacro"))
print("PASS: reviewed substitutions accepted; unrelated or missing bytes rejected")

# Use the exact serialized compiler-only fragments, including spacing.
check_structure = matrix.expected_structural_sidecar_change
old_enter = (
    br"\stepcounter {problem@Depth}\ifcsname c@depth\Roman {problem@Depth}Count\endcsname \else "
    br"\expandafter \newcounter {depth\Roman {problem@Depth}Count} "
    br"\expandafter \setcounter {depth\Roman {problem@Depth}Count}{0} \fi "
    br"\expandafter \stepcounter {depth\Roman {problem@Depth}Count} "
)
old_leave = (
    br"\stepcounter {problem@Depth} \ifcsname c@depth\Roman {problem@Depth}Count\endcsname "
    br"\expandafter \ifnum \expandafter \value {depth\Roman {problem@Depth}Count}>0 "
    br"\expandafter \setcounter {depth\Roman {problem@Depth}Count}{0} \fi \fi "
    br"\addtocounter {problem@Depth}{-2}\par "
)
qprefix = br"\newcommand {\ConfigureQuestionEnv }[2]{"
qmiddle = br"\ifxmShowOnlineProblemNumbers \noNumberedProblemsfalse \else \noNumberedProblemstrue \fi "
old_q = qprefix + old_enter + qmiddle + old_leave + b"}\n"
new_q = qprefix + br"\xm@enterProblemDepth \xm@ensureProblemDepthCounter \xm@stepProblemNumber " + qmiddle + br"\xm@leaveProblemDepth \par " + b"}\n"
old_book = (
    br"\newcommand {\maketitle }[0]{ \pagestyle {empty} \begin {center} ~\\ \vskip .25\textheight \hrulefill \\ "
    br"\vskip 1em \bfseries {\Huge \@title } \\ \hrulefill \\ \vskip 3em {\Large \@author } "
    br"\vskip 2em {\large \@date } \end {center} \clearpage \ifxmShowBookTOC "
    br"\tableofcontents \clearpage \clearpage \fi \pagestyle {main} \let \maketitle \othermaketitle }"
    + b"\n"
)
new_book = br"\newcommand {\maketitle }[0]{\xm@processBookTitle }" + b"\n"
assert check_structure(old_q + unchanged, new_q + unchanged) == (r"\ConfigureQuestionEnv",)
assert set(check_structure(old_book + old_q + unchanged, new_book + new_q + unchanged)) == {r"\maketitle", r"\ConfigureQuestionEnv"}
assert not check_structure(old_q, new_q.replace(b"false", b"true"))
assert not check_structure(old_book + old_q, new_book + new_q + b"\n")
assert not check_structure(old_q + unchanged, new_q + unchanged.replace(b"+1", b"+2"))
assert not check_structure(old_q + old_q, new_q + new_q)
assert not check_structure(old_book.replace(br"\vskip 1em", br"\vskip 2em"), new_book)
print("PASS: reviewed structural extractions accepted; unrelated bytes rejected")
