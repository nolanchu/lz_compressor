# Critical Path Analysis Script for Quartus TimeQuest
# Usage: quartus_sta lz_timing --report_script=critical_paths.tcl

# Load reporting helpers. In --report_script mode Quartus already owns the
# timing netlist lifecycle, so avoid create/delete_timing_netlist here.
load_package report

# Report worst-case setup paths (limiting Fmax)
report_timing -setup -npaths 10 -detail full_path -panel_name "Top 10 Critical Paths (Setup)" -file output_files/critical_paths_setup.txt

# Report worst-case hold paths
report_timing -hold -npaths 10 -detail full_path -panel_name "Top 10 Critical Paths (Hold)" -file output_files/critical_paths_hold.txt

# Report by clock domain
foreach_in_collection clk [get_clocks] {
    set clk_name [get_clock_info -name $clk]
    report_timing -from $clk -to $clk -setup -npaths 5 -detail full_path \
        -panel_name "Critical Paths for $clk_name" \
        -file output_files/critical_paths_${clk_name}.txt
}

# Report datapath-only timing when supported by this TimeQuest invocation.
if {[llength [info commands report_datapath]] > 0} {
    report_datapath -npaths 10 -detail full_path \
        -panel_name "Top 10 Datapath Delays" \
        -file output_files/datapath_delays.txt
} else {
    puts "Skipping report_datapath: command not available in this Quartus flow"
}

# Report clock summary
report_clock_fmax_summary -panel_name "Clock Fmax Summary" \
    -file output_files/fmax_summary.txt

puts "Critical path reports generated in output_files/"
puts "  - critical_paths_setup.txt: Top 10 setup-critical paths"
puts "  - critical_paths_hold.txt: Top 10 hold-critical paths"
puts "  - datapath_delays.txt: Longest combinational paths (if supported)"
puts "  - fmax_summary.txt: Fmax by clock domain"
