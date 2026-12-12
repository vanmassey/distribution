#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "$ROOT_DIR/config/ecne.conf"

die() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

# These values deliberately stay pinned while the Ecne bootstrap is under review.
[[ "$TRISQUEL_SUITE" == "ecne" ]] || die "Only the reviewed Ecne suite is permitted."
[[ "$TRISQUEL_MIRROR" == "https://archive.trisquel.org/trisquel/" ]] || die "Only the official Trisquel archive is permitted."
[[ "$TRISQUEL_KEYRING" == "/usr/share/keyrings/trisquel-archive-keyring.gpg" ]] || die "Unexpected archive keyring path."
[[ "$TARGET_ARCH" == "amd64" ]] || die "Only the reviewed amd64 target is permitted."
[[ "$BUILD_DIR" == "build" ]] || die "Build output must remain inside build/."
# shellcheck disable=SC2153 # ROOTFS_DIR is loaded from config/ecne.conf.
[[ "$ROOTFS_DIR" == "build/rootfs" ]] || die "The root filesystem target must remain inside build/rootfs."

PACKAGE_LIST="$ROOT_DIR/packages/base.txt"
[[ -r "$PACKAGE_LIST" ]] || die "Missing package list: $PACKAGE_LIST"

declare -A seen_packages=()
package_count=0

while IFS= read -r package || [[ -n "$package" ]]; do
    [[ "$package" =~ ^[[:space:]]*(#.*)?$ ]] && continue

    raw_package="$package"
    package="${package#"${package%%[![:space:]]*}"}"
    package="${package%"${package##*[![:space:]]}"}"
    [[ "$package" == "$raw_package" ]] || die "Whitespace around package names is not allowed: $raw_package"

    [[ "$package" =~ ^[a-z0-9][a-z0-9+.-]*$ ]] || die "Invalid Debian package name in base.txt: $package"

    if [[ "${seen_packages[$package]+present}" ]]; then
        die "Duplicate package in base.txt: $package"
    fi

    seen_packages["$package"]=1
    package_count=$((package_count + 1))
done < "$PACKAGE_LIST"

(( package_count > 0 )) || die "Base package list is empty."

printf '[OK] Ecne suite, official archive, amd64 target and build paths\n'
printf '[OK] %d unique base package names\n' "$package_count"
