org 0x7C00
bits 16

SECTORS equ 2
STAGE2  equ 0x7E00

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti
    jmp 0x0000:flush
flush:
    mov [boot_drive], dl
    mov ah, 0x02            ; чтение секторов
    mov al, SECTORS
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot_drive]
    mov bx, STAGE2
    int 0x13
    jc disk_error
    jmp STAGE2

disk_error:
    mov si, err_msg
.p: lodsb
    or al, al
    jz .h
    mov ah, 0x0E
    int 0x10
    jmp .p
.h: cli
    hlt
    jmp .h

err_msg:    db 'Disk error', 0
boot_drive: db 0

times 510 - ($ - $$) db 0
dw 0xAA55