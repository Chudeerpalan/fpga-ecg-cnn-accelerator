# verify_arty_a7.tcl
# Automation script to verify simulation, synthesis, and implementation on Arty A7

# Create reports directory
file mkdir reports

# Override start_gui to prevent blocking in batch mode
proc start_gui {} {}

# Source project creation script
puts "--- Creating Vivado Project ---"
source scripts/create_project_arty_a7.tcl

# 1. Run Behavioral Simulation
puts "--- Running Behavioral Simulation ---"

# Copy weight hex files to simulation directory to ensure xsim finds them on startup
set sim_dir "./vivado_project/ecg_cnn_arty_a7.sim/sim_1/behav/xsim"
file mkdir $sim_dir
foreach hex_file [glob -nocomplain weights/*.hex] {
    file copy -force $hex_file $sim_dir/
}
puts "Copied hex files to $sim_dir"

launch_simulation

# Run simulation
run all
puts "--- Simulation Finished ---"

# 2. Run Synthesis
puts "--- Running Synthesis ---"
launch_runs synth_1 -jobs 4
wait_on_run synth_1
set synth_status [get_property STATUS [get_runs synth_1]]
puts "Synthesis Status: $synth_status"
if {[string first "ERROR" $synth_status] != -1 || [string first "Failed" $synth_status] != -1} {
    puts "ERROR: Synthesis failed!"
    exit 1
}

# 3. Run Implementation
puts "--- Running Implementation ---"
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
set impl_status [get_property STATUS [get_runs impl_1]]
puts "Implementation Status: $impl_status"
if {[string first "ERROR" $impl_status] != -1 || [string first "Failed" $impl_status] != -1} {
    puts "ERROR: Implementation failed!"
    exit 1
}

# 4. Open Implemented Design and Generate Reports
puts "--- Generating Reports ---"
open_run impl_1
report_utilization -file reports/utilization.rpt
report_timing_summary -delay_type min_max -report_unconstrained -check_timing_verbose -max_paths 10 -input_pins -file reports/timing_summary.rpt
report_drc -file reports/drc.rpt

# 5. Extract and print summary statistics
set wns [get_property STATS.WNS [get_runs impl_1]]
set lut [llength [get_cells -hierarchical -filter {PRIMITIVE_GROUP == LUT}]]
set ff  [llength [get_cells -hierarchical -filter {PRIMITIVE_GROUP == register}]]
set dsp [llength [get_cells -hierarchical -filter {PRIMITIVE_GROUP == mult || PRIMITIVE_GROUP == dsp}]]
set bram [llength [get_cells -hierarchical -filter {PRIMITIVE_GROUP == block_ram || PRIMITIVE_GROUP == bram}]]

puts "===================================================="
puts " VERIFICATION RESULTS:"
puts "===================================================="
puts "  LUTs: $lut"
puts "  FFs:  $ff"
puts "  DSPs: $dsp"
puts "  BRAM: $bram"
puts "  WNS:  $wns ns"
puts "===================================================="

if {$wns < 0} {
    puts "ERROR: Timing constraints violated! WNS is negative ($wns ns)."
    exit 1
} else {
    puts "SUCCESS: Timing constraints met! WNS is positive ($wns ns)."
}

exit 0
