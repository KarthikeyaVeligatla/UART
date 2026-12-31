# ============================================================
# UART - Initial Floorplanning
# Technology: Nangate45
# Clock: 100 MHz
# ============================================================

# 1. Load timing library
read_liberty /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib

# 2. Load physical libraries
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.tech.lef

read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.macro.mod.lef

# 3. Load technology-mapped netlist
read_verilog synth/UART_nangate45.v

# 4. Link design
link_design UART

# 5. Load timing constraints
read_sdc constraints/UART.sdc

# 6. Initialize floorplan
initialize_floorplan \
    -utilization 30 \
    -aspect_ratio 1.0 \
    -core_space 5 \
    -site FreePDK45_38x28_10R_NP_162NW_34O

# 7. Generate routing tracks
make_tracks

# 8. Save floorplan database
write_db results/floorplan/UART_floorplan.odb

# 9. Export floorplan DEF
write_def results/floorplan/UART_floorplan.def

exit