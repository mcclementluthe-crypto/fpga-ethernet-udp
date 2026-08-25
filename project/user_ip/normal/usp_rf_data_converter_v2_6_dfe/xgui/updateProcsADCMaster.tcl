source_ipfile "xgui/helper_procs.tcl"
source_ipfile "xgui/updateProcsADC0.tcl"
# --------------------------------------------------------------------------------
# ------------------- Update procs for Master ADC Tile ---------------------------
# --------------------------------------------------------------------------------

proc update_PARAM_VALUE.mADC_Enable {PARAM_VALUE.mADC_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.Converter_Setup} {
  set slice0 [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice1 [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice2 [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice3 [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]

  set tile_active [set_active_ADC_slice $slice0 $slice1 $slice2 $slice3]

  if {$tile_active == 0} {
    set_property value 0 ${PARAM_VALUE.mADC_Enable}
  } else {
    set_property value 1 ${PARAM_VALUE.mADC_Enable}
  }

}

proc update_PARAM_VALUE.mADC_PLL_Enable {PARAM_VALUE.mADC_PLL_Enable PARAM_VALUE.mADC_Enable PARAM_VALUE.Converter_Setup} {
  set adc0_Enable [get_property value ${PARAM_VALUE.mADC_Enable}]

  if {$adc0_Enable == 0} {
    set_property enabled false ${PARAM_VALUE.mADC_PLL_Enable}
    set_property value   false ${PARAM_VALUE.mADC_PLL_Enable}
  } else {
    set_property enabled true ${PARAM_VALUE.mADC_PLL_Enable}
  }
}

proc update_PARAM_VALUE.mADC_Sampling_Rate {PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_Enable MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_RESERVED_3 MODELPARAM_VALUE.C_ADC3_Slices PROJECT_PARAM.SPEEDGRADE PROJECT_PARAM.DEVICE} {
  set adc0_Enable [get_property value ${PARAM_VALUE.mADC_Enable}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables [get_property value ${MODELPARAM_VALUE.C_RESERVED_3}]
  set adc3_slices  [get_property value ${MODELPARAM_VALUE.C_ADC3_Slices}]
  # I am only supporting this feature for devices with the same type of Tiles
  set sliceSum    [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set speedgrade  ${PROJECT_PARAM.SPEEDGRADE}
  set device  ${PROJECT_PARAM.DEVICE}
  set rate_limit_off [get_vnc_disable_max_checks $ipType $vnc_enables]
  
  if {[regexp -nocase -- {z.+42.+} $device] == 1} {
    set is_42dr 1
  } else {
  	set is_42dr 0
  }

  set sampleRange [get_adcSamplingRate $ipType $speedgrade $sliceSum $rate_limit_off $adc3_slices $is_42dr]
  set_property range $sampleRange ${PARAM_VALUE.mADC_Sampling_Rate}

  if {$adc0_Enable == 0} {
    set_property enabled false ${PARAM_VALUE.mADC_Sampling_Rate}
  } else {
    set_property enabled true ${PARAM_VALUE.mADC_Sampling_Rate}
  }
}

proc update_PARAM_VALUE.mADC_Refclk_Freq {PARAM_VALUE.mADC_Refclk_Freq PARAM_VALUE.mADC_Enable PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_PLL_Enable PARAM_VALUE.mADC_Refclk_Div PROJECT_PARAM.ARCHITECTURE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set adc0_Enable [get_property value ${PARAM_VALUE.mADC_Enable}]
  set refclk      [get_property value ${PARAM_VALUE.mADC_Refclk_Freq}]
  set samp_rate   [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set pll_en      [get_property value ${PARAM_VALUE.mADC_PLL_Enable}]
  set refclkDiv   [get_property value ${PARAM_VALUE.mADC_Refclk_Div}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$adc0_Enable == 0} {
    set_property enabled false ${PARAM_VALUE.mADC_Refclk_Freq}
  } else {
    set_property enabled true ${PARAM_VALUE.mADC_Refclk_Freq}
  }

  # set default_pos 0
  # set refclk_values [calculate_refclk_freq $samp_rate $pll_en]
  set refclk_values [calculate_refclk_freq2 $samp_rate $pll_en $refclkDiv $ipType 0]
  #send_dbg_msg 1 "The returned list is: $refclk_values"
  # I need to remove the ',' to allow the use of lindex later in the code
  set myList [regsub -all "," $refclk_values " "]
  #send_dbg_msg 1 "Removed commas: $myList"

  # This will cause the refclk freq to default to div 8 when available
  set default_val [expr {(double($samp_rate)*1000)/8}]
  set rounded_val [getRoundedValue 3 $default_val]
  set freq_pos [find_refclk_pos $myList $rounded_val]
  if {$freq_pos == -1} {
    set position 0
  } else {
    set position $freq_pos
  }

  set_property range_value "[lindex $myList $position], $refclk_values" ${PARAM_VALUE.mADC_Refclk_Freq}
}

proc update_PARAM_VALUE.mADC_Outclk_Freq {PARAM_VALUE.mADC_Outclk_Freq PARAM_VALUE.mADC_Enable PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_PLL_Enable PARAM_VALUE.mADC_Fabric_Freq PARAM_VALUE.VNC_Testing MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.SPEEDGRADE PARAM_VALUE.Converter_Setup} {
  set adc0_enable    [get_property value ${PARAM_VALUE.mADC_Enable}]
  set outclk_freq    [get_property value ${PARAM_VALUE.mADC_Outclk_Freq}]
  set samp_rate      [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set fabricClk_freq [get_property value ${PARAM_VALUE.mADC_Fabric_Freq}]
  set isVnC          [get_property value ${PARAM_VALUE.VNC_Testing}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set speedgrade     ${PROJECT_PARAM.SPEEDGRADE}

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$adc0_enable == 0} {
    set_property enabled false ${PARAM_VALUE.mADC_Outclk_Freq}
  } else {
    set_property enabled true ${PARAM_VALUE.mADC_Outclk_Freq}
  }

  #send_dbg_msg 1 "VnC testing is: $isVnC"
  set freq_values [get_valid_fabricclk_freq $samp_rate 0 $highSpeed $ipType $speedgrade $isVnC 0]
  # I need to remove the ',' to allow the use of lindex later in the code
  set myList [regsub -all "," $freq_values " "]
  #send_dbg_msg 1 "Removed commas: $myList"

  set data_pos [find_refclk_pos $myList $fabricClk_freq]
  set data_pos_old [find_refclk_pos $myList $outclk_freq]

  if {($data_pos_old == -1) && ($data_pos == -1)} {
    set position 0
  } elseif {$data_pos_old != -1}  {
    set position $data_pos_old
  } elseif {$data_pos != -1} {
    set position $data_pos
  }

  set_property range_value "[lindex $myList $position], $freq_values" ${PARAM_VALUE.mADC_Outclk_Freq}
}

proc update_PARAM_VALUE.mADC_Fabric_Freq {PARAM_VALUE.mADC_Fabric_Freq PARAM_VALUE.mADC_Band PARAM_VALUE.mADC_Enable PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_Data_Width00 PARAM_VALUE.mADC_Data_Type00 PARAM_VALUE.mADC_Decimation_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Data_Width01 PARAM_VALUE.mADC_Data_Type01 PARAM_VALUE.mADC_Decimation_Mode01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Data_Width02 PARAM_VALUE.mADC_Data_Type02 PARAM_VALUE.mADC_Decimation_Mode02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Data_Width03 PARAM_VALUE.mADC_Data_Type03 PARAM_VALUE.mADC_Decimation_Mode03 PARAM_VALUE.mADC_Slice03_Enable PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set mADC_Enable [get_property value ${PARAM_VALUE.mADC_Enable}]
  set samp_rate   [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set band        [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum    [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  # ----------------- Slice 0 Settings -----------------------
  set sample_width0 [get_property value ${PARAM_VALUE.mADC_Data_Width00}]
  set data_type0    [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set decimation0   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode00}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]

  if {$slice0_enable} {
    set freq0 [get_fabric_clk_freq 0 $samp_rate $data_type0 $sample_width0 $decimation0 $highSpeed 0]
  } else {
    set freq0 0
  }
  #-----------------------------------------------------------

  # ----------------- Slice 1 Settings -----------------------
  set sample_width1 [get_property value ${PARAM_VALUE.mADC_Data_Width01}]
  set data_type1    [get_property value ${PARAM_VALUE.mADC_Data_Type01}]
  set decimation1   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode01}]
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]

  if {$slice1_enable || (($band == 1 || $band == 3 || $band == 4) && $slice0_enable)} {
    set freq1 [get_fabric_clk_freq 0 $samp_rate $data_type1 $sample_width1 $decimation1 $highSpeed 0]
  } else {
    set freq1 0
  }
  #-----------------------------------------------------------

  # ----------------- Slice 2 Settings -----------------------
  set sample_width2 [get_property value ${PARAM_VALUE.mADC_Data_Width02}]
  set data_type2    [get_property value ${PARAM_VALUE.mADC_Data_Type02}]
  set decimation2   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode02}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]

  if {$slice2_enable || (($band == 1 && $slice0_enable && $highSpeed) || ($band == 4 && $slice0_enable))} {
    set freq2 [get_fabric_clk_freq 0 $samp_rate $data_type2 $sample_width2 $decimation2 $highSpeed 0]
  } else {
    set freq2 0
  }
  #-----------------------------------------------------------

  # ----------------- Slice 3 Settings -----------------------
  set sample_width3 [get_property value ${PARAM_VALUE.mADC_Data_Width03}]
  set data_type3    [get_property value ${PARAM_VALUE.mADC_Data_Type03}]
  set decimation3   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode03}]
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]

  if {$slice3_enable || ($band == 4 && $slice0_enable) || (($band == 2 || $band == 3) && $slice2_enable)} {
    set freq3 [get_fabric_clk_freq 0 $samp_rate $data_type3 $sample_width3 $decimation3 $highSpeed 0]
  } else {
    set freq3 0
  }
  #-----------------------------------------------------------

  if {$mADC_Enable == 0} {
    set_property value 0.0 ${PARAM_VALUE.mADC_Fabric_Freq}
  } else {
    set axis_freq [set_axis_freq $freq0 $freq1 $freq2 $freq3]
    set_property value $axis_freq ${PARAM_VALUE.mADC_Fabric_Freq}
  }
}

proc update_PARAM_VALUE.mADC_Link_Coupling {PARAM_VALUE.mADC_Link_Coupling PARAM_VALUE.mADC_Enable PARAM_VALUE.Converter_Setup} {
  set adc0_Enable [get_property value ${PARAM_VALUE.mADC_Enable}]

  if {$adc0_Enable == 0} {
    set_property enabled false ${PARAM_VALUE.mADC_Link_Coupling}
  } else {
    set_property enabled true ${PARAM_VALUE.mADC_Link_Coupling}
  }
}

proc update_PARAM_VALUE.mADC_Multi_Tile_Sync {PARAM_VALUE.mADC_Multi_Tile_Sync PARAM_VALUE.mADC_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.ADC224_En PARAM_VALUE.mADC_Decimation_Mode00 PARAM_VALUE.mADC_Decimation_Mode01 PARAM_VALUE.mADC_Decimation_Mode02 PARAM_VALUE.mADC_Decimation_Mode03 PARAM_VALUE.Converter_Setup} {
  set TileEn         [get_property value ${PARAM_VALUE.mADC_Enable}]
  set slice0_enable  [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set tile0En        [get_property value ${PARAM_VALUE.ADC224_En}]
  set decimation0    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode00}]
  set decimation1    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode01}]
  set decimation2    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode02}]
  set decimation3    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode03}]

  if {$tile0En} {
    set cmnDecimation [set_commonVal $decimation0 $decimation1 $decimation2 $decimation3]
  } else {
    set cmnDecimation 0
  }

  if {$TileEn && $tile0En && ($cmnDecimation != -1) && $slice0_enable} {
    set_property enabled true ${PARAM_VALUE.mADC_Multi_Tile_Sync}
  } else {
    set_property enabled false ${PARAM_VALUE.mADC_Multi_Tile_Sync}
    set_property value false ${PARAM_VALUE.mADC_Multi_Tile_Sync}
  }
}

