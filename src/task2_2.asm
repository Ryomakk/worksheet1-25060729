%include "asm_io.inc"

segment .data
msg     db "Sum of 1 to 100 = ", 0

segment .bss
array   resd 100

segment .text
global asm_main
asm_main:
    enter 0,0
    pusha

    ; fill array with 1..100
    mov  ecx, 100
    mov  ebx, array
    mov  eax, 1
fill:
    mov  [ebx], eax
    add  ebx, 4
    inc  eax
    loop fill

    ; sum the array
    mov  ecx, 100
    mov  ebx, array
    mov  eax, 0
sum_loop:
    add  eax, [ebx]
    add  ebx, 4
    loop sum_loop

    mov  edx, eax          ; keep the total safe
    mov  eax, msg
    call print_string
    mov  eax, edx
    call print_int
    call print_nl

    popa
    mov  eax, 0
    leave
    ret
