.model small
.stack 100h
.code
init:
    mov ah, 01h
    int 21h
    mov dl, al
    neg dl
    mov ah, 02h
    int 21h
    mov ax, 4C00h
    int 21h
end init