proc update_PARAM_VALUE.mADC_Band {PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set sliceSum  [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set_property range "0,1" ${PARAM_VALUE.mADC_Band}
  } else {
    set_property range "0,1,2,3,4" ${PARAM_VALUE.mADC_Band}
  }
}

proc update_PARAM_VALUE.mADC_Refclk_Div {PARAM_VALUE.mADC_Refclk_Div PARAM_VALUE.Converter_Setup PARAM_VALUE.mADC_PLL_Enable} {
  set pll_en     [get_property value ${PARAM_VALUE.mADC_PLL_Enable}]

  if {!($pll_en)} {
    set_property enabled false ${PARAM_VALUE.mADC_Refclk_Div}
  } else {
    set_property enabled true ${PARAM_VALUE.mADC_Refclk_Div}
  }
}

# ************** Slice 0 Tab *************************
proc update_PARAM_VALUE.mADC_Slice00_Enable {PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.Converter_Setup} {
  set slice00_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]

  if {$setup == 0} {
    set_property enabled true ${PARAM_VALUE.mADC_Slice00_Enable}
  } else {
    set_property value false ${PARAM_VALUE.mADC_Slice00_Enable}
    set_property enabled false ${PARAM_VALUE.mADC_Slice00_Enable}
  }
}

proc update_PARAM_VALUE.mADC_Dither00 {PARAM_VALUE.mADC_Dither00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.Converter_Setup} {
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set dither        [get_property value ${PARAM_VALUE.mADC_Dither00}]

  set dither_values [get_dither 0 $slice0_enable $dither 0 0 0]
  set_property enabled [lindex $dither_values 1] ${PARAM_VALUE.mADC_Dither00}
  set_property value [lindex $dither_values 0] ${PARAM_VALUE.mADC_Dither00}
}

proc update_PARAM_VALUE.mADC_Data_Type00 {PARAM_VALUE.mADC_Data_Type00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PARAM_VALUE.Converter_Setup} {
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]

  set data_values [get_adcData 0 $slice0_enable 0 0 0 0 0 0 $band]

  set_property enabled [lindex $data_values 1] ${PARAM_VALUE.mADC_Data_Type00}
  set_property range [lindex $data_values 0] ${PARAM_VALUE.mADC_Data_Type00}

}

proc update_PARAM_VALUE.mADC_Decimation_Mode00 {PARAM_VALUE.mADC_Decimation_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup PARAM_VALUE.mADC_Sampling_Rate} {
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sampleRate    [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]

  set decim_values [get_adcDecimation 0 $slice0_enable $mixerMode 0 0 0 0 0 $ipType $sampleRate]
  set_property enabled [lindex $decim_values 1] ${PARAM_VALUE.mADC_Decimation_Mode00}
  set_property range [lindex $decim_values 0] ${PARAM_VALUE.mADC_Decimation_Mode00}

}

proc update_PARAM_VALUE.mADC_CalOpt_Mode00 {PARAM_VALUE.mADC_CalOpt_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.mADC_Band PARAM_VALUE.RESERVED_3 PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  
  set adc_cal_mode_enable [get_vnc_en_cal_mode3 $ipType $vnc_enables]

  set dataIn $mixerMode
  set CalOpt_values [get_calOpt 0 $slice0_enable $mixerMode $mixerType $dataIn 0 0 0 0 $band $ipType $adc_cal_mode_enable]
  set_property enabled [lindex $CalOpt_values 1] ${PARAM_VALUE.mADC_CalOpt_Mode00}
  set_property range [lindex $CalOpt_values 0] ${PARAM_VALUE.mADC_CalOpt_Mode00}
}

proc update_PARAM_VALUE.mADC_Mixer_Type00 {PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Data_Type00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  set mixer_values [get_adcMixerType 0 $slice0_enable $data 0 0 0 0 0 0 $band $ipType]

  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mADC_Mixer_Type00}
  set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mADC_Mixer_Type00}

}

proc update_PARAM_VALUE.mADC_Mixer_Mode00 {PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Data_Type00 PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.mADC_Band MODELPARAM_VALUE.C_ADC0_Slices PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set mixer_values [get_adcMixerMode 0 $slice0_enable $data $mixerType 0 0 0 0 $band $sliceSum]

  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mADC_Mixer_Mode00}
  set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mADC_Mixer_Mode00}
}


proc update_PARAM_VALUE.mADC_Data_Width00 {PARAM_VALUE.mADC_Data_Width00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_Data_Type00 PARAM_VALUE.mADC_Decimation_Mode00 PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.mADC_Data_Width00}]
  set samp_rate     [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set data          [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ip_type       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set myData [set_adcDataWidths 0 $slice0_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed 0 0 0 0 $band $ip_type $rf_analyzer]
  set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.mADC_Data_Width00}
  set_property enabled [lindex $myData 2] ${PARAM_VALUE.mADC_Data_Width00}

}

proc update_PARAM_VALUE.mADC_NCO_Freq00 {PARAM_VALUE.mADC_NCO_Freq00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set ncoFreq       [get_property value ${PARAM_VALUE.mADC_NCO_Freq00}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set device ${PROJECT_PARAM.DEVICE}

  set_property range "-10.0,10.0" ${PARAM_VALUE.mADC_NCO_Freq00}

 set nco_frq_values [get_nco_settings 0 $slice0_enable $mixerMode $ncoFreq 0 0 $band]
  set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.mADC_NCO_Freq00}
}

proc update_PARAM_VALUE.mADC_NCO_Phase00 {PARAM_VALUE.mADC_NCO_Phase00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set ncoPhase      [get_property value ${PARAM_VALUE.mADC_NCO_Phase00}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set device ${PROJECT_PARAM.DEVICE}

  set nco_phase_values [get_nco_settings 0 $slice0_enable $mixerMode $ncoPhase 0 0 $band]
  set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.mADC_NCO_Phase00}
}

proc update_PARAM_VALUE.mADC_Neg_Quadrature00 {PARAM_VALUE.mADC_Neg_Quadrature00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Band PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.Converter_Setup} {
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set negQuad       [get_property value ${PARAM_VALUE.mADC_Neg_Quadrature00}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]

  set neg_quad_values [get_neg_quad 0 $slice0_enable $mixerType $mixerMode $negQuad 0 0 $band]

  set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.mADC_Neg_Quadrature00}
  set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.mADC_Neg_Quadrature00}
}

proc update_PARAM_VALUE.mADC_Coarse_Mixer_Freq00 {PARAM_VALUE.mADC_Coarse_Mixer_Freq00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  set frq_values [get_coarse_settings 0 $slice0_enable $mixerType $mixerMode 0 0 $band $ipType]
  set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.mADC_Coarse_Mixer_Freq00}
  set_property range [lindex $frq_values 0] ${PARAM_VALUE.mADC_Coarse_Mixer_Freq00}
}

proc update_PARAM_VALUE.mADC_Nyquist00 {PARAM_VALUE.mADC_Nyquist00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set nyquist       [get_property value ${PARAM_VALUE.mADC_Nyquist00}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]

  set dataIn $mixerMode
  set nyquist_values [get_nyquist 0 $slice0_enable $mixerMode 0 $dataIn 0 0 0 0 $band 4]
  set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.mADC_Nyquist00}
  set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.mADC_Nyquist00}
}

