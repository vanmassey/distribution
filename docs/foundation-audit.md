# Foundation audit

**Status:** Architecture and package-source research complete; Ecne bootstrap integration still under investigation  
**Date:** 12 December 2026  
**Scope:** Trisquel 12.0 Ecne as the initial prototype base

## 1. Findings

### 1.1 The base is a reasonable choice

Trisquel 12.0 Ecne is the current stable Trisquel release. It was released on 11 April 2026, is based on Ubuntu 24.04 LTS, and is supported until 31 May 2029. Trisquel 13.0 is listed as in development with no release date yet.

The official Trisquel release announcement confirms that Ecne uses APT 3.0 and the deb822 repository format. Its desktop editions include:

- Trisquel: MATE 1.26.2.
- Trisquel Mini: LXDE 0.99.2.
- Triskel: KDE Plasma 5.27.

The official download page lists an amd64 Trisquel image at about 3.4 GB, Trisquel Mini at about 1.9 GB, and a text-based network installer at about 79 MB.

**Conclusion:** stay with Ecne for the prototype. Do not switch the base to Ubuntu directly.

### 1.2 Repository configuration

Trisquel 12 stores its APT configuration in:

`/etc/apt/sources.list.d/trisquel.sources`

The documented official suites are:

- `ecne`
- `ecne-updates`
- `ecne-security`

The optional `ecne-backports` suite is disabled by default. The configured URI is `https://archive.trisquel.org/trisquel/`, with the Trisquel archive keyring used for signing.

**Project rule:** the prototype must not add Ubuntu repositories, PPAs, vendor repositories or arbitrary third-party binary sources. Its build must configure only the three official Ecne suites above, with signature verification enabled. Backports remain disabled unless a specific reviewed requirement justifies enabling them.

### 1.3 Upstream build and packaging repositories

The Trisquel project maintains several relevant repositories:

- `makeiso`: scripts to build the Trisquel ISO editions.
- `package-helpers`: scripts that modify and build upstream source packages before they enter Trisquel.
- `trisquel-packages`: packages maintained directly by Trisquel.
- `trisquel-builder`: a newer build/watchdog system that is currently described by the project as work in progress.

The `makeiso` repository contains changes specifically preparing its scripts for the Trisquel 12 release. Its latest visible project commit is dated 20 October 2025. However, its public README still documents an older command interface and dependency list, including an estimate of roughly 6 GB RAM for its ramdisk build. The README must not be treated as current Ecne build instructions. Its actual Ecne scripts, configuration and dependencies need a non-executing source review before reuse.

The Trisquel `package-helpers` documentation explains an important bootstrap dependency: for each new release, Trisquel builds a small set of foundational packages before it has its own base builder. These include `make-apt`, `make-base-files`, `make-bash`, `make-debootstrap`, `make-dpkg` and `make-cdebconf`, along with the Trisquel keyring and metapackage. This is why a generic Debian/Ubuntu `debootstrap` binary must not be assumed to understand the Ecne suite.

The current project code therefore checks for an explicit `/usr/share/debootstrap/scripts/ecne` suite definition and refuses to substitute Ubuntu's `noble` suite or another codename. That is a safety guard, not proof that the bootstrap is ready.

The `trisquel-builder` project is newer but explicitly marked work in progress. It should be examined alongside `makeiso`; it must not be adopted as a stable build dependency until its interface, release support, provenance and downstream suitability have been reviewed.

The `trisquel-packages` repository has a `12.0` branch, and its keyring package continues to receive maintenance. Customising Trisquel packaging repositories is unnecessary for an early downstream desktop prototype.

**Conclusion:** use Trisquel's existing Ecne bootstrap and ISO tooling where practical, but first identify and pin the exact release-compatible source and dependencies. Do not ship a guessed suite mapping or copy a build command from the stale README.

### 1.4 Desktop choice must be tested

The official Ecne desktop editions provide useful reference points:

- MATE: the standard Trisquel desktop.
- LXDE: Trisquel Mini's lightweight desktop.
- Xfce: available in the Ecne archive; the Trisquel Xfce guide identifies the `xfce4` and `xfce4-goodies` metapackages.

