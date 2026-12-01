###############################################################################
# Paths are relative to the folder where you run the tool, not  where this script lives. (if relative paths are used)

# =============================================================================
# 1. Path Definitions & Directory Setup
# =============================================================================
set DESIGN "cva6"
set RTL_DIR "../rtl"
set LIB_DIR "../LIB/"
set LEF_DIR "../LEF/"
set TLEF_DIR "../techlef/"
set QRC_DIR "../qrc"
set SDC_DIR "../sdc"


# Output Folder Hierarchy
set RPT_DIR "./reports"
set OUT_DIR "./outputs"
file mkdir $RPT_DIR
file mkdir $OUT_DIR


# Baseline Libraries
set LIB_LIST {asap7sc7p5t_AO_SLVT_FF_nldm_211120.lib asap7sc7p5t_AO_SLVT_SS_nldm_211120.lib asap7sc7p5t_AO_SLVT_TT_nldm_211120.lib asap7sc7p5t_INVBUF_SLVT_FF_nldm_220122.lib asap7sc7p5t_INVBUF_SLVT_SS_nldm_220122.lib asap7sc7p5t_INVBUF_SLVT_TT_nldm_220122.lib asap7sc7p5t_OA_SLVT_FF_nldm_211120.lib asap7sc7p5t_OA_SLVT_SS_nldm_211120.lib asap7sc7p5t_OA_SLVT_TT_nldm_211120.lib asap7sc7p5t_SEQ_SLVT_FF_nldm_220123.lib asap7sc7p5t_SEQ_SLVT_SS_nldm_220123.lib asap7sc7p5t_SEQ_SLVT_TT_nldm_220123.lib asap7sc7p5t_SIMPLE_SLVT_FF_nldm_211120.lib asap7sc7p5t_SIMPLE_SLVT_SS_nldm_211120.lib asap7sc7p5t_SIMPLE_SLVT_TT_nldm_211120.lib}

set LEF_LIST {asap7_tech_4x_201209.lef asap7sc7p5t_28_SL_4x_220121a.lef}



# Configure Search Paths(list... use korle naming e space thakleo jhamela hobe na)
set_db init_lib_search_path "$LIB_DIR $LEF_DIR $TLEF_DIR"
set_db init_hdl_search_path $RTL_DIR
set_db library $LIB_LIST
set_db lef_library $LEF_LIST
#For any warning or error, this feature dedicatedly track exactly which file, line number, and column number of RTL has the issue.(it finds exact position).
set_db hdl_track_filename_row_col true


read_libs $LIB_LIST

# Physical LEF Files (Tech LEF MUST be listed first)(first teh lef then macro lef)

read_physical -lef $LEF_LIST


set_db qrc_tech_file "${QRC_DIR}/qrcTechFile_typ03_scaled4xV06"
######################################################################################################################################
set_db syn_generic_effort high
set_db syn_map_effort     high
set_db syn_opt_effort	  extreme

set_db lp_power_analysis_effort high
set_db power_optimization_effort high
set_db design_power_effort high

set_db lp_insert_clock_gating true

# =============================================================================
# 3. Read RTL Source Files
# =============================================================================
#Multiple modules with multiple .v. list them in filelist.f
read_hdl -sv -f "${RTL_DIR}/vivado_flist.f"

elaborate $DESIGN




# =============================================================================
# 5. SDC Constraints Application & Verification
# =============================================================================
read_sdc "${SDC_DIR}/sdc.sdc"

#set_db design:cva6 .retime true

syn_generic
report_timing > ${RPT_DIR}/generic_timing.rpt
write_db -all_root_attributes ./generic.db


# Technology Mapping
syn_map
report_timing > ${RPT_DIR}/after_mapped_timing.rpt
write_db -all_root_attributes ./mapped.db


# Post-Map Optimization
syn_opt
write_db -all_root_attributes ./final.db
write_hdl > ${OUT_DIR}/${DESIGN}_synthesized_netlist.v
write_sdc > ${OUT_DIR}/${DESIGN}_syn_updated_sdc.sdc

# =============================================================================
# 8. Synthesis Reports
# =============================================================================
# reports_area
report_area -detail > ${RPT_DIR}/total_area.rpt
report_gates > ${RPT_DIR}/gate_cell.rpt

# reports_timing
report_qor > ${RPT_DIR}/qor.rpt
report_timing > ${RPT_DIR}/final_timing.rpt

# reports_power
report_power -unit mW -format %.4f > ${RPT_DIR}/power.rpt

#overall_check
check_design -all > ${RPT_DIR}/overall_check.rpt



puts " Synthesis Completed Successfully!"