proc update_PARAM_VALUE.mADC_Bypass_BG_Cal00 {PARAM_VALUE.mADC_Bypass_BG_Cal00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Data_Width00 PARAM_VALUE.mADC_Decimation_Mode00 MODELPARAM_VALUE.C_ADC0_Slices} {
  set enable        [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set dataWidth     [get_property value ${PARAM_VALUE.mADC_Data_Width00}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set enableVal [get_bgCal $enable $mixerMode $dataWidth $decimation $sliceSum]

  set_property enabled $enableVal ${PARAM_VALUE.mADC_Bypass_BG_Cal00}
  if {!$enableVal} {
    # If property not enabled set back to false
    set_property value false ${PARAM_VALUE.mADC_Bypass_BG_Cal00}
  }
}

proc update_PARAM_VALUE.mADC_RESERVED_1_00 {PARAM_VALUE.mADC_RESERVED_1_00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Data_Width00 PARAM_VALUE.mADC_Decimation_Mode00 MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type} {
  set enable        [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set dataWidth     [get_property value ${PARAM_VALUE.mADC_Data_Width00}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  set adc_ll_enable [get_vnc_en_adc_ll $ipType $vnc_enables]

  set enableVal [get_ll $enable $mixerMode $decimation $ipType 0 $adc_ll_enable]

  set_property enabled $enableVal ${PARAM_VALUE.mADC_RESERVED_1_00}
  if {!$enableVal} {
    # If property not enabled set back to 0
    set_property value 0 ${PARAM_VALUE.mADC_RESERVED_1_00}
  }
}

proc update_PARAM_VALUE.mADC_TDD_RTS00 {PARAM_VALUE.mADC_TDD_RTS00 PARAM_VALUE.mADC_Mixer_Type00 MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1} {
    set_property range "0,1" ${PARAM_VALUE.mADC_TDD_RTS00}
  } else {
    set_property range "0" ${PARAM_VALUE.mADC_TDD_RTS00}
  } 
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  set_property enabled $enableVal ${PARAM_VALUE.mADC_TDD_RTS00}
  if {!$enableVal} {
    set_property value 0 ${PARAM_VALUE.mADC_TDD_RTS00}
  }
} 

proc update_PARAM_VALUE.mADC_OBS00 {PARAM_VALUE.mADC_OBS00 PARAM_VALUE.mADC_Mixer_Type00 MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mADC_OBS00}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  set_property enabled $enableVal ${PARAM_VALUE.mADC_OBS00}
  if {!$enableVal} {
    set_property value false ${PARAM_VALUE.mADC_OBS00}
  }
} 

# ****************************************************

# ************** Slice 1 Tab *************************
  # When using a 4G part hide everything in this slice.
proc update_PARAM_VALUE.mADC_Slice01_Enable {PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerMode0    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$setup == 0} {
    if {$highSpeed == 1} {
      set_property enabled false ${PARAM_VALUE.mADC_Slice01_Enable}
      set_property value $slice0_enable ${PARAM_VALUE.mADC_Slice01_Enable}
    } else {
      set enable_list [get_adcEnable 1 $slice1_enable $mixerMode0 $slice0_enable $band]
      set_property value [lindex $enable_list 0] ${PARAM_VALUE.mADC_Slice01_Enable}
      set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.mADC_Slice01_Enable}
    }
  } else {
    set_property enabled false ${PARAM_VALUE.mADC_Slice01_Enable}
    set_property value false ${PARAM_VALUE.mADC_Slice01_Enable}
  }
}

proc update_PARAM_VALUE.mADC_Dither01 {PARAM_VALUE.mADC_Dither01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Dither00 PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set dither        [get_property value ${PARAM_VALUE.mADC_Dither01}]
  set dither0       [get_property value ${PARAM_VALUE.mADC_Dither00}]
  set mixer0        [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set dither_values [get_dither 1 $slice1_enable $dither $mixer0 $dither0 $highSpeed]
  set_property enabled [lindex $dither_values 1] ${PARAM_VALUE.mADC_Dither01}
  set_property value [lindex $dither_values 0] ${PARAM_VALUE.mADC_Dither01}
}

proc update_PARAM_VALUE.mADC_Data_Type01 {PARAM_VALUE.mADC_Data_Type01 PARAM_VALUE.mADC_Data_Type00 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set data0         [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set mixerMode0    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set data_values [get_adcData 1 $slice1_enable $slice0_enable $data0 $mixerMode0 0 0 0 $band]
  if {$highSpeed} {
    set_property range $data0 ${PARAM_VALUE.mADC_Data_Type01}
  } else {
    set_property enabled [lindex $data_values 1] ${PARAM_VALUE.mADC_Data_Type01}
    set_property range [lindex $data_values 0] ${PARAM_VALUE.mADC_Data_Type01}
  }
}

proc update_PARAM_VALUE.mADC_Decimation_Mode01 {PARAM_VALUE.mADC_Decimation_Mode01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Decimation_Mode00 PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup PARAM_VALUE.mADC_Sampling_Rate} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set decimation0   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode00}]
  set mixerMode1    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set sampleRate    [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set decim_values [get_adcDecimation 1 $slice1_enable $mixerMode1 $slice0_enable $decimation0 0 0 $band $ipType $sampleRate]
  if {$highSpeed} {
    set_property range $decimation0 ${PARAM_VALUE.mADC_Decimation_Mode01}
  } else {
    set_property enabled [lindex $decim_values 1] ${PARAM_VALUE.mADC_Decimation_Mode01}
    set_property range [lindex $decim_values 0] ${PARAM_VALUE.mADC_Decimation_Mode01}
  }

}

proc update_PARAM_VALUE.mADC_CalOpt_Mode01 {PARAM_VALUE.mADC_CalOpt_Mode01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_CalOpt_Mode00 PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_Mixer_Type01 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PARAM_VALUE.RESERVED_3 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set chop0         [get_property value ${PARAM_VALUE.mADC_CalOpt_Mode00}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type01}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  
  set adc_cal_mode_enable [get_vnc_en_cal_mode3 $ipType $vnc_enables]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set dataIn $mixerMode
  if {$highSpeed} {
    set_property range $chop0 ${PARAM_VALUE.mADC_CalOpt_Mode01}
    set_property enabled false ${PARAM_VALUE.mADC_CalOpt_Mode01}
  } else {
    set CalOpt_values [get_calOpt 1 $slice1_enable $mixerMode $mixerType $dataIn $slice0_enable $chop0 0 0 $band $ipType $adc_cal_mode_enable]
    set_property enabled [lindex $CalOpt_values 1] ${PARAM_VALUE.mADC_CalOpt_Mode01}
    set_property range [lindex $CalOpt_values 0] ${PARAM_VALUE.mADC_CalOpt_Mode01}
  }
}

proc update_PARAM_VALUE.mADC_Mixer_Type01 {PARAM_VALUE.mADC_Mixer_Type01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Data_Type01 PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.mADC_Data_Type01}]
  set mixerType0    [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]
  set mixerMode0    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set mixer_values [get_adcMixerType 1 $slice1_enable $data $slice0_enable $mixerType0 $mixerMode0 0 0 0 $band $ipType]
  if {$highSpeed} {
    set_property range $mixerType0 ${PARAM_VALUE.mADC_Mixer_Type01}
  } else {
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mADC_Mixer_Type01}
    set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mADC_Mixer_Type01}
  }
}

proc update_PARAM_VALUE.mADC_Mixer_Mode01 {PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Data_Type01 PARAM_VALUE.mADC_Mixer_Type01 PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.mADC_Data_Type01}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type01}]
  set mixerMode0    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set_property range $mixerMode0 ${PARAM_VALUE.mADC_Mixer_Mode01}
  } else {
    set mixer_values [get_adcMixerMode 1 $slice1_enable $data $mixerType $slice0_enable $mixerMode0 0 0 $band 4]
    set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mADC_Mixer_Mode01}
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mADC_Mixer_Mode01}
  }
}

proc update_PARAM_VALUE.mADC_Data_Width01 {PARAM_VALUE.mADC_Data_Width01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_Data_Type01 PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_Decimation_Mode01 PARAM_VALUE.mADC_Data_Width00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.mADC_Data_Width01}]
  set samp_rate     [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set data          [get_property value ${PARAM_VALUE.mADC_Data_Type01}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode01}]
  set sample_width0 [get_property value ${PARAM_VALUE.mADC_Data_Width00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ip_type       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed == 1} {
    set_property range $sample_width0 ${PARAM_VALUE.mADC_Data_Width01}
    set_property enabled false ${PARAM_VALUE.mADC_Data_Width01}
  } else {
    set myData [set_adcDataWidths 1 $slice1_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed $slice0_enable $sample_width0 0 0 $band $ip_type $rf_analyzer]
    set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.mADC_Data_Width01}
    set_property enabled [lindex $myData 2] ${PARAM_VALUE.mADC_Data_Width01}
  }
}

proc update_PARAM_VALUE.mADC_NCO_Freq01 {PARAM_VALUE.mADC_NCO_Freq01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_NCO_Freq00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set ncoFreq       [get_property value ${PARAM_VALUE.mADC_NCO_Freq01}]
  set ncoFreq0      [get_property value ${PARAM_VALUE.mADC_NCO_Freq00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set_property range "-10.0,10.0" ${PARAM_VALUE.mADC_NCO_Freq01}

  if {$highSpeed} {
    set_property enabled false ${PARAM_VALUE.mADC_NCO_Freq01}
    set_property value $ncoFreq0 ${PARAM_VALUE.mADC_NCO_Freq01}
  } else {
    set nco_frq_values [get_nco_settings 1 $slice1_enable $mixerMode $ncoFreq $slice0_enable 0 $band]
    set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.mADC_NCO_Freq01}
    set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.mADC_NCO_Freq01}
  }
}

proc update_PARAM_VALUE.mADC_NCO_Phase01 {PARAM_VALUE.mADC_NCO_Phase01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_NCO_Phase00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set ncoPhase      [get_property value ${PARAM_VALUE.mADC_NCO_Phase01}]
  set ncoPhase0     [get_property value ${PARAM_VALUE.mADC_NCO_Phase00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set_property enabled false ${PARAM_VALUE.mADC_NCO_Phase01}
    set_property value $ncoPhase0 ${PARAM_VALUE.mADC_NCO_Phase01}
  } else {
    set nco_phase_values [get_nco_settings 1 $slice1_enable $mixerMode $ncoPhase $slice0_enable 0 $band]
    set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.mADC_NCO_Phase01}
    set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.mADC_NCO_Phase01}
  }
}

proc update_PARAM_VALUE.mADC_Neg_Quadrature01 {PARAM_VALUE.mADC_Neg_Quadrature01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Mixer_Type01 PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_Neg_Quadrature00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type01}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set negQuad       [get_property value ${PARAM_VALUE.mADC_Neg_Quadrature01}]
  set negQuad0      [get_property value ${PARAM_VALUE.mADC_Neg_Quadrature00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set_property value $negQuad0 ${PARAM_VALUE.mADC_Neg_Quadrature01}
    set_property enabled false ${PARAM_VALUE.mADC_Neg_Quadrature01}
  } else {
    set neg_quad_values [get_neg_quad 1 $slice1_enable $mixerType $mixerMode $negQuad $slice0_enable 0 $band]
    set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.mADC_Neg_Quadrature01}
    set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.mADC_Neg_Quadrature01}
  }
}

