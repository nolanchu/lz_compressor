# report_paths.tcl - Detailed critical path analysis for LZ E2E design
# Usage: quartus_sta -t report_paths.tcl lz_timing
#    OR: quartus_sta -t report_paths.tcl (uses default project)

# Get project name from command line or use default
set project_name "lz_timing"
if {$argc >= 1} {
    set project_name [lindex $argv 0]
}

puts "Opening project: $project_name"
project_open $project_name

# Load the timing netlist
create_timing_netlist
read_sdc ${project_name}.sdc
update_timing_netlist

puts "============================================================"
puts "TOP 20 WORST SETUP PATHS (reg-to-reg)"
puts "============================================================"
report_timing -setup -npaths 20 -detail full_path \
    -file worst_paths.rpt

puts ""
puts "============================================================"
puts "WORST PATHS GROUPED BY SOURCE REGISTER"
puts "============================================================"
report_timing -setup -npaths 50 -detail full_path \
    -panel_name "By Source" \
    -file worst_by_source.rpt

puts ""
puts "============================================================"
puts "REG-TO-REG SETUP SLACK HISTOGRAM"
puts "============================================================"
report_timing -setup -npaths 100 -detail summary \
    -file reg2reg_setup.rpt

puts ""
puts "============================================================"
puts "WORST PATHS IN DECOMPRESSOR ONLY"
puts "============================================================"
# Paths within the decompressor module
report_timing -setup -npaths 20 -detail full_path \
    -from [get_registers {*u_decompressor*}] \
    -to   [get_registers {*u_decompressor*}] \
    -file decomp_internal_paths.rpt

puts ""
puts "============================================================"
puts "WORST PATHS: DECOMPRESSOR -> ADAPTER (feedback)"
puts "============================================================"
report_timing -setup -npaths 10 -detail full_path \
    -from [get_registers {*u_decompressor*}] \
    -to   [get_registers {*u_adapter*}] \
    -file decomp_to_adapter.rpt

puts ""
puts "============================================================"
puts "WORST PATHS: ADAPTER -> DECOMPRESSOR"
puts "============================================================"
report_timing -setup -npaths 10 -detail full_path \
    -from [get_registers {*u_adapter*}] \
    -to   [get_registers {*u_decompressor*}] \
    -file adapter_to_decomp.rpt

puts ""
puts "============================================================"
puts "WORST PATHS: COMPRESSOR INTERNAL"
puts "============================================================"
report_timing -setup -npaths 10 -detail full_path \
    -from [get_registers {*u_compressor*}] \
    -to   [get_registers {*u_compressor*}] \
    -file compressor_internal_paths.rpt

puts ""
puts "============================================================"
puts "SUMMARY OF FAILING ENDPOINTS BY MODULE"
puts "============================================================"
report_timing -setup -npaths 1 -detail summary \
    -to [get_registers {*u_decompressor*}] \
    -file decomp_summary.rpt

report_timing -setup -npaths 1 -detail summary \
    -to [get_registers {*u_compressor*}] \
    -file compressor_summary.rpt

report_timing -setup -npaths 1 -detail summary \
    -to [get_registers {*u_adapter*}] \
    -file adapter_summary.rpt

puts ""
puts "Reports written to:"
puts "  worst_paths.rpt            - Top 20 worst paths overall"
puts "  worst_by_source.rpt        - Top 50 paths grouped by source"
puts "  reg2reg_setup.rpt          - Setup slack histogram"
puts "  decomp_internal_paths.rpt  - Decompressor internal paths"
puts "  decomp_to_adapter.rpt      - Decompressor -> adapter paths"
puts "  adapter_to_decomp.rpt      - Adapter -> decompressor paths"
puts "  compressor_internal_paths.rpt - Compressor internal paths"
puts "  decomp_summary.rpt         - Decompressor endpoint summary"
puts "  compressor_summary.rpt     - Compressor endpoint summary"
puts "  adapter_summary.rpt        - Adapter endpoint summary"
puts ""
puts "============================================================"
puts "QUICK SUMMARY"
puts "============================================================"
report_timing -setup -npaths 5

puts ""
puts "Closing project..."
project_close
