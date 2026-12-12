# Building the prototype

## What is being built

The first QEMU demo is a downstream live image based on the official **Trisquel Mini 12.0 Ecne** ISO. Trisquel supplies the GNU/Linux-libre kernel, LXDE live desktop, installer/live boot infrastructure and base applications. This repository adds a project-owned Debian package containing:

- A first-run desktop welcome application.
- An autostart entry for the live desktop session.
- A desktop menu entry so the welcome screen can be opened again.
- Prototype release notes explaining what is project-owned and what remains Trisquel.

The product name and final desktop choice are intentionally not frozen. LXDE is used for the first demo because it is already the lightweight desktop in the official Trisquel Mini image. Xfce and MATE remain candidates for later controlled comparison.

This first image is a working downstream prototype, not a new kernel or a production-ready distribution. It does not relicense or replace the Trisquel base.

## Build the project package

On a Debian-derived build machine:

```sh
make validate
make test
make package
```

The package is written to `build/packages/distribution-desktop_0.1.0_all.deb`.

## Build a bootable ISO

The ISO remaster currently runs inside a disposable Trisquel build VM or a Linux CI runner. It requires root for extracting and mounting the live filesystem, plus:

- `curl`
- `xorriso`
- `squashfs-tools`
- `chroot`, `mount`, `umount`
- A Trisquel archive keyring

Run:

```sh
make build-iso
```

The script downloads the official Trisquel Mini Ecne ISO and its published SHA256 file, checks the ISO checksum, extracts the live SquashFS filesystem, configures only the official Trisquel Ecne package suites, installs the project package and rebuilds the bootable ISO.

The image is written to:

```
build/images/distribution-prototype-0.1-amd64.iso
```

## Boot test

With QEMU and `socat` installed, run:

```sh
make qemu-test
```

The smoke test boots the ISO with software emulation, leaves the VM running for 150 seconds, and captures its virtual display at `build/qemu-smoke/qemu-screen.ppm`. Inspect that image to verify that the desktop and welcome window appeared; the smoke test alone only proves QEMU stayed running and produced a display capture.

The GitHub Actions ISO workflow performs the same QEMU run and uploads the ISO, screenshot and QEMU log as a seven-day artifact.

Do not run the image builder against a production host installation. Use a disposable VM or CI environment; it does not need access to the host's physical disks.

## QEMU test

Open the generated ISO in Virtual Machine Manager and create a disposable x86-64 VM with:

- 2 virtual CPUs.
- 4 GiB RAM.
- A 20–30 GiB dynamically allocated virtual disk only if testing installation.
- UEFI firmware if available.
- Default user-mode networking.

For a live-session test, boot from the ISO without attaching any physical disk. The welcome application should appear automatically when the LXDE desktop session starts. The desktop menu also contains **Welcome**.

The equivalent command-line launch, on a machine with QEMU installed, is:

```sh
qemu-system-x86_64 -enable-kvm -m 4096 -smp 2 \
  -cdrom build/images/distribution-prototype-0.1-amd64.iso \
  -boot order=d
```

Remove `-enable-kvm` if hardware virtualisation is unavailable; QEMU will use software emulation.

## Automated build

GitHub Actions runs the ISO pipeline when the build scripts or desktop package change, and also supports manual runs. The resulting ISO is uploaded as a workflow artifact for seven days. It is not committed to Git.

## Current limitations

- The first prototype reuses Trisquel Mini's LXDE live system and boot infrastructure.
- The installer and base system are upstream Trisquel components.
- The project-owned code currently consists of the desktop integration package and the build pipeline.
- This image has not yet been boot-tested on physical hardware.
- The first CI ISO build must confirm that the upstream media layout and remaster procedure work as expected.
- No custom kernel, installer, package archive or update service is claimed.

## Package-source policy

The remaster script clears inherited APT source definitions and configures only:

- `ecne`
- `ecne-updates`
- `ecne-security`

All use the official Trisquel archive and the Trisquel archive keyring. Ubuntu repositories, PPAs, vendor repositories and arbitrary third-party binary sources are not added.