proc update_PARAM_VALUE.mADC_Coarse_Mixer_Freq01 {PARAM_VALUE.mADC_Coarse_Mixer_Freq01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Mixer_Type01 PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_Coarse_Mixer_Freq00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type01}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set freq0         [get_property value ${PARAM_VALUE.mADC_Coarse_Mixer_Freq00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set_property value $freq0 ${PARAM_VALUE.mADC_Coarse_Mixer_Freq01}
    set_property enabled false ${PARAM_VALUE.mADC_Coarse_Mixer_Freq01}
  } else {
    set frq_values [get_coarse_settings 1 $slice1_enable $mixerType $mixerMode $slice0_enable 0 $band $ipType]
    set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.mADC_Coarse_Mixer_Freq01}
    set_property range [lindex $frq_values 0] ${PARAM_VALUE.mADC_Coarse_Mixer_Freq01}
  }
}

proc update_PARAM_VALUE.mADC_Nyquist01 {PARAM_VALUE.mADC_Nyquist01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_Mixer_Type01 PARAM_VALUE.mADC_Nyquist00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice1_enable [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set nyquist       [get_property value ${PARAM_VALUE.mADC_Nyquist01}]
  set nyquist0      [get_property value ${PARAM_VALUE.mADC_Nyquist00}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type01}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set dataIn $mixerMode
  if {$highSpeed} {
    set_property range $nyquist0 ${PARAM_VALUE.mADC_Nyquist01}
    set_property enabled false ${PARAM_VALUE.mADC_Nyquist01}
  } else {
    set nyquist_values [get_nyquist 1 $slice1_enable $mixerMode $mixerType $dataIn $slice0_enable $nyquist0 0 0 $band 4]
    set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.mADC_Nyquist01}
    set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.mADC_Nyquist01}
  }
}

proc update_PARAM_VALUE.mADC_Bypass_BG_Cal01 {PARAM_VALUE.mADC_Bypass_BG_Cal01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_Data_Width01 PARAM_VALUE.mADC_Decimation_Mode01 PARAM_VALUE.mADC_Bypass_BG_Cal00 MODELPARAM_VALUE.C_ADC0_Slices} {
  set enable        [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set dataWidth     [get_property value ${PARAM_VALUE.mADC_Data_Width01}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode01}]
  set BgCal0        [get_property value ${PARAM_VALUE.mADC_Bypass_BG_Cal00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set enableVal [get_bgCal $enable $mixerMode $dataWidth $decimation $sliceSum]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set_property value $BgCal0 ${PARAM_VALUE.mADC_Bypass_BG_Cal01}
  } else {
    set_property enabled $enableVal ${PARAM_VALUE.mADC_Bypass_BG_Cal01}
    if {!$enableVal} {
      # If property not enabled set back to false
      set_property value false ${PARAM_VALUE.mADC_Bypass_BG_Cal01}
    }
  }
}

proc update_PARAM_VALUE.mADC_RESERVED_1_01 {PARAM_VALUE.mADC_RESERVED_1_01 PARAM_VALUE.mADC_RESERVED_1_00 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_Data_Width01 PARAM_VALUE.mADC_Decimation_Mode01 MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_ADC0_Slices} {
  set enable        [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set dataWidth     [get_property value ${PARAM_VALUE.mADC_Data_Width01}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode01}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  set adc_ll_enable [get_vnc_en_adc_ll $ipType $vnc_enables]
  set lm0           [get_property value ${PARAM_VALUE.mADC_RESERVED_1_00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  set enableVal [get_ll $enable $mixerMode $decimation $ipType 0 $adc_ll_enable]
  if {$highSpeed} {
    set_property value $lm0 ${PARAM_VALUE.mADC_RESERVED_1_01}
    set_property enabled false ${PARAM_VALUE.mADC_RESERVED_1_01}
  } else {
    set_property enabled $enableVal ${PARAM_VALUE.mADC_RESERVED_1_01}
    if {!$enableVal} {
      # If property not enabled set back to 0
      set_property value 0 ${PARAM_VALUE.mADC_RESERVED_1_01}
    }
  }
}

proc update_PARAM_VALUE.mADC_TDD_RTS01 {PARAM_VALUE.mADC_TDD_RTS01 PARAM_VALUE.mADC_Mixer_Type01 PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_TDD_RTS00 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.mADC_Mixer_Type01}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set tdd0          [get_property value ${PARAM_VALUE.mADC_TDD_RTS00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1} {
    set_property range "0,1" ${PARAM_VALUE.mADC_TDD_RTS01}
  } else {
    set_property range "0" ${PARAM_VALUE.mADC_TDD_RTS01}
  }
  
  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }
  
  if {$highSpeed} {
    set_property value $tdd0 ${PARAM_VALUE.mADC_TDD_RTS01}
    set_property enabled false ${PARAM_VALUE.mADC_TDD_RTS01}
  } else {
    if {$mixerMode == 1} {
      set_property value $tdd0 ${PARAM_VALUE.mADC_TDD_RTS01}
      set_property enabled false ${PARAM_VALUE.mADC_TDD_RTS01}
    } else {
      set_property enabled $enableVal ${PARAM_VALUE.mADC_TDD_RTS01}
      if {!$enableVal} {
        set_property value 0 ${PARAM_VALUE.mADC_TDD_RTS01}
      }
    }
  }
}

proc update_PARAM_VALUE.mADC_OBS01 {PARAM_VALUE.mADC_OBS01 PARAM_VALUE.mADC_Mixer_Type01 PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_OBS00 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.mADC_Mixer_Type01}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set obs0          [get_property value ${PARAM_VALUE.mADC_OBS00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }
  
  if {$highSpeed} {
    set_property value $obs0 ${PARAM_VALUE.mADC_OBS01}
    set_property enabled false ${PARAM_VALUE.mADC_OBS01}
  } else {
    if {$mixerMode == 1} {
      set_property value $obs0 ${PARAM_VALUE.mADC_OBS01}
      set_property enabled false ${PARAM_VALUE.mADC_OBS01}
    } else {
      set_property enabled $enableVal ${PARAM_VALUE.mADC_OBS01}
      if {!$enableVal} {
        set_property value 0 ${PARAM_VALUE.mADC_OBS01}
      }
    }
  }
}

# ****************************************************

# ************** Slice 2 Tab *************************
proc update_PARAM_VALUE.mADC_Slice02_Enable {PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$setup == 0} {
    if {$sliceSum == 1} {
  	  set enable_list [list "false" "false"]
    } elseif {$sliceSum == 2} {
      set enable_list [get_adcEnable 1 $slice2_enable $mixerMode $slice0_enable $band]
    } else {
      set enable_list [get_adcEnable 2 $slice2_enable 0 $slice0_enable $band]
    }
    set_property value [lindex $enable_list 0] ${PARAM_VALUE.mADC_Slice02_Enable}
    set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.mADC_Slice02_Enable}
  } else {
    set_property value false ${PARAM_VALUE.mADC_Slice02_Enable}
    set_property enabled false ${PARAM_VALUE.mADC_Slice02_Enable}
  }
}

proc update_PARAM_VALUE.mADC_Dither02 {PARAM_VALUE.mADC_Dither02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Dither00 PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set dither        [get_property value ${PARAM_VALUE.mADC_Dither02}]
  set dither0       [get_property value ${PARAM_VALUE.mADC_Dither00}]
  set mixer0        [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set dither_values [get_dither 2 $slice2_enable $dither $mixer0 $dither0 $highSpeed]
  set_property enabled [lindex $dither_values 1] ${PARAM_VALUE.mADC_Dither02}
  set_property value [lindex $dither_values 0] ${PARAM_VALUE.mADC_Dither02}
}

proc update_PARAM_VALUE.mADC_Data_Type02 {PARAM_VALUE.mADC_Data_Type02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Data_Type00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set data0         [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set mixerMode0    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set data_values [get_adcData 1 $slice2_enable $slice0_enable $data0 $mixerMode0 0 0 0 $band]
  } else {
    set data_values [get_adcData 2 $slice2_enable $slice0_enable $data0 $mixerMode0 0 0 0 $band]
 }
  set_property enabled [lindex $data_values 1] ${PARAM_VALUE.mADC_Data_Type02}
  set_property range [lindex $data_values 0] ${PARAM_VALUE.mADC_Data_Type02}

}

proc update_PARAM_VALUE.mADC_Decimation_Mode02 {PARAM_VALUE.mADC_Decimation_Mode02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Decimation_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup PARAM_VALUE.mADC_Sampling_Rate} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set decimation0   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode00}]
  set mixerMode2    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set sampleRate    [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set decim_values [get_adcDecimation 1 $slice2_enable $mixerMode2 $slice0_enable $decimation0 0 0 $band $ipType $sampleRate]
  } else {
    set decim_values [get_adcDecimation 2 $slice2_enable $mixerMode2 $slice0_enable $decimation0 0 0 $band $ipType $sampleRate]
  }
  set_property enabled [lindex $decim_values 1] ${PARAM_VALUE.mADC_Decimation_Mode02}
  set_property range [lindex $decim_values 0] ${PARAM_VALUE.mADC_Decimation_Mode02}
}

