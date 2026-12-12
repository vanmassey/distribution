CC := gcc
LD := ld
GRUB_MKRESCUE ?= grub-mkrescue
QEMU ?= qemu-system-i386

BUILD := build
ISO_ROOT := $(BUILD)/iso
KERNEL := $(BUILD)/kernel.elf
ISO := $(BUILD)/our-os.iso
CFLAGS := -m32 -std=gnu11 -O2 -Wall -Wextra -Werror -ffreestanding -fno-pie -fno-stack-protector -fno-builtin -fno-asynchronous-unwind-tables -fno-unwind-tables
ASFLAGS := -m32 -ffreestanding -fno-pie
LDFLAGS := -m elf_i386 -T linker.ld -nostdlib

.PHONY: all help check iso run clean
.DEFAULT_GOAL := help

help:
	@printf '%s\n' 'Our OS — graphical kernel prototype' '  make check  Compile and verify the freestanding kernel' '  make iso    Build a bootable GRUB ISO' '  make run    Boot the graphical desktop in QEMU' '  make clean  Remove build output'

check: $(KERNEL)
	@grub-file --is-x86-multiboot2 $(KERNEL)
	@echo '[OK] Multiboot2 graphical kernel verified.'

$(BUILD):
	mkdir -p $(BUILD)

$(BUILD)/boot.o: boot/boot.S | $(BUILD)
	$(CC) $(ASFLAGS) -c $< -o $@

$(BUILD)/kernel.o: kernel/kernel.c | $(BUILD)
	$(CC) $(CFLAGS) -c $< -o $@

$(KERNEL): $(BUILD)/boot.o $(BUILD)/kernel.o linker.ld
	$(LD) $(LDFLAGS) -o $@ $(BUILD)/boot.o $(BUILD)/kernel.o

iso: check
	command -v $(GRUB_MKRESCUE) >/dev/null
	command -v xorriso >/dev/null
	mkdir -p $(ISO_ROOT)/boot/grub
	cp $(KERNEL) $(ISO_ROOT)/boot/kernel.elf
	cp grub/grub.cfg $(ISO_ROOT)/boot/grub/grub.cfg
	$(GRUB_MKRESCUE) -o $(ISO) $(ISO_ROOT)
	@echo '[OK] Built $(ISO)'

run: iso
	$(QEMU) -m 128M -vga std -display gtk -cdrom $(ISO) -boot d

clean:
	rm -rf $(BUILD)
