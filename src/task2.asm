%include "asm_io.inc"

segment .data
    prompt_name db "Enter your name: ", 0
    prompt_num  db "How many welcomes (51-99)? ", 0
    welcome     db "Welcome, ", 0
    excl        db "!", 0
    err         db "Error: number must be greater than 50 and less than 100", 0

segment .bss
    namebuf     resb 64

segment .text
    global asm_main
asm_main:
    pusha

    mov     eax, prompt_name
    call    print_string

    mov     ebx, namebuf        ; ebx = where to store the next character
read_loop:
    call    read_char           ; character comes back in al
    cmp     al, 10              ; 10 = newline (Enter)
    je      read_done
    mov     [ebx], al
    inc     ebx
    jmp     read_loop
read_done:
    mov     byte [ebx], 0       ; end the string with 0

    mov     eax, prompt_num
    call    print_string
    call    read_int            ; number comes back in eax

    cmp     eax, 50
    jle     bad                 ; if eax <= 50, error
    cmp     eax, 100
    jge     bad                 ; if eax >= 100, error

    mov     ecx, eax            ; ecx = loop counter
print_loop:
    mov     eax, welcome
    call    print_string
    mov     eax, namebuf
    call    print_string
    mov     eax, excl
    call    print_string
    call    print_nl
    loop    print_loop          ; ecx--, jump back if ecx != 0
    jmp     done

bad:
    mov     eax, err
    call    print_string
    call    print_nl

done:
    popa
    mov     eax, 0
    ret