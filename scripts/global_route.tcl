# Load timing library
read_liberty /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib

# Load physical libraries
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.tech.lef
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.macro.mod.lef

# Load post-CTS database
read_db results/floorplan/UART_cts.odb

# Load timing constraints
read_sdc constraints/UART.sdc

# Load Nangate45 per-layer RC values and default wire RC
source /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/setRC.tcl

# Define routing layer bounds (from Nangate45 config.mk)
set ::env(MIN_ROUTING_LAYER) metal2
set ::env(MIN_CLK_ROUTING_LAYER) metal4
set ::env(MAX_ROUTING_LAYER) metal10

# Load Nangate45 global-routing layer adjustments and layer ranges
source /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/fastroute.tcl

# Run global routing (FastRoute)
global_route -congestion_iterations 100 -verbose
# 100 - Allows up to 100 rip-up-and-reroute iterations if any GCell gets congested.
# -verbose - prints the per-layer capacity table, usage, overflow, wire length, and via counts

# Keep propagated clock active after read_sdc
set_propagated_clock [all_clocks]

# Re-estimate parasitics using global-route paths and per-layer RC from setRC.tcl
estimate_parasitics -global_routing

# Check clock skew at 4 decimal places (sub-10 ps visibility)
report_clock_skew -setup -digits 4
report_clock_skew -hold -digits 4

# Check setup and hold timing with global-route parasitics
report_checks -path_delay max -format full_clock_expanded
report_checks -path_delay min -format full_clock_expanded

# Save global-routed database (includes routing guides for detailed_route) and DEF
write_db results/floorplan/UART_global_route.odb
write_def results/floorplan/UART_global_route.def

exit