#!/usr/bin/env bash
# Focused tests for review-stage author inheritance, backend detection and xourse cards.
set -euo pipefail
root="$(cd "$(dirname "$0")/../.." && pwd)"
out="$(mktemp -d "${TMPDIR:-/tmp}/ximera-housekeeping.XXXXXXXX")"
echo "Housekeeping test outputs: $out"
export TEXINPUTS="$root:$root/src/localization//:${TEXINPUTS:-}"
for file in ximera.cls xourse.cls ximera.4ht xourse.4ht ximera.cfg; do
  test "$(realpath "$(kpsewhich "$file")")" = "$root/$file"
done
cd "$out"
cat > book.tex <<'TEX'
\documentclass[notoc,nonewpage,instructornotes=hide]{xourse}
\title{Collection fixture}
\author{Alice \and Alex}
\renewcommand{\xmAuthorTextStyle}{\typeout{HOUSEKEEPING-BOOK-AUTHOR-STYLE}\sffamily}
\renewcommand{\xmPracticeTitleFormat}[4]{\typeout{PRACTICE-RENDER-#1}#4}
\makeatletter
\newcommand{\assertauthor}[1]{%
  \def\fixtureExpectedAuthor{#1}%
  \ifx\@author\fixtureExpectedAuthor\else
    \PackageError{housekeeping-fixture}{Expected author #1, got \@author}{}%
  \fi}
\makeatother
\begin{document}
\assertauthor{Alice \and Alex}
\maketitle
\assertauthor{Alice \and Alex}
\chapterstyle
\activity{inherited.tex}
\sectionstyle
\activity{override.tex}
\assertauthor{Alice \and Alex}
\practice{practice.tex}
\assertauthor{Alice \and Alex}
\activity{inherited.tex}
\assertauthor{Alice \and Alex}
\ifxmShowXourseTOC\PackageError{housekeeping-fixture}{notoc failed}{}\fi
\ifxmBreakAfterActivity\PackageError{housekeeping-fixture}{nonewpage failed}{}\fi
\ifxmShowInstructorNotes\PackageError{housekeeping-fixture}{Xourse failed to forward instructor hide option}{}\fi
\typeout{HOUSEKEEPING-BOOK-COMPLETE}
\end{document}
TEX
for child in inherited override practice; do
  case "$child" in
    inherited) author="" ; expected='Alice \and Alex' ;;
    override) author='\author{Bob}' ; expected=Bob ;;
    practice) author='\author{Carol}' ; expected=Carol ;;
  esac
  cat > "$child.tex" <<TEX
\\documentclass{ximera}
\\title{Fixture $child}
$author
\\begin{document}
\\begin{abstract}Fixture.\\end{abstract}
\\maketitle
\\assertauthor{$expected}
\\typeout{BODY-$child}
Body-$child.
\\end{document}
TEX
done
cat > diagnostic.tex <<'TEX'
\documentclass{ximera}
\title{Diagnostic fixture}
\begin{document}
\begin{abstract}Fixture.\end{abstract}
\maketitle
\newcounter{diagnosticCount}
\newcommand{\assertcount}[1]{\ifnum\value{diagnosticCount}=#1\relax\else
  \PackageError{housekeeping-fixture}{Unexpected diagnostic count}{}\fi}
\ifonline
  \typeout{HOUSEKEEPING-BACKEND-HTML}
  \ifdefined\HCode\else\PackageError{housekeeping-fixture}{HTML backend without HCode}{}\fi
  \htmlOnly{\stepcounter{diagnosticCount}}
  \assertcount{1}
  \pdfOnly{\PackageError{housekeeping-fixture}{PDF command in HTML}{}}
\else
  \typeout{HOUSEKEEPING-BACKEND-PDF}
  \ifdefined\HCode\PackageError{housekeeping-fixture}{HCode in PDF backend}{}\fi
  \htmlOnly{\stepcounter{diagnosticCount}}
  \assertcount{0}
  {\xmShowHtmlOnlyInPdftrue
    \ifonline\PackageError{housekeeping-fixture}{Diagnostic changed backend}{}\fi
    \htmlOnly{\stepcounter{diagnosticCount}LocalDiagnosticMarker}
    \begin{onlyHtml}LocalDiagnosticEnvironmentMarker\end{onlyHtml}}
  \assertcount{1}
  \htmlOnly{\stepcounter{diagnosticCount}HiddenAfterGroupMarker}
  \assertcount{1}
  \xmShowHtmlOnlyInPdftrue
  \htmlOnly{\stepcounter{diagnosticCount}GlobalDiagnosticMarker}
  \assertcount{2}
  \xmShowHtmlOnlyInPdffalse
  \begin{onlyHtml}
    \stepcounter{diagnosticCount}HiddenOnlyHtmlMarker
  \end{onlyHtml}
  \begin{onlineOnly}
    \stepcounter{diagnosticCount}HiddenOnlineOnlyMarker
  \end{onlineOnly}
  \assertcount{4}
  {\xmShowHtmlOnlyInPdftrue
    \begin{onlineOnly}
      \stepcounter{diagnosticCount}VisibleOnlineOnlyMarker
    \end{onlineOnly}
    \begin{onlyHtml}
      \stepcounter{diagnosticCount}VisibleOnlyHtmlMarker
    \end{onlyHtml}
  }
  \assertcount{6}
  \ifxmShowHtmlOnlyInPdf
    \PackageError{housekeeping-fixture}{Diagnostic setting leaked from group}{}
  \fi
\fi
\typeout{HOUSEKEEPING-DIAGNOSTIC-COMPLETE}
\end{document}
TEX
cat > rendering.tex <<'TEX'
\documentclass{ximera}
\title{Rendering fixture}
\author{Alice \and Bob \and Carol}
% Check that Ximera did not replace the standard command globally.
\def\fixturePlainAnd{and }
\ifx\and\fixturePlainAnd
  \PackageError{housekeeping-fixture}{Global author separator replacement}{}
\fi
% Also verify that local author rendering preserves a caller's definition.
\def\and{OutsideAuthorSeparator}
\let\fixtureOutsideAnd\and
\newcommand{\assertAndScope}{%
  \ifx\and\fixtureOutsideAnd\else
    \PackageError{housekeeping-fixture}{Author separator leaked outside rendering}{}
  \fi}
\renewcommand{\xmAuthorTextStyle}{\typeout{HOUSEKEEPING-ACTIVITY-AUTHOR-STYLE}\ttfamily}
\outcome{HousekeepingOutcomeMarker}
\renewcommand{\outcomeHeader}{HousekeepingOutcomeHeading}
\newcommand{\fixtureLink}{\link[NamedStoredLink]{https://example.org/stored}}
\begin{document}
\begin{abstract}Fixture.\end{abstract}
\maketitle
\assertAndScope
\displayOutcomes
\link{https://example.org/plain}
\link*{https://example.org/plainstar}
\fixtureLink
\link*[NamedStarLink]{https://example.org/star}
\typeout{HOUSEKEEPING-RENDERING-COMPLETE}
\end{document}
TEX
# Native image body capture must keep the PDF width argument and must be
# replaced by the streaming HTML renderer, not run the printstyle hook online.
cat > image-review.tex <<'TEX'
\documentclass{ximera}
\title{Image review fixture}
\let\fixtureImageFormat\xmImageFormat
\renewcommand{\xmImageFormat}[2]{%
  \typeout{FIXTURE-IMAGE-WIDTH:#1}%
  \fixtureImageFormat{#1}{#2}%
}
\begin{document}
\begin{image}
DefaultImageMarker $x^2$
\alt{LegacyDefaultImageLabel}
\end{image}
\begin{image}[2in]
CustomImageMarker
\alt{LegacyCustomImageLabel}
\end{image}
\xmalt{SupportedAltTextMarker}
\ifonline\else
  % These are valid author options even though PDF ignores their values.
  $\answer[onlinenoinput,onlineshowanswerbutton]{7}$
  $\answer[onlinenoinput=false,onlineshowanswerbutton=true]{8}$
\fi
\typeout{HOUSEKEEPING-IMAGE-COMPLETE}
\end{document}
TEX
cat > legacy-prompt.tex <<'TEX'
\documentclass[handout,xake]{ximera}
\title{Retired xake option fixture}
\begin{document}
\begin{abstract}Fixture.\end{abstract}
\maketitle
\ifonline\else
  \ifxmShowPrompts\PackageError{housekeeping-fixture}{Obsolete xake changed handout prompt visibility}{}\fi
  \ifxmStylePrompts\else\PackageError{housekeeping-fixture}{Obsolete xake changed prompt style}{}\fi
\fi
\begin{prompt}
\typeout{HOUSEKEEPING-LEGACY-PROMPT-VISIBLE}
LegacyPromptMarker
\end{prompt}
\typeout{HOUSEKEEPING-LEGACY-PROMPT-COMPLETE}
\end{document}
TEX
for doc in book diagnostic rendering legacy-prompt image-review; do
  if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error "$doc.tex" > "$doc.pdf.txt" 2>&1; then
    tail -n 60 "$doc.pdf.txt"
    exit 1
  fi
done
grep -q HOUSEKEEPING-BOOK-COMPLETE book.pdf.txt
grep -q HOUSEKEEPING-DIAGNOSTIC-COMPLETE diagnostic.pdf.txt
python3 - <<'PY'
import shutil, subprocess
if shutil.which("pdftotext"):
    cmd = ["pdftotext", "diagnostic.pdf", "-"]
elif shutil.which("mutool"):
    cmd = ["mutool", "draw", "-F", "txt", "-o", "-", "diagnostic.pdf"]
else:
    raise SystemExit("PDF text extractor not available")
s = "".join(subprocess.check_output(cmd, text=True).split())
for marker in ("VisibleOnlineOnlyMarker", "VisibleOnlyHtmlMarker", "LocalDiagnosticEnvironmentMarker"):
    if marker not in s:
        raise SystemExit(f"Missing diagnostic PDF marker: {marker}")
for marker in ("HiddenOnlyHtmlMarker", "HiddenOnlineOnlyMarker", "HiddenAfterGroupMarker"):
    if marker in s:
        raise SystemExit(f"Unexpected diagnostic PDF marker: {marker}")
print("PASS: HTML-only environment visibility, local scope and hidden side effects")
PY
grep -q HOUSEKEEPING-BACKEND-PDF diagnostic.pdf.txt
grep -q HOUSEKEEPING-RENDERING-COMPLETE rendering.pdf.txt
grep -q HOUSEKEEPING-IMAGE-COMPLETE image-review.pdf.txt
test "$(grep -c '^FIXTURE-IMAGE-WIDTH:3in$' image-review.pdf.txt)" = 1
test "$(grep -c '^FIXTURE-IMAGE-WIDTH:2in$' image-review.pdf.txt)" = 1
python3 - <<'PY'
import shutil, subprocess
cmd = ["pdftotext", "image-review.pdf", "-"] if shutil.which("pdftotext") else ["mutool", "draw", "-F", "txt", "-o", "-", "image-review.pdf"]
s = "".join(subprocess.check_output(cmd, text=True).split())
for marker in ("DefaultImageMarker", "CustomImageMarker", "SupportedAltTextMarker"):
    assert marker in s, (marker, s)
for marker in ("LegacyDefaultImageLabel", "LegacyCustomImageLabel"):
    assert marker not in s, (marker, s)
print("PASS: native PDF image body capture, default and explicit widths, accepted online-only answer keys")
PY
test "$(grep -c '^HOUSEKEEPING-BOOK-AUTHOR-STYLE$' book.pdf.txt)" = 1
test "$(grep -c '^HOUSEKEEPING-ACTIVITY-AUTHOR-STYLE$' rendering.pdf.txt)" = 1
python3 - <<'PY'
import shutil, subprocess
for doc, expected in (("book", "AliceandAlex"), ("rendering", "AliceandBobandCarol")):
    cmd = ["pdftotext", doc+".pdf", "-"] if shutil.which("pdftotext") else ["mutool", "draw", "-F", "txt", "-o", "-", doc+".pdf"]
    actual = "".join(subprocess.check_output(cmd, text=True).split())
    assert expected in actual, (doc, actual)
    assert "OutsideAuthorSeparator" not in actual, doc
print("PASS: scoped PDF author separators and author-style hooks")
PY
grep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q 'Obsolete xake option ignored' legacy-prompt.log
if grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log; then
  echo "Obsolete xake option exposed a handout prompt"; exit 1
fi
test "$(grep -c '^PRACTICE-RENDER-section' book.pdf.txt)" = 1
test "$(grep -c '^PRACTICE-RENDER-' book.pdf.txt)" = 1
test "$(grep -c '^BODY-inherited' book.pdf.txt)" = 2
grep -q '^BODY-override' book.pdf.txt
grep -q '^BODY-practice' book.pdf.txt
# Legacy title processors should anchor their ToC entries at the title,
# not after a multi-page abstract, and should not leak local formatting or
# defer paragraph-heading behavior until the containing activity ends.
cat > title-review.tex <<'TEX'
\documentclass{ximera}
\makeatletter
\newcount\fixtureAfterHeadingCalls
\let\fixtureOriginalAfterHeading\@afterheading
\def\@afterheading{\global\advance\fixtureAfterHeadingCalls\@ne\fixtureOriginalAfterHeading}
\newcommand{\assertAbstractScope}{%
  \edef\fixtureActualFamily{\f@family}%
  \ifx\fixtureActualFamily\fixtureExpectedFamily\else
    \errmessage{Abstract formatting escaped the title processor}%
  \fi
}
\makeatother
\renewcommand{\xmActivityPretitleFormat}[1]{}
\renewcommand{\xmChapterPretitleFormat}[1]{}
\renewcommand{\xmSectionPretitleFormat}[1]{}
\renewcommand{\xmActivityTitleFormat}[3]{%
  \par\noindent#1#2#3\par
  % A title styling hook must not make the ToC repeat the visibility decision.
  \xmShowActivityNumberstrue
}
\renewcommand{\xmActivityToCFormat}[2]{%
  \if\relax\detokenize{#1}\relax UNNUMBERED-\else NUMBERED-#1-\fi#2}
\renewcommand{\xmChapterTitleFormat}[2]{\par\noindent#1\quad#2\par}
\renewcommand{\xmSectionTitleFormat}[2]{\par\noindent#1\quad#2\par}
\renewcommand{\xmTitleAbstractFormat}[1]{\newpage\sffamily\noindent#1}
\begin{document}
\makeatletter
\rmfamily
\edef\fixtureExpectedFamily{\f@family}
% The native heading-depth defaults remain independent of activity prefixes.
\ifnum\value{secnumdepth}=2\else\errmessage{Unexpected section numbering depth}\fi
\ifnum\value{tocdepth}=2\else\errmessage{Unexpected ToC depth}\fi
\let\fixtureOriginalTitle\maketitle
\let\fixtureOriginalProcessor\xm@titleProcessor
{\def\maketitle{Author override}
 \chapterstyle
 \ifx\maketitle\xm@dispatchTitle\else\errmessage{Title dispatcher was not restored}\fi
}
\ifx\maketitle\fixtureOriginalTitle\else\errmessage{Title selection escaped its group}\fi
\ifx\xm@titleProcessor\fixtureOriginalProcessor\else\errmessage{Title processor selection escaped its group}\fi
{\title{ActivityTitleMarker}
 \begin{abstract}ActivityAbstractMarker.\end{abstract}
 \xmShowActivityNumbersfalse
 \maketitle
 \assertAbstractScope
 Activity body.}
\ifnum\fixtureAfterHeadingCalls=0\else\errmessage{Deferred heading state escaped activity}\fi
\clearpage
{\chapterstyle
 \title{ChapterTitleMarker}
 \begin{abstract}ChapterAbstractMarker.\end{abstract}
 \maketitle
 \assertAbstractScope
 Chapter body.}
\clearpage
{\sectionstyle
 \title{SectionTitleMarker}
 \begin{abstract}SectionAbstractMarker.\end{abstract}
 \maketitle
 \assertAbstractScope
 Section body.}
\makeatother
\end{document}
TEX
if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error title-review.tex > title-review.pdf.txt 2>&1; then
  tail -n 80 title-review.pdf.txt; exit 1
fi
python3 - <<'PY'
from pathlib import Path
import re, shutil, subprocess
aux = Path("title-review.aux").read_text()
markers = ("ActivityTitleMarker", "ChapterTitleMarker", "SectionTitleMarker")
expected_pages = (1, 3, 5)
anchors = []
for marker, page in zip(markers, expected_pages):
    entries = [line for line in aux.splitlines() if r"\contentsline" in line and marker in line]
    assert len(entries) == 1, (marker, entries)
    m = re.search(r"\}\{(\d+)\}\{([^{}]+)\}", entries[0])
    assert m and int(m.group(1)) == page, (marker, page, entries)
    anchors.append(m.group(2))
    if marker == markers[0]:
        assert "UNNUMBERED-" in entries[0] and "NUMBERED-" not in entries[0].replace("UNNUMBERED-", ""), entries
if shutil.which("pdfinfo"):
    dests = subprocess.check_output(["pdfinfo", "-dests", "title-review.pdf"], text=True)
    for anchor, page in zip(anchors, expected_pages):
        lines = [line for line in dests.splitlines() if '"'+anchor+'"' in line]
        assert len(lines) == 1 and int(lines[0].split()[0]) == page, (anchor, page, lines)
print("PASS: title ToC pages and anchor pages, consistent activity numbering decision, abstract scope and no deferred heading state")
PY

# Missing and explicitly blank abstracts must not render or inherit content.
for variant in missing empty nonempty; do
  {
    cat <<'TEX'
\documentclass{ximera}
\title{Optional abstract fixture}
\renewcommand{\xmTitleAbstractFormat}[1]{\typeout{FIXTURE-ABSTRACT-FORMAT}#1}
\renewcommand{\xmAfterTitleAbstract}{\typeout{FIXTURE-ABSTRACT-AFTER}\par}
\begin{document}
TEX
    case "$variant" in
      missing) ;;
      empty) printf '%s\n' '\begin{abstract}' '' '   ' '' '\end{abstract}' ;;
      nonempty) printf '%s\n' '\begin{abstract}OptionalAbstractMarker.\end{abstract}' ;;
    esac
    cat <<'TEX'
\maketitle
OptionalBodyMarker.
\end{document}
TEX
  } > "abstract-$variant.tex"
  if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error "abstract-$variant.tex" > "abstract-$variant.pdf.txt" 2>&1; then
    tail -n 80 "abstract-$variant.pdf.txt"; exit 1
  fi
  if [ "$variant" = nonempty ]; then
    test "$(grep -c '^FIXTURE-ABSTRACT-FORMAT$' "abstract-$variant.pdf.txt")" = 1
    test "$(grep -c '^FIXTURE-ABSTRACT-AFTER$' "abstract-$variant.pdf.txt")" = 1
  else
    if grep -q '^FIXTURE-ABSTRACT-' "abstract-$variant.pdf.txt"; then
      echo "Abstract styling ran for $variant abstract"; exit 1
    fi
  fi
done
cat > abstract-book.tex <<'TEX'
\documentclass[notoc,nonewpage]{xourse}
\title{Abstract isolation fixture}
\makeatletter
\newcommand{\assertEmptyAbstract}{%
  \ifx\theabstract\@empty\else\errmessage{Unexpected inherited abstract}\fi
}
\newcommand{\assertCollectionAbstract}{%
  \def\fixtureExpectedAbstract{CollectionAbstractMarker}%
  \ifx\theabstract\fixtureExpectedAbstract\else\errmessage{Collection abstract not restored}\fi
}
\makeatother
\renewcommand{\xmTitleAbstractFormat}[1]{\typeout{BOOK-ABSTRACT-FORMAT}#1}
\renewcommand{\xmAfterTitleAbstract}{\typeout{BOOK-ABSTRACT-AFTER}\par}
\begin{document}
\begin{abstract}CollectionAbstractMarker\end{abstract}
\maketitle
\activity{abstract-child-filled.tex}
\assertCollectionAbstract
\activity{abstract-child-missing.tex}
\assertCollectionAbstract
\chapterstyle
\activity{abstract-child-missing.tex}
\assertCollectionAbstract
\sectionstyle
\practice{abstract-child-empty.tex}
\assertCollectionAbstract
\activity{abstract-child-filled.tex}
\assertCollectionAbstract
\end{document}
TEX
cat > abstract-child-filled.tex <<'TEX'
\documentclass{ximera}
\title{Filled child}
\begin{document}
\assertEmptyAbstract
\begin{abstract}ChildAbstractMarker\end{abstract}
\maketitle
Child body.
\end{document}
TEX
cat > abstract-child-missing.tex <<'TEX'
\documentclass{ximera}
\title{Missing child}
\begin{document}
\assertEmptyAbstract
\maketitle
Child body.
\end{document}
TEX
cat > abstract-child-empty.tex <<'TEX'
\documentclass{ximera}
\title{Empty child}
\begin{document}
\assertEmptyAbstract
\begin{abstract}

\end{abstract}
\maketitle
Child body.
\end{document}
TEX
if ! pdflatex -interaction=nonstopmode -halt-on-error -file-line-error abstract-book.tex > abstract-book.pdf.txt 2>&1; then
  tail -n 80 abstract-book.pdf.txt; exit 1
fi
test "$(grep -c '^BOOK-ABSTRACT-FORMAT$' abstract-book.pdf.txt)" = 2
test "$(grep -c '^BOOK-ABSTRACT-AFTER$' abstract-book.pdf.txt)" = 2
python3 - <<'PY'
import shutil, subprocess
for doc, count in (("abstract-missing",0),("abstract-empty",0),("abstract-nonempty",1),("abstract-book",2)):
    cmd = ["pdftotext", doc+".pdf", "-"] if shutil.which("pdftotext") else ["mutool","draw","-F","txt","-o","-",doc+".pdf"]
    text = "".join(subprocess.check_output(cmd,text=True).split())
    marker = "ChildAbstractMarker" if doc=="abstract-book" else "OptionalAbstractMarker"
    assert text.count(marker)==count,(doc,text)
    if doc=="abstract-book":
        assert "CollectionAbstractMarker" not in text,text
print("PASS: optional PDF abstracts, skipped styling hooks and isolated included abstracts")
PY

mkdir html
cp *.tex html/
for aux in *.oc *.ids; do
  if [ -f "$aux" ]; then cp "$aux" html/; fi
done
cd html
for doc in book diagnostic rendering legacy-prompt image-review abstract-missing abstract-empty abstract-nonempty; do
  if ! make4ht -l -c ximera -f html5+dvisvgm_hashes -s "$doc.tex" 'svg,htex4ht,mathjax,-css,info,tikz+' '' '' '--interaction=nonstopmode -file-line-error' > "$doc.html.txt" 2>&1; then
    tail -n 60 "$doc.html.txt"
    exit 1
  fi
done
# make4ht may suppress TeX typeout messages on stdout; inspect the actual TeX log.
grep -q HOUSEKEEPING-BOOK-COMPLETE book.log
grep -q HOUSEKEEPING-DIAGNOSTIC-COMPLETE diagnostic.log
grep -q HOUSEKEEPING-BACKEND-HTML diagnostic.log
grep -q HOUSEKEEPING-RENDERING-COMPLETE rendering.log
grep -q HOUSEKEEPING-IMAGE-COMPLETE image-review.log
if grep -q '^FIXTURE-IMAGE-WIDTH:' image-review.log; then
  echo "PDF image style hook ran online"; exit 1
fi
python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
class Images(HTMLParser):
    def __init__(self):
        super().__init__()
        self.images = []
        self.ids = []
        self.data = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if "image-environment" in a.get("class", "").split():
            self.images.append(a)
        if "id" in a:
            self.ids.append(a["id"])
    def handle_data(self, data):
        self.data.append(data)
p = Images()
p.feed(Path("image-review.html").read_text(encoding="utf-8"))
assert len(p.images) == 2, p.images
# Keep legacy support until the separate compatibility audit is complete.
labels = [a.get("aria-labelledby") for a in p.images]
assert all(x and p.ids.count(x) == 1 for x in labels) and len(set(labels)) == 2, labels
data = "".join("".join(p.data).split())
for marker in ("DefaultImageMarker", "CustomImageMarker", "SupportedAltTextMarker", "LegacyDefaultImageLabel", "LegacyCustomImageLabel"):
    assert marker in data, (marker, data)
print("PASS: HTML image override, body content and preserved legacy labels")
PY
if grep -Eq '^HOUSEKEEPING-(BOOK|ACTIVITY)-AUTHOR-STYLE$' book.log rendering.log; then
  echo "PDF author styling ran during HTML metadata emission"; exit 1
fi
grep -q HOUSEKEEPING-LEGACY-PROMPT-COMPLETE legacy-prompt.log
grep -q '^HOUSEKEEPING-LEGACY-PROMPT-VISIBLE' legacy-prompt.log
if grep -Eq '^BODY-(inherited|override|practice)' book.log; then
  echo "Unexpected child body inclusion during HTML compilation"
  exit 1
fi
python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
class Cards(HTMLParser):
    def __init__(self):
        super().__init__()
        self.cards = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "a" and {"activity", "card"} <= set(a.get("class", "").split()):
            self.cards.append(a)
p = Cards()
p.feed(Path("book.html").read_text(encoding="utf-8"))
expected = ["inherited.tex", "override.tex", "practice.tex", "inherited.tex"]
if [a.get("href") for a in p.cards] != expected:
    raise SystemExit(f"Unexpected cards: {p.cards!r}")
for card, role in zip(p.cards, ["chapter", "section", "practice", "section"]):
    if role not in card.get("class", "").split():
        raise SystemExit(f"Missing {role} card role: {card!r}")
print("PASS: ordered HTML activity/practice cards and roles without child body inclusion")
class AuthorMeta(HTMLParser):
    def __init__(self):
        super().__init__()
        self.authors = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "meta" and a.get("name") == "author":
            self.authors.append(" ".join(a.get("content", "").split()))
for doc, expected in (("book", "Alice and Alex"), ("rendering", "Alice and Bob and Carol"), ("diagnostic", "")):
    meta = AuthorMeta()
    meta.feed(Path(doc+".html").read_text(encoding="utf-8"))
    assert meta.authors == [expected], (doc, meta.authors)
print("PASS: plain HTML author metadata, including multiple authors and empty default")
class Rendering(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = {}
        self.outcome_classes = []
        self.data = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "a" and a.get("href", "").startswith("https://example.org/"):
            self.links[a["href"]] = a.get("target")
        if tag == "div":
            self.outcome_classes.extend(c for c in a.get("class", "").split() if c in {"outcomeHead", "outcomeContent"})
    def handle_data(self, data):
        self.data.append(data)
r = Rendering()
r.feed(Path("rendering.html").read_text(encoding="utf-8"))
expected_links = {
    "https://example.org/plain": "_blank",
    "https://example.org/plainstar": None,
    "https://example.org/stored": "_blank",
    "https://example.org/star": None,
}
if r.links != expected_links:
    raise SystemExit(f"Unexpected HTML links: {r.links!r}")
if r.outcome_classes != ["outcomeHead", "outcomeContent"]:
    raise SystemExit(f"Unexpected outcome containers: {r.outcome_classes!r}")
data = "".join("".join(r.data).split())
for marker in ("HousekeepingOutcomeMarker", "HousekeepingOutcomeHeading", "NamedStoredLink", "NamedStarLink"):
    if marker not in data:
        raise SystemExit(f"Missing HTML rendering marker: {marker}")
print("PASS: link signatures, targets, and outcome rendering")
PY
python3 - <<'PY'
from html.parser import HTMLParser
from pathlib import Path
class Abstracts(HTMLParser):
    def __init__(self):
        super().__init__()
        self.containers=0
        self.data=[]
    def handle_starttag(self,tag,attrs):
        if "abstract" in dict(attrs).get("class","").split():
            self.containers+=1
    def handle_data(self,data):
        self.data.append(data)
for variant in ("missing","empty","nonempty"):
    p=Abstracts()
    p.feed(Path("abstract-"+variant+".html").read_text())
    expected=int(variant=="nonempty")
    assert p.containers==expected,(variant,p.containers)
    assert "".join(p.data).count("OptionalAbstractMarker")==expected,variant
    assert "OptionalBodyMarker" in "".join(p.data),variant
print("PASS: HTML contains an abstract container only for nonblank content")
PY
echo "Housekeeping fixture passed: $out"
