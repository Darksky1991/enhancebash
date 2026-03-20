#!/usr/bin/env bash
# lib/init.sh - Load enhancebash library modules.
#
# Usage: source this file; do not execute directly.
#   source /path/to/lib/init.sh

if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    echo "$(basename "${BASH_SOURCE[0]}"): this file must be sourced, not executed." >&2
    echo "  source ${BASH_SOURCE[0]}" >&2
    exit 1
fi

_enb_lib_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if ! source "${_enb_lib_dir}/string.sh"; then
    echo "init.sh: failed to source ${_enb_lib_dir}/string.sh" >&2
    return 1
fi

if ! source "${_enb_lib_dir}/number.sh"; then
    echo "init.sh: failed to source ${_enb_lib_dir}/number.sh" >&2
    return 1
fi

if ! source "${_enb_lib_dir}/file.sh"; then
    echo "init.sh: failed to source ${_enb_lib_dir}/file.sh" >&2
    return 1
fi

if ! source "${_enb_lib_dir}/dir.sh"; then
    echo "init.sh: failed to source ${_enb_lib_dir}/dir.sh" >&2
    return 1
fi

if [[ -f "${_enb_lib_dir}/array.sh" ]]; then
    if ! source "${_enb_lib_dir}/array.sh"; then
        echo "init.sh: failed to source ${_enb_lib_dir}/array.sh" >&2
        return 1
    fi
fi

if [[ -f "${_enb_lib_dir}/date.sh" ]]; then
    if ! source "${_enb_lib_dir}/date.sh"; then
        echo "init.sh: failed to source ${_enb_lib_dir}/date.sh" >&2
        return 1
    fi
fi

if [[ -f "${_enb_lib_dir}/log.sh" ]]; then
    if ! source "${_enb_lib_dir}/log.sh"; then
        echo "init.sh: failed to source ${_enb_lib_dir}/log.sh" >&2
        return 1
    fi
fi

unset _enb_lib_dir
