# GNU/Linux distribution project

A free-software-focused GNU/Linux distribution project aiming for a lightweight, responsive desktop, useful defaults and genuine user control.

The prototype is a downstream distribution based on **Trisquel GNU/Linux 12.0 LTS (Ecne)**. The project is developing its own desktop integration while relying on Trisquel's free-software package archive and GNU Linux-libre kernel.

## Status

**First desktop code and bootable-image pipeline in progress.** The project has a working Debian package for its welcome application and an automated pipeline intended to produce a bootable QEMU ISO. The ISO build must complete and boot successfully before it is called a working image. No final product name or branding has been chosen.

## Technical direction

- Trisquel 12.0 Ecne as the prototype base.
- x86-64 / amd64 PCs and laptops as the first target.
- A lightweight desktop; LXDE is used for the first bootable demo because it is the Trisquel Mini live desktop. Xfce and MATE remain candidates for comparison.
- APT and official Trisquel package sources only.
- No proprietary firmware, telemetry, compulsory online accounts or unreviewed third-party repositories in the official system.

## Architecture and research

Read the [initial architecture blueprint](docs/ARCHITECTURE.md), the [foundation audit](docs/foundation-audit.md), and the [build instructions](docs/BUILDING.md).

Current work is tracked in [Milestone 0: establish the Trisquel 12 development baseline](https://github.com/vanmassey/distribution/issues/1).

## Licence

Original project material is offered under GNU GPL-3.0 where applicable. The software included in a future system will retain its own upstream licences and copyright notices.

## Code status

Project-owned code now includes:

- `distribution-desktop`, a Debian package with a first-run welcome application, an LXDE autostart entry and a desktop menu launcher.
- `scripts/build-desktop-package.sh` to build that package.
- `scripts/build-live-iso.sh` to verify the official Trisquel Mini ISO checksum, install the package into its live filesystem, and remaster a bootable ISO.
- Configuration validation and negative tests that reject unreviewed package sources, suites, architectures, output paths and malformed package lists.
- GitHub Actions workflows for static checks, package building, ISO remastering, a QEMU boot smoke test and a captured virtual display.

The first ISO is intended to be a **Trisquel Mini-based development image**, not a claim that the project has replaced Trisquel's kernel, installer or base operating system. The project package and image build are our initial custom work. The live image has not yet passed a QEMU boot test; the latest workflow status is visible under [GitHub Actions](https://github.com/vanmassey/distribution/actions).
