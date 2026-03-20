#!/usr/bin/env bash
# lib/file.sh - File utility functions for enhancebash.
#
# Usage: source this file; do not execute directly.
#   source /path/to/lib/file.sh
#
# Public functions:
#   enb_file_exists PATH
#   enb_file_is_readable PATH
#   enb_file_is_writable PATH
#   enb_file_size PATH
#   enb_file_is_empty PATH
#   enb_file_line_count PATH
#   enb_file_ensure_parent PATH
#   enb_file_delete PATH
#   enb_file_copy SRC DST
#   enb_file_move SRC DST

enb_file_exists() {
    if [[ $# -ne 1 ]]; then
        echo "enb_file_exists: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"
    [[ -f "$path" ]]
}

enb_file_is_readable() {
    if [[ $# -ne 1 ]]; then
        echo "enb_file_is_readable: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"
    [[ -f "$path" && -r "$path" ]]
}

enb_file_is_writable() {
    if [[ $# -ne 1 ]]; then
        echo "enb_file_is_writable: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"
    [[ -f "$path" && -w "$path" ]]
}

enb_file_size() {
    if [[ $# -ne 1 ]]; then
        echo "enb_file_size: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"
    local size_bytes

    if [[ ! -f "$path" ]]; then
        echo "enb_file_size: file not found: $path" >&2
        return 1
    fi

    size_bytes="$(stat -c '%s' -- "$path" 2>/dev/null)" || {
        echo "enb_file_size: failed to read file size: $path" >&2
        return 1
    }

    printf '%s\n' "$size_bytes"
}

enb_file_is_empty() {
    if [[ $# -ne 1 ]]; then
        echo "enb_file_is_empty: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"
    [[ -f "$path" && ! -s "$path" ]]
}

enb_file_line_count() {
    if [[ $# -ne 1 ]]; then
        echo "enb_file_line_count: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"
    local line_count

    if [[ ! -f "$path" || ! -r "$path" ]]; then
        echo "enb_file_line_count: file is not readable: $path" >&2
        return 1
    fi

    line_count="$(wc -l < "$path" 2>/dev/null)" || {
        echo "enb_file_line_count: failed to count lines: $path" >&2
        return 1
    }

    line_count="${line_count#"${line_count%%[![:space:]]*}"}"
    line_count="${line_count%"${line_count##*[![:space:]]}"}"
    printf '%s\n' "$line_count"
}

enb_file_ensure_parent() {
    if [[ $# -ne 1 ]]; then
        echo "enb_file_ensure_parent: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"
    local parent_dir

    parent_dir="$(dirname -- "$path")"
    mkdir -p -- "$parent_dir" 2>/dev/null || {
        echo "enb_file_ensure_parent: failed to create parent directory: $parent_dir" >&2
        return 1
    }
}

enb_file_delete() {
    if [[ $# -ne 1 ]]; then
        echo "enb_file_delete: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"

    if [[ ! -f "$path" ]]; then
        echo "enb_file_delete: not a regular file: $path" >&2
        return 1
    fi

    rm -- "$path" 2>/dev/null || {
        echo "enb_file_delete: failed to delete file: $path" >&2
        return 1
    }
}

enb_file_copy() {
    if [[ $# -ne 2 ]]; then
        echo "enb_file_copy: requires 2 arguments, got $#" >&2
        return 1
    fi

    local source_path="$1"
    local destination_path="$2"

    if [[ ! -f "$source_path" || ! -r "$source_path" ]]; then
        echo "enb_file_copy: source file is not readable: $source_path" >&2
        return 1
    fi

    cp -- "$source_path" "$destination_path" 2>/dev/null || {
        echo "enb_file_copy: failed to copy file to: $destination_path" >&2
        return 1
    }
}

enb_file_move() {
    if [[ $# -ne 2 ]]; then
        echo "enb_file_move: requires 2 arguments, got $#" >&2
        return 1
    fi

    local source_path="$1"
    local destination_path="$2"

    if [[ ! -f "$source_path" ]]; then
        echo "enb_file_move: source file not found: $source_path" >&2
        return 1
    fi

    mv -- "$source_path" "$destination_path" 2>/dev/null || {
        echo "enb_file_move: failed to move file to: $destination_path" >&2
        return 1
    }
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "$(basename "${BASH_SOURCE[0]}"): this file must be sourced, not executed." >&2
    echo "  source ${BASH_SOURCE[0]}" >&2
    exit 1
fi
