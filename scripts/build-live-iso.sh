#!/usr/bin/env bash
set -Eeuo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/build"
WORK_DIR="$BUILD_DIR/live-iso-work"
ROOTFS="$WORK_DIR/rootfs"
SQUASHFS="$WORK_DIR/filesystem.squashfs"
FILESYSTEM_SIZE="$WORK_DIR/filesystem.size"
MD5SUM_FILE="$WORK_DIR/md5sum.txt"
PACKAGE="$BUILD_DIR/packages/distribution-desktop_0.1.0_all.deb"
IMAGE_DIR="$BUILD_DIR/images"
OUTPUT_ISO="$IMAGE_DIR/distribution-prototype-0.1-amd64.iso"

SOURCE_ISO_URL="https://cdbuilds.trisquel.org/ecne/trisquel-mini_12.0_amd64.iso"
SOURCE_SHA256_URL="$SOURCE_ISO_URL.sha256"
SOURCE_ISO="$WORK_DIR/trisquel-mini_12.0_amd64.iso"
SOURCE_SHA256="$WORK_DIR/trisquel-mini_12.0_amd64.iso.sha256"
TRISQUEL_MIRROR="https://archive.trisquel.org/trisquel/"
TRISQUEL_KEYRING="/usr/share/keyrings/trisquel-archive-keyring.gpg"

die() {
    printf 'ERROR: %s\n' "$*" >&2
    exit 1
}

[[ "$EUID" -eq 0 ]] || die "Run with sudo inside a disposable build VM or CI runner."
for command_name in curl sha256sum xorriso unsquashfs mksquashfs mount mountpoint umount chroot dpkg-deb; do
    command -v "$command_name" >/dev/null 2>&1 || die "Required command not found: $command_name"
done

[[ ! -L "$BUILD_DIR" ]] || die "The repository build directory must not be a symbolic link."
[[ -f "$PACKAGE" ]] || die "Build the desktop package first: make package"
[[ -d "$ROOT_DIR/packaging/distribution-desktop" ]] || die "Desktop package sources are missing."

mkdir -p "$IMAGE_DIR"
rm -rf -- "$WORK_DIR"
mkdir -p "$WORK_DIR"

cleanup_mounts() {
    if mountpoint -q "$ROOTFS/dev" 2>/dev/null; then umount -R "$ROOTFS/dev"; fi
    if mountpoint -q "$ROOTFS/proc" 2>/dev/null; then umount "$ROOTFS/proc"; fi
    if mountpoint -q "$ROOTFS/sys" 2>/dev/null; then umount -R "$ROOTFS/sys"; fi
}
trap cleanup_mounts EXIT

printf 'Downloading the official Trisquel Mini Ecne image...\n'
curl --fail --location --retry 5 --retry-delay 3 --output "$SOURCE_ISO" "$SOURCE_ISO_URL"
curl --fail --location --retry 5 --retry-delay 3 --output "$SOURCE_SHA256" "$SOURCE_SHA256_URL"

EXPECTED_SHA256="$(awk 'NR == 1 { print $1 }' "$SOURCE_SHA256")"
[[ "$EXPECTED_SHA256" =~ ^[[:xdigit:]]{64}$ ]] || die "The official ISO checksum file has an unexpected format."
ACTUAL_SHA256="$(sha256sum "$SOURCE_ISO" | awk '{ print $1 }')"
[[ "$ACTUAL_SHA256" == "$EXPECTED_SHA256" ]] || die "Trisquel Mini ISO SHA256 verification failed."
printf '[OK] Official ISO SHA256: %s\n' "$ACTUAL_SHA256"

printf 'Extracting the live filesystem components...\n'
xorriso -osirrox on -indev "$SOURCE_ISO" \
    -extract /casper/filesystem.squashfs "$SQUASHFS" \
    -extract /casper/filesystem.size "$FILESYSTEM_SIZE" \
    -extract /md5sum.txt "$MD5SUM_FILE"
[[ -s "$SQUASHFS" ]] || die "The Trisquel Mini ISO does not contain /casper/filesystem.squashfs."
[[ -s "$MD5SUM_FILE" ]] || die "The Trisquel Mini ISO does not contain /md5sum.txt."

printf 'Unpacking the live SquashFS filesystem...\n'
unsquashfs -no-progress -d "$ROOTFS" "$SQUASHFS"

[[ -r "$TRISQUEL_KEYRING" || -r "$ROOTFS$TRISQUEL_KEYRING" ]] || die "Trisquel archive keyring is missing from the ISO and build host."
if [[ -r "$TRISQUEL_KEYRING" ]]; then
    install -D -m 0644 "$TRISQUEL_KEYRING" "$ROOTFS$TRISQUEL_KEYRING"
fi

