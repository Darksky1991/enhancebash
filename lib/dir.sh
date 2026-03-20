#!/usr/bin/env bash
# lib/dir.sh - Directory utility functions for enhancebash.
#
# Usage: source this file; do not execute directly.
#   source /path/to/lib/dir.sh
#
# Public functions:
#   enb_dir_exists PATH
#   enb_dir_ensure PATH
#   enb_dir_is_empty PATH
#   enb_dir_list_files PATH [PATTERN]
#   enb_dir_list_dirs PATH
#   enb_dir_remove PATH

enb_dir_exists() {
    if [[ $# -ne 1 ]]; then
        echo "enb_dir_exists: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"
    [[ -d "$path" ]]
}

enb_dir_ensure() {
    if [[ $# -ne 1 ]]; then
        echo "enb_dir_ensure: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"
    mkdir -p -- "$path" 2>/dev/null || {
        echo "enb_dir_ensure: failed to create directory: $path" >&2
        return 1
    }
}

enb_dir_is_empty() {
    if [[ $# -ne 1 ]]; then
        echo "enb_dir_is_empty: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"
    local first_entry

    if [[ ! -d "$path" ]]; then
        return 1
    fi

    first_entry="$(find "$path" -mindepth 1 -maxdepth 1 -print -quit 2>/dev/null)" || {
        echo "enb_dir_is_empty: failed to inspect directory: $path" >&2
        return 1
    }

    [[ -z "$first_entry" ]]
}

enb_dir_list_files() {
    if [[ $# -lt 1 || $# -gt 2 ]]; then
        echo "enb_dir_list_files: requires 1 or 2 arguments, got $#" >&2
        return 1
    fi

    local path="$1"
    local pattern='*'

    if [[ $# -eq 2 ]]; then
        pattern="$2"
    fi

    if [[ ! -d "$path" ]]; then
        echo "enb_dir_list_files: directory not found: $path" >&2
        return 1
    fi

    find "$path" -mindepth 1 -maxdepth 1 -type f -name "$pattern" -print 2>/dev/null || {
        echo "enb_dir_list_files: failed to list files in directory: $path" >&2
        return 1
    }
}

enb_dir_list_dirs() {
    if [[ $# -ne 1 ]]; then
        echo "enb_dir_list_dirs: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"

    if [[ ! -d "$path" ]]; then
        echo "enb_dir_list_dirs: directory not found: $path" >&2
        return 1
    fi

    find "$path" -mindepth 1 -maxdepth 1 -type d -print 2>/dev/null || {
        echo "enb_dir_list_dirs: failed to list directories in: $path" >&2
        return 1
    }
}

enb_dir_remove() {
    if [[ $# -ne 1 ]]; then
        echo "enb_dir_remove: requires 1 argument, got $#" >&2
        return 1
    fi

    local path="$1"

    if [[ ! -d "$path" ]]; then
        echo "enb_dir_remove: directory not found: $path" >&2
        return 1
    fi

    rmdir -- "$path" 2>/dev/null || {
        echo "enb_dir_remove: failed to remove directory (must be empty): $path" >&2
        return 1
    }
}

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "$(basename "${BASH_SOURCE[0]}"): this file must be sourced, not executed." >&2
    echo "  source ${BASH_SOURCE[0]}" >&2
    exit 1
fi