proc update_PARAM_VALUE.mADC_CalOpt_Mode02 {PARAM_VALUE.mADC_CalOpt_Mode02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_CalOpt_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PARAM_VALUE.RESERVED_3 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set chop0         [get_property value ${PARAM_VALUE.mADC_CalOpt_Mode00}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  
  set adc_cal_mode_enable [get_vnc_en_cal_mode3 $ipType $vnc_enables]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set dataIn $mixerMode

  if {$highSpeed} {
    set CalOpt_values [get_calOpt 1 $slice2_enable $mixerMode $mixerType $dataIn $slice0_enable $chop0 0 0 $band $ipType $adc_cal_mode_enable]
  } else {
    set CalOpt_values [get_calOpt 2 $slice2_enable $mixerMode $mixerType $dataIn $slice0_enable $chop0 0 0 $band $ipType $adc_cal_mode_enable]
  }
  set_property enabled [lindex $CalOpt_values 1] ${PARAM_VALUE.mADC_CalOpt_Mode02}
  set_property range [lindex $CalOpt_values 0] ${PARAM_VALUE.mADC_CalOpt_Mode02}
}

proc update_PARAM_VALUE.mADC_Mixer_Type02 {PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Data_Type02 PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.mADC_Data_Type02}]
  set mixerType0    [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]
  set mixerMode0    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set mixer_values [get_adcMixerType 1 $slice2_enable $data $slice0_enable $mixerType0 $mixerMode0 0 0 0 $band $ipType]
  } else {
    set mixer_values [get_adcMixerType 2 $slice2_enable $data $slice0_enable $mixerType0 $mixerMode0 0 0 0 $band $ipType]
  }
  set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mADC_Mixer_Type02}
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mADC_Mixer_Type02}
}

proc update_PARAM_VALUE.mADC_Mixer_Mode02 {PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Data_Type02 PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.mADC_Data_Type02}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]
  set mixerMode0    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set mixer_values [get_adcMixerMode 1 $slice2_enable $data $mixerType $slice0_enable $mixerMode0 0 0 $band 2]
  } else {
    set mixer_values [get_adcMixerMode 2 $slice2_enable $data $mixerType $slice0_enable $mixerMode0 0 0 $band 4]
  }
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mADC_Mixer_Mode02}
  set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mADC_Mixer_Mode02}
}

proc update_PARAM_VALUE.mADC_Data_Width02 {PARAM_VALUE.mADC_Data_Width02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_Data_Type02 PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Decimation_Mode02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Data_Width00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.mADC_Data_Width02}]
  set samp_rate     [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set data          [get_property value ${PARAM_VALUE.mADC_Data_Type02}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode02}]
  set sample_width0 [get_property value ${PARAM_VALUE.mADC_Data_Width00}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ip_type       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed == 1} {
    set myData [set_adcDataWidths 1 $slice2_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed $slice0_enable $sample_width0 0 0 $band $ip_type $rf_analyzer]
  } else {
    set myData [set_adcDataWidths 2 $slice2_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed $slice0_enable $sample_width0 0 0 $band $ip_type $rf_analyzer]
  }
  set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.mADC_Data_Width02}
  set_property enabled [lindex $myData 2] ${PARAM_VALUE.mADC_Data_Width02}
}

proc update_PARAM_VALUE.mADC_NCO_Freq02 {PARAM_VALUE.mADC_NCO_Freq02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set ncoFreq       [get_property value ${PARAM_VALUE.mADC_NCO_Freq02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set_property range "-10.0,10.0" ${PARAM_VALUE.mADC_NCO_Freq02}

  if {$highSpeed} {
    set nco_frq_values [get_nco_settings 1 $slice2_enable $mixerMode $ncoFreq $slice0_enable 0 $band]
  } else {
    set nco_frq_values [get_nco_settings 2 $slice2_enable $mixerMode $ncoFreq $slice0_enable 0 $band]
  }
  set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.mADC_NCO_Freq02}
  set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.mADC_NCO_Freq02}
}

proc update_PARAM_VALUE.mADC_NCO_Phase02 {PARAM_VALUE.mADC_NCO_Phase02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set ncoPhase      [get_property value ${PARAM_VALUE.mADC_NCO_Phase02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set nco_phase_values [get_nco_settings 1 $slice2_enable $mixerMode $ncoPhase $slice0_enable 0 $band]
  } else {
    set nco_phase_values [get_nco_settings 2 $slice2_enable $mixerMode $ncoPhase $slice0_enable 0 $band]
  }
  set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.mADC_NCO_Phase02}
  set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.mADC_NCO_Phase02}
}

proc update_PARAM_VALUE.mADC_Neg_Quadrature02 {PARAM_VALUE.mADC_Neg_Quadrature02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set negQuad       [get_property value ${PARAM_VALUE.mADC_Neg_Quadrature02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set neg_quad_values [get_neg_quad 1 $slice2_enable $mixerType $mixerMode $negQuad $slice0_enable 0 $band]
  } else {
    set neg_quad_values [get_neg_quad 2 $slice2_enable $mixerType $mixerMode $negQuad $slice0_enable 0 $band]
  }
  set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.mADC_Neg_Quadrature02}
  set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.mADC_Neg_Quadrature02}
}

proc update_PARAM_VALUE.mADC_Coarse_Mixer_Freq02 {PARAM_VALUE.mADC_Coarse_Mixer_Freq02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set frq_values [get_coarse_settings 1 $slice2_enable $mixerType $mixerMode $slice0_enable 0 $band $ipType]
  } else {
    set frq_values [get_coarse_settings 2 $slice2_enable $mixerType $mixerMode $slice0_enable 0 $band $ipType]
  }
  set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.mADC_Coarse_Mixer_Freq02}
  set_property range [lindex $frq_values 0] ${PARAM_VALUE.mADC_Coarse_Mixer_Freq02}

}

proc update_PARAM_VALUE.mADC_Nyquist02 {PARAM_VALUE.mADC_Nyquist02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_Nyquist00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set nyquist       [get_property value ${PARAM_VALUE.mADC_Nyquist02}]
  set nyquist0      [get_property value ${PARAM_VALUE.mADC_Nyquist00}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set dataIn $mixerMode

  if {$highSpeed} {
    set nyquist_values [get_nyquist 1 $slice2_enable $mixerMode $mixerType $dataIn $slice0_enable $nyquist0 0 0 $band 4]
  } else {
    set nyquist_values [get_nyquist 2 $slice2_enable $mixerMode $mixerType $dataIn $slice0_enable $nyquist0 0 0 $band 4]
  }
  set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.mADC_Nyquist02}
  set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.mADC_Nyquist02}
}

proc update_PARAM_VALUE.mADC_Bypass_BG_Cal02 {PARAM_VALUE.mADC_Bypass_BG_Cal02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Data_Width02 PARAM_VALUE.mADC_Decimation_Mode02 MODELPARAM_VALUE.C_ADC0_Slices} {
  set enable        [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set dataWidth     [get_property value ${PARAM_VALUE.mADC_Data_Width02}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode02}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set enableVal [get_bgCal $enable $mixerMode $dataWidth $decimation $sliceSum]

  set_property enabled $enableVal ${PARAM_VALUE.mADC_Bypass_BG_Cal02}
  if {!$enableVal} {
    # If property not enabled set back to false
    set_property value false ${PARAM_VALUE.mADC_Bypass_BG_Cal02}
  }
}

proc update_PARAM_VALUE.mADC_RESERVED_1_02 {PARAM_VALUE.mADC_RESERVED_1_02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Data_Width02 PARAM_VALUE.mADC_Decimation_Mode02 MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type} {
  set enable        [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set dataWidth     [get_property value ${PARAM_VALUE.mADC_Data_Width02}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode02}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  set adc_ll_enable [get_vnc_en_adc_ll $ipType $vnc_enables]

  set enableVal [get_ll $enable $mixerMode $decimation $ipType 0 $adc_ll_enable]

  set_property enabled $enableVal ${PARAM_VALUE.mADC_RESERVED_1_02}
  if {!$enableVal} {
    # If property not enabled set back to 0
    set_property value 0 ${PARAM_VALUE.mADC_RESERVED_1_02}
  }
}

proc update_PARAM_VALUE.mADC_TDD_RTS02 {PARAM_VALUE.mADC_TDD_RTS02 PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_TDD_RTS00 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set tdd0          [get_property value ${PARAM_VALUE.mADC_TDD_RTS00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1} {
    set_property range "0,1" ${PARAM_VALUE.mADC_TDD_RTS02}
  } else {
    set_property range "0" ${PARAM_VALUE.mADC_TDD_RTS02}
  }
  
  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  if {$highSpeed && $mixerMode == 1} {
    set_property value $tdd0 ${PARAM_VALUE.mADC_TDD_RTS02}
    set_property enabled false ${PARAM_VALUE.mADC_TDD_RTS02}
  } else {
    set_property enabled $enableVal ${PARAM_VALUE.mADC_TDD_RTS02}
    if {!$enableVal} {
      set_property value 0 ${PARAM_VALUE.mADC_TDD_RTS02}
    }
  }
}

proc update_PARAM_VALUE.mADC_OBS02 {PARAM_VALUE.mADC_OBS02 PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_OBS00 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set obs0          [get_property value ${PARAM_VALUE.mADC_OBS00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  if {$highSpeed && $mixerMode == 1} {
    set_property value $obs0 ${PARAM_VALUE.mADC_OBS02}
    set_property enabled false ${PARAM_VALUE.mADC_OBS02}
  } else {
    set_property enabled $enableVal ${PARAM_VALUE.mADC_OBS02}
    if {!$enableVal} {
      set_property value 0 ${PARAM_VALUE.mADC_OBS02}
    }
  }
}

# ****************************************************

# ************** Slice 3 Tab *************************
proc update_PARAM_VALUE.mADC_Slice03_Enable {PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set mixerMode2    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$setup == 0} {
    if {$highSpeed == 1} {
      set_property enabled false ${PARAM_VALUE.mADC_Slice03_Enable}
      set_property value $slice2_enable ${PARAM_VALUE.mADC_Slice03_Enable}
    } else {
      set enable_list [get_adcEnable 3 $slice3_enable $mixerMode2 $slice2_enable $band]
      set_property value [lindex $enable_list 0] ${PARAM_VALUE.mADC_Slice03_Enable}
      set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.mADC_Slice03_Enable}
    }
  } else {
    set_property value false ${PARAM_VALUE.mADC_Slice03_Enable}
    set_property enabled false ${PARAM_VALUE.mADC_Slice03_Enable}
  }
}

proc update_PARAM_VALUE.mADC_Dither03 {PARAM_VALUE.mADC_Dither03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Dither02 PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set dither        [get_property value ${PARAM_VALUE.mADC_Dither03}]
  set dither2       [get_property value ${PARAM_VALUE.mADC_Dither02}]
  set mixer2        [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set dither_values [get_dither 3 $slice3_enable $dither $mixer2 $dither2 $highSpeed]
  set_property enabled [lindex $dither_values 1] ${PARAM_VALUE.mADC_Dither03}
  set_property value [lindex $dither_values 0] ${PARAM_VALUE.mADC_Dither03}
}

proc update_PARAM_VALUE.mADC_Data_Type03 {PARAM_VALUE.mADC_Data_Type03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Data_Type02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Data_Type00 PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set data0         [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set mixerMode0    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set data2         [get_property value ${PARAM_VALUE.mADC_Data_Type02}]
  set mixerMode2    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set_property range $data2 ${PARAM_VALUE.mADC_Data_Type03}
  } else {
    set data_values [get_adcData 3 $slice3_enable $slice0_enable $data0 $mixerMode0 $slice2_enable $data2 $mixerMode2 $band]
    set_property enabled [lindex $data_values 1] ${PARAM_VALUE.mADC_Data_Type03}
    set_property range [lindex $data_values 0] ${PARAM_VALUE.mADC_Data_Type03}
  }
}

proc update_PARAM_VALUE.mADC_Decimation_Mode03 {PARAM_VALUE.mADC_Decimation_Mode03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Decimation_Mode02 PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Decimation_Mode00 PARAM_VALUE.mADC_Band MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup PARAM_VALUE.mADC_Sampling_Rate} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set mixerMode3    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set decimation0   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode00}]
  set decimation2   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set sampleRate    [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set decim_values [get_adcDecimation 3 $slice3_enable $mixerMode3 $slice0_enable $decimation0 $slice2_enable $decimation2 $band $ipType $sampleRate]
  if {$highSpeed} {
    set_property range $decimation2 ${PARAM_VALUE.mADC_Decimation_Mode03}
  } else {
    set_property enabled [lindex $decim_values 1] ${PARAM_VALUE.mADC_Decimation_Mode03}
    set_property range [lindex $decim_values 0] ${PARAM_VALUE.mADC_Decimation_Mode03}
  }
}

proc update_PARAM_VALUE.mADC_CalOpt_Mode03 {PARAM_VALUE.mADC_CalOpt_Mode03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_CalOpt_Mode02 PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_Mixer_Type03 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_CalOpt_Mode00 PARAM_VALUE.mADC_Band PARAM_VALUE.RESERVED_3 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set chop0         [get_property value ${PARAM_VALUE.mADC_CalOpt_Mode00}]
  set chop2         [get_property value ${PARAM_VALUE.mADC_CalOpt_Mode02}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type03}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  
  set adc_cal_mode_enable [get_vnc_en_cal_mode3 $ipType $vnc_enables]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set dataIn $mixerMode
  if {$highSpeed} {
    set_property range $chop2 ${PARAM_VALUE.mADC_CalOpt_Mode03}
    set_property enabled false ${PARAM_VALUE.mADC_CalOpt_Mode03}
  } else {
    set CalOpt_values [get_calOpt 3 $slice3_enable $mixerMode $mixerType $dataIn $slice0_enable $chop0 $slice2_enable $chop2 $band $ipType $adc_cal_mode_enable]
    set_property enabled [lindex $CalOpt_values 1] ${PARAM_VALUE.mADC_CalOpt_Mode03}
    set_property range [lindex $CalOpt_values 0] ${PARAM_VALUE.mADC_CalOpt_Mode03}
  }
}

proc update_PARAM_VALUE.mADC_Mixer_Type03 {PARAM_VALUE.mADC_Mixer_Type03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Data_Type03 PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set data          [get_property value ${PARAM_VALUE.mADC_Data_Type03}]
  set mixerType2    [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]
  set mixerMode2    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set_property range $mixerType2 ${PARAM_VALUE.mADC_Mixer_Type03}
  } else {
    set mixer_values [get_adcMixerType 3 $slice3_enable $data $slice0_enable 0 0 $slice2_enable $mixerType2 $mixerMode2 $band $ipType]
    set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mADC_Mixer_Type03}
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mADC_Mixer_Type03}
  }
}

