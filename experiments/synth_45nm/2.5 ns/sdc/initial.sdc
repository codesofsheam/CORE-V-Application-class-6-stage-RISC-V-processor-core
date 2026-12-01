current_design cva6
create_clock -name clk_i -period 2.5 [get_ports clk_i]
set_clock_uncertainty .01 -setup [all_clocks]
set_clock_uncertainty 0 -hold  [all_clocks]
set_clock_transition  .1        [all_clocks]
set_false_path -from [get_ports rst_ni]
puts "Configuring Input/Outputs Delays..."
set non_clk_inputs [all_inputs -no_clocks]
set_input_delay  -max [expr 2 * 0.20] -clock clk_i $non_clk_inputs
set_input_delay  -min 0.0 -clock clk_i $non_clk_inputs
set_output_delay -max [expr 2 * 0.20] -clock clk_i [all_outputs]
set_output_delay -min 0.0 -clock clk_i [all_outputs]
