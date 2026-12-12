#include <stddef.h>
#include <stdint.h>

#define MULTIBOOT2_BOOT_MAGIC 0x36d76289u
#define FB_TAG_TYPE 8u
#define FB_RGB 1u

struct mb2_tag { uint32_t type, size; } __attribute__((packed));
struct mb2_framebuffer {
    uint32_t type, size;
    uint64_t address;
    uint32_t pitch, width, height;
    uint8_t bpp, kind, reserved;
    uint8_t red_pos, red_size, green_pos, green_size, blue_pos, blue_size;
} __attribute__((packed));

struct framebuffer {
    volatile uint8_t *memory;
    uint32_t pitch, width, height;
    uint8_t bpp, red_pos, green_pos, blue_pos;
};

static struct framebuffer fb;

static uint32_t rgb(uint8_t r, uint8_t g, uint8_t b)
{
    return ((uint32_t)r << fb.red_pos) |
           ((uint32_t)g << fb.green_pos) |
           ((uint32_t)b << fb.blue_pos);
}

static void pixel(int x, int y, uint32_t colour)
{
    if (x < 0 || y < 0 || (uint32_t)x >= fb.width || (uint32_t)y >= fb.height)
        return;
    volatile uint32_t *where =
        (volatile uint32_t *)(fb.memory + (uint32_t)y * fb.pitch + (uint32_t)x * 4u);
    *where = colour;
}

static void rect(int x, int y, int w, int h, uint32_t colour)
{
    if (w <= 0 || h <= 0) return;
    for (int py = y; py < y + h; ++py)
        for (int px = x; px < x + w; ++px)
            pixel(px, py, colour);
}

