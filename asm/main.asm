.model small

.stack 100h

TailLen EQU 0080h
CommandTail EQU 0082h

.data?
substring db 129 dup (?)
substringLength db ?

.code
init:
    mov ax, @data 
    mov es, ax

getSubstringLength:
    mov si, TailLen
    mov dl, byte ptr [si]
    dec dl

    lea di, substringLength
    mov byte ptr es:[di], dl

getSubstring:
    cld 
    xor cx, cx
    mov cl, byte ptr es:[substringLength]
    mov si, CommandTail
    lea di, substring
    rep movsb

exit:
    mov ax, 4C00h
    int 21h

end init

