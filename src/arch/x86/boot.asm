[org 0x7C00]
xor ax, ax
mov ds, ax
mov es, ax
mov ss, ax
mov sp, 0x7C00
mov [boot_drive], dl

mov bx, 0x1000
mov ah, 0x02
mov al, 15
mov ch, 0
mov cl, 2
mov dh, 0
mov dl, [boot_drive]
int 0x13
jc disk_error

in al, 0x92             ; enable A20 via "fast A20" port 0x92
or al, 2
out 0x92, al

cli                     ; disable interrupts: no handlers exist in protected mode yet
lgdt [gdt_descriptor]   ; load GDT register
mov eax, cr0
or eax, 1               ; set PE bit
mov cr0, eax
jmp CODE_SEG:protected_start   ; far jump flushes pipeline, loads CS

disk_error:
mov ah, 0x0E
mov al, 'E'
int 0x10
jmp $

[bits 32]
protected_start:
mov ax, DATA_SEG        ; point all data segment registers at the data descriptor
mov ds, ax
mov es, ax
mov fs, ax
mov gs, ax
mov ss, ax
mov esp, 0x90000        ; new stack, safely away from our code
jmp 0x1000              ; jump to the kernel stub

[bits 16]
boot_drive: db 0

gdt_start:
dq 0x0                  ; null descriptor (mandatory first entry)
gdt_code:
dw 0xFFFF               ; limit (low 16 bits)
dw 0x0                  ; base (low 16 bits)
db 0x0                  ; base (middle 8 bits)
db 10011010b            ; access: present, ring 0, code, executable, readable
db 11001111b            ; flags: 4 KB granularity, 32-bit; limit high 4 bits
db 0x0                  ; base (high 8 bits)
gdt_data:
dw 0xFFFF
dw 0x0
db 0x0
db 10010010b            ; access: present, ring 0, data, writable
db 11001111b
db 0x0
gdt_end:

gdt_descriptor:
dw gdt_end - gdt_start - 1   ; GDT size minus 1
dd gdt_start                 ; GDT address

CODE_SEG equ gdt_code - gdt_start
DATA_SEG equ gdt_data - gdt_start

times 510-($-$$) db 0
dw 0xAA55