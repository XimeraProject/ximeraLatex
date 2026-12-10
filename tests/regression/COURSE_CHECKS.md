# Real-course compatibility checks

Use the existing v2.7.2-full course Codespace. Work in disposable clones, not the active checkout. Test branches: MAC1140 and MAC2233 test/ximera-baseline-reconciliation-20261202. Current package target a3b4796fa53732f48cbba31ad6fdac28bc44acfa. All 106 package blobs and modes verified identical in both trials.

## Representative activity and bake
MAC1140: UniversalObjectsandProperties/mathematicalModeling/whatIsMathematicalReasoning.tex (explicit author, outcomes, video, footnote, definitions and course interjections); UniversalObjectsandProperties/mathematicalModeling/goals.tex (long outcomes list, no author). MAC2233: Limits/introduction/starsAtNight.tex and Limits/introduction/geometricView.tex (check course-specific preamble, graph, lecture and default author).
Run from each clone's root using explicit local package files. The regular xmlatex wrapper installs a symlink in the container's TEXMF tree; use a dedicated/disposable container if using that wrapper. Do not switch the global symlink in a shared active environment merely to test. For direct luaxake in the existing container, set TEXINPUTS and LUAINPUTS for the clone's package and verify kpsewhich results before running. Example:
```sh
export TEXINPUTS="$PWD/.ximera_local//:"
export LUAINPUTS="$PWD/.ximera_local/luaxake//:"
kpsewhich ximera.cls
kpsewhich -format=lua luaxake-transform-html.lua
texlua .ximera_local/luaxake/luaxake bake --compile pdf,html --noclean -j 1 PATH_TO_ACTIVITY.tex
```
The module resolution check is important; if it does not select the clone's Lua module, stop and use the normal xmlatex workflow in a separate disposable container. Do not frost, serve, name, or push. For the larger check use normal PDF workflow for MAC1140 fullText.tex and MAC2233 limitsSection.tex; randomized Sage tiles may need a separate SageTeX pass and are not expected to produce valid static answers without it. Record errors separately from missing Sage output, and inspect actual PDF pagination/ToC and baked HTML. Check the video element data-youtube and actual progress tracking on a staging server separately; markup alone does not verify credit persistence.

## BLOCKING — Xronos production release gate: YouTube iframe grading

**OPEN. Do not replace the production XimeraLaTeX publisher or publish content baked with this renderer until the server migration below passes staging validation, or explicitly revert the iframe renderer (including the synchronized .dtx and regenerated output).** This is a release dependency, not an ordinary cosmetic check. Revisit this section whenever promoting the feature-and-styling-refactor branch, selecting a production publishing version, or rebaking production courses.

The new activity markup is an iframe with class xmyoutube, data-youtube=VIDEO_ID and a youtube-nocookie.com embed URL containing enablejsapi=1. It is deliberately not class youtube-player: the existing Xronos initialization would treat that class as a div to replace. At server checkpoint f262d26, activity.js initializes only .youtube-player, youtube.js reads data-youtube and creates a YT.Player, and progress-bar.js counts only .youtube-player. Unmodified production can silently exclude the new iframe from grades and award full credit to video-only activities. See the linked review notes in ../../notesFromReview.md.

- [ ] In XronosUF/server, support both legacy published divs and the new existing iframes, including mixed pages; attach YT.Player to the existing iframe rather than replacing it. Supply the actual hosting page origin, preserve privacy-enhanced embedding, event handlers, persistent player identity, and responsive/fullscreen behavior.
- [ ] Update player discovery, grade denominator, persistent-data listeners and xAPI telemetry consistently; preserve existing fractionViewed semantics and the 80% completion threshold. Avoid double counting or initialization. Preserve old stored progress across page reload and republishing (including stable ID assignment).
- [ ] Audit prior authored video-ID/full-URL usage, old and new markup, player/API readiness and failure handling. Test multiple videos, video-only pages, problems plus videos, partial progress, threshold credit, refresh/revisit, grade/LTI sync and old published pages. Compare actual student experience and persisted grades in a disposable staging course before production.
- [ ] Record tested server commit, deployment version, successful staging evidence and explicit approval here before switching production publishing. If migration cannot be verified, revert the renderer and its associated fixtures before deployment.

DTX synchronization: mirror the approved HTML renderer in src/interactives/video.dtx during the final synchronization pass, preserving the production prerequisite in permanent documentation. PDF and xourse video behavior are unchanged.
