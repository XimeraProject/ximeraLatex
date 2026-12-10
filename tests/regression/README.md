# Initial upstream regression infrastructure (PR 1 candidate)

This PR imports the existing regression framework without changing core class, adapter, configuration or compiler implementation. The integrated development implementation has passed the complete original suite; that does not mean this isolated upstream baseline already supports the pending features.

Run the default baseline profile:

```bash
bash tests/regression/run-regression-batch.sh
```

It runs the comparator self-test and a new minimal common-API PDF/HTML smoke probe. These exact PR-branch tests still require execution on the actual upstream checkout. The existing exact extraction check is available by explicit selection; audit any baseline mismatch before treating it as a regression. Every other imported suite is a pending acceptance suite, individually selectable by name. Their presence is not a claim of baseline compatibility. As each feature PR lands, split mixed assertions as needed, verify its applicable cases, and add passing suites to the default profile. The explicit --all-candidate option runs the full imported collection, which may fail on an intermediate upstream revision; it is not a default merge gate. The answer collector and its exclusive fixtures/suite remain on the integrated development branch for wave 2. The imported numbering/style suite separates core numbering checks from the optional collector, retaining explicit chapter counter assertions; this adaptation is not yet tested.

The documentation below describes the integrated development reference, not features already adopted upstream. Historical commands invoking the collector or all 18 original suites refer to that reference. Use the actual runner on this branch for the current suite inventory and activation. Do not suppress failing assertions or count unselected tests as passes. Record baseline and candidate results independently.

---

# Ximera regression suite: current developer and AI review guide

Status: 2026-12-10. This guide describes the integrated refactor suite. The chronological notes below are retained as historical evidence; old candidate API names and pending statements do not override later approved decisions or test results.

## Purpose and limits

Detect compilation failures, unintended PDF layout changes, broken HTML contracts and sidecars, semantic/counter changes, option precedence mistakes, state leakage, broken style overrides, and regressions in the actual LuaXake bake path. Tests are disposable local builds, not installation, production publication, frost, serve or external interactive execution. The suite is not exhaustive browser, assistive technology, grading-server or real-course coverage. See COURSE_CHECKS.md for separate release gates, especially Xronos YouTube grading.

All existing regression scripts and fixtures are already tracked on the integrated development branch. For the initial upstream test-only PR, distinguish baseline-compatible tests from acceptance tests of pending features and the deferred answer collector. Do not claim an omitted or expected-failing test passed. Keep future feature fixtures available and documented, but activate their assertions with their owning changes. The integrated batch currently runs all registered suites by default; a baseline profile/selection policy must be designed and tested on the actual PR base, not presumed to exist.

## Environment and reproducibility

Use a complete clean checkout, TeX with required packages/fonts and Babel languages, pdfLaTeX, LuaLaTeX/TeX4ht and make4ht, texlua/LuaXake for baked checks, Bash, Python 3 and Poppler PDF utilities. Real Sage tests require compatible Sage/SageTeX. Record commit, engine and package versions, locale, build flags, inputs, jobnames and container digest when relevant. Compare baseline and candidate in the same environment. Verify TEXINPUTS/LUAINPUTS and recorder logs resolve the checkout's files, not installed copies. Retain scratch artifacts; no need to modify the system TeX tree.

## Running and interpreting

From the repository root:

```bash
bash tests/regression/check-generated.sh
XM_TEST_REAL_SAGE=1 bash tests/regression/run-regression-batch.sh
bash tests/regression/check-cfg-bake.sh
```

The first command compares exact outputs through both installer and root DTX (11 comparisons, including installer equality). The second currently registers 18 suites, including the comparator self-test, focused checks, smoke, optional collector and option matrix. The third exercises actual LuaXake configuration bake. They are separate gates. Record whether real Sage ran rather than only cached replay. The collector remains deferred from upstream core wave 1.

The batch accepts positional suite names without extensions, validates them first, runs each in a separate process and continues after failures. Example:

```bash
bash tests/regression/run-regression-batch.sh check-presentation-switches check-styling-hooks
```

It prints a scratch directory, saves commit.txt, per-suite combined stdout/stderr logs, and manifest.tsv (suite, status, exit code, log). It returns nonzero if any suite fails. Inspect the actual failing log and artifacts. The matrix resides inside the batch directory; the batch clears XM_MATRIX_CASES and sets XM_MATRIX_KEEP_GOING=1. Failed PDF prerequisites may skip HTML, which is not an HTML pass.

## Suite map

