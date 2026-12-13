# Styling reference — initial module inventory
Existing mechanisms and proposed direction; not an implemented hook API. Each module gets deeper review with signatures, scope, defaults, backend, generated targets and regression tests. No decorative hooks required for internal computation.

| Modules under src/ | Initial review |
|---|---|
| options, optionsxourse | Presets, load order; features.dtx proposed |
| packages, pagesetup | Standard geometry/font/page-style/list integration; titleps, titletoc, enumitem |
| title, sectioning, activity, abstract | Separate role selection and structural processing from rendering; ToC, header marks, counters, references, inclusion |
| problem, makeCounter | Shared createProblemEnv, problemEnvironmentStart/End, problemNumber; separate increment/retrieval, preserve nested numbering |
| theorems | amsthm; preserve environment identity, optional title, numbering and HTML |
| answer, choice | Existing answer formats; marker/choice layout, visibility, collection, given semantics |
| hints, feedback, solution, freeresponse | Visibility and paired begin/end presentation; optional args, verbatim |
| outcomes | preOutcomeLine, postOutcomeLine, preOutcomeBlock, postOutcomeBlock, outcomeHeader; verify .oc lifecycle in nested documents |
| image | Width, alignment, default size, alt text and graph layout |
| only, suppress, clearEnv, hideEnv | Backend conditionals, prompt and suppression; distinguish executing from skipping |
| link, labels, hyperref, footnotes | Links, footnotes, reference anchors; preserve expandable footnotes |
| interactives/video, desmos, geogebra, google, graph, include, doenet | PDF fallback/resource renderer separate from embed semantics; include recovered HaLLMos support |
| interactives/javascript, sagemath, verbatim, jax | Computational vs displayed code, inert SagePlot HTML, validators, MathJax export |
| dialogue, foldable, accordion, xkcd | Presentation and disclosure/embed behavior |
| instructornotes, graded, ungraded, leash | Visibility and grading structure |
| enumerate, proof, macros, textcolor, css if present | Standard LaTeX integration, spacing, numbering, math style, colors |
| metadata, localization, logo, banner | Metadata/translation vs presentation |
| preamble, tikzexport, html, ending, utilitymacros | Loading/export boundaries and helpers |
| validators/* | Registration/extraction, online correctness; several entries historically inactive |

Existing answerFormatDots, answerFormatLine, answerFormatFlexibleLine, answerFormatFlexibleBox, answerFormatPlain, answerFormatBlue, answerFormatBoxed, answerFormatBoxedGiven, handoutAnswerFormat, defaultAnswerFormat, givenAnswerFormat, answerFormatLength provide a good starting point.
xmDefaultPreamble, xmDefaultPrintstyle, xmDefaultGraphicsPath have timing constraints. Automatic printstyle loads inside ximera before xourse finishes. pdfOnly skips argument execution in HTML, while onlyPdf groups in PDF and executes in a discarded box in HTML. Use explicit PDF-only style load after class for fullText.
Proposed title hooks: xmPrintBookTitle, xmPrintPartTitle, xmPrintChapterTitle, xmPrintActivityTitle, xmPrintPracticeTitle, xmActivityTitleFont, xmBeforeActivityTitle, xmAfterActivityTitle, xmAbstractFormat. Signatures TBD; role selection must not blindly redefine headings.

## MAC1140 acceptance
Physical A4 portrait color perfect-bound paperback; mirrored margins (30 mm inside, 20 outside/top, 22 bottom provisional); balance readability and price. Print-only printStyle.sty from fullText.tex, with online accessibility intact. Treat prior book as replacement/revision in spirit; separate ISBN if required. Old preamble style and manual are historical inspiration. Use QR codes with compact captions More practice / Watch lecture / Interactive graph, front-matter explanation and stable public URLs; scan-test. Instantiate randomized exercises via separate SageTeX run and cached .sout, plus QR for unlimited practice. Suppress inline answers/marks/automated feedback but preserve given answers and intentional worked examples. Optional generated answer appendix, section/practice/problem/subanswer IDs; start four columns, compare three/five; preserve math on one line where feasible, wrap/span exceptions. Hybrid sectionReference(label, online fallback) with automatic PDF references and standalone fallback. Standardize underlying heading semantics when helpful in both modes. Cover separately. Use public API only; add general hooks for genuine gaps.

## Candidate author attribution hook
The baseline reconciliation branch introduces `\xmAuthorAttributionFormat{author data}` for ordinary activity PDF title attribution; its default prints `Author(s):` followed by the data in the bottom insertion area, independent of footnote marks. Not yet promoted to development; full candidate PDF/HTML regression pending. Book cover and chapter/section title presentation remain unchanged until title refactor.

First implemented choice style hook: `\xmCorrectChoiceMark` (zero arguments; default `\checkmark`), called only for a correct visible PDF mark. Override with `\renewcommand{\xmCorrectChoiceMark}{...}`; keep math/text compatibility. The visibility switch `\xmShowCorrectChoiceMarksfalse` is independent of the symbol and handout presentation. List and inline spacing are maintained by the owning renderers.

Third migration: label hooks `\xmHintLabelFormat`, `\xmSolutionLabelFormat`, `\xmInstructorIntroLabelFormat`, `\xmInstructorNotesLabelFormat` (zero arguments), `\xmFeedbackLabelFormat{translated feedback condition}` (one argument, preserve literal/detokenized behavior); corresponding `\xmHintBodyFormat`, `\xmSolutionBodyFormat`, `\xmFeedbackBodyFormat`, `\xmInstructorBodyFormat` (zero arguments); `\xmAfterInstructorBlock` (zero arguments). Defaults reproduce existing labels, body font and bottom rule. These are presentation hooks; existing HTML adapters remain unchanged, and solution/instructor HTML use the same labels by default. Keep semantic state and open/close groups outside hooks.

Fourth migration hooks: `\xmPromptBodyFormat` (default gray!50!black), `\xmFreeResponseLabelFormat`, `\xmGivenFreeResponseLabelFormat` (existing translated bold labels with spacing), `\xmFreeResponseBodyFormat` (empty). The new feature switches are separate from these hooks. Prompt transparency in xake/HTML and freeResponse HTML adapter are unchanged. Activity numbering remains normal-title presentation only until the title/sectioning refactor.

\xmPracticePathFormat{path} (one argument) prints the practice filename by default using texttt/detokenize; visibility is independent.

Existing xmNestingFrameColor and named palette remain the frame styling interface. The new independent frame/color booleans are initialization-time controls.

\xmLinkFootnoteText{link text}{url} controls named-link footnote content, not link or footnote creation. \xmPrintedAltTextFormat{description} controls the visible printed alternative text (including default font and color).


\xmHtmlOnlyBodyFormat is the zero-argument PDF review formatter, default red!50!black; defined in both backends for shared-preamble customization, called only by the PDF review renderer.

## Structural title and inclusion hook API (candidate)
The activity title dispatcher owns counter updates, anchors, ToC writes, author note and historical reset ordering. chapterstyle and sectionstyle select a named PDF processor (and retain the legacy restoration of the public dispatcher if previously replaced); HTML/TikZ role markers remain chapter and section. Book cover remains a separate one-shot processor so othermaketitle keeps its historical meaning. Ordinary LaTeX part and normal heading implementation is not replaced. Use native LaTeX heading mechanisms; Ximera loads titleps for page styles, not titlesec, to retain heading tagging. A practice is a distinct scoped inclusion role, but does not acquire a new numbering/reset policy. Existing practice tiles without maketitle do not suddenly acquire a title.

| PDF hook | Arguments / default |
|---|---|
| `\xmBookTitleFormat` | 3: title, author, date; existing centered cover |
| `\xmActivityPretitleFormat`, `\xmChapterPretitleFormat`, `\xmSectionPretitleFormat` | 1: pretitle; respective legacy font and spacing, independently overridable |
| `\xmActivityTitleFormat` | 3: number (empty when hidden), separator tokens (legacy hspace), title |
| `\xmChapterTitleFormat`, `\xmSectionTitleFormat` | 2: formatted number, title; existing chapter and section heading fonts |
| `\xmPracticeTitleFormat` | 4: inherited role name activity/chapter/section, formatted number (possibly empty), title, default role renderer invocation; default executes argument 4 once |
| `\xmTitleAbstractFormat` | 1: abstract body; legacy noindent italic and preceding skip; execute body once when preserving default behavior |
| `\xmAfterTitleAbstract` | 0: legacy paragraph/end spacing; counter resets remain in processor |
| `\xmActivityToCFormat`, `\xmChapterToCFormat`, `\xmSectionToCFormat` | 2: formatted number (empty for unnumbered activity), title; expandable or appropriately protected for ToC writes; no counters, labels or writes in hook |
| `\xmRunningTitleFormat` | 3: number, separator tokens, title; evaluated at shipout; default slanted text |
| `\xmRunningPageFormat` | 1: page representation; default identity |
| `\xmSectionRoleHeadingStyle`, `\xmSectionRoleSubheadingStyle` | 0: legacy font declarations for section-role internal headings; semantic remapping occurs at title processing, not inside the font hook |
| `\xmProblemHeadingStyle`, `\xmProblemBodyFormat` | 0: legacy sans bold heading and slanted body |
| `\xmProblemLabelFormat` | 1: untranslated label key; default translates and adds legacy separator |
| `\xmProblemNumberFormat` | 1: number renderer (read-only w.r.t. problem-depth counters); default typesets argument once; omitting or repeating it must not advance the count |

Use `\renewcommand` for these hooks in PDF styles. The first argument of a numbered heading is a representation token list, not necessarily fully expanded text; keep the metadata/number arguments intact if using default rendering. New hooks are not HTML markup APIs. Book-specific presentation hooks are now defined by ximera before shared preamble and automatic printstyle loading (styling pass); xourse still owns cover processing and inclusion. The internal practice state is not a public visibility feature. The legacy public `\problemNumber` still advances on a direct call, and explicitly overriding it retains the old label path; prefer the new format hook for new styles. Counter primitives and nested reset are shared with HTML, but its existing numbering representation (leading space and depth limit) remains backend-specific. Native headings, parts and ToC layout can continue using LaTeX/titletoc; comprehensive styling work is the next phase. No output changes intended; consolidated verification pending.

## Structural API regression checkpoint
The structural implementation at 1d5c091 passed the complete 27-case comparison against the verified feature baseline, with only the explicitly reviewed two compiler-only sidecar extractions, and exact final baked HTML comparisons for all three fixtures. Earlier book role and ToC focused assertions passed; the corrected problem-hook fixture and subsequent focused rerun results have not been supplied. The structural hooks above are the starting point for comprehensive styling; preserve their documented contracts and default output. No promotion or full course validation yet.


## Comprehensive PDF styling API (candidate)
These are presentation controls, not feature switches. Use \renewcommand to override macros and native package commands for lengths, colors, fonts and layout. The default PDF printstyle can customize book-specific hooks before the xourse class finishes. Hooks normally evaluate at rendering time; nesting-frame installation and grayscale palette selection occur at begin-document. Keep paired begin/end hooks compatible throughout an environment, retain the required list/item interface, and execute content arguments once unless deliberately changing presentation. No new collection or suppression behavior is introduced.

### Answers and choices

| Public control | Arguments and default |
|---|---|
| \xmAnswerRuleThickness | 0: 0.4pt; fixed and flexible answer lines |
| \xmAnswerFlexibleScale | 0: 2; flexible line/box scale, valid for both calc and graphicx |
| \xmAnswerColor | 0: blue; used by answerFormatBlue |
| \xmGivenAnswerAnnotation | 0: scriptstyle roman given; math-mode annotation |
| \xmAnswerDots | 0: two ellipses; used by answerFormatDots |
| \xmChoiceListMarkFormat, \xmChoiceInlineMarkFormat | 0: existing spaced/inline checkmark and whitespace handling |
| \xmChoiceItemFormat | 1: authored body; identity for ordinary list/inline choice |
| \xmMultipleChoiceLabelFormat, \xmSelectAllLabelFormat | 0: translated small bold heading with colon |
| \xmChoiceListBegin, \xmChoiceListEnd | 0: matched enumerate pair; must support item |
| \xmWordChoiceOpen, \xmWordChoiceSeparator, \xmWordChoiceAfterItem, \xmWordChoiceClose | 0: legacy parentheses, slash, negative spacing and whitespace |

Existing handoutAnswerFormat, defaultAnswerFormat, givenAnswerFormat and answerFormatLength remain the selection/length interface. Correct-only wordChoice and online correctness/ID processing remain unchanged.

### Theorems, problems, proofs and auxiliary blocks

| Public control | Arguments and default |
|---|---|
| \xmTheoremBodyStyle | 1: environment name; normalfont |
| \xmTheoremHeadingStyle | 1: environment name; bfseries |
| \xmTheoremNoteStyle | 1: environment name; medium upright note |
| \xmTheoremHeadingPunctuation | 1: environment name; period |
| \xmTheoremHeadingGap | 1: environment name; 5pt plus 1pt minus 1pt |
| \xmTheoremBeforeSkip, \xmTheoremAfterSkip | 1: environment name; topsep and effective before-skip |
| \xmTheoremHeadingFormat | 4: environment name, translated label, number token list, optional note; native plain heading with thmname/thmnumber/thmnote |
| \xmProblemListBegin, \xmProblemListEnd | 0: matched trivlist pair; must support item |
| \xmProofLabelFormat | 1: optional proof title or proofname; existing italic bold label and spacing |
| \xmBlockListBegin, \xmBlockListEnd | 1: hint, solution, feedback, instructor or freeResponse; matched trivlist pair, visible blocks only |
| \xmNestingGrayscalePalette | 0: defines legacy grayscale levels I–IV (0/35/70/105 RGB) at begin-document |
| tcolorbox style xm nesting frame | existing enhanced,breakable,colframe=xmNestingFrameColor,colback=xmBackground |

The PDF theorem style retains amsthm counter/ref/optional-note processing; the HTML style remains definition. Expand the environment-name token before dispatching by role. Use native amsthm heading macros to suppress empty name/number/note parts. The existing qedsymbol remains the proof-marker control. Instructor intro/notes share the list role but retain distinct label hooks. Hidden blocks retain existing execution/discard semantics. To customize enabled frames, append settings using \tcbset{xm nesting frame/.append style={boxrule=.6pt}}. The grayscale palette hook runs only when grayscale frames are enabled; ordinary preamble color definitions for those levels would otherwise be overwritten. Colored palette names and xmBackground remain xcolor controls. Nested-unbreakable-frame caveat remains.

### Images, disclosure and continuous layout

| Public control | Arguments and default |
|---|---|
| \xmDefaultImageWidth | 0: 3in; explicit width wins |
| \xmImageFormat | 2: effective width, body; centered resizebox, body once |
| \xmDialogueLabelFormat | 1: speaker; bold label with colon and labelsep |
| \xmDialogueBegin, \xmDialogueEnd | 0: matched description pair |
| \xmBeforeFoldableStyle, \xmFoldableBodyBegin, \xmFoldableBodyEnd, \xmAfterFoldableStyle | 0: empty PDF layout hooks |
| \xmFoldableTitleStyle | 1: authored title; defaults to a bold paragraph, called only for a nonempty title |
| \xmBetweenActivities | 0: par and topsep; continuous activity layout only |

Book cover, practice path and between-activity hooks now initialize before automatic printstyle loading. Author-supplied image bodies may have side effects; do not duplicate them. Alt text remains independent.

### Printed web resources and code

| Public control | Arguments and default |
|---|---|
| \xmResourceLinkFormat | 3: role, literal destination token list, legacy renderer invocation; executes argument 3 once |
| \xmYouTubeFormat | 1: video ID |
| \xmDesmosFormat, \xmDesmosThreeDFormat, \xmGeoGebraFormat, \xmDoenetFormat | 3: ID, width, height (legacy PDF syntax) |
| \xmGoogleSheetFormat | 5: ID, width, height, gid, range; legacy PDF destination |
| \xmGraphFormat | 2: options, expression; text Graph of expression |
| \xmInteractiveFormat | 2: options, script path; Interactive placeholder; ID recording outside |
| \xmHallmosFormat | 2: optional metadata, statement; statement between xmHallmosBegin/End |
| \xmHallmosBegin, \xmHallmosEnd | 0: par/noindent, par; also used by hallmosEnv |
| \xmXkcdFormat | 1: original argument; identity |
| \xmInlineJavaScriptFormat | 1: code token list; detokenized monospaced box |
| \xmCodeListingOptions, \xmPythonListingOptions, \xmJavaScriptCodeListingOptions, \xmJavaScriptListingOptions | 0: FancyVerb key lists, legacy numbers left, frame lines, label and labelposition topline; instance keys applied after defaults |
| \xmInlineMathStyle, \xmLimitStyle | 0: displaystyle; PDF math declarations |

Generic resource roles are youtube, desmos, desmosThreeD, geogebra, doenet, googleSheet. Destination is the original PDF fallback URL (Google Sheet excludes gid/range; the specific hook receives them). A course can implement a QR renderer in the generic hook without altering authored commands or HTML player/iframe markup. No QR dependency or course URL policy added. Native FancyVerb scanning, starred variants and optional keys remain intact; do not collect verbatim bodies to style them. HTML code execution remains unchanged.

### Native controls and intentionally unchanged modules
- Use standard geometry, font commands, setlength, enumitem/setlist, native LaTeX heading customization, titletoc, titleps, fboxrule/fboxsep, qedsymbol and hyperref/hypersetup rather than redundant wrappers for ordinary page layout, part/section headings, lists, proof marker and link/footnote appearance.
- Existing outcome, author, hint, solution, feedback, response, instructor, link-note, alt-text, prompt and foldable title hooks remain independent of visibility.
- HTML styling remains CSS-driven; existing CSS classes and xmCSS provide the interface. Do not change HTML structure to change appearance.
- Metadata, localization, presets, loaders, counters, grading semantics, validators, Sage execution, suppression and export are not presentation code. Graded/ungraded remain no-op PDF roles. Answer collection remains deferred.

Target-toolchain default-output and styling-override verification is pending.

## Comprehensive styling default-behavior regression checkpoint
At 21a86d9 the corrected styling implementation passed the complete strict 27-case PDF/HTML matrix and all three actual baked HTML comparisons against the structural baseline 1d5c091. No new comparator allowances. This confirms default output equivalence for the compared fixtures; the new customized printstyle fixture and other focused rerun logs have not been supplied, and actual full-textbook printstyle integration remains pending. Public hook signatures above remain the candidate styling interface for subsequent work.

## Selected-answer appendix hooks (candidate)
\begin{multicols} is used only when the author loads multicol; default otherwise is a single column. The default title is Answers to Selected Problems. \xmAnswerAppendixTitle and \xmAnswerAppendixColumns (4) are values. \xmAnswerAppendixHeading, \xmAnswerAppendixBegin, \xmAnswerAppendixEnd are zero-argument rendering hooks. Keep begin/end paired. \xmAnswerAppendixLabelFormat{title context}{hierarchical problem number}{answer ordinal} defaults to context: problem (ordinal); \xmAnswerAppendixEntryFormat{formatted label}{formatted value} defaults to a bold label followed by the expression in a paragraph; \xmAnswerAppendixValueFormat{math tokens} defaults to \ensuremath. All evaluate at replay time and may be redefined with normal LaTeX commands. \xmAnswerRecord{context}{problem}{ordinal}{resolved value} is the file replay record, not an authoring command. The former experimental box snapshot format is superseded. No default automatic column spanning or oversized-answer handling; author may select fewer columns or override entry layout. Compact book formatting, long-equation line breaking, tagged PDF and standalone answer-key workflows remain to be verified. No changes to online styling.

### Canonical foldable (review-stage implementation)
The only general-purpose disclosure environment is `foldable`. PDF hooks are `\xmBeforeFoldableStyle`, `\xmFoldableTitleStyle{title}`, `\xmFoldableBodyBegin`, `\xmFoldableBodyEnd`, and `\xmAfterFoldableStyle`. They never control online visibility. All bodies print regardless of initial state. Default title formatting is a bold paragraph; no box or mandatory decoration. The empty title has no PDF heading. Online markup is native details/summary, with `xm-disclosure` on details and `xm-disclosure-content` on the body. The untitled online label is configurable via `\xmFoldableDefaultTitle` (default Additional content). Keep legacy runtime selectors off the outer element. Instructor bottom decoration now resides in its own existing style hook rather than a public hung command.

### Optional course-level style files
Use `xmPrintstyle.sty` for PDF-only styling and `xmCSS.css` for HTML-only styling. Both load automatically when found, with `xmPreamble.tex` supplying shared definitions first. The common class loader checks the existing TeX search paths. CSS is read as text in ximera.cfg and embedded outside the MathJax preamble container; it is not LaTeX input and does not replace generated .xmcss or published global.css. For load timing, custom filenames and opt-outs, see FEATURE_REFERENCE.md.

### Built-in default page and paragraph layout
`\xmDefaultPageLayout` and `\xmDefaultParagraphLayout` are zero-argument initialization hooks, applied once in class initialization before the optional shared preamble and printstyle. Their defaults reproduce the historical Ximera settings: odd/even side margins 62pt, text width 345pt, header height 14pt, paragraph indent 0pt, paragraph skip 5pt. Both backends receive these defaults, as before housekeeping. Authors may predefine the hooks before `\documentclass`; in `xmPreamble.tex`, `xmPrintstyle.sty`, or the ordinary document preamble, use normal `\setlength` assignments or a suitable layout package. A later hook redefinition alone does not rerun initialization. There is no late automatic reset, and no required external printstyle. Existing independent formatting hooks and intentional feature/structural changes remain in effect.

The default PDF `\xmProblemNumberStyle` also preserves the historical label-box spacing: two extra font-relative spaces before the read-only number (three at the first use of a new nesting depth) and one after. The heading itself supplies a single ordinary separator. This reproduces the old counter renderer's incidental glue without advancing any counter during formatting. Redefining this hook to `\xmReadProblemNumber` gives the compact version; custom number styles remain independent of the HTML numbered attribute and appendix records.

### Tagged PDF heading compatibility

Ximera now loads `titleps` directly instead of `titlesec` with the `pagestyles` option. `titleps` retains the page-style API used by the class while leaving native LaTeX heading tagging intact. With the tested TeX Live 2026 tagging setup, `titlesec` produced ordinary paragraph tags instead of H1/H2 even when veraPDF reported PDF/UA-2 conformance. Do not load `titlesec` in a tagged-PDF printstyle; prefer native LaTeX heading mechanisms compatible with the installed tagging implementation. Existing untagged printstyles that rely on `\titleformat` or `\titlespacing` no longer receive those commands implicitly and must migrate or explicitly opt into their own legacy package setup, with compatibility testing. This is an intentional accessibility-driven change in the implicit package contract, not a change to Ximera's authored heading syntax.


### Tagged PDF title formatting

The six default activity/chapter/section title and pretitle renderers use
a locally scoped `\raggedright` declaration, not an unpaired `\flushleft` environment-opening
command. Keep the terminating paragraph inside the local group. If an
author chooses a list-based alignment environment, balance its begin/end
operations. Formatting hooks must not introduce unbalanced tagged
paragraph hooks. The change addresses title compilation, not semantic
chapter/section heading levels. Existing visual spacing should be checked
against representative untagged PDFs.
