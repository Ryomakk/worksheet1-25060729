# worksheet1
repo-name
  REASME.md
  src
  aaa

#worksheet1 task1

task1.asm: adding two integers

This program adds two integers stored in global memory and prints the result.

key lines in task1_2.asm
   mov eax , [integer1] ;load the value of integer1 into eax
   add eax , [integer2] ;add integer2 to eax
   call print_int       ;print the number in eax

The square b
 





how to build and run code

  cd src
   nasm -f elf task1.asm -o task1.o
   nasm -f elf asm_io.asm -o asm_io.o
   gcc -m32 -c driver.c -o driver.o
   gcc -m32 driver.o task1.o asm_io.o -o task1
   ./task1



task1_2 slide page 22

  how to build and run code
     cd ~/worksheet1-2/src
     pwd
     nano task1_2.asm      ;It is for creating file
     Paste the code from the slide 22 in the nano task1_2.asm
     nasm -f elf task1_2.asm -o task1_2.o
     gcc -m32 driver.o task1_2.o asm_io.o -o task1_2
     ./task1_2




Task2

How to build and run this code
   nano task2_1.asm
   nasm -f elf task2_1.asm -o task2_1.o
   gcc -m32 driver.o task2_1.o asm_io.o -o task2_1
  


When the number is typed 66, there are Welcome, Ryoma 66 times.
    PICTURE

When the number is typed over 100, it shows up like this
   PICTURE
When the number is typed under 50, it shows up like this
   PICTURE

  