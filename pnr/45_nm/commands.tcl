
set DESIGN       "cva6"
set LIB_DIR      "../lib"
set LEF_DIR      "../lef"
set QRC_DIR      "../qrc"
set OUT_DIR       "./outputs"
set RPT_DIR      "./reports"
set DB_DIR       "./database"
set MERGE_GDS_LIST [list \
    "../gds/gsclib045_lvt.gds" \
]





set init_pwr_net VDD
set init_gnd_net VSS
set init_lef_file {../lef/gsclib045_tech.lef ../lef/gsclib045_lvt_macro.lef}
set init_design_settop 0
set init_verilog ../synth/outputs/cva6_synthesized_netlist.v

set init_mmmc_file cva6.view

file mkdir $OUT_DIR
file mkdir $RPT_DIR
file mkdir $DB_DIR
init_design


getIoFlowFlag
setIoFlowFlag 0

floorPlan -site CoreSite -s 3170 3170 500 500 500 500
uiSetTool select
getIoFlowFlag
fit


globalNetConnect VDD -type pg_pin -pin VDD -all -verbose
globalNetConnect VSS -type pg_pin -pin VSS -all -verbose

#pinEditor
setPinAssignMode -pinEditInBatch true

set xmin 500.0
set ymin 500.08
set xmax 3670.0
set ymax 3670.04

set all_placed {}

proc spread_group {pattern side layers x1 y1 x2 y2 {pin_width 0.08} {use_clock 0}} {
  global all_placed
  set pins [lsort -dictionary [dbGet top.terms.name $pattern]]
  set n [llength $pins]
  if {$n == 0} { return }

  set num_layers [llength $layers]
  set idx 0
  foreach p $pins {
    set lyr [lindex $layers [expr {$idx % $num_layers}]]
    if {$n == 1} {
      set px [format "%.3f" [expr {($x1 + $x2) / 2.0}]]
      set py [format "%.3f" [expr {($y1 + $y2) / 2.0}]]
    } else {
      set frac [expr {double($idx) / double($n - 1)}]
      set px [format "%.3f" [expr {$x1 + $frac * ($x2 - $x1)}]]
      set py [format "%.3f" [expr {$y1 + $frac * ($y2 - $y1)}]]
    }

    if {$use_clock} {
      editPin -use CLOCK -pinWidth $pin_width -pinDepth 0.25 -fixedPin 1 -fixOverlap 1 \
        -side $side -layer $lyr -assign [list $px $py] -pin $p
    } else {
      editPin -pinWidth $pin_width -pinDepth 0.25 -fixedPin 1 -fixOverlap 1 \
        -side $side -layer $lyr -assign [list $px $py] -pin $p
    }
    lappend all_placed $p
    incr idx
  }
}

# 1. Clock on Metal 9 (Left = odd)
spread_group "clk_i"          Left   9       $xmin 600.0   $xmin 650.0    0.16 1

# 2. Reset on Metal 8 (Bottom = even)
spread_group "rst_ni"         Bottom 8       600.0 $ymin   650.0 $ymin    0.08 0

# 3. Left edge -> ODD layers (< 8): {3 5 7}
spread_group "noc_resp_i*"    Left   {3 5 7} $xmin 700.0   $xmin 2300.0
spread_group "hart_id_i*"     Left   {3 5 7} $xmin 2350.0  $xmin 3550.0

# 4. Right edge -> ODD layers (< 8): {3 5 7}
spread_group "noc_req_o*"     Right  {3 5 7} $xmax 600.0   $xmax 1900.0
spread_group "rvfi_probes_o*" Right  {3 5 7} $xmax 1950.0  $xmax 3580.0

# 5. Top edge -> EVEN layers (< 8): {2 4 6}
spread_group "cvxif_req_o*"   Top    {2 4 6} 600.0  $ymax  2400.0 $ymax
spread_group "irq_i*"         Top    {2 4 6} 2450.0 $ymax  3100.0 $ymax
spread_group "time_irq_i"     Top    {2 4 6} 3150.0 $ymax  3250.0 $ymax
spread_group "ipi_i"          Top    {2 4 6} 3300.0 $ymax  3450.0 $ymax

# 6. Bottom edge -> EVEN layers (< 8): {2 4 6}
spread_group "cvxif_resp_i*"  Bottom {2 4 6} 700.0  $ymin  2300.0 $ymin
spread_group "boot_addr_i*"   Bottom {2 4 6} 2350.0 $ymin  3350.0 $ymin
spread_group "debug_req_i"    Bottom {2 4 6} 3400.0 $ymin  3550.0 $ymin

