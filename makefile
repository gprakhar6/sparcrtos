OBJ = obj
BIN = bin
LINKER_SCRIPT_PATH=linker_scripts
C_FILES = $(shell find * -type f -name "*.c")
ASM_FILES = $(shell find * -type f -name "*.S")
SRC_DIRS=$(shell find * \( -name "*.c" -o -name "*.S" \) -exec dirname {} \; | sort -u)
INCLUDE_DIRS=$(shell find * -name "*.h"  -exec dirname {} \; | sort -u)
INCLUDE_PATH=$(addprefix -I,$(INCLUDE_DIRS))
OBJ_FILES_C_F = $(patsubst %.c, %.o, $(C_FILES))
OBJ_FILES_ASM_F = $(patsubst %.S, %.o,$(ASM_FILES))
OBJ_FILES_C = $(addprefix $(OBJ)/,$(OBJ_FILES_C_F))
OBJ_FILES_ASM = $(addprefix $(OBJ)/,$(OBJ_FILES_ASM_F))
OBJ_FILES = $(OBJ_FILES_C) $(OBJ_FILES_ASM)
FLAGS = -mfix-ut699
LIBS = -lc -lm 
all: buildrepo | app

app: $(BIN)/main

$(BIN)/main: $(OBJ_FILES)
	leon3-elf-ld -g --stats --print-memory-usage -T$(LINKER_SCRIPT_PATH)/leon.ld -nostdlib $(OBJ_FILES) -o $@ -Llib $(LIBS)
	leon3-elf-objdump -D $(BIN)/main > $(BIN)/main.DUMP
	leon3-elf-objdump -S $(BIN)/main > $(BIN)/main.dump

$(OBJ)/%.o: %.c
	@echo "Compiling"
	leon3-elf-gcc -g $(FLAGS) $(INCLUDE_PATH) -c $< -o $@

$(OBJ)/%.o: %.S
	leon3-elf-gcc -g $(FLAGS) $(INCLUDE_PATH) -c $< -o $@

sim:
	leon3-elf-gnatemu -v --gdb=1222 --freeze-on-startup bin/main
gdb:
	leon3-elf-gdb -ex "file bin/main" -ex 'target remote:1222' -ex 'load bin/main'

ggdb:
	leon3-elf-gdb -ex 'target remote 10.21.26.27:1122' -ex "file bin/main" -ex "set *0x80000908 = 0x1058" -ex "set *0x80000904 = 0x1046" -ex 'load bin/main'

buildrepo:
	mkdir -p $(OBJ)
	mkdir -p $(BIN)
	$(call make-repo)

clean:
	rm -rf $(OBJ)
	rm -rf $(BIN)

clean_bkp_files:
	find . -type f -name "*~*" -exec rm -rf {} \;

define make-repo
	for dir in $(SRC_DIRS); \
	do \
		mkdir -p $(OBJ)/$$dir; \
	done
endef
