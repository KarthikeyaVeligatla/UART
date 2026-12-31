import sys
import pya

sys.path.append("/home/karthikeya/OpenROAD-flow-scripts/flow/util")
import klayout_drc

rc = klayout_drc.main([
    "--deck=/home/karthikeya/OpenROAD-flow-scripts/flow/platforms/nangate45/drc/FreePDK45_drc.py",
    "--in-gds=results/floorplan/UART_final.gds",
    "--report-file=/home/karthikeya/VLSI_Projects/hp/UART/results/floorplan/UART_drc.lyrdb",
])
sys.exit(rc)
