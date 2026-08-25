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
    name "4x4-ADC-R2C-DAC-C2R" \
    display_name "4x4: ADC:R2C DAC:C2R ($tag)" \
    description "4x4 ADC/DAC configuration. ADC mixer mode is set to Real->I/Q and DAC is set to I/Q->Real ($tag)" \
    vlnv xilinx.com:ip:usp_rf_data_converter:2.6
  ]
}

proc validate_preset {IPINST} {
  set device [[namespace parent]::get_project_property DEVICE]

  if {([regexp -nocase -- {z.+29dr.*} $device] == 1) || ([regexp -nocase -- {z.+39dr.*} $device] == 1)} {
    return true
  } else {
    return false
  }
}

proc apply_preset {IPINST} {
  return [dict create \
    CONFIG.ADC0_Sampling_Rate 2.0 \
    CONFIG.ADC_Slice00_Enable true \
    CONFIG.ADC_Data_Type00 1 \
    CONFIG.ADC_Mixer_Type00 2 \
    CONFIG.ADC_Mixer_Mode00 0 \
    CONFIG.ADC_Slice01_Enable true \
    CONFIG.ADC_Data_Type01 1 \
    CONFIG.ADC_Mixer_Type01 2 \
    CONFIG.ADC_Mixer_Mode01 0 \
    CONFIG.ADC_Slice02_Enable true \
    CONFIG.ADC_Data_Type02 1 \
    CONFIG.ADC_Mixer_Type02 2 \
    CONFIG.ADC_Mixer_Mode02 0 \
    CONFIG.ADC_Slice03_Enable true \
    CONFIG.ADC_Data_Type03 1 \
    CONFIG.ADC_Mixer_Type03 2 \
    CONFIG.ADC_Mixer_Mode03 0 \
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
  ]
}
