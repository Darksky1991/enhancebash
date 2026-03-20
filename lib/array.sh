#!/usr/bin/env bash
# lib/array.sh - Array utility functions for enhancebash.
#
# Usage: source this file; do not execute directly.
#   source /path/to/lib/array.sh
#
# Public functions:
#   enb_array_contains ELEMENT [ELEMENT...]
#   enb_array_length [ELEMENT...]
#   enb_array_dedup [ELEMENT...]
#   enb_array_join DELIMITER [ELEMENT...]
#   enb_array_reverse [ELEMENT...]

enb_array_contains() {
    if [[ $# -lt 1 ]]; then
        echo "enb_array_contains: requires at least 1 argument, got $#" >&2
        return 1
    fi

    local target="$1"
    local value

    shift
    for value in "$@"; do
        if [[ "$value" == "$target" ]]; then
            return 0
        fi
    done

    return 1
}

enb_array_length() {
    printf '%s\n' "$#"
}

enb_array_dedup() {
    local value
    local key
    local -A seen=()

    for value in "$@"; do
        # Prefix key to avoid empty-key associative array subscript errors.
        key="k:${value}"
        if [[ -z "${seen[$key]+_}" ]]; then
            seen["$key"]=1
            printf '%s\n' "$value"
        fi
    done
}

enb_array_join() {
    if [[ $# -lt 1 ]]; then
        echo "enb_array_join: requires at least 1 argument, got $#" >&2
        return 1
    fi

    local delimiter="$1"
    local result
    local value

    shift
    if [[ $# -eq 0 ]]; then
        printf '\n'
        return 0
    fi

    result="$1"
    shift

    for value in "$@"; do
        result+="${delimiter}${value}"
    done

    printf '%s\n' "$result"
}

enb_array_reverse() {
    local values=("$@")
    local index

    for (( index=${#values[@]} - 1; index>=0; index-- )); do
        printf '%s\n' "${values[$index]}"
    done
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "$(basename "${BASH_SOURCE[0]}"): this file must be sourced, not executed." >&2
    echo "  source ${BASH_SOURCE[0]}" >&2
    exit 1
fi