printf 'Configuring the official Trisquel Ecne archive...\n'
rm -f "$ROOTFS/etc/apt/sources.list"
rm -rf "$ROOTFS/etc/apt/sources.list.d"
install -d -m 0755 "$ROOTFS/etc/apt/sources.list.d"
cat > "$ROOTFS/etc/apt/sources.list.d/trisquel.sources" <<SOURCES
Types: deb
URIs: $TRISQUEL_MIRROR
Suites: ecne ecne-updates ecne-security
Components: main
Signed-By: $TRISQUEL_KEYRING
SOURCES

# Temporarily supply the build runner's resolver configuration inside chroot.
RESOLV_PATH="$ROOTFS/etc/resolv.conf"
RESOLV_BACKUP="$WORK_DIR/resolv.conf.backup"
RESOLV_KIND="absent"
if [[ -L "$RESOLV_PATH" ]]; then
    RESOLV_KIND="symlink"
    readlink "$RESOLV_PATH" > "$RESOLV_BACKUP"
elif [[ -f "$RESOLV_PATH" ]]; then
    RESOLV_KIND="file"
    cp -a "$RESOLV_PATH" "$RESOLV_BACKUP"
fi
rm -f "$RESOLV_PATH"
install -D -m 0644 /etc/resolv.conf "$RESOLV_PATH"

mount -t proc proc "$ROOTFS/proc"
mount --rbind /sys "$ROOTFS/sys"
mount --make-rslave "$ROOTFS/sys"
mount --rbind /dev "$ROOTFS/dev"
mount --make-rslave "$ROOTFS/dev"

printf 'Installing the desktop integration and its GUI dependency...\n'
chroot "$ROOTFS" /usr/bin/env DEBIAN_FRONTEND=noninteractive apt-get update
chroot "$ROOTFS" /usr/bin/env DEBIAN_FRONTEND=noninteractive \
    apt-get install --yes --no-install-recommends python3 python3-gi gir1.2-gtk-3.0 pcmanfm lxterminal xdg-utils
# Copy the project package into the guest and install it after its GUI dependencies.
install -D -m 0644 "$PACKAGE" "$ROOTFS/tmp/distribution-desktop_0.1.0_all.deb"
chroot "$ROOTFS" dpkg -i /tmp/distribution-desktop_0.1.0_all.deb
rm -f "$ROOTFS/tmp/distribution-desktop_0.1.0_all.deb"

chroot "$ROOTFS" apt-get clean
find "$ROOTFS/var/lib/apt/lists" -mindepth 1 -delete

case "$RESOLV_KIND" in
    symlink)
        rm -f "$RESOLV_PATH"
        ln -s "$(cat "$RESOLV_BACKUP")" "$RESOLV_PATH"
        ;;
    file)
        cp -a "$RESOLV_BACKUP" "$RESOLV_PATH"
        ;;
    absent)
        rm -f "$RESOLV_PATH"
        ;;
esac

cleanup_mounts
trap - EXIT

printf 'Rebuilding the compressed live filesystem...\n'
SQUASH_INFO="$(unsquashfs -s "$SQUASHFS")"
BLOCK_SIZE="$(awk '/Block size/ { print $3; exit }' <<< "$SQUASH_INFO")"
[[ "$BLOCK_SIZE" =~ ^[0-9]+$ ]] || BLOCK_SIZE=131072
rm -f "$SQUASHFS"
mksquashfs "$ROOTFS" "$SQUASHFS" -noappend -comp xz -b "$BLOCK_SIZE" -processors "$(nproc)"

du -sx --block-size=1 "$ROOTFS" | awk '{ print $1 }' > "$FILESYSTEM_SIZE"
NEW_SQUASHFS_MD5="$(md5sum "$SQUASHFS" | awk '{ print $1 }')"
awk -v checksum="$NEW_SQUASHFS_MD5" '
    {
        path = $0
        sub(/^[[:xdigit:]]+[[:space:]]+/, "", path)
        sub(/^\*/, "", path)
        if (path != "./casper/filesystem.squashfs" && path != "casper/filesystem.squashfs") {
            print $0
        }
    }
    END {
        print checksum "  ./casper/filesystem.squashfs"
    }
' "$MD5SUM_FILE" > "$WORK_DIR/md5sum.updated"
mv "$WORK_DIR/md5sum.updated" "$MD5SUM_FILE"

printf 'Rebuilding bootable ISO...\n'
rm -f "$OUTPUT_ISO"
xorriso -indev "$SOURCE_ISO" -outdev "$OUTPUT_ISO" \
    -map "$SQUASHFS" /casper/filesystem.squashfs \
    -map "$FILESYSTEM_SIZE" /casper/filesystem.size \
    -map "$MD5SUM_FILE" /md5sum.txt \
    -boot_image any replay \
    -compliance no_emul_toc -padding included \
    -commit

[[ -s "$OUTPUT_ISO" ]] || die "ISO creation failed."
xorriso -indev "$OUTPUT_ISO" -report_el_torito plain

printf '\nPrototype ISO created: %s\n' "$OUTPUT_ISO"
printf 'Base: Trisquel Mini 12.0 Ecne (LXDE), with the project desktop package installed.\n'
printf 'This is an early development image, not a production release.\n'
