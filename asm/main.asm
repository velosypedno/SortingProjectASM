.model small

.stack 100h

TailLen EQU 0080h
CommandTail EQU 0082h

.data
substring db 129 dup (0)
substringLength db 0
bufferForLine db 256 dup (0)
isNeedToCheckFor0Ah db 0
lineLength db 0
isEOF db 0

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

setDataSegmentRegister:
    mov ax, @data
    mov ds, ax

prepareForReading:
    lea dx, bufferForLine    
    mov byte ptr [lineLength], 0

checkFor0AhAfter0Dh:
    cmp byte ptr [isNeedToCheckFor0Ah], 0
    jz readChar
    mov byte ptr [isNeedToCheckFor0Ah], 0

    mov ah, 3fh
    mov cx, 1
    mov bx, 0
    int 21h
    mov si, dx
    cmp byte ptr [si], 0Ah
    je readChar
    inc dx
    inc byte ptr [lineLength]


readChar:
    mov ah, 3fh
    mov cx, 1
    mov bx, 0
    int 21h

isEndOfLine:
    cmp ax, 0
    je exit
    mov si, dx
    cmp byte ptr [si], 0Ah
    je endOfLine
    cmp byte ptr [si], 0Dh
    jne incDX
    inc byte ptr [isNeedToCheckFor0Ah]
    jmp endOfLine

endOfLine:
    mov ah, 2
    mov dl, byte ptr [lineLength]
    add dl, 48
    int 21h
    jmp prepareForReading

incDX:
    inc dx
    inc byte ptr [lineLength]
    jmp readChar

exit:
    mov ah, 2
    mov dl, byte ptr [lineLength]
    add dl, 48
    int 21h

    mov ax, 4C00h
    int 21h

end init

