# Accessibility regression tests

Read the [executive summary and detailed report](ACCESSIBILITY_REPORT.md) first.
This independent, **opt-in** suite preserves known failures rather than suppressing them.
It does not modify production code, run automatically in existing CI, or require adoption
of proposed fixes A01/A02. A nonzero test status is evidence to investigate, not
automatically a new regression. Neither a validator pass nor matching baseline failures
establishes full accessibility.

## Requirements

Use the same installed toolchain for comparisons. The investigation used TeX Live 2026
(LuaLaTeX), Python 3.10+, veraPDF with PDF/UA-2 (ua2) support, Poppler (pdfinfo/pdftotext),
qpdf, TeX4ht/make4ht and LuaXake. Browser tests additionally need Playwright/Chromium.
Install the optional pinned MathJax and axe packages outside the source tree. No
installation is performed by the runners.

From the repository root, run the five standard-library unit-test modules:

    for test in tests/accessibility/test-*.py; do
        PYTHONDONTWRITEBYTECODE=1 python3 "$test" || break
    done

## PDF: current checkout or selected baseline

Use a clean checkout and an unused output directory outside it. All 84 configurations
are selected by default; specify repeated --case arguments for a focused investigation.
Compilation errors and unsupported features remain distinct statuses.

    out=$(mktemp -d /tmp/ximera-a11y-pdf.XXXXXXXX)
    python3 tests/accessibility/run-pdf.py --checkout . --output "$out"

Run the inspectors even if the runner returns nonzero, provided summary.json exists:

    for layer in semantics mathml objects hidden; do
        python3 "tests/accessibility/check-pdf-$layer.py" "$out/summary.json" --output "$out/$layer.json"
    done

To compare, use this exact harness/fixture tree against another clean checkout and a
different output directory; then use compare-pdf.py on the two summary.json files.
For historical revision matrices, see the pinned commands in the
[investigation log](investigation-log.md). The historical matrix driver defaults to the
original investigation's integration commit in XronosUF/ximeraLatexDev, which must
be fetched from that fork if not already available. It accepts --master-ref,
--candidate-ref, --include-older and --inspect. The original fork checkpoint and
accepted integration tree are identical; do not silently substitute different trees.
Historical reports can be reviewed with review-pdf-matrix.py without recompiling.
For ordinary future development a direct two-checkout comparison is sufficient.

## HTML: compiler and browser

The common-API profiles image-labels and math-responses are valid for all six tested
historical revisions. The more extensive online-semantics and online-popover profiles
exercise newer integration APIs and may not compile on master or older revisions.
Use a checkout containing the relevant APIs. Direct and baked output are retained.

    html=$(mktemp -d /tmp/ximera-a11y-html.XXXXXXXX)
    bash tests/accessibility/run-html.sh . "$html" image-labels
    python3 tests/accessibility/check-html-semantics.py "$html" --profile image-labels

    math=$(mktemp -d /tmp/ximera-a11y-math.XXXXXXXX)
    bash tests/accessibility/run-html.sh . "$math" math-responses
    python3 tests/accessibility/check-html-semantics.py "$math" --profile math-responses

The browser tools consume retained HTML and verified hashes from the static inspector.
Use a dedicated environment, and activate it before running the optional checks:

    python3 -m venv "$HOME/ximera-a11y-venv"
    source "$HOME/ximera-a11y-venv/bin/activate"
    pip install playwright==1.66.0
    python -m playwright install chromium
    npm install --prefix "$HOME/ximera-a11y-npm" --ignore-scripts --no-audit --no-fund --save-exact mathjax@3.2.2 axe-core@4.10.3
    python tests/accessibility/check-html-browser.py "$html" --output "$html/browser.json"
    python tests/accessibility/check-html-mathjax.py "$math" --mathjax "$HOME/ximera-a11y-npm/node_modules/mathjax" --output "$math/mathjax.json"
    python tests/accessibility/check-html-axe.py "$html" "$math" --axe "$HOME/ximera-a11y-npm/node_modules/axe-core" --output "$html/axe.json"

All browser checks use controlled local/offline assets rather than a live published
server. They are not a screen-reader assessment, full WCAG audit or specialized
answer-box integration test. A10 remains intentionally visible in results.

## Evidence and attribution

- [Report](ACCESSIBILITY_REPORT.md): executive summary, issue codes, method, detailed findings, comparisons and proposed fixes.
- [Defect register](defect-register.md): exact cases, reproductions, mechanisms and attribution.
- [Observed findings](observed-findings.md) and [investigation log](investigation-log.md): chronological provenance, original command lines and limitations.
- The historical-only archive-evidence.py and run-authored-pdf.py helpers reproduce the original investigation's evidence collection; they are not prerequisites for ordinary regression runs. Their paths/author revisions are specific to that investigation.

Retain logs, original PDF/HTML artifacts, manifests and inspection reports. Compare
like-for-like fixtures, check native controls, and distinguish failed compilation,
unsupported APIs, unavailable inspection and failed assertions. Preserve actual
failure statuses even when they are expected in a baseline. Do not commit generated
artifacts or private course materials. The report is a bounded investigation, not a
certification. Proposed production corrections are reviewed separately.
