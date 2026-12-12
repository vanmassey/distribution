#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "$ROOT_DIR/config/ecne.conf"

die() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

bash "$ROOT_DIR/scripts/validate-config.sh"

[[ "$EUID" -eq 0 ]] || die "Run this builder as root inside a disposable build VM or container."
[[ "$(uname -m)" == "x86_64" ]] || die "The initial builder supports x86_64 hosts only."

for command_name in debootstrap chroot mount mountpoint umount install grep awk sort; do
    command -v "$command_name" >/dev/null 2>&1 || die "Required command not found: $command_name"
done

[[ -r "/usr/share/debootstrap/scripts/$TRISQUEL_SUITE" ]] || die "Installed debootstrap has no $TRISQUEL_SUITE suite script; refusing to guess a Debian/Ubuntu suite mapping."
[[ -r "$TRISQUEL_KEYRING" ]] || die "Trisquel archive keyring not found: $TRISQUEL_KEYRING"

case "$TRISQUEL_SUITE" in
    ecne) ;;
    *) die "Refusing unreviewed suite: $TRISQUEL_SUITE" ;;
esac

case "$TRISQUEL_MIRROR" in
    https://archive.trisquel.org/trisquel/) ;;
    *) die "Refusing unapproved package mirror: $TRISQUEL_MIRROR" ;;
esac

# shellcheck disable=SC2153 # ROOTFS_DIR is loaded from config/ecne.conf.
TARGET="$ROOT_DIR/$ROOTFS_DIR"
BUILD_PATH="$ROOT_DIR/$BUILD_DIR"

[[ ! -L "$BUILD_PATH" ]] || die "Build directory must not be a symbolic link: $BUILD_PATH"
mkdir -p "$BUILD_PATH"

if [[ -e "$TARGET" || -L "$TARGET" ]]; then
    die "Target already exists: $TARGET. Move it aside or use 'make clean' after reviewing its contents."
fi

METADATA_DIR="$BUILD_PATH/metadata"
if [[ -e "$METADATA_DIR" || -L "$METADATA_DIR" ]]; then
    die "Build metadata already exists: $METADATA_DIR. Review it before removing it."
fi

PACKAGE_LIST="$ROOT_DIR/packages/base.txt"
[[ -r "$PACKAGE_LIST" ]] || die "Missing package list: $PACKAGE_LIST"

mapfile -t PACKAGES < <(grep -Ev '^[[:space:]]*(#|$)' "$PACKAGE_LIST")
(("${#PACKAGES[@]}" > 0)) || die "Base package list is empty."

printf 'Building minimal %s root filesystem for %s\n' "$TRISQUEL_SUITE" "$TARGET_ARCH"
printf 'Official archive: %s\n' "$TRISQUEL_MIRROR"
printf 'Package selection: %s\n' "${PACKAGES[*]}"
printf '\nThis modifies only the build directory: %s\n' "$TARGET"

cleanup_mounts() {
    if mountpoint -q "$TARGET/dev" 2>/dev/null; then umount -R "$TARGET/dev"; fi
    if mountpoint -q "$TARGET/proc" 2>/dev/null; then umount "$TARGET/proc"; fi
    if mountpoint -q "$TARGET/sys" 2>/dev/null; then umount -R "$TARGET/sys"; fi
}
trap cleanup_mounts EXIT

debootstrap \
    --arch="$TARGET_ARCH" \
    --variant=minbase \
    --keyring="$TRISQUEL_KEYRING" \
    "$TRISQUEL_SUITE" "$TARGET" "$TRISQUEL_MIRROR"

# Use one explicit, reviewed source definition; discard any generated defaults.
rm -f "$TARGET/etc/apt/sources.list"
rm -rf "$TARGET/etc/apt/sources.list.d"
install -d -m 0755 "$TARGET/etc/apt/sources.list.d"

if [[ -f /usr/share/keyrings/trisquel-archive-keyring.gpg ]]; then
    install -D -m 0644 /usr/share/keyrings/trisquel-archive-keyring.gpg \
        "$TARGET/usr/share/keyrings/trisquel-archive-keyring.gpg"
else
    die "Host keyring disappeared during build."
fi

cat > "$TARGET/etc/apt/sources.list.d/trisquel.sources" <<SOURCES
Types: deb
URIs: $TRISQUEL_MIRROR
Suites: ecne ecne-updates ecne-security
Components: main
Signed-By: /usr/share/keyrings/trisquel-archive-keyring.gpg
SOURCES

printf 'distribution\n' > "$TARGET/etc/hostname"
printf '127.0.0.1 localhost\n127.0.1.1 distribution\n' > "$TARGET/etc/hosts"

mount -t proc proc "$TARGET/proc"
mount --rbind /sys "$TARGET/sys"
mount --make-rslave "$TARGET/sys"
mount --rbind /dev "$TARGET/dev"
mount --make-rslave "$TARGET/dev"

chroot "$TARGET" /usr/bin/env DEBIAN_FRONTEND=noninteractive \
    apt-get update

chroot "$TARGET" /usr/bin/env DEBIAN_FRONTEND=noninteractive \
    apt-get install -y --no-install-recommends "${PACKAGES[@]}"

chroot "$TARGET" /usr/bin/env DEBIAN_FRONTEND=noninteractive \
    apt-get clean

rm -rf "$TARGET/var/lib/apt/lists/"*

cleanup_mounts
trap - EXIT

mkdir -m 0755 "$METADATA_DIR"
chroot "$TARGET" /usr/bin/dpkg-query -W \
    # shellcheck disable=SC2016 # dpkg-query receives a literal format template.
    -f='${db:Status-Status}\t${binary:Package}\t${Version}\n' |
    awk -F '\t' '$1 == "installed" { print $2 "\t" $3 }' |
    LC_ALL=C sort > "$METADATA_DIR/packages.tsv"

cp "$TARGET/etc/apt/sources.list.d/trisquel.sources" "$METADATA_DIR/trisquel.sources"
cp "$PACKAGE_LIST" "$METADATA_DIR/base-package-selection.txt"

{
    printf 'format=1\n'
    printf 'suite=%s\n' "$TRISQUEL_SUITE"
    printf 'architecture=%s\n' "$TARGET_ARCH"
    printf 'archive=%s\n' "$TRISQUEL_MIRROR"
} > "$METADATA_DIR/build-info.txt"

printf '\nRoot filesystem created successfully: %s\n' "$TARGET"
printf 'Installed package list: %s\n' "$METADATA_DIR/packages.tsv"
printf 'This is a minimal root filesystem, not yet a bootable ISO or installer.\n'
