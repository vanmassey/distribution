# Our OS

A clean-room, freestanding operating-system project. This is **not** a Trisquel remix, Linux distribution, Ubuntu derivative, or repackaged desktop ISO.

The project starts with an original x86 kernel and grows deliberately: boot, text console, CPU exceptions and interrupts, physical memory management, paging, heap, timer, keyboard, userspace, storage, and eventually a graphical environment.

## Current milestone: boot menu and kernel prototype

The ISO presents a minimal, keyboard-driven black-and-white boot menu inspired by the straightforward Linux installer menus used by projects such as Arch Linux. The current boot path uses GNU GRUB in BIOS mode and loads our 32-bit Multiboot2 kernel. It is not systemd-boot, and it does not copy Arch branding or artwork.

The kernel prototype requests an 800x600x32 RGB framebuffer and draws an experimental graphical screen. That screen is not yet an interactive desktop: mouse input, window management, files, userspace, and applications are not implemented. The boot menu is real; the desktop remains a prototype.

### Build on Trisquel

Install the build tools:

```sh
sudo apt update
sudo apt install build-essential gcc-multilib grub-pc-bin grub-common xorriso mtools qemu-system-x86 qemu-system-gui
```

Then:

```sh
git clone https://github.com/vanmassey/distribution.git
cd distribution
make check
make iso
make run
```

The boot menu waits eight seconds. Use the arrow keys and Enter to select an entry. Select **Start Our OS** to boot the kernel.

## Design rules

- Freestanding kernel; no Linux kernel and no inherited userspace.
- No network-connected or runtime AI components.
- Small, auditable milestones with reproducible builds.
- Never write to a host disk as part of the build or QEMU test.
- GPL-3.0 for project-owned code; third-party components retain their own licences.

## Current status

Bootloader menu: implemented using GRUB. Kernel: early framebuffer prototype. This is not yet a general-purpose operating system. CPU exception handling, interrupt management, memory management, keyboard/mouse drivers, storage, networking, multitasking, userspace, and applications remain to be built.
