# Observed PDF accessibility findings — 2026-12-10

Environment: user-executed tests on TeX Live 2026 (LuaHBTeX 1.24.0),
veraPDF 1.30.4 and Poppler 26.01.0, LuaLaTeX with UA-2 tagging and mathml-SE.

- Initial corpus: native article and native amsthm passed; deliberately
  untagged article was rejected as expected. Minimal Ximera failed only
  ISO 14289-2:2024 8.11.1 test 1 (missing dc:title); supplying explicit
  metadata made the minimal case pass.
- A01: both comprehensive documents failed with two excess paragraph
  begin hooks, before styling PR #284 (c2ee200) and on the current baseline
  (12bfeb0). Title-only isolation reproduced the failure; replacing
  either unpaired flushleft declaration with raggedright reduced the
  imbalance to one, replacing both eliminated it and passed UA-2,
  including author/abstract. This confirms an inherited title defect.
- A02: article with titlesec and both historical and current Ximera
  produced P instead of H1/H2; all passed veraPDF. Native article,
  article with titleps, and temporary Ximera using titleps all produced
  nested Sect and H1/H2/H1. Dependency-only correction is committed
  separately at 7729097436d766d237522f92dd286489b4ad0f2d.
- Combined temporary class substitutions (six flushleft occurrences
  and titleps) compiled the core, theorem and styled theorem fixtures.
  All passed UA-2, with title and author metadata populated automatically,
  native H1 tags, and matching visible theorem structure for default and
  tested style. This is evidence for the experimental combination,
  not a test of the dependency-only commit or arbitrary styles.
- Isolated definition/theorem trees contained Sect, Caption, Lbl, and
  paragraph content. Proof and nested problems exposed list structures
  and labels. Poppler reported MathML element type and ListNumbering
  warnings; cause and assistive-technology impact remain unverified.
- Native article title was a P, not a Title structure element, with
  correct XMP title and creator. Do not mandate a Title tag by itself.

The permanent isolation fixtures reproduce the key heading and title
experiments without temporarily patching the class. This commit changes
tests and documentation only. The expanded corpus and new semantic unit
tests have not yet been executed in the user's environment. Remaining:
Xourse hierarchy, starred/role-specific headings, MathML, alt text,
links/tables, broader styles and HTML/keyboard/accessibility checks.

## Verified third increment and dependency-only candidate

User executed all 16 Python unit tests successfully and all 15 expanded PDF
configurations matched the predicted baseline outcomes. Minimal, native
controls and isolated theorem/style cases passed; five title-containing
Ximera cases failed compilation. The baseline Ximera headings case passed
veraPDF but failed the semantic checker. On commit 7729097436d766d237522f92dd286489b4ad0f2d
the same suite restored Ximera heading semantics with no other status changes.
Full existing functional and docstrip checks remain separate.

qpdf 12.3.2 user inspection of existing PDFs found the MathML namespace and
4 Formula elements in article-control, 5 in article-amsthm, and 7 each in
baseline theorem isolation, styled theorem isolation, and dependency-only
candidate theorem isolation. The first two inspected formulas in each of
the three Ximera PDFs had matching topology and MCID pattern; Ximera used an
mstyle wrapper. Native article used math/msup/mi/mn/mo directly. The remaining
formulas and new mathematical assertions have not yet been executed; the
presence of marked-content references is not proof of correct glyph content.

## MathML execution and indexed radical isolation

The qpdf checker was executed against both retained 15-case runs. All
four compiled mathematical fixtures (article-control, article-amsthm,
ximera-theorem-no-title and its styled pair) passed. The full seven-formula
default/styled raw tag topology matched on both revisions. Title-bearing
Ximera fixtures remain unavailable because of the known compilation defect.
The ten new synthetic MathML unit tests have not been reported as run.

The two new nine-formula fixtures both compiled and passed UA-2. Each
failed formula 5 (indexed radical) with ten direct MathML math roots,
including repeated msqrt structures, separately represented root index,
empty wrappers and nested math in mtext; neither contains mroot in that
formula. The other eight formula assertions passed. This is a native
control reproduction, not evidence of a refactor regression. The three
native alternative-package probes (traditional AMS, unicode-math,
lua-unicode-math) all compiled and passed UA-2; their structural results
are not yet known. See defect-register.md A04 for scoped attribution.

