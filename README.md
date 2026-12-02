Operating Systems - Worksheet 1: An echo of Assembler

Repository structure

```
worksheet1-2/
  README.md
  Makefile
  screenshots/
  src/
    asm_io.inc
    asm_io.asm
    driver.c
    task1.asm
    task1_2.asm
    task2_1.asm
    task2_2.asm
    task2_3.asm
```

All programs are 32-bit x86 assembly (NASM) called from a small C driver ('driver.c'). The whole project is built with 'make' (see Task 3).

---

Task 1 - First assembler programs

1.1 Aim

Write an assembler function `asm_main` that is called from C, adds two integers stored in global memory, and prints the result with the provided `print_int` routine. Then do the same for the second program from slide 22 of the week 8 lecture ('task1_2.asm').

1.2 How it works

`driver.c` contains a normal C `main`, which calls `asm_main`:

```c
int __attribute__((cdecl)) asm_main( void );

int main() {
    int ret_status;
    ret_status = asm_main();
    return ret_status;
}
```

`asm_main`is declared `global` in the assembler file so the C linker can find it. The `asm_io.asm`/ `asm_io.inc` files provide the helper routines (`print_int`, `print_string`, `print_nl`, `read_int`, ...).

task1.asm - add two integers



```nasm
integer1     dd 15  ;first int 
integer2     dd 6   ;second int

mov eax, [integer1]
add eax, [integer2]
call print_int
```

- The two numbers live in the `.data` segment (global memory).
- One number is loaded into `eax` with `mov`, the other is added with `add`, then `print_int` prints `eax`.

task1_2.asm - slide 22 program


```nasm
    call read_int           ; read the first integer
    mov  [integer1], eax    ; store it in memory
    call read_int           ; read the second integer
    mov  [integer2], eax    ; store it in memory

    mov  eax, [integer1]    ; eax = first integer
    add  eax, [integer2]    ; eax += second integer
    mov  [result], eax      ; store the result
    mov  eax, [result]
    call print_int          ; print the result
```

- Reads two numbers with `read_int`, adds them and prints the result with a message.

1.3 Build

```bash
nasm -f elf task1.asm -o task1.o
nasm -f elf asm_io.asm -o asm_io.o
gcc -m32 -c driver.c -o driver.o
gcc -m32 driver.o task1.o asm_io.o -o task1
```

`-f elf` produces a 32-bit ELF object file and `-m32` tells gcc to build 32-bit code, because the server is a 64-bit machine. The linker prints warnings about `.note.GNU-stack` and `DT_TEXTREL`; they come from the old-style `asm_io.asm` and do not affect the result.

1.4 Results

`./task1` prints the sum:

```
21
```

![task1 output](screenshots/task1.png)

`./task1_2`:

```
Enter a number: 43
Enter a number: 56
The sum of 43 and 56 is: 99
```

![task1_2 output](screenshots/task1_2.png)

---

Task 2 - Loops and conditionals

2.1 Aim

Translate C-style loops and `if` statements into assembler, using sections 2.2 and 2.3 of assembly Language. Three programs were written:

| Program | What it does |

| `task2_1.asm` | Asks for a name and a number (51-99), prints a welcome message that many times, or an error if the number is out of range |
| `task2_2.asm` | Fills an array with 1 to 100 and prints the sum |
| `task2_3.asm` | Asks for a start and end, checks the range is valid, and prints the sum of that range |

2.2 How loops and conditionals work in assembler

Assembler has no `for` or `if`. Both are built from a comparison and a jump:

| C | Assembler |
|---|---|
| `if (a < b) {...}` | `cmp eax, ebx` then `jge skip` (jump over the body if NOT less) |
| `for (i = 0; i < n; i++)` | initialise a register, put a label at the top, `inc` the register, `cmp` it with `n`, `jl` back to the label |
| `while (count != 0) { count--; }` | `dec ecx` then `jnz loop` (jump while the result is not zero) |

`cmp` subtracts two values and sets the CPU flags without storing the result. A conditional jump (`jl`, `jg`, `jle`, `jge`, `je`, `jnz`) then reads those flags to decide whether to jump.

2.3 task2_1.asm - welcome message

1. Print the name prompt and read the name one character at a time with read_char until Enter is pressed, storing it in username
2. Print the count prompt and read the number with `read_int`.
3. Check the range. If the value is not greater than 50 or not less than 100, jump to the error message.
4. Otherwise loop, printing the welcome message once per iteration.


```nasm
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
```

When you type between 51-99, for example typed 66

![alt text](screenshots/task2_1_1.png)

When you type under the 50. 
For example typed 12, it shows up like this picture.

