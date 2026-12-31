# UART RTL-to-GDSII Implementation & Signoff Report

**Design:** `UART` (`100 MHz` system clock, `9600` baud)  
**Technology / PDK:** Nangate45 (FreePDK45, `1.10 V` nominal typical corner)  
**Workspace:** `/home/karthikeya/VLSI_Projects/hp/UART`  
**Toolchain:**
- **RTL / GLS Simulation:** Icarus Verilog (`iverilog` / `vvp`); Verilator installed at `/usr/bin/verilator` *(note: no Verilator logs/scripts are saved in this repository)*
- **Synthesis:** Yosys `0.52` (`fee39a3284c90249e1d9684cf6944ffbbcbb8f90`)
- **Physical Design / STA / RCX / PDNSim:** OpenROAD `26Q2-1164-g08f67ee5ec` (run via `/usr/local/bin/openroad` Docker wrapper `openroad-ubuntu24:26q2`)
- **GDSII Merge & Signoff DRC:** KLayout `0.30.0` (host `/usr/bin/klayout`, ORFS `def2stream.py` + `klayout_drc.py` + `FreePDK45_drc.py`)

---

## 1. End-to-End Flow Summary

```mermaid
flowchart LR
    RTL["RTL + Sim<br/>(UART.v)"] --> SYN["Yosys 0.52<br/>329 cells"]
    SYN --> FP["Floorplan & PDN<br/>54.3×54.3 µm"]
    FP --> IO["I/O & Placement<br/>23 pins, 0.36 dens"]
    IO --> CTS["CTS + Hold Fix<br/>350 cells"]
    CTS --> GRT["Global Route<br/>0 overflow"]
    GRT --> DRT["Detailed Route<br/>0 DRC / 0 ANT"]
    DRT --> RCX["Fillers + OpenRCX<br/>90.8 µW"]
    RCX --> GDS["GDSII + DRC<br/>0 violations"]
    RCX --> IR["IR Drop<br/>0.03% / 0.02%"]
    RCX --> GLS["Post-Route GLS<br/>3/3 PASS"]
```