## Unicode radical mitigation and unit tests

All ten original qpdf checker unit tests passed on the user's laptop
(26 total across the three suites). The three native radical diagnostics
all passed UA-2. Traditional AMS produced ten direct math roots and five
msqrt nodes, with no mroot, for both cube and variable-index radicals.
Both unicode-math and lua-unicode-math produced a single math root per
formula and identical observed ordered topology: msqrt(mi),
mroot(mi,mn), and mroot(mrow(mi,mo,mn),mi). This verifies native article
structural mitigation for the tested package configurations, not a
Ximera mitigation or glyph-content verification. New permanent matched
radical fixtures and two additional synthetic tests await execution.

## Verified matched radical matrix

All twelve MathML unit tests passed (28 total across the three Python
suites). All six permanent radical fixtures compiled and passed UA-2.
Traditional article and Ximera both failed formula 2 and 3 with ten roots,
zero mroot and five msqrt. Native and Ximera passed in both Unicode
configurations. Within each Unicode package pair raw topology differed,
but mstyle-ignored topology was equal for all three formulas. The
traditional failure remains active. See A04 in the defect register.

Next increment adds six nested problem math fixtures pairing direct
math with ordinary visible answer rendering under each math package.
These new fixtures and one additional depth unit test are not yet run.

## Verified nested problem and ordinary visible answer cases

All 13 MathML unit tests passed (29 total across the three suites).
All six cases compiled, passed UA-2, and passed semantic title and body
marker checks. Traditional direct and answer cases both failed only the
known indexed radical assertion (formula 4, ten roots). Both Unicode
pairs passed all six mathematical operation and list-body depth checks.
Raw and mstyle-ignored topology matched for direct/answer pairs under
each Unicode package. No additional observed structural failure from
ordinary answer rendering. Next increment tests plain, boxed and given
visible renderers against native equivalents, using lua-unicode-math to
remove the A04 confounder. These new probes and two unit tests are unrun.

## Verified visible answer renderer matrix

All fifteen MathML unit tests passed (31 total across the three suites).
All six native/Ximera renderer cases compiled, passed UA-2, and passed
tagged title/body marker checks. Both plain cases passed MathML; both
boxed cases had two direct math roots for all three formulas; both
decorated given cases had six. Every native/Ximera pair matched in
mstyle-ignored topology, even for failed cases; raw topology differed.
See A06. The hidden answer fixtures and separate checker added next
are unrun; no leakage or hidden-answer defect is claimed yet.

## Verified hidden-answer matrix

All six hidden-check unit tests passed (37 total). All ten documents
compiled and passed UA-2, and all ten bounded hidden checks passed.
Both visible controls exposed the text sentinel in pdftotext and mfrac/
msup in reachable MathML; the object-string sentinel was not detected
in either visible control. All eight hidden cases retained one Formula
and one math root but neither solution operation nor the sentinel in
extracted text or object strings. No tested evidence of solution exposure,
including flexible line and box. This does not certify PDF sanitization
or hidden-placeholder usability. Evidence: /tmp/xm-a11y-hidden.fvwQhnuQ.

Next increment adds image/alternative-text and simple table probes; they
have not yet been executed. No image or table defect is attributed yet.

## Verified image and table matrix

All six object checker unit tests passed (43 total). All nine PDFs
compiled and passed UA-2 and surrounding content/title semantic checks.
Native explicit graphicx alt, Ximera direct and wrapped explicit alt
passed Figure checks; xmalt-only produced one Figure with filename
probe-image.png as /Alt rather than the authored description.
Both decorative cases had no Figure. Native and Ximera explicit table
headers passed; native no-header negative control failed the header
assertion. See A07 and A08. Evidence: /tmp/xm-a11y-objects.gcVZKWOW.
The next nine TikZ/PGFPlots fixtures and three additional unit tests
have not been executed. No generated-graphics failure is attributed yet.

## Verified generated graphics

