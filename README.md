# APB Protocol Layered Testbench (SystemVerilog)

A layered, UVM-style SystemVerilog verification testbench for an **APB (Advanced Peripheral Bus)** slave,
built and verified in **ModelSim (Intel FPGA Starter Edition 2020.1)**. The testbench uses constrained random
stimulus generation and a self-checking scoreboard to verify read/write data integrity across the APB
interface.

## Overview

| | |
|---|---|
| **Protocol** | APB (Advanced Peripheral Bus) |
| **Methodology** | Layered testbench (UVM-style class architecture) |
| **Language** | SystemVerilog |
| **Simulator** | ModelSim — Intel FPGA Starter Edition 2020.1 |
| **Verification style** | Constrained-random stimulus + self-checking scoreboard |
| **Result** | 20 transactions generated, 8 checked reads — **PASS = 8, FAIL = 0** |

## Architecture

The testbench follows a standard layered verification architecture, separating stimulus generation,
protocol-level driving, passive monitoring, and result checking into independent, reusable components:

```
apb_transaction.sv   → randomizable transaction class (write/addr/wdata/rdata)
apb_generator.sv     → generates randomized transaction sequences
apb_driver.sv        → drives transactions onto the APB interface (apb_if)
apb_monitor.sv       → passively observes bus activity, reconstructs transactions
apb_scoreboard.sv    → maintains reference model, checks read data against expected values
apb_environment.sv   → instantiates and connects generator, driver, monitor, scoreboard
apb_if.sv            → SystemVerilog interface defining the APB signal set
apb_slave.sv         → DUT: APB slave register model
top_tb.sv            → top-level testbench, instantiates environment + DUT
```

**Data flow:** `generator` → randomized transactions → `driver` (applies to DUT via `apb_if`) and, in
parallel, `monitor` (observes DUT-side bus activity) → `scoreboard` (compares observed reads against an
internally maintained reference model, updated on every write).

## Compile Order

Compilation must strictly follow class dependency order (each layer builds on the one before it):

```
apb_if.sv → apb_slave.sv → apb_transaction.sv → apb_generator.sv →
apb_driver.sv → apb_monitor.sv → apb_scoreboard.sv → apb_environment.sv → top_tb.sv
```

All class files use include guards (`ifndef`/`define`/`endif`) to prevent duplicate-inclusion compile errors
where files reference one another.

## How to Run (ModelSim)

```tcl
# 1. Open the project
#    File → Open → apb_lab.mpf

# 2. Compile all files (respecting the compile order above)
#    Compile → Compile All

# 3. Start simulation on the top-level testbench
vsim -gui work.top_tb

# 4. Add waves and run
add wave -r /*
run -all
```

## Simulation Result

```
9 compiles, 0 failed with no errors.
...
=====================================
SCOREBOARD FINAL REPORT: PASS=8  FAIL=0
=====================================
SIMULATION FINISHED
=====================================
```

The generator produced 20 randomized write/read transactions across multiple addresses; the driver applied
them to the APB slave, the monitor captured bus-level activity, and the scoreboard verified every read
returned the correct previously-written value — **all 8 read-checks passed with zero mismatches.**

## Screenshots

![Project Window](screenshots/project%20window.png)
*ModelSim project view — all files compiled successfully (green checkmarks), compile order 0–8 matching the dependency chain above.*

![Transcript Window](screenshots/transcript%20window.png)
*Full compile + simulation transcript — 9/9 successful compiles, generator/driver/monitor/scoreboard activity log, and the final PASS=8, FAIL=0 scoreboard report.*

![Waveform](screenshots/wave.png)
*Waveform view of the APB bus signals during simulation, showing write and read transactions across the generated address/data sequence.*

## Key Concepts Demonstrated

- Layered/UVM-style testbench architecture in SystemVerilog (transaction, generator, driver, monitor, scoreboard, environment)
- SystemVerilog interfaces (`apb_if`) for clean DUT-to-testbench signal connectivity
- Constrained-random stimulus generation for functional coverage
- Self-checking verification via a scoreboard with an internal reference model
- Include-guard discipline (`ifndef`/`define`/`endif`) across interdependent class files
- APB protocol semantics: address/data phases, write vs. read handling, slave response checking