| Entry point (under tests/regression) | Contract / purpose |
|---|---|
| check-generated.sh | Exact extraction through both drivers; installer, classes, adapters and cfg. |
| test-compare-matrix.py | Comparator self-tests; reject unrelated, duplicated, missing or extra changes. |
| check-housekeeping-review.sh, check-review-presentation.sh | Reviewed housekeeping and intentional presentation corrections. |
| check-choice-marks.sh | Choice-mark visibility independent of correctness. |
| check-presentation-switches.sh | Presets, author metadata and explicit override precedence. |
| check-block-visibility.sh | Auxiliary block visibility, feedback and grouped validator fallback. |
| check-response-switches.sh | Answer/response switches, local given state and legacy/key syntax. |
| check-remaining-switches.sh | Remaining review, link/alt, decoration and numbering switches. |
| check-structural-roles.sh, check-numbering-style.sh | Title/collection roles, nesting, counter identity, ToC and custom number rendering. |
| check-styling-hooks.sh | Default/custom printstyle, markers, image widths, HTML and sidecar independence. Also checks later interactive markup; separate those assertions for a styling-only PR. |
| check-foldable.sh | Disclosure grammar, nesting, local state, invalid input and PDF body retention. |
| check-localization.sh | Babel language changes, aliases, missing dictionary and English fallback. |
| check-default-files.sh | Course preamble/printstyle/CSS loading, search paths, opt-outs and backend isolation. |
| check-html-review.sh | HaLLMos, grouped validators, inline/popover footnotes; direct HTML and bake. |
| run-smoke.sh, check-authors.py | Representative activity/book fixtures, author/footnote/outcome and basic PDF/HTML checks. |
| check-answer-collection.sh | Deferred optional appendix package; ordered records, replay, cached and optional actual Sage. |
| run-option-matrix.sh | Current 25-case PDF/HTML option/fixture compile matrix. |
| check-cfg-bake.sh | Actual LuaXake CSS/metadata configuration bake, independent of batch. |
| check-baked-fixtures.sh | Actual baked output comparisons against separate baseline checkout. |
| compare-matrix.py | Strict baseline/candidate comparison, separate from compile status. |
| review-output-differences.py | Detailed diagnostics for intentional migrations and unexpected changes; not a pass override. |

Read each script and its fixtures before modifying it: this table is a navigation aid, not a replacement for assertions.

## Baseline and differential testing

Use separate clean worktrees and output directories. Run the matrix at each exact revision with the same fixture inputs and toolchain. Example from each respective checkout:

```bash
env -u XM_MATRIX_CASES bash tests/regression/run-option-matrix.sh /tmp/ximera-matrix-baseline
# In candidate checkout, choose a distinct fresh output directory:
env -u XM_MATRIX_CASES bash tests/regression/run-option-matrix.sh /tmp/ximera-matrix-candidate
python3 tests/regression/compare-matrix.py /tmp/ximera-matrix-baseline /tmp/ximera-matrix-candidate
```

The comparator checks manifest/case compatibility, input identity, PDF text and page rasters, normalized HTML tokens and relevant sidecars/assets. Do not require raw PDF byte equality when metadata or object order can differ. Check the comparator's actual supported flags before using any migration allowance; those allowances are narrowly scoped to known compiler-only changes, never blanket ignores. Its self-tests exercise positive and negative cases. Where fixtures intentionally changed, use the diagnostic report, document the reason and distinguish REVIEW from a true matched case. Read the actual bake comparator for invocation and inputs. A compile-only pass is not output equivalence, nor does a direct HTML compile prove bake/runtime correctness.

## Extending and auditing the suite

1. Identify a behavioral contract and its applicable backend, options, scoping and initialization order. Identify the first upstream commit/PR expected to satisfy it.
2. Add the smallest deterministic fixture and positive/negative controls. Exercise defaults, explicit override, combined options, nested/local groups and restored state where applicable. For a bug fix, reproduce failure on the known affected revision and pass on the correction where feasible.
3. Reuse existing fixtures/helpers when appropriate; copy to a fresh scratch directory, select the intended code through search paths, use sufficient compilation passes and assert meaningful outputs rather than only successful compilation. Retain log paths and exact failure reasons. For HTML parse tokens/attributes and check generated sidecars; for PDF use text, counters/markers and visual comparison as appropriate.
4. Register applicable suites in the runner and document prerequisites, expected outputs, scope and known limits. A new feature must not silently weaken a previous assertion or expand a normalizer to ignore arbitrary differences. Test comparison-tool changes with deliberate negative inputs.
5. For code changes run extraction, affected focused tests, full applicable matrix, and real bake when relevant. Preserve known-good reference snapshots. Record tested SHA, commands, output paths, pass/fail/skip counts, approved differences and unresolved issues. Rerun when the candidate changes.

Coverage to consider beyond the initial project: broader author syntax and conflicting option combinations, more class-option forwarding and initialization tests, additional package interactions, unusual nesting and long content, additional languages/fonts/engines, browser and keyboard/AT tests, real grading behavior and more representative courses. These are extension opportunities, not claims that current tests cover them. Do not make live network or production dependencies mandatory for ordinary deterministic local checks.