All nine object unit tests passed (46 total). All nine TikZ/PGFPlots PDFs
compiled, passed UA-2 and title/body checks. Explicit alt passed for
native and Ximera direct/wrapped TikZ, and native/wrapped PGFPlots.
Native no-alt and Ximera xmalt-only both had zero Figure; both decorative
cases had zero Figure as expected. See A07. New collection fixtures and
two semantic unit tests are not executed. No collection defect yet assigned.

## Verified collection isolation

All ten semantic checker unit tests passed (48 total). Native article
hierarchy, title-free Xourse inclusion, cover and ordinary contents
passed validation and their semantic checks. Default roles failed first
compile; exact error not yet examined. Fixture-local title diagnostic
passed validation, title and body checks but failed role hierarchy:
only H2 "1.1 Inner Topic", three role titles as P. See A09.
Evidence: /tmp/xm-a11y-collection.jCw5avIY.

## Collection titleps comparison and title correction candidate

Baseline collection error confirmed: automatic paragraph begin 11,
end 5. Titleps-only candidate 7729097 has identical collection statuses
and diagnostic heading results. New separate candidate bf0f2c0180ee4135cf5149788070349c6311b28a
changes only the six title formatting declarations in production
source/generated class, retaining existing signatures and semantic
processors. Tagged tests and functional/visual review not yet run.

## Verified committed title correction

Candidate bf0f2c0: all ten selected configurations compiled and passed
UA-2; eight passed semantic assertions and the two collection role
cases failed A09 identically. Core and both theorem fixtures passed
all 16 formula assertions; raw and normalized theorem/style topologies
were identical. This confirms the committed A01 correction alongside
A02, not a full accessibility or functional release gate.
Evidence: /tmp/xm-a11y-title-fixed.7Eip2tbM/results.

## Verified functional batch for A01/A02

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

## Verified combined candidate differential matrix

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

## Verified intermediate visual comparison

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

## Verified word-position review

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

## Verified full combined candidate corpus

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

## Verified grouped/native role mechanism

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

## Initial socket experiment failure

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

## Verified default and custom role socket wrappers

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

## Pretitle and forced multiline edge results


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

## Explicit in-paragraph newline result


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

## Native multiline extraction control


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

## Verified role navigation auxiliary record parity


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

## Verified named destination parity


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

## Default-depth semantic-only probe failure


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

## A09 patch trace and deferral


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

## Verified initial link and footnote semantics


Jason executed the three link/note probes at harness be840f8 against
the A01/A02 candidate bf0f2c0. All 11 semantic checker unit tests
passed. All three compiled and passed UA-2 and semantic assertions:
article-links-notes (4.15s), ximera-links-notes-native (5.09s),
ximera-links-notes-wrapper (4.98s). The tested external and internal
Link text, two tagged notes and ordered paragraph markers were
preserved, including the public named-link wrapper and automatic URL
footnote. No new defect identified by these narrow checks. This does
not verify actual annotation targets, full reading order, backlinks,
online output or all link variants. Historical execution pending.
Evidence: /tmp/xm-a11y-links-notes.LibgaVvU.

## Verified PDF link annotation parity


Jason executed the expanded object inspector at harness 9a444da on
the three retained link/note PDFs (compiled at be840f8 against bf0f2c0).
All ten object-inspector unit tests passed; all three object checks passed.
Identical reported annotations in all three PDFs: page 1 URI actions
28 0 R and 37 0 R to https://example.org/; GoTo actions 31 0 R to
footnote*.1, 40 0 R to footnote*.3, and 48 0 R to section.1.
All three internal destinations resolve, each of the five annotations
has exactly one reachable Link owner, and no inspection errors occurred.
This is positive evidence for the tested PDF link wrapper, not a full
ParentTree, label-to-annotation, backlink, geometry or AT audit.
No new defect. Historical and online comparisons remain separate.
Evidence: /tmp/xm-a11y-links-notes.LibgaVvU/objects.json.
Total verified Python unit tests across existing suites: 50.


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


### Verified native popover footnote behavior

