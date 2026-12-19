NASM := nasm
CC := gcc
LD := i686-elf-ld
OBJCOPY := objcopy

BUILD_DIR := build
BOOT_SRC := src/arch/x86/boot.asm
ENTRY_SRC := src/arch/x86/kernel_entry.asm
KERNEL_SRC := src/kernel/kernel.c
LINKER_SCRIPT := src/arch/x86/linker.ld

BOOT_BIN := $(BUILD_DIR)/boot.bin
ENTRY_OBJ := $(BUILD_DIR)/kernel_entry.o
KERNEL_OBJ := $(BUILD_DIR)/kernel.o
KERNEL_ELF := $(BUILD_DIR)/kernel.elf
KERNEL_BIN := $(BUILD_DIR)/kernel.bin
OS_IMG := $(BUILD_DIR)/os.img

CFLAGS := -m32 -march=i386 -ffreestanding -fno-pic -fno-pie \
          -fno-stack-protector -fno-builtin -Wall -Wextra -O2
KERNEL_SECTORS := 15

.PHONY: all clean run

all: $(OS_IMG)

$(BUILD_DIR):
	mkdir -p $@

$(BOOT_BIN): $(BOOT_SRC) | $(BUILD_DIR)
	$(NASM) -f bin $< -o $@

$(ENTRY_OBJ): $(ENTRY_SRC) | $(BUILD_DIR)
	$(NASM) -f elf32 $< -o $@

$(KERNEL_OBJ): $(KERNEL_SRC) | $(BUILD_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

$(KERNEL_ELF): $(ENTRY_OBJ) $(KERNEL_OBJ) $(LINKER_SCRIPT)
	$(LD) -m elf_i386 -T $(LINKER_SCRIPT) -o $@ $(ENTRY_OBJ) $(KERNEL_OBJ)

$(KERNEL_BIN): $(KERNEL_ELF) | $(BUILD_DIR)
	$(OBJCOPY) -O binary $< $@
	truncate -s $$(($(KERNEL_SECTORS) * 512)) $@

$(OS_IMG): $(BOOT_BIN) $(KERNEL_BIN)
	dd if=/dev/zero of=$@ bs=512 count=$$(($(KERNEL_SECTORS) + 1)) status=none
	dd if=$(BOOT_BIN) of=$@ bs=512 count=1 conv=notrunc status=none
	dd if=$(KERNEL_BIN) of=$@ bs=512 seek=1 conv=notrunc status=none

run: $(OS_IMG)
	qemu-system-i386 -drive format=raw,file=$(OS_IMG)

clean:
	rm -rf $(BUILD_DIR)
