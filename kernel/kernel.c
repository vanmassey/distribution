#include <stddef.h>
#include <stdint.h>

enum {
    VGA_WIDTH = 80,
    VGA_HEIGHT = 25,
    VGA_MEMORY = 0xB8000
};

static volatile uint16_t *const vga = (volatile uint16_t *)VGA_MEMORY;
static size_t cursor;

static uint16_t cell(char character, uint8_t colour)
{
    return (uint16_t)(uint8_t)character | ((uint16_t)colour << 8);
}

static void clear_screen(uint8_t colour)
{
    for (size_t i = 0; i < VGA_WIDTH * VGA_HEIGHT; ++i)
        vga[i] = cell(' ', colour);
    cursor = 0;
}

static void put_char(char character, uint8_t colour)
{
    if (character == '\n') {
        cursor += VGA_WIDTH - (cursor % VGA_WIDTH);
    } else {
        if (cursor >= VGA_WIDTH * VGA_HEIGHT)
            cursor = 0;
        vga[cursor++] = cell(character, colour);
    }
    if (cursor >= VGA_WIDTH * VGA_HEIGHT)
        cursor = 0;
}

static void write(const char *text, uint8_t colour)
{
    while (*text)
        put_char(*text++, colour);
}

void kernel_main(void)
{
    clear_screen(0x07);
    write("OUR OS", 0x0F);
    write("\n\nThe machine has booted our kernel.", 0x0A);
    write("\nThis is not Linux. This is our code.", 0x07);
    write("\n\nMilestone 0: x86 boot and VGA console [OK]", 0x0B);
    write("\n\nCPU halted safely. More kernel work starts here.", 0x07);

    for (;;) {
        __asm__ volatile ("cli; hlt");
    }
}
