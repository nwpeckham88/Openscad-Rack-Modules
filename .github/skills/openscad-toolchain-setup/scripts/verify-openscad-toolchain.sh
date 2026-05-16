#!/usr/bin/env bash

set -u

OPENSCAD_BIN="${OPENSCAD_BIN:-openscad}"
SKIP_REPO=0
PROJECT_ROOT=""
FAILURES=0
MAX_LOG_LINES=40

usage() {
    cat <<'EOF'
Usage: verify-openscad-toolchain.sh [--project-root PATH] [--openscad-bin PATH] [--skip-repo]

Checks:
  - OpenSCAD binary availability and version
  - Plain STL export
  - BOSL2 include resolution
  - NopSCADlib include resolution
  - Optional repo smoke renders for this workspace
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --project-root)
            PROJECT_ROOT="$2"
            shift 2
            ;;
        --openscad-bin)
            OPENSCAD_BIN="$2"
            shift 2
            ;;
        --skip-repo)
            SKIP_REPO=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            printf 'Unknown argument: %s\n' "$1" >&2
            usage >&2
            exit 2
            ;;
    esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)" || {
    printf 'Failed to determine script directory.\n' >&2
    exit 1
}

detect_project_root() {
    local search_dir="$1"

    while [[ "$search_dir" != "/" ]]; do
        if [[ -d "$search_dir/.git" ]] || [[ -d "$search_dir/rack-hdd-1u" ]]; then
            printf '%s\n' "$search_dir"
            return 0
        fi
        search_dir="$(dirname "$search_dir")"
    done

    return 1
}

if [[ -z "$PROJECT_ROOT" ]]; then
    PROJECT_ROOT="$(detect_project_root "$SCRIPT_DIR")" || {
        printf 'Unable to detect project root; use --project-root.\n' >&2
        exit 1
    }
fi

TMP_DIR="$(mktemp -d)" || {
    printf 'Failed to create temporary directory.\n' >&2
    exit 1
}

