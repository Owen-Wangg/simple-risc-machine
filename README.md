# Simple RISC Machine

A 16-bit multicycle RISC CPU written in Verilog/SystemVerilog and synthesized for the DE1-SoC
(Cyclone V) FPGA. It has eight general-purpose registers, a single-bit shifter, an ALU with N/V/Z
status flags, instruction fetch from on-chip RAM, and **memory-mapped I/O** for the board's
switches and LEDs. An assembler (`sas`) turns assembly into memory images the CPU can run.

<p align="center">
  <img src="docs/images/figure.png" width="85%" alt="Multicycle CPU datapath and control">
  <br><em>Multicycle datapath and controller</em>
</p>

## Contents

- [Architecture](#architecture)
- [Instruction Set](#instruction-set)
- [Memory Map](#memory-map)
- [Repository Layout](#repository-layout)
- [Building for the DE1-SoC](#building-for-the-de1-soc)
- [Simulation](#simulation)
- [Writing Programs](#writing-programs)

## Architecture

| Module | File | Role |
| --- | --- | --- |
| `lab7_top` | [`lab7_top.sv`](lab7_top.sv) | Board top level: CPU, 256 × 16 RAM, LED register, switch input, address decode |
| `cpu` | [`cpu.sv`](cpu.sv) | Instruction register, program counter, data address register, and the wiring between the blocks below |
| `controller` | [`controller.sv`](controller.sv) | Multicycle FSM: reset → fetch (`IF1`, `IF2`) → `UPDATEPC` → decode → execute states |
| `instruction_decoder` | [`instruction_decoder.sv`](instruction_decoder.sv) | Splits out opcode, ALU op, shift, and register fields; sign-extends `imm5` and `imm8` |
| `datapath` | [`datapath.sv`](datapath.sv) | Register file, A/B/C pipeline registers, shifter, ALU, status register, write-back mux |
| `regfile` | [`regfile.sv`](regfile.sv) | 8 × 16-bit registers (`R0`-`R7`), one read port and one write port |
| `shifter` | [`shifter.sv`](shifter.sv) | No shift, `LSL #1`, `LSR #1`, `ASR #1` |
| `ALU` | [`alu.sv`](alu.sv) | `ADD`, `SUB` (used by `CMP`), `AND`, `NOT`; outputs Z, N, V |

### Execution flow

Each instruction takes several cycles:

1. **`IF1` / `IF2`**: drive the PC onto the memory address bus, read the instruction, and latch it into the IR.
2. **`UPDATEPC`**: `PC ← PC + 1`.
3. **`DECODE`**: branch to the execute sequence for the opcode.
4. **Execute**: load operands into A and B, compute into C, then write back to the register file
   or memory. For example, `ADD` takes four states and `LDR`/`STR` take five.

The write-back mux (`vsel`) picks between the ALU result, the sign-extended immediate, the
PC, and data read from memory.

## Instruction Set

<p align="center">
  <img src="docs/images/table.png" width="85%" alt="Instruction encoding table">
</p>

All instructions are 16 bits wide: `opcode[15:13] | op[12:11] | Rn[10:8] | Rd[7:5] | sh[4:3] | Rm[2:0]`.

| Instruction | Encoding (`opcode op`) | Operation |
| --- | --- | --- |
| `MOV Rn, #imm8` | `110 10` | `Rn ← sx(imm8)` |
| `MOV Rd, Rm{, sh}` | `110 00` | `Rd ← sh(Rm)` |
| `ADD Rd, Rn, Rm{, sh}` | `101 00` | `Rd ← Rn + sh(Rm)` |
| `CMP Rn, Rm{, sh}` | `101 01` | `status ← flags(Rn − sh(Rm))` |
| `AND Rd, Rn, Rm{, sh}` | `101 10` | `Rd ← Rn & sh(Rm)` |
| `MVN Rd, Rm{, sh}` | `101 11` | `Rd ← ~sh(Rm)` |
| `LDR Rd, [Rn{, #imm5}]` | `011 00` | `Rd ← M[Rn + sx(imm5)]` |
| `STR Rd, [Rn{, #imm5}]` | `100 00` | `M[Rn + sx(imm5)] ← Rd` |
| `HALT` | `111 00` | Stop until reset |

`sh` is the shift field: `00` none, `01` LSL #1, `10` LSR #1, `11` ASR #1.

## Memory Map

| Address | Device | Access |
| --- | --- | --- |
| `0x000`-`0x0FF` | 256 × 16-bit RAM, initialized from `data.txt` | Read / Write |
| `0x100` | Red LEDs `LEDR[7:0]` | Write |
| `0x140` | Slide switches `SW[7:0]` | Read |

Address bit 8 selects between RAM and I/O. RAM drives the shared read bus through a
tri-state buffer, so only the selected device drives it.

### Board I/O

| Signal | Function |
| --- | --- |
| `KEY0` | Clock (press to step one cycle) |
| `KEY1` | Reset |
| `SW[7:0]` | Input read at `0x140` |
| `LEDR[7:0]` | Output written at `0x100` |
| `HEX4`-`HEX0` | Shows `LAb 7` |

## Repository Layout

```
.
├── lab7_top.sv               board top level and RAM
├── cpu.sv                    CPU (IR, PC, address register)
├── controller.sv             multicycle control FSM
├── instruction_decoder.sv
├── datapath.sv, regfile.sv, alu.sv, shifter.sv
├── cpu_tb.sv, datapath_tb.sv, lab7_tb.sv   testbenches
├── lab7_autograder_check.sv  interface compatibility check
├── data.txt                  RAM image loaded at power-up
├── assembler/                sas assembler source and example program
├── waves/                    ModelSim waveform setups
├── lab7.qpf, lab7_top.qsf    Quartus project
├── DE1_SoC.qsf               DE1-SoC pin assignments
└── docs/                     figures and original course notes
```

## Building for the DE1-SoC

**Requirements:** Intel Quartus Prime Lite with Cyclone V support.

1. Open `lab7.qpf` in Quartus.
2. Compile with **Processing → Start Compilation**.
3. Program the board with `output_files/lab7_top.sof`.
4. Press `KEY1` to reset, then press `KEY0` to step through the program. With the default
   `data.txt`, the CPU reads `SW[7:0]`, shifts the value left by one, and shows the result on `LEDR[7:0]`.

## Simulation

The project includes a ModelSim project (`lab7.mpf`) and three testbenches:

| Testbench | Scope |
| --- | --- |
| `datapath_tb.sv` | Register file, shifter, ALU, and status flags |
| `cpu_tb.sv` | Runs each instruction type through the CPU and checks register contents |
| `lab7_tb.sv` | Full system: checks the RAM image, runs the program, and checks memory-mapped I/O |

```tcl
vlib work
vlog *.sv
vsim work.lab7_my_tb
do waves/mywave.do
run -all
```

## Writing Programs

Build the assembler (requires `gcc`, `flex`, and `bison`; on Windows, use Cygwin):

```bash
cd assembler
make
./sas test.s        # produces a memory image
```

Copy the output into `data.txt` and recompile or re-simulate. Example program
([`assembler/test.s`](assembler/test.s)):

```asm
MOV R0, SW_BASE
LDR R0, [R0]          // R0 = 0x140
LDR R2, [R0]          // R2 = SW[7:0]
MOV R3, R2, LSL #1    // R3 = 2 * R2
MOV R1, LEDR_BASE
LDR R1, [R1]          // R1 = 0x100
STR R3, [R1]          // LEDR = R3
HALT
SW_BASE:
.word 0x0140
LEDR_BASE:
.word 0x0100
```