proc update_PARAM_VALUE.mADC_Mixer_Mode03 {PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Data_Type03 PARAM_VALUE.mADC_Mixer_Type03 PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set data          [get_property value ${PARAM_VALUE.mADC_Data_Type03}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type03}]
  set mixerMode0    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set mixerMode2    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set_property range $mixerMode2 ${PARAM_VALUE.mADC_Mixer_Mode03}
  } else {
    set mixer_values [get_adcMixerMode 3 $slice3_enable $data $mixerType $slice0_enable $mixerMode0 $slice2_enable $mixerMode2 $band 4]
    set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mADC_Mixer_Mode03}
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mADC_Mixer_Mode03}
  }
}

proc update_PARAM_VALUE.mADC_Data_Width03 {PARAM_VALUE.mADC_Data_Width03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_Data_Type03 PARAM_VALUE.mADC_Decimation_Mode03 PARAM_VALUE.mADC_Data_Width02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Data_Width00 PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.mADC_Data_Width03}]
  set samp_rate     [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set data          [get_property value ${PARAM_VALUE.mADC_Data_Type03}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode03}]
  set sample_width0 [get_property value ${PARAM_VALUE.mADC_Data_Width00}]
  set sample_width2 [get_property value ${PARAM_VALUE.mADC_Data_Width02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ip_type       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed == 1} {
    set_property range $sample_width2 ${PARAM_VALUE.mADC_Data_Width03}
    set_property enabled false ${PARAM_VALUE.mADC_Data_Width03}
  } else {
    set myData [set_adcDataWidths 3 $slice3_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed $slice0_enable $sample_width0 $slice2_enable $sample_width2 $band $ip_type $rf_analyzer]
    set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.mADC_Data_Width03}
    set_property enabled [lindex $myData 2] ${PARAM_VALUE.mADC_Data_Width03}
  }
}

proc update_PARAM_VALUE.mADC_NCO_Freq03 {PARAM_VALUE.mADC_NCO_Freq03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_NCO_Freq02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set ncoFreq       [get_property value ${PARAM_VALUE.mADC_NCO_Freq03}]
  set ncoFreq2      [get_property value ${PARAM_VALUE.mADC_NCO_Freq02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set_property range "-10.0,10.0" ${PARAM_VALUE.mADC_NCO_Freq03}
  if {$highSpeed} {
    set_property enabled false ${PARAM_VALUE.mADC_NCO_Freq03}
    set_property value $ncoFreq2 ${PARAM_VALUE.mADC_NCO_Freq03}
  } else {
    set nco_frq_values [get_nco_settings 3 $slice3_enable $mixerMode $ncoFreq $slice0_enable $slice2_enable $band]
    set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.mADC_NCO_Freq03}
    set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.mADC_NCO_Freq03}
  }
}

proc update_PARAM_VALUE.mADC_NCO_Phase03 {PARAM_VALUE.mADC_NCO_Phase03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_NCO_Phase02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set ncoPhase      [get_property value ${PARAM_VALUE.mADC_NCO_Phase03}]
  set ncoPhase2     [get_property value ${PARAM_VALUE.mADC_NCO_Phase02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set_property enabled false ${PARAM_VALUE.mADC_NCO_Phase03}
    set_property value $ncoPhase2 ${PARAM_VALUE.mADC_NCO_Phase03}
  } else {
    set nco_phase_values [get_nco_settings 3 $slice3_enable $mixerMode $ncoPhase $slice0_enable $slice2_enable $band]
    set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.mADC_NCO_Phase03}
    set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.mADC_NCO_Phase03}
  }
}

proc update_PARAM_VALUE.mADC_Neg_Quadrature03 {PARAM_VALUE.mADC_Neg_Quadrature03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Mixer_Type03 PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_Neg_Quadrature02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type03}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set negQuad       [get_property value ${PARAM_VALUE.mADC_Neg_Quadrature03}]
  set negQuad2      [get_property value ${PARAM_VALUE.mADC_Neg_Quadrature02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set_property value $negQuad2 ${PARAM_VALUE.mADC_Neg_Quadrature03}
    set_property enabled false ${PARAM_VALUE.mADC_Neg_Quadrature03}
  } else {
    set neg_quad_values [get_neg_quad 3 $slice3_enable $mixerType $mixerMode $negQuad $slice0_enable $slice2_enable $band]
    set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.mADC_Neg_Quadrature03}
    set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.mADC_Neg_Quadrature03}
  }
}

proc update_PARAM_VALUE.mADC_Coarse_Mixer_Freq03 {PARAM_VALUE.mADC_Coarse_Mixer_Freq03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Mixer_Type03 PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_Coarse_Mixer_Freq02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type03}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set freq2         [get_property value ${PARAM_VALUE.mADC_Coarse_Mixer_Freq02}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    set_property value $freq2 ${PARAM_VALUE.mADC_Coarse_Mixer_Freq03}
    set_property enabled false ${PARAM_VALUE.mADC_Coarse_Mixer_Freq03}
  } else {
    set frq_values [get_coarse_settings 3 $slice3_enable $mixerType $mixerMode $slice0_enable $slice2_enable $band $ipType]
    set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.mADC_Coarse_Mixer_Freq03}
    set_property range [lindex $frq_values 0] ${PARAM_VALUE.mADC_Coarse_Mixer_Freq03}
  }
}

