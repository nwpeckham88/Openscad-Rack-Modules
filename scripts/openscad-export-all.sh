#!/usr/bin/env bash

set -u -o pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || {
    printf 'Failed to determine script directory.\n' >&2
    exit 1
}

bash "$SCRIPT_DIR/openscad-export.sh" build all "$@"