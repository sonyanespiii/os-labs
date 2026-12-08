org 0x7E00
bits 16

W equ 18                   ; ширина строки карты: 16 символов + CR LF
START_ROW equ 5            ; строка старта игрока
START_COL equ 1            ; колонка старта игрока

; ---------- меню ----------
menu:
    mov ax, 3
    int 0x10
    mov si, logo
    call print
    mov si, menu_txt
    call print
.k: xor ah, ah
    int 0x16
    cmp al, '1'
    je game
    cmp al, '2'
    jne .k

    mov si, ask
    call print
.l:
    xor ah, ah
    int 0x16
    or al, 0x20
    cmp al, 'n'
    je menu
    cmp al, 'y'
    jne .l

; ---------- выход ----------
    mov si, bye
    call print
    mov ax, 0x2000
    mov dx, 0x604
    out dx, ax
    cli
    hlt
    jmp $

; ---------- игра ----------
game:
    mov bx, [pos]
    mov byte [bx], ' '
    mov bx, map + START_ROW*W + START_COL
    mov byte [bx], '@'
    mov [pos], bx
draw:
    mov ah, 2
    xor bx, bx
    mov dh, 12
    xor dl, dl
    int 0x10
    mov si, map
    call print
    xor ah, ah
    int 0x16
    mov bx, [pos]
    cmp ah, 0x4B
    jne .r
    dec bx
.r: cmp ah, 0x4D
    jne .u
    inc bx
.u: cmp ah, 0x48
    jne .d
    sub bx, W
.d: cmp ah, 0x50
    jne .c
    add bx, W
.c: mov al, [bx]
    cmp al, '#'
    je draw
    cmp al, 'E'
    je win
    mov si, [pos]
    mov byte [si], ' '
    mov byte [bx], '@'
    mov [pos], bx
    jmp draw

; ---------- победа ----------
win:
    mov si, msg
    call print
    xor ah, ah
    int 0x16
    jmp menu

; ---------- вывод строки (SI), конец - 0 ----------
print:
    lodsb
    or al, al
    jz .r
    mov ah, 0x0E
    xor bx, bx ; нулевая видеостраница
    int 0x10
    jmp print
.r: ret

; ---------- данные ----------
pos:      dw map + START_ROW*W + START_COL
msg:      db 13, 10, 'You win! Press any key', 0
bye:      db 13, 10, 'Bye!', 0
menu_txt: db 13, 10, ' 1) Start game', 13, 10, ' 2) Exit', 13, 10, '> ', 0
ask:      db 13, 10, 'Are you sure you want to exit? y/n:  ', 0
logo:
    db 13, 10
    db '  __   ____   __  ____   __', 13, 10
    db ' / _\ (  _ \ /  \(  _ \ / _\', 13, 10
    db '/    \ ) _ ((  O )) _ (/    \', 13, 10
    db '\_/\_/(____/ \__/(____/\_/\_/', 13, 10
    db 13, 10
    db 'ABOBA v0.2 - lab work #5', 13, 10
    db 0

map:
    db '################', 13, 10
    db '#  #    #      #', 13, 10
    db '# ## ## # #### #', 13, 10
    db '#    #    #    #', 13, 10
    db '#### # #### ## #', 13, 10
    db '#    #      #E #', 13, 10
    db '################', 13, 10
    db 0

times 1024 - ($ - $$) db 0
