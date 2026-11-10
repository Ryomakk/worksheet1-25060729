%include "asm_io.inc"

segment .data
p_start db "Enter start (1-100): ", 0
p_end   db "Enter end (1-100): ", 0
err     db "Error: invalid range", 0
msg     db "Sum of range = ", 0

segment .bss
array       resd 100
range_start resd 1
range_end   resd 1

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

    ; read start
    mov  eax, p_start
    call print_string
    call read_int
    mov  [range_start], eax

    ; read end
    mov  eax, p_end
    call print_string
    call read_int
    mov  [range_end], eax

    ; validate: 1 <= start <= end <= 100
    cmp  dword [range_start], 1
    jl   bad_range
    mov  eax, [range_start]
    cmp  eax, [range_end]
    jg   bad_range
    cmp  dword [range_end], 100
    jg   bad_range

    ; count = end - start + 1
    mov  ecx, [range_end]
    sub  ecx, [range_start]
    inc  ecx

    ; pointer = array + (start - 1) * 4
    mov  ebx, [range_start]
    dec  ebx
    shl  ebx, 2
    add  ebx, array

    ; sum the range
    mov  eax, 0
range_loop:
    add  eax, [ebx]
    add  ebx, 4
    loop range_loop

    mov  edx, eax
    mov  eax, msg
    call print_string
    mov  eax, edx
    call print_int
    call print_nl
    jmp  done

bad_range:
    mov  eax, err
    call print_string
    call print_nl

done:
    popa
    mov  eax, 0
    leave
    ret
