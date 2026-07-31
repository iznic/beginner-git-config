#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
fail=0

check() {
    if "$@"; then
        printf 'ok: %s\n' "$*"
    else
        printf 'failed: %s\n' "$*" >&2
        fail=1
    fi
}

check bash -n "$ROOT/install.sh"
check bash -n "$ROOT/lib/common.sh"
check bash -n "$ROOT/tests/check.sh"
check python3 -c 'import tomllib, pathlib, sys; tomllib.loads(pathlib.Path(sys.argv[1]).read_text())' "$ROOT/config/git.toml"
check test -f "$ROOT/.gitconfig"
check grep -q '^\[pull\]' "$ROOT/.gitconfig"
check grep -q 'rebase = true' "$ROOT/.gitconfig"
check grep -q '^\[color\]' "$ROOT/.gitconfig"
check grep -q 'ui = auto' "$ROOT/.gitconfig"
check "$ROOT/install.sh" --dry-run --config "$ROOT/config/git.toml"

if [ "$fail" -ne 0 ]; then
    exit 1
fi

printf 'all checks passed\n'
