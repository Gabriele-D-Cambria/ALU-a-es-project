# 8-bit ALU - Electronic Systems Project (A.Y. 2026–2027)

Design, functional verification, and FPGA implementation of a **synchronous,
single-input, accumulator-style 8-bit Arithmetic Logic Unit (ALU)** operating
on two's complement (`c2`) signed integers.

- **Institution:** University of Pisa - Department of Information Engineering
  (_Master's Degree in Computer Engineering_)
- **Author:** Gabriele Domenico Cambria
- **Professors:** Prof. Luca Fanucci, Prof. Pietro Nannipieri, Dott. Tommaso Bocchi
- **Full Report:** [Cambria_Electronics_Systems_ALU_report.pdf](Cambria_Electronics_Systems_ALU_report.pdf)
- **Target Device:** Xilinx Zynq-7010 (`xc7z010clg400-1`, speed grade `-1`) -
  Vivado 2025.2 (`-mode out_of_context`)
- **Clock Constraint:** `125 MHz` (`T_clk = 8.000 ns`)

## Repository Structure

```text
project-ALU/
├── Cambria_Electronics_Systems_ALU_report.pdf   # Full project report
├── src/                                         # VHDL RTL sources (final 9-bit adder version)
│   ├── ALU.vhdl                                 # Top-level 8-bit ALU entity
│   └── REG.vhdl                                 # Parameterized D-FF register with enable & async reset
├── tb/
│   └── ALU_tb.vhdl                              # Self-checking VHDL testbench (27 test vectors)
├── modelsim/                                    # ModelSim / Questa simulation files
│   ├── sim.do                                   # Compilation & simulation script
│   ├── wave.do                                  # Waveform configuration script
│   └── transcript                               # Simulation transcript log
├── vivado/                                      # Vivado 2025.2 project & timing constraints
│   ├── Cambria_672642_ALU.xpr                   # Vivado project file
│   └── Cambria_672642_ALU.srcs/constrs_1/new/   # XDC clock & I/O delay constraints
└── docs/                                        # Specifications, schematics, waveforms & reports
    ├── ALU.pdf                                  # Project specification
    ├── Project-Tips.pdf                         # Project tips
    ├── Report-Guidelines.pdf                    # Report guidelines
    ├── general_schematics/                      # Top-level & RTL block diagrams
    ├── waveforms/                               # Simulation waveform exports (First/Second/Third-wave)
    └── reports/
        ├── master-version/                      # Synthesis/impl reports & schematics (9-bit adder)
        └── 8bit-adder/                          # Alternative 8-bit adder RTL, reports & schematics
```

## Architecture & Interface

The ALU is a synchronous single-input accumulator-style circuit that processes
one operation per clock cycle. It integrates an internal 8-bit operand register
(`i_REG`) loaded via `LOAD` and three output registers (`i_OUT`, `i_ZFLAG`,
`i_VALID`), all instantiated from the parameterized D-Flip-Flop with enable and
active-high asynchronous reset in [src/REG.vhdl](src/REG.vhdl) (synthesized as
Xilinx `FDCE` flip-flops with zero latches).

![ALU RTL General Scheme](docs/general_schematics/RTL-general-scheme.svg)

_Schematics: [ALU_general_schematics.pdf](docs/general_schematics/ALU_general_schematics.pdf) - [RTL-general-scheme.pdf](docs/general_schematics/RTL-general-scheme.pdf) - [RTL-alu-schematic.pdf](docs/reports/master-version/schematics/RTL-alu-schematic.pdf)_

### Ports ([src/ALU.vhdl](src/ALU.vhdl))

| Port        | Direction | VHDL Type                      | Description                                                                                        |
| :---------- | :-------: | :----------------------------- | :------------------------------------------------------------------------------------------------- |
| `clk`       |   `in`    | `std_logic`                    | System clock signal (rising-edge triggered)                                                        |
| `rst`       |   `in`    | `std_logic`                    | Active-high asynchronous reset signal                                                              |
| `op_code`   |   `in`    | `std_logic_vector(3 downto 0)` | 4-bit operation code                                                                               |
| `indata`    |   `in`    | `std_logic_vector(7 downto 0)` | Single 8-bit signed input operand                                                                  |
| `in_valid`  |   `in`    | `std_logic`                    | Asserts that `indata` and `op_code` are valid; sampled on the next rising edge of `clk`            |
| `outdata`   |   `out`   | `std_logic_vector(7 downto 0)` | 8-bit registered operation result                                                                  |
| `zflag`     |   `out`   | `std_logic`                    | Zero flag: `'1'` only when `ADD` produces `0x00` or `CMP` detects equal operands (`'0'` otherwise) |
| `out_valid` |   `out`   | `std_logic`                    | Asserts that the requested operation completed and `outdata` reflects it                           |

### ALU Operations & Opcode Encoding

To simplify flag gating and adder sharing, the `ADD` operation was moved from
specification opcode `0010` to `1000`, shifting `NOT` through `ASR` down by one
position:

| Operation Name                   | Spec. Opcode | Implemented `op_code` | Behavior                                                                                                         |
| :------------------------------- | :----------: | :-------------------: | :--------------------------------------------------------------------------------------------------------------- |
| **NOP** (No Operation)           |    `0000`    |        `0000`         | Preserves `outdata`; sets `out_valid = '1'` and `zflag = '0'` on the next cycle                                  |
| **LOAD**                         |    `0001`    |        `0001`         | Loads `indata` into internal `REG` and outputs it on `outdata`                                                   |
| **NOT** (One's complement)       |    `0011`    |        `0010`         | Bitwise complement of `indata`                                                                                   |
| **AND** (Bitwise AND)            |    `0100`    |        `0011`         | Bitwise AND between `indata` and `REG`                                                                           |
| **OR** (Bitwise OR)              |    `0101`    |        `0100`         | Bitwise OR between `indata` and `REG`                                                                            |
| **LSL** (Logical shift left)     |    `0110`    |        `0101`         | Shifts `indata` left by 1, inserting `0` as LSB                                                                  |
| **LSR** (Logical shift right)    |    `0111`    |        `0110`         | Shifts `indata` right by 1, inserting `0` as MSB                                                                 |
| **ASR** (Arithmetic shift right) |    `1000`    |        `0111`         | Shifts `indata` right by 1, preserving the sign bit (former MSB)                                                 |
| **ADD** (Addition)               |    `0010`    |        `1000`         | Signed addition `indata + REG`; sets `zflag = '1'` if result is `0x00`                                           |
| **CMP** (Compare)                |    `1001`    |        `1001`         | `0x00` (`=`, `zflag = '1'`) if `REG == indata`; `0x01` (`+1`) if `REG < indata`; `0xFF` (`-1`) if `REG > indata` |
| _Invalid / Unused_               |      -       |     `1010`–`1111`     | Holds `REG` and `outdata`; sets `out_valid = '0'` and `zflag = '0'`                                              |

> [!NOTE]
> **Why `ADD` was re-encoded from `0010` to `1000`:**
>
> - `ADD` (`1000`) and `CMP` (`1001`) now share the 3-bit prefix `"100"`:
> - **`zflag` gating:** `op_code(3 downto 1) = "100"` synthesizes as a single
>   3-input AND gate, instead of two 4-input AND gates and a 2-input OR gate
>   (`op_code = "0010" or op_code = "1001"`).
> - **Shared adder/subtractor control:** `op_code(0)` directly selects addition
>   (`'0'`) vs. subtraction (`'1'`) on a single shared adder circuit.

### Reset, Piloting & Register Control

- **Reset State (`rst = '1'`):** Active-high asynchronous reset immediately
  clears `i_REG`, `outdata` (`0x00`), `zflag` (`'0'`), and `out_valid` (`'0'`).
- **Correct Piloting:**
  1. Keep `in_valid = '0'` while setting the desired `op_code` and `indata`.
  2. Assert `in_valid = '1'`; inputs are sampled on the next rising edge of `clk`.
  3. On the following rising edge, the registered outputs (`outdata`, `zflag`,
     `out_valid`) reflect the completed operation (1-cycle latency).
- **Idle (`in_valid = '0'`):** Changes to `op_code` or `indata` do not affect
  `REG` or `outdata`; both `out_valid` and `zflag` are cleared to `'0'`.

|   `op_code`   | Group / Operation                       | `in_valid` | `reg_en` | `outdata_reg_en` |       `zflag_reg_in`        | `valid_reg_in` |
| :-----------: | :-------------------------------------- | :--------: | :------: | :--------------: | :-------------------------: | :------------: |
|    `XXXX`     | Any (idle)                              |    `0`     |   `0`    |       `0`        |             `0`             |      `0`       |
|    `0000`     | `NOP`                                   |    `1`     |   `0`    |       `0`        |             `0`             |      `1`       |
|    `0001`     | `LOAD`                                  |    `1`     |   `1`    |       `1`        |             `0`             |      `1`       |
| `0010`–`0111` | `NOT`, `AND`, `OR`, `LSL`, `LSR`, `ASR` |    `1`     |   `0`    |       `1`        |             `0`             |      `1`       |
| `1000`–`1001` | `ADD` / `CMP`                           |    `1`     |   `0`    |       `1`        | `'1'` if `0x00`, else `'0'` |      `1`       |
| `1010`–`1111` | Invalid                                 |    `1`     |   `0`    |       `0`        |             `0`             |      `0`       |

### Shared Adder Optimization: 9-bit vs. 8-bit

Two single-adder architectures were explored for sharing hardware between `ADD`
and `CMP`:

1. **9-bit Sign-Extended Datapath (selected - [src/ALU.vhdl](src/ALU.vhdl)):**
   Both operands are sign-extended to 9 bits so all sums/differences in
   `[-256, +254]` fit without overflow. `ADD` takes `add_sub_result(7 downto 0)`,
   and `CMP` checks `add_sub_result = 0` and the sign bit `add_sub_result(8)`.
2. **8-bit Datapath (alternative - [docs/reports/8bit-adder/src/8bit-adder-ALU.vhdl](docs/reports/8bit-adder/src/8bit-adder-ALU.vhdl)):**
   Keeps the adder at 8 bits and handles subtraction wrap-around via a Karnaugh-map
   minimized boolean expression:

   `compare_cond = (A₇ ∧ ¬B₇) ∨ (A₇ ∧ S₇) ∨ (¬B₇ ∧ S₇)`

   where `A₇ = indata(7)`, `B₇ = reg_out(7)`, and `S₇ = add_sub_result(7)`.

## Functional Verification

The ALU was verified using the self-checking VHDL testbench
[tb/ALU_tb.vhdl](tb/ALU_tb.vhdl) simulated in **ModelSim / Questa** with an
`8 ns` (`125 MHz`) clock.

- **Methodology:** A reusable `apply_and_check` procedure drives inputs, waits
  until `rising_edge(clk)`, and asserts `outdata`, `zflag`, and `out_valid` `1
ns` later.
- **Coverage:** **27 test vectors** spanning initial reset, `NOP` (hold and
  idle), `LOAD`, bitwise operations (`NOT`, `AND`, `OR`), shifts (`LSL`, `LSR`,
  positive/negative `ASR`), signed `ADD` (positive, negative, zero sum,
  `-128 + (-128)` wrap-around), `CMP` (equal, greater, less, `-128` vs. `+127` overflow
  corners), invalid opcodes (`1010`, `1111`), and mid-operation asynchronous reset.
- **Result:** **100% pass rate (0 assertion errors)** for both the 9-bit and
  8-bit adder implementations.

Simulation artifacts and waveform captures:

- Scripts & log: [modelsim/sim.do](modelsim/sim.do) -
  [modelsim/wave.do](modelsim/wave.do) - [modelsim/transcript](modelsim/transcript)
- Waveforms: [First-wave.pdf](docs/waveforms/First-wave.pdf) (Reset, `LOAD`,
  bitwise, shifts) - [Second-wave.pdf](docs/waveforms/Second-wave.pdf) (Signed
  `ADD`, `CMP`, overflow corners) -
  [Third-wave.pdf](docs/waveforms/Third-wave.pdf) (Invalid opcodes, `NOP`
  hold/idle, async reset)

To re-run the simulation in ModelSim / Questa:

```bash
cd modelsim
vsim -do sim.do
```

## FPGA Synthesis & Implementation Results

Both architectures were synthesized and implemented in **Vivado 2025.2**
targeting a **Xilinx Zynq-7010** (`xc7z010clg400-1`, speed grade `-1`) in
**out-of-context (`-mode out_of_context`)** mode.

- **Constraints:** [ALU_clk_125mhz.xdc](vivado/Cambria_672642_ALU.srcs/constrs_1/new/ALU_clk_125mhz.xdc)
  /
  [ALU_clock_constraint.xdc](vivado/Cambria_672642_ALU.srcs/constrs_1/new/ALU_clock_constraint.xdc),
  primary clock `PL_clk_125` at `T_clk = 8.000 ns` (`125.000 MHz`, 50% duty
  cycle), with `set_input_delay` and `set_output_delay` set to `0.800 ns`
  (`-min`, 10% of `T_clk`) and `1.600 ns` (`-max`, 20% of `T_clk`).
- **Synthesis Status:** 0 warnings, 0 errors, and `check_timing` reported 0
  issues across all checks. Implementation warnings were all benign setup or
  expected OOC warnings (see Chapter 4.1 of [the report](Cambria_Electronics_Systems_ALU_report.pdf)).

### 9-bit vs. 8-bit Adder Comparison

| Parameter                       |  Post-Synth (9-bit)  |  Post-Synth (8-bit)  |    Post-Impl (9-bit)     |  Post-Impl (8-bit)   |
| :------------------------------ | :------------------: | :------------------: | :----------------------: | :------------------: |
| **Slice LUTs**                  |      41 (0.23%)      |      42 (0.24%)      |      **39 (0.22%)**      |      40 (0.23%)      |
| **Slice Registers (`FDCE`)**    |      18 (0.05%)      |      18 (0.05%)      |        18 (0.05%)        |      18 (0.05%)      |
| **Occupied Slices**             |          -           |          -           |        15 (0.34%)        |      13 (0.30%)      |
| **`CARRY4` Primitives**         |      3 (0.07%)       |      2 (0.05%)       |        3 (0.07%)         |      2 (0.05%)       |
| **Critical Path Logic Levels**  |          5           |          5           |            6             |          5           |
| **Data Path Delay (L / R)**     | 3.932 ns (36% / 64%) | 4.318 ns (29% / 71%) | **4.080 ns (36% / 64%)** | 4.703 ns (27% / 73%) |
| **Worst Negative Slack (WNS)**  |       3.419 ns       |       3.033 ns       |       **2.940 ns**       |       2.617 ns       |
| **Worst Hold Slack (WHS)**      |       0.494 ns       |       0.494 ns       |         0.359 ns         |       0.359 ns       |
| **Minimum Period ($T_{\min}$)** |       4.581 ns       |       4.967 ns       |       **5.060 ns**       |       5.383 ns       |
| **Max Frequency ($f_{\max}$)**  |      218.29 MHz      |      201.33 MHz      |      **197.63 MHz**      |      185.77 MHz      |
| **Total On-Chip Power**         |       0.090 W        |       0.090 W        |         0.090 W          |       0.090 W        |

### Design Justification & Key Findings

- **Final Choice - 9-bit Sign-Extended Adder:** Reaches **`f_max = 197.63 MHz`**
  (+58.1% margin over the `125 MHz` target, and **+11.86 MHz faster** than the
  8-bit variant's `185.77 MHz`). It also uses 1 fewer physical Slice LUT (`39`
  vs. `40`, with `0` DSPs and `0` BRAMs) at the cost of 1 extra `CARRY4`
  primitive and 2 extra occupied Slices (`15` vs. `13`).
- **Critical Path (9-bit, post-impl):** `indata[1] → i_ZFLAG/d_out_reg[0]/D`
  (`6` logic levels: `LUT3 → 3× CARRY4 → LUT5 → LUT5`), total data path
  `4.080 ns` (`1.459 ns` logic + `2.621 ns` route). See [IMP-worst-path.pdf](docs/reports/master-version/schematics/IMP-worst-path.pdf).
- **Async Reset Timing:** Recovery slack `5.911 ns`, removal slack `0.810 ns`.
- **Power:** `0.090 W` total on-chip power (medium confidence, dominated by
  static power; dynamic power `< 0.001 W`), estimated junction temperature
  `26.0 °C`.

### Detailed Vivado Reports & Schematics

| Variant                 | Synthesis Reports                                                                                                                                                                                        | Implementation Reports                                                                                                                                                                                                  | Schematics                                                                                                                                                                                                          |
| :---------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| **9-bit adder (final)** | [timing](docs/reports/master-version/synthesis/alu_timing.rpt) - [utilization](docs/reports/master-version/synthesis/alu_utilization.rpt) - [power](docs/reports/master-version/synthesis/alu_power.rpt) | [timing](docs/reports/master-version/implementation/alu_timing.rpt) - [utilization](docs/reports/master-version/implementation/alu_utilization.rpt) - [power](docs/reports/master-version/implementation/alu_power.rpt) | [SYN](docs/reports/master-version/schematics/SYN-alu-schematic.pdf) - [IMP](docs/reports/master-version/schematics/IMP-alu-schematic.pdf) - [worst path](docs/reports/master-version/schematics/IMP-worst-path.pdf) |
| **8-bit adder (alt.)**  | [timing](docs/reports/8bit-adder/synthesis/alu_timing.rpt) - [utilization](docs/reports/8bit-adder/synthesis/alu_utilization.rpt) - [power](docs/reports/8bit-adder/synthesis/alu_power.rpt)             | [timing](docs/reports/8bit-adder/implementation/alu_timing.rpt) - [utilization](docs/reports/8bit-adder/implementation/alu_utilization.rpt) - [power](docs/reports/8bit-adder/implementation/alu_power.rpt)             | [RTL](docs/reports/8bit-adder/schematics/RTL-elaborated-schematic.pdf) - [SYN](docs/reports/8bit-adder/schematics/SYN-alu-schematic.pdf) - [IMP](docs/reports/8bit-adder/schematics/IMP-alu-schematic.pdf)          |

## License

This project's original source code, testbench, scripts, and documentation are
released under the **GNU General Public License v3.0 (GPLv3)** - see
[LICENSE](LICENSE) for the full text.

Third-party course handouts (e.g., `docs/ALU.pdf`, `docs/Project-Tips.pdf`,
`docs/Report-Guidelines.pdf`) and tool-generated files remain the property of
their respective owners.
