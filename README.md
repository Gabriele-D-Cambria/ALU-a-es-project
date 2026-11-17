# ALU - An Electronic Systems Project A.Y. 2026-2027

This projects explores the design and implementation of an **8-bit Arithmetic
Logic Unit (ALU)**.

This repository is structured as follow:

```bash
ALU/
├── docs/               # Specifications and documentation
├── modelsim/           # ModelSim simulation files
├── vivado/             # Vivado project files
├── src/                # Source code for the ALU design
└── tb/                 # Testbench files for simulation
```

## ALU Operations

The designed ALU supports the following operations:

|         Operation Name         | Operation Code (`opcode`) |
| :----------------------------: | :-----------------------: |
|              NOP               |          `0000`           |
|              Load              |          `0001`           |
|            Addition            |          `0010`           |
| One’s complement (bitwise NOT) |          `0011`           |
|          Bitwise AND           |          `0100`           |
|           Bitwise OR           |          `0101`           |
|       Logical shift left       |          `0110`           |
|      Logical shift right       |          `0111`           |
|     Arithmetic shift right     |          `1000`           |
|            Compare             |          `1001`           |

### Reset State

At startup, the ALU is in a reset state (`rst` → `0`).

When in the reset state, the internal `REG` register is cleared
to `0x00`, ignoring any input data.

At the same time, the valid bit will be set to `0` as well,
indicating that the output data is not valid.

### Correct Piloting

The ALU is a synchronous circuit, following a **clock signal** `clk`.

To ensure a correct piloting of the ALU, the following workflow
must be followed:

1. The `opcode` and `indata` are provided as inputs
1. The `valid` bit is setted `0` → `1`

The ALU will then process the inputs and produce the output data
**within the next clock cycle** from when the `valid` bit was set to `1`.

### LOAD Operation

When `opcode == 0001`, the ALU will load the `indata` into the
internal `REG` register, as soon as the input `valid` is set to `1`.

The `ALU` will then output the loaded data, setting the output `valid`
to `1`.
