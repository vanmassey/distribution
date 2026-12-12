#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEST_ROOT"' EXIT

prepare_case() {
    rm -rf -- "$TEST_ROOT/project"
    mkdir -p "$TEST_ROOT/project/scripts" "$TEST_ROOT/project/config" "$TEST_ROOT/project/packages"
    cp "$ROOT_DIR/scripts/validate-config.sh" "$TEST_ROOT/project/scripts/"
    cp "$ROOT_DIR/config/ecne.conf" "$TEST_ROOT/project/config/"
    cp "$ROOT_DIR/packages/base.txt" "$TEST_ROOT/project/packages/"
}

expect_pass() {
    bash "$TEST_ROOT/project/scripts/validate-config.sh" >/dev/null
    printf '[PASS] valid baseline configuration\n'
}

expect_failure() {
    local label="$1"
    if bash "$TEST_ROOT/project/scripts/validate-config.sh" >"$TEST_ROOT/output" 2>&1; then
        printf '[FAIL] validator accepted %s\n' "$label" >&2
        cat "$TEST_ROOT/output" >&2
        exit 1
    fi
    printf '[PASS] validator rejected %s\n' "$label"
}

prepare_case
expect_pass

prepare_case
sed -i 's/TRISQUEL_SUITE="ecne"/TRISQUEL_SUITE="noble"/' "$TEST_ROOT/project/config/ecne.conf"
expect_failure "an unreviewed suite"

prepare_case
sed -i 's#https://archive.trisquel.org/trisquel/#https://packages.example.invalid/#' "$TEST_ROOT/project/config/ecne.conf"
expect_failure "a third-party package mirror"

prepare_case
sed -i 's/BUILD_DIR="build"/BUILD_DIR="outside"/' "$TEST_ROOT/project/config/ecne.conf"
expect_failure "an output directory outside build/"

prepare_case
printf '\napt\n' >> "$TEST_ROOT/project/packages/base.txt"
expect_failure "a duplicate base package"

prepare_case
printf ' apt\n' >> "$TEST_ROOT/project/packages/base.txt"
expect_failure "whitespace around a package name"

prepare_case
printf '\n--allow-unauthenticated\n' >> "$TEST_ROOT/project/packages/base.txt"
expect_failure "an invalid package-list entry"

printf '\nAll configuration policy tests passed.\n'
