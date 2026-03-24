# Slack Histogram Analysis Script for Quartus TimeQuest
# Usage: quartus_sta lz_timing --report_script=slack_histogram.tcl

load_package report
load_report

create_timing_netlist

# Report slack histogram for setup timing
# This shows distribution of timing margins across all paths
report_timing -setup -nworst 1 -panel_name "Setup Slack Histogram"

# Report setup summary by clock
foreach_in_collection clk [get_clocks] {
    set clk_name [get_clock_info -name $clk]
    puts "\n=== Setup Slack Summary for $clk_name ==="
    report_timing -from $clk -to $clk -setup -npaths 1 \
        -panel_name "Setup Summary: $clk_name"
}

# Report minimum pulse width (clock quality check)
report_min_pulse_width -nworst 10 -panel_name "Minimum Pulse Width" \
    -file output_files/min_pulse_width.txt

# Report metastability (if applicable)
if {[catch {report_metastability -file output_files/metastability.txt}]} {
    puts "No metastability analysis available (expected for pure timing run)"
}

# Report unconstrained paths (should be none for proper constraints)
report_ucp -panel_name "Unconstrained Paths" \
    -file output_files/unconstrained_paths.txt

delete_timing_netlist

puts "\nSlack analysis complete!"
puts "Check output_files/ for detailed reports"