## Current verification checkpoint

Jason ran check-generated.sh at integrated checkpoint 88b8aa60bf6d148e60d6e7746a944cabdf483390 on 2026-12-10: all 11 comparisons MATCH, exit 0, scratch /tmp/ximera-docstrip.8GPPk3xw. The full real-Sage regression batch subsequently passed all 18 suites, including 25 PDF and 25 HTML matrix cases; the separate CFG bake also passed. See the verified checkpoint at the end of this document. Prior reviewed checkpoint results are historical, not evidence of a new run.

---

# Historical regression development and checkpoints

# Initial baseline reconciliation fixtures
These are initial targeted/structural regression cases, not the finished omnibus suite. They are intentionally on the isolated baseline-reconciliation branch. No production publishing is needed.

Run from the repository root in the normal Ximera Codespace or a compatible TeX installation:
```sh
bash tests/regression/run-smoke.sh
```
The runner uses a new temporary working directory, explicitly selects the checked-out classes via TEXINPUTS, records the engine and paths, runs two PDF passes per fixture and then direct HTML compilation using make4ht. It leaves logs, PDFs, HTML and auxiliary outputs for inspection. It does not install packages, change course content, serve, frost, or publish. This is a direct compile smoke test, not a substitute for xmlatex bake or server-side video credit checks. The current course container tag is v2.7.2-full; record the actual image digest for definitive baseline snapshots.