# 7. Any remaining top-level terms not matched above: odd on Right, even on Top
array set placed_map {}
foreach p $all_placed {
  set placed_map($p) 1
}

set rem_pins {}
foreach p [lsort -unique [dbGet top.terms.name]] {
  if {$p ne "" && $p ne "0x0" && ![info exists placed_map($p)]} {
    lappend rem_pins $p
  }
}
set rem_pins [lsort -dictionary $rem_pins]

if {[llength $rem_pins] > 0} {
  set half [expr {[llength $rem_pins] / 2}]
  set odd_rem  [lrange $rem_pins 0 [expr {$half - 1}]]
  set even_rem [lrange $rem_pins $half end]

  set idx 0
  set n_odd [llength $odd_rem]
  foreach p $odd_rem {
    set lyr [lindex {3 5 7} [expr {$idx % 3}]]
    set frac [expr {$n_odd == 1 ? 0.5 : double($idx) / double($n_odd - 1)}]
    set py [format "%.3f" [expr {600.0 + $frac * (3550.0 - 600.0)}]]
    editPin -pinWidth 0.08 -pinDepth 0.25 -fixedPin 1 -fixOverlap 1 \
      -side Right -layer $lyr -assign [list $xmax $py] -pin $p
    lappend all_placed $p
    incr idx
  }

  set idx 0
  set n_even [llength $even_rem]
  foreach p $even_rem {
    set lyr [lindex {2 4 6} [expr {$idx % 3}]]
    set frac [expr {$n_even == 1 ? 0.5 : double($idx) / double($n_even - 1)}]
    set px [format "%.3f" [expr {600.0 + $frac * (3550.0 - 600.0)}]]
    editPin -pinWidth 0.08 -pinDepth 0.25 -fixedPin 1 -fixOverlap 1 \
      -side Top -layer $lyr -assign [list $px $ymax] -pin $p
    lappend all_placed $p
    incr idx
  }
}

# 8. Exit batch mode and summarize placed pins
setPinAssignMode -pinEditInBatch false
puts "Total placed pins by script: [llength [lsort -unique $all_placed]]"

checkPinAssignment



#add_powerRing


set sprCreateIeRingOffset 1.0
set sprCreateIeRingThreshold 1.0
set sprCreateIeRingJogDistance 1.0
set sprCreateIeRingLayers {}
set sprCreateIeRingOffset 1.0
set sprCreateIeRingThreshold 1.0
set sprCreateIeRingJogDistance 1.0
set sprCreateIeRingLayers {}
set sprCreateIeStripeWidth 10.0
set sprCreateIeStripeThreshold 1.0
set sprCreateIeStripeWidth 10.0
set sprCreateIeStripeThreshold 1.0
set sprCreateIeRingOffset 1.0
set sprCreateIeRingThreshold 1.0
set sprCreateIeRingJogDistance 1.0
set sprCreateIeRingLayers {}
set sprCreateIeStripeWidth 10.0
set sprCreateIeStripeThreshold 1.0
setAddRingMode -ring_target default -extend_over_row 0 -ignore_rows 0 -avoid_short 0 -skip_crossing_trunks none -stacked_via_top_layer Metal11 -stacked_via_bottom_layer Metal1 -via_using_exact_crossover_size 1 -orthogonal_only true -skip_via_on_pin {  standardcell } -skip_via_on_wire_shape {  noshape }
addRing -nets {VDD VSS} -type core_rings -follow core -layer {top Metal11 bottom Metal11 left Metal10 right Metal10} -width {top 100 bottom 100 left 100 right 100} -spacing {top 60 bottom 60 left 60 right 60} -offset {top 40 bottom 40 left 40 right 40} -center 0 -threshold 0 -jog_distance 0 -snap_wire_center_to_grid None


