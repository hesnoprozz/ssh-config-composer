#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$ROOT_DIR/bin/ssh-config-build"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

fail() {
  printf 'FAIL: %s\n' "$*" >&2
  exit 1
}

pass() {
  printf 'ok - %s\n' "$*"
}

assert_contains() {
  local file="$1"
  local needle="$2"
  grep -Fq -- "$needle" "$file" || fail "missing '$needle' in $file"
}

test_render_order() {
  local out="$TMP_DIR/ssh_config"
  "$BUILD" --out "$out" >/dev/null 2>&1
  assert_contains "$out" "Host bastion"
  assert_contains "$out" "Host db-prod"
  assert_contains "$out" "Host lab-gpu"
  local first
  local second
  first="$(grep -n '^Host bastion$' "$out" | cut -d: -f1)"
  second="$(grep -n '^Host db-prod$' "$out" | cut -d: -f1)"
  [[ "$first" -lt "$second" ]] || fail "include order was not preserved"
  pass "render keeps include order"
}

test_check_mode() {
  "$BUILD" --check >/dev/null
  pass "check mode validates fragments"
}

test_list_mode() {
  local out="$TMP_DIR/hosts.txt"
  "$BUILD" --list > "$out"
  assert_contains "$out" "bastion"
  assert_contains "$out" "dns-cache"
  pass "list mode prints aliases"
}

test_duplicate_alias_rejected() {
  local includes="$TMP_DIR/duplicate.json"
  cat > "$includes" <<'JSON'
[
  "config/fragments/base.json",
  "config/fragments/base.json"
]
JSON
  if "$BUILD" --config "$includes" --check >/dev/null 2>&1; then
    fail "duplicate aliases were accepted"
  fi
  pass "duplicate aliases are rejected"
}

test_missing_fragment_rejected() {
  local includes="$TMP_DIR/missing.json"
  cat > "$includes" <<'JSON'
[
  "config/fragments/not-there.json"
]
JSON
  if "$BUILD" --config "$includes" --check >/dev/null 2>&1; then
    fail "missing fragment was accepted"
  fi
  pass "missing fragments are rejected"
}

test_render_order
test_check_mode
test_list_mode
test_duplicate_alias_rejected
test_missing_fragment_rejected
printf 'all tests passed\n'