/* Compact 5x7 font. Lowercase is rendered as uppercase for this first UI. */
static uint8_t glyph_row(char c, unsigned row)
{
    static const uint8_t letters[26][7] = {
        {14,17,17,31,17,17,17},{30,17,17,30,17,17,30},{14,17,16,16,16,17,14},
        {30,17,17,17,17,17,30},{31,16,16,30,16,16,31},{31,16,16,30,16,16,16},
        {14,17,16,23,17,17,15},{17,17,17,31,17,17,17},{14,4,4,4,4,4,14},
        {7,2,2,2,18,18,12},{17,18,20,24,20,18,17},{16,16,16,16,16,16,31},
        {17,27,21,21,17,17,17},{17,25,21,19,17,17,17},{14,17,17,17,17,17,14},
        {30,17,17,30,16,16,16},{14,17,17,17,21,18,13},{30,17,17,30,20,18,17},
        {15,16,16,14,1,1,30},{31,4,4,4,4,4,4},{17,17,17,17,17,17,14},
        {17,17,17,17,17,10,4},{17,17,17,21,21,21,10},{17,17,10,4,10,17,17},
        {17,17,10,4,4,4,4},{31,1,2,4,8,16,31}
    };
    static const uint8_t digits[10][7] = {
        {14,17,19,21,25,17,14},{4,12,4,4,4,4,14},{14,17,1,2,4,8,31},
        {30,1,1,14,1,1,30},{2,6,10,18,31,2,2},{31,16,16,30,1,1,30},
        {14,16,16,30,17,17,14},{31,1,2,4,8,8,8},{14,17,17,14,17,17,14},
        {14,17,17,15,1,1,14}
    };
    if (c >= 'a' && c <= 'z') c = (char)(c - 'a' + 'A');
    if (c >= 'A' && c <= 'Z') return letters[(unsigned)(c-'A')][row];
    if (c >= '0' && c <= '9') return digits[(unsigned)(c-'0')][row];
    switch (c) {
        case ' ': return 0; case '.': return row == 6 ? 4 : 0;
        case ':': return (row == 2 || row == 5) ? 4 : 0;
        case '-': return row == 3 ? 14 : 0; case '/': return (uint8_t)(1u << (4u-row/2u));
        case '!': return row < 5 ? 4 : (row == 6 ? 4 : 0);
        case '?': { static const uint8_t q[7]={14,17,1,2,4,0,4}; return q[row]; }
        case '+': return row == 3 ? 14 : (row >= 2 && row <= 4 ? 4 : 0);
        case '#': return (row == 2 || row == 5) ? 31 : (row == 0 || row == 1 || row == 3 || row == 4 || row == 6 ? 10 : 0);
        case '_': return row == 6 ? 31 : 0;
        case ''': return row < 2 ? 4 : 0;
        default: return 0;
    }
}

static void text(int x, int y, const char *s, uint32_t colour, unsigned scale)
{
    while (*s) {
        for (unsigned row = 0; row < 7; ++row) {
            uint8_t bits = glyph_row(*s, row);
            for (unsigned col = 0; col < 5; ++col)
                if ((bits & (1u << (4u-col))) != 0)
                    rect(x + (int)(col*scale), y + (int)(row*scale),
                         (int)scale, (int)scale, colour);
        }
        x += (int)(6u*scale);
        ++s;
    }
}

static void draw_desktop(void)
{
    const uint32_t navy = rgb(17, 27, 48);
    const uint32_t blue = rgb(36, 91, 145);
    const uint32_t panel = rgb(20, 25, 37);
    const uint32_t white = rgb(239, 244, 250);
    const uint32_t muted = rgb(169, 187, 207);
    const uint32_t cyan = rgb(75, 196, 207);
    const uint32_t window = rgb(244, 247, 251);

    rect(0, 0, (int)fb.width, (int)fb.height, navy);
    /* Calm geometric wallpaper. */
    rect(0, (int)fb.height/2, (int)fb.width, (int)fb.height/2, rgb(21, 39, 66));
    rect((int)fb.width-250, 90, 180, 180, rgb(24, 52, 82));
    rect((int)fb.width-210, 130, 100, 100, rgb(29, 68, 99));

    /* Top panel. */
    rect(0, 0, (int)fb.width, 34, panel);
    text(16, 12, "OUR OS", white, 1);
    text(112, 12, "DESKTOP", muted, 1);
    text((int)fb.width-112, 12, "12:00", white, 1);

    /* Desktop shortcuts. */
    rect(34, 88, 42, 42, rgb(53, 139, 174));
    rect(42, 96, 26, 26, rgb(215, 241, 247));
    text(23, 140, "FILES", white, 1);
    rect(34, 190, 42, 42, rgb(188, 139, 73));
    rect(43, 199, 24, 24, rgb(250, 225, 175));
    text(20, 242, "SETTINGS", white, 1);

    /* Main application window. */
    int wx = (int)fb.width/2 - 220;
    int wy = (int)fb.height/2 - 145;
    rect(wx+5, wy+7, 440, 290, rgb(8, 14, 25));
    rect(wx, wy, 440, 290, window);
    rect(wx, wy, 440, 32, blue);
    text(wx+14, wy+12, "WELCOME", white, 1);
    rect(wx+404, wy+10, 9, 9, rgb(239, 116, 111));
    rect(wx+419, wy+10, 9, 9, rgb(245, 202, 105));
    text(wx+24, wy+62, "YOUR DESKTOP IS READY", rgb(28, 43, 61), 2);
    text(wx+24, wy+100, "A NEW OPERATING SYSTEM", rgb(65, 91, 116), 1);
    rect(wx+24, wy+132, 392, 1, rgb(214, 222, 231));
    text(wx+24, wy+154, "KERNEL", rgb(40, 60, 83), 1);
    text(wx+112, wy+154, "RUNNING", rgb(26, 139, 107), 1);
    text(wx+24, wy+180, "GRAPHICS", rgb(40, 60, 83), 1);
    text(wx+112, wy+180, "FRAMEBUFFER", rgb(26, 139, 107), 1);
    rect(wx+24, wy+224, 112, 34, blue);
    text(wx+48, wy+237, "CLOSE", white, 1);
    text(wx+158, wy+238, "MILESTONE 1", rgb(92, 111, 132), 1);

    /* Bottom dock. */
    rect(0, (int)fb.height-54, (int)fb.width, 54, panel);
    rect((int)fb.width/2-95, (int)fb.height-45, 38, 36, blue);
    text((int)fb.width/2-84, (int)fb.height-33, "O", white, 2);
    rect((int)fb.width/2-43, (int)fb.height-45, 38, 36, rgb(49, 111, 128));
    text((int)fb.width/2-32, (int)fb.height-33, "F", white, 2);
    rect((int)fb.width/2+9, (int)fb.height-45, 38, 36, rgb(119, 91, 145));
    text((int)fb.width/2+20, (int)fb.height-33, "S", white, 2);
    text(16, (int)fb.height-31, "SYSTEM", muted, 1);

    /* Simple visible pointer. */
    int mx = (int)fb.width/2 + 230, my = (int)fb.height/2 + 80;
    for (int i = 0; i < 17; ++i)
        for (int j = 0; j <= i/2; ++j)
            pixel(mx+j, my+i, rgb(255,255,255));
    for (int i = 0; i < 15; ++i)
        pixel(mx+i/2+1, my+i, rgb(20,30,45));
}

static int framebuffer_init(uint32_t magic, uint32_t info_address)
{
    if (magic != MULTIBOOT2_BOOT_MAGIC || info_address == 0) return 0;
    const uint8_t *base = (const uint8_t *)(uintptr_t)info_address;
    uint32_t total = *(const uint32_t *)base;
    if (total < 16u) return 0;
    uint32_t offset = 8u;
    while (offset + 8u <= total) {
        const struct mb2_tag *tag = (const struct mb2_tag *)(base + offset);
        if (tag->size < 8u || offset + tag->size > total) return 0;
        if (tag->type == FB_TAG_TYPE && tag->size >= 38u) {
            const struct mb2_framebuffer *info =
                (const struct mb2_framebuffer *)tag;
            if (info->kind != FB_RGB || info->bpp != 32u ||
                info->address > 0xffffffffu || info->width < 640u ||
                info->height < 480u || info->pitch < info->width*4u)
                return 0;
            fb.memory = (volatile uint8_t *)(uintptr_t)(uint32_t)info->address;
            fb.pitch = info->pitch;
            fb.width = info->width;
            fb.height = info->height;
            fb.bpp = info->bpp;
            fb.red_pos = info->red_pos;
            fb.green_pos = info->green_pos;
            fb.blue_pos = info->blue_pos;
            return 1;
        }
        if (tag->type == 0u) break;
        offset = (offset + tag->size + 7u) & ~7u;
    }
    return 0;
}

void kernel_main(uint32_t magic, uint32_t info_address)
{
    if (!framebuffer_init(magic, info_address)) {
        /* Keep the failure mode obvious on machines without an RGB framebuffer. */
        volatile uint16_t *vga = (volatile uint16_t *)0xb8000;
        const char *message = "OUR OS: framebuffer unavailable";
        for (size_t i = 0; message[i] != '\0' && i < 80u; ++i)
            vga[i] = (uint16_t)message[i] | 0x0f00u;
        for (;;) __asm__ volatile ("cli; hlt");
    }

    draw_desktop();
    for (;;) __asm__ volatile ("cli; hlt");
}
