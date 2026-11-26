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
| One’s complement (bitwise NOT) |          `0010`           |
|          Bitwise AND           |          `0011`           |
|           Bitwise OR           |          `0100`           |
|       Logical shift left       |          `0101`           |
|      Logical shift right       |          `0110`           |
|     Arithmetic shift right     |          `0111`           |
|            Addition            |          `1000`           |
|            Compare             |          `1001`           |

### Reset State

At startup, the ALU is in a reset state (`rst` → `1`).

When in the reset state, the internal `REG` register is cleared
to `0x00`, ignoring any input data.

At the same time, also the `out_valid`, `zflag` and
`outdata` bits will also be set to `0`.

### Correct Piloting

The ALU is a synchronous circuit, following a **clock signal** `clk`.

To ensure a correct piloting of the ALU, the following workflow
must be followed:

1. The `opcode` and `indata` are provided as inputs
1. The `valid` bit is setted `0` → `1`

The ALU will then process the inputs and produce the output data
**within the next clock cycle** from when the `in_valid` bit was set to `1`.

### NOP operation (0000)

When `opcode == 0000` the ALU will perform a **NOP** (No-OPeration).

On the next cycle the `outdata` will keep the value it had on the
previous cycle, and `valid` will be set to `1`.

### LOAD Operation (0001)

When `opcode == 0001`, the ALU will load the `indata` into the
internal `REG` register, as soon as the input `valid` is set to `1`.

The `ALU` will then output the loaded data, setting the output `valid`
to `1` in the next clock cycle.

### One's Complement Operation (0010)

When `opcode == 0010`, the ALU will compute the **one's complement** of the
`indata`, by flipping all the bits.

### Bitwise AND Operation (0011)

When `opcode == 0011`, the ALU will compute the **bitwise AND** between the
`indata` and the internal `REG` value.

### Bitwise OR Operation (0100)

When `opcode == 0100`, the ALU will compute the **bitwise OR** between the
`indata` and the internal `REG` value.

### Logical Shift Left Operation (0101)

When `opcode == 0101`, the ALU will perform a **logical shift left** on the
`indata`, shifting the bits to the left and adding a `0` as the last significant
bit.

### Logical Shift Right Operation (0110)

When `opcode == 0110`, the ALU will perform a **logical shift right** on the
`indata` shifting the bits to the right and adding a `0` as the most significant
bit.

### Arithmetic Shift Right Operation (0111)

When `opcode == 0111`, the ALU will perform a **arithmetic shift right** on the
`indata` shifting the bits to the right and adding as the most significant
bit the former most significant bit of the `indata` (the sign bit).

### Addition Operation (1000)

When `opcode == 1000`, the ALU will perform an **addition** between the
`indata` and the internal `REG` value.

If the result of the operation is `0x00` the _zero flag_ (`zflag`) will
be set to `1`.

> [!NOTE]
> This operation has been moved from code `0010` to `1000` because this way it was
> easier and more efficient to implement a filter for the `zflag` signal.
>
> In fact, `zflag` has to be evaluated **only** for addition and comparison operation.
> By moving addition to this new code, the condition for the evaluation if `zflag`,
> apart from the actual _zero check_ for addition and comparison, is just a
> verification on the three most significant bits of `op_code`
> (`op_code(3 downto 1) = "100"`) (a single 3 gate `AND` port).
>
> With the old code, it would have been necessary to have three logic ports
> (`op_code == "1001" or op_code == "0010"`) (two four gate AND and a two gate
> `OR` port)
>
> Moreover, I am able to use the same adder circuit for both addition
> and comparison operation, reducing the number of logic gates of the ALU.

### Compare Operation (1001)

When `opcode == 1001`, the ALU will perform a **comparison** between the
`indata` and the internal `REG` value.

This operation will produce on `outdata`:

- `0x00`: if `REG` == `indata`
- `0x01`: if `REG` < `indata`
- `0xFF`: if `REG` > `indata`

If the two operands are equal, also the _zero flag_ (`zflag`) will be set to `1`.
