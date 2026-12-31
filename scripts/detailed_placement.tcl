
read_liberty /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib

read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.tech.lef

read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.macro.mod.lef

read_db results/floorplan/UART_global_place.odb

read_sdc constraints/UART.sdc

set_wire_rc -signal -layer metal3
set_wire_rc -clock -layer metal5

# Legalize standard-cell placement
detailed_placement

# Estimate placement parasitics
estimate_parasitics -placement

# Timing reports
report_checks -path_delay max
report_checks -path_delay min

# Save results
write_db results/floorplan/UART_detailed_place.odb
write_def results/floorplan/UART_detailed_place.def

exit
EOF