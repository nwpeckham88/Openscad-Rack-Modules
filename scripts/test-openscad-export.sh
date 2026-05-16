#!/usr/bin/env bash

set -u -o pipefail

OPENSCAD_BIN="${OPENSCAD_BIN:-openscad}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || {
    printf 'Failed to determine script directory.\n' >&2
    exit 1
}
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)" || {
    printf 'Failed to determine project root.\n' >&2
    exit 1
}
EXPORT_SCRIPT="$SCRIPT_DIR/openscad-export.sh"
VERIFY_SCRIPT="$PROJECT_ROOT/.github/skills/openscad-toolchain-setup/scripts/verify-openscad-toolchain.sh"

fail() {
    printf '[fail] %s\n' "$1" >&2
    exit 1
}

is_safe_temp_dir() {
    local temp_dir="$1"

    [[ -n "$temp_dir" && "$temp_dir" != "/" && -d "$temp_dir" && -O "$temp_dir" ]]
}

TMP_DIR="$(mktemp -d)" || fail 'Failed to create temporary directory.'

is_safe_temp_dir "$TMP_DIR" || fail "Unsafe temporary directory: $TMP_DIR"

trap 'is_safe_temp_dir "$TMP_DIR" && rm -rf "$TMP_DIR"' EXIT

if [[ -f "$VERIFY_SCRIPT" ]]; then
    bash "$VERIFY_SCRIPT" --project-root "$PROJECT_ROOT" --openscad-bin "$OPENSCAD_BIN" ||
        fail 'Toolchain verification failed.'
fi

bash "$EXPORT_SCRIPT" list >/dev/null || fail 'Manifest listing failed.'
bash "$EXPORT_SCRIPT" --output-dir "$TMP_DIR" build rack_1u_led_shadow_blade ||
    fail 'Model export failed for rack_1u_led_shadow_blade.'
bash "$EXPORT_SCRIPT" --output-dir "$TMP_DIR" build \
    rack_aesthetic_louver_1u_2u/module_1u \
    rack-1u-rockpi-hdd/tray \
    rack-3u-fan-120mm-split/top \
    rack_1u_dual_cased_pi_shelf/module ||
    fail 'Exact target export smoke test failed.'
bash "$SCRIPT_DIR/openscad-export-all.sh" --dry-run >/dev/null ||
    fail 'Batch wrapper dry run failed.'

for artifact in \
    "$TMP_DIR/rack_1u_led_shadow_blade/module.stl" \
    "$TMP_DIR/rack_1u_led_shadow_blade/light_blade.stl" \
    "$TMP_DIR/rack_aesthetic_louver_1u_2u/module_1u.stl" \
    "$TMP_DIR/rack-1u-rockpi-hdd/tray.stl" \
    "$TMP_DIR/rack-3u-fan-120mm-split/top.stl" \
    "$TMP_DIR/rack_1u_dual_cased_pi_shelf/module.stl"; do
    [[ -s "$artifact" ]] || fail "Expected STL output missing: $artifact"
done

printf 'OpenSCAD export smoke test passed.\n'