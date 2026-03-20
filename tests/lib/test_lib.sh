#!/usr/bin/env bash
set -euo pipefail

_TEST_TOTAL=0
_TEST_FAILURES=0
_TEST_TMP_ROOT=''
_REPO_ROOT=''
_FAILED_CASES=()

_record_pass() {
    local case_name="$1"
    _TEST_TOTAL=$(( _TEST_TOTAL + 1 ))
    printf 'PASS: %s\n' "$case_name"
}

_record_fail() {
    local case_name="$1"
    local detail="$2"
    _TEST_TOTAL=$(( _TEST_TOTAL + 1 ))
    _TEST_FAILURES=$(( _TEST_FAILURES + 1 ))
    _FAILED_CASES+=("${case_name} - ${detail}")
    printf 'FAIL: %s\n' "$case_name" >&2
    printf '  detail: %s\n' "$detail" >&2
}

_run_command_capture() {
    local out_var_name="$1"
    local err_var_name="$2"
    local status_var_name="$3"
    shift 3

    local out_file
    local err_file
    local out_text
    local err_text
    local command_status

    out_file="$(mktemp "${_TEST_TMP_ROOT}/out.XXXXXX")"
    err_file="$(mktemp "${_TEST_TMP_ROOT}/err.XXXXXX")"

    set +e
    "$@" >"${out_file}" 2>"${err_file}"
    command_status=$?
    set -e

    out_text="$(cat "${out_file}")"
    err_text="$(cat "${err_file}")"
    rm -f -- "${out_file}" "${err_file}"

    printf -v "${out_var_name}" '%s' "${out_text}"
    printf -v "${err_var_name}" '%s' "${err_text}"
    printf -v "${status_var_name}" '%s' "${command_status}"
}

assert_equal() {
    local case_name="$1"
    local actual="$2"
    local expected="$3"

    if [[ "$actual" != "$expected" ]]; then
        _record_fail "$case_name" "expected [${expected}], actual [${actual}]"
        return
    fi

    _record_pass "$case_name"
}

assert_success() {
    local case_name="$1"
    shift

    local out
    local err
    local status

    _run_command_capture out err status "$@"

    if [[ "$status" -ne 0 ]]; then
        _record_fail "$case_name" "expected exit 0, got ${status}; stderr=${err}"
        return
    fi

    _record_pass "$case_name"
}

assert_failure() {
    local case_name="$1"
    shift

    local out
    local err
    local status

    _run_command_capture out err status "$@"

    if [[ "$status" -eq 0 ]]; then
        _record_fail "$case_name" "expected non-zero exit, got 0; stdout=${out}"
        return
    fi

    _record_pass "$case_name"
}

assert_failure_with_stderr() {
    local case_name="$1"
    local expected_substring="$2"
    shift 2

    local out
    local err
    local status

    _run_command_capture out err status "$@"

    if [[ "$status" -eq 0 ]]; then
        _record_fail "$case_name" "expected non-zero exit, got 0"
        return
    fi

    if [[ "$err" != *"$expected_substring"* ]]; then
        _record_fail "$case_name" "stderr missing [${expected_substring}], got [${err}]"
        return
    fi

    _record_pass "$case_name"
}

_load_libs() {
    local repo_root="$1"

    # shellcheck disable=SC1091
    source "${repo_root}/lib/string.sh"
    # shellcheck disable=SC1091
    source "${repo_root}/lib/number.sh"
    # shellcheck disable=SC1091
    source "${repo_root}/lib/file.sh"
    # shellcheck disable=SC1091
    source "${repo_root}/lib/dir.sh"
    # shellcheck disable=SC1091
    source "${repo_root}/lib/array.sh"
    # shellcheck disable=SC1091
    source "${repo_root}/lib/date.sh"
    # shellcheck disable=SC1091
    source "${repo_root}/lib/init.sh"
}

