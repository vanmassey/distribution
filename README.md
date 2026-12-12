# GNU/Linux distribution project

A free-software-focused GNU/Linux distribution project aiming for a lightweight, responsive desktop, useful defaults and genuine user control.

The initial prototype is a downstream distribution based on **Trisquel GNU/Linux 12.0 LTS (Ecne)**. The project will build its own desktop experience and integration while relying on Trisquel's free-software package archive and GNU Linux-libre kernel.

## Status

**Early implementation and build-system testing.** No bootable image has been built yet. The product name and branding have intentionally not been chosen.

## Technical direction

- Trisquel 12.0 Ecne as the prototype base.
- x86-64 / amd64 PCs and laptops as the first target.
- Xfce as the leading desktop candidate, subject to comparison with MATE and LXDE.
- APT and Trisquel package sources.
- No proprietary firmware, telemetry, compulsory online accounts or unreviewed third-party repositories in the official system.

These are project directions, not claims that a working distribution already exists.

## Architecture and research

Read the [initial architecture blueprint](docs/ARCHITECTURE.md), the [foundation audit](docs/foundation-audit.md), and the [build instructions](docs/BUILDING.md).

Current work is tracked in [Milestone 0: establish the Trisquel 12 development baseline](https://github.com/vanmassey/distribution/issues/1).

## Licence

Original project material is offered under GNU GPL-3.0 where applicable. The software included in a future system will retain its own upstream licences and copyright notices.

## Code status

The repository contains an initial, deliberately guarded root-filesystem bootstrap:

- `Makefile` with validation, policy tests, prerequisite checks, rootfs build and cleanup targets.
- `config/ecne.conf` with pinned Trisquel Ecne build settings.
- `packages/base.txt` with the initial minimal package selection.
- `scripts/validate-config.sh` to reject unreviewed suites, mirrors, architectures, output paths and malformed package lists.
- `scripts/test-config.sh` with negative tests proving that unsafe configuration changes are rejected.
- `scripts/check-prerequisites.sh` for a read-only local build prerequisite check.
- `scripts/build-rootfs.sh` for the initial signed Trisquel Ecne root-filesystem bootstrap.
- GitHub Actions checks for Bash syntax, configuration policy, ShellCheck and whitespace errors.

The scripts and policy tests pass in GitHub Actions. The rootfs bootstrap itself has **not yet been run against a working Ecne build environment**, because Trisquel's own release-specific debootstrap setup still needs to be integrated and tested. No ISO, installer or desktop image exists yet.

See [Building the prototype](docs/BUILDING.md) for the exact scope and limitations.
