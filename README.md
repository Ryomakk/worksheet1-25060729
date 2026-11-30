# worksheet1
repo-name
  REASME.md
  src
  aaa

#worksheet1 
 #task1

 1,1 Aim 
 
 
   This introduces basic x86(32bit) assembly programming and how to call it from C

         Program1: Implements asm.main, which adds two integers stored in global memory and prints the result using provided print_int routine (lecture week 8 slide18)

         Program2: Implements the program from slide 22 of the lecture material, then duilds and runs it.

         A C driver(driver.c) provides main(), which calls the assembly function asm_main



1.2 How to build and run code
   The programs were built on the remote(csctcloud.uwe.ac.uk) with the following commads(32-bit build on a 64-bit machine, hence -32)

  cd src
   nasm -f elf task1.asm -o task1.o
   nasm -f elf asm_io.asm -o asm_io.o
   gcc -m32 -c driver.c -o driver.o
   gcc -m32 driver.o task1.o asm_io.o -o task1
   ./task1

   Output



 #task1_2 slide page 22
  It implements the program from slide 22 of the week of 8 lecture.

  how to build and run code
     cd ~/worksheet1-2/src
     pwd
     nano task1_2.asm      ;It is for creating file
     Paste the code from the slide 22 in the nano task1_2.asm
     nasm -f elf task1_2.asm -o task1_2.o
     gcc -m32 driver.o task1_2.o asm_io.o -o task1_2
     ./task1_2




   #Task2
      It covers loops and condition in x86 assembly 
         
         #2.a:Asks for the user's name and number, checks that the number is greater than 50 and less than 100, and prints a welcome message that mnay times. If the number is out of range, an error message is printed.
         #2.b:Defines an array of 100 elements, initilize it with 1 to 100, sums it and prints the result
         #2.c:Checking that the range is valid, and printing the sum of that range.
             All programs use main() fro driver.c with calls asm_main.

      How the implementation works
         2.1: Name, range check and loop 
             cmp compares two values and set flags; jle and jge jump depending on those flags. This is how an if statement becomes assenmbly
             loop decrements ECX and jumps bask untill it reaches 0

         2.2: Array and sum
             resd 100 reserves space for 100 doule words(4 byte each)
             The pointer moves by 4 bytes because each element is 32 bit
             A second loop adds each element to a running total, then print_int prints it.

         2.3: Range sum
         The program reads a start and an end value, check 1<= start <= end <= 100, and prints an error otherwise.
         It then sume only the elements from start to end
         Also array index 0 holds value 1, so the address is array + (start - 1)*4


         

How to build and run this code
   cd ~/worksheet1-2
   nasm -f elf task2_1.asm -o task2_1.o
   gcc -m32 driver.o task2_1.o asm_io.o -o task2_1
   ./task2







Task 4
to make a note
  




  