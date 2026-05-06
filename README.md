# 16-bit ALU — Full Custom ASIC Implementation on sky130 PDK

A complete RTL-to-GDS implementation of a 16-bit Arithmetic Logic Unit using the open-source sky130 process design kit, synthesized and laid out using Yosys, OpenROAD, and Magic.

---

## Design Overview

The ALU supports four operation classes selected by a 4-bit control signal:

| ALU_Sel[3:2] | Operation Class | Operations |
|---|---|---|
| 00 | Arithmetic | Addition, Subtraction |
| 01 | Boolean | AND, OR, XOR, NOR |
| 10 | Shift | LSL, LSR, ASR |
| 11 | Compare | EQ, NEQ, LT, Signed LT |

### Module Hierarchy

```
alu_registered (top)
└── alu_top_core
    ├── alu_arithmetic   — 16-bit ripple carry adder/subtractor
    ├── alu_boolean      — bitwise logic unit
    ├── alu_shifter      — barrel shifter
    └── alu_compare      — signed/unsigned comparator
```

The top-level module `alu_registered` wraps the combinational core with input/output registers clocked at 100 MHz.

---

## Repository Structure

```
alu16/
├── src/
│   └── alu16.v              # RTL source
├── alu16_synth.v            # Synthesized gate-level netlist
├── base.sdc                 # Timing constraints (100 MHz)
├── config.tcl               # OpenLane configuration
├── setup_env.tcl            # OpenROAD environment variables
└── results/
    ├── floorplan.def/.odb
    ├── ioplace.def/.odb
    ├── tapcell.def/.odb
    ├── pdn.def/.odb
    ├── gpl.def/.odb         # Global placement
    ├── dpl.def/.odb         # Detailed placement
    ├── cts.def/.odb         # Clock tree synthesis
    ├── groute.def/.odb      # Global routing
    ├── droute.def/.odb      # Detailed routing
    ├── alu_registered.gds   # Final GDS
    ├── sta_reports.txt      # Post-route timing reports
    └── lvs_report.txt       # LVS comparison report
```

---

## Implementation Flow

The entire flow was run manually using OpenROAD interactive mode, stage by stage, with GUI inspection at each step.

```
RTL (alu16.v)
    │
    ▼
Synthesis — Yosys + abc → sky130_fd_sc_hd standard cells
    │
    ▼
Floorplan — 130×130 µm die, 110×110 µm core, 40% utilization
    │
    ▼
IO Placement — random pin placement on met2/met3
    │
    ▼
Tapcell — 147 tapcells + 80 endcaps inserted
    │
    ▼
PDN — met1 rails, met4/met5 stripes
    │
    ▼
Global Placement — timing-driven, density 0.65
    │
    ▼
Detailed Placement — legalization + mirroring optimization
    │
    ▼
CTS — 2-level H-Tree, 5 clock buffers, 54 sinks
    │
    ▼
Global Routing — 0 overflow, 23.61% resource usage
    │
    ▼
Detailed Routing — 0 DRC violations after 4 iterations
    │
    ▼
GDS — streamed out via Magic
```

---

## Technology

| Parameter | Value |
|---|---|
| PDK | sky130A (SkyWater 130nm) |
| Standard cell library | sky130_fd_sc_hd (high density) |
| Target frequency | 100 MHz |
| Supply voltage | 1.8V |
| Process corner | TT 25°C |

---

## Design Statistics

| Metric | Value |
|---|---|
| Total standard cells | 487 |
| Flip-flops | 54 |
| Die area | 130 × 130 µm |
| Core area | ~110 × 110 µm |
| Core utilization | ~40% |
| Total wirelength | 17,820 µm |
| Total vias | 4,173 |
| Metal layers used | met1 – met4 |

---

## Timing Results

| Check | Pre-route | Post-route |
|---|---|---|
| Setup slack | +0.81 ns | +0.42 ns |
| Hold slack | +0.52 ns | +0.60 ns |
| Status | ✅ MET | ✅ MET |

**Critical path:** `_51_` → 13× `maj3` ripple carry chain → comparator → `mux4` → `_00_`

---

## Signoff

| Check | Result |
|---|---|
| DRC (Magic) | ✅ 0 violations |
| LVS (Netgen) | ✅ All 487 logic cells match |

16-bit ALU ASIC Design — sky130 PDK  
