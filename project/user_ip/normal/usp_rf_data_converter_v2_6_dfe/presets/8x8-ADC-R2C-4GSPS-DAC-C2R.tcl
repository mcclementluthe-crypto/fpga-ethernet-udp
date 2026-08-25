::ipxit::source_ipfile "xgui/helper_procs.tcl"

proc getPresetInfo {} {
  set device [[namespace parent]::get_project_property DEVICE]
  set deviceType [[namespace parent]::get_deviceType $device]

  if {$deviceType == 0} {
    set tag "Production"
  } elseif {$deviceType == 1} {
    set tag "Pre-Production"
  } else {
    set tag "Beta"
  }

  return [dict create \
    name "8x8-ADC-R2C-4GSPS-DAC-C2R" \
    display_name "8x8: ADC:R2C DAC:C2R ($tag)" \
    description "8x8 ADC/DAC configuration. ADC mixer mode is set to Real->I/Q and DAC is set to I/Q->Real ($tag)" \
    vlnv xilinx.com:ip:usp_rf_data_converter:2.6
  ]
}

proc validate_preset {IPINST} {
  set device [[namespace parent]::get_project_property DEVICE]
  set deviceType [[namespace parent]::get_deviceType $device]

  if {([regexp -nocase -- {z.+29dr.*} $device] != 1) && ([regexp -nocase -- {z.+39dr.*} $device] != 1) && ($deviceType < 1)} {
    return true
  } else {
    return false
  }
}

proc apply_preset {IPINST} {
  return [dict create \
    CONFIG.ADC0_Sampling_Rate 4.0 \
    CONFIG.ADC_Slice00_Enable true \
    CONFIG.ADC_Data_Type00 1 \
    CONFIG.ADC_Mixer_Type00 2 \
    CONFIG.ADC_Mixer_Mode00 0 \
    CONFIG.ADC_Slice02_Enable true \
    CONFIG.ADC_Data_Type02 1 \
    CONFIG.ADC_Mixer_Type02 2 \
    CONFIG.ADC_Mixer_Mode02 0 \
    CONFIG.ADC1_Sampling_Rate 4.0 \
    CONFIG.ADC_Slice10_Enable true \
    CONFIG.ADC_Data_Type10 1 \
    CONFIG.ADC_Mixer_Type10 2 \
    CONFIG.ADC_Mixer_Mode10 0 \
    CONFIG.ADC_Slice12_Enable true \
    CONFIG.ADC_Data_Type12 1 \
    CONFIG.ADC_Mixer_Type12 2 \
    CONFIG.ADC_Mixer_Mode12 0 \
    CONFIG.ADC2_Sampling_Rate 4.0 \
    CONFIG.ADC_Slice20_Enable true \
    CONFIG.ADC_Data_Type20 1 \
    CONFIG.ADC_Mixer_Type20 2 \
    CONFIG.ADC_Mixer_Mode20 0 \
    CONFIG.ADC_Slice22_Enable true \
    CONFIG.ADC_Data_Type22 1 \
    CONFIG.ADC_Mixer_Type22 2 \
    CONFIG.ADC_Mixer_Mode22 0 \
    CONFIG.ADC3_Sampling_Rate 4.0 \
    CONFIG.ADC_Slice30_Enable true \
    CONFIG.ADC_Data_Type30 1 \
    CONFIG.ADC_Mixer_Type30 2 \
    CONFIG.ADC_Mixer_Mode30 0 \
    CONFIG.ADC_Slice32_Enable true \
    CONFIG.ADC_Data_Type32 1 \
    CONFIG.ADC_Mixer_Type32 2 \
    CONFIG.ADC_Mixer_Mode32 0 \
    CONFIG.DAC0_Sampling_Rate 6.4 \
    CONFIG.DAC_Slice00_Enable true \
    CONFIG.DAC_Data_Type00 0 \
    CONFIG.DAC_Mixer_Type00 2 \
    CONFIG.DAC_Mixer_Mode00 0 \
    CONFIG.DAC_Slice01_Enable true \
    CONFIG.DAC_Data_Type01 0 \
    CONFIG.DAC_Mixer_Type01 2 \
    CONFIG.DAC_Mixer_Mode01 0 \
    CONFIG.DAC_Slice02_Enable true \
    CONFIG.DAC_Data_Type02 0 \
    CONFIG.DAC_Mixer_Type02 2 \
    CONFIG.DAC_Mixer_Mode02 0 \
    CONFIG.DAC_Slice03_Enable true \
    CONFIG.DAC_Data_Type03 0 \
    CONFIG.DAC_Mixer_Type03 2 \
    CONFIG.DAC_Mixer_Mode03 0 \
    CONFIG.DAC1_Sampling_Rate 6.4 \
    CONFIG.DAC_Slice10_Enable true \
    CONFIG.DAC_Data_Type10 0 \
    CONFIG.DAC_Mixer_Type10 2 \
    CONFIG.DAC_Mixer_Mode10 0 \
    CONFIG.DAC_Slice11_Enable true \
    CONFIG.DAC_Data_Type11 0 \
    CONFIG.DAC_Mixer_Type11 2 \
    CONFIG.DAC_Mixer_Mode11 0 \
    CONFIG.DAC_Slice12_Enable true \
    CONFIG.DAC_Data_Type12 0 \
    CONFIG.DAC_Mixer_Type12 2 \
    CONFIG.DAC_Mixer_Mode12 0 \
    CONFIG.DAC_Slice13_Enable true \
    CONFIG.DAC_Data_Type13 0 \
    CONFIG.DAC_Mixer_Type13 2 \
    CONFIG.DAC_Mixer_Mode13 0 \
  ]
}
