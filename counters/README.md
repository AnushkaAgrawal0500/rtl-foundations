# Parameterized Up/Down Counter (Verilog)

Synchronous up/down counter (`WIDTH = 8` default) with active-high synchronous reset, parallel load, and count enable.
## Ports

| Signal | Dir | Description |
| :--- | :--- | :--- |
| `clk` | in | Clock (rising-edge triggered) |
| `rst` | in | Synchronous reset, active high |
| `load`, `load_val` | in | Parallel load enable and value |
| `en` | in | Count enable (`0` = hold) |
| `up_down` | in | Direction (`1` = up, `0` = down) |
| `count` | out | Current `WIDTH`-bit count |

**Priority:** `rst` > `load` > `en`. Wraps around automatically at both ends (`FF -> 00` and `00 -> FF`).

## Verification (`Vivado xsim`)
- **Result:** Self-checking testbench (`tb/Counter_tb.v`) with a clocked reference model (`exp`), negative-edge stimulus/checking, directed tests (up/down wrap, load, hold, `load` vs `en`, `rst` vs `load`) + **10,000 random cycles: 0 mismatches (`PASS`)**.
- **Bug injection:** Swapped `load` and `en` priority in `rtl/Counter.v` → testbench caught **3,556 mismatches (`FAIL`)**; reverted → **0 mismatches (`PASS`)**.

## Waveform
[docs/waveform.png]
