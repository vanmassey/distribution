# GNU/Linux distribution project

A free-software-focused GNU/Linux distribution project aiming for a lightweight, responsive desktop, useful defaults and genuine user control.

The initial prototype is planned as a downstream distribution based on **Trisquel GNU/Linux 12.0 LTS (Ecne)**. The project will build its own desktop experience and integration while relying on Trisquel's free-software package archive and GNU Linux-libre kernel.

## Status

**Early design and prototyping.** No bootable image has been built yet. The product name and branding have intentionally not been chosen.

## Technical direction

- Trisquel 12.0 Ecne as the prototype base.
- x86-64 / amd64 PCs and laptops as the first target.
- Xfce as the leading desktop candidate, subject to comparison and testing.
- APT and Trisquel package sources.
- No proprietary firmware, telemetry, compulsory online accounts or unreviewed third-party repositories in the official system.

These are project directions, not claims that a working distribution already exists.

## Architecture

Read the [initial architecture blueprint](docs/ARCHITECTURE.md) for the design and technical direction, and the [foundation audit](docs/foundation-audit.md) for the upstream research, safety rules and initial development-environment checks.

Current work is tracked in [Milestone 0: establish the Trisquel 12 development baseline](https://github.com/vanmassey/distribution/issues/1).

## Licence

Original project material is offered under GNU GPL-3.0 where applicable. The software included in a future system will retain its own upstream licences and copyright notices.


## Code status

The repository now contains the first build-system implementation:

- `Makefile` with check, rootfs-build and cleanup targets.
- `config/ecne.conf` for the prototype base configuration.
- `packages/base.txt` for the minimal package selection.
- `scripts/check-prerequisites.sh` for a read-only prerequisite check.
- `scripts/build-rootfs.sh` for a signed Trisquel Ecne root-filesystem bootstrap.
- GitHub Actions shell syntax and ShellCheck validation.

See [Building the prototype](docs/BUILDING.md). The rootfs builder is deliberately not an ISO builder yet. It refuses to proceed if the installed debootstrap does not explicitly support the Ecne suite, and it confines generated files to `build/`.
