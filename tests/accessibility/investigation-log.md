# Historical investigation log

The following is the original chronological development record. Paths and branch names are historical, not instructions to execute blindly. See [README](README.md) for current usage and [report](ACCESSIBILITY_REPORT.md) for final dispositions. The new master-targeted fixes branch is separate from this documentation/test PR.

# Accessibility regression development

This directory is an **opt-in, independent** regression project. It makes no
changes to Ximera's production classes or existing functional regression
suites. PDF/UA-2 validation is valuable but is not a complete accessibility
certification or an assistive-technology usability assessment.

## Starting revisions

The development branch `work/accessibility-regression` was created from
`1b3da4c87b536873d834086e483ebb484121a09f` in
`XronosUF/ximeraLatexDev`. Its Git tree matched the upstream
Comprehensive-Integration merge `6fe102b48d36f3a63808d0fdb9548ff737273472`
(tree SHA `cf4376dc39488a4362b41743707d5158e18418db`).

| Comparison point | Exact SHA |
| --- | --- |
| Earlier baseline (before #282/#283; optional) | `52cf7ceef6093c9d442d0084f8f2e29da7796db9` |
| Immediate first parent of styling PR #284 (after #283) | `c2ee20000f5ce1ca5dea2f12505fbeb54c6cd9c1` |
| After styling PR #284 | `0456d986d5563f53964eed89c9c2a70838075521` |
| Tested comprehensive integration | `1b3da4c87b536873d834086e483ebb484121a09f` |
| Accepted upstream comprehensive integration | `6fe102b48d36f3a63808d0fdb9548ff737273472` |

The earlier baseline was originally identified as pre-styling, but repository
history shows that it predates #282 and #283. Use the immediate first parent
of #284 to attribute changes to the styling PR alone. Keep the earlier
baseline as a separate optional comparison.

Use the **same fixture sources from this branch** against historical
checkouts. Record upstream master at its exact SHA when testing.

## Requirements and rationale

Python 3.10+ (standard library), LuaLaTeX and a sufficiently current LaTeX
tagging implementation, a complete Ximera TeX installation, and the veraPDF
CLI with PDF/UA-2 (`ua2`) support. TeX Live 2026 is preferred. The runner
does not install them or make them mandatory for existing functional tests.
Install veraPDF using https://docs.verapdf.org/install/ and add its executable
to PATH, or pass `--verapdf /absolute/path/to/verapdf`. Poppler's `pdfinfo`
(`sudo apt install poppler-utils` on Ubuntu) is optional and recommended
for structure and metadata evidence.

The LaTeX Project currently documents
`\DocumentMetadata{lang=en,pdfstandard=ua-2,tagging=on,tagging-setup={math/setup=mathml-SE}}`
placed before `\documentclass`. This uses LuaLaTeX math tagging. Do not
replace it with obsolete `testphase` defaults; inspect kernel-specific
compatibility empirically.

- LaTeX tagging guidance: https://tagging-project.latex-project.org/documentation/usage-instructions
- veraPDF validation: https://docs.verapdf.org/cli/validation/
- veraPDF help: https://docs.verapdf.org/cli/help/

Check prerequisites with:

    python3 tests/accessibility/test-pdf-tools.py
    lualatex --version
    verapdf --version
    verapdf -l

## First run

From the accessibility branch:

    python3 tests/accessibility/run-pdf.py --checkout . --output /tmp/xm-a11y-now

The output directory must not contain existing files. It retains the
exact fixture, styling override (if present), compilation logs, PDF,
recorder (.fls), veraPDF XML and stderr, and `summary.json`.

Original seven cases (six authored documents), plus the isolation probes below:
- `article-control`: standard LaTeX control including headings, lists,
  math, links, and a footnote, to isolate tagging-toolchain failures.
- `article-amsthm`: standard `amsthm` theorem/definition/proof control,
  isolating native package tagging from Ximera-specific wrappers.
- `article-untagged`: deliberately untagged PDF; expected nonconformance
  checks the negative path of the actual validator. Never a Ximera defect.
- `ximera-minimal`: class-level ordinary text, no title or theorem, to
  isolate general class/tagging interaction.
- `ximera-core`: Ximera problems, nested questions, sections, lists,
  math and footnotes.
- `ximera-theorem`: native theorem/definition/example/proof and problem
  semantics, addressing the amsthm-wrapper concern.
- `ximera-theorem-styled`: identical source input with representative
  PDF-only presentation overrides.

Compile without veraPDF for diagnostics only:

    python3 tests/accessibility/run-pdf.py --checkout . \
      --output /tmp/xm-a11y-compile --compile-only

All compile-only results are marked `not_validated`, never `pass`.
Missing tools cause explicit `dependency_missing` and a nonzero exit.
The validator's compliance status comes from the actual XML report **and**
its documented process exit code. The runner forces XML and UA-2 and
requests all failed checks (no truncation), validates batch totals, and
rejects incomplete, contradictory, wrong-profile or malformed reports.
The negative control must produce `expected_nonconformant`, not `pass`.
The styled case is explicitly `unsupported` before the style-hook API;
this is not a pass or a regression. Only applicable cases count toward
the runner's exit status. Dirty checkouts are rejected by default; use
`--allow-dirty` only for diagnostics (not comparable results). The runner
uses an isolated local TeX search path and user TEXMFHOME; dependencies
must be available in the system TeX installation. Recorder inputs and
style loading are checked. Shared external package hashes are compared.
If installed, `pdfinfo` captures document metadata, logical structure
and structure text in each case. These captures are diagnostic artifacts; run the independent fixture-specific semantic checker below for narrow assertions. No PDF postprocessing or raw-byte equality
is used to infer accessibility.

## Historical comparisons

The matrix runner creates detached worktrees at the exact known commits,
compiles all applicable fixtures at each, compares the summaries, and
retains worktrees, PDFs, logs, and detailed JSON comparisons. It never
switches the working branch or modifies the historical commits.

From the accessibility branch, after fetching the relevant commits:

    git fetch origin
    # Add the upstream remote only if it is not already configured:
    git remote add upstream https://github.com/XimeraProject/ximeraLatex.git
    git fetch upstream
    python3 tests/accessibility/run-pdf-matrix.py --output /tmp/xm-a11y-matrix

Add `--include-older` to compare the earlier pre-#282/#283 baseline, or
`--master-ref upstream/master` to include the fetched upstream master.
The matrix reports comparisons for pre/post styling, post/integration,
and default versus styled on both post-styling and integration.
Use a new output directory for every run. When finished, remove each
detached worktree with `git worktree remove /path/to/worktree` from the
repository; do not delete them before collecting the results.

For a manual comparison instead, from a clone with upstream commits fetched:

    git remote add upstream https://github.com/XimeraProject/ximeraLatex.git
    git fetch upstream
    git worktree add --detach /tmp/xm-a11y-before c2ee20000f5ce1ca5dea2f12505fbeb54c6cd9c1
    git worktree add --detach /tmp/xm-a11y-after 0456d986d5563f53964eed89c9c2a70838075521

(If `upstream` already exists, skip the add.) Use the *same testing
branch* to invoke the runner on each source tree:

    python3 tests/accessibility/run-pdf.py \
      --checkout /tmp/xm-a11y-before --output /tmp/xm-a11y-before-results
    python3 tests/accessibility/run-pdf.py \
      --checkout /tmp/xm-a11y-after --output /tmp/xm-a11y-after-results
    python3 tests/accessibility/compare-pdf.py \
      /tmp/xm-a11y-before-results/summary.json \
      /tmp/xm-a11y-after-results/summary.json \
      --output /tmp/xm-a11y-diff.json

For a default-versus-custom style comparison, use the same summary as
both arguments with `--style-pair`:

    python3 tests/accessibility/compare-pdf.py \
      /tmp/xm-a11y-after-results/summary.json \
      /tmp/xm-a11y-after-results/summary.json --style-pair

Comparison exit codes: 0 = matching observed failure identities and
contexts, 1 = observed differences (including improvements), 2 =
incomplete/incomparable results or failed basic positive/negative controls.
The matrix returns 2 for an incomplete comparison and 1 for observed
differences or any applicable nonconforming run. None of these codes alone
establishes a causal regression or certification. A runner exit code of
1 is not grounds to skip the comparison if validation XML exists:
nonconformance itself is a substantive baseline result. The comparator
classifies matching inherited/introduced/resolved failures and changes in
existing rule counts or contexts
without suppressing old defects. It rejects fixture or toolchain version
differences as incomparable.

**Important:** failures may change because of package revisions,
font selection, the LuaLaTeX kernel or input differences; compare
using the same installed toolchain. Matching a validator rule is not
proof that the semantic problem has identical context; inspect the
retained rule descriptions and affected contexts and PDF structure
before assigning responsibility.

## Current status and next phases

The initial corpus has now been exercised on the user's TeX Live 2026 and veraPDF 1.30.4 installation; see observed-findings.md. The expanded corpus and semantic checker require a fresh run.

The next PDF increment should extend the initial fixture-specific heading, metadata and tagged-body checks to math/MathML associations, reading order, alt text, footnotes, links, tables and Xourse hierarchy;
then add manual review checklists for semantics that machines cannot
reliably judge. The article/amsthm control, minimal Ximera control and
pre/post/style-pair comparisons are now present; execute and inspect them
before drawing conclusions about the wrappers. Investigate `titlesec`, title processing,
image capture, list formatting and author attribution similarly.

Then add HTML tests using direct TeX4ht and LuaXake-baked output,
Playwright/axe-core, keyboard/focus/zoom checks, details/summary
foldables, default inline footnotes and opt-in popover footnotes.
Production server JavaScript/CSS changes must be tested separately.
The optional answer collector and deferred online styling hooks
are deliberately out of scope.

Document every independently reproduced defect with an affected
source revision, minimal fixture, compiler/validator versions, exact
diagnostics, and a proposed implementation-layer fix. Do not alter
production code merely to make this new suite green.

## Audit checkpoint

The second development pass corrected the pre-styling comparison point,
added positive/negative/class-minimal controls, strict XML/batch/exit
checks, expanded dependency provenance, style-pair comparison, and a
historical matrix driver. The self-test corpus is synthetic but matches
the official veraPDF XML layout (including the object child element and
batch summary). Full execution on a current LuaLaTeX/veraPDF installation
is still required. Do not record these changes as observed accessibility
improvements.

Second-pass execution evidence (local audit environment, 2026-12-10):

- Copied run-pdf.py, compare-pdf.py and test-pdf-tools.py into an isolated
  local audit repository; verified each byte-for-byte against its Git blob SHA.
- Python 3.13.5: all eight unit tests passed, including malformed reports,
  controls, context normalization, comparison completeness and recorder paths.
- Actual LuaLaTeX (TeX Live 2025/dev) compile-only run of the untagged
  article fixture: both passes succeeded, status not_validated, and all
  four optional Poppler diagnostics were captured.
- Repeated the untagged compile with an explicitly nonexistent veraPDF
  executable: status dependency_missing, runner exit 1, no validation claim.
- These are runner smoke tests only; no live veraPDF result, tagged PDF/UA-2
  conformance result, or historical Ximera matrix result is available yet.

## Isolation and semantic checks (third increment)

New fixtures: article-headings, article-headings-titlesec,
article-headings-titleps, ximera-headings, ximera-title,
ximera-title-pretitle, ximera-theorem-no-title and its styled pair.
Minimal Ximera now supplies title metadata explicitly, without calling
maketitle. The title probes deliberately rely on automatic metadata.
The theorem isolation pair removes maketitle and section commands so a
title or heading defect cannot mask theorem/style behavior.

Run both unit suites and then the PDF runner and semantic checker:

    python3 tests/accessibility/test-pdf-tools.py
    python3 tests/accessibility/test-pdf-semantics.py
    out=$(mktemp -d /tmp/xm-a11y-third.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout . --output "$out"
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"

The original runner's exit status still reflects compilation and veraPDF;
the independent checker evaluates the retained, hashed pdfinfo outputs.
It checks expected H1/H2 text and hierarchy, XMP title and ordered
tagged paragraph markers. It deliberately recognizes the titlesec
article negative semantic control as expected_defect, not an accessible
pass. If the control changes, investigate the installed LaTeX version.
A failed compile or missing inspection is unavailable, not a semantic
failure or a pass. Exit codes: 0 all evaluated assertions met (including
the expected negative control), 1 observed semantic failure, 2 missing
evidence or changed control. A partial run covers only the selected
cases, not the full corpus. The check does not infer correct MathML,
theorem roles, reading order outside markers, or full conformance.
Poppler is required for this semantic check, but optional for the
validator runner. Keep stderr for manual investigation.

Run the same updated test harness against a separate clean checkout of
the dependency-only fix, without modifying historical checkouts:

    git fetch origin
    candidate=$(mktemp -d /tmp/xm-a11y-candidate.XXXXXXXX)
    git worktree add --detach "$candidate/source" 7729097436d766d237522f92dd286489b4ad0f2d
    python3 tests/accessibility/run-pdf.py --checkout "$candidate/source" --output "$candidate/results"
    python3 tests/accessibility/check-pdf-semantics.py "$candidate/results/summary.json" --output "$candidate/results/semantics.json"

The baseline is expected to fail headings and title compilation; the
dependency-only candidate should restore ordinary headings but still
fail title compilation. Compare per-case semantics.json and the
validation comparator separately. Do not compare these summaries to the
earlier fixture revision. The older audit checkpoint above is historical.

## MathML structure inspection (fourth increment)

Requires qpdf with JSON v2 support (user has 12.3.2). No Python packages
are required. The checker reads the reachable PDF structure tree, resolves
indirect objects and verifies namespace and Formula-to-math relationships,
operation child counts, marked-content references, and ordered topology.
It retains raw qpdf JSON, stderr, PDF hashes and a JSON assessment.
It does not decode glyphs, validate full MathML, test page/MCID mappings,
or certify assistive-technology usability. A qpdf warning/failed inspection
is unavailable, not a pass. A comparison of identical theorem fixtures
with/without styling ignores only mstyle wrappers for topology; the raw
topology remains available. Differences between matched article and Ximera
are marked review, not automatically classified as Ximera defects.

First, test the Python implementation and use previously generated PDFs:

    python3 tests/accessibility/test-pdf-mathml.py
    python3 tests/accessibility/check-pdf-mathml.py /tmp/xm-a11y-third.dIooqQq5/summary.json --output /tmp/xm-a11y-third.dIooqQq5/mathml.json

Existing title compilation failures remain unavailable. Then run the two new
matched fixtures (same ordinary AMS mathematics body, no title/heading):

    out=$(mktemp -d /tmp/xm-a11y-mathml.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout . --output "$out" --case article-mathml --case ximera-mathml
    python3 tests/accessibility/check-pdf-mathml.py "$out/summary.json" --output "$out/mathml.json"

These nine-formula fixtures exercise superscript, subscript, fraction,
square root, indexed radical, sum, limit, integral and a 2x2 matrix. Expected
operation tags are hypotheses to verify on the installed tagging toolchain;
a native-control failure needs investigation before blaming Ximera.
The full PDF runner now has 17 configurations. The checker may be run
against earlier schema-2 summaries with PDF hashes; comparisons between
different fixture versions are not valid historical regression comparisons.
Exit 0 = assessed assertions met, 1 = failed assertion or review difference,
2 = unavailable evidence. See observed-findings.md for actual results.

## Defect attribution

See [defect-register.md](defect-register.md) for stable identifiers,
reproductions, observed evidence, attribution categories and mitigation
status. Known native limitations and inherited Ximera defects remain
active failures in the underlying tests; the register is not a waiver.
Compare matched native controls before attributing new failures. Keep
observed-findings.md as a chronological record of experiments.

## Native indexed radical mitigation controls

A04 is now reproduced and mitigated in standard LaTeX: both Unicode math
packages produced proper mroot structure for the two indexed radicals,
where traditional AMS produced ten math roots. Six permanent fixtures
use the same three radical expressions, differing only in class and
math package selection. The traditional cases remain failing controls,
not exemptions. The checker retains all observed roots and tag counts
even on failure, checks exactly one correct radical tag, and compares
article/Ximera topology within each configuration. It does not check
symbol content. No default math package changes are made.

    python3 tests/accessibility/test-pdf-mathml.py
    out=$(mktemp -d /tmp/xm-a11y-radical-matrix.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout . --output "$out" \
        --case article-radicals-traditional --case article-radicals-unicode-math --case article-radicals-lua-unicode-math \
        --case ximera-radicals-traditional --case ximera-radicals-unicode-math --case ximera-radicals-lua-unicode-math
    python3 tests/accessibility/check-pdf-mathml.py "$out/summary.json" --output "$out/mathml.json"

Full corpus: 23 configurations. Optional Unicode packages must be
installed to execute their fixtures; a missing package is not a native
accessibility failure. The new Ximera fixtures test author-level package
opt-in only, not existing course or font compatibility. All assertions
remain active; inspect per-case results even if the overall command exits
nonzero due to known failures. Record any new mismatch in defect-register.md.

## Nested problem and visible answer mathematics

The six radical configurations were verified on the user's TeX Live 2026
installation. Both Unicode packages worked when explicitly loaded in a
Ximera preamble; traditional AMS retains the known A04 failure. No class
default is changed. Use only one Unicode package at a time.

Six additional fixtures pair ordinary visible default answer rendering
with direct math inside identical problem/question environments under each
of the three package configurations. They test superscript, fraction,
square root, indexed radical, subscript and a display integral. The qpdf
checker additionally asserts Formula list-body depths [1,1,2,2,2,0],
checks mathematical operations, and compares complete style-ignored ordered
tag topology for each direct/answer pair if both pass. The semantic checker
checks the three body markers and XMP title. This is not a test of hidden,
given, boxed or flexible-width answers, Sage, HTML, or symbol fidelity.
Traditional indexed radical failures are expected but not suppressed.

    python3 tests/accessibility/test-pdf-mathml.py
    out=$(mktemp -d /tmp/xm-a11y-problem-math.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout . --output "$out" \
        --case ximera-problem-math-plain-traditional --case ximera-problem-math-answer-traditional \
        --case ximera-problem-math-plain-unicode-math --case ximera-problem-math-answer-unicode-math \
        --case ximera-problem-math-plain-lua-unicode-math --case ximera-problem-math-answer-lua-unicode-math
    python3 tests/accessibility/check-pdf-mathml.py "$out/summary.json" --output "$out/mathml.json"
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"

Full corpus: 29 PDF configurations and 29 Python unit tests across three
suites. The new probes test current default visible answer rendering,
without title or heading commands. If the direct and answer pair diverges,
inspect raw topology and actual source before assigning attribution.

## Visible answer presentation controls

Six new fixtures compare Ximera's plain, boxed and default decorated
given answers against native LaTeX equivalents of the actual renderer
definitions in src/answer.dtx. All use lua-unicode-math (one verified
indexed-radical mitigation) and the same three mathematical expressions.
The checker expects three formulas, preserves all topology, checks the
three operations and requires a script/under operation for the given
annotation; this is an initial structural expectation, not a full
semantic proof for boxes or labels. If a native control also fails,
investigate before attributing the problem to Ximera. The checker now
compares failed but available cases too; matching failures remain
failures (exit 1), while missing evidence is unavailable (exit 2).
Hidden answers need separate expectations: their mathematical solution
must not be required to appear in the accessible output.

    python3 tests/accessibility/test-pdf-mathml.py
    out=$(mktemp -d /tmp/xm-a11y-answer-renderers.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout . --output "$out" \
        --case article-answer-renderer-plain --case article-answer-renderer-boxed --case article-answer-renderer-given \
        --case ximera-answer-renderer-plain --case ximera-answer-renderer-boxed --case ximera-answer-renderer-given
    python3 tests/accessibility/check-pdf-mathml.py "$out/summary.json" --output "$out/mathml.json"
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"

Full corpus: 35 PDF configurations and 31 Python unit tests. The new
cases are not yet executed. They do not test hidden or flexible-width
answers, un-decorated given answers, Sage, or assistive technology.

## Hidden-answer isolation

The verified visible boxed and given-answer multiple-root anomaly is A06.
The next ten fixtures compare native and Ximera versions of ordinary
visible, dotted, fixed-line, flexible-line and flexible-box answer
rendering with identical mathematical solution content. All use
lua-unicode-math. Ximera hidden cases use the handout option and the
selected handoutAnswerFormat, while native cases use equivalent macros
from src/answer.dtx. A unique solution-only text sentinel and distinctive
fraction/superscript topology allow bounded leakage checks. A hidden
placeholder may legitimately have no math root; do not require hidden
solution mathematics to appear. The separate checker checks pdftotext,
non-stream qpdf object strings and reachable MathML tags, plus surrounding
text markers and multiple-root diagnostics. A visible positive control
for the same class is required before a hidden case may pass.

    python3 tests/accessibility/test-pdf-hidden.py
    out=$(mktemp -d /tmp/xm-a11y-hidden.XXXXXXXX)
    cases=()
    for cls in article ximera; do
        for kind in visible dots line flexline flexbox; do
            cases+=(--case "$cls-hidden-answer-$kind")
        done
    done
    python3 tests/accessibility/run-pdf.py --checkout . --output "$out" "${cases[@]}"
    python3 tests/accessibility/check-pdf-hidden.py "$out/summary.json" --output "$out/hidden.json"

This is not a complete PDF sanitization, content-stream or glyph/MCID
audit. No absence-of-leakage guarantee is made: encoded/fragmented text,
unused streams and non-text content may require separate inspection.
A retained operation without rendered text is a structural finding,
not proof that a student can recover the solution. Blank-placeholder
usability and screen-reader behavior remain separate manual checks.
Exit 0 = assessed assertions met, 1 = observed failure, 2 = unavailable.
Full corpus: 45 PDF configurations and 37 Python unit tests. New probes
and six synthetic tests still require execution.

## Image and simple table structure

Nine new fixtures isolate native graphicx alt, Ximera direct and wrapped
native alt, Ximera printed xmalt alone, native and wrapped decorative
artifacts, and native/Ximera simple tables with one header row plus a
native no-header negative control. The runner generates the same 16x8
RGB image for every graphic fixture using Python stdlib, recording its
hash. It is two adjacent colored squares; no external asset needed.
Native syntax follows the LaTeX Tagging Project usage instructions
(https://latex3.github.io/tagging-project/documentation/usage-instructions).
The checker requires the exact authored description on a reachable
Figure /Alt, not elsewhere as printed text, and a marked-content reference.
For artifacts it checks absence of Figure only (not actual artifact
marking in the content stream). For simple tables it checks one Table,
three TRs and two THs followed by two rows of two TDs, accepting optional
row groups. Header Scope/Headers attributes, cell text, content-stream
associations and assistive-technology behavior need further inspection.
The no-header control remains a failure, not a pass. The xmalt-only
fixture may fail UA-2 or semantic checks; attribution awaits evidence.

    python3 tests/accessibility/test-pdf-objects.py
    out=$(mktemp -d /tmp/xm-a11y-objects.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout . --output "$out" \
        --case article-image-alt --case ximera-image-alt-direct \
        --case ximera-image-alt-wrapped --case ximera-image-xmalt-only \
        --case article-image-artifact --case ximera-image-artifact \
        --case article-table-headers --case article-table-noheaders --case ximera-table-headers
    python3 tests/accessibility/check-pdf-objects.py "$out/summary.json" --output "$out/objects.json"
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"

Full corpus: 54 PDF configurations, 43 Python unit tests. New fixtures
and unit tests await execution. No production changes.

## Generated graphic structure

Nine fixtures test TikZ and PGFPlots with the native alt/artifact keys
documented at https://latex3.github.io/tagging-project/documentation/usage-instructions.html.
Native and direct/wrapped Ximera line diagrams use identical drawing code.
The no-alt and xmalt-only line diagrams are negative controls for the
authored Figure description. Decorative controls check absence of Figure
(not actual artifact content-stream marking). PGFPlots uses a parabola
with mathematical axis labels and an explicit alternative description.
All cases keep title rendering and ordinary sectioning out of the probe.

    python3 tests/accessibility/test-pdf-objects.py
    out=$(mktemp -d /tmp/xm-a11y-drawing.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout . --output "$out" \
        --case article-tikz-alt --case article-tikz-noalt \
        --case ximera-tikz-alt-direct --case ximera-tikz-alt-wrapped \
        --case ximera-tikz-xmalt-only --case article-tikz-artifact \
        --case ximera-tikz-artifact --case article-pgfplots-alt \
        --case ximera-pgfplots-alt-wrapped
    python3 tests/accessibility/check-pdf-objects.py "$out/summary.json" --output "$out/objects.json"
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"

A07 documents the verified imported-image semantic gap and mitigation;
A08 documents the data-table authoring requirement. Generated graphics
have not yet been tested. Full corpus: 63 PDF configurations and 46
Python unit tests. No production changes.

## Xourse collection isolation

Six new configurations separate a native article hierarchy control,
title-free Xourse activity inclusion, collection cover, table of contents
with ordinary section headings, default chapter/section/practice role
rendering, and the latter with fixture-local raggedright title overrides
to isolate known A01. The diagnostic case does not modify the checkout,
does not fix title semantics, and is not a production correction.
The runner copies and hashes the five included activity fixtures and
verifies selected xourse.cls as well as ximera.cls and required children
through the recorder. Metadata is explicit to isolate structure.

For this no-part fixture the proposed heading hierarchy is chapter H1,
section H2, internal topic H3, and practice H2, with nested Sect
containers. This is a fixture-level desired semantic design, not a
claim of a mandatory universal book hierarchy or existing role contract.
The contents probe checks TOC/TOCI labels in order, not link destinations.
The cover probe checks compilation, metadata and following body marker;
it does not demand a specific cover-title tag. Separate checks for
parts, cover text, book metadata propagation and links remain to be added.

    python3 tests/accessibility/test-pdf-semantics.py
    out=$(mktemp -d /tmp/xm-a11y-collection.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout . --output "$out" \
        --case article-collection-hierarchy --case xourse-inclusion \
        --case xourse-cover --case xourse-toc --case xourse-roles \
        --case xourse-roles-title-diagnostic
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"

Full corpus: 69 PDF configurations, 48 Python unit tests. New collection
cases and two tests await execution. Compare the same harness against
the separate titleps candidate if ordinary heading behavior differs.
No production code changes.

### Collection follow-up

The initial six collection cases have now been run. All except the
default role case compiled and passed UA-2. The diagnostic case failed
the role hierarchy assertion, as documented in A09. To distinguish
ordinary heading dependency behavior from the custom title mechanisms,
run the same harness against the existing titleps-only candidate:

    git fetch origin
    candidate=$(mktemp -d /tmp/xm-a11y-collection-candidate.XXXXXXXX)
    git worktree add --detach "$candidate/source" 7729097436d766d237522f92dd286489b4ad0f2d
    python3 tests/accessibility/run-pdf.py --checkout "$candidate/source" --output "$candidate/results" \
        --case article-collection-hierarchy --case xourse-inclusion \
        --case xourse-cover --case xourse-toc --case xourse-roles \
        --case xourse-roles-title-diagnostic
    python3 tests/accessibility/check-pdf-semantics.py "$candidate/results/summary.json" --output "$candidate/results/semantics.json"

This compares identical fixture sources but is not a production title
correction. Keep the default failing title case and report the actual
compile error. Historical source evidence for role rendering is already
recorded; historical tagged execution with a carefully identified
workaround is still pending.

### A01 title correction candidate

The separate accessibility-fixes candidate bf0f2c0180ee4135cf5149788070349c6311b28a
contains the titleps correction and six scoped raggedright replacements.
Use this branch's runner and fixtures against a detached candidate
checkout, retaining the original baseline branch:

    git fetch origin
    candidate=$(mktemp -d /tmp/xm-a11y-title-fixed.XXXXXXXX)
    git worktree add --detach "$candidate/source" bf0f2c0180ee4135cf5149788070349c6311b28a
    python3 tests/accessibility/run-pdf.py --checkout "$candidate/source" --output "$candidate/results" \
        --case ximera-title --case ximera-title-pretitle --case ximera-core \
        --case ximera-theorem --case ximera-theorem-styled \
        --case ximera-headings --case xourse-cover --case xourse-toc \
        --case xourse-roles --case xourse-roles-title-diagnostic
    python3 tests/accessibility/check-pdf-semantics.py "$candidate/results/summary.json" --output "$candidate/results/semantics.json"
    python3 tests/accessibility/check-pdf-mathml.py "$candidate/results/summary.json" --output "$candidate/results/mathml.json"

Role hierarchy may still fail (A09). Treat remaining assertion failures
as evidence requiring diagnosis, not automatically as regressions.
After targeted tests run the complete existing functional regression
suites, docstrip verification and visual comparison. No upstream merge.

### Functional release gates for the combined candidate

The targeted tagged execution above is verified. The candidate's
existing regression runner registers 29 candidate suites, 17 of which
are selected by its default profile. Use explicit --all-candidate for
full acceptance coverage (including docstrip); do not confuse the
default profile with full execution. Compare against the integration
production baseline on the same toolchain. Existing candidate suites
can contain intermediate-baseline assumptions; investigate failures
rather than disabling assertions.

    (
        cd /tmp/xm-a11y-title-fixed.7Eip2tbM/source
        git rev-parse HEAD
        bash tests/regression/run-regression-batch.sh --all-candidate
    )

The batch retains a manifest, per-suite logs and option matrix.
A separate real LuaXake CFG bake is also an existing release gate when
the required tools are installed. Untagged PDF layout comparison should
use separate baseline/candidate matrices; differences in spacing are
possible and require review, not blanket normalization. No release or
upstream merge authorized.

### Verified functional batch and differential output gate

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

Reuse the completed candidate matrix. Generate a fresh baseline matrix
at the direct pre-fix commit using the same local toolchain and fixture
sources. Do not compare outputs built with different TeX/font versions.
The existing strict comparator reports PDF page-raster and extracted
text differences, HTML token differences and relevant sidecar hashes.
It returns nonzero for any difference, which is a review signal rather
than automatically an accessibility regression. Do not enable historical
migration allowances for these two corrections.

    git fetch origin
    visual=$(mktemp -d /tmp/xm-a11y-visual.XXXXXXXX)
    git worktree add --detach "$visual/baseline" 12bfeb05c4b3d6f66ec3ea7d003d1d102e644ace
    (
        cd "$visual/baseline"
        env -u XM_MATRIX_CASES XM_MATRIX_KEEP_GOING=1 bash tests/regression/run-option-matrix.sh "$visual/baseline-matrix"
    )
    python3 tests/regression/compare-matrix.py \
        "$visual/baseline-matrix" \
        /tmp/ximera-regression-batch.BO62TnNF/matrix \
        > "$visual/comparison.txt" 2>&1
    cat "$visual/comparison.txt"
    echo "Review files: $visual"

If needed, use the intermediate titleps-only commit 7729097 to distinguish
the dependency substitution from the title-alignment correction. Review
actual pages and content before deciding whether spacing needs adjustment.

### Differential matrix results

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

### Isolate book raster differences

Reuse both existing matrices. Build only the four differing book cases
at the intermediate titleps-only commit, using the same toolchain.
Compare each pair without migration allowances. Inspect actual changed
pages before accepting layout changes. No production changes are needed
for this diagnostic.

    visual=/tmp/xm-a11y-visual.0VDew6JK
    candidate=/tmp/ximera-regression-batch.BO62TnNF/matrix
    intermediate=$(mktemp -d "$visual/titleps-only.XXXXXXXX")
    git fetch origin
    git worktree add --detach "$intermediate/source" 7729097436d766d237522f92dd286489b4ad0f2d
    (
        cd "$intermediate/source"
        XM_MATRIX_CASES="book-default book-handout book-nonewpage book-notoc" XM_MATRIX_KEEP_GOING=1 bash tests/regression/run-option-matrix.sh "$intermediate/matrix"
    )
    cases=(book-default book-handout book-nonewpage book-notoc)
    python3 tests/regression/compare-matrix.py "$visual/baseline-matrix" "$intermediate/matrix" --cases "${cases[@]}" > "$intermediate/baseline-to-titleps.txt" 2>&1
    python3 tests/regression/compare-matrix.py "$intermediate/matrix" "$candidate" --cases "${cases[@]}" > "$intermediate/titleps-to-combined.txt" 2>&1
    cat "$intermediate/baseline-to-titleps.txt"
    cat "$intermediate/titleps-to-combined.txt"
    echo "Review files: $intermediate"

A nonzero comparator exit is expected when differences exist. Check
for successful compilation and valid comparison before attributing
changes. The four-case intermediate run isolates reported final
differences; it does not exclude intermediate differences that cancel
in the other 21 cases.

### Isolated comparison results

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

### Position diagnostics for isolated page differences

Use the existing three matrices; no further compilation is needed.
The diagnostic script reports exact extracted word-sequence edits and
groups corresponding words by differences in their bounding boxes
(rounded to 0.01 PDF points). Positive y means downward movement
in the extraction coordinate system. This supplements, rather than
replaces, inspection of the actual PDF pages and raster differences.

    visual=/tmp/xm-a11y-visual.0VDew6JK
    middle="$visual/titleps-only.r8ubTh4K/matrix"
    candidate=/tmp/ximera-regression-batch.BO62TnNF/matrix
    python3 tests/accessibility/review-matrix-positions.py "$visual/baseline-matrix" "$middle" book-default:2 book-handout:2 book-nonewpage:2
    python3 tests/accessibility/review-matrix-positions.py "$middle" "$candidate" book-default:6 book-nonewpage:3,5 book-notoc:5

The script has not yet been executed on these PDFs. Review actual
pages if the reported shifts do not account for the raster difference,
or if a shift suggests undesirable spacing. Do not infer that a
matching word sequence excludes non-text visual differences.

### Word-position results and next candidate gate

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

The next useful accessibility test is a complete run of the current
69-case corpus against the exact combined candidate, with all five
inspection suites. The negative controls and known failures remain
active, and nonzero exits need review. Reuse the existing detached
candidate checkout only if it is still clean and at the exact SHA.

    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    git -C "$candidate" rev-parse HEAD
    git -C "$candidate" status --short
    full=$(mktemp -d /tmp/xm-a11y-combined-full.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout "$candidate" --output "$full"
    python3 tests/accessibility/check-pdf-semantics.py "$full/summary.json" --output "$full/semantics.json"
    python3 tests/accessibility/check-pdf-mathml.py "$full/summary.json" --output "$full/mathml.json"
    python3 tests/accessibility/check-pdf-objects.py "$full/summary.json" --output "$full/objects.json"
    python3 tests/accessibility/check-pdf-hidden.py "$full/summary.json" --output "$full/hidden.json"
    echo "Full results: $full"

A full run includes known nonpassing cases; it is not expected to
return a zero exit for every checker. Review actual statuses and
evidence against the defect register. Do not modify candidate
production code or suppress assertions merely to obtain a green run.

### Full candidate checkpoint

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

### Next A09 mechanism probes and progress reporting

Runner now prints each case and phase with flush=True, records elapsed
wall-clock seconds in case records, and reports final case status even
for early exits. The existing final summary is retained. The harness
revision/hash changes: rerun with the same harness for strict comparisons.
No production change or claim of improved runtime. New runner behavior
has not been executed locally.

Two additional cases isolate whether native starred headings can retain
semantic hierarchy across grouped activity inclusions. The article
control mimics grouping. The Xourse diagnostic replaces chapter and
section visual renderers with saved native starred heading commands
and maps the internal section to the saved native third-level command.
It retains collection processors and checks chapter/section counters.
This is a test of the heading mechanism, not a proposed production
replacement for style hooks, numbering, anchors, ToC or layout.
Use the already verified A01/A02 candidate, not the unfixed baseline.
The normal default role fixture remains a negative comparison.

    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    out=$(mktemp -d /tmp/xm-a11y-role-mechanism.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout "$candidate" --output "$out" \
        --case article-collection-hierarchy --case article-collection-grouped \
        --case xourse-roles --case xourse-roles-native-headings
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"

No claim that the new probes pass, or that using native starred
headings as-is is an acceptable production implementation. Full
corpus now 71 PDF configurations, 48 previously verified Python tests.

### Verified native role mechanism and socket isolation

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

The next two experimental fixtures wrap the existing ordinary and
practice dispatchers with native section tagging sockets rather than
replace the visual renderers. One retains default title formatting;
one overrides chapter, section and practice presentation with different
alignment/font commands and no tagging calls. Both reuse the previously
verified native third-level remapping for the internal topic. They
assert the same desired hierarchy, body markers, and counters.
The socket calls follow the latex-lab-sec implementation of custom
display headings: sec/end, sec/begin, sec/title/begin, sec/title/end.
The title-begin argument contract varies between versions; a fixture-only
private-name check selects the older two-argument or newer three-argument
implementation and explicitly errors for unknown versions. Source:
https://tug.ctan.org/macros/latex2e/required/latex-lab/latex-lab-sec.pdf
This is an exploratory compatibility test, not a stable public API
commitment. Grouping, anchor/structure destinations, native section
numbering, part-level policy, and arbitrary formatter behavior need
further verification. No production modifications.

    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    out=$(mktemp -d /tmp/xm-a11y-role-sockets.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout "$candidate" --output "$out" \
        --case xourse-roles --case xourse-roles-native-headings \
        --case xourse-roles-tagging-default --case xourse-roles-tagging-styled
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"

If the socket experiments fail, retain their exact error or semantic
evidence and inspect the installed latex-lab-testphase-sec.sty definitions
before changing the experiment. Full corpus now 73 PDF configurations,
48 previously verified unit tests. Two new configurations unexecuted.

### Socket diagnostic revision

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

Repeat the preceding four-case command with a new output directory.
The current fixtures supersede the original title/begin version. Keep
all prior evidence. The full corpus remains 73 configurations.

### Verified socket wrapper and title edge cases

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

Two new cases use actual optional title pretitles on three separately
authored included activities. The first retains default visual hooks;
the second uses custom alignment/font and a forced line break between
the displayed number and title, within one paragraph. Both retain the
verified socket wrapper, counter assertions and expected H1/H2/H3/H2
hierarchy. Require the three pretitle markers in the ordinary paragraph
body-marker sequence and actual recorder resolution of the three new
child files. The multiline case is not a multi-paragraph title.
No production change. These two probes are unexecuted; the corpus now
has 75 configurations and 48 previously verified Python unit tests.

    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    out=$(mktemp -d /tmp/xm-a11y-role-edge.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout "$candidate" --output "$out" \
        --case xourse-roles-tagging-pretitles --case xourse-roles-tagging-multiline
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"

If these pass, investigate navigation and preservation of native
nested counter/label behavior before deciding on the production
interface and part/standalone/ordinary-activity heading policies.


### Supplementary real-document acceptance gate (Bart, 2026-12-11)

In addition to the project's own regression and accessibility checks, Jason
reports Bart confirmed a practical PDF compatibility gate: Ximera User
Manual with its existing visual design preserved as closely as possible;
First Steps main aFirstXourse.tex with no options and separately with
handout; and First Steps aFirstFolder/aFirstActivity.tex standalone with
no options. Compare each against a pinned baseline using the same
toolchain and investigate significant deviations. The full criterion and
prior Comprehensive-Integration evidence are recorded in
[the rewrite branch regression plan](https://github.com/XronosUF/ximeraLatexDev/blob/work/feature-and-styling-refactor/REGRESSION_TEST_PLAN.md#maintainer-confirmed-real-document-pdf-acceptance-gate--2026-12-11).
The earlier results do not certify the accessibility-fixes candidate;
rerun the real-document gate before recommending a substantive update.
Jason subsequently confirmed that Bart personally reviewed and accepted
all three required First Steps PDFs from Comprehensive-Integration
6fe102b48d36f3a63808d0fdb9548ff737273472. All three are COMPLETE for that
revision, as is the earlier manual comparison. Do not reopen that gate
for the same candidate merely because automated handout comparison
results or the precise standalone first-page difference were not
recorded. This is maintainer visual acceptance, not a new automated
comparison or an accessibility result. Rerun for substantive future
candidates when ready.


### Approved scope clarification — 2026-12-11

The suite is developed incrementally: create fixtures, execute, isolate
failures with native controls, investigate corrections, and expand coverage.
The full 69-case candidate run is a verified checkpoint, not completion of
all intended accessibility coverage. Continue the remaining automated PDF,
historical baseline, real-course and HTML accessibility goals, including
A09 and the planned link, footnote, reading-order and keyboard/focus checks.
Jason explicitly excludes manual assistive-technology/screen-reader testing
from this project. Only revisit assistive-technology-specific tests if a
reliable automated method can be established. Automated accessibility-tree,
semantic and behavioral checks remain in scope. This clarification
supersedes earlier references to planned manual assistive-technology tests;
do not assign them to Jason or make them a completion prerequisite. Record
limitations honestly: automated checks do not prove screen-reader usability
or complete accessibility certification. No production or test code changes.


### Approved incremental testing policy — 2026-12-11

Jason directs that full-suite reruns are deferred during ongoing
fixture development and isolated bug correction. Run only relevant
new/changed fixtures, matched native controls, and focused tests
directly affected by a proposed fix. Record each defect, evidence,
attribution, disposition and any selected correction; do not require
every discovered limitation to be fixed. Once the intended coverage,
defect inventory and chosen corrections are complete, run a comprehensive
final pass on the exact final candidate: all applicable accessibility
fixtures/inspectors, historical baseline comparisons with the same
harness and toolchain, functional PDF/HTML regressions, generated-file
checks, and real-document acceptance gate. Investigate any final failures,
apply focused corrections and reverify the final product. Do not
schedule repeated full suites after every isolated fix. Manual AT
testing remains excluded; known negative controls and defects remain
visible, not waived.

### A09 edge results and next focused probe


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

Full corpus now 76 configurations; the new probe is not yet executed.
Run only the new matched probe against the existing clean candidate:

    git pull --ff-only
    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    out=$(mktemp -d /tmp/xm-a11y-role-newline.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout "$candidate" --output "$out" --case xourse-roles-tagging-newline
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"

No production changes. If it passes, evaluate the actual one-heading
contract for custom formatting and preserve navigation and counter
behavior; if not, inspect the actual PDF structure and socket behavior.
Do not weaken the heading count assertion.

### A09 — Single-paragraph multiline result and native control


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

Full corpus now 77 configurations. Run only the new control on the
same candidate/toolchain; retain the previously executed Xourse result
as diagnostic evidence (not a strict cross-harness matrix comparison).

    git pull --ff-only
    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    out=$(mktemp -d /tmp/xm-a11y-native-newline.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout "$candidate" --output "$out" --case article-collection-newline
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"

The control is unexecuted. If it reproduces concatenation, record
that shared limitation and continue A09's navigation/counter checks
without requiring a native text-extraction fix. If not, inspect the
raw structure-text output and relevant marked content before assigning
responsibility. Do not rerun the full suite at this stage.


### A09 — Matched navigation/counter diagnostic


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

Add two matched Xourse probes with identical labelled child activities,
ordinary references and hyperlinks. The baseline uses unchanged role
processing. The tagged diagnostic uses the verified socket wrapper
and changes only the inner @startsection level from 2 to 3, retaining
the existing subsection counter/name and style. Both explicitly set
secnumdepth=3 to avoid the numbering threshold confounding this test.
Both suppress the visible ToC to isolate heading assertions; inspect
the aux contents records, label records and bookmark output (if present).
This is a diagnostic, not a proposed default-depth change or proof of
preserved navigation. The exact baseline label values may themselves
be defective; matching them is not proof of correct destinations.
No production code or existing fixtures changed. Corpus 79 cases.

    git pull --ff-only
    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    out=$(mktemp -d /tmp/xm-a11y-role-nav.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout "$candidate" --output "$out" --case xourse-roles-navigation-baseline --case xourse-roles-navigation-tagged
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"
    for case in xourse-roles-navigation-baseline xourse-roles-navigation-tagged; do
        echo "===== $case ====="
        grep -E 'newlabel|contentsline' "$out/$case/probe.aux"
        if test -f "$out/$case/probe.out"; then cat "$out/$case/probe.out"; fi
    done

These probes are unexecuted. Expect baseline heading failure; assess
the tagged hierarchy and compare label and contents records before
deciding whether a semantic-only level mapping is necessary. Separate
actual destination geometry, default-depth behavior and full ToC
testing remain unverified. Run only these two cases.


### A09 — Navigation parity verified; isolate semantic-only level mapping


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

Next use the existing artifacts, without compilation. Compare named
destination coordinates with Poppler, inspect warnings, and inspect the
actual installed kernel section implementation before choosing how to
preserve the legacy native heading level for numbering while supplying
a distinct semantic level to tagging. Avoid globally changing
secnumdepth or silently changing the counter name. The earlier
@startsection level-3 experiment changes both semantic and native
numbering depth. The goal is semantic-only remapping, not a new
numbering policy. Use the exact installed kernel source rather than
assuming private socket contracts from a different TeX Live version.

    out=/tmp/xm-a11y-role-nav.28iLat6b
    for kind in baseline tagged; do
        d="$out/xourse-roles-navigation-$kind"
        pdfinfo -dests "$d/probe.pdf" > "$d/destinations.txt"
        echo "===== $kind destinations ====="
        cat "$d/destinations.txt"
        echo "===== $kind relevant log warnings ====="
        grep -Ei 'duplicate|destination|undefined references|Rerun to get cross-references' "$d/probe.log" || true
    done
    diff -u "$out/xourse-roles-navigation-baseline/destinations.txt" "$out/xourse-roles-navigation-tagged/destinations.txt" || true
    sec=$(kpsewhich latex-lab-testphase-sec.sty)
    echo "===== $sec ====="
    grep -n -E '@startsection|@sect|@ssect|sec/(begin|end|title/init)' "$sec"

No new fixtures or full rerun for this checkpoint. Use the actual
destination and kernel evidence to select the next narrow test.


### A09 — Default-depth semantic-only diagnostic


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

Two matched new cases retain the actual default secnumdepth=2 (asserted),
the existing labelled child files, and notoc/nonewpage. The tagged case
copies the installed @startsection after begin document, substitutes the
three UseTaggingSocket calls using etoolbox, and supplies semantic level
3 only to those calls. It keeps native subsection counter/name, level 2,
style and original counter/anchor/ToC operations. The diagnostic checks
for exactly three replaceable calls and errors on an extra/unknown
socket. The global kernel definition is not patched. This is an
experiment against the installed kernel, not a recommended production
implementation or a portable API commitment. No new code in core.
Full corpus 81 configurations. Run only this matched pair.

    git pull --ff-only
    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    out=$(mktemp -d /tmp/xm-a11y-role-default.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout "$candidate" --output "$out" --case xourse-roles-navigation-default-depth --case xourse-roles-navigation-semantic-only
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"
    for case in xourse-roles-navigation-default-depth xourse-roles-navigation-semantic-only; do
        d="$out/$case"
        echo "===== $case ====="
        if test -f "$d/probe.pdf"; then
            grep -E 'newlabel|contentsline' "$d/probe.aux"
            pdfinfo -dests "$d/probe.pdf" > "$d/destinations.txt"
            cat "$d/destinations.txt"
        else
            tail -n 60 "$d/probe.log"
        fi
    done
    diff -u "$out/xourse-roles-navigation-default-depth/destinations.txt" "$out/xourse-roles-navigation-semantic-only/destinations.txt" || true

If the fixture patch cannot apply, inspect sed -n '173,205p;357,425p'
of the installed latex-lab-testphase-sec.sty. Do not alter production
code or relax assertions merely to obtain a pass. The new cases have
not been executed; visible ToC, other native heading levels, standalone
and part policy remain independent.


### A09 — Inspect actual live section definition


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

Instrument only the existing failed diagnostic with etoolbox tracing
and typeout of the copied live @startsection definition before and
after each attempted patch. Preserve the earlier failed artifacts.
Do not guess at another kernel patch until inspecting the live
definition and the relevant installed source. No functional alteration
to the diagnostic or production code. Run just one case:

    git pull --ff-only
    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    out=$(mktemp -d /tmp/xm-a11y-role-patchtrace.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout "$candidate" --output "$out" --case xourse-roles-navigation-semantic-only
    log="$out/xourse-roles-navigation-semantic-only/probe.log"
    sed -n '/A11Y-LIVE-STARTSECTION/,+75p' "$log"
    sec=$(kpsewhich latex-lab-testphase-sec.sty)
    sed -n '173,205p;357,425p' "$sec"

No comprehensive rerun. If the patch proves brittle, prefer a narrowly
scoped supported tagging mechanism or document the limitation rather
than copying/patching a global kernel definition in production.


### Maintainer scope: baseline and attribution first (2026-12-11)

Jason clarifies that the priority is a reusable automated suite and
baseline, not resolving every defect discovered. Identify the symptom,
affected backend (PDF, online, both, or not yet assessed), affected
revisions, native control, earliest demonstrated occurrence, probable
mechanism and verified workarounds if available. Distinguish source
evidence from executed historical comparisons, and test-harness failures
from product defects. Fix only straightforward well-isolated issues
during discovery; defer non-obvious corrections and move on. Preserve
known failures and unavailable diagnostics. No manual AT testing or
full-suite reruns during incremental discovery. Final historical matrix
must include pre-styling, post-styling, Comprehensive-Integration and
the exact current upstream master (408f0563652036b79b73f1d6505a19a0eaab6fe3
at this checkpoint), plus the final fixes candidate. Compare semantic
inspectors as well as validator outcomes; mark version-specific
experimental fixtures separately from general compatibility evidence.

### A09 disposition and next coverage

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

Next add matched native article and Ximera link/footnote probes
without maketitle to isolate the body. Native article and direct
Ximera use href plus explicit URL footnote; the wrapper case uses
the public named link command with its default PDF URL-footnote
behavior. All contain an ordinary note, a labelled internal target
and ordered body markers. The new semantic checks assert link text,
two reachable Note/FENote elements with expected content, and
tagged paragraph marker order. These are narrow fixture assertions,
not yet annotation-target, backlink, full reading-order or usability
checks. Keep actual native outcomes as controls; do not infer
attribution from a failed assumption. New corpus 84 configurations.

    git pull --ff-only
    python3 tests/accessibility/test-pdf-semantics.py
    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    out=$(mktemp -d /tmp/xm-a11y-links-notes.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout "$candidate" --output "$out" --case article-links-notes --case ximera-links-notes-native --case ximera-links-notes-wrapper
    python3 tests/accessibility/check-pdf-semantics.py "$out/summary.json" --output "$out/semantics.json"

New fixtures and unit test are unexecuted. Move on to further PDF
and online coverage after recording these results, unless a simple
correction is evident.


### Links and notes — initial semantics verified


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

Extend the existing PDF object inspector to report page link annotations,
reachable Link/OBJR ownership, expected URI actions and resolvable
internal destination arrays or names. This is deliberately narrow:
it does not associate particular extracted label strings with individual
annotations, establish target geometry or backlink correctness, or
validate the whole ParentTree. Use the retained three PDFs without
recompilation; the new object assertion and synthetic unit test are
unexecuted.

    git pull --ff-only
    python3 tests/accessibility/test-pdf-objects.py
    out=/tmp/xm-a11y-links-notes.LibgaVvU
    python3 tests/accessibility/check-pdf-objects.py "$out/summary.json" --output "$out/objects.json"

### Final report and evidence retention

Maintain the defect register, observed findings, README, committed
fixtures and exact revisions as the report sources. The final report
should include scope and tool versions; historical comparison matrix;
positive results as well as failures; backend affected and attribution
(native, dependency, inherited, introduced, unresolved, fixture);
minimal reproduction, mechanism, evidence confidence, verified fixes
and mitigations, deferred issues, and limits of automated inspection.
Preserve original failure statuses and distinguish source inspection
from executed evidence. Record explicitly whether the online backend
was tested for each issue. Before final reporting, archive important
baseline/final PDFs, logs, validator XML, inspection JSON, manifests
and commands in persistent storage outside temporary directories,
with hashes and exact source/harness revisions. Local /tmp paths
in historical notes are not proof that artifacts still exist.
Do not commit large artifacts without agreement. No manual AT gate.


### Verified PDF annotation results; initial HTML phase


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

Start a separate opt-in HTML harness. One fixture contains two headings,
a named link, list, legacy alt and xmalt image wrappers, a closed foldable
and default footnote. Compile identical sources through direct TeX4ht
and actual LuaXake bake using a clean selected checkout. Retain source
and tool provenance, build status, HTML and logs. The static inspector
reports heading tags, resolved image labels, duplicate IDs, link text,
disclosure structure and footnote targets. These are fixture-specific
markup hypotheses, not computed accessible names, browser parsing,
keyboard tests, MathJax rendering or a full WCAG assessment. In particular,
the existing HTML adapter uses aria-labelledby pointing at the legacy
alt element but xmalt emits a disclosure; a modern-only image may
therefore have an unresolved label. Verify generated output before
recording a defect; compare historical implementation before attribution.
Historical builds missing APIs may be unavailable rather than failures
of the supported feature. No production changes or full PDF rerun.

    git pull --ff-only
    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    htmlout=$(mktemp -d /tmp/xm-a11y-html.XXXXXXXX)
    bash tests/accessibility/run-html.sh "$candidate" "$htmlout"
    python3 tests/accessibility/check-html-semantics.py "$htmlout"

The new runner and inspector are unexecuted. Review both outputs even
if semantic checks fail. Next build automated browser coverage and
native HTML controls; distinguish compiled/baked markup from production
server/component behavior. Corpus remains 84 PDF configurations, plus
one HTML fixture with two build paths.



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

### Next: focused historical attribution

Added image-labels profile to avoid requiring the new foldable syntax
on historical revisions. Use identical legacy/modern image fixtures,
with the same direct and baked paths, on upstream master and the
accessibility candidate. The profile-specific checks retain both
description assertions, ID uniqueness, body markers and wrapper count.
No previous assertion is weakened. The new profile is unexecuted.

    git pull --ff-only
    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    compare=$(mktemp -d /tmp/xm-a11y-html-attribution.XXXXXXXX)
    git worktree add --detach "$compare/master-source" 408f0563652036b79b73f1d6505a19a0eaab6fe3
    for variant in master candidate; do
        if [ "$variant" = master ]; then src="$compare/master-source"; else src="$candidate"; fi
        bash tests/accessibility/run-html.sh "$src" "$compare/$variant" image-labels
        python3 tests/accessibility/check-html-semantics.py "$compare/$variant" --profile image-labels
    done

A historical build prerequisite failure is unavailable evidence, not
proof of a semantic regression. Inspect build/provenance logs if needed.
Retain the original full fixture results. No PDF rerun. After attribution,
move to browser accessibility-tree and keyboard checks (automated only);
do not spend extended time on a production fix during discovery.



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

### Automated browser inspection (initial, unexecuted)

Add check-html-browser.py and a native HTML positive/negative control.
Run on retained HTML, with SHA256 verification against static reports.
Use headless Chromium through Python Playwright, a disposable loopback
HTTP server, block external requests, inspect CDP Accessibility full
trees by corresponding DOM node IDs, and observe Tab reachability and
Enter/Space operation of disclosures and the default inline footnote.
Compare accessible image names and summary exposure with native
controls. Preserve exact observed role/name/ignored values, focus
observations, blocked requests and page errors. This is an offline
fixture-level browser test; not axe, a complete WCAG assessment,
screen-reader testing, MathJax rendering or deployed runtime testing.
The native negative control deliberately has an unresolved label
and is expected to be unnamed. No Ximera assertions are waived.
A browser/control failure or a dependency absence must be investigated
as harness evidence, not assumed to be a product defect.

Run on existing six generated HTML pages plus the native control:

    git pull --ff-only
    compare=/tmp/xm-a11y-html-attribution.6w4dvsd5
    python3 tests/accessibility/check-html-browser.py \
        /tmp/xm-a11y-html.bvuvVRic "$compare/master" "$compare/candidate" \
        --output "$compare/browser.json"

If Playwright/Chromium is unavailable, use a dedicated venv, not
system Python modifications:

    python3 -m venv "$HOME/sage-test/a11y-browser-venv"
    "$HOME/sage-test/a11y-browser-venv/bin/python" -m pip install playwright
    "$HOME/sage-test/a11y-browser-venv/bin/python" -m playwright install chromium

Then use that venv's python for the preceding browser command. The
script also accepts --executable for an existing compatible Chromium.
Dependency installation is optional; record unavailable if not
possible. No manual AT step. No recompilation or PDF-suite rerun.
The new browser script/control are unexecuted; no new production code.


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

Next coverage: opt-in native popover footnotes, then math/response markup and broader automated checks. Do not reopen A10 during discovery.


### Opt-in native popover footnotes (unexecuted)

The online-popover profile is identical to online-semantics except
xmUsePopoverFootnotestrue. The browser checks native popover
open/visible states on Enter, Space, reopening, Escape and retained
focus, rather than requiring an explicit aria-expanded attribute.
A native HTML popover control is included, alongside the existing
inline control. Existing assertions and A10 failures are retained.
No production edits. Run only the two new generated pages:

    git pull --ff-only
    source "$HOME/sage-test/a11y-browser-venv/bin/activate"
    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    popout=$(mktemp -d /tmp/xm-a11y-popover.XXXXXXXX)
    bash tests/accessibility/run-html.sh "$candidate" "$popout" online-popover
    python tests/accessibility/check-html-semantics.py "$popout" --profile online-popover
    python tests/accessibility/check-html-browser.py "$popout" --output "$popout/browser.json"

No comprehensive rerun. The new profile, control and browser code
are unexecuted. Next math/response markup and broader automated
checks, followed by historical/final matrix and report.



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

### Next: mathematics and response compiler/runtime boundary (unexecuted)

Add math-responses profile with inline fraction/indexed radical, display
sum, answer, multipleChoice, selectAll, wordChoice and freeResponse.
Check compiler-level prompt order, IDs, response container/choice
contracts and preserved answer representation (deferred TeX or span).
Inventory raw math commands, MathML tags, script sources and native
controls. These inventory fields are NOT runtime accessibility assertions:
MathJax and server/component scripts may materialize controls later.
Absence of initialized inputs in compiler output alone is not a defect.
The browser harness intentionally does not yet accept this profile.
Compile identical authored input with both build paths; compare upstream
as well as candidate once the fixture is confirmed. No production edits.

    git pull --ff-only
    candidate=/tmp/xm-a11y-title-fixed.7Eip2tbM/source
    mathout=$(mktemp -d /tmp/xm-a11y-math-online.XXXXXXXX)
    bash tests/accessibility/run-html.sh "$candidate" "$mathout" math-responses
    python3 tests/accessibility/check-html-semantics.py "$mathout" --profile math-responses

If a fixture or parser expectation fails, record and distinguish harness
from product; do not chase a runtime issue using offline source markup.
Next evaluate reproducible local MathJax and broader browser checks,
then finalize historical/final matrix. No full PDF rerun.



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

### Next: matched upstream math/response compiler comparison

The math-responses fixture uses common author APIs; reuse the existing
clean upstream master worktree at 408f0563652036b79b73f1d6505a19a0eaab6fe3
and retained candidate output. Run only two upstream builds:

    git pull --ff-only
    master=/tmp/xm-a11y-html-attribution.6w4dvsd5/master-source
    git -C "$master" rev-parse HEAD
    mastermath=$(mktemp -d /tmp/xm-a11y-math-master.XXXXXXXX)
    bash tests/accessibility/run-html.sh "$master" "$mastermath" math-responses
    python3 tests/accessibility/check-html-semantics.py "$mastermath" --profile math-responses

For runtime planning, inspect the actual generated MathJax configuration
and script dependencies without executing them:

    python3 - "$mastermath" /tmp/xm-a11y-math-online.QggzOa06 <<'PY'
    from html.parser import HTMLParser
    from pathlib import Path
    import sys
    class Scripts(HTMLParser):
        def __init__(self):
            super().__init__()
            self.active = None
            self.scripts = []
        def handle_starttag(self, tag, attrs):
            if tag == "script":
                self.active = [dict(attrs), ""]
                self.scripts.append(self.active)
        def handle_data(self, data):
            if self.active is not None:
                self.active[1] += data
        def handle_endtag(self, tag):
            if tag == "script":
                self.active = None
    for directory in sys.argv[1:]:
        for mode in ("direct", "baked"):
            path = Path(directory) / mode / "probe.html"
            if not path.is_file():
                print("Unavailable:", path)
                continue
            p = Scripts()
            p.feed(path.read_text(encoding="utf-8"))
            print("====", path, "====")
            for attrs, body in p.scripts:
                if attrs.get("src") or "MathJax" in body or "mathjax" in body:
                    print(attrs)
                    print(body[:6000])
                    if len(body) > 6000:
                        print("[configuration truncated for console; original HTML retained]")
    PY

Use actual configuration to choose reproducible local MathJax rendering
and native controls, without silently supplying absent Ximera runtime
components. MathJax-only and deployed response widgets are separate
scope. No manual AT, no full PDF rerun.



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

### Bounded local MathJax rendering probe (unexecuted)

Use the existing four generated math-responses HTML files and a matched
ordinary MathJax HTML control. Pin npm mathjax@3.2.2, a chosen reproducible
MathJax 3 reference, not a claim about the live CDN's exact version.
Serve its local es5 files only in response to the existing CDN URL;
block other external requests, including legacy standalone. Do not
change authored MathJax configuration or stub the answer macro.
Check the first two ordinary expressions for rendered CHTML containers,
assistive MathML fraction/indexed root/power and summation limits,
and absence of error nodes. Record AX observations, not a guarantee of
screen-reader speech. Later answer containers and errors are diagnostic
only; no answer-box pass/fail assertion. Native control failure or
missing dependency means investigate attribution or defer, not assume
a Ximera regression. If this narrow test proves difficult, record the
limitation and move to broader checks and final historical matrix.

    git pull --ff-only
    source "$HOME/sage-test/a11y-browser-venv/bin/activate"
    npm install --prefix "$HOME/sage-test/a11y-mathjax" --ignore-scripts --no-audit --no-fund --save-exact mathjax@3.2.2
    python tests/accessibility/check-html-mathjax.py \
        /tmp/xm-a11y-math-master.6Xkbrzek \
        /tmp/xm-a11y-math-online.QggzOa06 \
        --mathjax "$HOME/sage-test/a11y-mathjax/node_modules/mathjax" \
        --output /tmp/xm-a11y-math-online.QggzOa06/mathjax.json

No recompilation. No production changes. New probe not executed.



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

### Broad offline axe-core audit (unexecuted)

Use pinned axe-core@4.10.3 with the already retained HTML. Audit
WCAG 2 A/AA, 2.1 A/AA, 2.2 AA and best-practice rule tags available
in that version. Preserve full rule/node results, including incomplete
and inapplicable checks. The two native controls intentionally contain
an unnamed image as a negative control, so their raw violations are
not counted as generated-product regressions. No rule suppression.
Static initial-state inspection with external scripts/styles blocked
is deliberately not a deployed-page audit, full WCAG conformance
assessment or substitute for targeted browser interactions. The
math-responses pages in this audit remain uninitialized; do not
interpret their absent runtime controls as a compiler defect. MathJax
rendered results are separate. Review rule targets and affected
revisions before making attribution. New audit script unexecuted.

    git pull --ff-only
    source "$HOME/sage-test/a11y-browser-venv/bin/activate"
    npm install --prefix "$HOME/sage-test/a11y-mathjax" --ignore-scripts --no-audit --no-fund --save-exact axe-core@4.10.3
    compare=/tmp/xm-a11y-html-attribution.6w4dvsd5
    python tests/accessibility/check-html-axe.py \
        /tmp/xm-a11y-html.bvuvVRic "$compare/master" "$compare/candidate" \
        /tmp/xm-a11y-popover.u7hs1ZsW \
        /tmp/xm-a11y-math-master.6Xkbrzek /tmp/xm-a11y-math-online.QggzOa06 \
        --axe "$HOME/sage-test/a11y-mathjax/node_modules/axe-core" \
        --output "$compare/axe.json"

No recompilation. No production changes. After this bounded audit,
classify actionable findings, then focus on final historical matrix
and report rather than open-ended rule remediation.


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

### Finish axe triage without recompiling

Print affected elements for serious rules in one representative direct
page per profile/revision, plus native inline control. Print incomplete
rule details separately. Full direct and baked reports remain retained.

    python3 - /tmp/xm-a11y-html-attribution.6w4dvsd5/axe.json <<'PY'
    import json
    import sys
    from pathlib import Path
    report = json.loads(Path(sys.argv[1]).read_text())
    for path, case in report["cases"].items():
        if "/baked/" in path or path.endswith("native-popover-control.html"):
            continue
        print("\n====", path, "====")
        axe = case.get("axe", {})
        for category in ("violations", "incomplete"):
            for rule in axe.get(category, []):
                if category == "violations" and rule["id"] not in (
                    "nested-interactive", "target-size", "role-img-alt"
                ):
                    continue
                print(category, rule["id"])
                for node in rule["nodes"]:
                    print("  target:", node.get("target"))
                    print("  html:", node.get("html"))
                    print("  detail:", node.get("failureSummary"))
    PY

Then finish classification, defer difficult fixes, and prepare the
final historical matrix (older, pre/post styling, integration, master,
final fixes candidate) with all PDF semantic inspectors and matching
HTML coverage. Preserve all unavailable/failed diagnostics. No further
open-ended accessibility remediation during baseline discovery.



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

### Comprehensive historical PDF matrix (driver extension, unexecuted)

The final discovery corpus remains 84 PDF configurations. Run identical
fixtures and toolchain at six selected revisions, including the
historical integration checkpoint 1b3da4c (same tree as accepted
Comprehensive-Integration 6fe102b) and final A01/A02 fixes bf0f2c0.
Use the existing revision-aware style and diagnostic support checks.
Preserve unsupported/compile/validator/inspection outcomes; a failing
experimental intervention is not a product failure. The matrix
manifest records exact commits and harness hashes. The driver now
invokes all four inspectors with --inspect and adds fixes-candidate
comparisons. status-matrix.tsv/json aggregate statuses by case, layer,
and revision, with native-control/product/diagnostic classification.
The raw inspection and comparator reports retain actual assertion/rule
details; same aggregate status alone does not prove semantic equality.
Missing evidence stays unavailable (or unsupported where established).
No pass/fail normalization of known defects. Expected nonzero matrix
exit is not a reason to discard partial reports; review exact entries.
No new production changes. Driver extension unexecuted.

Run once in persistent storage outside the repo (not /tmp):

    git pull --ff-only
    matrix=$(mktemp -d "$HOME/sage-test/a11y-final-pdf.XXXXXXXX")
    python3 tests/accessibility/run-pdf-matrix.py \
        --output "$matrix" --include-older \
        --master-ref 408f0563652036b79b73f1d6505a19a0eaab6fe3 \
        --candidate-ref bf0f2c0180ee4135cf5149788070349c6311b28a \
        --inspect > "$matrix-console.log" 2>&1
    rc=$?
    printf 'Matrix exit: %s\nEvidence: %s\n' "$rc" "$matrix"
    tail -n 15 "$matrix-console.log"
    python3 - "$matrix/matrix.json" <<'PY'
    import json, sys
    d = json.load(open(sys.argv[1]))
    print(json.dumps({"revisions": d["revisions"],
                      "status_counts": d.get("status_counts"),
                      "status_collection_error": d.get("status_collection_error"),
                      "runs": {k: {x: v.get(x) for x in ("runner_exit", "inspectors")}
                               for k, v in d["runs"].items()}}, indent=2))
    PY

This is the planned comprehensive historical/final PDF execution,
not an incremental repeated full run. Check matrix path and output
before cleaning worktrees. HTML historical comparison, final
functional acceptance and persistent evidence consolidation follow.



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

### Extract case-level historical attribution (no rebuild)

Run the read-only matrix triage script against the existing output.
It prints case/layer transitions, failed cases with grouped first
TeX error excerpts, semantic failure details and comparator counts.
The raw reports remain the authoritative evidence; first-error
excerpts are a diagnostic convenience, not automatic root-cause
classification. New script not executed yet.

    git pull --ff-only
    matrix="$HOME/sage-test/a11y-final-pdf.hBvYn26Z"
    python3 tests/accessibility/review-pdf-matrix.py "$matrix"

Next review case-level attribution and determine whether any apparent
post-styling issues are actual production regressions rather than
newly applicable diagnostic cases. Then historical HTML, real-course
and final functional checks, and consolidated report.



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

### Historical HTML comparison (unexecuted driver)

Reuse the six pinned PDF worktrees and identical common-author-API
image-labels and math-responses fixtures. The driver runs both direct
and baked output, retaining each build/static log, provenance and
reports in persistent storage. Do not force new foldable or popover
APIs on older revisions; prior targeted candidate tests cover them.
Historical tool preflight failures are unavailable, not product passes
or automatically attributed regressions. No new PDF matrix execution.
Prior Chromium, MathJax and axe results remain the matched runtime
evidence for master/candidate. Use this small matrix for historical
compiler attribution before deciding whether further browser checks
are necessary. No production changes. New driver not execution-verified.

    git pull --ff-only
    matrix="$HOME/sage-test/a11y-final-pdf.hBvYn26Z"
    htmlmatrix=$(mktemp -d "$HOME/sage-test/a11y-final-html.XXXXXXXX")
    python3 tests/accessibility/run-html-matrix.py "$matrix" --output "$htmlmatrix"

Expected nonzero exit for A10 and possibly historical preflight gaps.
No full PDF rerun. Review output, then complete functional acceptance
and preserve previous targeted evidence before report consolidation.


### Maintainer decision: report and proposed corrections remain separate

The accessibility investigation establishes the baseline on the accepted
implementation independently of the fixes candidate. Include the A01/A02
proposed corrections, rationale, exact changes, tests, historical evidence,
remaining limitations and observed visual differences in the final report.
The candidate remains isolated on work/accessibility-fixes; do not merge
or propagate the corrections to master, Comprehensive-Integration or
other development branches. At report delivery, prepare a separate
reviewable fixes branch/PR against the agreed upstream base, accompanied
by the report, for the other maintainers to decide whether to adopt.
Do not open the upstream PR prematurely or merge it on their behalf.
Keep the regression infrastructure and report independently reviewable.
Distinguish accepted implementation results from proposed-candidate results.
This is a delivery/approval decision, not a new production change.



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

### Final bounded authored-document tagged PDF smoke gate (unexecuted)

The exact fixes candidate already passed 29/29 existing functional
suites, 11/11 docstrip comparisons and the 25/25 PDF and HTML matrices
as recorded above. Do not repeat those unchanged tests. The manual
and First Steps acceptance at Comprehensive-Integration remains
accepted; no claim of acceptance of the proposed fixes yet.

Add only six tagged builds: official First Steps standalone activity
and xourse at f27873f, plus actual MAC1140 reasoning activity at
dafdea2, each with integration and proposed fixes. Use archived copies
of exact authored commits with only DocumentMetadata prepended to
the root document. Existing course preamble and dependencies remain.
No authored accessibility cleanup, no full textbook rebuild, no Sage
exercise execution, no specialized answer-box work. Record validator
reports, actual class resolution, source hashes and errors; authored
content failures (e.g. image alt/metadata) may occur and must not be
mistaken for newly introduced class regressions. If local dependencies
prevent execution, document limitation rather than chase it. This is
a narrow real-document smoke test, not full-course conformance or
manual visual acceptance of the fixes. New driver unexecuted.

    git pull --ff-only
    matrix="$HOME/sage-test/a11y-final-pdf.hBvYn26Z"
    authored=$(mktemp -d "$HOME/sage-test/a11y-authored.XXXXXXXX")
    git clone --no-checkout https://github.com/XimeraProject/ximeraFirstSteps.git "$authored/firststeps-repo"
    git clone --no-checkout git@github-xronosuf:XronosUF/mac1140.git "$authored/mac1140-repo"
    python3 tests/accessibility/run-authored-pdf.py "$matrix" \
        --firststeps "$authored/firststeps-repo" \
        --mac1140 "$authored/mac1140-repo" \
        --output "$authored/results"

Existing local repos containing pinned author commits can substitute
for both clones. Preserve source archives/extracted evidence locally;
do not commit generated PDFs or class changes. Remaining: classify
smoke results, retain earlier temporary evidence, consolidate report
and separate proposed fixes PR for maintainer review.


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

Extract the first relevant compiler diagnostics from retained logs,
without recompiling:

    authored="$HOME/sage-test/a11y-authored.OHFUb0jI/results"
    find "$authored/integration" -name 'latex-1.stdout.log' -print \
        -exec grep -m 3 -A 4 -E 'Package tagpdf Error|^!|^.*\.tex:[0-9]+:|^.*\.cls:[0-9]+:|^.*\.sty:[0-9]+:' {} \;

Then consolidate persistent evidence and report. Do not repeat the
completed historical or functional matrices.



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

### Local evidence preservation

The final PDF, HTML and authored-document results already reside in
persistent storage. Preserve those and earlier targeted browser,
diagnostic, functional and comparison artifacts using the read-only
source-copy helper. It records original/archive paths and missing
inputs, excludes reproducible source checkouts/caches, hashes copied
files, and does not delete or commit evidence. Some historical paths
may no longer exist; report gaps rather than recreate all runs.
The evidence archive is local, may contain authored course material,
and must not be published automatically. New helper unexecuted.

    git pull --ff-only
    evidence=$(mktemp -d "$HOME/sage-test/ximera-accessibility-evidence.XXXXXXXX")
    python3 tests/accessibility/archive-evidence.py --output "$evidence"
    du -sh "$evidence"
    (cd "$evidence" && sha256sum --quiet -c SHA256SUMS)

Keep the source directories/worktrees until the report and review
are complete. The report and PR are independent; no production merge
without maintainer approval.


### Evidence archive verified and report consolidated

Jason executed archive-evidence.py at cf2b049: persistent local archive
ximera-accessibility-evidence.Ix0LSjMX, 19,919 files hashed, 289 MB,
zero copy errors, nine missing earlier temporary directories. The
sha256sum --quiet verification printed no errors. All final matrices,
authored smoke reports, browser/MathJax/axe and functional evidence
were copied. Missing intermediate evidence is disclosed in the final
report; no reruns. See [final report](ACCESSIBILITY_REPORT.md) for
consolidated findings and limitations. No production merge.


### Final delivery checkpoint

Consolidated report committed at 1ccbcf38f800c9d0cf8dc98409086c9b5a272356
(tests/accessibility/ACCESSIBILITY_REPORT.md). Clean proposed-fixes
review branch work/accessibility-fixes-review at
4524bb42b47feb862b986fd2df87a98d74025c75 starts directly from accepted
upstream Comprehensive-Integration 6fe102b48d36f3a63808d0fdb9548ff737273472.
Verified comparison: one commit ahead, zero behind; exactly five
changed files (ximera.cls, src/title.dtx, src/packages.dtx,
DEVELOPMENT_GUIDE.md, STYLING_REFERENCE.md). All five blob hashes
match the tested candidate bf0f2c0. No new execution on the clean
review commit itself; no unrelated infrastructure or regression
history in the review branch. Upstream master differs in other
production content and is not used as the PR target.

The attempt to open the upstream PR from the Xronos Team connector
returned HTTP 403 "Resource not accessible by integration". No PR
created, no merge performed. Maintainer can open the review PR via
GitHub using head XronosUF:work/accessibility-fixes-review and base
XimeraProject/ximeraLatex:Comprehensive-Integration. Link the
consolidated report above in the PR description. The original
work/accessibility-fixes branch and the independent regression
branch remain intact. Await maintainer adoption decision.
