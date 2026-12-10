# Ximera feature and styling architecture
Agreed direction, 2026-12-02. See [feature inventory](FEATURE_REFERENCE.md), [styling inventory](STYLING_REFERENCE.md), [roadmap](REFACTORING_PROGRESS.md), and [regression plan](REGRESSION_TEST_PLAN.md).

## Goals
Refactor Ximera generally, not merely for MAC1140. Preserve existing default visible output, public syntax, HTML behavior, math, accessibility semantics, IDs and metadata. Deliberate bug fixes must be identifiable separately. MAC1140 will test the author experience using only the public styling API; MAC2233 provides an independent integration test. Do not introduce course-specific hacks in core.

## Architecture
Distinguish individual feature booleans, configuration values (lengths, strings, formats), presentation hooks, and internal state (counters, nesting, flags). Class options are named presets, not competing implementations.
src/features.dtx declares feature defaults; classoptions.dtx maps both classes' presets to features. Keep functional implementations and their presentation hooks in the owning modules; add configuration.dtx only if useful. Declare defaults before option mappings; forward article options before LoadClass. If a setting must be applied late, record intent early and apply at the latest safe initialization point. Never reset a feature in a downstream functional module. Preserve existing precedence including backend policy, and permit later author overrides where supported. Runtime gates are preferred; use explicit paired begin/end helpers for substantially different implementations and snapshot selected behavior at environment entry. Document initialization-only exceptions. Keep legacy flags during migration; audit direct legacy setters and document compatibility rather than assume it.

## Backend ownership: required implementation policy (2026-12-10)

The refactor deliberately enforces Ximera's original separation of file types, rather than merely preserving it as a theoretical convention. Apply this policy to every contribution and subsequent PR, including new features and fixes.

| Generated file | Responsibility |
|---|---|
| ximera.cls | Shared author-facing API, argument parsing, semantic state/counters, feature defaults and class options, and ordinary LaTeX/PDF rendering and styling. |
| xourse.cls | Collection-specific class initialization/options, shared inclusion contracts and PDF collection processing. |
| ximera.4ht | Activity HTML rendering and TeX4ht adaptations of the shared API, including HTML markup, attributes and interactive renderers. |
| xourse.4ht | Collection HTML rendering, navigation cards and collection-specific TeX4ht adaptations; do not read child activity bodies merely to render cards. |
| ximera.cfg | TeX4ht configuration, document-wide HTML setup, CSS, body/head configuration and compiler integration. There is no xourse.cfg. |

Keep actual online rendering in the corresponding .4ht file insofar as technically possible; use .cfg for configuration rather than feature-specific class-option processing. A shared class definition may be required as a placeholder or common API for a .4ht override. Early backend detection, pre-adapter MathJax capture, shared argument parsing, semantic counters, metadata/sidecar writes and initialization needed before adapter loading are legitimate exceptions. They are not permission to mix rendering implementations indiscriminately; document the timing or shared-contract reason. Distinguish actual compilation backend from visibility and PDF export presets. Do not move working code solely for symmetry when it must execute earlier. Use features.dtx for core conditional declarations/defaults, classoptions.dtx for both classes' options, and the owning feature DTX for shared/PDF and HTML implementations under their appropriate extraction guards. Keep PDF styling hooks separate from HTML rendering; shared HTML styling hooks are deferred. Preserve generated three-line DTX provenance markers and exact regeneration through both drivers.

## Explicit compatibility changes and migration (2026-12-10)

### Instructor notes: absolute rather than relative options

This is an intentional user-visible semantic correction, not just renaming a legacy flag. The old instructor-note condition was relative to handout state (visibility when the two legacy flags agreed); both old option spellings set the same flag. Thus an author may have used either spelling to invert the current preset. We do not know how much external author content relies on that behavior.