Expected:
- video.tex: HTML includes the authored API-enabled xmyoutube iframe and data-youtube attribute. Existing Xronos production does not grade this format until the server migration is completed. See the **blocking production release gate** in [COURSE_CHECKS.md](COURSE_CHECKS.md#blocking--xronos-production-release-gate-youtube-iframe-grading). Confirm actual initialization, persistent viewing fraction and credit on a staging Xronos server.
- outcomes.tex: PDF and HTML compile without an orphaned item; two declared outcomes visible in the intended list. Test with an existing .oc from the PDF pass. Compare actual metadata separately; the obsolete preamble replay has been disabled.
- author-none.tex and author-present.tex: verify authorless title and explicitly supplied author; check whether there is an unwanted footnote or numbering change. Noauthor variant included.
- activity.tex, practice.tex, segment.tex, book.tex: sample title modes, chapter/section inclusion, nested problems, checkmarks, answer/given values, hint, feedback, solution, theorem, ordinary footnote, PDF/HTML conditionals, image, references and practice paths. Check default and handout, nooutcomes, numbers, nonewpage and onlineProblemNumbers variants before refactoring.

Expand coverage to other public environments, recovered HaLLMos/SagePlot and opt-in breakable frames, seeded Sage, xake/tikzexport, validators, option precedence, actual bake, and normalized PDF/HTML comparisons per the refactor branch regression plan. No baseline PDFs are committed yet; capture them only after the baseline is accepted.


## Author-attribution cases
- author-empty: explicit empty author, no attribution, first ordinary footnote is 1.
- author-noauthor: explicit name but no print attribution; first ordinary footnote is 1.
- author-book: book owner remains distinct from an explicitly named activity and two authorless activities; inspect PDF pages and ordinary footnote numbering. No local activity author's name should leak to the next activity. The explicit book author appears on the cover only.
- Shared preamble default: in a separate fresh working directory, create xmPreamble.tex with \author{Shared Course Author}, compile author-book, and check that author-none inherits the shared default, author-empty opts out, and the explicitly named activity overrides it without changing the shared default. Do not put a global default in the main fixture directory, as that would mask absent-author cases.
- HTML metadata for explicitly named and empty/missing authors; ordinary expandable footnote IDs and labels must remain unchanged. noauthor suppresses the print activity attribution only, not the author metadata.
- The attribution uses the page-bottom insertion area without calling footnote, footnotemark, or the hyperref footnote-text machinery. Format hook: \xmAuthorAttributionFormat{author data}. Local author state resets at activity/practice inclusion. Existing chapterstyle/sectionstyle and xourse cover renderers are unchanged for now.

## Generated output check
Run `bash tests/regression/check-generated.sh` from the repository root. This runs docstrip in an isolated temporary directory and diffs ximera.cls, xourse.cls, ximera.4ht, xourse.4ht and ximera.cfg against the tracked versions. It does not edit the checkout. Report mismatches instead of silently regenerating and committing them.

The smoke runner now compiles the shared-preamble author case and automatically checks author notes/ordinary footnote numbering in PDFs, HTML author metadata and expandable footnote identity (requires Python 3 and either pdftotext or mutool). Inspect other expected visual/semantic behavior manually until the full regression suite is in place. A pass of these focused assertions does not establish server-side video credit or full textbook compatibility.

The HTML working directory receives both PDF-generated .oc and .ids files. The first Codespace run reported a FancyVerb missing video.ids error across fixtures; copying these sidecars is a targeted test-harness correction, not a verified fix until the rerun succeeds. The course container already has python3 and mutool, so the author assertions support either PDF text extractor without an apt installation. A manual video rerun succeeded after copying .ids into the HTML workspace. Existing test outputs can be checked without recompilation using python3 tests/regression/check-authors.py /tmp/ximera-smoke.XXXXXXXX (substitute actual output directory).

## Codespace results, 2026-12-02
User ran candidate 275e618 in actual v2.7.2-full course environment: 12/12 PDF and 12/12 HTML fixtures completed without reported compile failures; shared-default extra PDF case also completed. Video markup checks did not report failure. The old runner exited 1 solely for missing pdftotext. Reusing those exact outputs with 24a999e check-authors.py and mutool returned PASS for all author/footnote PDF and HTML assertions. MuPDF ICC support warnings were nonfatal. Initial docstrip output matched executable commands and reported only the recorded blank-line/comment differences. These differences are now reconciled from the pasted diff; exact-match rerun still needed. This is a direct compile smoke result, not proof of full bake, course-wide compatibility, actual server-side video credit, or all-option regressions.

User's second Codespace docstrip check on a3b4796 returned MATCH for all five generated files, exit 0.

## Option matrix and recovered-feature baseline
Run `bash tests/regression/run-option-matrix.sh` in the same course toolchain. This captures 27 cases with separate workspaces and a TSV manifest, including legacy option combinations and recovered feature fixtures. Record current behavior (including known bugs) rather than treating every legacy outcome as desirable. This matrix is compile-and-capture, not a finished visual/DOM equivalence comparator. Actual course checks: [COURSE_CHECKS.md](COURSE_CHECKS.md). Neither new runner nor course checks have been executed yet.

The first option-matrix execution failed for the common options.tex fixture in both backends with an unexpected unclosed abstract error, despite explicit matching environment tokens. Cause not yet established; no functional package code changed. The runner now prints failure logs, skips dependent HTML after a failed PDF, and stops if the default case fails. To execute only selected cases, use `XM_MATRIX_CASES='default recovered book-default' bash tests/regression/run-option-matrix.sh`.

## Successful option-matrix run
2026-12-02: fixed malformed `</end{abstract}` endings in options.tex and recovered.tex (2fb0420); the earlier matrix failures were fixture typos, not class failures. User reports all 27 PDF and 27 HTML cases PASS at /tmp/ximera-matrix.G1Y3JBOM. Preserve that directory and its manifest/toolchain records. No package implementation changed. These are compile results, not verified visual or DOM equivalence or every expected option semantic assertion.

Compare a later complete matrix to the saved baseline in the same environment:
```sh
python3 tests/regression/compare-matrix.py /tmp/ximera-matrix.G1Y3JBOM /tmp/ximera-matrix.NEW
```
Uses existing Python and mutool; compares same fixture inputs, PNG page renders at 144 dpi, extracted text, HTML token streams (attribute order ignored, data preserved) and generated HTML assets/sidecars. No PDF binary equality claim or link destination/metadata verification. A difference requires review, not automatic acceptance or proof of a bug. Self-comparison should match; separate candidate execution and full comparator validation pending. Use --cases to limit comparison.

Comparator self-check reported 27/27 MATCH, 0 require review (2026-12-02). First feature refactor candidate on work/feature-and-styling-refactor; compare its matrix against the saved baseline, not against itself. Keep all original fixtures unchanged for comparable inputs. Separate focused feature fixture outside the matrix fixture directory.

For the first feature migration run `bash tests/regression/check-choice-marks.sh`. It compiles a separate focused fixture with default and handout options, tests print mark counts, style hook, local scoping, stale correctness and the legacy setters, and checks correct/incorrect HTML spans independently of the print switch. Original matrix fixtures remain untouched. Pending actual target-toolchain execution.

Local isolated macro tests passed mark-count assertions for both default and handout settings and old/new representative choice PDF raster comparison at 144 dpi. Not a full Ximera or HTML test; use Codespace for exact source regeneration and actual candidate comparison.

Second migration: `bash tests/regression/check-presentation-switches.sh` checks answer format dispatch, local visibility, author preset/metadata, and break/numbering feature behavior in default and combined legacy option modes. New fixture remains separate from the 27 saved baseline inputs. Not yet executed in the target environment; batch focused checks instead of full matrix after each small feature.

Third migration: `bash tests/regression/check-block-visibility.sh` runs four small PDF preset cases and two HTML cases; checks extracted text for visible/hidden labels and nested content, feedback conditions, hint depth and preservation of online behavior. Existing Python plus mutool or pdftotext only. Local isolated article reproduction of the candidate environment macros passed nested and mid-environment feature toggle tests, including extracted visible/hidden content and balanced hint depth. Exact full Ximera compilation and generated-file check still pending. Run this and check-presentation-switches.sh together at the next targeted gate; no full matrix until a larger milestone.

Local old/new raster samples for seven legacy visibility preset combinations matched after preserving the old hidden-hint whitespace. These comparisons used isolated article macros, not full Ximera; actual target checks remain pending.

Fourth migration targeted gate: `bash tests/regression/check-response-switches.sh` (two PDF cases, one HTML case). Local isolated article using the candidate prompt/freeResponse macros and word-choice backend conditional compiled and verified nested suppression, hidden prompts in math, non-execution of hidden prompt body, execution of hidden free-response body exactly once, given responses remaining visible, and independent word-choice flag. This is not full Ximera/HTML or title output verification. New target fixture checks all those distinctions plus normal title numbering and HTML response/choice markup. Exact docstrip pending. Combine with check-presentation-switches.sh and check-block-visibility.sh; no full matrix at this checkpoint.

## Targeted checkpoint passed — 2026-12-02
User's actual Codespace run at 5cc0182 reported 5/5 exact docstrip matches and all three focused runners passed: presentation-switches (default and legacy-presets PDF/HTML, /tmp/ximera-presentation-switches.ZPqh0XWH), block-visibility (four PDF presets and two HTML configurations, /tmp/ximera-visibility.amsKyLg1), response-switches (two PDF and one HTML, /tmp/ximera-response-switches.8MbulIih). Total 8 PDF and 5 HTML compilations, all semantic assertions passed. Nonfatal MuPDF ICC warnings only. Together with prior first-feature verification, all 15 implemented switches have focused target-toolchain verification. Full original 27-case matrix comparison has passed only through de8abda, not the cumulative batches 2–4. Keep saved original /tmp/ximera-matrix.G1Y3JBOM and reserve full comparison for end of feature-control migration. Real-course bake, runtime video credit and promotion still pending. Next audit remaining class options and legacy switches, especially xourse ToC/inclusion page breaks/practice path labels and backend mode vs presentation. Keep structural title/sectioning migration separate.

## Remaining feature switches
Run `bash tests/regression/check-remaining-switches.sh`. Separate fixtures cover xourse default/legacy presets and shared printstyle overrides, scoped breaks and practice paths without suppressing inclusion; outcome display with retained .oc; PDF review command versus environment execution, alt/link and heading hooks, prompt decoration, section numbering, nesting frame aliases, printstyle loading, HTML cards/accessibility/outcomes and the alternate hint adapter. The runner uses a fresh temp directory, normal pdflatex and make4ht, Python 3 and pdftotext or mutool. It does not modify the saved matrix inputs. Candidate tests are prepared, not yet verified in the target toolchain.

## Feature migration comparison and local bake check
After the complete feature matrix, use `python3 tests/regression/test-compare-matrix.py` to test the explicit sidecar allowance. `compare-matrix.py` remains strict unless `--allow-feature-migration` is supplied; this permits only exact reviewed conditional substitutions inside the two named compiler-only exported definitions, reports them, and preserves all other checks. For the small actual bake comparison, run `bash tests/regression/check-baked-fixtures.sh /tmp/ximera-baseline` from the candidate checkout. The script compiles three representative fixture entrypoints and book dependencies through each checkout's LuaXake in isolated directories, verifies selected TeX/Lua files, checks final HTML for leaked compiler conditionals and compares final HTML tokens. It does not publish, change global symlinks or touch course files. This new runner requires the course toolchain and has not yet been run there. Browser runtime and real-course checks remain separate.

## Structural role fixtures
Run `bash tests/regression/check-structural-roles.sh` in the course Codespace. The runner checks book cover/title role counts, scoped practice override with unchanged ToC, grouped restoration, HTML card/part identity, nested PDF problem counters even when the style hook reads the current number twice or omits it, and restoration of a scoped number-style override; HTML numbering and IDs are asserted independently. It uses two PDF passes and direct make4ht, no publishing. New fixtures stay outside the original matrix inputs. Pending first target execution. For the structural full matrix, compare to the saved corrected feature baseline with `--allow-structural-migration` (strict mode is still default). `test-compare-matrix.py` tests both narrow migration allowances. See progress log for local isolated tests and commits. Use the existing bake runner with detached c664d40 as baseline to compare actual final HTML.

## Comprehensive styling fixture
Run `bash tests/regression/check-styling-hooks.sh` in the course Codespace. It compiles the same fixture in PDF with default and auto-loaded PDF printstyle, checks markers, counters and image execution, and compares direct HTML tokens and sidecars plus video/choice/image contracts. No publication. Original matrix untouched. Compare the full styling candidate strictly against /tmp/ximera-matrix-structural; baseline already includes prior migrations. Run check-baked-fixtures.sh with detached 1d5c091. Target execution pending.

## Selected-answer appendix fixtures
Run `bash tests/regression/check-answer-collection.sh` from the repository root in the normal Codespace. To include the additional actual randomized SageTeX test, run `XM_TEST_REAL_SAGE=1 bash tests/regression/check-answer-collection.sh` (requires sage and its sagetex Python module). The default run uses a synthetic .sout with cached fractions/integers, checks exact ordered external answer records for standalone and xourse fixtures, policy overrides, nested problem ordinals, auxiliary suppression, measuring passes and missing Sage cache, script sequence and counter stability, clean disabled PDF sidecar absence, and enabled/disabled direct HTML token/sidecar equality. Artifacts retained in a temporary directory; no publication. Fixtures and script are separate from the original matrix. First target run pending. Compare original matrix strictly against saved /tmp/ximera-matrix-styling-final and bake against detached 21a86d9 after focused tests pass.

### Verified selected-answer checkpoint (2026-12-06)
User's Codespace confirmed exact docstrip, focused default runner, strict 27/27 matrix and actual bake 3/3 at fe74e47. Manual real-Sage fixture passed on laptop (SageMath 10.10, SageTeX 3.5, TeX Live 2026) with explicit sage.all import, cache 62/63/64 and record 63, counter 3 and inline calls 0/1/2. The automated runner now strips SageTeX percent comments before parsing multiline cache labels; the corrected opt-in runner has not yet been executed. Real Sage may be executed separately from the TeX environment by transferring the generated .sagetex.sage and returning the matching .sagetex.sout (plus plot assets if applicable). Keep source, feature switches and cache aligned. See progress log for artifact paths and remaining full-course gates.


### Radical replay / string normalization checkpoint (2026-12-06)
At class commit a6b751c36a0d0a417d08e800185452b7887500de, the user ran check-generated.sh (all five exact matches) and check-answer-collection.sh in the course Codespace (/tmp/ximera-answers.PuuRQvWS). All focused assertions passed, including exact ordered replay records, legitimate identical answers, indexed/nested roots, align/align* static answers, course-style log alias normalization, mixed string/math typography, Sage invocation ordering/counter, and direct HTML/sidecar preservation. Actual Sage execution was skipped in this run. The replay fixture intentionally expects four Sage invocations in the radicand of an indexed root, not one; only appendix writes and ordinal increments are suppressed on replay. Do not deduplicate by value or collapse these cache slots. The alignment fixture does not yet exercise Sage inside align/align*.

The MAC1140 course checkpoint is 692187b95106e9eb064012d4e474d1efcff60ad3. Preserve the original fullText-answer-audit.tar.gz separately. From the previous 341 records, subtract 15 indexed-root replay records and recover five unsupported expressions (four log aliases and one composite Sage answer) for an expected 331 records; this is a target, not a verified count. A fresh generated Sage script must be executed on the laptop and its matching cache returned to the Codespace; do not mix it with the previous script's cache. Inspect actual alignment displays, especially Sage-bearing alignment environments, and reconcile audit records, cache labels, printed numbering and warnings before changing the printstyle. The previous full 27-case matrix and baked HTML checks preceded the latest course integration corrections; the focused pass is not a rerun of those checks. No production promotion.


### Resolved MAC1140 collector baseline (2026-12-06)
Class 2c523891ed7f604b59223a6db1fec4d874fe402d, course 692187b95106e9eb064012d4e474d1efcff60ad3. User ran exact docstrip and all default answer tests, including fresh uncached root replay (/tmp/ximera-answers.6mPhB7Gq); real Sage opt-in fixture skipped. Full uncached PDF pass 452 pages, then matching laptop-generated Sage cache returned and resolved PDF pass 472 pages, zero collector warnings. Archive fullText-answer-audit-corrected.tar.gz is separate from the original archive. Script SHA256 b61096a30cc165eeff47498990ec676d5bdecf19e86196876a507d6c86d56dfe before and after resolved build. Comparison to original script shows one insertion (p6ans1) and no deletions/reordering: 1260 to 1261 inline statements, 1254 to 1255 unique indices. Six repeated statements are the same dividend/divisor indices during three polynomial division align* measurements, with identical expressions, not six additional cache entries.

Independent inspection of the corrected archive: 331 unique candidate identities, 331 ordered answer records, 297 Sage-derived (286 unchanged normalized values, four log-to-ln and seven string wrappers), 34 static, 89 excluded encounters. Candidate and answer source/location/serial/ordinal fields agree, all records agree with the trace, all printed appendix labels agree in order, zero undefined Sage inline references. The three randomized align* displays on PDF p.268 render resolved dividends/divisors and intended blank quotient/remainder/divisor. All nine corresponding cached/collected answers verified, including independent polynomial identity and remainder-degree checks. The 33 source alignment environments are in 12 files, only these three contain Sage; other static alignments were inventoried but not individually visually inspected. Rendered appendix samples confirm ln (p.457), polynomial division answers (p.462), mixed fraction/number (p.465), DNE (p.471), and fractions (p.472). Existing appendix is one column, pp.455–472, with stale last-activity header; long practice URL on p.268 extends beyond page. These are printstyle issues, not collector failures.

Preserve this cache and archive for styling comparisons; no randomized regeneration needed for presentation-only changes if the generated Sage script remains identical. Do not promote production. Full post-correction option matrix and bake remain outstanding; use the preserved pre-collector/styling comparison references, separately from this course baseline.

## Housekeeping review gate (2026-12-07)

The generated class/adapter files are being reviewed directly; do not run docstrip to overwrite them until the review is accepted and migrated to the .dtx sources. The separate optional answer collector is out of scope for this gate.

The 81b973e focused housekeeping test passed on the laptop. The next candidate retires the old Go-xake callbacks and makes the xake class option warning-only. It also updates older focused tests: use explicit fixture markers to assert class presets, independent feature setters for local changes, the relocated xmShowXourseTOC switch, and the newly specified collection author inheritance. The old nesting-frame implementation was deliberately removed, so the two recovered-frame matrix cases are retired, not treated as passing. The original authored matrix fixtures and remaining 25 case definitions are unchanged.

Run from the candidate checkout (stop at the first failure):

    bash tests/regression/check-housekeeping-review.sh &&
    bash tests/regression/check-choice-marks.sh &&
    bash tests/regression/check-presentation-switches.sh &&
    bash tests/regression/check-block-visibility.sh &&
    bash tests/regression/check-response-switches.sh &&
    bash tests/regression/check-remaining-switches.sh &&
    bash tests/regression/check-structural-roles.sh &&
    bash tests/regression/check-styling-hooks.sh &&
    bash tests/regression/run-smoke.sh

After the focused tests, capture the new 25-case PDF/HTML matrix:

    env -u XM_MATRIX_CASES bash tests/regression/run-option-matrix.sh /tmp/ximera-matrix-housekeeping

Use the previously saved styling baseline in the same environment if available. Compare the 25 common cases explicitly (the old baseline still has the two retired frame cases); preserve the strict comparator and review each difference. The xake PDF presentation and documented nooutcomes/author behavior are intentional changes, not a general allowance for unrelated differences. Do not compare different TeX engine installations as though their raster outputs are identical. If a compatible saved baseline is unavailable, create a separate detached pre-housekeeping baseline worktree and compile there. Baked HTML comparison uses check-baked-fixtures.sh with the baseline worktree; no serving or publishing is needed. The answer-collection fixtures and generated-file consistency check remain separate until their respective implementation/source-sync stages.


Review-stage validator/free-response/Sage retirement checks: `check-block-visibility.sh` checks the grouped validator compatibility environment and feedback conditions, `check-response-switches.sh` checks legacy/key syntax, local nesting and a false preamble default, `check-styling-hooks.sh` exercises the retained Python and code listing hooks, and `check-answer-collection.sh` checks supported individual validators and cached Sage (set `XM_TEST_REAL_SAGE=1` for actual Sage). The recovered matrix fixture intentionally no longer contains the retired embedded Sage widget; compare the recovered cases with that intentional fixture change in mind. Do not run docstrip synchronization until the manual review is complete.

Canonical foldable review batch: run `bash tests/regression/check-foldable.sh` for title shorthand, scoped state, nested HTML, fixed markup classes and PDF body preservation, plus invalid options. Run check-styling-hooks.sh and check-remaining-switches.sh for changed fixtures. The original activity matrix fixture has intentionally migrated its accordion to foldable; HTML/PDF differences in that block and removal of obsolete .xmjax accordion definitions must be reviewed, not treated as accidental regression. Live browser and baked MathJax tests still required.

Babel localization review batch: run `bash tests/regression/check-localization.sh` for default English without Babel, supported dictionaries, missing-language English fallback and warnings, dialect aliases, scoped switches and PDF/HTML label probes. Requires the fixture's Babel language packages.

B60 course defaults: `bash tests/regression/check-default-files.sh` tests optional shared preamble, PDF printstyle and online CSS, parent paths, nearest file, custom names, opt-outs, xourse and tikzexport. Full LuaXake bake check is separate.

### Batch regression runner
Run `XM_TEST_REAL_SAGE=1 bash tests/regression/run-regression-batch.sh` for the complete pre-docstrip gate. Optional positional suite names (without extensions) select a subset. Each suite runs in a separate process, keeps its own fail-fast assertions, and writes combined stdout/stderr to a per-suite log in the printed batch directory. The batch continues on nonzero exit, prints a TSV manifest and returns nonzero if any suite failed. Actual Sage execution is opt-in via the existing environment variable. The full option matrix is captured in the batch directory with XM_MATRIX_CASES cleared and XM_MATRIX_KEEP_GOING=1, allowing independent later cases to run after a failed default control; HTML still skips when prerequisite PDF sidecars may be incomplete. Source regeneration and baseline/bake comparisons remain separate.

### Detailed migration output diagnostics
Use `python3 tests/regression/review-output-differences.py BASELINE_MATRIX CANDIDATE_MATRIX BAKED_OUTPUT NEW_REPORT_DIRECTORY` after existing matrix and bake runs when intentional fixture migrations block strict comparison or console diffs are truncated. Reports include full source, raster change summaries, PDF text, HTML token and changed text-sidecar diffs, plus all baked HTML files and MathJax script lines. The strict comparator still refuses differing source inputs; the diagnostic path never counts mismatched input cases as matches. A REVIEW entry means inspect differences, not a failed compile; ERROR means report generation encountered missing/invalid data. No recompilation or source changes.

## HTML adapter review: HaLLMos, grouped validator and opt-in footnotes

Run `bash tests/regression/check-html-review.sh`. Direct HTML and actual LuaXake bake cover documents without embeds or footnotes, multiple HaLLMos uses (grouped first invocation), warning-only grouped validators with intact bodies and individual answers, default inline footnotes, opt-in popover footnotes, and mixed/scoped use with shared numbering. PDF checks preserve authored content and compare text with the option off/on. The existing author/footnote smoke tests still check the default behavior. No publishing.

To try the experimental overlay, place `\xmUsePopoverFootnotestrue` in the activity preamble or shared xmPreamble.tex (after documentclass). The default is false; `\xmUsePopoverFootnotesfalse` restores inline notes, including in a local group. Both forms leave PDF behavior unchanged. Existing inline styling and fncolor remain; the overlay uses the browser's Canvas/CanvasText colors, customizable with .xm-footnote-marker and .xm-footnote-content in course CSS. Native popover handles opening/closing; the shared runtime positions the overlay and provides a nonnative inline fallback. If JS fails, unsupported-browser content remains visible and native popovers remain usable (centered if positioning is unavailable). This is an experimental option until actual published-page browser, keyboard, screen-reader and mobile checks pass. See review notes Sections 79–82 for the remaining live tests; YouTube production blocker remains separate.


## Verified integrated DTX synchronization checkpoint — 2026-12-10

Jason's laptop ran the complete integrated test suite at implementation SHA 88b8aa60bf6d148e60d6e7746a944cabdf483390. User-supplied terminal logs confirm:

- `bash tests/regression/check-generated.sh`: 11/11 exact matches, exit 0, including both extraction drivers and ximera.ins. Scratch: /tmp/ximera-docstrip.8GPPk3xw.
- `XM_TEST_REAL_SAGE=1 bash tests/regression/run-regression-batch.sh`: all 18 registered suites PASS, exit codes 0, zero failed. Batch: /tmp/ximera-regression-batch.UnGxQshh; manifest.tsv, commit.txt, per-suite logs and matrix preserved there.
- Option matrix: 25/25 PDF and 25/25 HTML cases PASS (including combined presets, collection options and recovered fixtures). Matrix: /tmp/ximera-regression-batch.UnGxQshh/matrix.
- Styling: default and customized PDF body/style markers passed; printstyle does not affect direct HTML, tested sidecars or tested online contracts. Scratch: /tmp/ximera-styling-hooks.MdO4T5S3.
- Answer collection: exact ordered records, Sage call ordering, indexed radical replay, disabled collector, HTML independence and actual instantiated Sage value/appendix record match PASS. Scratch: /tmp/ximera-answers.Ou4QFirZ. Collector remains deferred from wave 1.
- HTML review: direct and actual baked inline/popover fixtures, loader, validator fallback, footnote associations and PDF equivalence of footnote modes PASS. Scratch: /tmp/ximera-html-review.C3udCXY2.
- `bash tests/regression/check-cfg-bake.sh`: actual LuaXake book and child activity CSS/metadata contract PASS, including literal course CSS, separate preamble, abstract and absent legacy asset links. Scratch: /tmp/ximera-cfg-bake.yofOvRh1.

This establishes the integrated candidate's exact regeneration and regression gate, not a new strict baseline-vs-candidate output comparison or proof of browser/AT/server grading compatibility. Fresh differential output comparison and final default-value comment audit remain outstanding. Future foundational PRs need individually applicable tests against their actual upstream bases and heads. The YouTube production grading migration remains a separate release gate. No upstream PR submission or merge has occurred. Preserve the tested SHA; subsequent documentation-only commits do not constitute fresh test runs.
