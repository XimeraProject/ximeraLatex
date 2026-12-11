# Ximera accessibility regression investigation

**Final testing checkpoint: December 11, 2026.**  
**Scope:** Ximera LaTeX classes, generated PDF and HTML, and bounded offline browser integration.  
**Disposition:** report and test infrastructure are independent of the two proposed production corrections. Neither correction is accepted or merged by this report.

## Executive summary — findings and disposition

**No confirmed accessibility defect introduced by the styling/options refactor was found.** The defects attributable to Ximera itself reproduce before that update or have an inherited source mechanism. Native LaTeX/dependency limitations, test-authoring controls and unresolved inspection/deployment observations are classified separately; the evidence does not establish universal accessibility or resolve every warning.

| Code | Finding (backend) | Origin / attribution | Introduced by style/options update? | Resolution |
| --- | --- | --- | --- | --- |
| [A01](#a01--title-paragraph-imbalance) | Tagged PDF title compilation fails | Original Ximera | No; inherited | Verified fix, pending PR |
| [A02](#a02--ordinary-heading-tags) | Ordinary headings lose semantic tags (PDF) | LaTeX dependency: titlesec, originally loaded by Ximera | No; inherited dependency | Verified fix, pending PR |
| [A03](#a03--fixture-title-metadata) | Missing PDF title metadata | Test fixture authoring | No | Fixture corrected |
| [A04](#a04--indexed-radical-mathml) | Indexed radical MathML fragmentation (PDF) | Native LaTeX/AMS stack | No; native controls reproduce | Unicode mitigation verified in narrow cases |
| [A05](#a05--structural-inspection-warnings) | Poppler structure warnings (PDF) | Inspection/structure cause unresolved | Not established | Retained; further diagnosis |
| [A06](#a06--boxed-and-decorated-mathml) | Boxed/given math fragmentation (PDF) | Native LaTeX renderer | No; native controls reproduce | Deferred |
| [A07](#a07--figure-alternative-text) | xmalt not assigned to Figure /Alt (PDF) | Original Ximera | No; inherited | Native alt mitigation; class change deferred |
| [A08](#a08--table-header-authoring) | Missing table header designation (PDF) | Authoring requirement / negative control | No | Explicit header-row mitigation |
| [A09](#a09--collection-heading-semantics) | Chapter/section/practice titles not semantic headings (PDF) | Original Ximera role rendering | No; inherited source mechanism, later execution confirms | Deferred |
| [A10](#a10--online-image-semantics) | Modern image missing name; disclosure nested in image role (HTML) | Original Ximera adapter | No; inherited | Deferred |
| [O01](#o01o03--additional-online-audit-observations) | Small disclosure targets (HTML) | Initial unstyled browser layout / CSS-dependent | Not established; native controls reproduce | Deployment review |
| [O02](#o01o03--additional-online-audit-observations) | Missing landmarks/H1 (HTML) | Page-shell integration; deployed ownership unverified | Not established | Deployment review |
| [O03](#o01o03--additional-online-audit-observations) | Contrast could not be evaluated (HTML) | Incomplete axe inspection | Not a confirmed defect | Deployment review |

No refactor-specific corrective patch is indicated by the observed results. A05 and deployment-dependent HTML observations remain qualified rather than being labeled conclusively inherited. A01/A02 were verified on the integration-based candidate, not adopted into the current implementation; a separate pending fixes PR is intended for maintainer review.

### Included regression tools at a glance

| Test layer | How it checks accessibility | Coverage and limits |
| --- | --- | --- |
| PDF/UA-2 validation | Strict LuaLaTeX compilation, veraPDF XML rule results, native positive/negative controls | PDF/UA-2 machine-checkable requirements; not complete semantics or usability |
| Historical comparison | Same fixtures and pinned toolchain, compare rule failures/contexts and case outcomes | Separates inherited, new, resolved and incomparable findings; not raw PDF equivalence |
| PDF semantic scans | Poppler tagged structure, qpdf object/MathML inspection, text extraction | Heading hierarchy, body markers, image/table semantics, links, mathematical structure and hidden answers; fixture-specific |
| HTML compiler checks | Direct TeX4ht and actual LuaXake bake; parse generated markup and compare assertions | Labels, IDs, heading/disclosure structure, math and response contracts; not live grading or initialized answer-box accessibility |
| Browser and automated audit | Playwright/Chromium accessibility tree, keyboard tests, pinned MathJax, axe-core | Computed names, exposure, focus, selected keyboard operations, ordinary math rendering and detectable WCAG-rule issues; offline, not full deployed page or screen-reader testing |

**Evidence in numbers:** 504 PDF case entries across six revisions; no introduced failed validator rules in comparable sets; proposed fixes recover 15 compilations (eight product, seven diagnostic); 24/24 historical HTML builds compile; 84/84 math/response assertions pass; all twelve modern image-label assertions reproduce the inherited A10 defect. Three actual authored documents change from tagged compilation failure to successful validation with the proposed fixes. The full test suite and report can be adopted independently of the fixes.

## 1. Tested revisions and attribution

| Role | Exact implementation commit |
| --- | --- |
| Earlier baseline before #282/#283 | 52cf7ceef6093c9d442d0084f8f2e29da7796db9 |
| Immediate pre-#284 styling baseline | c2ee20000f5ce1ca5dea2f12505fbeb54c6cd9c1 |
| Post-#284 styling | 0456d986d5563f53964eed89c9c2a70838075521 |
| Comprehensive integration test baseline | 1b3da4c87b536873d834086e483ebb484121a09f |
| Upstream master checkpoint | 408f0563652036b79b73f1d6505a19a0eaab6fe3 |
| Proposed A01/A02 combined candidate | bf0f2c0180ee4135cf5149788070349c6311b28a |

The integration baseline has the same tree (cf4376dc39488a4362b41743707d5158e18418db) as the accepted upstream Comprehensive-Integration merge 6fe102b48d36f3a63808d0fdb9548ff737273472. Master and integration are distinct implementations; do not substitute one for the other. The immediate parent comparison across #284 is used for styling attribution, while the older baseline helps distinguish earlier changes. The direct pre-fix baseline 12bfeb05c4b3d6f66ec3ea7d003d1d102e644ace differs from the integration test baseline only by accessibility test infrastructure. The titleps-only intermediate is 7729097436d766d237522f92dd286489b4ad0f2d.

A comparison requires compatible fixture inputs, tools, source provenance, and applicable APIs. A compile failure is not a failed validator rule; unsupported historical hooks are not product failures. A newly inspectable defect is not automatically an introduced defect. Source-level historical evidence and executed historical evidence are identified separately in the [defect register](defect-register.md).

## 2. Method and reproducibility

The opt-in suite in this directory is independent of production classes and existing functional tests. See [README](README.md) for reusable commands, [investigation log](investigation-log.md) for historical invocations, and [observed findings](observed-findings.md) for chronological evidence. Important toolchain versions for the executed tests: TeX Live 2026, LuaHBTeX 1.24.0, veraPDF 1.30.4 (ua2), qpdf 12.3.2, Poppler 26.01.0; Playwright 1.66.0, Chromium 160.0.8195.19 (revision 1259 installed), MathJax 3.2.2 and axe-core 4.10.3. The recorded manifests and reports are authoritative for actual tool versions. Fifty Python unit tests for the underlying PDF test tools were verified during development; later orchestration tools were execution-tested in the final runs rather than included in that count.

### PDF

The tagged fixtures enable DocumentMetadata with lang=en, pdfstandard=ua-2, tagging=on, and math/setup=mathml-SE. The runner executes two strict LuaLaTeX passes with recorder, no shell escape, halt-on-error; verifies the loaded classes, fixture and external input provenance; and retains raw logs, PDF hashes, Poppler metadata and structure, veraPDF XML, and normalized rule failures. It does not accept a missing or truncated validator report as a pass. Native article, dependency-isolation, deliberately untagged and negative authored controls qualify attribution.

Separate inspectors examine tagged heading hierarchy and body order, metadata, contents and links; qpdf MathML root and operation structure; reachable Figure/Alt and table headers, annotations and destinations; and hidden answer leakage using extraction and object strings with visible positive controls. The checks are fixture-specific, not a universal reading-order or semantic-equivalence proof. Default and styled theorem fixtures test controlled hooks. Experimental role-heading interventions are deliberately retained and classified separately from product fixtures.

### Online

Direct TeX4ht and actual LuaXake bake compile the same fixtures against clean pinned checkouts. Static checks cover markup, unique identifiers, labels, prompt order and choice/answer contracts. Chromium/CDP accessibility-tree and keyboard tests use a local loopback server with external dependencies blocked. MathJax is served from a pinned local npm package through the existing CDN URL, without replacing the authored configuration or stubbing the answer macro. This is not a claim about the live CDN's version. Axe audits initial offline document state, retaining violations, incomplete checks, rule targets and inapplicable results, with no rule suppression.

The accessible answer box is a separate project. Compiler-to-runtime contracts are in scope; exhaustive answer widget, grading/validation and deployed server behavior are not. No manual AT testing was requested for this baseline. No network deployment or accessibility certification was performed.

## 3. Final historical PDF results

Harness 6af0d53dde22ff0616072262149a906c0692694e; review script a325afcb45b3b597d5197115c52fe043e0c0def1. Matrix evidence a11y-final-pdf.hBvYn26Z.

| Revision | UA-2 pass | Compile error | Unsupported | Expected negative |
| --- | ---: | ---: | ---: | ---: |
| Older | 65 | 7 | 11 | 1 |
| Pre-styling | 65 | 7 | 11 | 1 |
| Post-styling | 67 | 16 | 0 | 1 |
| Integration | 67 | 16 | 0 | 1 |
| Master | 67 | 16 | 0 | 1 |
| Proposed fixes | 82 | 1 | 0 | 1 |
| Total | 413 | 63 | 22 | 6 |

The final matrix exited 2 because known failures and incomparable cases were retained. All six runs, all 24 inspector reports, and the consolidated status table were generated; no status collection error. None of the positive PDFs that reached successful validation had failed UA-2 rules. The deliberate negative untagged control failed as expected in every revision. This does not establish that every compiled PDF is semantically adequate.

| Revision | Semantic pass / fail / expected defect / unavailable / unsupported | MathML pass / fail / unavailable / unsupported | Object pass / fail | Hidden pass |
| --- | --- | --- | --- | ---: |
| Older | 44 / 2 / 1 / 7 / 11 | 13 / 10 / 2 / 2 | 17 / 4 | 10 |
| Pre-styling | 44 / 2 / 1 / 7 / 11 | 13 / 10 / 2 / 2 | 17 / 4 | 10 |
| Post-styling | 45 / 3 / 1 / 16 / 0 | 14 / 10 / 3 / 0 | 17 / 4 | 10 |
| Integration | 45 / 3 / 1 / 16 / 0 | 14 / 10 / 3 / 0 | 17 / 4 | 10 |
| Master | 45 / 3 / 1 / 16 / 0 | 14 / 10 / 3 / 0 | 17 / 4 | 10 |
| Proposed fixes | 56 / 7 / 1 / 1 / 0 | 17 / 10 / 0 / 0 | 17 / 4 | 10 |

Layers overlap: do not sum their statuses as independent defects. The ten persistent MathML failure identities and four persistent object failure identities match across all revisions. All sixty hidden-answer cases passed. Failure identity parity is not an assertion of identical raw output.

| Comparison | Compared | Incomparable | Unsupported | Introduced/resolved/changed failed rules |
| --- | ---: | ---: | ---: | --- |
| Older to pre | 66 | 7 | 11 | 0 / 0 / 0 |
| Pre to post | 66 | 7 | 11 | 0 / 0 / 0 |
| Post to integration | 68 | 16 | 0 | 0 / 0 / 0 |
| Master to integration | 68 | 16 | 0 | 0 / 0 / 0 |
| Integration to fixes | 68 | 16 | 0 | 0 / 0 / 0 |
| Master to fixes | 68 | 16 | 0 | 0 / 0 / 0 |

No comparator control warnings. Candidate default/styled theorem validator comparison matched; post-styling/integration pairs were incomparable because their titled theorem did not compile. The native heading controls and semantic inspectors are essential: titlesec can fail heading semantics despite passing UA-2.

### Recovered compilation cases and semantic findings

The proposed corrections recover 15 of 16 integration/master compilation errors: core, theorem, styled theorem, title, title-pretitle, xourse roles, navigation baseline and default-depth (eight ordinary product cases), plus seven experimental heading diagnostics. All fifteen previously showed tagpdf paragraph-hook imbalance. The core and theorem imbalance is +2 on every historical baseline. Five title/collection cases stop even earlier in older/pre-styling revisions because theabstract is undefined; that initialization defect is resolved post-styling, exposing the paragraph imbalance (+2 or +6). Eleven unsupported earlier fixtures require newer hooks; this is not evidence of a regression. The remaining experimental semantic-only navigation patch fails because the expected section-tagging call cannot be found; no production code uses that patch.

The seven candidate semantic fail statuses comprise A09 in four cases (three ordinary collection fixtures and one title diagnostic), the native and experimental newline heading-text concatenation cases, and the experimental multiline heading case. A09's title diagnostic already failed identically post-styling/integration/master; three ordinary role fixtures became inspectable after the compile fix. The native titlesec expected-defect control is counted separately. Thus an increased count of detected semantic failures does not establish new product regressions.

## 4. Defect and limitation register: final disposition

See the [register](defect-register.md) for detailed exact reproductions, mechanism probes and earlier caveats. The following dispositions supersede provisional statuses in the chronological notes. P = PDF; H = HTML. "Not assessed" means no equivalent backend assertion was made, not a pass.

| ID | Finding / backend | Attribution | Final disposition |
| --- | --- | --- | --- |
| A01 | Unpaired title alignment breaks tagged paragraphs (P) | Inherited Ximera; executed older/pre/post comparisons | Proposed fix verified; H matched compiler outputs, no specific online paragraph defect asserted |
| A02 | Ordinary headings become paragraphs (P) | Inherited dependency compatibility, reproduced with native titlesec | Proposed fix verified; H matched output; PDF heading issue distinct from online page hierarchy |
| A03 | Missing title metadata in deliberately minimal fixture (P) | Fixture authoring prerequisite | Explicit metadata corrected fixture; no product fix; H not assessed |
| A04 | Indexed radicals fragmented into multiple MathML roots (P) | Matched traditional native LaTeX/AMS limitation | Author-level Unicode math mitigations verified in narrow fixtures; no default change; ordinary H MathJax root passes |
| A05 | Poppler MathML/ListNumbering inspection warnings (P) | Unresolved inspection/structure issue | Retain warnings; qpdf establishes actual MathML structures; H not assessed |
| A06 | Boxed and decorated given-answer math fragmented (P) | Matched native renderer limitation even with lua-unicode-math | No verified correction; specialized H answer box excluded |
| A07 | Printed xmalt description not assigned as Figure /Alt (P) | Inherited Ximera semantic gap, executed historical parity | Native graphicx/TikZ alt mitigations verified; independent H A10 |
| A08 | Missing designated table headers (P) | Negative authoring control | Explicit header rows verified; no class correction; H not assessed |
| A09 | Collection role titles not semantic H1/H2 (P) | Inherited Ximera role-rendering mechanism, historical diagnostic confirmed | Native-heading/socket prototypes useful; production correction deferred; H collection-specific role comparison not established |
| A10a | Modern image missing accessible name (H) | Inherited compiler adapter; all six historical revisions | Deferred, browser-confirmed upstream/candidate; separate P A07 |
| A10b | Focusable disclosure inside role=img (H) | Inherited upstream/candidate markup; axe structural evidence | Deferred with A10a; keyboard/AX operation passed in tested browser; no separate P finding |

### A01 — Title paragraph imbalance

**Status:** verified correction, pending PR. PDF; inherited Ximera. The pre-#284 source already invokes the same six unpaired alignment commands directly; the refactor moved these into hooks without introducing the imbalance.

In src/title.dtx and generated ximera.cls, replace the unpaired flushleft environment-opening command with the locally scoped raggedright declaration in xmActivityPretitleFormat, xmActivityTitleFormat, xmChapterPretitleFormat, xmChapterTitleFormat, xmSectionPretitleFormat and xmSectionTitleFormat. Keep the terminating paragraph inside the local group. The original flushleft invocation starts list/paragraph machinery without its matching end; a grouped declaration provides the intended left alignment without starting that environment. The targeted override experiments each removed one excess begin for the activity title/pretitle. The combined correction verifies the chapter/section roles as well.

Evidence: core 14/12 and theorem 13/11 automatic begin/end hooks before #284 and later. Titled activity fixtures report 3/1; collection fixtures 11/5. Native or balanced alignment environments should be used if an author specifically needs list-based alignment. This changes default title layout spacing slightly; it does not change the semantic heading level of collection role titles.

Reproduce on matched checkouts with run-pdf.py selecting ximera-core, ximera-theorem, ximera-title, ximera-title-pretitle and xourse-roles, then inspect summary.json and the raw LuaLaTeX diagnostics. Use the matrix rather than treating a compile failure as validator nonconformance.

### A02 — Ordinary heading tags

**Status:** verified correction, pending PR. PDF; inherited dependency compatibility.

In src/packages.dtx and generated ximera.cls replace RequirePackage[pagestyles]{titlesec} with RequirePackage{titleps}. Ximera needs the page-style API, not a replacement of native sectioning. Native article, article with titleps, and article with titlesec provide a matched control. Native and titleps preserve H1/H2/H1; titlesec produces paragraph tags. All can pass veraPDF. All five historical Ximera comparators fail the heading assertion; the dependency-only candidate and final candidate pass.

Reproduce with article-headings, article-headings-titlesec, article-headings-titleps and ximera-headings, then check-pdf-semantics.py. The class should no longer implicitly provide titleformat/titlespacing from titlesec. This is an intentional dependency-contract change: authors who rely on these commands in legacy untagged styles must explicitly choose that dependency or migrate; loading titlesec in tagged styles can reintroduce the tested problem. Do not claim all third-party styles compatible. The development and styling references document this change.

### A03 — Fixture title metadata

The intentionally minimal fixture initially lacked required title metadata. Adding explicit PDF title metadata corrected the fixture; the negative observation was not a product defect. Ordinary title/metadata probes are separate. See the [defect register](defect-register.md) for the original fixture correction.

### A04 — Indexed radical MathML

With traditional AMS mathematics, both article and Ximera indexed cube roots exhibit ten direct MathML roots instead of one mroot with radicand/index. Both unicode-math and lua-unicode-math (separately) restore correct topology in matched native and Ximera radical probes, and the nested problem/plain/visible answer probes. Do not load both together or impose a default package/font migration based on these small tests. Font fidelity, full Sage and course behavior, and actual AT speech need separate assessment.

### A05 — Structural inspection warnings

Poppler emits MathML StructElem and ListNumbering wrong-type warnings on some conforming PDFs. qpdf confirms real namespaced MathML and marked-content references in tested article and theorem cases; do not suppress or attribute the warnings without further diagnosis. Ordered theorem topology matched the tested default/styled pairs; this is not complete glyph or ParentTree verification.

### A06 — Boxed and decorated MathML

Even with lua-unicode-math, native boxed math (fbox plus ensuremath) has two direct MathML roots per tested formula; decorated given-answer math has six, reproduced in Ximera. Plain rendering passes. These are native-stack reproductions, not proof of the precise upstream implementation cause. No verified A06 workaround or class fix. The ten persistent failing identities are article-mathml, article-radicals-traditional, article-answer-renderer-boxed, article-answer-renderer-given, ximera-mathml, ximera-radicals-traditional, ximera-problem-math-plain-traditional, ximera-problem-math-answer-traditional, ximera-answer-renderer-boxed and ximera-answer-renderer-given.

### A07 — Figure alternative text

Native includegraphics with an explicit alt key (including inside the Ximera image wrapper) and native TikZ alt provide exact authored Figure /Alt in tested PDFs. An xmalt-only wrapper prints a description but does not associate it as Figure /Alt. The imported-image and TikZ xmalt-only failures persist on all six revisions. The print-alt visibility policy should not control semantic alternative text; a future unified interface should associate the authored description independently. Decorative controls lack Figure elements as expected, but actual artifact stream marking was not exhaustively checked. 

### A08 — Table header authoring

The native no-header table and no-alt TikZ cases are deliberate negative authoring controls. Explicit table/header-rows via tagpdfsetup passes the tested header association requirement. Do not count the native negative controls as Ximera defects.

### A09 — Collection heading semantics

Current role renderers own counter/ToC/anchor operations and print chapter, section and practice titles as paragraphs. The desired no-part collection hierarchy in this fixture is H1 chapter, H2 section, H3 inner topic, H2 practice. The actual default structure contains only H2 "1.1 Inner Topic"; role titles are P. The internal native heading alias explains the level mismatch. The existing title diagnostic reproduces this on post-styling, integration and master, and candidate. Ordinary cases newly compile with A01 but still lack the expected hierarchy. This is independent of A02.

Grouped native starred headings and limited experimental tagging socket wrappers demonstrate possible directions while keeping counter/ToC and presentation responsibilities separate. The tested socket default/styled variants pass the narrow hierarchy checks. The navigation pair preserves seven destination names and coordinates and the recorded aux/ToC entries; empty role-reference text is inherited, and visible ToC/bookmarks were not comprehensively checked. Multi-line alignment can split number and title into separate headings; newline can concatenate the extracted text, reproduced in native article. A semantic-only patch failed to find the expected kernel call; retokenization problems were observed. Do not ship these prototypes or put semantic tagging into arbitrary visual hooks. A sustainable solution should use native tagging-aware heading mechanisms and preserve native counters, labels, destinations, display customization and author syntax. Further implementation is deferred rather than repeatedly modifying the kernel.

### A10 — Online image semantics

The adapter emits a div with role=img and aria-labelledby=image-alt-N. Legacy alt emits the referenced hidden description. Modern xmalt emits a details/summary disclosure without that label ID. The modern wrapper therefore references a missing element and has an empty computed image name. The wrapper also contains the focusable disclosure, which axe flags as nested-interactive. Both findings concern the same adapter and should be addressed together. Test a design with a real image name and a disclosure outside the semantic image, ensuring unique IDs, support for both authored description commands, and no duplicate or misleading announcements. Do not assume a successful keyboard test resolves semantic nesting. No production fix is proposed in this PR.

### O01–O03 — Additional online audit observations

These are observations, not three additional confirmed product defects. O01 is the target-size/spacing issue in the initial, offline layout; matching native controls reproduce insufficient summary sizes. O02 concerns page-level landmarks, H1 and content region rules; the final server shell was not assessed. O03 is the incomplete color-contrast inspection because the background could not be determined due to overlap, not a measured contrast failure. All require deployed-page context before assigning responsibility or proposing a patch. See the rule details in §5.

## 5. Historical HTML and browser evidence

Final HTML matrix at harness 571b857be06ca21796abec43de3fa19716896494; evidence a11y-final-html.mpDWj4Ap. Every revision compiled both profiles in direct and baked output.

| Profile | Pages | Checks per page | Pass assertions | Failed assertions |
| --- | ---: | ---: | ---: | ---: |
| image-labels | 12 | 5 | 48 | 12 |
| math-responses | 12 | 7 | 84 | 0 |
| Total | 24 | | 132 | 12 |

All image pages pass body markers, unique IDs, legacy image label and two image wrappers; modern_image_label alone fails. All mathematics/response pages pass unique IDs, multiple-choice, select-all, word-choice, free-response, prompt order and answer representation. Neither static HTML nor intermediate answer TeX establishes actual initialized control accessibility.

Integration and proposed fixes have identical generated HTML SHA256 on both profiles and both backends. Post-styling and master also match pairwise. Other revisions are not necessarily byte-identical. This is exact generated-document evidence for the tested outputs, not asset or deployed-runtime identity across all versions.

Targeted browser evidence: native control 12/12; both full candidate direct/baked pages 10/11; matched master/candidate reduced image direct/baked pages 5/6. The only generated-page failure in each is modern computed image name. The legacy image has its expected name. Show Alt Text is a named, non-ignored disclosure, reachable by Tab and operable using Enter/Space, with focus retained in the tested Chromium. Full candidate foldable and inline footnote pass the tested exposure and keyboard/visibility checks. Both native popover controls pass 12/12; both candidate popover pages pass 10/11 (same A10). The named Footnote 1 button opens with Enter, closes with Space, reopens with Enter and closes with Escape, with focus retained. No page errors in these targeted tests. Older browser fallback and live server styles/components are not tested.

MathJax control, master direct/baked and candidate direct/baked all pass four assertions (20/20): ordinary CHTML rendering, assistive MathML fraction/indexed root/power, summation with limits, and no error nodes in the two ordinary expressions. Runtime version pinned to 3.2.2. Later answer containers and page errors are diagnostic observations, not additional passed checks. Browser AX observations are not screen-reader speech.

Axe-core: 14 audits completed (12 generated pages and two native controls). Matched master/candidate rule IDs and affected-node counts agree; direct/baked counts agree. The serious role-img-alt and nested-interactive rules identify the modern image wrapper, and incomplete aria-valid-attr-value identifies its missing label ID. The full candidate profiles' two target-size violations concern Show Alt Text and foldable summary, both 1264 x 18 CSS px, insufficient spacing (12px safe clickable space reported). The native default-styled controls reproduce small summaries; the Ximera footnote buttons were not the reported target-size failures. This is a deployment/style-dependent observation, not a demonstrated refactor regression. Consider CSS target size/spacing in the deployed implementation. Main landmark, H1 and region rules are page-shell responsibilities to investigate; do not assume the server supplies them. Color contrast is incomplete because axe could not determine the background due to overlap, not a confirmed contrast failure. Neither axe nor static checks certify WCAG.

## 6. Functional and actual authored-document evidence

The exact combined candidate bf0f2c0 passed 29/29 existing functional suites, 11/11 docstrip/generated-file checks, 25/25 PDF and 25/25 HTML option configurations, direct/baked HTML review and real LuaXake CFG bake. The strict differential matrix versus the direct pre-fix baseline has 21/25 complete matches, unchanged page counts, and no HTML token, asset or sidecar differences. Four book cases require review of seven changed page instances: book-default pages 2 and 6, book-handout page 2, book-nonewpage pages 2, 3 and 5, book-notoc page 5. Only one blank-line extraction difference; no changed words in the later positioning comparison. Titleps-only attribution identified ToC vertical offsets (heading 2.59pt up and other words 3.93pt up in the examined instance); title alignment introduces small vertical shifts. The evidence supports spacing changes, not a complete manual visual or clipping assessment. Preserve those differences for maintainer review rather than silently normalizing them. The previously accepted manual and three First Steps visual checks apply to accepted Comprehensive-Integration, not to manual review of this proposed candidate.

Final authored smoke test at harness 3b8a2b3bf7e5fc7cdc593433877bcffe51e7f0ed, evidence a11y-authored.OHFUb0jI/results. Exact author revisions: First Steps f27873ff1773f70c1ecebd58c9481facad7e8b05 and MAC1140 dafdea201507f96b2e061aa68b7b506c4f0039c7. Archived author sources with only root DocumentMetadata prepended; no author-body cleanup, no validation weakening.

| Actual document | Integration tagpdf begin/end | Integration | Proposed fixes |
| --- | --- | --- | --- |
| First Steps standalone aFirstActivity | 53/51 (+2) | Compile error | Both passes and UA-2 pass |
| First Steps aFirstXourse | 85/79 (+6) | Compile error | Both passes and UA-2 pass |
| MAC1140 What is mathematical reasoning? | 59/57 (+2) | Compile error | Both passes and UA-2 pass |

No PDF was produced by the three failed integration builds. The combined candidate passed all three without failed rules. This corroborates A01 in actual authored documents, not a full-course certification or full textbook/Sage rebuild.

## 7. Evidence and reuse

Local archive ximera-accessibility-evidence.Ix0LSjMX: 289 MB, 19,919 files hashed, zero copy errors, checksum verification produced no errors. It includes final PDF results/comparisons/manifests, HTML matrix, authored-document results, targeted browser, axe and MathJax reports, functional and visual differential matrices, and prior First Steps/manual evidence. evidence-index.json maps original execution paths to archived files; SHA256SUMS verifies archived content. Reproducible checkout/caches are excluded. Raw reports retain their original paths. Archive is held locally, not committed/published; it can contain course materials.

Nine earlier temporary directories were unavailable: answer-renderers.pZmrkPRy, drawing.ckzExYsa, hidden.fvwQhnuQ, mathml.Mv8XkXnV, objects.gcVZKWOW, problem-math.XwIRli4M, radical-matrix.VjM3NI1u, radicals.LMllFw7h and third.dIooqQq5 (all xm-a11y prefixes). The final matrix repeats the corresponding permanent fixtures and preserves their raw evidence; some earlier intermediate-only diagnostics cannot be independently re-inspected. Their original observed results remain recorded. No attempt was made to reconstruct missing artifacts or represent them as archived.

Useful entry points: run-pdf.py, run-pdf-matrix.py --inspect, review-pdf-matrix.py, compare-pdf.py, check-pdf-semantics.py, check-pdf-mathml.py, check-pdf-objects.py, check-pdf-hidden.py, run-html.sh, run-html-matrix.py, check-html-semantics.py, check-html-browser.py, check-html-mathjax.py, check-html-axe.py and run-authored-pdf.py. See README for exact invocations. Preserve known failures and controls; run targeted cases during development, full matrices at substantial release checkpoints. Treat status changes as investigation signals, not automatic defect counts.

## 8. Recommendations and review decision

1. Review the two proposed fixes independently of adopting the testing suite. Both have narrow production changes (seven line substitutions in generated ximera.cls and corresponding DTX sources) and strong historical, functional and actual-document evidence. The dependency migration and small spacing changes merit review.
2. Maintain separate defect work for collection heading semantics (A09), modern image semantics (A10), and the PDF alternative-text interface (A07). The present report does not authorize those changes.
3. Discuss the native mathematics limitations (A04/A06) with the tagging/package maintainers using matched native controls. Do not change default fonts or renderers without focused compatibility work. Keep A05 warnings visible.
4. Evaluate the full deployed page shell and CSS, real runtime components and assistive technology separately if required for a product conformance assessment; do not recreate the specialized answer-box project here.
5. Keep the independent regression corpus and provenance practices available for future development. Existing test results are scoped to the exact revisions, toolchain and fixtures. No merge, release, accessibility certification, or claim of universal compatibility is authorized by this investigation.

The documentation and opt-in tests are submitted separately from the proposed corrections; merging the documentation/tests PR into upstream master does not change production classes or dependencies. The verified integration-based fixes candidate remains available as evidence. A clean master-targeted review branch (XronosUF/ximeraLatexDev, work/accessibility-fixes-master-review, c67b852be44ec798abd05b4010d928d21edf416a) applies the same seven production-line substitutions and matching DTX changes, preserving other master-specific code. It changes only five files (three production files and two styling/development reference documents), none under tests/accessibility. This port has been source-diff checked against both bases; it has not yet been independently executed on master. Full verification results in this report refer to the integration-based candidate, not the port. The separately reviewable integration-targeted branch remains at 4524bb42b47feb862b986fd2df87a98d74025c75. The maintainers decide whether and when to adopt the fixes.
