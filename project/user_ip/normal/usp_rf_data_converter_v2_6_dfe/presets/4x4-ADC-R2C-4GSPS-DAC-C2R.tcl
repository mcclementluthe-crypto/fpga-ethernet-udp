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
    name "4x4-ADC-R2C-4GSPS-DAC-C2R" \
    display_name "4x4: ADC:R2C DAC:C2R ($tag)" \
    description "4x4 ADC/DAC configuration. ADC mixer mode is set to Real->I/Q and DAC is set to I/Q->Real ($tag)" \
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
  set device [[namespace parent]::get_project_property DEVICE]
  set deviceType [[namespace parent]::get_deviceType $device]
  set sliceSum   [[namespace parent]::get_totalSlices 0 1 $device 1]

  if {$deviceType < 1} {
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
  } else {
    if {$sliceSum == 2} {
      return [dict create \
        CONFIG.ADC0_Fabric_Freq {500.000}  \
        CONFIG.ADC_Data_Type00 {1}  \
        CONFIG.ADC_Mixer_Mode00 {0}  \
        CONFIG.ADC_Coarse_Mixer_Freq00 {0}  \
        CONFIG.ADC_Slice01_Enable {true}  \
        CONFIG.ADC_Data_Type01 {1}  \
        CONFIG.ADC_Decimation_Mode01 {1}  \
        CONFIG.ADC_Mixer_Type01 {1}  \
        CONFIG.ADC_Mixer_Mode01 {0}  \
        CONFIG.ADC_Slice02_Enable {true}  \
        CONFIG.ADC_Data_Type02 {1}  \
        CONFIG.ADC_Decimation_Mode02 {1}  \
        CONFIG.ADC_Mixer_Type02 {1}  \
        CONFIG.ADC_Mixer_Mode02 {0}  \
        CONFIG.ADC_Slice03_Enable {true}  \
        CONFIG.ADC_Data_Type03 {1}  \
        CONFIG.ADC_Decimation_Mode03 {1}  \
        CONFIG.ADC_Mixer_Type03 {1}  \
        CONFIG.ADC_Mixer_Mode03 {0}  \
        CONFIG.DAC0_Enable {1}  \
        CONFIG.DAC0_Fabric_Freq {400.000}  \
        CONFIG.DAC0_Clock_Dist {1}  \
        CONFIG.DAC_Slice00_Enable {true}  \
        CONFIG.DAC_Interpolation_Mode00 {2}  \
        CONFIG.DAC_Mixer_Type00 {1}  \
        CONFIG.DAC_Mixer_Mode00 {0}  \
        CONFIG.DAC_Slice02_Enable {true}  \
        CONFIG.DAC_Interpolation_Mode02 {2}  \
        CONFIG.DAC_Mixer_Type02 {1}  \
        CONFIG.DAC_Mixer_Mode02 {0}  \
        CONFIG.DAC1_Enable {1}  \
        CONFIG.DAC1_Fabric_Freq {400.000}  \
        CONFIG.DAC1_Clock_Source {4}  \
        CONFIG.DAC_Slice10_Enable {true}  \
        CONFIG.DAC_Interpolation_Mode10 {2}  \
        CONFIG.DAC_Mixer_Type10 {1}  \
        CONFIG.DAC_Mixer_Mode10 {0}  \
        CONFIG.DAC_Slice12_Enable {true}  \
        CONFIG.DAC_Interpolation_Mode12 {2}  \
        CONFIG.DAC_Mixer_Type12 {1}  \
        CONFIG.DAC_Mixer_Mode12 {0}  \
      ]
    } else {
      return [dict create \
        CONFIG.ADC0_Fabric_Freq {500.000}  \
        CONFIG.ADC_Data_Type00 {1}  \
        CONFIG.ADC_Mixer_Mode00 {0}  \
        CONFIG.ADC_Coarse_Mixer_Freq00 {0}  \
        CONFIG.ADC_Slice01_Enable {true}  \
        CONFIG.ADC_Data_Type01 {1}  \
        CONFIG.ADC_Decimation_Mode01 {1}  \
        CONFIG.ADC_Mixer_Type01 {1}  \
        CONFIG.ADC_Mixer_Mode01 {0}  \
        CONFIG.ADC_Slice02_Enable {true}  \
        CONFIG.ADC_Data_Type02 {1}  \
        CONFIG.ADC_Decimation_Mode02 {1}  \
        CONFIG.ADC_Mixer_Type02 {1}  \
        CONFIG.ADC_Mixer_Mode02 {0}  \
        CONFIG.ADC_Slice03_Enable {true}  \
        CONFIG.ADC_Data_Type03 {1}  \
        CONFIG.ADC_Decimation_Mode03 {1}  \
        CONFIG.ADC_Mixer_Type03 {1}  \
        CONFIG.ADC_Mixer_Mode03 {0}  \
        CONFIG.DAC0_Enable {1}  \
        CONFIG.DAC0_Fabric_Freq {400.000}  \
        CONFIG.DAC_Slice00_Enable {true}  \
        CONFIG.DAC_Interpolation_Mode00 {2}  \
        CONFIG.DAC_Mixer_Type00 {1}  \
        CONFIG.DAC_Mixer_Mode00 {0}  \
        CONFIG.DAC_Slice01_Enable {true}  \
        CONFIG.DAC_Interpolation_Mode01 {2}  \
        CONFIG.DAC_Mixer_Type01 {1}  \
        CONFIG.DAC_Mixer_Mode01 {0}  \
        CONFIG.DAC_Slice02_Enable {true}  \
        CONFIG.DAC_Interpolation_Mode02 {2}  \
        CONFIG.DAC_Mixer_Type02 {1}  \
        CONFIG.DAC_Mixer_Mode02 {0}  \
        CONFIG.DAC_Slice03_Enable {true}  \
        CONFIG.DAC_Interpolation_Mode03 {2}  \
        CONFIG.DAC_Mixer_Type03 {1}  \
        CONFIG.DAC_Mixer_Mode03 {0}  \
      ]
    }
  }
}
