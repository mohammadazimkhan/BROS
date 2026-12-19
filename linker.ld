ENTRY(_start)
SECTIONS {
    . = 0x1000;                         /* kernel loads at this address */
    .text   : { *(.text*) }
    .rodata : { *(.rodata*) }
    .data   : { *(.data*) }
    .bss    : { *(.bss*) *(COMMON) }
    /DISCARD/ : { *(.eh_frame) *(.note*) *(.comment) }
}