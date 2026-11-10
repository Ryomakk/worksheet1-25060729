AS      = nasm
ASFLAGS = -f elf
CC      = gcc
CFLAGS  = -m32

SRC     = src
PROGS   = task1 task1_2 task2_1 task2_2 task2_3

all: $(PROGS)

# driver and I/O library, shared by every program
$(SRC)/driver.o: $(SRC)/driver.c
	$(CC) $(CFLAGS) -c $< -o $@

$(SRC)/asm_io.o: $(SRC)/asm_io.asm $(SRC)/asm_io.inc
	$(AS) $(ASFLAGS) $< -o $@

# assemble any taskX.asm into taskX.o
$(SRC)/%.o: $(SRC)/%.asm $(SRC)/asm_io.inc
	$(AS) $(ASFLAGS) $< -o $@

# link: executable <- its object + driver + asm_io
task1: $(SRC)/task1.o $(SRC)/driver.o $(SRC)/asm_io.o
	$(CC) $(CFLAGS) $^ -o $(SRC)/$@

task1_2: $(SRC)/task1_2.o $(SRC)/driver.o $(SRC)/asm_io.o
	$(CC) $(CFLAGS) $^ -o $(SRC)/$@

task2_1: $(SRC)/task2_1.o $(SRC)/driver.o $(SRC)/asm_io.o
	$(CC) $(CFLAGS) $^ -o $(SRC)/$@

task2_2: $(SRC)/task2_2.o $(SRC)/driver.o $(SRC)/asm_io.o
	$(CC) $(CFLAGS) $^ -o $(SRC)/$@

task2_3: $(SRC)/task2_3.o $(SRC)/driver.o $(SRC)/asm_io.o
	$(CC) $(CFLAGS) $^ -o $(SRC)/$@

clean:
	rm -f $(SRC)/*.o $(addprefix $(SRC)/,$(PROGS))

.PHONY: all cleanSRC   = src
PROGS = task1 task2

TARGETS = $(addprefix $(SRC)/,$(PROGS))

all: $(TARGETS)

$(SRC)/%: $(SRC)/%.o $(SRC)/driver.o $(SRC)/asm_io.o
	gcc -m32 $^ -o $@

$(SRC)/%.o: $(SRC)/%.asm $(SRC)/asm_io.inc
	nasm -f elf -I $(SRC)/ $< -o $@

$(SRC)/driver.o: $(SRC)/driver.c
	gcc -m32 -c $< -o $@

clean:
	rm -f $(SRC)/*.o $(TARGETS)

.PHONY: all clean
.SECONDARY:


