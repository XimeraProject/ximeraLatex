# Full Ximera refactor — integration testing

Common upstream base: 408f0563652036b79b73f1d6505a19a0eaab6fe3 (accepted regression infrastructure, feature gateways, PDF style hooks, HaLLMos).

This integration candidate combines the following four independently testable batches:

| Batch | Branch | Included changes |
|---|---|---|
| A | testing/core-maintenance | Namespace/metadata/hyperref housekeeping, standalone removal, obsolete Sage widgets retired, optional course files and literal CSS, MathJax RGB export |
| B | testing/authoring-improvements | Free response given option/default and Babel localization |
| C | testing/interactive-improvements | Grouped validator warning-only fallback, passive Sage plots and YouTube iframe API |
| D | testing/accessibility-disclosure | Canonical foldable, deprecated expandable wrapper, localized disclosure/footnote labels, accessible hint headings and inline/popover footnotes |

Test the full branch first. If an issue is found, try the relevant batch from the same base to distinguish a feature problem from an integration interaction. All four batches use the same upstream baseline; merge history is not a recommendation to merge to master without review. The full candidate intentionally excludes the optional answer collector and shared online styling hooks. Original reviewed integrated reference: 88b8aa6; that reference passed actual Docstrip, 18 regression suites, PDF/HTML matrices, real Sage and CFG bake. These reassembled branches are new candidates and have not yet passed isolated checkout tests.

## Author-visible changes
- Use \xmTag for metadata; native \tag works in equations. Experimental clearEnv/hideEnv no longer extracted. Legacy standalone assets and sageCell/sageOutput removed; ordinary SageTeX preserved.
- Optional files xmPreamble.tex, xmPrintstyle.sty, xmCSS.css have independent controls and shared lookup. CSS is read literally.
- Free responses default to given=true; use [given=false] or set \xmFreeResponseDefaultGivenfalse for the prior default.
- Legacy group validator code is ignored with a warning. Individual answer validation unchanged.
- Use \begin{foldable}[title={Title},initial=closed] ... \end{foldable}; initially open by default. All PDF body content remains visible. Deprecated expandable accepts two optional braced legacy groups, ignores old class and forwards second title; simple no-argument form works unless content begins with ambiguous brace groups. No separate legacy accordion renderer. Hints retain server contract.
- Footnotes default to inline; opt in to popovers with \xmUsePopoverFootnotestrue.
- The YouTube player API migration requires UF server grading compatibility before UF production deployment.

## Run tests
From repository root, with a matching TeX installation, Poppler, Python, Bash, TeX4ht/make4ht and LuaXake:

    bash tests/regression/check-generated.sh
    bash tests/regression/run-regression-batch.sh
    bash tests/regression/check-course-css-bake.sh
    bash tests/regression/check-sageplot.sh
    bash tests/regression/check-cfg-bake.sh
    bash tests/regression/check-html-review.sh

SageTeX is optional for ordinary installs; Sage plot testing requires it. Perform actual Sage computation and representative course comparisons separately. The runner's explicit all-candidate profile has additional inherited tests; diagnose applicability and failures rather than blanket ignoring them. Rebuild generated outputs from authoritative DTX with actual Docstrip if mismatches arise. Use the branch's own TeX input paths, verify recorder logs, preserve scratch directories. Test keyboard, assistive technology, real embed runtime and grading separately; local compile/markup checks cannot prove them. Do not publish production content as part of tests.

Jeffrey Kuan's PR #272 describes native disclosure, localized labels, accessible hint headings and enlarged click targets. These ideas are adapted and credited, not a wholesale merge of the stale PR. Its retrieved source patches differ from its description; broader theorem heading work remains to be reviewed. See Batch D guide for wrapper limitations.

Report branch, exact SHA, toolchain, command, minimal reproducer, expected and actual results and log paths. This is a testing candidate, not release approval.
