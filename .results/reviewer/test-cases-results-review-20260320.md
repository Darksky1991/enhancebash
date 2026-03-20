# Review: Test Cases and Results Completeness/Accuracy

Date: 2026-03-20
Scope: tests/lib/test_lib.sh and .results/test-engineer/lib-test-report-20260320.md

## Findings

### High: Real implementation defect is correctly detected and blocks green test status
- Problem:
  - The test case for empty-element dedup consistently fails with `bad array subscript`.
  - Evidence: [tests/lib/test_lib.sh](tests/lib/test_lib.sh#L271), [tests/lib/test_lib.sh](tests/lib/test_lib.sh#L273), [lib/array.sh](lib/array.sh#L42), [lib/array.sh](lib/array.sh#L43), [.results/test-engineer/lib-test-report-20260320.md](.results/test-engineer/lib-test-report-20260320.md#L59).
- Impact:
  - `enb_array_dedup` is not safe for inputs containing empty strings.
  - Test suite exits non-zero, so current implementation cannot be considered release-ready.
- Trigger:
  - Call `enb_array_dedup "" "a" ""`.
- Fix recommendation:
  - Avoid associative-array indexing with raw empty key.
  - Use a sentinel encoding for keys (for example prefix + delimiter + value) or handle empty string as explicit special case before map access.

### Medium: Epoch round-trip assertion is timezone-fragile, reducing cross-environment accuracy
- Problem:
  - `date.from-epoch` expects a fixed calendar date for epoch `86400`.
  - Evidence: [tests/lib/test_lib.sh](tests/lib/test_lib.sh#L300).
- Impact:
  - Test may pass in east-of-UTC timezones and fail in west-of-UTC timezones, producing environment-dependent results.
  - This weakens confidence in report reproducibility across CI runners.
- Trigger:
  - Run suite with a timezone where `date -d "@86400" +%Y-%m-%d` is not `1970-01-02`.
- Fix recommendation:
  - Normalize test timezone (`TZ=UTC`) for epoch-related assertions, or compute expected value via the same runtime `date` command and compare against that derived expected value.

### Medium: Error-message contract coverage is partial, not complete
- Problem:
  - The suite checks stderr function-name contract only for selected failure paths, while many functions only have status assertions.
  - Evidence: helper exists at [tests/lib/test_lib.sh](tests/lib/test_lib.sh#L104), but targeted calls are limited (for example [tests/lib/test_lib.sh](tests/lib/test_lib.sh#L172), [tests/lib/test_lib.sh](tests/lib/test_lib.sh#L224), [tests/lib/test_lib.sh](tests/lib/test_lib.sh#L301)).
- Impact:
  - Regressions in error message format (`function_name:` prefix) can slip through undetected for untested error branches.
  - This conflicts with project-level troubleshooting expectations for stderr diagnostics.
- Trigger:
  - Change stderr text in an unasserted failure branch (for example missing-argument branches) without changing exit code.
- Fix recommendation:
  - Add a minimal matrix for each module: one missing-arg case and one execution-failure case asserting both non-zero status and stderr function-name prefix.

## Open Questions / Assumptions
- Assumption: Empty string is intended to be a valid array element for `enb_array_dedup` (consistent with current edge-case test intent).
- Assumption: Date conversion semantics are local-time based unless explicitly fixed to UTC.

## Handoff Tasks for Implementer
1. Fix `enb_array_dedup` empty-element handling in [lib/array.sh](lib/array.sh#L37).
2. Make epoch assertions deterministic in [tests/lib/test_lib.sh](tests/lib/test_lib.sh#L298) and [tests/lib/test_lib.sh](tests/lib/test_lib.sh#L300).
3. Expand stderr-contract assertions across remaining public functions in [tests/lib/test_lib.sh](tests/lib/test_lib.sh).
4. Re-run `bash tests/run_tests.sh` and update the archived result document if failure count changes.
