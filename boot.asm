[org 0x7C00]        ; tell assembler: BIOS loads us at address 0x7C00
mov ah, 0x0E        ; BIOS teletype function (int 0x10, "video services")
mov al, 'H'         ; character to print
int 0x10            ; call BIOS
jmp $               ; infinite loop (hang)
times 510-($-$$) db 0   ; pad with zeros up to byte 510
dw 0xAA55           ; boot signature (stored as bytes 55 AA)