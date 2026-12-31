# Load timing library
read_liberty /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib

# Load physical libraries
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.tech.lef
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.macro.mod.lef

# Load detailed-routed database 
read_db results/floorplan/UART_final.odb

# Load timing constraints
read_sdc constraints/UART.sdc

# Keep propagated clock active after read_sdc
set_propagated_clock [all_clocks]

read_spef results/floorplan/UART_final.spef

# VDD supply
set_pdnsim_net_voltage -net VDD -voltage 1.10 
analyze_power_grid -net VDD 

set_pdnsim_net_voltage -net VSS -voltage 0.00 
analyze_power_grid -net VSS 

exit
