# Design name (top module)
set ::env(DESIGN_NAME) alu_registered

# Location of Verilog files
set ::env(VERILOG_FILES) [glob $::env(DESIGN_DIR)/src/*.v]

# Clock configuration
set ::env(CLOCK_PORT) clk
set ::env(CLOCK_PERIOD) 10.0
set ::env(BASE_SDC_FILE) $::env(DESIGN_DIR)/base.sdc
# Floorplan settings
set ::env(FP_CORE_UTIL) 40
set ::env(PL_TARGET_DENSITY) 0.50
