SRC = src
PROGS = task1 task1_2 task2_1 task2_2 task2_3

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
