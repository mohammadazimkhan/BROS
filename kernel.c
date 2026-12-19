#include <stdint.h>

void kernel_main(void) {
    volatile uint16_t *vga = (volatile uint16_t *)0xB8000;
    const char *msg = "Hello from C kernel";

    for (int i = 0; i < 80 * 25; i++)   // clear screen: 80x25 cells
        vga[i] = 0x0F20;                // 0x0F = white on black, 0x20 = space

    for (int i = 0; msg[i]; i++)
        vga[i] = 0x0F00 | msg[i];       // low byte = char, high byte = color
}