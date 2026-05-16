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
MANIFEST_FILE="$SCRIPT_DIR/openscad-targets.tsv"
OUTPUT_DIR="$PROJECT_ROOT/build/openscad"
DRY_RUN=0
MAX_LOG_LINES=40

usage() {
    cat <<'EOF'
Usage:
  scripts/openscad-export.sh list [MODEL]
  scripts/openscad-export.sh build TARGET [TARGET ...]
  scripts/openscad-export.sh build MODEL
  scripts/openscad-export.sh build all
  scripts/openscad-export.sh menu
  scripts/openscad-export.sh validate

Options:
  --output-dir PATH   Write STL output under PATH instead of build/openscad
  --openscad-bin BIN  Use a specific OpenSCAD binary
  --dry-run           Print the OpenSCAD commands without executing them
  -h, --help          Show this help text

Notes:
  - TARGET is a full manifest id such as rack_1u_cable_power_suite/front_comb.
  - MODEL is the prefix before the slash; building a model exports its printable targets.
  - build all exports every manifest entry tagged printable.
  - Layout-only targets remain opt-in so build all does not duplicate individual parts.
EOF
}

info() {
    printf '[info] %s\n' "$1"
}

pass() {
    printf '[pass] %s\n' "$1"
}

fail() {
    printf '[fail] %s\n' "$1" >&2
}

is_safe_temp_dir() {
    local temp_dir="$1"

    [[ -n "$temp_dir" && "$temp_dir" != "/" && -d "$temp_dir" && -O "$temp_dir" ]]
}

trim() {
    local value="$1"

    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%"${value##*[![:space:]]}"}"
    printf '%s' "$value"
}

show_log_preview() {
    local log_file="$1"

    if [[ -f "$log_file" ]]; then
        sed -n "1,${MAX_LOG_LINES}p" "$log_file" >&2
    fi
}

require_openscad() {
    if ! command -v "$OPENSCAD_BIN" >/dev/null 2>&1; then
        fail "OpenSCAD binary not found: $OPENSCAD_BIN"
        return 1
    fi
}

ensure_output_dir() {
    if ! mkdir -p "$OUTPUT_DIR"; then
        fail "Unable to write to output directory: $OUTPUT_DIR"
        return 1
    fi
}

