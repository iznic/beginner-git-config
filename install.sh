#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=lib/common.sh
. "${SCRIPT_DIR}/lib/common.sh"

CONFIG_FILE="${SCRIPT_DIR}/config/git.toml"
DRY_RUN=0

usage() {
    cat <<'USAGE'
Usage: ./install.sh [--dry-run] [--config PATH]

Link the sample .gitconfig into the current home directory.
USAGE
}

while [ "$#" -gt 0 ]; do
    case "$1" in
        --dry-run)
            DRY_RUN=1
            ;;
        --config)
            shift
            [ "$#" -gt 0 ] || die "--config needs a path"
            CONFIG_FILE="$1"
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        *)
            die "unknown option: $1"
            ;;
    esac
    shift
done

[ -f "$CONFIG_FILE" ] || die "missing config: $CONFIG_FILE"
[ -n "${HOME:-}" ] || die "HOME is not set"

source_name="$(toml_string "$CONFIG_FILE" source ".gitconfig")"
target_name="$(toml_string "$CONFIG_FILE" target ".gitconfig")"
backup_suffix="$(toml_string "$CONFIG_FILE" backup_suffix ".backup")"
mode="$(toml_string "$CONFIG_FILE" mode "symlink")"

case "$mode" in
    symlink|copy) ;;
    *) die "unsupported mode: $mode" ;;
esac

source_path="${SCRIPT_DIR}/${source_name}"
case "$target_name" in
    /*) target_path="$target_name" ;;
    *) target_path="${HOME}/${target_name}" ;;
esac
target_dir="$(dirname -- "$target_path")"

[ -f "$source_path" ] || die "missing source: $source_path"
[ -d "$target_dir" ] || die "missing target directory: $target_dir"

if [ "$DRY_RUN" -eq 1 ]; then
    log "source: $source_path"
    log "target: $target_path"
    log "mode: $mode"
    exit 0
fi

if [ -e "$target_path" ] || [ -L "$target_path" ]; then
    backup="$(backup_path "$target_path" "$backup_suffix")"
    cp -p "$target_path" "$backup"
    log "backup: $backup"
fi

link_config "$source_path" "$target_path" "$mode"
log "installed: $target_path"