test_string_cases() {
    local joined
    local split_result

    assert_equal "string.trim.normal" "$(enb_string_trim '  hello  ')" "hello"
    assert_equal "string.ltrim.tab-space" "$(enb_string_ltrim $'\t  hi')" "hi"
    assert_equal "string.rtrim.trailing-space" "$(enb_string_rtrim 'hi   ')" "hi"
    assert_equal "string.rtrim.mixed-whitespace" "$(enb_string_rtrim $'hi \t ')" "hi"
    assert_failure_with_stderr "string.rtrim.missing-arg" "enb_string_rtrim" enb_string_rtrim
    assert_failure_with_stderr "string.rtrim.too-many-args" "enb_string_rtrim" enb_string_rtrim "hi" "there"
    assert_success "string.contains.empty-needle" enb_string_contains "abc" ""
    assert_failure "string.contains.miss" enb_string_contains "abc" "xyz"
    assert_success "string.starts-with.empty-prefix" enb_string_starts_with "abc" ""
    assert_success "string.ends-with.empty-suffix" enb_string_ends_with "abc" ""
    assert_equal "string.length.unicode-as-bytes" "$(enb_string_length 'abc')" "3"
    assert_success "string.is-empty.whitespace" enb_string_is_empty $' \t '
    assert_failure "string.is-empty.non-empty" enb_string_is_empty "x"
    assert_equal "string.upper.basic" "$(enb_string_upper 'abC')" "ABC"
    assert_equal "string.lower.basic" "$(enb_string_lower 'AbC')" "abc"
    assert_equal "string.replace.first" "$(enb_string_replace 'a-a-a' 'a' 'x')" "x-a-a"
    assert_equal "string.replace-all" "$(enb_string_replace_all 'a-a-a' 'a' 'x')" "x-x-x"

    split_result="$(enb_string_split 'a::b::c' '::' | tr '\n' ',' | sed 's/,$//')"
    assert_equal "string.split.multi-char-delimiter" "${split_result}" "a,b,c"

    joined="$(enb_string_join ',' a b c)"
    assert_equal "string.join.normal" "${joined}" "a,b,c"

    assert_equal "string.join.empty-elements" "$(enb_string_join ',')" ""
    assert_failure_with_stderr "string.split.empty-delimiter" "enb_string_split" enb_string_split "abc" ""
    assert_failure_with_stderr "string.trim.missing-arg" "enb_string_trim" enb_string_trim
    assert_failure_with_stderr "string.lower.missing-arg" "enb_string_lower" enb_string_lower
}

test_number_cases() {
    assert_failure_with_stderr "number.is-integer.missing-arg" "enb_number_is_integer" enb_number_is_integer
    assert_success "number.is-integer.negative" enb_number_is_integer "-42"
    assert_failure "number.is-integer.float" enb_number_is_integer "3.14"
    assert_success "number.is-positive" enb_number_is_positive "7"
    assert_failure "number.is-positive.zero" enb_number_is_positive "0"
    assert_success "number.is-negative" enb_number_is_negative "-7"
    assert_failure "number.is-negative.zero" enb_number_is_negative "0"
    assert_equal "number.abs" "$(enb_number_abs '-9')" "9"
    assert_equal "number.min" "$(enb_number_min 2 -1)" "-1"
    assert_equal "number.max" "$(enb_number_max 2 -1)" "2"
    assert_equal "number.clamp.low" "$(enb_number_clamp -2 1 10)" "1"
    assert_equal "number.clamp.mid" "$(enb_number_clamp 5 1 10)" "5"
    assert_equal "number.clamp.high" "$(enb_number_clamp 15 1 10)" "10"
    assert_success "number.in-range.lower-boundary" enb_number_in_range 1 1 10
    assert_success "number.in-range.upper-boundary" enb_number_in_range 10 1 10
    assert_failure "number.in-range.out-of-range" enb_number_in_range 11 1 10
    assert_failure_with_stderr "number.clamp.invalid-range" "enb_number_clamp" enb_number_clamp 5 10 1
}

