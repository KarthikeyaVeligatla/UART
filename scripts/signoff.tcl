# Load timing library
read_liberty /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib

# Load physical libraries
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.tech.lef
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.macro.mod.lef

# Load detailed-routed database 
read_db results/floorplan/UART_detailed_route.odb

# Load timing constraints
read_sdc constraints/UART.sdc

# Keep propagated clock active after read_sdc
set_propagated_clock [all_clocks]

# Filler placement
filler_placement {FILLCELL_X1  FILLCELL_X2 FILLCELL_X4 FILLCELL_X8 FILLCELL_X16 FILLCELL_X32}

define_process_corner -ext_model_index 0 X

extract_parasitics -ext_model_file  /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/rcx_patterns.rules

write_spef results/floorplan/UART_final.spef

read_spef results/floorplan/UART_final.spef

# Clock skew for setup and hold corners
report_clock_skew -setup
report_clock_skew -hold

report_wns
report_tns

report_checks -path_delay max -format full_clock_expanded
report_checks -path_delay min -format full_clock_expanded

report_check_types -max_slew -max_capacitance -max_fanout -violators

report_power

report_design_area

write_db results/floorplan/UART_final.odb
write_def results/floorplan/UART_final.def

write_verilog results/floorplan/UART_final.v

exit