# Accessibility defect and limitation register

This is an evidence-based attribution register, not an exemption list.
Keep the underlying assertions and their original failure statuses active.
A known upstream failure remains a failure; matching a known symptom does
not establish attribution for a new document, environment or toolchain.
Reproduce against the corresponding native control before assigning cause.
Do not infer full accessibility from veraPDF or the absence of new failures.

## Attribution categories

- Ximera implementation: behavior isolated to Ximera; identify whether it
  predates a change or is a demonstrated regression.
- Dependency compatibility: behavior isolated to a package/configuration
  choice, reproducible without Ximera where possible.
- Native LaTeX/tagging limitation: equivalent symptom reproduced in a
  matched native control; scope the finding to the tested package stack.
- Test fixture or inspection limitation: missing authored prerequisites,
  unsupported inspection, parser assumption or misleading diagnostic.
- Unresolved: insufficient evidence to assign cause.

Each entry should record a stable identifier, feature, attribution,
affected revisions and toolchain, reproduction, expected versus observed
behavior, evidence, correction or mitigation, and verification status.
Distinguish source-level evidence from actual execution, and structural
evidence from usability. Never silently reclassify failures as passes.

## Current register

| ID | Feature | Attribution | Status |
| --- | --- | --- | --- |
| A01 | Activity title paragraph hooks | Inherited Ximera implementation | Correction committed and targeted tagged regression verified |
| A02 | Ordinary section/subsection heading tags | Inherited dependency compatibility (titlesec) | Correction committed and targeted regression verified |
| A03 | Minimal fixture title metadata | Test fixture | Corrected; verified |
| A04 | Indexed radical MathML | Native LaTeX/tagging limitation in tested traditional AMS configuration | Reproduced in matched controls; both Unicode mitigations verified in native and Ximera radical fixtures |
| A05 | Poppler MathML and ListNumbering warnings | Unresolved inspection/structure issue | Investigate separately |
| A06 | Boxed and decorated given-answer MathML fragmentation | Native LaTeX/tagging limitation reproduced with lua-unicode-math | Confirmed multiple-root anomaly; mitigation and usability pending |
| A07 | xmalt-only description not assigned to PDF Figure | Ximera presentation/semantic gap; inherited source implementation | Confirmed for imported and generated graphics; native graphicx and TikZ alt mitigations verified |
| A08 | Data table without designated headers | Authoring requirement / negative control | Reproduced in native LaTeX; explicit header rows verified |
| A09 | Collection role title hierarchy | Ximera semantic gap; inherited source mechanism | Both baseline and titleps-only diagnostic reproduce missing headings; historical execution and correction pending |

### A01 — Unbalanced title paragraph hooks

Affected: immediate pre-#284 commit c2ee20000f5ce1ca5dea2f12505fbeb54c6cd9c1
and integration-based regression branch. Core and theorem fixtures fail
at end of document with 14/12 and 13/11 automatic begin/end paragraph hooks.
Independent activity formatting overrides replacing unpaired flushleft
with raggedright each removed one excess begin; both together compiled
and passed UA-2, including author and abstract. Six temporary substitutions
plus titleps also passed the three comprehensive fixtures. Keep title
fixtures active; titleps-only candidate still fails them. Chapter/section
role behavior and visual spacing are not yet verified.

### A02 — Missing semantic headings

Native article and article with titleps produce H1/H2/H1 in nested Sect
structures; article with titlesec and both historical/current Ximera
produce paragraph tags instead. All six pass veraPDF. The dependency-only
candidate 7729097436d766d237522f92dd286489b4ad0f2d restores native heading
semantics in the permanent 15-case suite with no other observed status
changes. Existing PDF/HTML functional suites and docstrip checks remain
pending. Authors should not rely on implicit titlesec in accessible styles.

### A03 — Missing metadata in minimal fixture

A deliberately title-free minimal Ximera test initially failed UA-2 rule
ISO 14289-2:2024:8.11.1:1 (dc:title missing). Explicit hypersetup pdftitle
corrected the fixture without a visible title; the permanent minimal case
now passes. Ordinary title/author metadata was verified in native article
and temporarily corrected comprehensive Ximera documents. This finding is
not evidence of a Ximera metadata propagation defect.

### A04 — Indexed radical structure

Observed December 10, 2026 on LuaHBTeX 1.24.0 / TeX Live 2026, veraPDF
1.30.4, qpdf 12.3.2, Poppler 26.01.0; DocumentMetadata tagging=on,
pdfstandard=ua-2, math/setup=mathml-SE. Matched article-mathml and
ximera-mathml fixtures at regression commit
feea5a0be5191f147d2dffb77a2a93effa703e02 use AMS mathematics without
explicit unicode-math or lua-unicode-math. Both compile and pass UA-2.
Both have nine Formula elements; formula 5 is the inline expression
$\sqrt[3]{x}$. Both have ten direct MathML math roots under this Formula,
instead of one root containing mroot with radicand and index. Expanded
tree inspection confirms repeated msqrt structures, separate mn index,
empty math/mstyle elements, and nested math in mtext; no mroot occurs.
The trees differ in some wrappers and marked-content references. All eight
other formulas meet the current structural checks.

Reproduction:
    python3 tests/accessibility/run-pdf.py --checkout . --output /tmp/a04-repro --case article-mathml --case ximera-mathml
    python3 tests/accessibility/check-pdf-mathml.py /tmp/a04-repro/summary.json --output /tmp/a04-repro/mathml.json

User evidence retained locally in /tmp/xm-a11y-mathml.Mv8XkXnV.
Native article independently reproduces the structural problem; this
does not establish identical output or exclude additional Ximera-specific
issues. Intermediate traditional radical typesetting is a plausible cause,
not a verified implementation-level diagnosis. Screen-reader effects
have not been evaluated. Do not relax the root/operation assertions.