proc update_PARAM_VALUE.mADC_Nyquist03 {PARAM_VALUE.mADC_Nyquist03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_Mixer_Type03 PARAM_VALUE.mADC_Nyquist02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Nyquist00 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup} {
  set slice3_enable [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set nyquist       [get_property value ${PARAM_VALUE.mADC_Nyquist03}]
  set nyquist0      [get_property value ${PARAM_VALUE.mADC_Nyquist00}]
  set nyquist2      [get_property value ${PARAM_VALUE.mADC_Nyquist02}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set mixerType     [get_property value ${PARAM_VALUE.mADC_Mixer_Type03}]
  set band          [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set dataIn $mixerMode
  if {$highSpeed} {
    set_property range $nyquist2 ${PARAM_VALUE.mADC_Nyquist03}
    set_property enabled false ${PARAM_VALUE.mADC_Nyquist03}
  } else {
    set nyquist_values [get_nyquist 3 $slice3_enable $mixerMode $mixerType $dataIn $slice0_enable $nyquist0 $slice2_enable $nyquist2 $band 4]
    set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.mADC_Nyquist03}
    set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.mADC_Nyquist03}
  }
}

proc update_PARAM_VALUE.mADC_Bypass_BG_Cal03 {PARAM_VALUE.mADC_Bypass_BG_Cal03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_Data_Width03 PARAM_VALUE.mADC_Decimation_Mode03 PARAM_VALUE.mADC_Bypass_BG_Cal02 MODELPARAM_VALUE.C_ADC0_Slices} {
  set enable        [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set dataWidth     [get_property value ${PARAM_VALUE.mADC_Data_Width03}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode03}]
  set BgCal2        [get_property value ${PARAM_VALUE.mADC_Bypass_BG_Cal02}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set enableVal [get_bgCal $enable $mixerMode $dataWidth $decimation $sliceSum]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set_property value $BgCal2 ${PARAM_VALUE.mADC_Bypass_BG_Cal03}
  } else {
    set_property enabled $enableVal ${PARAM_VALUE.mADC_Bypass_BG_Cal03}
    if {!$enableVal} {
      # If property not enabled set back to false
      set_property value false ${PARAM_VALUE.mADC_Bypass_BG_Cal03}
    }
  }
}

proc update_PARAM_VALUE.mADC_RESERVED_1_03 {PARAM_VALUE.mADC_RESERVED_1_03 PARAM_VALUE.mADC_RESERVED_1_02 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_Data_Width03 PARAM_VALUE.mADC_Decimation_Mode03 MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_ADC0_Slices} {
  set enable        [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set dataWidth     [get_property value ${PARAM_VALUE.mADC_Data_Width03}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode03}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  set adc_ll_enable [get_vnc_en_adc_ll $ipType $vnc_enables]
  set lm2           [get_property value ${PARAM_VALUE.mADC_RESERVED_1_02}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  set enableVal [get_ll $enable $mixerMode $decimation $ipType 0 $adc_ll_enable]
  if {$highSpeed} {
    set_property value $lm2 ${PARAM_VALUE.mADC_RESERVED_1_03}
    set_property enabled false ${PARAM_VALUE.mADC_RESERVED_1_03}
  } else {
    set_property enabled $enableVal ${PARAM_VALUE.mADC_RESERVED_1_03}
    if {!$enableVal} {
      # If property not enabled set back to 0
      set_property value 0 ${PARAM_VALUE.mADC_RESERVED_1_03}
    }
  }
}

proc update_PARAM_VALUE.mADC_TDD_RTS03 {PARAM_VALUE.mADC_TDD_RTS03 PARAM_VALUE.mADC_Mixer_Type03 PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_TDD_RTS00 PARAM_VALUE.mADC_TDD_RTS02 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.mADC_Mixer_Type03}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set tdd0          [get_property value ${PARAM_VALUE.mADC_TDD_RTS00}]
  set tdd2          [get_property value ${PARAM_VALUE.mADC_TDD_RTS02}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1} {
    set_property range "0,1" ${PARAM_VALUE.mADC_TDD_RTS03}
  } else {
    set_property range "0" ${PARAM_VALUE.mADC_TDD_RTS03}
  }
  
  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }
  
  if {$highSpeed} {
    if {$mixerMode == 1} {
      set_property value $tdd0 ${PARAM_VALUE.mADC_TDD_RTS03}
    } else {
      set_property value $tdd2 ${PARAM_VALUE.mADC_TDD_RTS03}
    }
    set_property enabled false ${PARAM_VALUE.mADC_TDD_RTS03}
  } else {
    if {$mixerMode == 1} {
      set_property value $tdd2 ${PARAM_VALUE.mADC_TDD_RTS03}
      set_property enabled false ${PARAM_VALUE.mADC_TDD_RTS03}
    } else {
      set_property enabled $enableVal ${PARAM_VALUE.mADC_TDD_RTS03}
      if {!$enableVal} {
        set_property value 0 ${PARAM_VALUE.mADC_TDD_RTS03}
      }
    }
  }
}

proc update_PARAM_VALUE.mADC_OBS03 {PARAM_VALUE.mADC_OBS03 PARAM_VALUE.mADC_Mixer_Type03 PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_OBS00 PARAM_VALUE.mADC_OBS02 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.mADC_Mixer_Type03}]
  set mixerMode     [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set obs0          [get_property value ${PARAM_VALUE.mADC_OBS00}]
  set obs2          [get_property value ${PARAM_VALUE.mADC_OBS02}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }
  
  if {$highSpeed} {
    if {$mixerMode == 1} {
      set_property value $obs0 ${PARAM_VALUE.mADC_OBS03}
    } else {
      set_property value $obs2 ${PARAM_VALUE.mADC_OBS03}
    }
    set_property enabled false ${PARAM_VALUE.mADC_OBS03}
  } else {
    if {$mixerMode == 1} {
      set_property value $obs2 ${PARAM_VALUE.mADC_OBS03}
      set_property enabled false ${PARAM_VALUE.mADC_OBS03}
    } else {
      set_property enabled $enableVal ${PARAM_VALUE.mADC_OBS03}
      if {!$enableVal} {
        set_property value 0 ${PARAM_VALUE.mADC_OBS03}
      }
    }
  }
}

# ****************************************************


# --------------------------------------------------------------------------------
# ---------------------- Validate procs for Tile 0 -------------------------------
# --------------------------------------------------------------------------------
proc validate_PARAM_VALUE.mADC_Fabric_Freq {PARAM_VALUE.mADC_Fabric_Freq PARAM_VALUE.mADC_Enable} {
  set tile_enabled [get_property value ${PARAM_VALUE.mADC_Enable}]
  set freq [get_property value ${PARAM_VALUE.mADC_Fabric_Freq}]

  if {$tile_enabled == 1 && $freq == 0.0} {
    set_property errmsg "Invalid configuration. Current settings do not generate the same AXI4-Stream clock frequency for all converters in tile" ${PARAM_VALUE.mADC_Fabric_Freq}
  }
  return true
}

proc validate_PARAM_VALUE.mADC_Band {PARAM_VALUE.mADC_Band PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Slice02_Enable} {
  set band           [get_property value ${PARAM_VALUE.mADC_Band}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]

  if {$band != 0 } {
    set result [validate_band $band $slice0_enabled $slice2_enabled]
    if {$result == 1} {
      set_property errmsg "Selected Multiband Mode requires slice 0 to be enabled" ${PARAM_VALUE.mADC_Band}
    } elseif {$result == 2} {
      set_property errmsg "Selected Multiband Mode requires slice 2 to be enabled" ${PARAM_VALUE.mADC_Band}
    } elseif {$result == 3} {
      set_property errmsg "Selected Multiband Mode requires slice 0 and 2 to be enabled" ${PARAM_VALUE.mADC_Band}
    }
  }
  return true
}