test_file_and_dir_cases() {
    local work_dir="${_TEST_TMP_ROOT}/workspace"
    local sample_file="${work_dir}/sample.txt"
    local copied_file="${work_dir}/sample.copy.txt"
    local moved_file="${work_dir}/sample.moved.txt"
    local nested_file="${work_dir}/nested/path/demo.txt"
    local empty_dir="${work_dir}/empty-dir"
    local list_dir="${work_dir}/list-dir"
    local out
    local err
    local status

    mkdir -p "${work_dir}" "${list_dir}"
    printf 'line1\nline2\n' > "${sample_file}"

    assert_failure_with_stderr "file.exists.missing-arg" "enb_file_exists" enb_file_exists
    assert_success "file.exists" enb_file_exists "${sample_file}"
    assert_success "file.readable" enb_file_is_readable "${sample_file}"
    assert_success "file.writable" enb_file_is_writable "${sample_file}"
    assert_equal "file.size" "$(enb_file_size "${sample_file}")" "12"
    assert_equal "file.line-count" "$(enb_file_line_count "${sample_file}")" "2"
    assert_failure "file.is-empty.false" enb_file_is_empty "${sample_file}"

    : > "${work_dir}/empty.txt"
    assert_success "file.is-empty.true" enb_file_is_empty "${work_dir}/empty.txt"

    assert_success "file.ensure-parent" enb_file_ensure_parent "${nested_file}"
    assert_success "file.copy" enb_file_copy "${sample_file}" "${copied_file}"
    assert_success "file.move" enb_file_move "${copied_file}" "${moved_file}"
    assert_success "file.delete" enb_file_delete "${moved_file}"
    assert_failure_with_stderr "file.size.not-found" "enb_file_size" enb_file_size "${work_dir}/missing.txt"
    assert_failure_with_stderr "file.delete.directory" "enb_file_delete" enb_file_delete "${work_dir}"

    assert_failure_with_stderr "dir.exists.missing-arg" "enb_dir_exists" enb_dir_exists
    assert_success "dir.ensure" enb_dir_ensure "${empty_dir}"
    assert_success "dir.exists.true" enb_dir_exists "${empty_dir}"
    assert_failure "dir.exists.false" enb_dir_exists "${work_dir}/missing-dir"
    assert_success "dir.is-empty.true" enb_dir_is_empty "${empty_dir}"
    printf 'x' > "${empty_dir}/x.txt"
    assert_failure "dir.is-empty.false" enb_dir_is_empty "${empty_dir}"
    assert_failure_with_stderr "dir.remove.non-empty" "enb_dir_remove" enb_dir_remove "${empty_dir}"

    mkdir -p "${list_dir}/a" "${list_dir}/b"
    printf 'log' > "${list_dir}/app.log"
    printf 'txt' > "${list_dir}/app.txt"

    out="$(enb_dir_list_files "${list_dir}" '*.log' | wc -l | tr -d '[:space:]')"
    assert_equal "dir.list-files.pattern" "${out}" "1"

    out="$(enb_dir_list_dirs "${list_dir}" | wc -l | tr -d '[:space:]')"
    assert_equal "dir.list-dirs" "${out}" "2"

    _run_command_capture out err status enb_dir_list_files "${work_dir}/missing-dir"
    assert_equal "dir.list-files.missing-dir.status" "${status}" "1"
    if [[ "${err}" != *"enb_dir_list_files"* ]]; then
        _record_fail "dir.list-files.missing-dir.stderr" "missing function name in stderr"
    else
        _record_pass "dir.list-files.missing-dir.stderr"
    fi
}

