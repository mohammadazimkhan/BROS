# BROS

> Task based Operating System.

This is a hobby project exploring an operating system driven by tasks. It currently boots a small protected-mode kernel with VGA text output, keyboard input, and a basic shutdown command.

## Project structure

```text
src/
├── arch/x86/
│   ├── boot.asm
│   ├── kernel_entry.asm
│   └── linker.ld
└── kernel/
    └── kernel.c
build/
```

Generated binaries and the final disk image are kept in `build/`.

## Requirements

- GNU Make
- NASM
- GCC with 32-bit support
- GNU binutils (`ld`/`objcopy`)
- QEMU for running the OS

On Fedora, the tools can be installed with:

```sh
sudo dnf install make nasm gcc binutils qemu-system-x86
```

## Build and run

```sh
make
make run
```

The `make run` target launches `build/os.img` in QEMU. To remove generated files:

```sh
make clean
```

## Kernel commands

At the `> ` prompt, type `shutdown` to request a QEMU ACPI power-off.