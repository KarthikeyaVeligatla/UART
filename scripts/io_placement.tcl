read_liberty /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lib/NangateOpenCellLibrary_typical.lib

read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.tech.lef

read_lef /opt/OpenROAD-flow-scripts/flow/platforms/nangate45/lef/NangateOpenCellLibrary.macro.mod.lef

read_db results/floorplan/UART_pdn.odb

place_pins -hor_layers metal5 -ver_layers metal6

write_db results/floorplan/UART_iop.odb
write_def results/floorplan/UART_iop.def

exit
