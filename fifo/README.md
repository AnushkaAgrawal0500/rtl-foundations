# Parameterized Synchronous FIFO (`sync_fifo`)

Synthesizable **Verilog-2001** circular-buffer synchronous FIFO with parameterized data width (`WIDTH`) and depth (`DEPTH`), verified in **AMD Vivado Simulator v2025.2** with a self-checking golden-queue testbench, functional coverage counters, and bug injection.

## Directory Structure

    fifo/
    ├── rtl/
    │   └── fifo_proj.v       # Parameterized sync_fifo RTL (WIDTH=8, DEPTH=16 default)
    ├── tb/
    │   └── fifo_syn_tb.v     # Self-checking TB (directed + 10,000 phased random cycles)
    ├── docs/
    │   └── waveform.png      # Vivado simulation waveform
    └── README.md

## Parameters & Port Interface
| Name | Type | Default / Width | Description |
|------|------|-----------------|-------------|
| `WIDTH` | Parameter | `8` | Bit width of each stored word |
| `DEPTH` | Parameter | `16` | Number of entries (tested at `DEPTH=8` in TB) |
| `clk` | Input | 1 | Rising-edge clock |
| `rst` | Input | 1 | Synchronous active-high reset |
| `wr_en` | Input | 1 | Write enable (ignored when `full = 1`) |
| `wr_data` | Input | `[WIDTH-1:0]` | Input word to store |
| `rd_en` | Input | 1 | Read enable (ignored when `empty = 1`) |
| `rd_data` | Output (`reg`) | `[WIDTH-1:0]` | Registered output word (**1-cycle read latency**) |
| `full` | Output | 1 | Asserted when `count == DEPTH` |
| `empty` | Output | 1 | Asserted when `count == 0` |

## Architecture & Timing Notes
- **Circular Buffer:** `mem[0:DEPTH-1]` indexed by `AW = $clog2(DEPTH)`-bit pointers `wptr` and `rptr` with explicit wrap-around (`DEPTH-1 -> 0`), supporting any depth (not restricted to powers of two).
- **Unambiguous Flags:** An `(AW+1)`-bit `count` register resolves pointer-equality ambiguity between `empty` (`count == 0`) and `full` (`count == DEPTH`).
- **Safety Gates:** `do_wr = wr_en && !full` and `do_rd = rd_en && !empty` protect unread data on overflow writes and keep state clean on underflow reads.
- **1-Cycle Read Latency:** `rd_data` is registered on `posedge clk`, so asserting `rd_en` in cycle `N` produces the oldest stored word on `rd_data` in cycle `N+1`.

## Verification Strategy & Results
- **Independent Golden Model:** Non-wrapping flat array `ref_q` with `head` and `tail` indices (`ref_count = tail - head`), completely independent of the DUT's circular pointers.
- **Directed Corner Cases:** Reset, fill to `full` + ignored overflow write (`0xFF`), simultaneous R/W at `full`, simultaneous R/W in the middle, pointer wrap-around, drain to `empty` + ignored underflow read, simultaneous R/W at `empty`, and mid-data synchronous reset.
- **Phased Randomized Stress Test:** 10,000 cycles alternating every 500 cycles between write-heavy (75% write / 25% read) and read-heavy (25% write / 75% read) phases with ~1% reset injection, plus a continuous `!(full && empty)` invariant check.
  - Result: **`PASS: 0 errors`**
  - **Functional Coverage:** `wr_full = 2,116` | `rd_empty = 2,442` | `rw_full = 536` | `rw_empty = 633`
- **Bug Injection:** Temporarily removed the `!full` guard (`wire do_wr = wr_en;`). The testbench immediately caught **2,387 errors**, then returned to `PASS: 0 errors` after reverting.

## Simulation Waveform
Shows synchronous reset, filling `a0..a7` until `full` asserts at `105 ns`, blocking the overflow write `ff`, and returning `a0` on the next clock edge after `rd_en` with `errors = 0`.

[docs/waveform.png]
