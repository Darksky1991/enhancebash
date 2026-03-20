#!/usr/bin/env bash
# lib/string.sh - String utility functions for enhancebash.
#
# Usage: source this file; do not execute directly.
#   source /path/to/lib/string.sh
#
# Public functions:
#   enb_string_trim STR
#   enb_string_ltrim STR
#   enb_string_rtrim STR
#   enb_string_contains HAYSTACK NEEDLE
#   enb_string_starts_with STR PREFIX
#   enb_string_ends_with STR SUFFIX
#   enb_string_length STR
#   enb_string_is_empty STR
#   enb_string_upper STR
#   enb_string_lower STR
#   enb_string_replace STR OLD NEW
#   enb_string_replace_all STR OLD NEW
#   enb_string_split STR DELIMITER
#   enb_string_join DELIMITER [ELEMENT...]

enb_string_ltrim() {
    if [[ $# -ne 1 ]]; then
        echo "enb_string_ltrim: requires 1 argument, got $#" >&2
        return 1
    fi

    local value="$1"
    local trimmed

    trimmed="${value#"${value%%[![:space:]]*}"}"
    printf '%s\n' "$trimmed"
}

enb_string_rtrim() {
    if [[ $# -ne 1 ]]; then
        echo "enb_string_rtrim: requires 1 argument, got $#" >&2
        return 1
    fi

    local value="$1"
    local trimmed

    trimmed="${value%"${value##*[![:space:]]}"}"
    printf '%s\n' "$trimmed"
}

enb_string_trim() {
    if [[ $# -ne 1 ]]; then
        echo "enb_string_trim: requires 1 argument, got $#" >&2
        return 1
    fi

    local value="$1"
    local trimmed

    trimmed="$(enb_string_ltrim "$value")" || return 1
    trimmed="$(enb_string_rtrim "$trimmed")" || return 1
    printf '%s\n' "$trimmed"
}

enb_string_contains() {
    if [[ $# -ne 2 ]]; then
        echo "enb_string_contains: requires 2 arguments, got $#" >&2
        return 1
    fi

    local haystack="$1"
    local needle="$2"

    [[ "$haystack" == *"$needle"* ]]
}

enb_string_starts_with() {
    if [[ $# -ne 2 ]]; then
        echo "enb_string_starts_with: requires 2 arguments, got $#" >&2
        return 1
    fi

    local value="$1"
    local prefix="$2"

    [[ "$value" == "$prefix"* ]]
}

enb_string_ends_with() {
    if [[ $# -ne 2 ]]; then
        echo "enb_string_ends_with: requires 2 arguments, got $#" >&2
        return 1
    fi

    local value="$1"
    local suffix="$2"

    [[ "$value" == *"$suffix" ]]
}

enb_string_length() {
    if [[ $# -ne 1 ]]; then
        echo "enb_string_length: requires 1 argument, got $#" >&2
        return 1
    fi

    local value="$1"
    printf '%s\n' "${#value}"
}

enb_string_is_empty() {
    if [[ $# -ne 1 ]]; then
        echo "enb_string_is_empty: requires 1 argument, got $#" >&2
        return 1
    fi

    local value="$1"
    local trimmed

    trimmed="$(enb_string_trim "$value")" || return 1
    [[ -z "$trimmed" ]]
}

enb_string_upper() {
    if [[ $# -ne 1 ]]; then
        echo "enb_string_upper: requires 1 argument, got $#" >&2
        return 1
    fi

    local value="$1"
    printf '%s\n' "${value^^}"
}

enb_string_lower() {
    if [[ $# -ne 1 ]]; then
        echo "enb_string_lower: requires 1 argument, got $#" >&2
        return 1
    fi

    local value="$1"
    printf '%s\n' "${value,,}"
}

enb_string_replace() {
    if [[ $# -ne 3 ]]; then
        echo "enb_string_replace: requires 3 arguments, got $#" >&2
        return 1
    fi

    local value="$1"
    local old="$2"
    local new="$3"

    printf '%s\n' "${value/"$old"/"$new"}"
}

enb_string_replace_all() {
    if [[ $# -ne 3 ]]; then
        echo "enb_string_replace_all: requires 3 arguments, got $#" >&2
        return 1
    fi

    local value="$1"
    local old="$2"
    local new="$3"

    printf '%s\n' "${value//"$old"/"$new"}"
}

enb_string_split() {
    if [[ $# -ne 2 ]]; then
        echo "enb_string_split: requires 2 arguments, got $#" >&2
        return 1
    fi

    local value="$1"
    local delimiter="$2"
    local remaining
    local head

    if [[ -z "$delimiter" ]]; then
        echo "enb_string_split: delimiter cannot be empty" >&2
        return 1
    fi

    remaining="$value"
    while [[ "$remaining" == *"$delimiter"* ]]; do
        head="${remaining%%"$delimiter"*}"
        printf '%s\n' "$head"
        remaining="${remaining#*"$delimiter"}"
    done

    printf '%s\n' "$remaining"
}

enb_string_join() {
    if [[ $# -lt 1 ]]; then
        echo "enb_string_join: requires at least 1 argument, got $#" >&2
        return 1
    fi

    local delimiter="$1"
    shift

    if [[ $# -eq 0 ]]; then
        printf '\n'
        return 0
    fi

    local result="$1"
    local element

    shift
    for element in "$@"; do
        result+="${delimiter}${element}"
    done

    printf '%s\n' "$result"
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "$(basename "${BASH_SOURCE[0]}"): this file must be sourced, not executed." >&2
    echo "  source ${BASH_SOURCE[0]}" >&2
    exit 1
fi
