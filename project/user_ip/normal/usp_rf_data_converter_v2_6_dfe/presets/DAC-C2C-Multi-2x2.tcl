::ipxit::source_ipfile "xgui/helper_procs.tcl"

proc getPresetInfo {} {
  set device     [[namespace parent]::get_project_property DEVICE]
  set deviceType [[namespace parent]::get_deviceType $device]

  if {$deviceType == 0} {
    set tag "Production"
  } elseif {$deviceType == 1} {
    set tag "Pre-Production"
  } else {
    set tag "Beta"
  }

  return [dict create \
    name "DAC-C2C-Multi-2x2" \
    display_name "DAC:C2C Multi 2x2 ($tag)" \
    description "Preset provides a starting point for 2x2 Multiband on a Single DAC Tile ($tag)" \
    vlnv xilinx.com:ip:usp_rf_data_converter:2.6
  ]
}

proc validate_preset {IPINST} {return true}


proc apply_preset {IPINST} {
  set device     [[namespace parent]::get_project_property DEVICE]
  set deviceType [[namespace parent]::get_deviceType $device]
  set sliceSum   [[namespace parent]::get_totalSlices 0 1 $device 1]

  if {$deviceType < 1} {
    return [dict create \
      CONFIG.Converter_Setup {0}  \
      CONFIG.DAC228_En {true}  \
      CONFIG.ADC0_Enable {0}  \
      CONFIG.ADC0_Fabric_Freq {0.0}  \
      CONFIG.ADC_Slice00_Enable {false}  \
      CONFIG.ADC_Decimation_Mode00 {0}  \
      CONFIG.ADC_Mixer_Type00 {3}  \
      CONFIG.ADC_NCO_Freq00 {0}  \
      CONFIG.ADC_Slice01_Enable {false}  \
      CONFIG.ADC_Decimation_Mode01 {0}  \
      CONFIG.ADC_Mixer_Type01 {3}  \
      CONFIG.ADC_CalOpt_Mode02 {1}  \
      CONFIG.ADC_CalOpt_Mode03 {1}  \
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
      CONFIG.DAC0_Enable {1}  \
      CONFIG.DAC0_Fabric_Freq {400.000}  \
      CONFIG.DAC0_Band {3}  \
      CONFIG.DAC_Slice00_Enable {true}  \
      CONFIG.DAC_Data_Type00 {1}  \
      CONFIG.DAC_Interpolation_Mode00 {2}  \
      CONFIG.DAC_Mixer_Type00 {2}  \
      CONFIG.DAC_Mixer_Mode00 {1}  \
      CONFIG.DAC_Slice01_Enable {true}  \
      CONFIG.DAC_Data_Type01 {1}  \
      CONFIG.DAC_Interpolation_Mode01 {2}  \
      CONFIG.DAC_Mixer_Type01 {2}  \
      CONFIG.DAC_Mixer_Mode01 {1}  \
      CONFIG.DAC_Slice02_Enable {true}  \
      CONFIG.DAC_Data_Type02 {1}  \
      CONFIG.DAC_Interpolation_Mode02 {2}  \
      CONFIG.DAC_Mixer_Type02 {2}  \
      CONFIG.DAC_Mixer_Mode02 {1}  \
      CONFIG.DAC_Slice03_Enable {true}  \
      CONFIG.DAC_Data_Type03 {1}  \
      CONFIG.DAC_Interpolation_Mode03 {2}  \
      CONFIG.DAC_Mixer_Type03 {2}  \
      CONFIG.DAC_Mixer_Mode03 {1}  \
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
      CONFIG.mDAC_Band {3}  \
      CONFIG.mDAC_Slice00_Enable {true}  \
      CONFIG.mDAC_Data_Type00 {1}  \
      CONFIG.mDAC_Interpolation_Mode00 {2}  \
      CONFIG.mDAC_Mixer_Type00 {2}  \
      CONFIG.mDAC_Mixer_Mode00 {1}  \
      CONFIG.mDAC_Slice01_Enable {true}  \
      CONFIG.mDAC_Data_Type01 {1}  \
      CONFIG.mDAC_Interpolation_Mode01 {2}  \
      CONFIG.mDAC_Mixer_Type01 {2}  \
      CONFIG.mDAC_Mixer_Mode01 {1}  \
      CONFIG.mDAC_Slice02_Enable {true}  \
      CONFIG.mDAC_Data_Type02 {1}  \
      CONFIG.mDAC_Interpolation_Mode02 {2}  \
      CONFIG.mDAC_Mixer_Type02 {2}  \
      CONFIG.mDAC_Mixer_Mode02 {1}  \
      CONFIG.mDAC_Slice03_Enable {true}  \
      CONFIG.mDAC_Data_Type03 {1}  \
      CONFIG.mDAC_Interpolation_Mode03 {2}  \
      CONFIG.mDAC_Mixer_Type03 {2}  \
      CONFIG.mDAC_Mixer_Mode03 {1}  \
    ]
  } else {
    if {$sliceSum == 2} {
      return [dict create \
        CONFIG.ADC0_Enable {0}  \
        CONFIG.ADC0_Fabric_Freq {0.0}  \
        CONFIG.ADC_Slice00_Enable {false}  \
        CONFIG.ADC_Decimation_Mode00 {0}  \
        CONFIG.ADC_Mixer_Type00 {3}  \
        CONFIG.ADC_Slice01_Enable {false}  \
        CONFIG.ADC_Decimation_Mode01 {0}  \
        CONFIG.ADC_Mixer_Type01 {3}  \
        CONFIG.DAC0_Enable {1}  \
        CONFIG.DAC0_Fabric_Freq {400.000}  \
        CONFIG.DAC0_Band {5}  \
        CONFIG.DAC_Slice00_Enable {true}  \
        CONFIG.DAC_Data_Type00 {1}  \
        CONFIG.DAC_Interpolation_Mode00 {2}  \
        CONFIG.DAC_Mixer_Type00 {2}  \
        CONFIG.DAC_Mixer_Mode00 {1}  \
        CONFIG.DAC_Data_Type01 {1}  \
        CONFIG.DAC_Interpolation_Mode01 {2}  \
        CONFIG.DAC_Mixer_Type01 {2}  \
        CONFIG.DAC_Mixer_Mode01 {1}  \
        CONFIG.DAC_Slice02_Enable {true}  \
        CONFIG.DAC_Data_Type02 {1}  \
        CONFIG.DAC_Interpolation_Mode02 {2}  \
        CONFIG.DAC_Data_Type03 {1}  \
      ]
    } else {
      return [dict create \
        CONFIG.ADC0_Enable {0}  \
        CONFIG.ADC0_Fabric_Freq {0.0}  \
        CONFIG.ADC_Slice00_Enable {false}  \
        CONFIG.ADC_Decimation_Mode00 {0}  \
        CONFIG.ADC_Mixer_Type00 {3}  \
        CONFIG.DAC0_Enable {1}  \
        CONFIG.DAC0_Fabric_Freq {400.000}  \
        CONFIG.DAC0_Band {3}  \
        CONFIG.DAC_Slice00_Enable {true}  \
        CONFIG.DAC_Data_Type00 {1}  \
        CONFIG.DAC_Interpolation_Mode00 {2}  \
        CONFIG.DAC_Mixer_Type00 {2}  \
        CONFIG.DAC_Mixer_Mode00 {1}  \
        CONFIG.DAC_Slice01_Enable {true}  \
        CONFIG.DAC_Data_Type01 {1}  \
        CONFIG.DAC_Interpolation_Mode01 {2}  \
        CONFIG.DAC_Mixer_Type01 {2}  \
        CONFIG.DAC_Mixer_Mode01 {1}  \
        CONFIG.DAC_Slice02_Enable {true}  \
        CONFIG.DAC_Data_Type02 {1}  \
        CONFIG.DAC_Interpolation_Mode02 {2}  \
        CONFIG.DAC_Mixer_Type02 {2}  \
        CONFIG.DAC_Mixer_Mode02 {1}  \
        CONFIG.DAC_Slice03_Enable {true}  \
        CONFIG.DAC_Data_Type03 {1}  \
        CONFIG.DAC_Interpolation_Mode03 {2}  \
        CONFIG.DAC_Mixer_Type03 {2}  \
        CONFIG.DAC_Mixer_Mode03 {1}  \
      ]
    }
  }
}
