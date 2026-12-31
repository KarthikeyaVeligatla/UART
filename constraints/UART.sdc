# ============================================================
# UART ASIC Timing Constraints
# Technology : Nangate45
# Clock      : 100 MHz
# Period     : 10 ns
# ============================================================

# Primary clock
create_clock -name sys_clk -period 10.000 [get_ports clk]

# Clock assumptions (provisional)
set_clock_uncertainty 0.100 [get_clocks sys_clk]
set_clock_transition  0.100 [get_clocks sys_clk]

# Input delays (provisional external interface assumptions)
set_input_delay -clock sys_clk -max 1.000 \
    [get_ports {rst tx_start tx_data[*]}]

set_input_delay -clock sys_clk -min 0.200 \
    [get_ports {rst tx_start tx_data[*]}]

# Input transition
set_input_transition 0.100 \
    [get_ports {rst tx_start tx_data[*] rx}]

# Asynchronous RX input
# Exclude only paths originating at external RX.
set_false_path -from [get_ports rx]

# Output delays (provisional external interface assumptions)
set_output_delay -clock sys_clk -max 1.000 \
    [get_ports {tx busy rx_data[*] rx_valid}]

set_output_delay -clock sys_clk -min 0.200 \
    [get_ports {tx busy rx_data[*] rx_valid}]

# Output load: 5 fF (provisional)
set_load 5.0 \
    [get_ports {tx busy rx_data[*] rx_valid}]

