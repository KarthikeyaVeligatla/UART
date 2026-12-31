# Load Liberty File
read_liberty /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib

# Load physical libraries
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.tech.lef
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.macro.mod.lef

#Detailed-placed DB
read_db results/floorplan/UART_detailed_place.odb

# Read timing constraints
read_sdc constraints/UART.sdc

# R and C for signal nets
set_wire_rc -signal -layer metal3

# R and C for clock nets
set_wire_rc -clock -layer metal5

#builds initial Steiner-tree wire RC estimates from the current placed cell locations so CTS starts with valid delay/capacitance data.
estimate_parasitics -placement

# To clean up any inverters on the clock path
repair_clock_inverters

clock_tree_synthesis -root_buf CLKBUF_X3 -buf_list {CLKBUF_X1 CLKBUF_X2 CLKBUF_X3} -sink_clustering_enable -repair_clock_nets

# Legalize newly inserted clock buffers onto valid placement rows
detailed_placement

# Re-estimate RC parasitics including the new clock tree and any moved cells
estimate_parasitics -placement

# Switch from ideal clock to real propagated clock tree delays
set_propagated_clock [all_clocks]

# CTS summary (buffer count, levels, wire length, etc.)
report_cts

# Clock skew for setup and hold corners
report_clock_skew -setup
report_clock_skew -hold

# Post-CTS setup and hold timing with full clock path breakdown
report_checks -path_delay max -format full_clock_expanded
report_checks -path_delay min -format full_clock_expanded

# Fix post-CTS hold violations by inserting delay buffers on short data paths
repair_timing -hold

# Legalize newly inserted hold-fix buffers
detailed_placement

# Update RC parasitics after hold repair and legalization
estimate_parasitics -placement

# Verify post-repair setup and hold timing
report_checks -path_delay max -format full_clock_expanded
report_checks -path_delay min -format full_clock_expanded

# Save CTS database and DEF
write_db results/floorplan/UART_cts.odb
write_def results/floorplan/UART_cts.def

exit