Follow-up native probes in /tmp/xm-a11y-radicals.LMllFw7h:
traditional AMS, AMS + unicode-math, AMS + lua-unicode-math; each contains
ordinary square root, cube root and variable-index root. All three
compiled and passed UA-2. Subsequent qpdf inspection verified three
Formula elements per document. The traditional configuration produced
one math root with msqrt for the square root and ten direct math roots,
five msqrt and zero mroot for each indexed radical. Both Unicode
configurations produced one math root for every expression, with
msqrt(mi) for the ordinary root, mroot(mi,mn) for the cube root, and
mroot(mrow(mi,mo,mn),mi) for the variable-index root. This verifies
structural mitigation in native article on the tested toolchain, not
glyph fidelity or screen-reader behavior. Six permanent radical fixtures
now cover traditional and both Unicode configurations in article and
Ximera. Keep the traditional failure visible. The user ran all six permanent radical fixtures at 73aa6f7efd778ba244ec0e206af69bd9be74283e:
all compiled and passed UA-2, both traditional cases failed the two
indexed radical checks identically, and all four Unicode cases passed.
Within each Unicode package pair the article and Ximera topologies
matched after removing mstyle wrappers (raw topology differed).
Author-level opt-in to either package is therefore a verified mitigation
for the tested Ximera radical fixtures. Do not load both packages together.
Evidence: /tmp/xm-a11y-radical-matrix.VjM3NI1u. Full math/font, HTML,
answer and Sage compatibility and assistive-technology usability remain
unverified; do not change the class default on this evidence alone.

### A05 — Inspection warnings

Poppler reports StructElem wrong type for MathML tags and ListNumbering
wrong type warnings in several PDFs passing UA-2. qpdf inspection
confirms real namespaced MathML structures and marked-content references
in tested article and theorem fixtures, including all seven formulas
in default and styled Ximera theorem isolation. The raw ordered tag
topology matches for that style pair on baseline and titleps candidate.
This is not a glyph-content, attribute, ParentTree or screen-reader
verification. Determine cause and significance of each warning separately.

### Additional verified scope for A04

At 02cd83548184d941a61c39429396e6ca1c9cc96f, all six nested problem
mathematics cases compiled and passed UA-2 and the title/body marker
checks. Both traditional cases failed only formula 4 (ten direct MathML
roots). All four Unicode cases passed the mathematical structure and
formula depth checks; direct and default visible answer rendering had
identical raw tag topology within each Unicode package. This verifies
ordinary visible answers and the tested nested problems, not all answer
renderers, attributes, glyph content or screen-reader behavior.
Evidence: /tmp/xm-a11y-problem-math.XwIRli4M.


### A06 — Boxed and decorated mathematical structure fragmentation

