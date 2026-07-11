#!/usr/bin/env bash
set -u

log() {
    printf '%s\n' "$*"
}

warn() {
    printf 'warning: %s\n' "$*" >&2
}

die() {
    printf 'error: %s\n' "$*" >&2
    exit 1
}

toml_string() {
    local file="$1"
    local key="$2"
    local fallback="$3"
    local line value
    line="$(grep -E "^[[:space:]]*${key}[[:space:]]*=" "$file" | head -n 1 || true)"
    if [ -z "$line" ]; then
        printf '%s\n' "$fallback"
        return 0
    fi
    value="${line#*=}"
    value="${value%%#*}"
    value="$(printf '%s' "$value" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' -e 's/^"//' -e 's/"$//')"
    printf '%s\n' "$value"
}

backup_path() {
    local target="$1"
    local suffix="$2"
    local backup="${target}${suffix}"
    if [ -e "$backup" ] || [ -L "$backup" ]; then
        backup="${backup}.$(date +%Y%m%d%H%M%S)"
    fi
    printf '%s\n' "$backup"
}

link_config() {
    local source="$1"
    local target="$2"
    local mode="$3"
    if [ "$mode" = "copy" ]; then
        cp -f "$source" "$target"
    else
        ln -sfn "$source" "$target"
    fi
}