test_array_cases() {
    local dedup_joined
    local reverse_joined
    local out
    local err
    local status

    assert_failure_with_stderr "array.contains.missing-arg" "enb_array_contains" enb_array_contains
    assert_failure_with_stderr "array.join.missing-arg" "enb_array_join" enb_array_join
    assert_success "array.contains.true" enb_array_contains "b" "a" "b" "c"
    assert_failure "array.contains.false" enb_array_contains "x" "a" "b" "c"
    assert_equal "array.length.zero" "$(enb_array_length)" "0"
    assert_equal "array.length.non-zero" "$(enb_array_length a b c)" "3"
    assert_equal "array.join" "$(enb_array_join ',' a b c)" "a,b,c"

    dedup_joined="$(enb_array_dedup a b a c b | tr '\n' ',' | sed 's/,$//')"
    assert_equal "array.dedup.order" "${dedup_joined}" "a,b,c"

    reverse_joined="$(enb_array_reverse a b c | tr '\n' ',' | sed 's/,$//')"
    assert_equal "array.reverse" "${reverse_joined}" "c,b,a"

    _run_command_capture out err status bash -c 'source "$1/lib/array.sh" && enb_array_dedup "" "a" "" >/dev/null' _ "${_REPO_ROOT}"
    if [[ "${status}" -ne 0 ]]; then
        _record_fail "array.dedup.empty-element" "should support empty element; stderr=${err}"
    else
        _record_pass "array.dedup.empty-element"
    fi
}

