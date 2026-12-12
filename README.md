# Our OS

A clean-room, freestanding operating-system project. This is **not** a Trisquel remix, Linux distribution, Ubuntu derivative, or repackaged desktop ISO.

The project starts with an original x86 kernel and grows deliberately: boot, text console, CPU exceptions and interrupts, physical memory management, paging, heap, timer, keyboard, userspace, storage, and eventually a graphical environment.

## First milestone: boot our own kernel

The first prototype is a 32-bit x86 Multiboot2 kernel. GRUB is only the bootloader; the kernel and OS implementation are ours. The first screen is intentionally simple: it proves that our code boots and controls the machine.

### Build on Trisquel

Install the build tools:

```sh
sudo apt update
sudo apt install build-essential gcc-multilib grub-pc-bin grub-common xorriso mtools qemu-system-x86
```

Then:

```sh
git clone https://github.com/vanmassey/distribution.git
cd distribution
make check
make iso
make run
```

Or boot the image separately with `qemu-system-i386 -m 128M -cdrom build/our-os.iso`.

## Design rules

- Freestanding kernel; no Linux kernel and no inherited userspace.
- No network-connected or runtime AI components.
- Small, auditable milestones with reproducible builds.
- Never write to a host disk as part of the build or QEMU test.
- GPL-3.0 for project-owned code; third-party components retain their own licences.

## Current status

Milestone 0: a bootable kernel that writes directly to VGA text memory. This is an early kernel prototype, not a finished general-purpose OS. Drivers, memory management, multitasking, storage, networking and userspace are not implemented yet.