Jason executed online-popover at harness db9fe2f on candidate bf0f2c0.
Both direct and baked builds compiled; both static reports passed 7/8
assertions, with A10 modern_image_label the sole failure.
Both native browser controls passed all 12 assertions. Both generated
pages passed 10/11; modern_computed_name alone failed (known A10).
The Footnote 1 trigger is a non-ignored named button, reachable by Tab.
Native popover state/visibility: initial closed/hidden, Enter open/visible,
Space closed/hidden, Enter reopened, Escape closed/hidden. Valid target
throughout; focus retained. Both disclosures also passed. No page errors.
MathJax CDN blocked as before. No new defect, no production change.
This tests the native Chromium popover path, not older-browser fallback,
positioning at all viewport sizes, or production runtime.
Evidence: /tmp/xm-a11y-popover.u7hs1ZsW/{html-semantics.json,browser.json}.
Direct SHA256 7abdb415503b5d85a17b27c681c57ef2f12910a8b1348ea47b7b9b4841bcf662;
baked bc78a64df9d63aa52aeaa8818deb32d6b10433a55dbeee20560c3e752098bad8;
native popover control e7818cb004dd3af02829530ad73ab7b457db503c514290b65f98b39e7577af1a.


### Online mathematics and response compiler contracts verified

Jason executed math-responses at harness 64b8e23 on candidate bf0f2c0.
Both direct and baked builds compiled and passed all seven compiler
assertions: unique IDs, multiple-choice, select-all, word-choice,
free-response, prompt order, and answer representation. Both emitted
multiple-choice problem3 (wrong, correct), select-all problem5
(correct, wrong, correct), word-choice word-choice7 (correct, wrong),
with matching authored choice text and order. Both retained deferred
\\answer {3}, and raw frac, sqrt and sum commands. Neither emitted
answer spans, MathML nodes, or native input/textarea/select/button
controls. Both reference the MathJax 3 tex-chtml-full.js CDN loader.
No duplicate IDs. The reported prompt offsets differ, but ordered
markers and the tested contracts agree. No compiler-level defect
identified by these assertions. Missing initialized controls is not
evidence of a product defect at this intermediate stage.
Evidence: /tmp/xm-a11y-math-online.QggzOa06.
Direct SHA256 b1d5b6bf37e3c1320eaa340e6b8039d3ab79092d8ebb5846d8fe57436dc73694;
baked SHA256 91258bcc98749479021819232885e803475b816fa0bb1e9fa1be9b80cd5f54ad.
Runtime accessibility, MathJax semantic rendering, and upstream
comparison remain unassessed. No production change.


### Matched upstream online mathematics/response comparison verified

Jason ran math-responses with harness 30c357f on upstream master
408f0563652036b79b73f1d6505a19a0eaab6fe3. Both builds compiled and
passed all seven compiler contract checks, matching both candidate
bf0f2c0 results. Same response IDs, choice text/order/correctness,
deferred answer command and raw frac/sqrt/sum commands. Neither
revision emits initialized native controls or MathML at this boundary.
All four generated documents use the same window.MathJax configuration
(tex.tags = "ams") and MathJax 3 tex-chtml-full.js CDN loader. Upstream
also references standalone.min.js; its removal is intentional in the
candidate. Both baked outputs contain math/tex preamble scripts;
contents differ consistent with refactoring, not proof of complete
runtime equivalence. No compiler regression identified by these tests.
Evidence: /tmp/xm-a11y-math-master.6Xkbrzek and
/tmp/xm-a11y-math-online.QggzOa06.
Master direct SHA256 454774c34a80872626bfabd331ad43db813145891b50e583c448034b7363c916;
baked af840282a5944ead7be75fda1b08790cfb60e69b4637779854035d7569f21293.

Maintainer scope clarification: the accessible answer-box component
is a separate project. Retain the compiler-to-runtime answer contract
checks, but do not recreate or comprehensively test that component
or grading/validation internals here. Ordinary mathematical rendering
and practical integration checks are in scope; defer difficult
runtime/component-specific investigations with explicit limitations.
Do not infer answer-box accessibility from compiler-level passes.
No production correction.


### Verified ordinary MathJax rendering parity

