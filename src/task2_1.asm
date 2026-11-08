%include "asm_io.inc"

segment .data
prompt_name db "Enter your name: ", 0
prompt_num  db "How many times (51-99)? ", 0
welcome1    db "Welcome, ", 0
welcome2    db "!", 0
err_low     db "Error: number must be greater than 50.", 0
err_high    db "Error: number must be less than 100.", 0

segment .bss
username resb 64
count    resd 1

segment .text
        global asm_main
asm_main:
        pusha

        ; ask for the name
        mov  eax, prompt_name
        call print_string

        ; read characters until Enter (10) and store them in username
        mov  ebx, username
        mov  ecx, 0
read_loop:
        call read_char
        cmp  eax, 10
        je   read_done
        cmp  ecx, 62            ; stop storing if the buffer is nearly full
        jae  read_loop
        mov  [ebx+ecx], al
        inc  ecx
        jmp  read_loop
read_done:
        mov  byte [ebx+ecx], 0  ; end the string with 0

        ; ask for the number
        mov  eax, prompt_num
        call print_string
        call read_int
        mov  [count], eax

        ; range check: must be > 50 and < 100
        cmp  eax, 50
        jle  too_small
        cmp  eax, 100
        jge  too_big

        ; print the welcome message count times
        mov  ecx, [count]
print_loop:
        mov  eax, welcome1
        call print_string
        mov  eax, username
        call print_string
        mov  eax, welcome2
        call print_string
        call print_nl
        dec  ecx
        jnz  print_loop
        jmp  finish

too_small:
        mov  eax, err_low
        call print_string
        call print_nl
        jmp  finish

too_big:
        mov  eax, err_high
        call print_string
        call print_nl

finish:
        popa
        mov  eax, 0
        ret
