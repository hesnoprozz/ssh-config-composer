#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT_DIR/bin/ssh-config-build"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

includes="$TMP_DIR/empty.json"
printf '[]\n' > "$includes"

if "$BUILD" --config "$includes" --check >/dev/null 2>&1; then
  printf 'empty include list was accepted\n' >&2
  exit 1
fi

printf 'empty include list rejected\n'
