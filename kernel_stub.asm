[org 0x1000]
mov ah, 0x0E
mov al, 'K'
int 0x10
jmp $
times 512-($-$$) db 0   ; pad to one full sector