set sprCreateIeRingOffset 1.0
set sprCreateIeRingThreshold 1.0
set sprCreateIeRingJogDistance 1.0
set sprCreateIeRingLayers {}
set sprCreateIeRingOffset 1.0
set sprCreateIeRingThreshold 1.0
set sprCreateIeRingJogDistance 1.0
set sprCreateIeRingLayers {}
set sprCreateIeStripeWidth 10.0
set sprCreateIeStripeThreshold 1.0
set sprCreateIeStripeWidth 10.0
set sprCreateIeStripeThreshold 1.0
set sprCreateIeRingOffset 1.0
set sprCreateIeRingThreshold 1.0
set sprCreateIeRingJogDistance 1.0
set sprCreateIeRingLayers {}
set sprCreateIeStripeWidth 10.0
set sprCreateIeStripeThreshold 1.0
# Vertical power stripes on Metal10 (across 200 core width)
setAddStripeMode -ignore_block_check false -break_at none -route_over_rows_only false -rows_without_stripes_only false -extend_to_closest_target none -stop_at_last_wire_for_area false -partial_set_thru_domain false -ignore_nondefault_domains false -trim_antenna_back_to_shape none -spacing_type edge_to_edge -spacing_from_block 0 -stripe_min_length stripe_width -stacked_via_top_layer Metal11 -stacked_via_bottom_layer Metal1 -via_using_exact_crossover_size false -split_vias false -orthogonal_only true -allow_jog { padcore_ring  block_ring } -skip_via_on_pin {  standardcell } -skip_via_on_wire_shape {  noshape   }
addStripe -nets {VDD VSS} -layer Metal10 -direction vertical -width 80 -spacing 40 -number_of_sets 3 -start_from left -start_offset 150 -stop_offset 150 -switch_layer_over_obs false -max_same_layer_jog_length 2 -padcore_ring_top_layer_limit Metal11 -padcore_ring_bottom_layer_limit Metal1 -block_ring_top_layer_limit Metal11 -block_ring_bottom_layer_limit Metal1 -use_wire_group 0 -snap_wire_center_to_grid None

# Horizontal power stripes on Metal11 (across 180 core height)
setAddStripeMode -ignore_block_check false -break_at none -route_over_rows_only false -rows_without_stripes_only false -extend_to_closest_target none -stop_at_last_wire_for_area false -partial_set_thru_domain false -ignore_nondefault_domains false -trim_antenna_back_to_shape none -spacing_type edge_to_edge -spacing_from_block 0 -stripe_min_length stripe_width -stacked_via_top_layer Metal11 -stacked_via_bottom_layer Metal1 -via_using_exact_crossover_size false -split_vias false -orthogonal_only true -allow_jog { padcore_ring  block_ring } -skip_via_on_pin {  standardcell } -skip_via_on_wire_shape {  noshape   }
addStripe -nets {VDD VSS} -layer Metal11 -direction horizontal -width 80 -spacing 40 -number_of_sets 3 -start_from left -start_offset 150 -stop_offset 150 -switch_layer_over_obs false -max_same_layer_jog_length 2 -padcore_ring_top_layer_limit Metal11 -padcore_ring_bottom_layer_limit Metal1 -block_ring_top_layer_limit Metal11 -block_ring_bottom_layer_limit Metal1 -use_wire_group 0 -snap_wire_center_to_grid None

setSrouteMode -viaConnectToShape { stripe }
sroute -connect { blockPin padPin corePin floatingStripe } -layerChangeRange { Metal1(1) Metal1(1) } -blockPinTarget { nearestTarget } -padPinPortConnect { allPort oneGeom } -padPinTarget { nearestTarget } -corePinTarget { firstAfterRowEnd } -floatingStripeTarget { blockring padring ring stripe ringpin blockpin followpin } -allowJogging 0 -crossoverViaLayerRange { Metal1(1) Metal11(11) } -nets { VDD VSS } -allowLayerChange 0 -blockPin useLef -targetViaLayerRange { Metal1(1) Metal11(11) }




editPowerVia -skip_via_on_pin Standardcell -bottom_layer Metal1 -nets {VDD VSS} -add_vias 1 -top_layer Metal11
set sprEpvLayers {}


addEndCap -preCap FILL8LVT -postCap FILL8LVT -prefix ENDCAP

#better to use gui

addWellTap -cell FILL16LVT -cellInterval 1500 -fixedGap -inRowOffset 400 -prefix WELLTAP


globalNetConnect VDD -type pg_pin -pin VDD -all -verbose
globalNetConnect VSS -type pg_pin -pin VSS -all -verbose






place_opt_design

create_ccopt_clock_tree_spec


clock_opt_design


optDesign -postCTS
timeDesign -postCTS

report_ccopt_clock_trees > ${RPT_DIR}/04_cts_clock_trees.rpt
report_ccopt_skew_groups > ${RPT_DIR}/04_cts_skew.rpt
report_timing -max_paths 5 > ${RPT_DIR}/04_post_cts_timing.rpt



