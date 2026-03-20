#!/usr/bin/env bash
# lib/number.sh - Integer utility functions for enhancebash.
#
# Usage: source this file; do not execute directly.
#   source /path/to/lib/number.sh
#
# Public functions:
#   enb_number_is_integer VAL
#   enb_number_is_positive VAL
#   enb_number_is_negative VAL
#   enb_number_abs VAL
#   enb_number_min A B
#   enb_number_max A B
#   enb_number_clamp VAL MIN MAX
#   enb_number_in_range VAL MIN MAX

__enb_number_is_integer_value() {
    if [[ $# -ne 1 ]]; then
        return 1
    fi

    local value="$1"
    [[ "$value" =~ ^-?[0-9]+$ ]]
}

enb_number_is_integer() {
    if [[ $# -ne 1 ]]; then
        echo "enb_number_is_integer: requires 1 argument, got $#" >&2
        return 1
    fi

    local value="$1"
    __enb_number_is_integer_value "$value"
}

enb_number_is_positive() {
    if [[ $# -ne 1 ]]; then
        echo "enb_number_is_positive: requires 1 argument, got $#" >&2
        return 1
    fi

    local value="$1"

    __enb_number_is_integer_value "$value" || return 1
    (( value > 0 ))
}

enb_number_is_negative() {
    if [[ $# -ne 1 ]]; then
        echo "enb_number_is_negative: requires 1 argument, got $#" >&2
        return 1
    fi

    local value="$1"

    __enb_number_is_integer_value "$value" || return 1
    (( value < 0 ))
}

enb_number_abs() {
    if [[ $# -ne 1 ]]; then
        echo "enb_number_abs: requires 1 argument, got $#" >&2
        return 1
    fi

    local value="$1"

    if ! __enb_number_is_integer_value "$value"; then
        echo "enb_number_abs: invalid integer: $value" >&2
        return 1
    fi

    if (( value < 0 )); then
        value=$(( -value ))
    fi

    printf '%s\n' "$value"
}

enb_number_min() {
    if [[ $# -ne 2 ]]; then
        echo "enb_number_min: requires 2 arguments, got $#" >&2
        return 1
    fi

    local left="$1"
    local right="$2"

    if ! __enb_number_is_integer_value "$left" || ! __enb_number_is_integer_value "$right"; then
        echo "enb_number_min: invalid integer argument" >&2
        return 1
    fi

    if (( left <= right )); then
        printf '%s\n' "$left"
    else
        printf '%s\n' "$right"
    fi
}

enb_number_max() {
    if [[ $# -ne 2 ]]; then
        echo "enb_number_max: requires 2 arguments, got $#" >&2
        return 1
    fi

    local left="$1"
    local right="$2"

    if ! __enb_number_is_integer_value "$left" || ! __enb_number_is_integer_value "$right"; then
        echo "enb_number_max: invalid integer argument" >&2
        return 1
    fi

    if (( left >= right )); then
        printf '%s\n' "$left"
    else
        printf '%s\n' "$right"
    fi
}

enb_number_clamp() {
    if [[ $# -ne 3 ]]; then
        echo "enb_number_clamp: requires 3 arguments, got $#" >&2
        return 1
    fi

    local value="$1"
    local min_value="$2"
    local max_value="$3"

    if ! __enb_number_is_integer_value "$value" || ! __enb_number_is_integer_value "$min_value" || ! __enb_number_is_integer_value "$max_value"; then
        echo "enb_number_clamp: invalid integer argument" >&2
        return 1
    fi

    if (( min_value > max_value )); then
        echo "enb_number_clamp: min cannot be greater than max" >&2
        return 1
    fi

    if (( value < min_value )); then
        printf '%s\n' "$min_value"
    elif (( value > max_value )); then
        printf '%s\n' "$max_value"
    else
        printf '%s\n' "$value"
    fi
}

enb_number_in_range() {
    if [[ $# -ne 3 ]]; then
        echo "enb_number_in_range: requires 3 arguments, got $#" >&2
        return 1
    fi

    local value="$1"
    local min_value="$2"
    local max_value="$3"

    if ! __enb_number_is_integer_value "$value" || ! __enb_number_is_integer_value "$min_value" || ! __enb_number_is_integer_value "$max_value"; then
        echo "enb_number_in_range: invalid integer argument" >&2
        return 1
    fi

    if (( min_value > max_value )); then
        echo "enb_number_in_range: min cannot be greater than max" >&2
        return 1
    fi

    (( value >= min_value && value <= max_value ))
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "$(basename "${BASH_SOURCE[0]}"): this file must be sourced, not executed." >&2
    echo "  source ${BASH_SOURCE[0]}" >&2
    exit 1
fi
