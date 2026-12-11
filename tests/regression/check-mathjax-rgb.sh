#!/usr/bin/env bash
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-mathjax-rgb.XXXXXXXX)"
python3 - "$root/luaxake/luaxake-transform-html.lua" "$out/probe.lua" <<'PY'
from pathlib import Path
import sys
s=Path(sys.argv[1]).read_text()
start=s.index("local function filter_newcommands(text)")
end=s.index("\n    local filtered_cmds",start)
probe=s[start:end]+r'''
local input = [=[
\definecolor{accent-blue}{RGB}{24,53,75}
\definecolor{red}{rgb}{1,0,0}
\definecolor{invalid color}{RGB}{1,2,3}
\definecolor{blue}{RGB}{1,2,3} extra
\newcommand {\test}[1]{#1}
\DeclareMathOperator{\foo}{foo}
\newenvironment{test}{}{}
\input{other}
]=]
local expected = [=[\definecolor{accent-blue}{RGB}{24,53,75}
\newcommand {\test}[1]{#1}
\DeclareMathOperator{\foo}{foo}
\newenvironment{test}{}{}]=]
assert(filter_newcommands(input)==expected,filter_newcommands(input))
print("PASS: supported RGB and existing MathJax definitions; unrelated commands excluded")
'''
Path(sys.argv[2]).write_text(probe)
PY
texlua "$out/probe.lua"
echo "MathJax filter outputs: $out"
