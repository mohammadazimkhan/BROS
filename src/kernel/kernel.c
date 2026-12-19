#include <stdint.h>

#define VGA_ADDR ((volatile uint16_t *)0xB8000)
#define VGA_COLS 80
#define VGA_ROWS 25
#define VGA_COLOR 0x0F00 // white on black

static int cursor_row = 0;
static int cursor_col = 0;

static void clear_screen(void)
{
    for (int i = 0; i < VGA_COLS * VGA_ROWS; i++)
        VGA_ADDR[i] = VGA_COLOR | ' ';
    cursor_row = 0;
    cursor_col = 0;
}

static void scroll(void)
{
    for (int i = 0; i < VGA_COLS * (VGA_ROWS - 1); i++)
        VGA_ADDR[i] = VGA_ADDR[i + VGA_COLS]; // move each row up
    for (int i = VGA_COLS * (VGA_ROWS - 1); i < VGA_COLS * VGA_ROWS; i++)
        VGA_ADDR[i] = VGA_COLOR | ' '; // blank the last row
    cursor_row = VGA_ROWS - 1;
}

static void putchar(char c)
{
    if (c == '\n')
    {
        cursor_col = 0;
        cursor_row++;
    }
    else if (c == '\b')
    {
        if (cursor_col > 0)
        {
            cursor_col--;
            VGA_ADDR[cursor_row * VGA_COLS + cursor_col] = VGA_COLOR | ' ';
        }
    }
    else
    {
        VGA_ADDR[cursor_row * VGA_COLS + cursor_col] = VGA_COLOR | c;
        cursor_col++;
        if (cursor_col >= VGA_COLS)
        {
            cursor_col = 0;
            cursor_row++;
        }
    }
    if (cursor_row >= VGA_ROWS)
        scroll();
}

static void print(const char *s)
{
    while (*s)
        putchar(*s++);
}

static inline uint8_t inb(uint16_t port)
{
    uint8_t value;
    __asm__ volatile("inb %1, %0" : "=a"(value) : "Nd"(port));
    return value;
}

static inline void outb(uint16_t port, uint8_t value)
{
    __asm__ volatile("outb %0, %1" : : "a"(value), "Nd"(port));
}

// Scancode set 1 -> ASCII (unshifted US layout). 0 = no printable char.
static const char scancode_map[128] = {
    0, 27, '1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '-', '=', '\b',
    '\t', 'q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p', '[', ']', '\n',
    0, 'a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', ';', '\'', '`',
    0, '\\', 'z', 'x', 'c', 'v', 'b', 'n', 'm', ',', '.', '/', 0,
    '*', 0, ' '};

static char keyboard_read(void)
{
    while (!(inb(0x64) & 1)) // wait until output buffer has data
        ;
    uint8_t sc = inb(0x60);
    if (sc & 0x80) // break code (key release): ignore
        return 0;
    if (sc < sizeof(scancode_map))
        return scancode_map[sc];
    return 0;
}

#define LINE_MAX 128

static int str_equal(const char *a, const char *b)
{
    while (*a && *b)
    {
        if (*a != *b)
            return 0;
        a++;
        b++;
    }
    return *a == *b;
}

static inline void outw(uint16_t port, uint16_t value)
{
    __asm__ volatile("outw %0, %1" : : "a"(value), "Nd"(port));
}

static void shutdown(void)
{
    print("Shutting down...\n");
    outw(0x604, 0x2000); // QEMU ACPI power-off
    while (1)            // fallback if the write has no effect
        __asm__ volatile("hlt");
}

void kernel_main(void)
{
    char line[LINE_MAX];
    int len = 0;

    clear_screen();
    print("BROS v0.1 - echo mode\n> ");

    while (1)
    {
        char c = keyboard_read();
        if (!c)
            continue;

        if (c == '\n')
        {
            putchar('\n');
            line[len] = '\0';
            if (str_equal(line, "shutdown"))
                shutdown();
            else
            {
                print(line);
                putchar('\n');
            }
            len = 0;
            print("> ");
        }
        else if (c == '\b')
        {
            if (len > 0)
            {
                len--;
                putchar('\b'); // erase on screen only if something was typed
            }
        }
        else if (len < LINE_MAX - 1)
        { // bounds check, leave room for '\0'
            line[len++] = c;
            putchar(c); // show the typed character
        }
    }
}