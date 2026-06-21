; FreeBSD Legacy Bootloader - Stage 1 (BIOS)
; Assembled with NASM

org 0x7C00
bits 16

_start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    ; Print loading message
    mov si, loading_msg
    call print_string

    ; Load stage2 from disk (after boot sector)
    mov ax, 0x0202        ; Read sectors 2-92 (stage2 + kernel start)
    mov cx, 91              ; 91 sectors
    mov dx, 0x0000          ; Drive 0
    mov bx, 0x0200          ; Load after boot sector
    int 0x13
    jc disk_error

    ; Enable A20
    call enable_a20

    ; Jump to stage2
    jmp 0x0000:0x0200

enable_a20:
    in al, 0x92
    or al, 2
    out 0x92, al
    ret

print_string:
    pusha
.print_loop:
    lodsb
    or al, al
    jz .done
    mov ah, 0x0E
    mov bh, 0x00001
    mov bl, 0x07
    int 0x10
    jmp .print_loop
.done:
    popa
    ret

disk_error:
    mov si, error_msg
    call print_string
    jmp $

loading_msg db "Loading Legacy FreeBSD...", 13, 10, 0
error_msg db "Disk error!", 13, 10, 0

times 510-($-$$) db 0
dw 0xAA55