manifest_lines() {
    local line

    while IFS= read -r line || [[ -n "$line" ]]; do
        [[ -z "$line" || "$line" == \#* ]] && continue
        printf '%s\n' "$line"
    done < "$MANIFEST_FILE"
}

has_tag() {
    local tags=",$1,"
    local wanted="$2"

    [[ "$tags" == *",${wanted},"* ]]
}

log_slug() {
    local slug="$1"

    slug="${slug//\//__}"
    slug="${slug// /_}"
    printf '%s' "$slug"
}

print_command() {
    printf '  '
    printf '%q ' "$@"
    printf '\n'
}

list_targets() {
    local filter="${1:-}"
    local line
    local target_id
    local scad_path
    local tags
    local defines

    printf '%-45s %-18s %s\n' 'TARGET' 'TAGS' 'SOURCE'
    while IFS= read -r line; do
        IFS=$'\t' read -r target_id scad_path tags defines <<< "$line"
        if [[ -n "$filter" && "$target_id" != "$filter"/* && "$target_id" != "$filter" ]]; then
            continue
        fi
        printf '%-45s %-18s %s\n' "$target_id" "$tags" "$scad_path"
    done < <(manifest_lines)
}

append_line_if_new() {
    local line="$1"
    local target_id
    local -n seen_ref="$2"
    local -n lines_ref="$3"

    IFS=$'\t' read -r target_id _ <<< "$line"
    if [[ -n "${seen_ref[$target_id]:-}" ]]; then
        return 0
    fi

    seen_ref[$target_id]=1
    lines_ref+=("$line")
}

find_exact_target() {
    local wanted="$1"
    local line
    local target_id

    while IFS= read -r line; do
        IFS=$'\t' read -r target_id _ <<< "$line"
        if [[ "$target_id" == "$wanted" ]]; then
            printf '%s\n' "$line"
            return 0
        fi
    done < <(manifest_lines)

    return 1
}

collect_printable_targets() {
    local line
    local tags

    while IFS= read -r line; do
        IFS=$'\t' read -r _ _ tags _ <<< "$line"
        if has_tag "$tags" printable; then
            printf '%s\n' "$line"
        fi
    done < <(manifest_lines)
}

collect_model_targets() {
    local model="$1"
    local include_layouts="${2:-0}"
    local line
    local target_id
    local tags
    local found=0

    while IFS= read -r line; do
        IFS=$'\t' read -r target_id _ tags _ <<< "$line"
        [[ "$target_id" == "$model"/* ]] || continue

        if has_tag "$tags" printable || { [[ "$include_layouts" -eq 1 ]] && has_tag "$tags" layout; }; then
            printf '%s\n' "$line"
            found=1
        fi
    done < <(manifest_lines)

    [[ "$found" -eq 1 ]]
}

build_target_line() {
    local line="$1"
    local target_id
    local scad_path
    local tags
    local defines
    local source_file
    local output_file
    local log_dir
    local log_file
    local define_value
    local -a cmd
    local -a define_items

    IFS=$'\t' read -r target_id scad_path tags defines <<< "$line"
    source_file="$PROJECT_ROOT/$scad_path"
    output_file="$OUTPUT_DIR/$target_id.stl"
    log_dir="$OUTPUT_DIR/logs"
    log_file="$log_dir/$(log_slug "$target_id").log"

    if [[ ! -f "$source_file" ]]; then
        fail "Missing SCAD source for $target_id: $source_file"
        return 1
    fi

    mkdir -p "$(dirname "$output_file")" "$log_dir" || {
        fail "Unable to create output directories for $target_id"
        return 1
    }

    cmd=("$OPENSCAD_BIN" -q -o "$output_file")
    IFS=';' read -r -a define_items <<< "$defines"
    for define_value in "${define_items[@]}"; do
        define_value="$(trim "$define_value")"
        [[ -z "$define_value" ]] && continue
        cmd+=(-D "$define_value")
    done
    cmd+=("$source_file")

    info "Building $target_id"
    if [[ "$DRY_RUN" -eq 1 ]]; then
        print_command "${cmd[@]}"
        return 0
    fi

    if "${cmd[@]}" >"$log_file" 2>&1; then
        if [[ -s "$output_file" ]]; then
            pass "$target_id -> $output_file"
            return 0
        fi
        fail "$target_id produced no STL output"
        show_log_preview "$log_file"
        return 1
    fi

    fail "$target_id"
    show_log_preview "$log_file"
    return 1
}

build_specs() {
    local -a requested=("$@")
    local -a lines=()
    local spec
    local line
    local matched=0
    local status=0
    local -A seen=()

    if [[ "${#requested[@]}" -eq 0 ]]; then
        fail 'No target, model, or all selector provided.'
        return 1
    fi

    for spec in "${requested[@]}"; do
        matched=0

        if [[ "$spec" == "all" ]]; then
            while IFS= read -r line; do
                append_line_if_new "$line" seen lines
                matched=1
            done < <(collect_printable_targets)
        else
            if line="$(find_exact_target "$spec")"; then
                append_line_if_new "$line" seen lines
                matched=1
            else
                while IFS= read -r line; do
                    append_line_if_new "$line" seen lines
                    matched=1
                done < <(collect_model_targets "$spec" 0)
            fi
        fi

        if [[ "$matched" -eq 0 ]]; then
            fail "Unknown target or model: $spec"
            status=1
        fi
    done

    for line in "${lines[@]}"; do
        if ! build_target_line "$line"; then
            status=1
        fi
    done

    return "$status"
}

build_model_menu() {
    local line
    local target_id
    local model
    local choice
    local -a models=()
    local -A seen=()

    while IFS= read -r line; do
        IFS=$'\t' read -r target_id _ <<< "$line"
        model="${target_id%%/*}"
        if [[ -z "${seen[$model]:-}" ]]; then
            seen[$model]=1
            models+=("$model")
        fi
    done < <(manifest_lines)

    PS3='Choose a model: '
    select choice in "${models[@]}" 'Cancel'; do
        case "$choice" in
            '')
                printf 'Invalid selection.\n' >&2
                ;;
            'Cancel')
                return 1
                ;;
            *)
                build_specs "$choice"
                return "$?"
                ;;
        esac
    done
}

build_target_menu() {
    local line
    local target_id
    local tags
    local choice
    local -a targets=()

    while IFS= read -r line; do
        IFS=$'\t' read -r target_id _ tags _ <<< "$line"
        targets+=("$target_id [$tags]")
    done < <(manifest_lines)

    PS3='Choose a target: '
    select choice in "${targets[@]}" 'Cancel'; do
        case "$choice" in
            '')
                printf 'Invalid selection.\n' >&2
                ;;
            'Cancel')
                return 1
                ;;
            *)
                target_id="${choice%% \[*}"
                build_specs "$target_id"
                return "$?"
                ;;
        esac
    done
}

menu() {
    local choice

    PS3='Choose an action: '
    select choice in \
        'Build all printable targets' \
        'Build one model' \
        'Build one target' \
        'List targets' \
        'Quit'; do
        case "$choice" in
            'Build all printable targets')
                build_specs all
                return "$?"
                ;;
            'Build one model')
                build_model_menu
                return "$?"
                ;;
            'Build one target')
                build_target_menu
                return "$?"
                ;;
            'List targets')
                list_targets
                ;;
            'Quit')
                return 0
                ;;
            '')
                printf 'Invalid selection.\n' >&2
                ;;
        esac
    done
}

validate() {
    local verifier="$PROJECT_ROOT/.github/skills/openscad-toolchain-setup/scripts/verify-openscad-toolchain.sh"
    local tmp_dir
    local original_output_dir="$OUTPUT_DIR"
    local status=0

    if [[ -f "$verifier" ]]; then
        info 'Running OpenSCAD toolchain verifier'
        if ! "$verifier" --project-root "$PROJECT_ROOT" --openscad-bin "$OPENSCAD_BIN"; then
            return 1
        fi
    fi

    tmp_dir="$(mktemp -d)" || {
        fail 'Failed to create temporary directory for validation.'
        return 1
    }

    if ! is_safe_temp_dir "$tmp_dir"; then
        fail "Unsafe temporary directory: $tmp_dir"
        return 1
    fi

    OUTPUT_DIR="$tmp_dir"
    if ! build_specs \
        rack_1u_cable_power_suite/front_comb \
        rack_aesthetic_louver_1u_2u/module_1u \
        rack-1u-rockpi-hdd/tray \
        rack-3u-fan-120mm-split/top; then
        status=1
    fi
    OUTPUT_DIR="$original_output_dir"
    if is_safe_temp_dir "$tmp_dir"; then
        rm -rf "$tmp_dir"
    fi

    return "$status"
}

main() {
    local command=''
    local -a specs=()

    if [[ ! -f "$MANIFEST_FILE" ]]; then
        fail "Manifest file not found: $MANIFEST_FILE"
        exit 1
    fi

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --output-dir)
                OUTPUT_DIR="$2"
                shift 2
                ;;
            --openscad-bin)
                OPENSCAD_BIN="$2"
                shift 2
                ;;
            --dry-run)
                DRY_RUN=1
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            list|build|menu|validate)
                if [[ -z "$command" ]]; then
                    command="$1"
                else
                    specs+=("$1")
                fi
                shift
                ;;
            *)
                specs+=("$1")
                shift
                ;;
        esac
    done

    if ! require_openscad; then
        exit 1
    fi

    if ! ensure_output_dir; then
        exit 1
    fi

    if [[ -z "$command" ]]; then
        if [[ -t 0 && -t 1 ]]; then
            command='menu'
        else
            usage >&2
            exit 2
        fi
    fi

    case "$command" in
        list)
            list_targets "${specs[0]:-}"
            ;;
        build)
            build_specs "${specs[@]}"
            ;;
        menu)
            menu
            ;;
        validate)
            validate
            ;;
    esac
}

main "$@"