User execution at 6dc740d85fac4cd3252cc74a4da4c809c2e87e65, TeX Live 2026,
LuaHBTeX 1.24.0, veraPDF 1.30.4, qpdf 12.3.2. Six matched native/Ximera
visible renderer fixtures use lua-unicode-math to remove A04 as a confounder.
The native equivalent is \ensuremath{#1} for plain,
\fbox{\ensuremath{#1}} for boxed, and
\underset{\scriptstyle\mathrm{given}}{\fbox{\ensuremath{#1}}} for given.
All six compiled and passed UA-2 and tagged title/body marker assertions.
Plain passed all three MathML checks. Every boxed formula (superscript,
fraction, indexed radical) had two direct math roots; every decorated
given formula had six. Native and Ximera pairs had identical ordered
topology after removing mstyle wrappers, though raw topology differed.
This reproduces the anomaly without Ximera, but does not establish its
precise upstream implementation cause, historical Ximera scope, glyph
fidelity, or actual assistive-technology effect. Keep assertions active.
Inspect raw root structures and test alternative renderers separately.
Evidence: /tmp/xm-a11y-answer-renderers.pZmrkPRy.
No production fix or workaround for A06 has been verified.


### A07 — Printed xmalt not attached to Figure

User execution at 932eef0e1254541d54539879d040cd5fd51e9546 on the
previously recorded TeX Live 2026/veraPDF/qpdf toolchain. Native
includegraphics with alt, Ximera direct includegraphics with alt, and
Ximera image wrapper with alt each produced one reachable Figure with
the exact authored /Alt and marked-content reference. Ximera wrapped
graphic with only \xmalt printed the description but the Figure /Alt
was the filename "probe-image.png". All four passed UA-2 and the
surrounding body marker checks. Both decorative controls had no Figure;
actual artifact content-stream marking has not been independently checked.
Evidence: /tmp/xm-a11y-objects.gcVZKWOW.

Source inspection of src/image.dtx at the immediate pre-#284 commit
c2ee20000f5ce1ca5dea2f12505fbeb54c6cd9c1 shows the old xmalt PDF
implementation only prints its argument, gated by xmShowPrintedAltText
and xmaltprint. The current implementation delegates that printed
formatting to a hook. Neither attaches the argument to a Figure.
This is source evidence of an inherited semantic gap, not an executed
historical reproduction. The verified mitigation for imported images
is native \includegraphics[alt={description}]{file}, including inside
image. Printed description and semantic Figure description are distinct;
changing the print-alt switch must not discard semantic alternative text.
Do not infer that the printed text is entirely inaccessible; it is not
associated as Figure /Alt. A future unified author interface should
explicitly associate the description with the graphic in both PDF and
HTML. A label/reference approach requires actual resolution and semantic
attachment, not proximity or printed text. HTML accessible naming, TikZ,
multiple graphics per wrapper, and a unified author interface remain
separate. No production fix committed.

### A08 — Data table authoring requirement

At the same revision and toolchain, native article and Ximera with
\tagpdfsetup{table/header-rows={1}} produced Table with three rows,
the first TH/TH and the next two TD/TD. Native article without explicit
header designation produced three TD/TD rows. All passed UA-2.
The fixture is a data table whose first row is intentionally a header;
absence of headers is a semantic failure for that fixture, not evidence
that every headerless table is invalid or that Ximera has a table defect.
Explicit designation is a verified mitigation. Cell contents, header
Scope/Headers association, spanning cells and screen-reader usability
are not yet independently checked. Evidence: /tmp/xm-a11y-objects.gcVZKWOW.

### Additional verified scope for A07 — generated graphics

At 2c70968ec41b00d1e24beaee175160c19ffe5ac6, all nine TikZ/PGFPlots cases
compiled and passed UA-2 and title/body marker checks. Native direct
TikZ, Ximera direct/wrapped TikZ and native/wrapped PGFPlots with explicit
alt produced one Figure with exact authored /Alt and marked-content
references. Native TikZ without alt and wrapped Ximera TikZ with only
xmalt both produced zero Figure elements. Unlike imported-image fallback
filename /Alt, this is an absent Figure association altogether.
Both decorative cases produced zero Figure (content-stream artifact
marking not independently verified). Native tikzpicture[alt={...}] is
a verified author-level PDF mitigation including PGFPlots. No HTML or
unified author-interface correction has been tested. Evidence:
 /tmp/xm-a11y-drawing.ckzExYsa.

### A09 — Collection chapter/section/practice heading semantics

User execution of 0024149f1d38f38d21c9279c5562976df8991764:
native hierarchy, title-free inclusion, cover and ordinary contents cases
compiled, passed UA-2 and passed their semantic assertions. Default
xourse-roles failed first-pass compilation; inspect the exact log before
assigning its cause. The fixture-local six raggedright title overrides
allowed xourse-roles-title-diagnostic to compile and pass UA-2 and body
marker/metadata checks. The expected no-part hierarchy was H1 chapter,
H2 section, H3 internal topic and H2 practice. Actual heading list was
only H2 "1.1 Inner Topic"; the three role title strings occurred in P.
The fixture's expected hierarchy is an explicit proposed design for this
collection, not a claim that one heading-level scheme fits all books.

Source inspection of src/title.dtx at c2ee20000f5ce1ca5dea2f12505fbeb54c6cd9c1
shows historical chapter/section renderers manually typeset bold text
and write ToC records, rather than invoking a semantic heading operation.
The same historical section-role mapping redefines section via
startsection{subsection}{2} and subsection via startsection{subsubsection}{3}.
The current processors preserve that role mapping and delegate visible
title formatting to hooks. This supports inherited source behavior,
not yet an executed pre-refactor structural reproduction.
The next diagnostic should compare the same test against the titleps-only
candidate and, if feasible, a historical copy with only the necessary
paragraph-hook workaround. Do not silently patch historical source or
claim that diagnostic overrides are production fixes.

Evidence: /tmp/xm-a11y-collection.jCw5avIY.
The collection cover/contents tests are narrow, not complete navigation
or reading-order audits. No production correction committed.

### A01/A09 — Collection candidate comparison and A01 correction

The baseline xourse-roles log at /tmp/xm-a11y-collection.jCw5avIY
reports automatic begin 11, end 5, at end document. This confirms
the paragraph-hook failure class for the collection; six unmatched
begins are consistent with the three role titles invoking two unpaired
flushleft commands each. The fixture-local raggedright overrides
compiled and passed UA-2. User execution against the titleps-only
candidate 7729097436d766d237522f92dd286489b4ad0f2d produced the same
six collection case outcomes, including identical A09 diagnostic
heading list and paragraph-title hits. Evidence:
 /tmp/xm-a11y-collection-candidate.WU929ohu/results.
The candidate's exact role compilation log was not provided.

On the separate accessibility-fixes branch, bf0f2c0180ee4135cf5149788070349c6311b28a
replaces the six unpaired flushleft commands with local raggedright
declarations in src/title.dtx and ximera.cls. Source and generated
class changes are restricted to those six replacements; the commit
also documents the correction. The exact new candidate awaits
execution, functional regressions, generated-file check, and visual
spacing review. The regression branch keeps the original implementation.
A09 is independent and not corrected by these changes.

### A01/A02 — Verified combined candidate

User execution against bf0f2c0180ee4135cf5149788070349c6311b28a with
the 69-case harness (ten selected configurations) verified that all ten
compiled and passed UA-2. The previously blocked core, theorem, styled
theorem, title, pretitle and default Xourse roles compiled successfully.
Eight semantic cases passed; both default and locally overridden Xourse
role cases retained the same A09 heading failure (only H2 "1.1 Inner
Topic"; chapter, section and practice titles in P). Core (2 formulas),
theorem (7) and styled theorem (7) passed MathML checks. Both theorem
topologies matched exactly, even before ignoring mstyle. A01 and A02
are verified for these targeted tagged fixtures; A09 remains unresolved.
Evidence: /tmp/xm-a11y-title-fixed.7Eip2tbM/results.
No docstrip, full candidate functional suite, differential untagged
layout or real-course run has been reported for this exact candidate.

### A01/A02 — Full functional and generated-file gates passed

User execution of bf0f2c0180ee4135cf5149788070349c6311b28a on
December 11, 2026: the explicit --all-candidate functional batch completed
29/29 suites with exit 0 for each. Docstrip matched all eleven comparisons
through the installer and root DTX. The option matrix passed all 25 PDF
and 25 HTML configurations. The direct/baked HTML review, real LuaXake
CFG bake, structural roles, counters, numbering, author and styling
checks passed. Sage plot markup passed; this is not evidence of actual
Sage-generated mathematics in tagged PDF or of live server grading.
Batch: /tmp/ximera-regression-batch.BO62TnNF
Matrix: /tmp/ximera-regression-batch.BO62TnNF/matrix
Docstrip: /tmp/ximera-docstrip.G5kUF6l0
CFG bake: /tmp/ximera-cfg-bake.g9mE3tCW

Remote comparison against the direct pre-fix baseline
12bfeb05c4b3d6f66ec3ea7d003d1d102e644ace shows exactly two correction
commits, with seven production-line substitutions in ximera.cls and
matching source substitutions in src/packages.dtx and src/title.dtx;
other changes are documentation. The baseline differs from the tested
integration commit 1b3da4c87b536873d834086e483ebb484121a09f only in
tests/accessibility. Differential untagged PDF raster/text and HTML
output review, real-course execution and assistive-technology usability
remain pending. A09 remains unresolved. No upstream merge or release.

### A01/A02 — Differential output comparison

User execution on December 11, 2026 compared the successful 25-case
untagged PDF/HTML matrix from bf0f2c0180ee4135cf5149788070349c6311b28a
against a new matrix from the direct pre-fix baseline
12bfeb05c4b3d6f66ec3ea7d003d1d102e644ace. Both matrices had 25 PDF and
25 HTML passes. The strict comparator reported 21/25 complete matches.
No HTML token or asset/sidecar difference was reported in any case.
All PDF page counts matched. The four book cases require visual review:

| Case | Page count | Changed raster pages |
| --- | --- | --- |
| book-default | 6 | 2, 6 |
| book-handout | 6 | 2 |
| book-nonewpage | 5 | 2, 3, 5 |
| book-notoc | 5 | 5 |

Only book-nonewpage had a reported extracted-text difference: removal
of one blank line after "Chapter introduction." and before the
"2.1 Representative activity" heading. No substantive text difference
was reported. Seven page instances differ in raster output. The exact
visual causes and acceptability are not yet established. No migration
allowances were enabled. These are comparator-level observations, not
a manual page inspection or real-course compatibility test.

Baseline matrix: /tmp/xm-a11y-visual.0VDew6JK/baseline-matrix
Candidate matrix: /tmp/ximera-regression-batch.BO62TnNF/matrix
Comparator report: /tmp/xm-a11y-visual.0VDew6JK/comparison.txt

### A01/A02 — Isolated differential output results

User execution on December 11, 2026 of the four-case intermediate
matrix at 7729097436d766d237522f92dd286489b4ad0f2d passed PDF and HTML
compilation in all four cases. The strict pairwise comparisons isolated
the previously observed seven changed page instances:

| Case | A02 baseline to titleps | A01 titleps to combined |
| --- | --- | --- |
| book-default | page 2 | page 6 |
| book-handout | page 2 | match |
| book-nonewpage | page 2 | pages 3, 5 |
| book-notoc | match | page 5 |

A02 differences are confined to the contents page in the three tested
books with a ToC. A01 differences are confined to four content-page
instances. All page counts are unchanged. No HTML token, sidecar or
asset differences were reported in either comparison. The only
extracted-text difference is the previously recorded blank-line
removal in book-nonewpage, attributable to A01. No substantive text
difference was reported. These observations isolate the changes but
do not yet establish their exact visual causes or acceptability.
Intermediate matrix and reports:
 /tmp/xm-a11y-visual.0VDew6JK/titleps-only.r8ubTh4K
The intermediate comparison covers only the four differing final cases;
it does not establish isolated equivalence for the other 21 cases.

### A01/A02 — Word-position review

User execution of review-matrix-positions.py on the seven differing
page instances isolated all extracted-word differences to vertical
displacement, with no word-sequence edits, horizontal displacement,
or material bounding-box dimension changes at the reported precision.
All seven page sizes remained 612 x 792 PDF points. A02 moved the
Contents heading up 2.59 pt and its 147 other words up 3.93 pt in
each of the three contents pages. A01 moved 15 words up 7.97 pt in
book-default p6 and book-notoc p5, and up 8.97 pt in book-nonewpage p5
(one further word moved up 1 pt). In book-nonewpage p3, 22 words were
unchanged and the remaining 102 moved up by approximately 9.04–9.77
pt; one rounded bounding-box height difference was 0.01 pt. This
explains the text-position changes without substantive text or
pagination changes. The strict comparator had no reported HTML or
sidecar changes. No additional LaTeX compilation was necessary.

Recommendation: accept the minor vertical spacing changes rather
than reproduce incidental spacing from the old incompatible
implementations. Positional evidence does not establish equivalence
of non-text graphics, font appearance, color, or clipping. Actual
visual page inspection and representative real-course testing remain
separate gates. The candidate bf0f2c0 has passed targeted tagged tests,
29 functional suites, all 11 generated-file comparisons, and the
real LuaXake CFG bake. No upstream merge authorized. A09 remains
independent. The full tagged corpus has not yet been rerun against
the combined candidate.

### A01/A02 — Complete combined candidate verification

Full combined candidate corpus verified at bf0f2c0180ee4135cf5149788070349c6311b28a.
All 69 compiled; 68 positive UA-2 cases passed and the untagged native
negative control was expected_nonconformant. General semantics: 47 pass,
two fail (A09), one expected_defect (native titlesec). MathML: 17/27 pass,
six A04 and four A06 failures. Objects: 14/18 pass, three A07-related
failures (including native TikZ no-alt control) and one A08 negative
control. Hidden: 10/10 pass, including two visible controls. All tested
default/styled theorem topology pairs match raw and style-ignored;
both Unicode radical mitigations remain successful. No new reported
failure pattern. Counts are overlapping checker-specific subsets;
not a full AT or symbol-fidelity audit. A05 warnings not independently
resolved or re-audited by the pasted report.
Evidence: /tmp/xm-a11y-combined-full.aYf3BAm0.
The initial attempt was rejected due to an untracked functional-suite
Python cache; deleting that generated cache and disabling bytecode
writes allowed a clean run. No dirty-check waiver used.

### A09 — Verified native heading mechanism

The four-case A09 mechanism run against bf0f2c0 using harness c691ef5
compiled and passed UA-2 in every case. Native article hierarchy and
native grouped starred headings passed the full role hierarchy
assertion. Default Xourse roles failed identically to prior runs.
The Xourse fixture that invokes native starred section/subsection
commands in the title renderers and maps its internal section to
subsubsection passed the heading order, nested Sect, body and metadata
assertions, and its compile-time chapter/section/practice counter
assertions. Thus neither inclusion grouping nor the tested counters
preclude native hierarchy. This is a diagnostic, not a production
renderer replacement or a test of unchanged navigation/number labels.
Live phase reporting and elapsed timings worked (4.19–5.45 seconds
per case in this run). Evidence: /tmp/xm-a11y-role-mechanism.Fp99p9GU.

### A09 — First socket probe error and revised section path

Initial socket probes at 4bbc967 failed first-pass LuaLaTeX at
collection-chapter.tex:4, with unknown tag
\l__tag_name_sec/1/titleline_tl, Empty NS, then invalid Lua escape
sequence near '\l'. Both failures occurred before validation.
The native-heading diagnostic continued to pass. Evidence:
 /tmp/xm-a11y-role-sockets.YdfkEbJZ.
The installed latex-lab-testphase-sec.sty excerpt supplied by the user
shows sec/title/begin:nn opens a title structure and sets the paragraph
tag to sec/level/titleline, used for part (-1) and chapter (0).
Ordinary @startsection instead calls sec/end, sec/begin with Sect
fallback, and sec/title/init; the latter sets the paragraph tag to
the heading structure name and enables flattened paragraphs.
The fixture incorrectly used the part/chapter title path at article
levels 1 and 2. Revise both fixtures to use the ordinary section
initialization, explicitly tag the grouping as Sect, and restore
paragraph state via para/restore after the formatted title paragraph.
Remove speculative private-name arity detection. This follows the
installed initialization logic; the revised wrapper is still an
unverified experiment, not a guarantee of proper heading closure,
arbitrary renderer compatibility or navigation. No production changes.

### A09 — Revised section socket probes verified

Revised section socket probes at b57d928 against bf0f2c0: all four
cases compiled and passed UA-2. Default roles retained A09. Native
heading diagnostic and both socket wrappers (default and custom
presentation) passed heading order and hierarchy, body and metadata
checks and compile-time role counter assertions. This demonstrates
semantic initialization/restoration around the tested existing visual
formatters, independent of visual style. It does not yet establish
navigation targets, preservation of nested heading number/label
behavior, arbitrary multi-paragraph formatters, or parts. Evidence:
 /tmp/xm-a11y-role-sockets.zc97ZmyW.

### A09 — Pretitles verified; forced multiline diagnostic splits headings


Both edge probes were executed by Jason using harness da2f3d1 and the
previously verified A01/A02 candidate. Pretitles and multiline both
compiled and passed veraPDF UA-2 (5.56s and 5.49s). Pretitles passed
semantic assertions. Multiline failed collection_roles: actual heading
sequence H1 "1", H1 "Collection Chapter", H2 "1.1", H2 "Collection Section",
H3 "Inner Topic", H2 "1.2", H2 "Collection Practice"; hierarchy_ok true
and paragraph_heading_hits empty. Expected exactly four headings, with
the structural numbers and titles in the same heading. Evidence:
 /tmp/xm-a11y-role-edge.A6Yut2Ig.
This is a diagnostic wrapper limitation, not a newly established
production regression. Hypothesis: the alignment declarations redefine
\\ to terminate a paragraph, so the ordinary heading initialization
tags each resulting paragraph separately. Keep the failing case and
the unchanged assertion. Add a matched diagnostic replacing just the
three forced breaks with \newline{} to test a true in-paragraph break.
Do not assume that success establishes support for arbitrary
multi-paragraph formatters or establishes a production correction.

### A09 — Single-paragraph multiline heading count restored


Jason's targeted run at harness 42b269c, using the previously verified
A01/A02 candidate, compiled and passed UA-2 for xourse-roles-tagging-newline
(5.02 seconds). The semantic check still failed, but now reports exactly
four headings with correct hierarchy and no paragraph heading hits:
H1 "1Collection Chapter", H2 "1.1Collection Section", H3 "Inner Topic",
H2 "1.2Collection Practice". Evidence:
 /tmp/xm-a11y-role-newline.52bJEMYF.
Replacing the three alignment-dependent forced breaks with explicit
in-paragraph line breaks eliminates the separate number-only headings.
The remaining concatenation is an extracted-text boundary issue;
its origin (native tagging, PDF text extraction, or wrapper) is not
established. The checker already joins distinct reported text fragments
with spaces. Preserve the exact heading-count and text assertions.
Add a grouped native article starred-heading control with explicit
numbers and the same line breaks to compare against the existing
Xourse result. Native reproduction would support a shared limitation,
not a claim of screen-reader behavior or a waiver. No core changes.

### A09 — Native multiline extraction limitation reproduced


Jason executed article-collection-newline at harness 0eaf9e8: compile
and UA-2 pass (3.89 seconds), semantic fail with exactly the same four
heading strings as the prior Xourse newline probe:
H1 "1Collection Chapter", H2 "1.1Collection Section", H3 "Inner Topic",
H2 "1.2Collection Practice". Hierarchy true; no paragraph heading hits.
Evidence: /tmp/xm-a11y-native-newline.FwOXacvG.
This reproduces the extracted-text boundary symptom in native article
with starred headings. Treat it as a shared native tagging/extraction
limitation under the tested configuration, not a demonstrated Ximera
regression. Precise mechanism and AT effect remain undetermined.
Preserve both failing assertions. The separate seven-heading result
for alignment-dependent \\ remains an experimental wrapper limitation.
Defer further multiline work. No production changes.

### A09 — Matched navigation and counter results


Jason executed the two navigation probes at harness 7323dd5 on the
previously verified A01/A02 candidate. Both compiled and passed UA-2
(4.91s baseline, 4.96s tagged). Baseline semantics failed with only
H2 "1.1 Inner Topic" and three role titles in P. Tagged semantics
passed the expected H1/H2/H3/H2 hierarchy, and both passed the
compile-time role counter assertions. All four reported contents
records and all four newlabel records are exactly identical between
the two variants: page 2 throughout; role anchors section*.1,
section*.2, section*.3; inner heading subsection.1.1 and reference
number 1.1. The existing role labels have empty reference text/name
fields; preserve as evidence, not proof that baseline references
are ideal. No bookmark output was supplied. The visible ToC was
disabled, and secnumdepth was explicitly 3 in both probes.
Evidence: /tmp/xm-a11y-role-nav.28iLat6b.
This establishes the tested semantic hierarchy and auxiliary record
parity, not actual destination geometry, default-depth numbering,
or preservation across every structural role. No production correction.

### A09 — Named destination coordinate parity


Jason's Poppler pdfinfo -dests comparison of the saved navigation pair
(/tmp/xm-a11y-role-nav.28iLat6b) returned an empty diff. All seven names,
page numbers and displayed XYZ coordinates match, including Doc-Start,
page.1, page.2, section*.1, section*.2, section*.3 and subsection.1.1.
This is parity at Poppler's reported coordinate precision, not a
complete annotation/structure-destination audit. Both final logs
reported the same label-rerun warning and seven named destinations;
no duplicate or undefined-reference warning was shown by the filter.
Reference stabilization remains to be checked. The installed TeX Live
2026 latex-lab-testphase-sec.sty grep shows @startsection invoking
sec/end, sec/begin and sec/title/init, then passing its native level
to @sect. This motivates a fixture-only socket remapping while retaining
the native level. No production change.

### A09 — Default-depth diagnostic patch failure


Jason executed the default-depth pair at harness 52cc710 against the
previously verified A01/A02 candidate. Baseline compiled and passed
UA-2 (5.07s), retained the expected A09 semantic failure, and reproduced
the same four label/contents records and seven reported destination
coordinates as the prior depth-3 baseline. The semantic-only diagnostic
failed on pass 1 (1.55s), at ProbeInstallInnerSection before maketitle:
"Package a11y-probe Error: Expected section tagging call not found."
No PDF was produced; semantic status unavailable. Evidence:
 /tmp/xm-a11y-role-default.FZOv3oG9.
This is a diagnostic patch installation failure, not evidence that
semantic-only mapping is impossible. The precise reason (live macro
definition, token matching, or etoolbox patchability) is unknown.

### A09 — Patch trace and deferred disposition


Jason's trace at b774e7c against the A01/A02 candidate confirms the
live @startsection contains all three intended socket calls, but
etoolbox rejects the copied macro on the first patch attempt:
"macro cannot be retokenized cleanly". The live macro contains
expl3 control sequences. This identifies the immediate diagnostic
installation failure, not a new Ximera defect; no output PDF exists.
Evidence: /tmp/xm-a11y-role-patchtrace.TXHhfZHb.
The installed source additionally uses the native level in the
sec/title/hang and run-in number sockets within @sect. Do not pursue
a brittle kernel patch. A09 production correction is DEFERRED by
maintainer direction; retain all successful and failing diagnostics.
PDF semantic gap is inherited in source; executed historical
attribution remains pending. Online heading hierarchy not assessed.
No production code changed.


### A10 — Online image wrapper has unresolved modern alternative-text reference

Jason executed both HTML build paths at harness e4927c9 on the
A01/A02 candidate bf0f2c0. Both compiled. Both passed seven of eight
static semantic assertions: body markers, resource link name, section
heading presence, unique IDs, legacy image label, closed disclosure,
and footnote association. Both failed modern_image_label. Identical
reported structure: role=img wrapper 1 references image-alt-1,
resolved to LegacyDescriptionMarker; wrapper 2 references image-alt-2,
which is missing, with no aria-label. The modern description is
authored via xmalt and emitted in a closed Show Alt Text disclosure.
Headings are h3/h4; only presence, not full document hierarchy, was
asserted. Footnote 1 controls footnotei with aria-expanded=false.
No duplicate IDs. Evidence: /tmp/xm-a11y-html.bvuvVRic;
direct HTML SHA256 ad8a1334e0c2e03c5991d6c18d56c8b10c1caa8ccfa450b7ecb40b9ab07ecece;
baked HTML SHA256 c172ad197bb170fc805f0169017e7c21951086233fa6e1a1ffffaa795283942e.

Attribution: inherited Ximera online adapter issue, established by
source inspection, with historical execution pending. The same
image counter, role=img/aria-labelledby, legacy alt hidden target,
and modern xmalt disclosure without target ID occur in ximera.4ht at
pre-styling c2ee20000f5ce1ca5dea2f12505fbeb54c6cd9c1,
post-styling 0456d986d5563f53964eed89c9c2a70838075521,
upstream master 408f0563652036b79b73f1d6505a19a0eaab6fe3,
and Comprehensive-Integration 6fe102b48d36f3a63808d0fdb9548ff737273472.
The environment declaration syntax changed, but the relevant HTML
semantics did not. Not attributable to style hooks from this evidence.
Related PDF defect A07 is separate; do not combine the mechanisms.

Potential correction: associate the modern description with a unique
image label and ensure the disclosure remains independently accessible
to keyboard users and exposed in the browser accessibility tree.
A role=img wrapper may flatten descendant interactive semantics;
adding an ID alone is not a verified complete correction. Check
closed/open accessible names, legacy-only, modern-only and both-command
compatibility, unique IDs and use outside image environments before
adopting a fix. Do not claim actual computed accessible names or
screen-reader behavior from static markup. No production change.


### A10 — Executed upstream/candidate attribution verified

Jason executed the image-labels profile at harness 335b9cb with
upstream master 408f0563652036b79b73f1d6505a19a0eaab6fe3 and the
A01/A02 candidate bf0f2c0. All four direct/baked builds compiled.
All four passed body_markers, unique_ids, legacy_image_label and
two_image_wrappers, and failed modern_image_label identically.
image-alt-1 resolves to LegacyDescriptionMarker; image-alt-2 is
missing and the second wrapper has no aria-label. Each contains
the closed Show Alt Text disclosure. No duplicate IDs.
Evidence: /tmp/xm-a11y-html-attribution.6w4dvsd5/{master,candidate}.
SHA256 master direct e5d86904baf985c4e44ce513f0cb2d4805c0557cd2b1b36e2c1b36691bf7b773,
master baked 1d4a83af4882d2dc67c43c5f5dfacd08ba62d45d92f854febe1c81e6388bbf1d,
candidate direct 37769761551198aa420ae684a64b8d3ff0bad0b27b15a801b13c1e25c8796d7b,
candidate baked 51b6f884a81401e21803ba3f1bc25db1d3a5c877f217e82ca24132f06c698339.
This is executed evidence of an existing upstream online defect
unchanged in the tested candidate, consistent with earlier source
inspection across the pre/post-styling and integration revisions.
It is not a new bake defect. Browser computed names and actual
disclosure accessibility still require automated verification.
No production fix applied.


### A10 — Browser-confirmed unnamed image, disclosure operation passes

Jason resolved the Python venv prerequisite (Ubuntu Python 3.14),
installed Playwright 1.66.0 and greenlet 3.5.6, and downloaded Chromium
160.0.8195.19 (Playwright revision 1259) plus system dependencies.
Browser run at harness 4b61aa1 on six retained generated HTML pages
and native control: native control passed all 12 checks including the
deliberate unnamed negative image. Both full online-semantics pages
passed 10/11 checks; all four upstream/candidate image-labels pages
passed 5/6. The only failure in each generated page was
modern_computed_name. Both image wrappers were non-ignored image
nodes, legacy name LegacyDescriptionMarker, modern name empty.
Thus A10 is confirmed in Chromium's computed accessibility tree.
Show Alt Text was a named non-ignored DisclosureTriangle on all
six generated pages, Tab-reachable, Enter opened, Space closed,
focus retained. The feared disclosure-exposure failure was not
reproduced. On both candidate full pages the foldable and inline
footnote also passed AX exposure, Tab, Enter/Space, and retained
focus; note visibility and aria-expanded states matched.
No JS page errors. MathJax CDN requests blocked in all six pages;
legacy standalone CSS/JS requests additionally blocked on upstream
pages. Offline browser evidence only, not deployed runtime,
manual AT, or historical foldable/footnote comparison. No new defect
or production correction. Retain A10 as inherited and deferred.
Evidence: /tmp/xm-a11y-html-attribution.6w4dvsd5/browser.json.
Native control SHA256 ed3246e80a182d0e7cab300f1269a638af59e8a394e3acdf0bec3fdfa1b8cc28.
Generated HTML hashes match earlier static reports. Record exact
browser.version from the report at final evidence collection.

### A10 and additional axe triage (not new defect IDs yet)


### Broad offline axe-core audit — initial results

Jason executed axe-core 4.10.3 at harness a5f43f5 on twelve retained
generated HTML pages and two native HTML controls. All fourteen audits
completed and reported violations. The controls intentionally include
an unnamed role=img and lack full page landmarks. Raw results retained:
 /tmp/xm-a11y-html-attribution.6w4dvsd5/axe.json.

Rule counts per page (not counts of distinct underlying defects):
| Profile/revision (each direct and baked) | landmark-one-main | nested-interactive | page-has-heading-one | region | role-img-alt | target-size | passes | inapplicable |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Native inline and popover controls (one each) | 1 | 0 | 0 | 6 | 1 | 3 | 23 | 65 |
| Candidate online-semantics | 1 | 1 | 1 | 10 | 1 | 2 | 34 | 54 |
| Master image-labels | 1 | 1 | 1 | 5 | 1 | 0 | 25 | 63 |
| Candidate image-labels | 1 | 1 | 1 | 5 | 1 | 0 | 25 | 63 |
| Candidate online-popover | 1 | 1 | 1 | 10 | 1 | 2 | 33 | 55 |
| Master math-responses | 1 | 0 | 1 | 9 | 0 | 0 | 13 | 75 |
| Candidate math-responses | 1 | 0 | 1 | 9 | 0 | 0 | 13 | 75 |

Axe impact: serious for nested-interactive, role-img-alt and target-size;
moderate for the three page-structure rules. Incomplete checks:
aria-valid-attr-value in both native controls and all generated
image-containing profiles; color-contrast additionally in generated
image-containing profiles. Neither incomplete rule is a confirmed
violation. No incomplete checks on math-responses.
Matched master/candidate image and math fixtures have identical
rule IDs and affected-node counts; direct/baked agree in every profile.
Inline and popover profiles are not historically matched, so target-size
attribution remains pending. No new regression demonstrated by matched
comparisons. A10 reinforced by role-img-alt; nested-interactive may
relate to the same image wrapper and disclosure, but node evidence
must be inspected before assigning cause. Chromium previously exposed
and operated the disclosure successfully; axe structural finding does
not invalidate those observations. Page structure rules are potential
deployment/page-shell findings; do not assume that server supplies
missing landmarks or h1 until tested. target-size is styling/geometry
dependent, and external CSS is blocked. All reports are offline initial
HTML, not deployed WCAG conformance assessments. No production changes.


### Final axe element-level triage

Jason extracted rule targets and failure summaries from the saved
axe.json on native inline and representative direct pages for each
profile/revision (baked rule counts already matched). Both role-img-alt
and nested-interactive target div[aria-labelledby="image-alt-2"]
with role=img, an img alt="[Picture]" and a details/summary Show Alt
Text descendant. Upstream and candidate contain the same relevant
markup. A10 has two related subfindings: A10a missing accessible name
and A10b focusable disclosure within semantic image (axe serious
nested-interactive). aria-valid-attr-value incomplete explicitly
reports the missing image-alt-2 ID, corroborating A10a. Prior browser
tests showed the summary exposed and operable; do not assert actual
keyboard failure or universal AT behavior. No correction during
baseline discovery.

The two target-size violations in both full candidate profiles target
Show Alt Text summary and #foldable1 > summary (1264 x 18 CSS px;
axe reports 12px safe clickable space rather than 24px). Neither
targets the Ximera footnote button. Native inline control reports
the same summary geometry plus its own small button (23.4 x 21px).
Matched image-only pages had no target-size finding. This is
initial offline layout/spacing evidence, not proven deployed CSS
failure or historical regression; defer as styling-dependent
recommendation (24px target or qualifying spacing). No new core
defect ID. The incomplete color-contrast check targets the modern
alt disclosure and reports an overlapping element prevents background
determination, not a failed contrast ratio. Missing main, h1 and
region landmarks remain page-shell/deployment-dependent observations
on both revisions; server provision unverified. No production changes.
Evidence: /tmp/xm-a11y-html-attribution.6w4dvsd5/axe.json and Jason's
element-level console extract. Initial discovery phase closed, subject
to significant new findings from the final historical matrix.


### Historical PDF case-level attribution verified

Jason executed review-pdf-matrix.py at harness a325afc on the retained
six-revision matrix at ~/sage-test/a11y-final-pdf.hBvYn26Z. Of the 16
compile errors in post-styling, integration and master, 15 recover in
bf0f2c0: eight product fixtures (core, theorem, theorem-styled, title,
title-pretitle, xourse roles, navigation baseline and default-depth)
and seven experimental heading diagnostics. All 15 previously failed
with tagpdf paragraph begin/end imbalance. The remaining compile error
is experimental xourse-roles-navigation-semantic-only, whose tagging
patch cannot find the expected section call; not a product failure.
Older/pre-styling core and theorem both have imbalance +2, establishing
A01 predates styling. Older/pre-styling title, title-pretitle and three
ordinary xourse roles/navigation fixtures instead stop on undefined
theabstract; post-styling fixes that earlier obstacle but exposes the
inherited paragraph imbalance (+2 for activity titles, +6 for xourse).
The old API absence explains 11 unsupported fixtures, not regression.
A02 ordinary ximera-headings fails semantic heading checks in every
historical comparator, passes in fixes; article-headings-titlesec
reproduces the same missing headings across all six.

The seven candidate semantic failures are: A09 four cases (ordinary
xourse-roles, navigation-baseline, navigation-default-depth, and
title-diagnostic); native article-collection-newline and experimental
xourse-roles-tagging-newline both concatenate number/title text despite
correct hierarchy; experimental xourse-roles-tagging-multiline splits
number/title into separate heading nodes. A09 title-diagnostic already
fails identically post-styling/integration/master; the other three
ordinary cases were unavailable before the compilation fix. Native
titlesec is a separate expected_defect control. Do not count recovered
diagnostic failures as introduced product defects.

Ten persistent MathML failing case identities match across all six:
native article-mathml, radicals-traditional, answer-renderer-boxed,
answer-renderer-given; Ximera mathml, radicals-traditional,
problem-math-plain-traditional, problem-math-answer-traditional,
answer-renderer-boxed, answer-renderer-given. Four persistent object
failure identities: native table-noheaders and tikz-noalt authoring
controls, Ximera image-xmalt-only and tikz-xmalt-only. All 60 hidden
answer inspections passed. Identity parity does not by itself prove
every individual semantic detail identical.

Validator comparisons: older to pre and pre to post each 66 compared,
7 incomparable, 11 unsupported; post to integration, master to
integration, integration to fixes, master to fixes each 68 compared,
16 incomparable. All compared cases had zero introduced/resolved/
changed failed rules and no control warnings. Candidate default to
styled theorem comparison passes (1 comparable pair); earlier
post-styling/integration theorem style pairs incomparable because
of compile errors. Recovered compilations are not validator rule
resolutions. No new ordinary PDF accessibility defect established
by these historical comparisons; no universal accessibility claim.
No production change. Case-level evidence retained in matrix reports
and Jason's console extract; no PDF rerun.


### Historical HTML matrix — complete

Jason ran run-html-matrix.py at harness 571b857, using the six pinned
PDF worktrees. Persistent evidence:
 /home/jason/sage-test/a11y-final-html.mpDWj4Ap/html-matrix.json
All 24 HTML builds compiled (12 direct, 12 baked), with no unavailable
cases. Each of the 12 image-labels pages passed 4/5 assertions;
modern_image_label alone failed on every revision, including the
older pre-#282/#283 baseline. Each of the 12 math-responses pages
passed all seven compiler contract assertions. Overall 132/144
assertions pass; 12 failures are repeated A10, not twelve defects.
This establishes the missing modern accessible label predates
styling. Earlier matched Chromium and axe tests establish the
computed name and nesting findings on master/candidate; do not
claim those browser tests executed across all six revisions.

For both profiles, integration 1b3da4c and proposed fixes bf0f2c0
generated identical HTML SHA256 hashes on each backend:
image direct 37769761551198aa420ae684a64b8d3ff0bad0b27b15a801b13c1e25c8796d7b;
image baked 51b6f884a81401e21803ba3f1bc25db1d3a5c877f217e82ca24132f06c698339;
math direct b1d5b6bf37e3c1320eaa340e6b8039d3ab79092d8ebb5846d8fe57436dc73694;
math baked 91258bcc98749479021819232885e803475b816fa0bb1e9fa1be9b80cd5f54ad.
Post-styling and upstream master also match those profiles' HTML
hashes pairwise (not all six revisions are byte-identical). Generated
HTML documents only, not a universal runtime or asset-equality claim.
No new defect or production change. Historical matrix phase complete.


### Authored-document compilation attribution confirmed

The retained integration logs confirm tagpdf automatic text-unit
paragraph-hook imbalance on all three real documents: MAC1140 reasoning
59 begin / 57 end; First Steps standalone activity 53 / 51; First Steps
xourse 85 / 79. These match the +2 standalone and +6 collection
imbalance signatures from the synthetic corpus. No PDF produced.
The combined A01/A02 candidate passed all three strict UA-2 validations.
This is additional real-document evidence for A01; A02 has independent
native and Ximera heading comparisons. The authored-document gate is
complete. No new production changes, merges or PRs. Preserve evidence
and prepare the report and separate proposed corrections for review.
