# xech0
Pure x86-64 Linux assembly implementation of echo with zero libraries or C runtime. Starts at _start, walks argv pointers directly from rsp, measures null-terminated strings byte-by-byte at runtime, and talks straight to the Linux kernel via sys_write and sys_exit using PIE-safe RIP-relative addressing.