| Class option | New absolute meaning |
|---|---|
| instructornotes or instructornotes=show | Show instructorIntro and instructorNotes. |
| noinstructornotes or instructornotes=hide | Hide both environments. |
| Neither | Follow the presentation preset (ordinary PDF shows, handout PDF hides; online/export presentation restores its defaults). |
| Both explicit show and hide | Hide wins deterministically, regardless of option-list order. |

The explicit override is applied after all presentation presets; the actual HTML adapter's visibility policy and initialization timing must be preserved. Use \xmShowInstructorNotestrue or \xmShowInstructorNotesfalse for supported author-side feature control, observing backend/timing constraints. Authors relying on the old relative behavior must choose the desired absolute state. Include this migration notice in the options PR body, release notes/author-facing documentation and option-reference examples. Verify default, handout, explicit show/hide, combined presets, reversed conflict order, and HTML behavior at the actual PR boundary.

### Foldable: one canonical general-purpose disclosure API

Treat the reviewed foldable redesign and retirement of competing general-purpose disclosure interfaces as a dedicated feature/migration PR, separate from foundational options and PDF styling. Existing external usage is not exhaustively known. Do not assume every old environment or option has an automatic equivalent.

- Canonical author syntax: \begin{foldable}[A title] ... \end{foldable}, or \begin{foldable}[title={A title},initial=closed] ... \end{foldable}. Bare titles and explicit title keys are equivalent; brace titles containing commas or equals signs. Initial state is open/closed, default open, configurable by \xmFoldableDefaultOpenfalse/true. Unknown keys, duplicate keys and invalid states are errors; arbitrary class= is not supported.
- PDF always prints the entire body, including initially closed content. Untitled PDF blocks have no heading; default HTML fallback label is Additional content (\xmFoldableDefaultTitle). PDF layout uses the owning foldable styling hooks.
- HTML uses native details/summary with xm-disclosure and xm-disclosure-content, distinct IDs and local nesting/state; no old generic accordion initialization. Preserve specialized hint rendering and its independent switch/legacy opt-out; this is not a hint redesign.
- The reviewed implementation retires generic expandable, accordion/accordion-item, unfoldable and leash interfaces and associated obsolete options/hooks. A multi-item accordion can often be migrated to separate foldables, but single-open accordion behavior and scrollable leash layout are not exact equivalents. Explicitly call out removed syntax and behavior, audit representative upstream/author usage, provide before/after examples, and flag any external compatibility concern rather than silently adding aliases.
- Keep new foldable-specific conditionals, style hooks, parser dependencies, renderer changes, retirement changes and fixture migrations with this PR where possible. Foundational PRs must remain functional with preexisting disclosure behavior until this PR lands; separate any shared prerequisite explicitly. Include check-foldable.sh, relevant option matrix cases, default/custom PDF styling and HTML contract checks. Native browser keyboard behavior, accessibility/MathJax sizing and existing server interactions need additional staging verification; do not claim these were tested by compilation alone.

## Naming (approved, subject to concrete reasons to revisit)
| Category | Example |
|---|---|
| Public boolean | \ifxmShowCorrectChoiceMarks |
| Public setters | \xmShowCorrectChoiceMarkstrue / \xmShowCorrectChoiceMarksfalse |
| Public value | \xmDefaultImageWidth |
| Public formatting macro | \xmActivityTitleFormat |
| Before/after hook | \xmBeforeActivityTitle |
| Internal implementation | \xm@processActivityTitle |
| Internal state | \ifxm@insidePractice |
| Named LaTeX hook | ximera/activity/before |

Use positive descriptive feature names. Public interface is compatibility-sensitive: document signatures, defaults, timing, scope, backend and examples. Follow existing pre/post outcome hooks as a model. Keep counters, correctness state, labels, metadata, and nesting outside visual hooks. Define commands once where practical; backend adapters can legitimately differ. Do not replace entire commands to alter fonts or decoration.

