# Load Nangate45 timing library
read_liberty /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib

# Load physical libraries
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.tech.lef
read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.macro.mod.lef

# Load technology-mapped netlist
read_verilog synth/UART_nangate45.v

# Link top-level design
link_design UART

# Read timing constraints
read_sdc constraints/UART.sdc

# Check timing constraint completeness
check_setup -verbose

# Report setup timing
report_checks -path_delay max

# Report hold timing
report_checks -path_delay min

exit