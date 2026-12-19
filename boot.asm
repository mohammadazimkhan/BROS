[org 0x7C00]
xor ax, ax
mov ds, ax              ; zero the segment registers so addresses are predictable
mov es, ax
mov ss, ax
mov sp, 0x7C00          ; stack grows downward from below our code
mov [boot_drive], dl    ; BIOS passes the boot drive number in DL; save it

mov bx, 0x1000          ; ES:BX = destination address in RAM
mov ah, 0x02            ; int 0x13 function: read sectors
mov al, 1               ; number of sectors to read
mov ch, 0               ; cylinder 0
mov cl, 2               ; sector 2 (sector 1 is us)
mov dh, 0               ; head 0
mov dl, [boot_drive]
int 0x13
jc disk_error           ; carry set = read failed

mov ah, 0x0E
mov al, 'L'             ; "Loaded" marker
int 0x10
jmp 0x0000:0x1000       ; far jump into the kernel stub

disk_error:
mov ah, 0x0E
mov al, 'E'
int 0x10
jmp $

boot_drive: db 0
times 510-($-$$) db 0
dw 0xAA55