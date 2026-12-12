#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
PACKAGE_ROOT="$ROOT_DIR/packaging/distribution-desktop"
OUTPUT_DIR="$ROOT_DIR/build/packages"
OUTPUT_PACKAGE="$OUTPUT_DIR/distribution-desktop_0.1.0_all.deb"

command -v dpkg-deb >/dev/null 2>&1 || {
    printf 'ERROR: dpkg-deb is required.\n' >&2
    exit 1
}

[[ -f "$PACKAGE_ROOT/DEBIAN/control" ]] || {
    printf 'ERROR: Debian control metadata is missing.\n' >&2
    exit 1
}

[[ -f "$PACKAGE_ROOT/usr/bin/distribution-welcome" ]] || {
    printf 'ERROR: Welcome application source is missing.\n' >&2
    exit 1
}

find "$PACKAGE_ROOT" -type d -name __pycache__ -prune -exec rm -rf -- {} +\nchmod 0755 "$PACKAGE_ROOT/usr/bin/distribution-welcome"
mkdir -p "$OUTPUT_DIR"

dpkg-deb --root-owner-group --build "$PACKAGE_ROOT" "$OUTPUT_PACKAGE"
dpkg-deb --info "$OUTPUT_PACKAGE"

printf '\nPackage built: %s\n' "$OUTPUT_PACKAGE"
