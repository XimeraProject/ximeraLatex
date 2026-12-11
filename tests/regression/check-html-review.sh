#!/usr/bin/env bash
# Targeted HTML review regressions; compile locally without publishing.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d -t ximera-html-review.XXXXXXXX)"
echo "HTML review outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:"
export LUAINPUTS="$root/luaxake//:"
unset XM_SETTINGSFILE
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
for file in luaxake-transform-html.lua luaxake-bake.lua; do
  test "$(realpath "$(kpsewhich -progname=luatex -format=lua "$file")")" = "$root/luaxake/$file"
done
cd "$out"
cat > body.tex <<'TEX'
\title{HTML review fixture}
\begin{document}
\begin{abstract}Review fixture abstract.\end{abstract}
\maketitle
\mbox{BeforeReviewMarker}.
{\begin{hallmosEnv}[ignored]\mbox{HallmosFirstMarker}.\end{hallmosEnv}}
\hallmos{\mbox{HallmosSecondMarker}.}
\begin{hallmosEnv}\mbox{HallmosThirdMarker}.\end{hallmosEnv}
\begin{validator}\mbox{ValidatorFirstMarker}. $1=\answer{1}$.\end{validator}
\begin{validator}[\PackageError{fixture}{GroupCodeMustNotExecute}{}]
\mbox{ValidatorSecondMarker}. $2=\answer[validator=fixtureCheck]{2}$.
\end{validator}
First note\footnote{\mbox{FootnoteFirstMarker} with $x^2$ and \href{https://example.com}{\mbox{LinkMarker}}.}.
{\xmUsePopoverFootnotesfalse
Second note\footnote{\mbox{FootnoteSecondMarker}.}.}
Third note\footnote{\mbox{FootnoteThirdMarker}.}.
\mbox{AfterReviewMarker}.
\end{document}
TEX
cat > none.tex <<'TEX'
\documentclass{ximera}
\title{No review features}
\begin{document}
NoReviewFeaturesMarker.
\end{document}
TEX
for mode in inline popover none; do
  mkdir "$mode"
  if [ "$mode" = none ]; then
    cp none.tex "$mode/probe.tex"
  else
    {
      printf '%s\n' '\documentclass{ximera}'
      if [ "$mode" = popover ]; then
        printf '%s\n' '\xmUsePopoverFootnotestrue'
      fi
      cat body.tex
    } > "$mode/probe.tex"
  fi
  (
    cd "$mode"
    pdflatex -interaction=nonstopmode -halt-on-error -file-line-error probe.tex > pdf.txt 2>&1 || { tail -n 80 pdf.txt; exit 1; }
    mkdir direct
    cp probe.tex direct/
    for file in probe.ids probe.oc; do
      if [ -f "$file" ]; then cp "$file" direct/; fi
    done
    (
      cd direct
      make4ht -l -c ximera -f html5+dvisvgm_hashes -s probe.tex 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > html.txt 2>&1 || { tail -n 80 html.txt; exit 1; }
    )
    mkdir baked
    cp probe.tex baked/
    (
      cd baked
      texlua "$root/luaxake/luaxake" bake --compile pdf,html --noclean -j 1 --configfile "$root/ximera.cfg" probe.tex > bake.txt 2>&1 || { tail -n 100 bake.txt; exit 1; }
    )
  )
done
python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
import re
import shutil
import subprocess

class Probe(HTMLParser):
    def __init__(self):
        super().__init__()
        self.data = []
        self.loaders = 0
        self.figures = []
        self.validators = []
        self.answers = 0
        self.buttons = []
        self.notes = []
        self.links = []
        self.scripts = []
        self.current_script = None
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        classes = a.get("class", "").split()
        if tag == "script":
            self.current_script = []
            self.scripts.append(self.current_script)
            self.loaders += a.get("src") == "https://hallmos.com/embed.js"
        if "hallmos-embed" in classes:
            self.figures.append((tag, a))
        if "validator" in classes:
            self.validators.append(a)
        if {"answer", "respondable"}.issubset(classes):
            self.answers += 1
        if tag == "button" and (a.get("aria-label") or "").startswith("Footnote "):
            self.buttons.append(a)
        if re.fullmatch(r"footnote[ivxlcdm]+", a.get("id") or ""):
            self.notes.append((tag, a))
        if tag == "a" and a.get("href") == "https://example.com":
            self.links.append(a)
    def handle_endtag(self, tag):
        if tag == "script":
            self.current_script = None
    def handle_data(self, data):
        self.data.append(data)
        if self.current_script is not None:
            self.current_script.append(data)

def pdf_text(path):
    if shutil.which("pdftotext"):
        cmd = ["pdftotext", "-layout", str(path), "-"]
    elif shutil.which("mutool"):
        cmd = ["mutool", "draw", "-F", "txt", "-o", "-", str(path)]
    else:
        raise SystemExit("PDF text extractor required")
    return subprocess.check_output(cmd, text=True)

markers = ["BeforeReviewMarker", "AfterReviewMarker",
           "HallmosFirstMarker", "HallmosSecondMarker", "HallmosThirdMarker",
           "ValidatorFirstMarker", "ValidatorSecondMarker",
           "FootnoteFirstMarker", "FootnoteSecondMarker", "FootnoteThirdMarker",
           "LinkMarker"]
pdfs = {}
for mode in ("inline", "popover", "none"):
    base = Path(mode)
    pdfs[mode] = pdf_text(base / "probe.pdf")
    for log in (base / "probe.log", base / "direct" / "probe.log"):
        text = log.read_text(errors="replace")
        # Count warnings at the start of the ClassWarning message rather
        # than counting wrapped continuation lines.
        assert text.count("Class ximera Warning: Grouped validator") == (0 if mode == "none" else 2), log
        assert "GroupCodeMustNotExecute" not in text, log
    if mode != "none":
        for marker in markers:
            assert marker in "".join(pdfs[mode].split()), (mode, marker)
    for backend in ("direct", "baked"):
        path = base / backend / "probe.html"
        p = Probe()
        raw = path.read_text(encoding="utf-8")
        p.feed(raw)
        data = "".join("".join(p.data).split())
        scripts = ["".join(x) for x in p.scripts]
        assert not p.validators, (path, p.validators)
        assert "GroupCodeMustNotExecute" not in raw, path
        assert p.loaders == (0 if mode == "none" else 1), (path, p.loaders)
        assert len(p.figures) == (0 if mode == "none" else 3), (path, p.figures)
        assert all(t == "figure" and "data-height" not in a for t, a in p.figures), path
        assert sum("function footnotefun(" in s for s in scripts) == (0 if mode == "none" else 1), path
        assert sum("xmPopoverFootnoteInstalled" in s for s in scripts) == int(mode == "popover"), path
        if mode == "none":
            assert not p.buttons and not p.notes, path
            continue
        # MathJax may retain authored answer commands as TeX rather than
        # materializing answer spans during TeX4ht compilation.
        answer_commands = re.findall(r"\\answer\s*(?:\[[^\]]*\])?\s*\{[12]\}", data)
        assert p.answers == 2 or len(answer_commands) == 2, (path, p.answers, answer_commands)
        if len(answer_commands) == 2:
            assert any("validator=fixtureCheck" in cmd for cmd in answer_commands), (path, answer_commands)
        if shutil.which("node"):
            for script in scripts:
                if "function footnotefun(" in script or "xmPopoverFootnoteInstalled" in script:
                    subprocess.run(["node", "--check"], input=script, text=True, check=True)
        for marker in markers:
            assert marker in data, (path, marker)
        assert len(p.links) == 1, (path, p.links)
        assert [a["aria-label"] for a in p.buttons] == ["Footnote 1", "Footnote 2", "Footnote 3"], path
        ids = ["footnotei", "footnoteii", "footnoteiii"]
        assert [a["id"] for _, a in p.notes] == ids, path
        for i, (button, (tag, note)) in enumerate(zip(p.buttons, p.notes)):
            is_popover = mode == "popover" and i != 1
            assert tag == "span" and button.get("type") == "button", (path, button, note)
            if is_popover:
                assert button.get("popovertarget") == ids[i] and note.get("popover") == "auto", (path, button, note)
                assert "aria-expanded" not in button and "hidden" not in note, (path, button, note)
                assert "xm-footnote-content" in note.get("class", "").split(), note
            else:
                assert button.get("aria-controls") == ids[i] and button.get("aria-expanded") == "false", (path, button)
                assert "popover" not in note and "display:none" in note.get("style", "").replace(" ", ""), note
        print("PASS:", path, "loader, validator fallback, footnote modes and associations")
assert pdfs["inline"] == pdfs["popover"], "Opt-in switch changed extracted PDF text"
print("PASS: PDF fallback content, warnings, and identical PDF text with footnote switch off/on")
PY
echo "HTML review regression outputs: $out"
