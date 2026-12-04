# xech0

A bare-metal, zero-dependency implementation of the classic `echo` utility crafted in pure x86-64 Linux assembly (Intel syntax).

## Overview

`xech0` bypasses the C standard library (`libc`) and runtime initialization overhead completely, communicating directly with the Linux kernel via raw system calls (`sys_write` and `sys_exit`). By parsing the process stack (`rsp`) directly at `_start`, `xech0` achieves minimal binary size, deterministic execution, and instantaneous startup.

## Key Features

- **Zero Dependencies:** No `libc`, dynamic linker, or external runtime libraries required.
- **Direct Kernel Interface:** Uses raw `syscall` instructions (`rax = 1` for `write`, `rax = 60` for `exit`) for direct I/O.
- **Position-Independent Memory Access:** Utilizes RIP-relative addressing (`[rip + symbol]`) for read-only data constants.
- **Minimal Footprint:** Compiles down to a tiny standalone ELF executable with zero bloat.

## Prerequisites

- **Architecture:** x86-64 (AMD64)
- **Operating System:** Linux
- **Toolchain:** GNU Binutils (`as`/`ld`), `gcc`, or `clang`

## Build Instructions

Assuming your source file is named `xech0.s`, choose any of the following toolchains to build the standalone binary:

### 1. GNU Assembler & Linker (`as` + `ld`)
```bash
as -o xech0.o xech0.s
ld -s -o xech0 xech0.o
```
*(Note: The `-s` flag strips symbol tables for an even smaller binary.)*

### 2. GCC (`gcc`)
```bash
gcc -nostdlib -no-pie -s -o xech0 xech0.s
```

### 3. Clang (`clang`)
```bash
clang -nostdlib -no-pie -s -o xech0 xech0.s
```

## Usage

Pass any number of arguments to print them space-delimited to `stdout`:

```bash
./xech0 Hello from bare metal
# Output: Hello from bare metal
```

Invoking `xech0` with no arguments outputs a clean newline:

```bash
./xech0
# Output:
```

## Architecture & Execution Flow

1. **Stack Inspection:** At `_start`, the Linux kernel places `argc` at `[rsp]` and the `argv` pointer array starting at `[rsp + 8]`. `xech0` immediately evaluates `argc`—if fewer than 2 arguments exist (`argc < 2`), it short-circuits directly to printing `\n` and terminating.
2. **Pointer Traversal:** Iterates across `argv[1]` through `argv[argc - 1]` using scaled-index addressing (`[rsp + r12*8]`) while preserving state in callee-saved registers (`r12`, `r13`).
3. **Inline `strlen`:** Scans each null-terminated C-string byte-by-byte (`cmp BYTE PTR [rsi + rdx], 0`) to calculate exact payload lengths dynamically before issuing write syscalls.
4. **Clean Termination:** Exits gracefully with status code `0` via `sys_exit` (`rax = 60`), avoiding segmentation faults from falling off the end of `.text`.

## What Is This? (In Plain English)

When you type a command like `echo hello world` into a Linux terminal, the computer prints `hello world` back to you. Normally, programs rely on huge pre-built software libraries (like the C standard library) to handle reading input, measuring text, and talking to the operating system.

**This project strips away every single layer of abstraction.** There is no C runtime, no helper functions, and no external dependencies—just direct instructions talking straight to the CPU registers and the Linux kernel itself. The result is an ultra-lightweight, standalone native binary built down to the individual byte.

---

## License

This project is under the kforkernel Use License (KUL) v1.0.
For more details, read [LICENSE.md](LICENSE.md).