![alt text](screenshots/task2_1_2.png)

Error: the number must be greater than 50

When you type over 99 as well, it shows up

![alt text](screenshots/task2_1_3.png)

Error: the number must be less than 100

Test results:

 Input | Expected | Test Result |
|---|---|---|
 66 | 66 welcome messages | Pass |
 99 | 99 welcome messages |  Pass |
 51 | 51 welcome messages | Pass|
 10 | error: too small | Pass|
 50 | error | Pass|
 100 | error |Pass |
 150 | error: too large | Pass |



2.4 task2_2.asm - sum of an array

The array holds 100 four-byte integers (`resd 100`). The first loop stores `1..100`, the second loop adds every element to a running total.


```nasm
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

```
Output:
Sum of 1 to 100 = 5050

This matches the formula n(n+1)/2 = 100 x 101 / 2 = 5050.

![alt text](screenshots/task2_2.png)

2.5 task2_3.asm - sum of a range

The program asks for a start and an end, validates that `1 <= start <= end <= 100`, and then sums only that part of the array.


```nasm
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
```

Test results:

| Start | End | Expected | Test Result |
|---|---|---|---|
| 33 | 88 | 3388 | pass |
| 1 | 10 | 55 |pass |
| 50 | 60 | 605 | pass |
| 10 | 5 | error (start > end) | pass |
| 0 | 5 | error | pass|
| 1 | 101 | error | pass|

Check for 33 to 88: (33 + 88) x 56 / 2 = 3388.

![alt text](screenshots/task2_3.png)

---

Task 3 - Building with make

3.1 Aim

Building every program by hand repeats the same `nasm` and `gcc` commands and rebuilds files that have not changed. `make` solves this by reading a `Makefile` of rules and rebuilding only what is out of date.

3.2 The Makefile

The `Makefile` is in the root of the repository.

```make
SRC = src
PROGS = task1 task1_2 task2_1 task2_2 task2_3

TARGETS = $(addprefix $(SRC)/,$(PROGS))

all: $(TARGETS)
```

`all` is the first rule, so it is the default when `make` is run with no arguments. It depends on every executable.

Link rule (any executable from its object file plus the driver and I/O library):

```make
$(SRC)/%: $(SRC)/%.o $(SRC)/driver.o $(SRC)/asm_io.o
	gcc -m32 $^ -o $@
```

Assemble rule (any `.asm` file into a `.o` file):

```make
$(SRC)/%.o: $(SRC)/%.asm $(SRC)/asm_io.inc
	nasm -f elf -I $(SRC)/ $< -o $@
```

Other rules compile `driver.c`, and `clean` removes all generated files. `.PHONY: all clean` marks these two as actions rather than files.

- `%` is a wildcard, so one rule covers all five programs.
- `$<` is the first prerequisite, `$@` is the target, `$^` is all prerequisites.
- `-I src/` lets `nasm` find `asm_io.inc`, because `make` runs from the repo root.
- `.SECONDARY:` stops make deleting the intermediate `.o` files after building.
- Recipe lines must start with a Tab character, not spaces.

3.3 Why only changed files are rebuilt

`make` compares the modification time of each target with its prerequisites. If a prerequisite is newer than the target, the recipe runs. If not, the target is considered up to date and is skipped.

3.4 Demonstration

1. Full build from scratch (`make clean` then `make`) - all five programs are built:

![alt text](screenshots/task3_1.png)

2. Running `make` again - nothing has changed, so nothing is rebuilt:

```
make: Nothing to be done for 'all'.
```

![alt text](screenshots/task3_2.png)


3. After `touch src/task2_2.asm` - only `task2_2` is assembled and linked again:

```
nasm -f elf -I src/ src/task2_2.asm -o src/task2_2.o
gcc -m32 src/task2_2.o src/driver.o src/asm_io.o -o src/task2_2
```

![alt text](screenshots/task3_3.png)

3.5 How to reproduce

```bash
make clean
make
make
touch src/task2_2.asm
make
```

---

Task 4 - Documentation

This README documents the work for Tasks 1 to 3. All source files are in `src/` and the `Makefile` is in the repository root.

What I learned

- An assembler program can be called from C, as long as the function is `global` and uses the `cdecl` calling convention.
- `cmp` plus a conditional jump replaces `if`, and a label plus a jump replaces `for` and `while`.
- Array elements in assembler are addressed by byte offset, and each integer is 4 bytes. The programs advance a pointer with add ebx, 4, and compute a start position with (start - 1) * 4. The same element can also be written as [array + index*4].
- A Makefile describes dependencies, so only the files that changed are rebuilt.