# Overlapping 1011 Sequence Detector (Moore & Mealy FSMs)

Synthesizable **Verilog-2001** implementations of an overlapping **`1011`** sequence detector in both **Moore** and **Mealy** architectures, verified side-by-side in a unified self-checking testbench using **AMD Vivado Simulator v2025.2**.

## Directory Structure

    seq_det/
    ├── rtl/
    │   ├── seq_det_moore.v   # 5-state Moore FSM (3-bit encoding)
    │   └── seq_det_mealy.v   # 4-state Mealy FSM (2-bit encoding)
    ├── tb/
    │   └── seq_det_tb.v      # Unified self-checking testbench (10,000 random cycles)
    ├── docs/
    │   └── waveform.png      # Vivado simulation waveform (Moore vs. Mealy)
    └── README.md

## Port Interface (Both Modules)
| Port  | Direction | Width | Description |
|-------|-----------|-------|-------------|
| `clk` | Input     | 1     | Rising-edge clock |
| `rst` | Input     | 1     | Synchronous active-high reset |
| `in`  | Input     | 1     | Serial input bit stream |
| `out` | Output    | 1     | Asserted high when `1011` is detected (overlapping) |

## Moore vs. Mealy Comparison
| Property | `seq_det_moore` | `seq_det_mealy` |
|----------|-----------------|-----------------|
| States | 5 (`S0`–`S4`, 3-bit) | 4 (`S0`–`S3`, 2-bit) |
| Output logic | `assign out = (state == S4);` | `assign out = (state == S3 && in);` |
| Detection latency | 1 clock cycle after final `1` | Same cycle as final `1` (combinational) |
| Output glitch immunity | Glitch-free (depends only on state FFs) | Can glitch if `in` changes mid-cycle |

### State Transition Tables
**Moore (`seq_det_moore.v`)**
| Current State | Matched Prefix | `in = 0` | `in = 1` | `out` |
|---------------|----------------|----------|----------|-------|
| `S0` | none | `S0` | `S1` | `0` |
| `S1` | `1` | `S2` | `S1` | `0` |
| `S2` | `10` | `S0` | `S3` | `0` |
| `S3` | `101` | `S2` | `S4` | `0` |
| `S4` | `1011` | `S2` | `S1` | `1` |

**Mealy (`seq_det_mealy.v`)**
| Current State | Matched Prefix | `in = 0` (`next / out`) | `in = 1` (`next / out`) |
|---------------|----------------|-------------------------|-------------------------|
| `S0` | none | `S0 / 0` | `S1 / 0` |
| `S1` | `1` | `S2 / 0` | `S1 / 0` |
| `S2` | `10` | `S0 / 0` | `S3 / 0` |
| `S3` | `101` | `S2 / 0` | `S1 / 1` |

## Verification Strategy & Results
- **Independent Reference Model:** 4-bit shift register (`history`) tracking the last four serial inputs—completely independent of the FSM state encoding.
- **Directed Tests:** Overlapping `1011011`, back-to-back overlaps, false-start recovery (`101011`), and mid-sequence synchronous reset.
- **Randomized Stress Test:** 10,000 cycles using Verilog-2001 `$random` with randomized serial bits and ~2% reset injection.
  - Result: **`PASS: 0 errors (Moore + Mealy verified over 10,000 random cycles)`**
- **Bug Injection:** Temporarily broke the Moore `S4` overlap transition (`in == 0` routed to `S0` instead of `S2`). The testbench caught **65 errors** across directed and random cycles (and exposed a Vivado `.v` `$urandom` bit-pattern quirk before switching to `$random`), then returned to `PASS: 0 errors` after reverting.

## Simulation Waveform
Notice `out_mealy` asserting **1 clock cycle ahead** of `out_moore` on every overlapping `1011` (`history = 4'hb`), and the synchronous `rst` at `250 ns` clearing `history` mid-sequence.

[docs/waveform.png]
