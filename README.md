# x86-64 Assembly Lab Assignments

Welcome to my repository for the CSE1400 Computer Organization lab course at Delft University of Technology (TU Delft). This project focuses on implementation details across low-level architecture design, memory manipulation, and hardware-software optimization using x86-64 assembly language.

## 🛠️ Development Environment
All programs are assembled, compiled, and debugged inside a Linux environment using the following tools:
* **Architecture:** x86-64 Intel/AMD
* **Environment:** Ubuntu via Windows Subsystem for Linux (WSL)
* **Assembler/Compiler:** GCC (GNU Compiler Collection v12) & NASM
* **Debugger:** GDB (GNU Debugger)

---

## 📂 Repository Structure & Completed Assignments

### 🔹 Mandatory Labs
* **Assignment 1: Powers (`power.s`)**
  An introduction to standard I/O implementation, printing program metadata using the official calling conventions, and building iterative exponentiation arithmetic loops.
* **Assignment 2: Recursion (`factorial.s`)**
  A strict application of assembly stack frames. Implements a deeply recursive algorithm to calculate the factorial ($n!$) of a non-negative user-input integer.
* **Assignment 3: Memory (`decoder.s`)**
  An exercise in custom pointer arithmetic and data structure traversal. Parses sequential 8-byte arbitrary structured memory blocks containing ASCII data, printing frequencies, and dynamic jumps to decode encrypted secret text.

### 🌟 Completed Bonus Extensions
Out of the elective tracks, this repository contains fully validated implementations for the following bonus assignments:

* **Assignment 4: A Colourful Discovery (`4.1`)** - *150 points*
  Explores terminal manipulation techniques via low-level configuration sequences. Focuses on changing character formatting variables and creating multi-colored blinking text outputs.
* **Assignment 6: Hashing Function (`4.3`)** - *250 points*
  Implements a low-overhead hashing algorithm in assembly to compute deterministic check-values from raw blocks of input data.
* **Assignment 8: Simplified printf Function (`4.5`)** - *500 points*
  A custom from-scratch execution of a dynamic, variable-argument string formatter (`my_printf`) driven purely by Linux system calls (`sys_write`), omitting standard C library hooks. Handles explicit token parsers for signed/unsigned decimals (`%d`, `%u`), null-terminated strings (`%s`), and escaped percentages (`%%`).
* **Assignment 9: Implement "diff" in Assembly (`4.6`)** - *500 points*
  A programmatic file-comparison utility that reads two discrete text buffers via raw system I/O, isolates textual mutations, and flags discrepancies line-by-line.
* **Assignment 11: Branch Prediction (`4.8`)** - *600 points*
  A hardware optimization task modeling a dynamic branch predictor. Couples custom prediction routines (`predict_branch` and `actual_branch`) with a mock environment interpreter to dynamically evaluate code behavior (e.g., Towers of Hanoi / Mandelbrot Set execution branches) and adjust branching paths to prevent instruction pipeline stalling.

---

## 🚀 How to Build and Run

### 🛠️ Standard Assembly Compilation (Labs 1-3, 4, 6, 9, 11)
To assemble, link, and run standard subroutines under standard x86-64 specifications, use:
```bash
# 1. Compile the assembly file into a machine object file
gcc -no-pie -g -o build_target source_file.s

# 2. Run the executable binary
./build_target

# 3. Debug via GDB if encountering Segfaults
gdb ./build_target