checkPlace > ${RPT_DIR}/03_check_place.rpt
report_timing -max_paths 10 > ${RPT_DIR}/03_pre_cts_timing.rpt

saveDesign ${DESIGN}_placed.enc -tcon -rc -verilog -def -libs

globalNetConnect VDD -pin VDD -instanceBasename * -verbose
globalNetConnect VSS -pin VSS -instanceBasename * -verbose



setNanoRouteMode -drouteFixAntenna true
setNanoRouteMode -routeAntennaCellName ANTENNA
setNanoRouteMode -routeWithViaInPin true

routeDesign
setAnalysisMode -analysisType onChipVariation

optDesign -postRoute
optDesign -postRoute -drv

optDesign -postRoute -hold



timeDesign -postRoute
verifyConnectivity


verify_drc
verifyPowerVia
verify_drc > ${RPT_DIR}/05_route_drc.rpt
report_timing -max_paths 5 > ${RPT_DIR}/05_post_route_timing.rpt

saveDesign ${DESIGN}_routed_verified.enc -tcon -rc -verilog -def -libs

# ==============================================================================
# 6. SIGN-OFF & TAPE-OUT EXPORTS
# ==============================================================================
puts "--- STAGE 6: Filler Placement & Export Sign-off Files ---"

# Add Standard Cell Filler Cells (To complete N/P-well connectivity)
addFiller -cell {FILL64HVT FILL32HVT FILL16HVT FILL8HVT FILL4HVT FILL2HVT FILL64LVT FILL32LVT FILL16LVT FILL8LVT FILL4LVT FILL2LVT} -prefix FILLER -fitGap
#Clean up any minor M1/via collisions caused by the newly inserted fillers and incrementally routes any newly added or modified nets
ecoRoute -target



# Final Verification Checks
verify_drc -report ${RPT_DIR}/06_final_drc.rpt
verifyConnectivity -type all -report ${RPT_DIR}/06_final_connectivity.rpt
report_power > ${RPT_DIR}/06_final_power.rpt
report_area > ${RPT_DIR}/06_final_area.rpt
verify_antenna
# Extract Parasitic RC values
extractRC
# 1. Export Parasitic SPEF (for post-layout STA / Tempus / if you dont have quantus)

rcOut -rc_corner best_wires -spef ${OUT_DIR}/${DESIGN}_best_wires.spef
rcOut -rc_corner worst_wires -spef ${OUT_DIR}/${DESIGN}_worst_wires.spef
rcOut -rc_corner typ_wires -spef ${OUT_DIR}/${DESIGN}_typ_wires.spef

summaryReport -outFile core_info.rpt
# 2. Export Post-Layout Gate-Level Verilog Netlist


saveNetlist ${OUT_DIR}/${DESIGN}_innovus_final.v
saveNetlist -includePowerGround ${OUT_DIR}/${DESIGN}_power_ground_added_innovus_final.v
write_sdc ${OUT_DIR}/${DESIGN}_signoff.sdc
# 3. Export Full Physical DEF (Floorplan + Netlist + Routing)
defOut -floorplan -netlist -routing ${OUT_DIR}/${DESIGN}_final.def
# 4. Export Final GDSII Layout (for DRC/LVS & Foundry Tapeout)
#streamOut ${OUT_DIR}/${DESIGN}_final.gds -units 2000 -mode ALL

streamOut ${DESIGN}_final.gds -mapFile $MAP/streamOut.map -libName DesignLib -units 2000 -mode ALL -merge $MERGE_GDS_LIST

#(Note: Always match -units to your LEF database units—if your LEF uses 2000, use -units 2000.)
#When you run streamOut in Innovus, Innovus normally exports standard cells as empty boundary boxes unless 
#you merge the standard-cell GDS files. If you want to see every transistor, poly gate, and internal cell 
#metal inside your 3D view (not just the top-level routing wires), pass -merge with your standard cell 
#library's .gds file Example: streamOut ${DESIGN}_final.gds -mapFile streamOut.map -libName DesignLib -units 4000 -mode ALL -merge $MERGE_GDS_LIST
# 5. Save Final Complete Innovus Database
saveDesign ${DESIGN}_final_signoff.enc -tcon -rc -verilog -def -libs


puts "=========================================================================="
puts "Innovus Physical Design Flow Completed Successfully!"
puts "=========================================================================="
