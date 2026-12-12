# Parameterized Bidirectional Shift Register (Verilog)

Synchronous bidirectional shift register (`WIDTH = 8` default) with active-high synchronous reset, parallel load, count/shift enable, and serial output.

## Ports

| Signal | Dir | Description |
| :--- | :--- | :--- |
| `clk` | in | Clock (rising-edge triggered) |
| `rst` | in | Synchronous reset, active high |
| `load`, `load_val` | in | Parallel load enable and value |
| `en` | in | Shift enable (`0` = hold) |
| `dir` | in | Direction (`0` = shift left, `1` = shift right) |
| `serial_in` | in | Serial bit shifted in (`q[0]` on left shift, `q[WIDTH-1]` on right shift) |
| `q` | out | Current `WIDTH`-bit register value |
| `serial_out` | out | Bit shifting out next (`q[WIDTH-1]` on left shift, `q[0]` on right shift) |

**Priority:** `rst` > `load` > `en`.

## Verification (`Vivado xsim`)
- **Result:** Self-checking testbench (`tb/shift_reg_tb.v`) with an independent bit-by-bit loop reference model (`exp`), negative-edge stimulus/checking for both `q` and `serial_out`, directed tests (left shift pattern `1,0,1,1`, parallel load `8'hA5`, right shift out, hold, reset) + **10,000 random cycles: 0 mismatches (`PASS`)**.
- **Bug injection:** Swapped left/right shift expressions in `rtl/shift_reg.v` → testbench caught **7,132 mismatches (`FAIL`)**; reverted → **0 mismatches (`PASS`)**.

## Waveform
[docs/waveform.png]
