# ============================================================
# UART - Global Placement
# Technology: Nangate45
# ============================================================

# 1. Load timing library
read_liberty /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib

# 2. Load technology LEF
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.tech.lef

# 3. Load standard-cell LEF
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.macro.mod.lef

# 4. Load floorplan with generated PDN
read_db results/floorplan/UART_iop.odb

# 5. Load timing constraints
read_sdc constraints/UART.sdc

# 6. Set estimated signal-wire RC
set_wire_rc -signal -layer metal3

# 7. Set estimated clock-wire RC
set_wire_rc -clock -layer metal5

# 8. Perform global placement
global_placement -density 0.30

# 9. Estimate parasitics using placement locations
estimate_parasitics -placement

# 10. Report timing
report_checks -path_delay max
report_checks -path_delay min

# 11. Save global-placement database
write_db results/floorplan/UART_global_place.odb

# 12. Export global-placement DEF
write_def results/floorplan/UART_global_place.def

exit
