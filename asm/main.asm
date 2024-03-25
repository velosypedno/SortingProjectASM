.model small

.stack 100h

TailLen EQU 0080h
CommandTail EQU 0082h

.data
arrayNumberANDIndex dw 100 dup (0)

indexOfArray dw 0 
startIndexToSort dw 4
innerIndexToSort dw 0
innerIndexNeighborSell dw 0
isSwapped db 1

substring db 129 dup (0)
substringLength dw 0
bufferForLine db 256 dup (0)
isNeedToCheckFor0Ah db 0
lineLength dw 0
isEOF db 0
toPrintODh0Ah dw 0

; countNumberOFSubstrings proc local variables
indexAtLine dw 0
sumOfIndexAtLineAndSubstringLength dw 0
numberOfSubstrings dw 0

localLineLength dw 0
localAdressBufferForLine dw 0
localSubstringLength dw 0
localSubstringAdress dw 0


; atIndexSubstring proc local variables
localFirstIndexAtLineToCompareAtIndexSubstringPROC dw 0
localSubstringLengthAtIndexSubstringPROC dw 0
localSubstringAdressAtIndexSubstringPROC dw 0
localAdressToReturnFromAtIndexSubstringProc dw 0

; printInt proc local variables
localReturnAdressPrintIntPROC dw 0
localIntValuePrintIntPROC dw 0
ten db 10
modBuffer dw 0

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
    mov cx, word ptr es:[substringLength]
    mov si, CommandTail
    lea di, substring
    rep movsb

setDataSegmentRegister:
    mov ax, @data
    mov ds, ax

prepareForReading:
    lea dx, bufferForLine    
    mov word ptr [lineLength], 0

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
    inc word ptr [lineLength]

readChar:
    mov ah, 3fh
    mov cx, 1
    mov bx, 0
    int 21h

isEndOfLine:
    cmp ax, 0
    je exitRead
    mov si, dx
    cmp byte ptr [si], 0Ah
    je endOfLine
    cmp byte ptr [si], 0Dh
    jne incDX
    inc byte ptr [isNeedToCheckFor0Ah]
    jmp endOfLine

endOfLine:
    lea bx, substring
    push bx ; first, adress of substring, let 15000

    push word ptr [substringLength] ; second, length of substring, let 2

    lea bx, bufferForLine
    push bx ; third, adress of line, let 16000

    push word ptr [lineLength] ; fourth, length of line, let 10
    call countNumberOFSubstrings
    pop bx 

    mov si, offset arrayNumberANDIndex
    mov ax, word ptr [indexOfArray]
    add si, ax

    mov word ptr [si], bx
    inc si
    inc si

    shr ax, 2
    mov word ptr [si], ax

    inc word ptr [indexOfArray]
    inc word ptr [indexOfArray]
    inc word ptr [indexOfArray]
    inc word ptr [indexOfArray]

    jmp prepareForReading

incDX:
    inc dx
    inc word ptr [lineLength]
    jmp readChar

exitRead:
    lea bx, substring
    push bx ; first, adress of substring, let 15000

    push word ptr [substringLength] ; second, length of substring, let 2

    lea bx, bufferForLine
    push bx ; third, adress of line, let 16000

    push word ptr [lineLength] ; fourth, length of line, let 10
    call countNumberOFSubstrings
    pop bx 

    mov si, offset arrayNumberANDIndex
    mov ax, word ptr [indexOfArray]
    add si, ax

    mov word ptr [si], bx
    inc si
    inc si

    shr ax, 2
    mov word ptr [si], ax

    inc word ptr [indexOfArray]
    inc word ptr [indexOfArray]
    inc word ptr [indexOfArray]
    inc word ptr [indexOfArray]

    jmp sort
    



countNumberOFSubstrings PROC
    pop bx ; save return adress
    pop word ptr [localLineLength] ; get fourth argument, 10
    pop word ptr [localAdressBufferForLine] ; get third argument, 16000
    pop word ptr [localSubstringLength] ; get second argument, 2
    pop word ptr [localSubstringAdress] ; get first argument, 15000

    mov word ptr [indexAtLine], 0 ; 0
    mov word ptr [sumOfIndexAtLineAndSubstringLength], 0 ; 0
    mov byte ptr [numberOfSubstrings], 0 ; 0

    iterationOfloop:
        mov ax, word ptr [indexAtLine]
        add ax, word ptr [localAdressBufferForLine]
        mov word ptr [sumOfIndexAtLineAndSubstringLength], ax
        

        mov ax, word ptr [localSubstringLength]
        add word ptr [sumOfIndexAtLineAndSubstringLength], ax ; 16002

        mov ax, word ptr [localLineLength] ; 10
        add ax, word ptr [localAdressBufferForLine] ; 16010



        cmp word ptr [sumOfIndexAtLineAndSubstringLength], ax ; 16002 : 16010 
        ja exitCountNumberOfSubstringsProc ; false
            
            mov ax, word ptr [indexAtLine]
            add ax, word ptr [localAdressBufferForLine]
            push ax ; first argument, index at line to start to compare from

            push word ptr [localSubstringAdress] ; second argument, adress of substring to compare with

            push word ptr [localSubstringLength] ; third argument, length of the substring
            call atIndexSubstring ; result in ax

            pop ax ; if substring is present: 1 else: 0
            cmp ax, 0
            je ifSubstringAtIndexIs
            inc word ptr [indexAtLine]
            jmp iterationOfloop

            ifSubstringAtIndexIs:
                mov ax, word ptr [localSubstringLength]
                add word ptr [indexAtLine], ax
                inc word ptr [numberOfSubstrings]
                jmp iterationOfloop


    exitCountNumberOfSubstringsProc:
        push word ptr [numberOfSubstrings] 
        push bx
        ret

