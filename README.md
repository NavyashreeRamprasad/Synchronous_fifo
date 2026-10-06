# Synchronous FIFO (Verilog)

A parameterizable, single-clock synchronous FIFO written in Verilog, with a directed, plusarg-driven testbench and a ModelSim run script.

## Files

| File | Description |
|------|-------------|
| `fifo_design.v` | RTL for the `syn_fifo` module |
| `fifo_tb.v` | Testbench (`tb`); `` `include ``s the design, so only this file needs compiling |
| `runfifo.do` | ModelSim/Questa script: creates the library, compiles, simulates, adds waves, runs |
| `syn_fifo.log` | Transcript from past simulation runs (ModelSim Intel FPGA Edition 2020.1) |

## Design overview

**Module:** `syn_fifo`

### Parameters

| Parameter | Default | Description |
|-----------|---------|-------------|
| `DEPTH` | 16 | Number of entries |
| `WIDTH` | 32 | Data width in bits |
| `PTR_WIDTH` | `$clog2(DEPTH)` | Read/write pointer width |

### Ports

| Port | Dir | Width | Description |
|------|-----|-------|-------------|
| `clk` | in | 1 | Clock, rising-edge active |
| `rst` | in | 1 | Synchronous, active-high reset |
| `wr_en` | in | 1 | Write enable |
| `rd_en` | in | 1 | Read enable |
| `wdata` | in | `WIDTH` | Write data |
| `rdata` | out | `WIDTH` | Read data (registered, updates on a successful read) |
| `full` | out | 1 | FIFO is full |
| `empty` | out | 1 | FIFO is empty |
| `overflow` | out | 1 | Pulses when a write is attempted while full |
| `underflow` | out | 1 | Pulses when a read is attempted while empty |

### How it works

- **Storage:** a `DEPTH x WIDTH` register array.
- **Pointers:** separate `wr_ptr` and `rd_ptr`, each with a wrap-around toggle bit (`wr_toggle`, `rd_toggle`) that flips when the pointer wraps from `DEPTH-1` to 0.
- **Status flags** (combinational, derived from pointers):
  - `empty` when pointers are equal and toggle bits match
  - `full` when pointers are equal and toggle bits differ
- **Error flags:** `overflow` and `underflow` are cleared every cycle and set for one cycle when a write to a full FIFO or a read from an empty FIFO is attempted. The offending operation is ignored.
- **Reset:** clears all pointers, toggles, flags, `rdata` and the memory contents. After reset `empty=1`, `full=0`.
- **Simultaneous read and write** in the same cycle are both serviced (subject to full/empty).

## Testbench

`fifo_tb.v` instantiates the DUT with `DEPTH=16`, `WIDTH=32`, generates a clock with a 10 time-unit period (`always #5`), and selects a scenario at run time with the `+testcase=<NAME>` plusarg. It terminates at `#10000`.

Write data is random in the range 10–100 (`$urandom_range(10,100)`). The `write` and `read` tasks each drive the enable for one clock cycle per item.

### Test cases

| `+testcase=` | Stimulus | What to observe |
|--------------|----------|-----------------|
| `RESET` | Applies reset | Flags and pointers at reset values |
| `FULL` | `DEPTH` writes | `full` asserts |
| `EMPTY` | `DEPTH` writes, then `DEPTH` reads | `full` then `empty` assert |
| `OVERFLOW` | `DEPTH + 1` writes | `overflow` pulses on the last write |
| `UNDERFLOW` | `DEPTH` writes, then `DEPTH + 1` reads | `underflow` pulses on the last read |
| `CONCURRENT` | Write thread and read thread in a `fork`/`join`; the reader waits for `empty == 0` | Simultaneous read/write behavior |

If no plusarg (or an unknown value) is given, the testbench prints `Input not provided by user` / `NO TESTCASE PASSED`.

> The testbench is waveform-driven: there is no self-checking scoreboard or automatic pass/fail. Inspect the waves (or add checks) to verify behavior.

## Running the simulation

Requires ModelSim / Questa (the included log was produced with ModelSim Intel FPGA Edition 2020.1).

**Using the script** (from the ModelSim console, in the project directory):

```tcl
do runfifo.do
```

This runs:

```tcl
vlib work
vlog fifo_tb.v
vsim -novopt -suppress 12110 tb -l syn_fifo.log +testcase=CONCURRENT
add wave sim:/tb/*
run -all
```

Edit the `+testcase=` value in `runfifo.do` to choose a different scenario.

**From the command line** (batch mode):

```sh
vlib work
vlog fifo_tb.v
vsim -c tb +testcase=FULL -do "add wave -r /tb/*; run -all; quit"
```

## Notes and troubleshooting

- `-novopt` is deprecated in recent ModelSim releases and produces warning `vsim-8891`; it has no effect and can be removed from `runfifo.do`.
- Earlier runs in `syn_fifo.log` show garbled testcase names (for example `NO TESTCASE PASSED`) caused by stray characters in the typed `vsim` command. When this appears, re-run via `do runfifo.do` rather than retyping the command.
- The design uses blocking assignments inside a clocked `always` block and a separate combinational block for `full`/`empty`. This simulates correctly here, but for synthesis or tighter simulation/RTL matching you may prefer non-blocking assignments for registers.
- `DEPTH` should be a power of two (the default of 16 is).

## Possible improvements

- Add a self-checking scoreboard (reference queue compared against `rdata`).
- Add randomized, back-to-back and mixed read/write stress tests.
- Add assertions for flag correctness and a coverage summary.
