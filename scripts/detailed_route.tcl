# Load timing library
read_liberty /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib

# Load physical libraries
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.tech.lef
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.macro.mod.lef

# Load global-routed database (includes FastRoute guides)
read_db results/floorplan/UART_global_route.odb

# Load timing constraints
read_sdc constraints/UART.sdc

# Keep propagated clock active after read_sdc
set_propagated_clock [all_clocks]

# Detailed route
detailed_route -output_drc results/floorplan/UART_route_drc.rpt -drc_report_iter_step 5 -verbose 1

# Antenna check
check_antennas -report_file results/floorplan/UART_drt_antennas.log 

# Routed net guard
if {![design_is_routed]} {
    error "Design has unrouted nets."
}

# Area summary
report_design_area

# Save results
write_db results/floorplan/UART_detailed_route.odb
write_def results/floorplan/UART_detailed_route.def

exit
