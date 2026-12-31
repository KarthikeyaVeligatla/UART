# Coz results/floorplan is the folder where all your .odb, .def, .spef, .gds, and .log files live.
OUT := results/floorplan

# Shared constraints file used by almost every stage.
SDC := constraints/UART.sdc

# Syntax note: NAME := value defines a variable; later we read it with $(NAME), e.g. $(OUT)/UART_cts.odb.
OPENROAD := openroad
KLAYOUT := klayout
IVERILOG := iverilog
VVP := vvp

### Fail-safe shell + first 5 stages
SHELL := /bin/bash
.SHELLFLAGS := -o pipefail -c
.DEFAULT_GOAL := all #tells make that typing bare make should build all
$(OUT)/UART_floorplan.odb : synth/UART_nangate45.v scripts/floorplan.tcl $(SDC)
	$(OPENROAD) scripts/floorplan.tcl | tee $(OUT)/floorplan.log

$(OUT)/UART_pdn.odb: $(OUT)/UART_floorplan.odb scripts/pdn.tcl
	$(OPENROAD) scripts/pdn.tcl | tee $(OUT)/pdn.log

$(OUT)/UART_iop.odb: $(OUT)/UART_pdn.odb scripts/io_placement.tcl
	$(OPENROAD) scripts/io_placement.tcl | tee $(OUT)/io_placement.log

$(OUT)/UART_global_place.odb: $(OUT)/UART_iop.odb scripts/global_placement.tcl $(SDC)
	$(OPENROAD) scripts/global_placement.tcl | tee $(OUT)/global_placement.log

$(OUT)/UART_detailed_place.odb: $(OUT)/UART_global_place.odb scripts/detailed_placement.tcl $(SDC)
	$(OPENROAD) scripts/detailed_placement.tcl | tee $(OUT)/detailed_placement.log

$(OUT)/UART_cts.odb: $(OUT)/UART_detailed_place.odb scripts/cts.tcl $(SDC)
	$(OPENROAD) scripts/cts.tcl | tee $(OUT)/cts.log

$(OUT)/UART_global_route.odb: $(OUT)/UART_cts.odb scripts/global_route.tcl $(SDC)
	$(OPENROAD) scripts/global_route.tcl | tee $(OUT)/global_route.log

$(OUT)/UART_detailed_route.odb: $(OUT)/UART_global_route.odb scripts/detailed_route.tcl $(SDC)
	$(OPENROAD) scripts/detailed_route.tcl | tee $(OUT)/detailed_route.log

$(OUT)/UART_final.odb: $(OUT)/UART_detailed_route.odb scripts/signoff.tcl $(SDC)
	$(OPENROAD) scripts/signoff.tcl | tee $(OUT)/signoff.log

$(OUT)/UART_final.gds: $(OUT)/UART_final.odb scripts/def_to_gds.py $(OUT)/FreePDK45.lyt
	$(KLAYOUT) -zz -r scripts/def_to_gds.py | tee $(OUT)/gds_merge.log

$(OUT)/UART_drc.lyrdb: $(OUT)/UART_final.gds scripts/run_drc.py
	$(KLAYOUT) -zz -r scripts/run_drc.py | tee $(OUT)/drc.log

$(OUT)/ir_drop.log: $(OUT)/UART_final.odb scripts/ir_drop.tcl $(SDC)
	$(OPENROAD) scripts/ir_drop.tcl | tee $(OUT)/ir_drop.log

sim/uart_gls: $(OUT)/UART_final.odb sim/nangate45_cells.v sim/UART_loopback_tb.sv
	$(IVERILOG) -g2012 -o sim/uart_gls sim/nangate45_cells.v $(OUT)/UART_final.v sim/UART_loopback_tb.sv
	$(VVP) sim/uart_gls
.PHONY: all floorplan pdn iop place cts grt drt signoff gds drc ir_drop gls
all: $(OUT)/UART_drc.lyrdb $(OUT)/ir_drop.log sim/uart_gls

  
floorplan: $(OUT)/UART_floorplan.odb

  
pdn: $(OUT)/UART_pdn.odb

  
iop: $(OUT)/UART_iop.odb

  
place: $(OUT)/UART_detailed_place.odb

  
cts: $(OUT)/UART_cts.odb

  
grt: $(OUT)/UART_global_route.odb

  
drt: $(OUT)/UART_detailed_route.odb

  
signoff: $(OUT)/UART_final.odb

  
gds: $(OUT)/UART_final.gds

  
drc: $(OUT)/UART_drc.lyrdb

  
ir_drop: $(OUT)/ir_drop.log

  
gls: sim/uart_gls