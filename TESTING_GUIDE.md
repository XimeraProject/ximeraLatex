# Batch B — Authoring and localization

Common upstream baseline: 408f056 (HaLLMos merged). Includes freeResponse key syntax, local given state and default given=true (configure with \\xmFreeResponseDefaultGivenfalse), legacy true/false, and Babel active-language tracking, aliases, dictionary fixes and English/no-Babel fallback. No other pending features.

Run `bash tests/regression/check-generated.sh` and `bash tests/regression/run-regression-batch.sh`. Test handout and ordinary PDF, HTML, nested responses, explicit given overrides, multiple languages and local language changes on existing courses. Report SHA, toolchain, logs and minimal reproducer. Independent candidate; actual checkout validation pending.