test_date_cases() {
    local now_value
    local expected_epoch
    local expected_from_epoch

    now_value="$(enb_date_now)"
    if [[ "${now_value}" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
        _record_pass "date.now.format"
    else
        _record_fail "date.now.format" "unexpected format: ${now_value}"
    fi

    assert_success "date.is-valid.true" enb_date_is_valid "2026-03-20"
    assert_failure "date.is-valid.false" enb_date_is_valid "2026-02-30"
    assert_success "date.is-valid.leap-year" enb_date_is_valid "2024-02-29"
    assert_failure "date.is-valid.non-leap" enb_date_is_valid "2025-02-29"

    assert_equal "date.format.default" "$(enb_date_format '2026-03-20')" "2026-03-20"
    assert_equal "date.format.custom" "$(enb_date_format '2026-03-20' '%Y/%m/%d')" "2026/03/20"
    assert_failure_with_stderr "date.format.missing-date-arg" "enb_date_format" enb_date_format
    assert_failure_with_stderr "date.format.too-many-args" "enb_date_format" enb_date_format "2026-03-20" "%Y/%m" "%d"
    assert_failure_with_stderr "date.format.invalid-date" "enb_date_format" enb_date_format "2026-02-30"

    assert_equal "date.add-days.positive" "$(enb_date_add_days '2026-03-20' 10)" "2026-03-30"
    assert_equal "date.add-days.negative" "$(enb_date_add_days '2026-03-20' -5)" "2026-03-15"
    assert_equal "date.diff-days.sign" "$(enb_date_diff_days '2026-03-20' '2026-03-25')" "5"
    expected_epoch="$(date -d '1970-01-02' +%s)"
    expected_from_epoch="$(date -d '@86400' +%Y-%m-%d)"
    assert_equal "date.to-epoch" "$(enb_date_to_epoch '1970-01-02')" "${expected_epoch}"
    assert_equal "date.from-epoch" "$(enb_date_from_epoch '86400')" "${expected_from_epoch}"
    assert_failure_with_stderr "date.to-epoch.missing-arg" "enb_date_to_epoch" enb_date_to_epoch
    assert_failure_with_stderr "date.add-days.invalid-offset" "enb_date_add_days" enb_date_add_days "2026-03-20" "1.5"
}

test_init_and_runtime_scenarios() {
    local loaded_type
    local sandbox="${_TEST_TMP_ROOT}/runtime-scenarios"
    local conf_file="${sandbox}/conf/app.conf"
    local proc_state="${sandbox}/proc/demo.state"
    local proc_tmp="${sandbox}/proc/demo.state.tmp"
    local cache_primary="${sandbox}/cache/demo.tmp"
    local cache_fallback="${sandbox}/cache/demo.fallback"

    loaded_type="$(type -t enb_string_trim || true)"
    assert_equal "init.loads.functions" "${loaded_type}" "function"

    # conf missing fallback scenario
    assert_failure "scenario.conf.default.missing-first" enb_file_exists "${conf_file}"
    assert_success "scenario.conf.default.ensure-parent" enb_file_ensure_parent "${conf_file}"
    printf 'mode=default\n' > "${conf_file}"
    assert_success "scenario.conf.default.created" enb_file_exists "${conf_file}"

    # proc state atomic write scenario
    assert_success "scenario.proc.state.ensure-parent" enb_file_ensure_parent "${proc_tmp}"
    printf 'status=starting\n' > "${proc_tmp}"
    assert_success "scenario.proc.state.move-atomic" enb_file_move "${proc_tmp}" "${proc_state}"
    assert_equal "scenario.proc.state.line-count" "$(enb_file_line_count "${proc_state}")" "1"

    # cache cleanup rollback scenario
    assert_success "scenario.cache.ensure-parent.primary" enb_file_ensure_parent "${cache_primary}"
    printf 'temp\n' > "${cache_primary}"
    printf 'fallback\n' > "${cache_fallback}"
    assert_success "scenario.cache.delete-primary" enb_file_delete "${cache_primary}"
    assert_success "scenario.cache.fallback-remains" enb_file_exists "${cache_fallback}"
}

test_source_contract_cases() {
    local out
    local err
    local status
    local file_name
    local lib_dir="${_REPO_ROOT}/lib"
    local -a guarded_files=(
        "string.sh"
        "number.sh"
        "file.sh"
        "dir.sh"
        "array.sh"
        "date.sh"
        "init.sh"
    )

    for file_name in "${guarded_files[@]}"; do
        _run_command_capture out err status bash "${lib_dir}/${file_name}"
        if [[ "${status}" -eq 0 ]]; then
            _record_fail "source-guard.${file_name}.status" "expected non-zero when executed directly"
        else
            _record_pass "source-guard.${file_name}.status"
        fi

        if [[ "${err}" != *"must be sourced"* ]]; then
            _record_fail "source-guard.${file_name}.stderr" "missing guard message in stderr"
        else
            _record_pass "source-guard.${file_name}.stderr"
        fi
    done

    _run_command_capture out err status bash -c 'source "$1/lib/string.sh"' _ "${_REPO_ROOT}"
    assert_equal "source-silent.string.stdout" "${out}" ""
    assert_equal "source-silent.string.stderr" "${err}" ""
    assert_equal "source-silent.string.status" "${status}" "0"

    _run_command_capture out err status bash -c 'source "$1/lib/init.sh" && type -t enb_date_now' _ "${_REPO_ROOT}"
    assert_equal "source-init.loads-date-fn.stdout" "${out}" "function"
    assert_equal "source-init.loads-date-fn.stderr" "${err}" ""
    assert_equal "source-init.loads-date-fn.status" "${status}" "0"
}

cleanup() {
    if [[ -n "${_TEST_TMP_ROOT}" && -d "${_TEST_TMP_ROOT}" ]]; then
        rm -rf -- "${_TEST_TMP_ROOT}"
    fi
}

assert_summary() {
    printf '\nTest cases executed: %s\n' "${_TEST_TOTAL}"
    printf 'Test failures: %s\n' "${_TEST_FAILURES}"

    if (( _TEST_FAILURES > 0 )); then
        printf '\nFailed cases:\n' >&2
        local failed
        for failed in "${_FAILED_CASES[@]}"; do
            printf '  - %s\n' "${failed}" >&2
        done
        return 1
    fi

    return 0
}

_main() {
    local test_dir
    local repo_root

    test_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    repo_root="$(cd "${test_dir}/../.." && pwd)"
    _REPO_ROOT="${repo_root}"
    _TEST_TMP_ROOT="$(mktemp -d)"
    trap cleanup EXIT

    _load_libs "${repo_root}"
    test_string_cases
    test_number_cases
    test_file_and_dir_cases
    test_array_cases
    test_date_cases
    test_init_and_runtime_scenarios
    test_source_contract_cases

    assert_summary
}

_main "$@"