proc validate_PARAM_VALUE.mADC_Mixer_Mode00 {PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Data_Type00 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set mixer1         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set mixer2         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set data0          [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$slice0_enabled} {
    if {$highSpeed == 1} {
      # Remeber this is a 4G part so we are using slices 0 and 2 as the ADC pair.
      set result [validate_adc_mixer_modes $mixer0 $data0 $slice2_enabled $mixer2]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mADC_Mixer_Mode00}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mADC_Mixer_Mode00}
      }
    } else {
      set result [validate_adc_mixer_modes $mixer0 $data0 $slice1_enabled $mixer1]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mADC_Mixer_Mode00}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mADC_Mixer_Mode00}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.mADC_Mixer_Type00 {PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Mixer_Type01 PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_Data_Type00 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]
  set mixer1         [get_property value ${PARAM_VALUE.mADC_Mixer_Type01}]
  set mixer2         [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set data0          [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$slice0_enabled} {
    if {$highSpeed == 1} {
      # Remember this is a 4G part so we are using slices 0 and 2 as the ADC pair.
      set result [validate_adc_mixer_types $mixer0 $data0 $slice2_enabled $mixer2]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Type." ${PARAM_VALUE.mADC_Mixer_Type00}
      }
    } else {
      set result [validate_adc_mixer_types $mixer0 $data0 $slice1_enabled $mixer1]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Type." ${PARAM_VALUE.mADC_Mixer_Type00}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.mADC_Mixer_Mode01 {PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_Mixer_Type01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Data_Type01 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set mixer1         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set data1          [get_property value ${PARAM_VALUE.mADC_Data_Type01}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed == 0} {
    if {$slice1_enabled} {
      set result [validate_adc_mixer_modes $mixer1 $data1 $slice0_enabled $mixer0]

      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 0 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mADC_Mixer_Mode01}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 0 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mADC_Mixer_Mode01}
      } elseif {$result == 2} {
        set_property errmsg "Invalid configuration. Mixer Modes do not match." ${PARAM_VALUE.mADC_Mixer_Mode01}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.mADC_Mixer_Type01 {PARAM_VALUE.mADC_Mixer_Type01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Data_Type01 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]
  set mixer1         [get_property value ${PARAM_VALUE.mADC_Mixer_Type01}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set data1          [get_property value ${PARAM_VALUE.mADC_Data_Type01}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed == 0} {
    if {$slice1_enabled} {
      set result [validate_adc_mixer_types $mixer1 $data1 $slice0_enabled $mixer0]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 0 must be enabled to use selected Mixer Type." ${PARAM_VALUE.mADC_Mixer_Type01}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.mADC_Data_Type01 {PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Data_Type01 PARAM_VALUE.mADC_Data_Type00 PARAM_VALUE.mADC_Mixer_Mode00 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer1         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set mixer0         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set slice1_enabled [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set data0          [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set data1          [get_property value ${PARAM_VALUE.mADC_Data_Type01}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed == 0 && $slice1_enabled} {
    if {$mixer1 == 2 && $data1 == 1 && ($data0 != 1 || $mixer0 != 2)} {
      set_property errmsg "Invalid configuration. Converter 0 must have digital output data set to I/Q." ${PARAM_VALUE.mADC_Data_Type01}
    }
  }
  return true
}

proc validate_PARAM_VALUE.mADC_Mixer_Mode02 {PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_Data_Type02 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set mixer2         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set mixer3         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set data2          [get_property value ${PARAM_VALUE.mADC_Data_Type02}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$slice2_enabled} {
    if {$highSpeed == 1} {
      set result [validate_adc_mixer_modes $mixer2 $data2 $slice0_enabled $mixer0]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 01 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mADC_Mixer_Mode02}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 01 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mADC_Mixer_Mode02}
      } elseif {$result == 2} {
        set_property errmsg "Invalid configuration. Mixer Modes do not match." ${PARAM_VALUE.mADC_Mixer_Mode02}
      }
    } else {
      set result [validate_adc_mixer_modes $mixer2 $data2 $slice3_enabled $mixer3]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 3 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mADC_Mixer_Mode02}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 3 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mADC_Mixer_Mode02}
      } elseif {$result == 2} {
        set_property errmsg "Invalid configuration. Mixer Modes do not match." ${PARAM_VALUE.mADC_Mixer_Mode02}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.mADC_Mixer_Type02 {PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.mADC_Mixer_Type03 PARAM_VALUE.mADC_Data_Type02 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]
  set mixer2         [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]
  set mixer3         [get_property value ${PARAM_VALUE.mADC_Mixer_Type03}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set data2          [get_property value ${PARAM_VALUE.mADC_Data_Type02}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$slice2_enabled} {
    if {$highSpeed == 1} {
      set result [validate_adc_mixer_types $mixer2 $data2 $slice0_enabled $mixer0]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 00 must be enabled to use selected Mixer Type." ${PARAM_VALUE.mADC_Mixer_Type02}
      }
    } else {
      set result [validate_adc_mixer_types $mixer2 $data2 $slice3_enabled $mixer3]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 3 must be enabled to use selected Mixer Type." ${PARAM_VALUE.mADC_Mixer_Type02}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.mADC_Data_Type02 {PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Data_Type02 PARAM_VALUE.mADC_Data_Type00 PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Mode00 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice2_enabled [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set mixer2         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set mixer0         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set data2          [get_property value ${PARAM_VALUE.mADC_Data_Type02}]
  set data0          [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$slice2_enabled && $highSpeed == 1} {
    if {$mixer2 == 2 && $data2 == 1 && ($data0 != 1 || $mixer0 != 2)} {
      set_property errmsg "Invalid configuration. Converter 01 must set digital output data to I/Q." ${PARAM_VALUE.mADC_Data_Type02}
    }
  }
  return true
}

proc validate_PARAM_VALUE.mADC_Mixer_Mode03 {PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_Mixer_Type03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Data_Type03 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer2         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set mixer3         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set data3          [get_property value ${PARAM_VALUE.mADC_Data_Type03}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed == 0} {
    if {$slice3_enabled} {
      set result [validate_adc_mixer_modes $mixer3 $data3 $slice2_enabled $mixer2]

      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 2 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mADC_Mixer_Mode03}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 2 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mADC_Mixer_Mode03}
      } elseif {$result == 2} {
        set_property errmsg "Invalid configuration. Mixer Modes do not match." ${PARAM_VALUE.mADC_Mixer_Mode03}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.mADC_Mixer_Type03 {PARAM_VALUE.mADC_Mixer_Type03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Data_Type03 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer2         [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]
  set mixer3         [get_property value ${PARAM_VALUE.mADC_Mixer_Type03}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set data3          [get_property value ${PARAM_VALUE.mADC_Data_Type03}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed == 0} {
    if {$slice3_enabled} {
      set result [validate_adc_mixer_types $mixer3 $data3 $slice2_enabled $mixer2]

      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 2 must be enabled to use selected Mixer Type." ${PARAM_VALUE.mADC_Mixer_Type03}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.mADC_Data_Type03 {PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.mADC_Data_Type03 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Data_Type02 PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.mADC_Mixer_Mode02 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice3_enabled [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set mixer3         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set mixer2         [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set data3          [get_property value ${PARAM_VALUE.mADC_Data_Type03}]
  set data2          [get_property value ${PARAM_VALUE.mADC_Data_Type02}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$slice3_enabled && $highSpeed == 0} {
    if {$mixer3 == 2 && $data3 == 1 && ($data2 != 1 || $mixer2 != 2)} {
      set_property errmsg "Invalid configuration. Converter 2 must set digital output data to I/Q." ${PARAM_VALUE.mADC_Data_Type03}
    }
  }
  return true
}

proc update_madc00_aclk {PARAM_VALUE.mADC_Data_Width00 PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_Data_Type00 PARAM_VALUE.mADC_Decimation_Mode00 PARAM_VALUE.mADC_Slice00_Enable PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice_enabled [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.mADC_Data_Width00}]
  set samp_rate     [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set data_type     [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set decimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$slice_enabled} {
    set freq [get_fabric_clk_freq 0 $samp_rate $data_type $sample_width $decimation $highSpeed 0]
    return "Required AXI4-Stream clock: $freq MHz"
  } else {
    return ""
  }
}

proc update_madc01_aclk {PARAM_VALUE.mADC_Data_Width01 PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_Data_Type01 PARAM_VALUE.mADC_Decimation_Mode01 PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice_enabled  [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.mADC_Data_Width01}]
  set samp_rate      [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.mADC_Data_Type01}]
  set decimation     [get_property value ${PARAM_VALUE.mADC_Decimation_Mode01}]
  set band           [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$slice_enabled || (($band == 1 || $band == 3 || $band == 4) && $slice0_enabled)} {
    set freq [get_fabric_clk_freq 0 $samp_rate $data_type $sample_width $decimation $highSpeed 0]
    return "Required AXI4-Stream clock: $freq MHz"
  } else {
    return ""
  }
}

proc update_madc02_aclk {PARAM_VALUE.mADC_Data_Width02 PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_Data_Type02 PARAM_VALUE.mADC_Decimation_Mode02 PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice_enabled  [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.mADC_Data_Width02}]
  set samp_rate      [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.mADC_Data_Type02}]
  set decimation     [get_property value ${PARAM_VALUE.mADC_Decimation_Mode02}]
  set band           [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed} {
    # Slice 2 is actually slice 1 in this configuration
    if {$slice_enabled || ($band == 1 && $slice0_enabled)} {
      set freq [get_fabric_clk_freq 0 $samp_rate $data_type $sample_width $decimation $highSpeed 0]
      return "Required AXI4-Stream clock: $freq MHz"
    } else {
      return ""
    }
  } else {
    if { $slice_enabled || (($band == 1 && $slice0_enabled && $highSpeed) || ($band == 4 && $slice0_enabled)) } {
      set freq [get_fabric_clk_freq 0 $samp_rate $data_type $sample_width $decimation $highSpeed 0]
      return "Required AXI4-Stream clock: $freq MHz"
    } else {
      return ""
    }
  }
}

proc update_madc03_aclk {PARAM_VALUE.mADC_Data_Width03 PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_Data_Type03 PARAM_VALUE.mADC_Decimation_Mode03 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice_enabled  [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.mADC_Data_Width03}]
  set samp_rate      [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.mADC_Data_Type03}]
  set decimation     [get_property value ${PARAM_VALUE.mADC_Decimation_Mode03}]
  set band           [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$slice_enabled || ($band == 4 && $slice0_enabled) || (($band == 2 || $band == 3) && $slice2_enabled)} {
    set freq [get_fabric_clk_freq 0 $samp_rate $data_type $sample_width $decimation $highSpeed 0]
    return "Required AXI4-Stream clock: $freq MHz"
  } else {
    return ""
  }
}

proc mrefclk_warning {PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.mADC_Refclk_Freq PARAM_VALUE.mADC_Enable PARAM_VALUE.mADC_PLL_Enable PARAM_VALUE.mADC_Refclk_Div PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type} {
  set tile_enabled [get_property value ${PARAM_VALUE.mADC_Enable}]
  set pll_enable   [get_property value ${PARAM_VALUE.mADC_PLL_Enable}]
  set samp_rate    [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set refclk       [get_property value ${PARAM_VALUE.mADC_Refclk_Freq}]
  set refclkDiv    [get_property value ${PARAM_VALUE.mADC_Refclk_Div}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]


  if {$tile_enabled && $pll_enable} {
    set pllratelist_info [calc_pll_rate_list $samp_rate $ipType 0]
    set outdiv           [lindex $pllratelist_info 1]
    set outdivVal        [lindex $outdiv 0]
    set fbdiv [expr {round(($refclkDiv*$samp_rate*$outdivVal*1000)/$refclk)}]
    set pllIn [expr {($refclk*1.0)/$refclkDiv}]

    if {$tile_enabled && $pll_enable && ($pllIn < 102.40625 || $pllIn > 615.0)} {
      return "Warning: Current PLL reference clock may have negative\nimpact on phase noise performance"
    } elseif {$tile_enabled && $pll_enable && ($fbdiv < 13 || $fbdiv > 128)} {
      return "Warning: Current Feedback Divider (M) is outside\nrecommended range of 13-128"
    } else {
      return ""
    }
  } else {
    return ""
  }
}

proc mpllRefClk {PARAM_VALUE.mADC_Refclk_Freq PARAM_VALUE.mADC_Enable PARAM_VALUE.mADC_PLL_Enable PARAM_VALUE.mADC_Refclk_Div PROJECT_PARAM.DEVICE} {
  set tile_enabled [get_property value ${PARAM_VALUE.mADC_Enable}]
  set pll_enable   [get_property value ${PARAM_VALUE.mADC_PLL_Enable}]
  set refclk       [get_property value ${PARAM_VALUE.mADC_Refclk_Freq}]
  set refclkDiv    [get_property value ${PARAM_VALUE.mADC_Refclk_Div}]

  set pllIn [expr {($refclk*1.0)/$refclkDiv}]

  if {$tile_enabled && $pll_enable} {
    return "PLL Reference Frequency: $pllIn MHz"
  } else {
    return ""
  }
}

proc mpllRefClkDiv {PARAM_VALUE.mADC_Refclk_Div} {
  set refclkDiv    [get_property value ${PARAM_VALUE.mADC_Refclk_Div}]

  return "Reference Clock Divider: $refclkDiv"
}