Xfce remains the leading candidate, not a final decision. Compare MATE, LXDE and Xfce using the same virtual hardware profile. Memory use alone is not enough: usability, accessibility, display scaling, panel behaviour, file management and application compatibility also matter.

## 2. Audit decision log

| Area | Finding | Decision |
|---|---|---|
| Upstream release | Ecne is stable and supported through May 2029 | Use for prototype |
| Package archive | Trisquel provides its own free-software archive | Keep official Trisquel sources |
| APT configuration | Ecne uses deb822 `.sources` configuration | Use one explicit signed Trisquel source definition |
| Base bootstrap | Trisquel prepares release-specific foundational packages including `make-debootstrap` | Do not rely on an unverified generic debootstrap binary |
| ISO builder | `makeiso` contains Trisquel 12 preparation changes, but its README is older | Review current scripts before reuse |
| New builder | `trisquel-builder` is active but marked work in progress | Research only; do not depend on it yet |
| Desktop | Official reference options include MATE and LXDE; Xfce is available | Benchmark before choosing |
| Local build VM | QEMU/KVM will isolate image-building work from the host | Use a disposable guest; never attach the host's physical disk |

## 3. Build isolation and safety

The user’s existing Trisquel installation is not a build target. All bootstrap and image operations must run inside a disposable QEMU/KVM guest or another isolated build environment.

The project does not need a detailed inventory of the user's personal hardware published in GitHub. Start with a conservative VM profile and resize it only when actual build behaviour demonstrates a need:

- Architecture: x86-64.
- Firmware: UEFI.
- vCPUs: 2.
- RAM: 4 GiB initially; reduce to 2 GiB for a small guest if host resources require it.
- Virtual disk: 30 GiB, dynamically allocated.
- Network: QEMU's user-mode NAT.
- Guest disk: disposable, backed up or snapshotted before risky tests.

Never pass through the host's physical system disk. Do not partition or reformat the host. Do not add third-party package repositories to the host.

## 4. Current implementation state

The repository currently contains:

- Pinned Ecne configuration and a minimal base package manifest.
- A configuration validator that rejects unreviewed suite, archive, architecture, output path and package-manifest changes.
- Negative policy tests for unsafe suites, mirrors, paths and package names.
- A read-only prerequisite checker.
- A guarded debootstrap/chroot rootfs script that refuses to run without an explicit Ecne suite definition and the Trisquel archive keyring.
- GitHub Actions checks for Bash syntax, policy tests, ShellCheck and whitespace.

The static CI checks pass. The rootfs bootstrap is not yet proven against an Ecne environment. No rootfs, ISO, live desktop or installer has been built.

## 5. Next engineering steps

1. Review the Ecne branch of Trisquel's `package-helpers` to identify how its `make-debootstrap` package is built and where the Ecne suite definition comes from.
2. Review the current Ecne-related changes in Trisquel's `makeiso` and the newer `trisquel-builder` project without executing upstream scripts.
3. Choose and pin the safest supported bootstrap method; update this repository's rootfs script to match it.
4. Run a real bootstrap inside a disposable Trisquel guest and capture the installed-package manifest and build metadata.
5. Build the first desktop candidates and compare Xfce, MATE and LXDE.
6. Produce a bootable test ISO only after the upstream live-image and installer components are understood.

## 6. Sources

- [Trisquel 12.0 Ecne release announcement](https://trisquel.info/en/trisquel-120-ecne-release-announcement)
- [Trisquel Ecne release information and support period](https://trisquel.info/en/wiki/ecne)
- [Current Trisquel download page and image choices](https://trisquel.info/en/download)
- [Trisquel 12 APT repository configuration](https://trisquel.info/en/wiki/packages-repository)
- [Trisquel makeiso project](https://gitlab.trisquel.org/trisquel/makeiso)
- [Trisquel package-helpers project](https://gitlab.trisquel.org/trisquel/package-helpers)
- [Trisquel trisquel-builder project](https://gitlab.trisquel.org/trisquel/trisquel-builder)
- [Trisquel packages project](https://gitlab.trisquel.org/trisquel/trisquel-packages)
- [Trisquel's description of its ISO build process](https://trisquel.info/en/wiki/how-trisquel-made) — historical overview; verify it against current code before reuse.
- [Trisquel Xfce installation guide](https://trisquel.info/en/wiki/installing-xfce)