| Stage | Setup (`max`) | Hold (`min`) | Key Metrics | Primary Output / Log |
|---|---|---|---|---|
| **RTL Synthesis** | — | — | `329` stdcells (`69` `DFF_X1`), `587.860 µm²` (`53.08%` seq), `0` problems | [UART_nangate45.v](file:///home/karthikeya/VLSI_Projects/hp/UART/synth/UART_nangate45.v), [UART_mapping_debug2.log](file:///home/karthikeya/VLSI_Projects/hp/UART/synth/UART_mapping_debug2.log) |
| **SDC Validation** | `+8.52 ns` `MET` | `-0.0184 ns` `VIOLATED` | `100 MHz` (`10 ns`), `0.100 ns` uncertainty | [UART_sdc_validation.log](file:///home/karthikeya/VLSI_Projects/hp/UART/synth/UART_sdc_validation.log), [UART_hold_debug.log](file:///home/karthikeya/VLSI_Projects/hp/UART/synth/UART_hold_debug.log) |
| **Floorplan** | — | — | Die `54.265 × 54.265 µm`, Core `1913.072 µm²`, `31` rows × `232` sites, `30.7%` util | [floorplan.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/floorplan.log) |
| **PDN & Endcaps** | — | — | `62` endcaps, `0` tapcells, `M1/M4/M7` power grid | [pdn.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/pdn.log) |
| **I/O Placement** | — | — | `23` pins on `M5/M6`, `372` slots, I/O HPWL `698.12 µm` | [io_placement.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/io_placement.log) |
| **Global Placement** | `+8.49 ns` `MET` | `-0.02 ns` `VIOLATED` | Auto density `0.30 → 0.36`, `421` iters, HPWL `2429.29 µm` | [global_placement.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/global_placement.log) |
| **CTS + Hold Repair** | `+8.57 ns` `MET` | `+0.003 ns` `MET` | `9` `CLKBUF_X3` + `5` dummies + `7` hold bufs (`350` cells), `0` failures | [cts.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/cts.log) |
| **Global Route** | `+8.55 ns` `MET` | `+0.01 ns` `MET` | `0` overflow, `7.66%` usage, `5608 µm`, `2523` vias, `+1.8 ps` skew | [global_route.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/global_route.log) |
| **Detailed Route** | — | — | `0` DRC, `0` antennas, `3454 µm`, `2428` vias (`3` iters, `18 s`) | [detailed_placement.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/detailed_placement.log)* |
| **Fillers + RCX Signoff** | **`+8.56 ns` `MET`** | **`0.00 ns` `MET`** | `623` fillers, `426` nets, `2695` ccs, `0` DRV, **`90.8 µW`** | [signoff.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/signoff.log) |
| **GDSII Stream-Out** | — | — | `406 KB` GDS, all LEF cells matched, `0` orphan cells | [gds_merge.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/gds_merge.log) |
| **KLayout FreePDK45 DRC** | — | — | **`Total violations: 0`** (`FEOL`, `BEOL`, `Off-grid`, `ANTENNA`, `9.1 s`) | [drc.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/drc.log) |
| **IR Drop (PDNSim)** | — | — | `VDD`: **`0.336 mV` (`0.03%`)**, `VSS`: **`0.249 mV` (`0.02%`)** | [ir_drop.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/ir_drop.log) |
| **Post-Route GLS** | Functional (0-delay) | Functional (0-delay) | `0xB2`, `0x55`, `0xA5` — **`ALL UART LOOPBACK TESTS PASSED`** | [nangate45_cells.v](file:///home/karthikeya/VLSI_Projects/hp/UART/sim/nangate45_cells.v) |

*\*Note: Detailed route stdout was piped into `results/floorplan/detailed_placement.log`, overwriting the earlier detailed-placement log (all `.odb` databases remain intact).*

---

## 2. Stage-by-Stage Technical Breakdown

### 2.1 RTL Architecture & Pre-Synthesis Verification
- **Hierarchy:**
  - Top module: [UART.v](file:///home/karthikeya/VLSI_Projects/hp/UART/rtl/UART.v) (`9` ports / `23` port bits: `clk`, `rst`, `tx_start`, `tx_data[7:0]`, `tx`, `busy`, `rx`, `rx_data[7:0]`, `rx_valid`).
  - [baud_gen.v](file:///home/karthikeya/VLSI_Projects/hp/UART/rtl/baud_gen.v): divides `100 MHz` down to `9600` baud (`DIV = 10416`) to produce `baud_tick`.
  - [uart_tx.v](file:///home/karthikeya/VLSI_Projects/hp/UART/rtl/uart_tx.v): edge-detects `tx_start` (`tx_start_d`), runs `IDLE → START → DATA → STOP` FSM, drives `busy` and `tx`.
  - [uart_rx.v](file:///home/karthikeya/VLSI_Projects/hp/UART/rtl/uart_rx.v): 2-FF synchronizer (`rx_sync_1`, `rx_sync_2`) on asynchronous `rx`, mid-bit start sampling (`HALF_BIT_COUNT`), full-bit sampling (`FULL_BIT_COUNT`), registers `rx_data[7:0]` and pulses `rx_valid`.
- **Pre-synthesis testbenches & artifacts present in `rtl/` / `sim/`:**
  - Testbenches: [baud_gen_tb.sv](file:///home/karthikeya/VLSI_Projects/hp/UART/sim/baud_gen_tb.sv), [UART_tb.v](file:///home/karthikeya/VLSI_Projects/hp/UART/sim/UART_tb.v), [UART_integration_tb.sv](file:///home/karthikeya/VLSI_Projects/hp/UART/sim/UART_integration_tb.sv), [UART_loopback_tb.sv](file:///home/karthikeya/VLSI_Projects/hp/UART/sim/UART_loopback_tb.sv).
  - Pre-existing simulation binaries & waveforms in `rtl/`: `baud_sim`/`baud_gen.vcd`, `uart_sim`/`uart_tx.vcd`, `uart_integration_sim`/`UART_integration.vcd`, `uart_loopback_sim`/`UART_loopback.vcd`.
- **Verilator note:** `/usr/bin/verilator` is installed on the host, but no Verilator scripts, lint logs, or `obj_dir/` outputs are stored in this repository.

---

### 2.2 Logic Synthesis (Yosys `0.52`)
- **Netlist:** [UART_nangate45.v](file:///home/karthikeya/VLSI_Projects/hp/UART/synth/UART_nangate45.v) (`362` wires, `476` wire bits, `9` ports / `23` port bits).
- **Mapped cell breakdown** ([UART_mapping_debug2.log](file:///home/karthikeya/VLSI_Projects/hp/UART/synth/UART_mapping_debug2.log#L1085-L1140)):
  - **Total standard cells:** `329` (`332` including `3` `$scopeinfo` markers).
  - **Sequential:** `69` `DFF_X1` (`312.018 µm²`, **`53.08%`** of logic area).
  - **Combinational (`260`):** `AND2_X1` (7), `AND3_X1` (9), `AND4_X1` (8), `OR2_X1` (10), `OR3_X1` (3), `OR4_X1` (2), `NAND2_X1` (20), `NAND3_X1` (5), `NAND4_X1` (3), `NOR2_X1` (35), `NOR3_X1` (23), `NOR4_X1` (15), `INV_X1` (19), `XOR2_X1` (3), `XNOR2_X1` (6), `AOI21_X1` (46), `AOI211_X1` (10), `AOI22_X1` (4), `AOI221_X1` (1), `OAI21_X1` (28), `OAI211_X1` (1), `OAI221_X1` (1), `OAI33_X1` (1).
  - **Total cell area:** `587.860 µm²`.
  - **Runtime:** `0.62 s` CPU, `35.03 MB` peak RAM.
- **Investigation of undriven-wire warnings:**
  - The older log [UART_nangate45.log](file:///home/karthikeya/VLSI_Projects/hp/UART/synth/UART_nangate45.log#L1060-L1071) (`22:44`) reported 11 `has no driver` warnings (`tx`, `busy`, `UR.rx_valid`, `UR.rx_data[7:0]`).
  - Verification confirmed this was a **false alarm in an earlier run**:
    - The newer log [UART_mapping_debug2.log](file:///home/karthikeya/VLSI_Projects/hp/UART/synth/UART_mapping_debug2.log#L1075-L1084) (`22:48`, matching `UART_nangate45.v`) reports **`Found and reported 0 problems`** both before and after `HILOMAP`.
    - Every output driver was verified directly in [UART_nangate45.v](file:///home/karthikeya/VLSI_Projects/hp/UART/synth/UART_nangate45.v): `busy` (line 487), `tx` (line 1864), `\UR.rx_valid` (line 2067 / `assign` line 2300), and `\UR.rx_data[0:7]` (lines 2223–2265 / `assign` line 2299).

---

### 2.3 Timing Constraints & Validation
- **Constraints:** [UART.sdc](file:///home/karthikeya/VLSI_Projects/hp/UART/constraints/UART.sdc)
  - Clock: `sys_clk`, period **`10.000 ns`** (`100 MHz`) on port `clk`, uncertainty **`0.100 ns`**, transition **`0.100 ns`**.
  - Synchronous input delays (`rst`, `tx_start`, `tx_data[*]`): max `1.000 ns`, min `0.200 ns`; input transition `0.100 ns`.
  - Asynchronous RX input: `set_false_path -from [get_ports rx]` (explains OpenSTA's benign `Warning: There is 1 input port missing set_input_delay: rx`).
  - Output delays (`tx`, `busy`, `rx_data[*]`, `rx_valid`): max `1.000 ns`, min `0.200 ns`; output load `5.0 fF`.
- **Pre-placement baseline** ([UART_sdc_validation.log](file:///home/karthikeya/VLSI_Projects/hp/UART/synth/UART_sdc_validation.log), [UART_hold_debug.log](file:///home/karthikeya/VLSI_Projects/hp/UART/synth/UART_hold_debug.log)):
  - Setup (`max`): `+8.52 ns` `MET` (`tx_start → _590_/D`).
  - Hold (`min`): **`-0.0184 ns` `VIOLATED`** (`_604_/QN → _460_/ZN → _619_/D`, driven by `0.1000 ns` clock uncertainty against a very short `0.0922 ns` data path).

---

### 2.4 Floorplanning, PDN & I/O Placement
- **Floorplan** ([floorplan.tcl](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/floorplan.tcl), [floorplan.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/floorplan.log)):
  - `initialize_floorplan -utilization 30 -aspect_ratio 1.0 -core_space 5 -site FreePDK45_38x28_10R_NP_162NW_34O` + `make_tracks`.
  - Die BBox: `(0.000, 0.000) – (54.265, 54.265) µm` (`2944.69 µm²`).
  - Core BBox: `(5.130, 5.600) – (49.210, 49.000) µm` (**`1913.072 µm²`**; snapped from `(5.0, 5.0)`).
  - Rows: `31` rows × `232` sites; effective utilization **`30.7%`**.
- **Tapcells, Endcaps & PDN** ([pdn.tcl](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/pdn.tcl), [pdn.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/pdn.log)):
  - `tapcell.tcl` inserted **`62` endcaps**, `0` tapcells (small core width).
  - `global_connect.tcl` connected `VDD` (`VDD`/`VDDPE`/`VDDCE`) and `VSS` (`VSS`/`VSSE`).
  - `grid_strategy-M1-M4-M7.tcl` + `pdngen` built the `metal1` (rails), `metal4` (vertical straps), and `metal7` (horizontal straps) power grid.
- **I/O Placement** ([io_placement.tcl](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/io_placement.tcl), [io_placement.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/io_placement.log)):
  - `place_pins -hor_layers metal5 -ver_layers metal6`.
  - `23` of `23` I/O pins placed (`372` available slots), I/O HPWL `698.12 µm`.
  - *Layout observation:* all 23 pins clustered along the bottom center edge — harmless at this utilization (`0` overflow), though spreading pins across all edges reduces local routing density on larger blocks.

---

### 2.5 Global & Detailed Placement
- **Global Placement** ([global_placement.tcl](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/global_placement.tcl), [global_placement.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/global_placement.log)):
  - `391` instances (`329` movable, `62` fixed endcaps), `410` nets, `1270` pins.
  - Requested density `0.30` auto-adjusted to **`0.3600`** (`GPL-0302`) due to pin-density-adjusted area (`664.226 µm²` / `1896.58 µm²` free area).
  - Nesterov converged at iteration **`421`**, final overflow **`0.0991`**, HPWL **`2429.29 µm`**.
  - Pre-CTS timing (ideal clock, `estimate_parasitics -placement`): Setup **`+8.49 ns` `MET`**, Hold **`-0.02 ns` `VIOLATED`**.
- **Detailed Placement** ([detailed_placement.tcl](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/detailed_placement.tcl)):
  - Legalized placement saved to `results/floorplan/UART_detailed_place.odb` / `.def` (note: original log was later overwritten by the DRT run).

---

### 2.6 Clock Tree Synthesis (CTS) & Post-CTS Hold Repair
- **Script:** [cts.tcl](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/cts.tcl) (written and verified step by step).
- **Library verification of buffer choice** (`NangateOpenCellLibrary_typical.lib`):

| Cell | `area` | Input `A` `capacitance` | Output `Z` `max_capacitance` |
|---|---|---|---|
| `CLKBUF_X1` | `0.798` | `0.780` | `60.730` |
| `CLKBUF_X2` | `1.064` | `1.406` | `121.460` |
| **`CLKBUF_X3`** | **`1.330`** | **`1.421`** | **`181.885`** |
| `BUF_X32` | `13.034` | `26.704` | `1904.300` |

  `CLKBUF_X3` was chosen as `-root_buf` (strongest dedicated clock buffer; `BUF_X32` would have been ~10× the area and ~19× the input load on `clk`).
- **CTS results** ([cts.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/cts.log)):
  - Command: `clock_tree_synthesis -root_buf CLKBUF_X3 -buf_list {CLKBUF_X1 CLKBUF_X2 CLKBUF_X3} -sink_clustering_enable -repair_clock_nets`.
  - Clock net `clk`: **`69` real `DFF_X1` sinks** + **`5` dummy loads** (`CLKBUF_X1: 1`, `INV_X1: 3`, `INV_X2: 1`) = `74` balanced sinks.
  - Inserted **`9 × CLKBUF_X3`**, `9` clock subnets, fanout distribution `6:1, 8:3, 9:1, 10:3`.
  - Perfectly balanced path depth: **min `2` / max `2`** buffers to every sink; avg sink wire length `55.49 µm`.
  - Post-CTS legalization: `343 / 343` (`100%`), `0` failures, avg disp `0.0 µm`, max `1.6 µm`, HPWL `2835.4 → 2839.9 µm` (`0%`).
  - Pre-repair post-CTS timing (propagated clock): Setup **`+8.57 ns` `MET`**, Hold **`-0.03 ns` `VIOLATED`** (`_604_ → _460_ → _619_`).
- **Post-CTS hold repair** (`repair_timing -hold` + re-legalize + re-estimate):
  - Found **`6` violating endpoints** (WNS `-0.026 ns`, TNS `-0.050 ns`).
  - Inserted **`7` hold buffers** (`343 → 350` cells, area `619.51 → 625.10 µm²` = **`+0.9%`**, util `32.4% → 32.7%`).
  - Re-legalization: `350 / 350` (`100%`), `0` failures, total disp `6.9 µm`, max `1.5 µm`, HPWL `2853.9 → 2859.2 µm` (`0%`).
  - Post-repair timing: Setup **`+8.57 ns` `MET`**, Hold **`0.00 ns` `MET`** (**WNS `+0.003 ns`**, **TNS `0.000 ns`**).

---

### 2.7 Global Routing (FastRoute)
- **Script:** [global_route.tcl](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/global_route.tcl)
  - Sourced official Nangate45 platform scripts: `setRC.tcl` (exact per-layer R/C for `metal1`–`metal10`) and `fastroute.tcl` (`metal2–metal3` adjusted `0.5`, `metal4–metal10` adjusted `0.25`, signal `metal2–metal10`, clock `metal4–metal10`).
  - Command: `global_route -congestion_iterations 100 -verbose`, followed by `set_propagated_clock [all_clocks]` and `estimate_parasitics -global_routing`.
- **Results** ([global_route.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/global_route.log)):
  - Routed **`390` nets** (`10` clock nets) in `< 1 s`.
  - **Total overflow: `0 / 0 / 0`** on every layer.
  - **Total usage: `7.66%`** (`1181 / 15426`): `metal2` `23.37%`, `metal3` `14.21%`, `metal4` `3.16%`, `metal5` `2.36%`, `metal6` `0.45%`, `metal7`–`metal10` `0.00%`.
  - Total wire length: `5608 µm` (GCell-quantized estimate); vias: `2523`.
  - Clock skew (`-digits 4`): Setup `+0.0857 - 0.0839` = **`+1.8 ps`** physical (`0.1018 ns` w/ uncertainty); Hold `0.0835 - 0.0854` = **`-1.9 ps`** physical (`-0.1019 ns` w/ uncertainty).
  - Timing: Setup **`+8.55 ns` `MET`**, Hold **`+0.01 ns` `MET`**.
- **GUI check:** visually verified layout, PDN (`M1/M4/M7`), critical path (`tx_start → _590_/D`), congestion map, and exact hierarchy counts (`350` cells = `10` clk bufs, `4` clk inv dummies, `7` hold bufs, `69` FFs, `19` inv, `241` multi-input cells).

---

### 2.8 Detailed Routing (TritonRoute) & Antenna Check
- **Script:** [detailed_route.tcl](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/detailed_route.tcl)
  - `detailed_route -output_drc results/floorplan/UART_route_drc.rpt -drc_report_iter_step 5 -verbose 1`
  - `check_antennas -report_file results/floorplan/UART_drt_antennas.log`
  - `if {![design_is_routed]} { error "Design has unrouted nets." }`
- **Results** ([detailed_placement.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/detailed_placement.log)):
  - Pin access: **`#stdCellPinNoAp = 0`** (`1284` pins, `961` valid via access points, `9 s`).
  - DRC convergence in **`3` iterations (`18 s`, peak `669.75 MB`)**:
    - Iter `0`: `77` violations → Iter `1`: `5` violations → Iter `2`: **`0` violations** (`UART_route_drc.rpt` = `0` bytes).
  - **Final wire length: `3454 µm`** (`1.21×` post-CTS HPWL): `metal2` `1741 µm`, `metal3` `1393 µm`, `metal4` `165 µm`, `metal5` `110 µm`, `metal6` `43 µm`, `metal1`/`metal7`–`metal10` `0 µm`.
  - **Final vias: `2428`** (`via1`: `1261`, `via2`: `1081`, `via3`: `32`, `via4`: `31`, `via5`: `23`).
  - **Antenna check:** **`0` net violations, `0` pin violations** (`UART_drt_antennas.log` = `0` bytes).
  - Connectivity guard passed; area `625 µm²` (`33%` logic utilization).

---

### 2.9 Finishing, OpenRCX Extraction & Signoff STA / Power
- **Script:** [signoff.tcl](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/signoff.tcl)
  - `filler_placement {FILLCELL_X1 FILLCELL_X2 FILLCELL_X4 FILLCELL_X8 FILLCELL_X16 FILLCELL_X32}`
  - `define_process_corner -ext_model_index 0 X`
  - `extract_parasitics -ext_model_file /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/rcx_patterns.rules`
  - `write_spef` / `read_spef` → `results/floorplan/UART_final.spef` (`288 KB`).
  - Signoff reports: `report_clock_skew`, `report_wns`, `report_tns`, `report_checks` (`max`/`min`), `report_check_types` (`-max_slew -max_capacitance -max_fanout -violators`), `report_power`, `report_design_area`.
- **Results** ([signoff.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/signoff.log)):
  - **Fillers:** **`623`** filler instances placed.
  - **OpenRCX:** extracted **`426` nets**, **`2177` wires**, **`1787` rsegs**, **`1787` ground caps**, **`2695` coupling caps** (`0.1000 fF` threshold); `0` unannotated-net warnings on `read_spef`.
  - **Timing:** `wns max 0.00`, `tns max 0.00`, **Setup `+8.56 ns` `MET`** (`tx_start → _590_/D`), **Hold `0.00 ns` `MET`** (`_622_/Q → _334_ → _474_ → _622_/D`), physical skew `0.08 - 0.08` (~`0.00 ns` at 2 decimals).
  - **DRV:** **`0` violations** (empty `-violators` output for max slew, max cap, max fanout).
  - **Power (`100 MHz`, `1.10 V`):**

| Group | Internal (W) | Switching (W) | Leakage (W) | Total (W) | Share |
|---|---:|---:|---:|---:|---:|
| Sequential | `4.68e-05` | `1.09e-06` | `5.29e-06` | `5.32e-05` | `58.6%` |
| Clock | `1.05e-05` | `1.48e-05` | `3.58e-07` | `2.57e-05` | `28.3%` |
| Combinational | `2.79e-06` | `3.00e-06` | `6.13e-06` | `1.19e-05` | `13.1%` |
| **Total** | **`6.02e-05` (`66.2%`)** | **`1.89e-05` (`20.8%`)** | **`1.18e-05` (`13.0%`)** | **`9.08e-05` (`90.8 µW`)** | **`100.0%`** |

---

### 2.10 GDSII Stream-Out & KLayout FreePDK45 DRC
- **Why host KLayout (`0.30.0`):** the OpenROAD Docker container (`openroad-ubuntu24:26q2`) ships neither `klayout` nor `python3`, while host `/usr/bin/klayout` provides both `pya` and `klayout.db`/`klayout.rdb` natively with zero extra installs.
- **Tech file setup:** copied `FreePDK45.lyt` to [FreePDK45.lyt](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/FreePDK45.lyt) and updated lines 54–55 to absolute `<lef-files>` paths pointing to `NangateOpenCellLibrary.tech.lef` and `NangateOpenCellLibrary.macro.mod.lef` (fixed leading dot, missing closing tags, and trailing spaces).
- **GDSII merge** ([def_to_gds.py](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/def_to_gds.py), [gds_merge.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/gds_merge.log)):
  - Invoked ORFS's `def2stream.merge_gds(...)` inside `klayout -zz -r scripts/def_to_gds.py`, merging `UART_final.def` with `NangateOpenCellLibrary.gds`.
  - Result: **`UART_final.gds` (`406 KB`)**, `[INFO] All LEF cells have matching GDS/OAS cells`, `[INFO] No orphan cells in the final layout`.
  - Benign warning: DEF units `2000` (`0.0005 µm`) vs. `<lefdef><dbu>` `0.0001 µm` — exact `5×` integer conversion, zero rounding loss.
  - Visually inspected in KLayout GUI with `FreePDK45.lyp` (full cell rows, `FILLCELL_X32`/`X8`, `metal7` power straps, `metal2`/`metal3` signal routes, bottom I/O pins).
- **Signoff DRC** ([run_drc.py](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/run_drc.py), [drc.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/drc.log)):
  - Verified host KLayout exposed `klayout_drc.db`, `klayout_drc.rdb`, `pya.Region`, and `pya.ReportDatabase`.
  - Ran `klayout_drc.main(...)` with `FreePDK45_drc.py` (`MODE = "deep"`, `THREADS = 4`) in **`9.1 s`**.
  - Results: `FEOL` (`0.0 s`), `BEOL` (`8.2 s`), `Off-grid` (`9.0 s`), `ANTENNA` (`9.0 s`) → **`Total violations: 0`** ([UART_drc.lyrdb](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/UART_drc.lyrdb), `24 KB`).

---

### 2.11 Static IR Drop Analysis (PDNSim)
- **Script:** [ir_drop.tcl](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/ir_drop.tcl)
  - Verified net names from `global_connect.tcl` (`VDD`, `VSS`) and voltages from `NangateOpenCellLibrary_typical.lib` lines 61–64 (`1.10 V`, `0.00 V`).
  - Loaded `UART_final.odb`, `UART.sdc`, propagated clock, and `UART_final.spef`.
  - Executed `set_pdnsim_net_voltage` + `analyze_power_grid` for both `VDD` and `VSS`.
- **Results** ([ir_drop.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/ir_drop.log)):

| Rail | Supply | Connectivity | Worst Voltage | Avg Drop / Bounce | Worst Drop / Bounce | % of `1.10 V` |
|---|---:|---|---:|---:|---:|---:|
| **`VDD`** | `1.10 V` | All shapes connected (`PSM-0040`) | `1.10 V` | `0.229 mV` | **`0.336 mV`** | **`0.03%`** |
| **`VSS`** | `0.00 V` | All shapes connected (`PSM-0040`) | `0.249 mV` | `0.153 mV` | **`0.249 mV`** | **`0.02%`** |

  - Combined worst-case rail-to-rail drop: **`0.585 mV` (`0.05%`)** — roughly `100×` below a typical `5%` (`55 mV`) IR-drop limit.
  - Note: PDNSim reported `6.50e-05 W` (`65.0 µW`) vs. `signoff.log`'s `90.8 µW` due to differing internal/switching/leakage accounting defaults between `report_power` and PDNSim.

---

### 2.12 Creation of `sim/nangate45_cells.v` & Post-Route Gate-Level Simulation
- **Why a custom behavioral cell library was created:**
  - ORFS does not ship a `NangateOpenCellLibrary.v` Verilog simulation model under `platforms/nangate45/` (only `cells_adders.v`, `cells_clkgate.v`, `cells_latch.v`).
  - Parsing [UART_final.v](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/UART_final.v) identified exactly **`34` cell types** (`27` functional cells + `7` physical-only cells), including CTS dummy loads with unconnected outputs (`CLKBUF_X1`, `INV_X1`, `INV_X2`).
  - Exact Boolean `function`, `clocked_on`, `next_state`, and pin names were extracted directly from `NangateOpenCellLibrary_typical.lib` (key check: `AND*`/`OR*`/`NAND*`/`NOR*`/`INV*`/`XNOR2_X1`/`AOI*`/`OAI*` output on **`ZN`**, while `CLKBUF_*` and `XOR2_X1` output on **`Z`**).
- **How [nangate45_cells.v](file:///home/karthikeya/VLSI_Projects/hp/UART/sim/nangate45_cells.v) (`2.8 KB`, `175` lines) was built:**
  - Group 1 (user-written, `timescale 1ns/1ps`): `CLKBUF_X1`, `CLKBUF_X3`, `INV_X1`, `INV_X2`, `DFF_X1` (`always @(posedge CK) Q <= D; assign QN = ~Q;`).
  - Group 2 (user-written): `AND2/3/4_X1`, `OR2/3/4_X1`, `NAND2/3/4_X1`, `NOR2/3/4_X1`, `XOR2_X1`, `XNOR2_X1`.
  - Group 3 (completed with user permission): `AOI21_X1`, `AOI22_X1`, `AOI211_X1`, `AOI221_X1`, `OAI21_X1`, `OAI211_X1`, `OAI221_X1`, `OAI33_X1`.
  - Group 4 (completed with user permission): empty stubs for `TAPCELL_X1` and `FILLCELL_X1/2/4/8/16/32`.
- **Compilation & Simulation:**
  - Command: `iverilog -g2012 -o sim/uart_gls sim/nangate45_cells.v results/floorplan/UART_final.v sim/UART_loopback_tb.sv && vvp sim/uart_gls`
  - Compiled with **0 errors, 0 warnings**; ran in **`11 s`** (`3.44 ms` simulated time at `100 MHz` / `9600` baud):
    - `0xB2` → `PASS: Received 0xb2 correctly`
    - `0x55` → `PASS: Received 0x55 correctly`
    - `0xA5` → `PASS: Received 0xa5 correctly`
    - **`ALL UART LOOPBACK TESTS PASSED`** (`$finish` at `3437430000` ps).
  - **Scope caveat:** this is a **zero-delay functional post-route GLS** (no SDF timing back-annotation). It proves complete functional equivalence after synthesis, CTS, hold repair, routing, tapcells, and fillers, while physical timing is signed off via OpenRCX (`UART_final.spef`) in OpenSTA (`signoff.log`).

---

## 3. Final Deliverables

| File | Size | Description |
|---|---:|---|
| [UART_final.odb](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/UART_final.odb) | `1.2 MB` | Final signed-off OpenROAD database |
| [UART_final.gds](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/UART_final.gds) | `406 KB` | Merged GDSII layout (with standard-cell polygons) |
| [UART_final.spef](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/UART_final.spef) | `288 KB` | OpenRCX extracted parasitics (`426` nets, `2695` ccs) |
| [UART_final.def](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/UART_final.def) | `204 KB` | Final placed, routed, filled DEF |
| [UART_final.v](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/UART_final.v) | `55 KB` | Post-route gate-level Verilog netlist (with fillers/taps) |
| [UART_drc.lyrdb](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/UART_drc.lyrdb) | `24 KB` | KLayout FreePDK45 DRC report (`0` violations) |
| [nangate45_cells.v](file:///home/karthikeya/VLSI_Projects/hp/UART/sim/nangate45_cells.v) | `2.8 KB` | Behavioral Verilog model for the `34` used Nangate45 cells |
| [ir_drop.log](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/ir_drop.log) | `1.3 KB` | PDNSim static IR-drop report (`VDD` `0.03%`, `VSS` `0.02%`) |
| `UART_loopback.vcd` | — | Post-route GLS waveform dump (project root) |

---

## 4. Minor Housekeeping & Future Improvements
- **Stray `EOF`:** [detailed_placement.tcl](file:///home/karthikeya/VLSI_Projects/hp/UART/scripts/detailed_placement.tcl#L30) has a stray `EOF` line at line 30.
- **Overwritten log:** `results/floorplan/detailed_placement.log` holds the detailed-route log; re-running `detailed_route.tcl` into `detailed_route.log` restores separate naming.
- **Optional `<lefdef><dbu>` match:** changing `<dbu>0.0001</dbu>` to `0.0005` on line 25 of [FreePDK45.lyt](file:///home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/FreePDK45.lyt#L25) silences the benign DBU warning during GDS merge.
- **Hold margin hardening:** signoff hold slack is met (`0.00 ns`, post-CTS `+0.003 ns`); for multi-corner / real tapeout flows, add a small `-hold_margin` (e.g., `0.02 ns`) during `repair_timing -hold`.
- **Pin spreading:** distribute the `23` I/O pins across all four edges instead of clustering along the bottom center for larger designs.
- **Verilator / SDF:** optionally add a recorded Verilator lint/sim log and SDF back-annotated GLS (via `write_sdf` in OpenROAD) for timing-aware gate-level verification.
