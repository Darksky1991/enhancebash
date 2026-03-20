#!/usr/bin/env bash
set -euo pipefail

_test_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

bash "${_test_dir}/lib/test_lib.sh"
