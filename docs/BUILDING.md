# Building the prototype

## Current scope

The first implementation creates a minimal Trisquel 12.0 Ecne root filesystem using the official Trisquel archive. It is a foundation for the distribution, **not yet a bootable image**. Kernel, bootloader, live-session integration, installer, desktop and image reproducibility are separate milestones.

The builder deliberately uses:

- Trisquel Ecne only.
- The official HTTPS Trisquel archive.
- The Trisquel archive keyring for signature verification.
- The `main` component only.
- A small, reviewed package list.
- A target directory inside this repository's `build/` directory.

It refuses an existing target directory and refuses an unapproved suite or mirror.

## Prerequisites

On a disposable Trisquel Ecne build machine or VM, provide:

- Bash
- debootstrap
- chroot
- The official Trisquel archive keyring at `/usr/share/keyrings/trisquel-archive-keyring.gpg`
- An x86_64 host for this initial amd64-only implementation
- Network access to the official Trisquel archive

The prerequisite checker is read-only:

```sh
make check
```

## Build

The root filesystem builder requires root because debootstrap and chroot need system-level privileges. Run it only inside a disposable build VM or container, never against the host installation:

```sh
sudo make build-rootfs
```

Output is written to `build/rootfs/`.

To remove generated output, inspect the path first and then run:

```sh
make clean
```

## Package source policy

The initial builder writes a deb822 APT source definition for:

- `ecne`
- `ecne-updates`
- `ecne-security`

It does not configure Ubuntu repositories, PPAs, vendor repositories or third-party binary sources. APT's normal archive signature verification remains enabled.

## Known limitations

- No ISO, bootloader, kernel selection, live system, graphical desktop or installer yet.
- No cross-architecture bootstrap.
- No independent reproducibility claim.
- No automated integration test against a completed root filesystem yet.
- The package set is intentionally minimal and must be expanded only with an explicit design decision.

## Upstream references

- [Trisquel Ecne release information](https://trisquel.info/en/wiki/ecne)
- [Trisquel APT repository configuration](https://trisquel.info/en/wiki/packages-repository)
- [Trisquel makeiso project](https://gitlab.trisquel.org/trisquel/makeiso)
- [Trisquel builder project](https://gitlab.trisquel.org/trisquel/trisquel-builder)
