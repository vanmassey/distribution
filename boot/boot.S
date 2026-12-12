/* Multiboot2 entry point. GRUB enters in 32-bit protected mode. */
.set MB2_MAGIC, 0xe85250d6
.set MB2_ARCH,  0
.set MB2_LENGTH, mb2_header_end - mb2_header
.set MB2_CHECKSUM, -(MB2_MAGIC + MB2_ARCH + MB2_LENGTH)

.section .multiboot
.align 8
mb2_header:
    .long MB2_MAGIC
    .long MB2_ARCH
    .long MB2_LENGTH
    .long MB2_CHECKSUM
    /* Required end tag. */
    .short 0
    .short 0
    .long 8
mb2_header_end:

.section .bss
.align 16
stack_bottom:
    .skip 16384
stack_top:

.section .text
.global _start
.type _start, @function
_start:
    cli
    mov $stack_top, %esp
    xor %ebp, %ebp
    call kernel_main
1:
    cli
    hlt
    jmp 1b
.size _start, . - _start
