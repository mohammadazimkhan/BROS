[org 0x1000]
[bits 32]
mov byte [0xB8000], 'K'     ; VGA text buffer: even bytes = character
mov byte [0xB8001], 0x0F    ; odd bytes = color attribute (white on black)
jmp $
times 512-($-$$) db 0