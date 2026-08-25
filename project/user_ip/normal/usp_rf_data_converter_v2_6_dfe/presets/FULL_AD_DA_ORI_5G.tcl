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
    name "FULL_AD_DA_ORI_5G" \
    display_name "full_ad_da_ori_5g ($tag)" \
    description "full_ad_da_ori_5g ($tag)" \
    vlnv xilinx.com:ip:usp_rf_data_converter:2.6
  ]
}

proc validate_preset {IPINST} {
  set device [[namespace parent]::get_project_property DEVICE]

  if {([regexp -nocase -- {xcvu3p_jfm9rfvu4p.*} $device] == 1)} {
  } elseif {([regexp -nocase -- {xcvu\d+p.*} $device] == 1)} {
    return true
  } else {
    return false
  }
}

proc apply_preset {IPINST} {
  return [dict create \
    CONFIG.Axiclk_Freq {57.5}  \
    CONFIG.ADC0_PLL_Enable {true}  \
    CONFIG.ADC0_Sampling_Rate {3.93216}  \
    CONFIG.ADC0_Refclk_Freq {122.880}  \
    CONFIG.ADC0_Outclk_Freq {30.720}  \
    CONFIG.ADC0_Fabric_Freq {491.520}  \
    CONFIG.ADC0_Multi_Tile_Sync {true}  \
    CONFIG.ADC_Slice02_Enable {true}  \
    CONFIG.ADC_Decimation_Mode02 {1}  \
    CONFIG.ADC_Mixer_Type02 {0}  \
    CONFIG.ADC_Slice03_Enable {true}  \
    CONFIG.ADC_Decimation_Mode03 {1}  \
    CONFIG.ADC_Mixer_Type03 {0}  \
    CONFIG.ADC1_Enable {1}  \
    CONFIG.ADC1_PLL_Enable {true}  \
    CONFIG.ADC1_Sampling_Rate {3.93216}  \
    CONFIG.ADC1_Refclk_Freq {122.880}  \
    CONFIG.ADC1_Outclk_Freq {30.720}  \
    CONFIG.ADC1_Fabric_Freq {491.520}  \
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
    CONFIG.ADC2_Enable {1}  \
    CONFIG.ADC2_PLL_Enable {true}  \
    CONFIG.ADC2_Sampling_Rate {3.93216}  \
    CONFIG.ADC2_Refclk_Freq {122.880}  \
    CONFIG.ADC2_Outclk_Freq {30.720}  \
    CONFIG.ADC2_Fabric_Freq {491.520}  \
    CONFIG.ADC2_Multi_Tile_Sync {true}  \
    CONFIG.ADC_Slice20_Enable {true}  \
    CONFIG.ADC_Decimation_Mode20 {1}  \
    CONFIG.ADC_Mixer_Type20 {0}  \
    CONFIG.ADC_Slice21_Enable {true}  \
    CONFIG.ADC_Decimation_Mode21 {1}  \
    CONFIG.ADC_Mixer_Type21 {0}  \
    CONFIG.ADC_Slice22_Enable {true}  \
    CONFIG.ADC_Decimation_Mode22 {1}  \
    CONFIG.ADC_Mixer_Type22 {0}  \
    CONFIG.ADC_Slice23_Enable {true}  \
    CONFIG.ADC_Decimation_Mode23 {1}  \
    CONFIG.ADC_Mixer_Type23 {0}  \
    CONFIG.DAC0_Enable {1}  \
    CONFIG.DAC0_PLL_Enable {true}  \
    CONFIG.DAC0_Sampling_Rate {3.93216}  \
    CONFIG.DAC0_Refclk_Freq {122.880}  \
    CONFIG.DAC0_Outclk_Freq {245.760}  \
    CONFIG.DAC0_Fabric_Freq {245.760}  \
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
    CONFIG.DAC1_Enable {1}  \
    CONFIG.DAC1_PLL_Enable {true}  \
    CONFIG.DAC1_Sampling_Rate {3.93216}  \
    CONFIG.DAC1_Refclk_Freq {122.880}  \
    CONFIG.DAC1_Outclk_Freq {245.760}  \
    CONFIG.DAC1_Fabric_Freq {245.760}  \
    CONFIG.DAC1_Multi_Tile_Sync {true}  \
    CONFIG.DAC_Slice10_Enable {true}  \
    CONFIG.DAC_Interpolation_Mode10 {1}  \
    CONFIG.DAC_Mixer_Type10 {0}  \
    CONFIG.DAC_Slice11_Enable {true}  \
    CONFIG.DAC_Interpolation_Mode11 {1}  \
    CONFIG.DAC_Mixer_Type11 {0}  \
    CONFIG.DAC_Slice12_Enable {true}  \
    CONFIG.DAC_Interpolation_Mode12 {1}  \
    CONFIG.DAC_Mixer_Type12 {0}  \
    CONFIG.DAC_Slice13_Enable {true}  \
    CONFIG.DAC_Interpolation_Mode13 {1}  \
    CONFIG.DAC_Mixer_Type13 {0}  \
    CONFIG.RF_Analyzer {1}  \
    CONFIG.PL_Clock_Freq {122.88}  \
  ]
}