countNumberOFSubstrings ENDP

atIndexSubstring PROC
    pop word ptr [localAdressToReturnFromAtIndexSubstringProc]
    pop word ptr [localSubstringLengthAtIndexSubstringPROC] ; third argument
    pop word ptr [localSubstringAdressAtIndexSubstringPROC] ; second argument
    pop word ptr [localFirstIndexAtLineToCompareAtIndexSubstringPROC] ; first argument

    mov cx, word ptr [localSubstringLengthAtIndexSubstringPROC]
    mov si, word ptr [localFirstIndexAtLineToCompareAtIndexSubstringPROC]
    mov di, word ptr [localSubstringAdressAtIndexSubstringPROC]

    repe cmpsb 
    jnz substringIsNotPresent
        push 0
        jmp exitAtIndexSubstring

    substringIsNotPresent:
        push 1

    exitAtIndexSubstring:
        push word ptr [localAdressToReturnFromAtIndexSubstringProc]
        ret
atIndexSubstring ENDP

printInt PROC
    pop word ptr [localReturnAdressPrintIntPROC]
    pop word ptr [localIntValuePrintIntPROC]

    push ax
    push bx
    push cx
    push dx

    push '!'

    cmp word ptr [localIntValuePrintIntPROC], 0 
    jne repeatDivision

    push 0
    jmp endOfDivision

    repeatDivision:
        mov cx, word ptr [localIntValuePrintIntPROC]
        mov ax, cx
        div byte ptr [ten]
        xor cx, cx
        mov cl, al
        mov word ptr [localIntValuePrintIntPROC], cx
        mov al, ah
        xor ah, ah
        cmp word ptr [localIntValuePrintIntPROC], 0
        jne notZero
        cmp ax, 0 
        jne notZero
        jmp endOfDivision

    notZero:
        push ax
        jmp repeatDivision

    endOfDivision:
        pop ax
        cmp al, '!'
        je endOfPrintIntProc
        mov dl, al
        add dl, '0'
        mov ah, 2
        int 21h
        jmp endOfDivision

    endOfPrintIntProc:
        pop dx
        pop cx
        pop bx
        pop ax

        push word ptr [localReturnAdressPrintIntPROC]
        ret

printInt ENDP


sort:
    cmp byte ptr [isSwapped], 0
    je endSort
    mov byte ptr [isSwapped], 0

    mov si, word ptr [startIndexToSort]
    add si, offset arrayNumberANDIndex

    innerSortLoop:

    cmp si, word ptr [indexOfArray]
    jae endOfInnerSortLoop

    ; si - [i]
    ; di - [i-1]
    mov di, si
    dec di
    dec di
    dec di
    dec di

    mov cx, word ptr [si] ; [i]
    mov dx, word ptr [di] ; [i-1]
    cmp cx, dx 
    jae notSwap
        xchg cx, dx
        mov byte ptr [isSwapped], 1
        mov word ptr [si], cx
        mov word ptr [di], dx

        add si, 2
        add di, 2
        mov cx, word ptr [si] ; [i]
        mov dx, word ptr [di] ; [i-1]
        xchg cx, dx
        mov word ptr [si], cx
        mov word ptr [di], dx
        add si, 2
        add di, 2
        jmp innerSortLoop

    notSwap:
        add si, 4
        add di, 4

        jmp innerSortLoop

    endOfInnerSortLoop:
        jmp sort


endSort:
    mov si, offset arrayNumberANDIndex
    
printLoop:
    cmp si, word ptr [indexOfArray]
    je endOfProgram

    mov di, si
    add di, 4
    cmp di, word ptr [indexOfArray]
    jae notPrint0Dh0Ah 
    
    mov word ptr [toPrintODh0Ah], 1

    notPrint0Dh0Ah:
        push word ptr [si]
        call printInt

        mov dx, 20h
        mov ah, 2h
        int 21h
        add si, 2
        push word ptr [si]
        call printInt

        cmp word ptr [toPrintODh0Ah], 0
        je skipPrinting
            mov dl, 0Dh
            int 21h
            mov dl, 0Ah
            int 21h
            mov word ptr [toPrintODh0Ah], 0

        skipPrinting:
            add si, 2
            jmp printLoop

endOfProgram:
    mov ax, 4C00h
    int 21h


end init

