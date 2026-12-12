# Our OS

A clean-room, freestanding operating-system project. This is not a Trisquel remix, Linux kernel, Ubuntu derivative, or repackaged desktop ISO.

## Current milestone: coloured kernel boot log and command monitor

GNU GRUB loads the 32-bit Multiboot2 kernel. The kernel validates the RGB framebuffer, writes a colour-coded startup log, enables the first PS/2 keyboard port, and enters a small interactive kernel command monitor.

The [ OK ] lines report milestones actually reached by this kernel. This is not a systemd boot, Linux userspace, or a login prompt. There is no authentication, filesystem, service manager, or desktop yet.

Commands: help, clear, about, version, echo, halt, reboot.

## Build on Trisquel

```sh
sudo apt update
sudo apt install build-essential gcc-multilib grub-pc-bin grub-common xorriso mtools qemu-system-x86 qemu-system-gui
git clone https://github.com/vanmassey/distribution.git
cd distribution
make check
make iso
make run
```

Select Start Our OS in GRUB and give the QEMU window keyboard focus at the kernel> prompt.

## Design rules

- Freestanding kernel; no Linux kernel or inherited userspace.
- No runtime AI components.
- Small, auditable milestones and reproducible builds.
- Never write to a host disk as part of the build or QEMU test.
- GPL-3.0 for project-owned code; third-party components retain their licences.

## Current status

Implemented: GRUB boot menu, Multiboot2 entry, RGB framebuffer console, colour-coded startup messages, polled PS/2 keyboard input, and a minimal command monitor.

Not implemented: CPU exception handling, interrupt management, memory management, timer, filesystem, storage, networking, multitasking, userspace, authentication, or graphical desktop. This is an early kernel prototype, not a general-purpose operating system.
