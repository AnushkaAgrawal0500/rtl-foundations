A parameterized, latch-free combinational ALU (`WIDTH = 8` default) verified in Vivado `xsim` with a self-checking testbench.
## Operations (`op[2:0]`)

| Opcode | Op | Operation | `carry` | `overflow` |
| :--- | :--- | :--- | :--- | :--- |
| `3'b000` | `ADD` | `a + b` | Adder carry-out | Same-sign inputs, result sign flips |
| `3'b001` | `SUB` | `a - b` (`a + ~b + 1`) | `1` = no borrow (`a >= b` unsigned), `0` = borrow | Diff-sign inputs, result sign != `a` sign |
| `3'b010` | `AND` | `a & b` | `0` | `0` |
| `3'b011` | `OR` | `a \| b` | `0` | `0` |
| `3'b100` | `XOR` | `a ^ b` | `0` | `0` |
| `3'b101` | `SLL` | `a << b[$clog2(WIDTH)-1:0]` | `0` | `0` |
| `3'b110` | `SRL` | `a >> b[$clog2(WIDTH)-1:0]` | `0` | `0` |
| `3'b111` | `SLT` | Unsigned `(a < b) ? 1 : 0` | `0` | `0` |

- **`zero`**: `1` when `result == 0`
- **`negative`**: `result[WIDTH-1]` (MSB)

## Subtract Carry Convention
Subtraction is implemented via two's-complement addition (`{1'b0, a} + {1'b0, ~b} + 1`). Under this convention, **`carry = 1` indicates no borrow (`a >= b` unsigned)** and **`carry = 0` indicates a borrow (`a < b` unsigned)**.

## Verification (`Vivado xsim`)
- **Result:** 10 directed corner cases + **10,000 random vectors, 0 mismatches** (`$finish` at `100,100 ns`).
- **Directed corner cases:** `127+1` (`V=1, C=0`), `-1+-1` (`V=0, C=1`), `-128+-1` (`V=1, C=1`), `100+(-50)` (`V=0, C=1`), `127-(-1)` (`V=1`), zero result (`Z=1`), shift by 0, and unsigned `SLT`.
- **Bug injection check:** Inverted `ADD` carry (`~add_sum[WIDTH]`) → testbench caught **1,384 mismatches** (`FAIL`); reverted fix → **0 mismatches** (`PASS`).

## Waveform (Directed Corner Cases + Random Start)
[sim/waveform.png]
