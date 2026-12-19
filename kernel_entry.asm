[bits 32]
[extern kernel_main]    ; defined in C
global _start
_start:
call kernel_main
jmp $                   ; hang if kernel_main ever returns