## Structural processing
Book, part, chapter, activity, practice and internal headings have separate semantic roles. chapterstyle and sectionstyle select role/default hook set rather than redefining maketitle, section and subsection repeatedly. A dispatcher owns counters, reference anchors, ToC, metadata, inclusion, running marks and page-break policy. Rendering receives already determined information. Preserve existing standalone/nested xourse syntax and HTML activity classes. Extract common problem start/end presentation without disturbing nesting or advancing counters twice. Use simple flow or breakable decoration; preserve default-off PDF frames.

## Suppression
Distinguish discarding input from executing without visible output. Test suppress.dtx, discarded boxes and verbatim behavior in text, math and nested contexts. Never assume suppressed content is side-effect-free. SageTeX sequential indexing, writes, counters and labels need tests. Capture already-instantiated results or stable references for answer collection; never replay Sage just to print the appendix. Avoid arbitrary expansion of math tokens during serialization.

## Workflow
Baseline tests before functional refactoring. One reviewable module or feature per commit; regenerate derived outputs from authoritative .dtx sources and ximera.dtx extraction driver; review extraction guards and documentation inclusion. Do not edit only generated .cls/.4ht/.cfg/.ins. Use pinned toolchain and isolated builds. Record actual tests and known failures. Reconcile local course differences before integration; don't overwrite local fixes blindly. Historical MAC1140 preamble styling and Ximera Manual are inspiration, not authoritative designs.

Testing cadence: use narrowly focused checks when batches are ready, and reserve the full 27-case matrix and output comparison for architectural milestones and before promotion. Keep prior baseline directory intact; do not treat a successful focused test as full compatibility. User explicitly requested minimizing expensive full runs after the first feature passed.

## Structural phase implementation boundary (candidate)
The current title dispatcher uses role-specific processors with shared formatting contracts; role selectors no longer define entire title bodies, and section-role internal headings alias stable named implementations at the same boundary as before. Book cover is deliberately a one-shot processor preserving othermaketitle compatibility. Practice inclusion is tracked independently of inherited numbering so an author can replace the practice title renderer without altering counter or ToC policy. The common PDF inclusion path and HTML card emitter retain separate key, page-break and backend policies. Problem counter entry/exit and depth-counter creation are shared, with separate backend rendering and an explicit legacy advancing wrapper. Native article/titlesec part and ordinary headings and existing metadata/abstract adapters already own their semantic roles and are not rewritten merely for symmetry. See the candidate hook table in STYLING_REFERENCE.md. No change to established structural numbering/reset semantics is approved in this phase; new policy and comprehensive styling remain later work.

## Comprehensive styling conventions
Use public presentation hooks and native LaTeX package settings rather than redefining semantic commands. See STYLING_REFERENCE.md. Book presentation hooks initialize before automatic printstyle load; xourse retains semantic operations. Paired layout hooks must maintain required list/item contracts and compatible begin/end grouping. Preserve resource destination/metadata and code execution independent of appearance. Native amsthm, FancyVerb, tcolorbox, geometry, enumitem, titlesec/titleps/titletoc and hyperref controls remain available. HTML styling remains CSS-driven. No course-specific QR/appendix policy in general-purpose renderers.

## Selected-answer appendix (candidate)
The answer collection phase uses an immediate external \jobname.xmanswers stream, not stored typeset boxes. The collector is a default-off PDF semantic feature; the same response processors own inline display and collection eligibility independently. At original response processing time, resolve local values and preserve supported mathematical notation. A record contains the current numeric chapter/activity/section title context, hierarchical problem number, encounter ordinal within that problem, and mathematical value. Record the context with each entry rather than depending on mutable boundary state at replay. Do not reset existing numbering counters, reinput activities or replay Sage when rendering. A separate appendix command closes the current stream and inputs the records through the public presentation hooks; do not input a stale previous-run file. See FEATURE_REFERENCE.md for policy and limitations. This is intentionally answers to selected problems, not a comprehensive grading export. Prefer omissions and location-specific warnings over guessing at unsupported responses.
