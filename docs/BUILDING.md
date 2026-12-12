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

It refuses an existing target directory and refuses an unapproved suite or mirror. The package manifest and build paths are validated before the build begins.

## Validation and prerequisites

The configuration validator is safe to run on any Linux system and does not need root or network access:

```sh
make validate
make test
```

`make test` runs negative tests for unreviewed suites, third-party mirrors, unsafe output paths, duplicate packages and invalid package names. Both commands are safe to run without root or network access.

The validator checks the pinned Ecne configuration, restricts output to `build/rootfs/`, and rejects malformed or duplicate package names.

On a disposable Trisquel Ecne build machine or VM, provide:

- Bash
- debootstrap with an explicit `ecne` suite script
- chroot
- mount, mountpoint and umount
- install and grep
- The official Trisquel archive keyring at `/usr/share/keyrings/trisquel-archive-keyring.gpg`
- An x86_64 host for this initial amd64-only implementation
- Network access to the official Trisquel archive

The local prerequisite checker is read-only:

```sh
make check
```

It verifies that the installed debootstrap actually has an Ecne suite definition. It will stop rather than silently substitute Ubuntu's `noble` codename or another suite.

## Build

The root filesystem builder requires root because debootstrap and chroot need system-level privileges. Run it only inside a disposable build VM or container, never against the host installation:

```sh
sudo make build-rootfs
```

Output is written to `build/rootfs/`.

The builder replaces any debootstrap-generated APT source definitions with one reviewed deb822 file for the official Trisquel archive. It does not enable Ubuntu repositories, PPAs, vendor repositories or third-party binary sources. APT's normal archive signature verification remains enabled.

To remove generated output, inspect the path first and then run:

```sh
make clean
```

## Package source policy

The configured suites are:

- `ecne`
- `ecne-updates`
- `ecne-security`

The optional `ecne-backports` suite remains disabled unless a specific reviewed requirement justifies enabling it.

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
