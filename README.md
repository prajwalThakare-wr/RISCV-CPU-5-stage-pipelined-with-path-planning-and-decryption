# RISC-V 5-Stage Pipelined CPU with Path Planning and Decryption

## Overview

This project implements a 5-stage pipelined RISC-V processor using Verilog HDL, integrated with an Embedded C-based Path Planner and Decryption algorithm.

The processor executes encrypted and non-encrypted navigation commands, decrypts input instructions, calculates the required path, and generates message and navigation outputs.

## Features

- 5-stage pipelined RISC-V CPU architecture.
- Hazard detection and pipeline control.
- Data forwarding and dependency handling.
- Encrypted navigation instruction decryption.
- Path planning and node generation.
- Message extraction and storage.
- Data memory read/write operations.
- CPU reset and multiple execution support.
- Automated simulation and verification.

## Technologies Used

- Verilog HDL
- Embedded C
- RISC-V ISA
- Intel Quartus Prime
- ModelSim
- Ubuntu / WSL
- Git and GitHub

## Project Structure

```text
task3b_pl_riscv_cpu/
│
├── code/
│   ├── components/
│   │   ├── datapath.v
│   │   ├── main_decoder.v
│   │   ├── hazard_unit.v
│   │   └── pipeline registers
│   │
│   ├── c_programs/
│   │   ├── Path_Planner_Dec.c
│   │   ├── generatehex.sh
│   │   ├── encrypt.sh
│   │   └── test.sh
│   │
│   ├── riscv_cpu.v
│   ├── data_mem.v
│   ├── instr_mem.v
│   └── program.hex
│
├── .test/
│   └── tb.v
│
├── pl_riscv_cpu.qpf
└── pl_riscv_cpu.qsf
```

## How to Run

### 1. Generate the Program

Navigate to the C programs directory:

```bash
cd code/c_programs
```

Generate the RISC-V machine code:

```bash
bash generatehex.sh Path_Planner_Dec.c
```

### 2. Open the Quartus Project

1. Open `pl_riscv_cpu.qpf` in Intel Quartus Prime.
2. Run Analysis and Synthesis.
3. Open ModelSim through RTL Simulation.

### 3. Run Simulation

Execute the `tb` testbench in ModelSim.

The testbench verifies:
- Correct decryption and message output.
- Generated path and node sequence.
- Next-run navigation inputs.
- CPU completion flag.
- CPU reset and restart functionality.

A successful simulation displays:

```text
No errors encountered, congratulations!
```

## Objective

The objective of this project is to combine pipelined processor architecture, embedded software, encrypted instruction processing, and path-planning algorithms into a functional RISC-V-based system.

## Author

**Prajwal Thakare**