case "$TMP_DIR" in
    /tmp/*) ;;
    *)
        printf 'Unexpected temporary directory: %s\n' "$TMP_DIR" >&2
        exit 1
        ;;
esac

trap '[[ -n "$TMP_DIR" && "$TMP_DIR" == /tmp/* ]] && rm -rf "$TMP_DIR"' EXIT

info() {
    printf '[info] %s\n' "$1"
}

pass() {
    printf '[pass] %s\n' "$1"
}

fail() {
    printf '[fail] %s\n' "$1" >&2
    FAILURES=$((FAILURES + 1))
}

show_log_preview() {
    local log_file="$1"
    sed -n "1,${MAX_LOG_LINES}p" "$log_file" >&2
}

finish() {
    if [[ "$FAILURES" -ne 0 ]]; then
        printf '\nToolchain verification finished with %d failure(s).\n' "$FAILURES" >&2
        exit 1
    fi

    printf '\nOpenSCAD toolchain verification passed.\n'
    exit 0
}

run_openscad() {
    local label="$1"
    local source_file="$2"
    local output_file="$3"
    local log_file="$4"

    if "$OPENSCAD_BIN" -q -o "$output_file" "$source_file" >"$log_file" 2>&1; then
        if [[ -s "$output_file" ]]; then
            pass "$label"
            return 0
        fi
        fail "$label produced no STL output"
        return 1
    fi

    fail "$label"
    show_log_preview "$log_file"
    return 1
}

run_command() {
    local label="$1"
    local output_file="$2"
    local log_file="$3"
    shift 3

    if "$@" >"$log_file" 2>&1; then
        if [[ -s "$output_file" ]]; then
            pass "$label"
            return 0
        fi
        fail "$label produced no STL output"
        return 1
    fi

    fail "$label"
    show_log_preview "$log_file"
    return 1
}

find_library_dir() {
    local library_name="$1"
    local path_entry
    local -a candidates=()

    if [[ -n "${OPENSCADPATH:-}" ]]; then
        IFS=':' read -r -a path_parts <<<"$OPENSCADPATH"
        for path_entry in "${path_parts[@]}"; do
            candidates+=("$path_entry")
        done
    fi

    candidates+=(
        "$HOME/.local/share/OpenSCAD/libraries"
        "$HOME/Documents/OpenSCAD/libraries"
        "/usr/share/openscad/libraries"
    )

    for path_entry in "${candidates[@]}"; do
        if [[ -d "$path_entry/$library_name" ]]; then
            printf '%s\n' "$path_entry/$library_name"
            return 0
        fi
    done

    return 1
}

if ! command -v "$OPENSCAD_BIN" >/dev/null 2>&1; then
    fail "OpenSCAD binary not found: $OPENSCAD_BIN"
    finish
fi

info "OpenSCAD binary: $(command -v "$OPENSCAD_BIN")"
if ! "$OPENSCAD_BIN" --version; then
    fail 'Unable to query OpenSCAD version'
    finish
fi

if [[ -n "${OPENSCADPATH:-}" ]]; then
    info "OPENSCADPATH=$OPENSCADPATH"
else
    info 'OPENSCADPATH is not set; default library paths will be used'
fi

if bosl2_dir="$(find_library_dir BOSL2 2>/dev/null)"; then
    info "Found BOSL2 at $bosl2_dir"
else
    info 'BOSL2 not found in common library paths; include smoke test will confirm whether OpenSCAD can resolve it'
fi

if nopscadlib_dir="$(find_library_dir NopSCADlib 2>/dev/null)"; then
    info "Found NopSCADlib at $nopscadlib_dir"
else
    info 'NopSCADlib not found in common library paths; include smoke test will confirm whether OpenSCAD can resolve it'
fi

cat >"$TMP_DIR/plain.scad" <<'EOF'
$fa = 8;
$fs = 0.5;
cube([10, 20, 30], center = true);
EOF
run_openscad 'Plain OpenSCAD STL export' "$TMP_DIR/plain.scad" "$TMP_DIR/plain.stl" "$TMP_DIR/plain.log"

cat >"$TMP_DIR/bosl2.scad" <<'EOF'
include <BOSL2/std.scad>
cuboid([10, 12, 14], rounding = 1);
EOF
if run_openscad 'BOSL2 include resolution' "$TMP_DIR/bosl2.scad" "$TMP_DIR/bosl2.stl" "$TMP_DIR/bosl2.log"; then
    if [[ -z "${bosl2_dir:-}" ]]; then
        info 'BOSL2 resolved successfully outside the common library paths'
    fi
fi

cat >"$TMP_DIR/nopscadlib.scad" <<'EOF'
include <NopSCADlib/lib.scad>
cube([10, 10, 10], center = true);
EOF
if run_openscad 'NopSCADlib include resolution' "$TMP_DIR/nopscadlib.scad" "$TMP_DIR/nopscadlib.stl" "$TMP_DIR/nopscadlib.log"; then
    if [[ -z "${nopscadlib_dir:-}" ]]; then
        info 'NopSCADlib resolved successfully outside the common library paths'
    fi
fi

if [[ "$SKIP_REPO" -eq 0 ]]; then
    if [[ -f "$PROJECT_ROOT/rack-hdd-1u/rack_hdd_1u.scad" ]]; then
        run_command \
            'Repo smoke render: rack_hdd_1u companion' \
            "$TMP_DIR/rack_hdd_1u_companion.stl" \
            "$TMP_DIR/repo-hdd.log" \
            "$OPENSCAD_BIN" -q -D 'part="companion"' \
            -o "$TMP_DIR/rack_hdd_1u_companion.stl" \
            "$PROJECT_ROOT/rack-hdd-1u/rack_hdd_1u.scad"
    else
        info 'Skipping rack_hdd_1u repo smoke render; file not present'
    fi

    if [[ -f "$PROJECT_ROOT/rack-3u-fan-120mm/rack_3u_fan_120mm_split.scad" ]]; then
        run_command \
            'Repo smoke render: rack_3u_fan_120mm_split top' \
            "$TMP_DIR/rack_3u_fan_top.stl" \
            "$TMP_DIR/repo-fan.log" \
            "$OPENSCAD_BIN" -q -D 'part="top"' \
            -o "$TMP_DIR/rack_3u_fan_top.stl" \
            "$PROJECT_ROOT/rack-3u-fan-120mm/rack_3u_fan_120mm_split.scad"
    else
        info 'Skipping rack_3u_fan_120mm_split repo smoke render; file not present'
    fi
fi

finish