create_clock -name clk -period 4.000 [get_ports {clk}]

# Core-only closure for timing harness
set_false_path -from [get_ports {*}] -to [get_registers *]
set_false_path -from [get_registers *] -to [get_ports {*}]

# Ignore async reset timing in this harness
set_false_path -from [get_ports {rst_n}]
