#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "$ROOT_DIR/config/ecne.conf"

failures=0

check_command() {
    local command_name="$1"
    if command -v "$command_name" >/dev/null 2>&1; then
        printf '[OK]      %s\n' "$command_name"
    else
        printf '[MISSING] %s\n' "$command_name"
        failures=$((failures + 1))
    fi
}

printf 'Prototype build prerequisite check\n'
printf 'Target suite: %s\n' "$TRISQUEL_SUITE"
printf 'Target architecture: %s\n\n' "$TARGET_ARCH"

for command_name in bash debootstrap chroot mount mountpoint umount install grep awk sort; do
    check_command "$command_name"
done

SUITE_SCRIPT="/usr/share/debootstrap/scripts/$TRISQUEL_SUITE"
if [[ -r "$SUITE_SCRIPT" ]]; then
    printf '[OK]      debootstrap suite definition: %s\n' "$SUITE_SCRIPT"
else
    printf '[MISSING] debootstrap suite definition: %s\n' "$SUITE_SCRIPT"
    failures=$((failures + 1))
fi

if [[ -r "$TRISQUEL_KEYRING" ]]; then
    printf '[OK]      Trisquel archive keyring: %s\n' "$TRISQUEL_KEYRING"
else
    printf '[MISSING] Trisquel archive keyring: %s\n' "$TRISQUEL_KEYRING"
    failures=$((failures + 1))
fi

if [[ "$(uname -m)" == "x86_64" ]]; then
    printf '[OK]      Host CPU architecture is x86_64\n'
else
    printf '[UNSUPPORTED] Host CPU is %s; this first builder targets amd64 on x86_64 only\n' "$(uname -m)"
    failures=$((failures + 1))
fi

if (( failures > 0 )); then
    printf '\n%d prerequisite(s) missing or unsupported. No system changes were made.\n' "$failures" >&2
    exit 1
fi

printf '\nAll required tools, the Ecne suite definition and the archive keyring are present.\n'
printf 'This check did not install packages or modify the host.\n'
