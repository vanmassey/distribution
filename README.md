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

Read the [initial architecture blueprint](docs/ARCHITECTURE.md) for the design, freedom policy, build approach, test gates and milestones.

## Licence

Original project material is offered under GNU GPL-3.0 where applicable. The software included in a future system will retain its own upstream licences and copyright notices.
