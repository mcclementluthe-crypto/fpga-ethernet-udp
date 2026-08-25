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
    name "ADC-R2C-Multi-x2-DAC-C2R-Multi-x2" \
    display_name "ADC:R2C Multi x2 DAC:C2R Multi x2 ($tag)" \
    description "Preset provides a starting point for x2 Multiband on a Single ADC and DAC Tile ($tag)" \
    vlnv xilinx.com:ip:usp_rf_data_converter:2.6
  ]
}

proc validate_preset {IPINST} {
  set device [[namespace parent]::get_project_property DEVICE]
  set deviceType [[namespace parent]::get_deviceType $device]

  if {([regexp -nocase -- {z.+29dr.*} $device] != 1) && ([regexp -nocase -- {z.+39dr.*} $device] != 1)} {
    return true
  } else {
    return false
  }
}


proc apply_preset {IPINST} {
  set device [[namespace parent]::get_project_property DEVICE]
  set deviceType [[namespace parent]::get_deviceType $device]

  if {$deviceType < 1} {
    return [dict create \
      CONFIG.Converter_Setup {0}  \
      CONFIG.ADC224_En {true}  \
      CONFIG.DAC228_En {true}  \
      CONFIG.ADC0_Band {1}  \
      CONFIG.ADC_Data_Type00 {1}  \
      CONFIG.ADC_CalOpt_Mode00 {1}  \
      CONFIG.ADC_Mixer_Type00 {2}  \
      CONFIG.ADC_Mixer_Mode00 {0}  \
      CONFIG.ADC_Data_Type01 {1}  \
      CONFIG.ADC_CalOpt_Mode01 {1}  \
      CONFIG.ADC_Mixer_Type01 {2}  \
      CONFIG.ADC_Mixer_Mode01 {0}  \
      CONFIG.ADC_Data_Type02 {1}  \
      CONFIG.ADC_Decimation_Mode02 {1}  \
      CONFIG.ADC_Mixer_Type02 {2}  \
      CONFIG.ADC_Mixer_Mode02 {0}  \
      CONFIG.ADC_Data_Type03 {1}  \
      CONFIG.ADC_Decimation_Mode03 {1}  \
      CONFIG.ADC_Mixer_Type03 {2}  \
      CONFIG.ADC_Mixer_Mode03 {0}  \
      CONFIG.ADC_CalOpt_Mode10 {1}  \
      CONFIG.ADC_NCO_Freq10 {0}  \
      CONFIG.ADC_CalOpt_Mode11 {1}  \
      CONFIG.ADC_CalOpt_Mode12 {1}  \
      CONFIG.ADC_CalOpt_Mode13 {1}  \
      CONFIG.ADC_CalOpt_Mode20 {1}  \
      CONFIG.ADC_Mixer_Type20 {0}  \
      CONFIG.ADC_CalOpt_Mode21 {1}  \
      CONFIG.ADC_CalOpt_Mode22 {1}  \
      CONFIG.ADC_CalOpt_Mode23 {1}  \
      CONFIG.ADC_CalOpt_Mode30 {1}  \
      CONFIG.ADC_NCO_Freq30 {0}  \
      CONFIG.ADC_CalOpt_Mode31 {1}  \
      CONFIG.ADC_CalOpt_Mode32 {1}  \
      CONFIG.ADC_CalOpt_Mode33 {1}  \
      CONFIG.mADC_Enable {1}  \
      CONFIG.mADC_Fabric_Freq {250.000}  \
      CONFIG.mADC_Band {1}  \
      CONFIG.mADC_Slice00_Enable {true}  \
      CONFIG.mADC_Data_Type00 {1}  \
      CONFIG.mADC_Decimation_Mode00 {1}  \
      CONFIG.mADC_Mixer_Type00 {2}  \
      CONFIG.mADC_Mixer_Mode00 {0}  \
      CONFIG.mADC_Slice01_Enable {true}  \
      CONFIG.mADC_Data_Type01 {1}  \
      CONFIG.mADC_Decimation_Mode01 {1}  \
      CONFIG.mADC_Mixer_Type01 {2}  \
      CONFIG.mADC_Mixer_Mode01 {0}  \
      CONFIG.mADC_Data_Type02 {1}  \
      CONFIG.mADC_Decimation_Mode02 {1}  \
      CONFIG.mADC_Mixer_Type02 {2}  \
      CONFIG.mADC_Mixer_Mode02 {0}  \
      CONFIG.mADC_Data_Type03 {1}  \
      CONFIG.mADC_Decimation_Mode03 {1}  \
      CONFIG.mADC_Mixer_Type03 {2}  \
      CONFIG.mADC_Mixer_Mode03 {0}  \
      CONFIG.DAC0_Enable {1}  \
      CONFIG.DAC0_Fabric_Freq {400.000}  \
      CONFIG.DAC0_Band {1}  \
      CONFIG.DAC_Slice00_Enable {true}  \
      CONFIG.DAC_Interpolation_Mode00 {2}  \
      CONFIG.DAC_Mixer_Type00 {2}  \
      CONFIG.DAC_Mixer_Mode00 {0}  \
      CONFIG.DAC_Interpolation_Mode01 {2}  \
      CONFIG.DAC_Mixer_Type01 {2}  \
      CONFIG.DAC_Mixer_Mode01 {0}  \
      CONFIG.DAC_Mixer_Type10 {0}  \
      CONFIG.DAC_Mixer_Mode10 {0}  \
      CONFIG.DAC_Mixer_Type11 {0}  \
      CONFIG.DAC_Mixer_Mode11 {0}  \
      CONFIG.DAC_Mixer_Type13 {0}  \
      CONFIG.DAC_Mixer_Mode13 {0}  \
      CONFIG.DAC_Mixer_Type20 {0}  \
      CONFIG.DAC_Mixer_Mode20 {0}  \
      CONFIG.DAC_Mixer_Type21 {0}  \
      CONFIG.DAC_Mixer_Mode21 {0}  \
      CONFIG.DAC_Mixer_Type30 {0}  \
      CONFIG.DAC_Mixer_Mode30 {0}  \
      CONFIG.DAC_Mixer_Type31 {0}  \
      CONFIG.DAC_Mixer_Mode31 {0}  \
      CONFIG.mDAC_Enable {1}  \
      CONFIG.mDAC_Fabric_Freq {400.000}  \
      CONFIG.mDAC_Band {1}  \
      CONFIG.mDAC_Slice00_Enable {true}  \
      CONFIG.mDAC_Interpolation_Mode00 {2}  \
      CONFIG.mDAC_Mixer_Type00 {2}  \
      CONFIG.mDAC_Mixer_Mode00 {0}  \
      CONFIG.mDAC_Interpolation_Mode01 {2}  \
      CONFIG.mDAC_Mixer_Type01 {2}  \
      CONFIG.mDAC_Mixer_Mode01 {0}  \
    ]
  } else {
    return [dict create \
      CONFIG.ADC0_Fabric_Freq {500.000}  \
      CONFIG.ADC0_Band {1}  \
      CONFIG.ADC_Data_Type00 {1}  \
      CONFIG.ADC_Mixer_Mode00 {0}  \
      CONFIG.ADC_Coarse_Mixer_Freq00 {0}  \
      CONFIG.ADC_Data_Type01 {1}  \
      CONFIG.ADC_Decimation_Mode01 {1}  \
      CONFIG.ADC_Mixer_Type01 {1}  \
      CONFIG.ADC_Mixer_Mode01 {0}  \
      CONFIG.DAC0_Enable {1}  \
      CONFIG.DAC0_Fabric_Freq {400.000}  \
      CONFIG.DAC0_Band {1}  \
      CONFIG.DAC_Slice00_Enable {true}  \
      CONFIG.DAC_Interpolation_Mode00 {2}  \
      CONFIG.DAC_Mixer_Type00 {2}  \
      CONFIG.DAC_Mixer_Mode00 {0}  \
      CONFIG.DAC_Interpolation_Mode01 {2}  \
      CONFIG.DAC_Mixer_Type01 {2}  \
      CONFIG.DAC_Mixer_Mode01 {0}  \
    ]
  }
}


