#include <stdint.h>

#define VGA_ADDR  ((volatile uint16_t *)0xB8000)
#define VGA_COLS  80
#define VGA_ROWS  25
#define VGA_COLOR 0x0F00        // white on black

static int cursor_row = 0;
static int cursor_col = 0;

static void clear_screen(void) {
    for (int i = 0; i < VGA_COLS * VGA_ROWS; i++)
        VGA_ADDR[i] = VGA_COLOR | ' ';
    cursor_row = 0;
    cursor_col = 0;
}

static void scroll(void) {
    for (int i = 0; i < VGA_COLS * (VGA_ROWS - 1); i++)
        VGA_ADDR[i] = VGA_ADDR[i + VGA_COLS];       // move each row up
    for (int i = VGA_COLS * (VGA_ROWS - 1); i < VGA_COLS * VGA_ROWS; i++)
        VGA_ADDR[i] = VGA_COLOR | ' ';              // blank the last row
    cursor_row = VGA_ROWS - 1;
}

static void putchar(char c) {
    if (c == '\n') {
        cursor_col = 0;
        cursor_row++;
    } else if (c == '\b') {
        if (cursor_col > 0) {
            cursor_col--;
            VGA_ADDR[cursor_row * VGA_COLS + cursor_col] = VGA_COLOR | ' ';
        }
    } else {
        VGA_ADDR[cursor_row * VGA_COLS + cursor_col] = VGA_COLOR | c;
        cursor_col++;
        if (cursor_col >= VGA_COLS) {
            cursor_col = 0;
            cursor_row++;
        }
    }
    if (cursor_row >= VGA_ROWS)
        scroll();
}

static void print(const char *s) {
    while (*s)
        putchar(*s++);
}

void kernel_main(void) {
    clear_screen();
    print("MyOS v0.1\n");
    print("Line two\n");
    for (int i = 0; i < 30; i++)        // force scrolling
        print("Scroll test\n");
    print("Done.\n");
}