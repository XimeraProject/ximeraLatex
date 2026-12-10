# Batch C — Interactive improvements

Common upstream baseline: 408f056. Includes warning-only grouped validator fallback, passive Sage plot markers (zero/one/two optional arguments), and YouTube iframe player API and data identifier. Individual validators and ordinary SageTeX PDF remain unchanged. Old sageCell/sageOutput remain in this standalone batch; Batch A retires them. MathJax RGB export belongs to Batch A.

Run `bash tests/regression/check-generated.sh` and `bash tests/regression/run-regression-batch.sh`; explicitly run `bash tests/regression/check-sageplot.sh` with SageTeX installed. Test real Sage PDF and online embeds in representative courses. Grouped validation is temporarily disabled, not fixed. UF Xronos production must not deploy the iframe API migration without compatible grading support. Markup tests do not verify remote runtime or grading. Report SHA, logs and minimal reproduction. Actual isolated checkout tests pending.
