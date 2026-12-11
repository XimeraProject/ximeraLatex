# Regression testing — consolidated development branch

This branch is the intended home for independent regression testing and development
documentation. This is the **consolidation checkpoint**, not yet the independent
external-checkout runner migration. Production files in this branch are an incidental
snapshot of master, not the implementation to develop or release here. Do not merge
this branch back into production to obtain test tools.

## Source inventory and provenance

| Source | Exact commit | Content |
| --- | --- | --- |
| Upstream master | 00b95fca399b23ee64fb577b12ded70bf540930c | All 129 accessibility files, 60 functional-regression files and existing development references |
| Upstream Comprehensive-Integration | 6fe102b48d36f3a63808d0fdb9548ff737273472 | 67 functional-regression files (seven additional files, four revised files), integration testing guide and nine feature PR guides |
| XronosUF/ximeraLatexDev deferred development | 5879f1e24ebae175d6e9d36ddc552bee2429bd5a | Optional answer-collection regression script and nine authored/cache fixtures |

The canonical functional suite is the complete Comprehensive-Integration version.
The four differing master files are preserved byte-for-byte under
`tests/regression/profiles/master/` with their original relative paths:

- tests/regression/check-foldable.sh
- tests/regression/check-html-review.sh
- tests/regression/feature-fixtures/foldable.tex
- tests/regression/run-regression-batch.sh

These are preserved inputs for the forthcoming profile migration, not runnable
standalone scripts in their present nested directory. In particular, the integration
foldable suite tests the deprecated expandable wrapper, whereas master's fixture
does not. The integration default batch selects a larger set of acceptance suites.
Do not run the integration batch against master and call every unavailable feature a
regression. Preserve both contracts when generalizing the runner.

The optional answer-collection suite is present at its original paths
(`tests/regression/check-answer-collection.sh` and `answer-fixtures/`).
It is deliberately not registered in the default or all-candidate batch yet;
it requires a source checkout containing the deferred optional package.
No optional production package or class change has been copied.

## Documentation

- [Functional regression guide](regression/README.md) and [course checks](regression/COURSE_CHECKS.md)
- [Accessibility report](accessibility/ACCESSIBILITY_REPORT.md), [runner guide](accessibility/README.md), [defect register](accessibility/defect-register.md), [observed findings](accessibility/observed-findings.md) and [investigation log](accessibility/investigation-log.md)
- [Integration testing guide](../TESTING_GUIDE.md) and feature-specific guides in [docs](../docs)
- [Regression test plan](../REGRESSION_TEST_PLAN.md), [development guide](../DEVELOPMENT_GUIDE.md), [AI handoff](../AI_REVIEW_HANDOFF.md), [feature reference](../FEATURE_REFERENCE.md), and [styling reference](../STYLING_REFERENCE.md)

The historical development/fork records remain in their original pinned branches,
including REFACTORING_PROGRESS.md, SYNC_AUDIT.md and notesFromReview.md. Those
working notes include course-specific and provisional material; they are not
copied wholesale into the public testing branch. Relevant accepted test findings
are already represented in the published regression documentation. Earlier
instructions in historical docs may refer to the original colocated workflow.

## Next migration stage

Separate harness location, fixture location, and implementation-under-test
location for every runner, including nested subprocesses. Record both harness
and source commits and validate class/adapter/Lua resolution. Preserve named
master-compatible, integration and deferred-feature profiles; unsupported
features must not be silently treated as passes. Preserve exact existing
assertions and native controls. Test against a clean master checkout and
integration checkout with no tests copied into the actual production checkout.
Compare old and new runner outputs on the same toolchain, and inspect any
differences before deleting test infrastructure from production branches.
The new branch may retain production snapshot files until the external-source
migration is verified. The cleanup is a separate maintainer-reviewed operation.
Neither master nor Comprehensive-Integration is modified by this consolidation.
