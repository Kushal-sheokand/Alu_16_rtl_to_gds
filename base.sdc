# ==========================================================
# Clock Definition (100 MHz)
# ==========================================================
create_clock -name clk -period 10 [get_ports clk]

# ==========================================================
# Clock Uncertainty (jitter + skew margin)
# ==========================================================
set_clock_uncertainty 0.2 [get_clocks clk]

# ==========================================================
# Input Delays (relative to clock)
# Exclude clk and reset
# ==========================================================
set_input_delay 2 -clock clk [get_ports {A_in[*] B_in[*] ALU_Sel_in[*]}]

# Reset is asynchronous → no timing constraint needed
set_false_path -from [get_ports rst_n]

# ==========================================================
# Output Delays
# ==========================================================
set_output_delay 2 -clock clk \
    [get_ports {ALU_Out_reg[*] CarryOut_reg Overflow_reg}]

# ==========================================================
# Driving Cell (input transition modeling)
# ==========================================================
set_driving_cell -lib_cell sky130_fd_sc_hd__inv_2 \
    [get_ports {A_in[*] B_in[*] ALU_Sel_in[*]}]

# ==========================================================
# Load Capacitance (output load modeling)
# ==========================================================
set_load 0.1 \
    [get_ports {ALU_Out_reg[*] CarryOut_reg Overflow_reg}]

# ==========================================================
# Clock Transition (slew)
# ==========================================================
set_clock_transition 0.1 [get_clocks clk]