Jason installed the pinned npm mathjax@3.2.2 package and ran the
ordinary MathJax probe at harness 6755f8f. All five cases passed all
four assertions (20/20): native HTML MathJax control, upstream master
408f056 direct/baked and candidate bf0f2c0 direct/baked.
Ordinary expressions rendered as CHTML; assistive MathML contained
fraction, indexed radical and superscript elements, and summation
limits; no error nodes in the two ordinary expressions. The script
checks the runtime MathJax version and hashes of retained generated
HTML. No regression identified by these bounded checks.
Evidence: /tmp/xm-a11y-math-online.QggzOa06/mathjax.json.
Raw MathML, AX observations, asset hashes, later container errors
and browser versions are retained in JSON but were not printed in
the supplied console output. Do not assert that those observations
passed additional checks. The answer-box and production response
runtime were explicitly excluded. No production changes.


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


### Comprehensive historical PDF matrix — executed aggregate results

Jason ran the full matrix at harness 6af0d53, with 84 configurations
at each of six pinned revisions (504 case entries, including unsupported
cases). Evidence retained in persistent storage:
 /home/jason/sage-test/a11y-final-pdf.hBvYn26Z
Console log at the same path with -console.log suffix.
Matrix exit 2; all six runners and all 24 inspector reports present;
status_collection_error null. This is a completed evidence collection
with known failures/incomparabilities, not a passing suite.

| Revision | UA2 pass | Compile error | Unsupported | Expected negative | Sem pass/fail/expected defect/unavailable/unsupported | MathML pass/fail/unavailable/unsupported | Objects pass/fail | Hidden pass |
| --- | ---: | ---: | ---: | ---: | --- | --- | --- | ---: |
| older-baseline 52cf7ce | 65 | 7 | 11 | 1 | 44/2/1/7/11 | 13/10/2/2 | 17/4 | 10 |
| pre-styling c2ee200 | 65 | 7 | 11 | 1 | 44/2/1/7/11 | 13/10/2/2 | 17/4 | 10 |
| post-styling 0456d98 | 67 | 16 | 0 | 1 | 45/3/1/16/0 | 14/10/3/0 | 17/4 | 10 |
| integration 1b3da4c | 67 | 16 | 0 | 1 | 45/3/1/16/0 | 14/10/3/0 | 17/4 | 10 |
| upstream-master 408f056 | 67 | 16 | 0 | 1 | 45/3/1/16/0 | 14/10/3/0 | 17/4 | 10 |
| fixes-candidate bf0f2c0 | 82 | 1 | 0 | 1 | 56/7/1/1/0 | 17/10/0/0 | 17/4 | 10 |

All successfully compiled positive cases passed UA2; negative control
nonconformant as expected in every revision. The candidate has 15
fewer compile errors than the three immediate historical comparators,
and four more semantic fail statuses, with 15 fewer unavailable
semantic inspections. Must inspect case transitions before attributing
these differences to particular corrections or counting defects.
Equal failure counts do not establish identical failures. Distinguish
native controls, product cases, diagnostic interventions and
unsupported historical APIs. No newly confirmed defect from counts
alone. Do not rerun matrix; read retained status-matrix.tsv,
per-revision summaries, inspector reports, error logs and comparator
details for attribution. No production changes.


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


### Authored-document tagged PDF smoke gate — executed

Jason ran run-authored-pdf.py at harness 3b8a2b3 on pinned integration
1b3da4c and proposed fixes bf0f2c0 with pinned First Steps f27873f and
MAC1140 dafdea2 author sources. All three integration cases stopped
on LuaLaTeX pass 1 (exit 1); no validation result. All three proposed
fixes cases completed both passes (0,0) and passed strict PDF/UA-2
validation with no failed rules: first-activity, first-xourse, reasoning.
Only root DocumentMetadata was prepended in archived author sources.
No authored accessibility cleanup or production change. Exact
integration error signatures remain to be extracted before attributing
all three failures to A01. Evidence:
 /home/jason/sage-test/a11y-authored.OHFUb0jI/results/authored-pdf.json
and per-case PDF/log/XML/structure evidence. This is three actual
authored-document smoke checks, not a full textbook certification,
manual visual acceptance, or screen-reader assessment. Candidate
remains a proposal; no upstream merge or PR yet.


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
