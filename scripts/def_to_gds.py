import sys

import pya

sys.path.append("/home/karthikeya/OpenROAD-flow-scripts/flow/util")
from def2stream import merge_gds

errors = merge_gds(
    pya_mod=pya,
    tech_file="results/floorplan/FreePDK45.lyt",
    layer_map="",
    in_def="results/floorplan/UART_final.def",
    design_name="UART",
    in_files="/home/karthikeya/OpenROAD-flow-scripts/flow/platforms/nangate45/gds/NangateOpenCellLibrary.gds",
    seal_file="",
    out_file="results/floorplan/UART_final.gds",
)
sys.exit(errors)
