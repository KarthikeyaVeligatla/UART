# ============================================================
# UART - Tapcell Insertion and PDN Generation
# Technology: Nangate45
# ============================================================

# 1. Load standard-cell timing library
read_liberty /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib

# 2. Load technology LEF
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.tech.lef

# 3. Load standard-cell LEF
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.macro.mod.lef

# 4. Load existing floorplan
read_db results/floorplan/UART_floorplan.odb
# Define Nangate45 tap cell
set ::env(TAP_CELL_NAME) TAPCELL_X1
# 5. Insert tap cells and endcap cells
source /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/tapcell.tcl

# 6. Define global power and ground connections
source /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/global_connect.tcl

# 7. Apply global connections
global_connect

# 8. Define the power distribution network
source /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/grid_strategy-M1-M4-M7.tcl

# 9. Generate the physical power grid
pdngen

# 10. Check PDN generation configuration
pdngen -check_only

# 11. Save the updated database
write_db results/floorplan/UART_pdn.odb

# 12. Export updated DEF
write_def results/floorplan/UART_pdn.def

exit