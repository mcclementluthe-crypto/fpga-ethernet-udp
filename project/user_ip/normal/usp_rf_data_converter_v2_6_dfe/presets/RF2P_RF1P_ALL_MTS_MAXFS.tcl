::ipxit::source_ipfile "xgui/helper_procs.tcl"

proc getPresetInfo {} {
  set device [[namespace parent]::get_project_property DEVICE]
  set deviceType [[namespace parent]::get_deviceType $device]

  if {$deviceType == 0} {
    set tag "Production"
  } else {
    set tag "Pre-Production"
  }

  return [dict create \
	name "rf2p_rf1p_all_mts_maxFS" \
    description "rf2p_rf1p_all_mts_maxFS ($tag)" \
	display_name "rf2p_rf1p_all_mts_maxFS ($tag)" \
	vlnv xilinx.com:ip:usp_rf_data_converter:2.6 
  ]
}

proc validate_preset {IPINST} { 
  set device [[namespace parent]::get_project_property DEVICE]

  if {([regexp -nocase -- {xcvu2p_jfm9rf2p.*} $device] == 1 || [regexp -nocase -- {xcku11p.*} $device] == 1)} {
    return true
  } elseif {[regexp -nocase -- {xcvu2p_jfm9rf1p.*} $device] == 1} {
    return true
  } else {
    return false
  }
}


proc apply_preset {IPINST} {
  return [dict create \
    CONFIG.Axiclk_Freq {57.5}  \
    CONFIG.ADC0_Sampling_Rate {5}  \
    CONFIG.ADC0_Refclk_Freq {5000.000}  \
    CONFIG.ADC0_Outclk_Freq {39.063}  \
    CONFIG.ADC0_Fabric_Freq {625.000}  \
    CONFIG.ADC0_Multi_Tile_Sync {true}  \
    CONFIG.ADC_Slice02_Enable {true}  \
    CONFIG.ADC_Decimation_Mode02 {1}  \
    CONFIG.ADC_Mixer_Type02 {0}  \
    CONFIG.ADC_Slice03_Enable {true}  \
    CONFIG.ADC_Decimation_Mode03 {1}  \
    CONFIG.ADC_Mixer_Type03 {0}  \
    CONFIG.ADC1_Enable {1}  \
    CONFIG.ADC1_Sampling_Rate {5}  \
    CONFIG.ADC1_Refclk_Freq {5000.000}  \
    CONFIG.ADC1_Outclk_Freq {39.063}  \
    CONFIG.ADC1_Fabric_Freq {625.000}  \
    CONFIG.ADC1_Multi_Tile_Sync {true}  \
    CONFIG.ADC_Slice10_Enable {true}  \
    CONFIG.ADC_Decimation_Mode10 {1}  \
    CONFIG.ADC_Mixer_Type10 {0}  \
    CONFIG.ADC_Slice11_Enable {true}  \
    CONFIG.ADC_Decimation_Mode11 {1}  \
    CONFIG.ADC_Mixer_Type11 {0}  \
    CONFIG.ADC_Slice12_Enable {true}  \
    CONFIG.ADC_Decimation_Mode12 {1}  \
    CONFIG.ADC_Mixer_Type12 {0}  \
    CONFIG.ADC_Slice13_Enable {true}  \
    CONFIG.ADC_Decimation_Mode13 {1}  \
    CONFIG.ADC_Mixer_Type13 {0}  \
    CONFIG.DAC0_Enable {1}  \
    CONFIG.DAC0_Sampling_Rate {6}  \
    CONFIG.DAC0_Refclk_Freq {6000.000}  \
    CONFIG.DAC0_Outclk_Freq {375.000}  \
    CONFIG.DAC0_Fabric_Freq {375.000}  \
    CONFIG.DAC0_Multi_Tile_Sync {true}  \
    CONFIG.DAC_Slice00_Enable {true}  \
    CONFIG.DAC_Interpolation_Mode00 {1}  \
    CONFIG.DAC_Mixer_Type00 {0}  \
    CONFIG.DAC_Slice01_Enable {true}  \
    CONFIG.DAC_Interpolation_Mode01 {1}  \
    CONFIG.DAC_Mixer_Type01 {0}  \
    CONFIG.DAC_Slice02_Enable {true}  \
    CONFIG.DAC_Interpolation_Mode02 {1}  \
    CONFIG.DAC_Mixer_Type02 {0}  \
    CONFIG.DAC_Slice03_Enable {true}  \
    CONFIG.DAC_Interpolation_Mode03 {1}  \
    CONFIG.DAC_Mixer_Type03 {0}  \
    CONFIG.RF_Analyzer {1}  \
    CONFIG.PL_Clock_Freq {125}  \
  ]
}


