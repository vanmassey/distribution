#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
ISO_PATH="${1:-$ROOT_DIR/build/images/distribution-prototype-0.1-amd64.iso}"
OUTPUT_DIR="$ROOT_DIR/build/qemu-smoke"
MONITOR_SOCKET="$OUTPUT_DIR/monitor.sock"
SCREENSHOT="$OUTPUT_DIR/qemu-screen.ppm"
QEMU_LOG="$OUTPUT_DIR/qemu.log"
BOOT_WAIT_SECONDS="${BOOT_WAIT_SECONDS:-150}"

die() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

[[ -s "$ISO_PATH" ]] || die "Prototype ISO not found: $ISO_PATH"
command -v qemu-system-x86_64 >/dev/null 2>&1 || die "qemu-system-x86_64 is required."
command -v socat >/dev/null 2>&1 || die "socat is required to control QEMU's monitor."

mkdir -p "$OUTPUT_DIR"
rm -f "$MONITOR_SOCKET" "$SCREENSHOT" "$QEMU_LOG"

qemu-system-x86_64 \
    -accel tcg \
    -m 3072 \
    -smp 2 \
    -cdrom "$ISO_PATH" \
    -boot order=d \
    -vnc 127.0.0.1:19 \
    -monitor "unix:$MONITOR_SOCKET,server,nowait" \
    -no-reboot \
    -no-shutdown \
    >"$QEMU_LOG" 2>&1 &
QEMU_PID=$!

cleanup() {
    if kill -0 "$QEMU_PID" 2>/dev/null; then
        kill "$QEMU_PID" 2>/dev/null || true
        wait "$QEMU_PID" 2>/dev/null || true
    fi
}
trap cleanup EXIT

for _ in {1..30}; do
    [[ -S "$MONITOR_SOCKET" ]] && break
    kill -0 "$QEMU_PID" 2>/dev/null || {
        cat "$QEMU_LOG" >&2
        die "QEMU exited before its monitor became ready."
    }
    sleep 1
done
[[ -S "$MONITOR_SOCKET" ]] || die "QEMU monitor did not become ready."

printf 'QEMU started. Allowing %s seconds for the live desktop to boot...\n' "$BOOT_WAIT_SECONDS"
for ((second = 0; second < BOOT_WAIT_SECONDS; second++)); do
    kill -0 "$QEMU_PID" 2>/dev/null || {
        cat "$QEMU_LOG" >&2
        die "QEMU exited during the boot test."
    }
    sleep 1
done

printf 'Capturing the QEMU display...\n'
printf 'screendump %s\n' "$SCREENSHOT" | socat -t 10 - "UNIX-CONNECT:$MONITOR_SOCKET"
[[ -s "$SCREENSHOT" ]] || die "QEMU did not produce a display screenshot."
[[ "$(stat -c '%s' "$SCREENSHOT")" -gt 1000 ]] || die "QEMU screenshot is unexpectedly small."

printf '[OK] QEMU remained running for %s seconds.\n' "$BOOT_WAIT_SECONDS"
printf '[OK] Screenshot saved to %s\n' "$SCREENSHOT"
printf 'Inspect the screenshot to confirm the live desktop and first-run window.\n'
