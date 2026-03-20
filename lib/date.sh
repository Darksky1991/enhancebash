#!/usr/bin/env bash
# lib/date.sh - Date utility functions for enhancebash (GNU date on Linux).
#
# Usage: source this file; do not execute directly.
#   source /path/to/lib/date.sh
#
# Public functions:
#   enb_date_now [FORMAT]
#   enb_date_format DATE [FORMAT]
#   enb_date_add_days DATE DAYS
#   enb_date_diff_days DATE1 DATE2
#   enb_date_is_valid DATE
#   enb_date_to_epoch DATE
#   enb_date_from_epoch EPOCH [FORMAT]

__enb_date_validate() {
    if [[ $# -ne 1 ]]; then
        return 1
    fi

    local date_value="$1"
    local normalized

    if [[ ! "$date_value" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
        return 1
    fi

    normalized="$(date -d "$date_value" +%Y-%m-%d 2>/dev/null)" || return 1
    [[ "$normalized" == "$date_value" ]]
}

enb_date_now() {
    if [[ $# -gt 1 ]]; then
        echo "enb_date_now: requires 0 or 1 argument, got $#" >&2
        return 1
    fi

    local format='%Y-%m-%d'
    local now_value

    if [[ $# -eq 1 ]]; then
        format="$1"
    fi

    now_value="$(date +"$format" 2>/dev/null)" || {
        echo "enb_date_now: failed to get current date" >&2
        return 1
    }

    printf '%s\n' "$now_value"
}

enb_date_format() {
    if [[ $# -lt 1 || $# -gt 2 ]]; then
        echo "enb_date_format: requires 1 or 2 arguments, got $#" >&2
        return 1
    fi

    local date_value="$1"
    local format='%Y-%m-%d'
    local formatted

    if [[ $# -eq 2 ]]; then
        format="$2"
    fi

    if ! __enb_date_validate "$date_value"; then
        echo "enb_date_format: invalid date: $date_value" >&2
        return 1
    fi

    formatted="$(date -d "$date_value" +"$format" 2>/dev/null)" || {
        echo "enb_date_format: failed to format date: $date_value" >&2
        return 1
    }

    printf '%s\n' "$formatted"
}

enb_date_add_days() {
    if [[ $# -ne 2 ]]; then
        echo "enb_date_add_days: requires 2 arguments, got $#" >&2
        return 1
    fi

    local date_value="$1"
    local day_delta="$2"
    local shifted

    if ! __enb_date_validate "$date_value"; then
        echo "enb_date_add_days: invalid date: $date_value" >&2
        return 1
    fi

    if [[ ! "$day_delta" =~ ^-?[0-9]+$ ]]; then
        echo "enb_date_add_days: invalid day offset: $day_delta" >&2
        return 1
    fi

    shifted="$(date -d "$date_value ${day_delta} day" +%Y-%m-%d 2>/dev/null)" || {
        echo "enb_date_add_days: failed to shift date: $date_value" >&2
        return 1
    }

    printf '%s\n' "$shifted"
}

enb_date_diff_days() {
    if [[ $# -ne 2 ]]; then
        echo "enb_date_diff_days: requires 2 arguments, got $#" >&2
        return 1
    fi

    local date_left="$1"
    local date_right="$2"
    local left_epoch
    local right_epoch
    local diff

    if ! __enb_date_validate "$date_left"; then
        echo "enb_date_diff_days: invalid date: $date_left" >&2
        return 1
    fi

    if ! __enb_date_validate "$date_right"; then
        echo "enb_date_diff_days: invalid date: $date_right" >&2
        return 1
    fi

    left_epoch="$(date -d "$date_left" +%s 2>/dev/null)" || {
        echo "enb_date_diff_days: failed to parse date: $date_left" >&2
        return 1
    }

    right_epoch="$(date -d "$date_right" +%s 2>/dev/null)" || {
        echo "enb_date_diff_days: failed to parse date: $date_right" >&2
        return 1
    }

    diff=$(( (right_epoch - left_epoch) / 86400 ))
    printf '%s\n' "$diff"
}

enb_date_is_valid() {
    if [[ $# -ne 1 ]]; then
        echo "enb_date_is_valid: requires 1 argument, got $#" >&2
        return 1
    fi

    local date_value="$1"
    __enb_date_validate "$date_value"
}

enb_date_to_epoch() {
    if [[ $# -ne 1 ]]; then
        echo "enb_date_to_epoch: requires 1 argument, got $#" >&2
        return 1
    fi

    local date_value="$1"
    local epoch

    if ! __enb_date_validate "$date_value"; then
        echo "enb_date_to_epoch: invalid date: $date_value" >&2
        return 1
    fi

    epoch="$(date -d "$date_value" +%s 2>/dev/null)" || {
        echo "enb_date_to_epoch: failed to convert date: $date_value" >&2
        return 1
    }

    printf '%s\n' "$epoch"
}

enb_date_from_epoch() {
    if [[ $# -lt 1 || $# -gt 2 ]]; then
        echo "enb_date_from_epoch: requires 1 or 2 arguments, got $#" >&2
        return 1
    fi

    local epoch_value="$1"
    local format='%Y-%m-%d'
    local converted

    if [[ $# -eq 2 ]]; then
        format="$2"
    fi

    if [[ ! "$epoch_value" =~ ^-?[0-9]+$ ]]; then
        echo "enb_date_from_epoch: invalid epoch value: $epoch_value" >&2
        return 1
    fi

    converted="$(date -d "@$epoch_value" +"$format" 2>/dev/null)" || {
        echo "enb_date_from_epoch: failed to convert epoch value: $epoch_value" >&2
        return 1
    }

    printf '%s\n' "$converted"
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "$(basename "${BASH_SOURCE[0]}"): this file must be sourced, not executed." >&2
    echo "  source ${BASH_SOURCE[0]}" >&2
    exit 1
fi
