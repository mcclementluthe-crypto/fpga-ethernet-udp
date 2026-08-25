source_ipfile "xgui/helper_procs.tcl"
source_ipfile "xgui/updateProcsADCMaster.tcl"
# --------------------------------------------------------------------------------
# ----------------------- Update procs for Tile 0 --------------------------------
# --------------------------------------------------------------------------------

proc update_PARAM_VALUE.ADC0_Enable {PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.mADC_Enable PARAM_VALUE.ADC224_En} {
  set slice0  [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice1  [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice2  [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice3  [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set setup   [get_property value ${PARAM_VALUE.Converter_Setup}]
  set mEnable [get_property value ${PARAM_VALUE.mADC_Enable}]
  set TileOn [get_property value ${PARAM_VALUE.ADC224_En}]

  set tile_active [set_active_ADC_slice $slice0 $slice1 $slice2 $slice3]

  if {$tile_active == 0} {
    set_property value 0 ${PARAM_VALUE.ADC0_Enable}
  } else {
    set_property value 1 ${PARAM_VALUE.ADC0_Enable}
  }
}

proc update_MODELPARAM_VALUE.C_ADC0_Enable {PARAM_VALUE.ADC0_Enable MODELPARAM_VALUE.C_ADC0_Enable} {
  set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set_property value $adc0_Enable ${MODELPARAM_VALUE.C_ADC0_Enable}
}

proc update_PARAM_VALUE.ADC0_PLL_Enable {PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC0_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.mADC_PLL_Enable PARAM_VALUE.ADC224_En MODELPARAM_VALUE.C_IP_Type} {
  set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set setup       [get_property value ${PARAM_VALUE.Converter_Setup}]
  set mPLL        [get_property value ${PARAM_VALUE.mADC_PLL_Enable}]
  set TileOn      [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$setup == 1} {
    if {$adc0_Enable == 0} {
      set_property enabled false ${PARAM_VALUE.ADC0_PLL_Enable}
      set_property value   false ${PARAM_VALUE.ADC0_PLL_Enable}
    } else {
      set_property enabled true ${PARAM_VALUE.ADC0_PLL_Enable}
    }
  } else {
    if {$TileOn} {
      set_property value $mPLL ${PARAM_VALUE.ADC0_PLL_Enable}
    } else {
      set_property enabled false ${PARAM_VALUE.ADC0_PLL_Enable}
      set_property value   false ${PARAM_VALUE.ADC0_PLL_Enable}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC0_PLL_Enable {PARAM_VALUE.ADC0_PLL_Enable MODELPARAM_VALUE.C_ADC0_PLL_Enable} {
  set val [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_PLL_Enable}
}

proc update_PARAM_VALUE.ADC0_Sampling_Rate {PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC0_Enable PROJECT_PARAM.DEVICE PROJECT_PARAM.SPEEDGRADE PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup PARAM_VALUE.mADC_Sampling_Rate PARAM_VALUE.ADC224_En MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RESERVED_3 MODELPARAM_VALUE.C_ADC3_Slices} {
  set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set setup       [get_property value ${PARAM_VALUE.Converter_Setup}]
  set mRate       [get_property value ${PARAM_VALUE.mADC_Sampling_Rate}]
  set TileOn      [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum    [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables [get_property value ${MODELPARAM_VALUE.C_RESERVED_3}]
  set adc3_slices  [get_property value ${MODELPARAM_VALUE.C_ADC3_Slices}]
  set speedgrade  ${PROJECT_PARAM.SPEEDGRADE}
  set device  ${PROJECT_PARAM.DEVICE}
  set rate_limit_off [get_vnc_disable_max_checks $ipType $vnc_enables]

  if {$adc0_Enable == 0} {
    set_property enabled false ${PARAM_VALUE.ADC0_Sampling_Rate}
  } else {
    set_property enabled true ${PARAM_VALUE.ADC0_Sampling_Rate}
  }
  
  if {[regexp -nocase -- {z.+42.+} $device] == 1} {
    set is_42dr 1
  } else {
  	set is_42dr 0
  }

  if {$setup == 1} {
    set sampleRange [get_adcSamplingRate $ipType $speedgrade $sliceSum $rate_limit_off $adc3_slices $is_42dr]
    set_property range $sampleRange ${PARAM_VALUE.ADC0_Sampling_Rate}
  } else {
    if {$TileOn} {
      set_property value $mRate ${PARAM_VALUE.ADC0_Sampling_Rate}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC0_Sampling_Rate {PARAM_VALUE.ADC0_Sampling_Rate MODELPARAM_VALUE.C_ADC0_Sampling_Rate} {
  set val [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_Sampling_Rate}
}

proc update_MODELPARAM_VALUE.C_ADC0_Fs_Max {MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_ADC0_Fs_Max MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.SPEEDGRADE PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_RESERVED_3 MODELPARAM_VALUE.C_ADC3_Slices} {
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum    [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set vnc_enables [get_property value ${MODELPARAM_VALUE.C_RESERVED_3}]
  set adc3_slices  [get_property value ${MODELPARAM_VALUE.C_ADC3_Slices}]
  set speedgrade  ${PROJECT_PARAM.SPEEDGRADE}
  set device  ${PROJECT_PARAM.DEVICE}
  set rate_limit_off [get_vnc_disable_max_checks $ipType $vnc_enables]
  
  if {[regexp -nocase -- {z.+42.+} $device] == 1} {
    set is_42dr 1
  } else {
  	set is_42dr 0
  }

  set maxFs [get_adcMaxFs $ipType $speedgrade $sliceSum $rate_limit_off $adc3_slices $is_42dr]
  set_property value $maxFs ${MODELPARAM_VALUE.C_ADC0_Fs_Max}
}


proc update_PARAM_VALUE.ADC0_Refclk_Freq {PARAM_VALUE.ADC0_Refclk_Freq PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC0_Refclk_Div PARAM_VALUE.mADC_PLL_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.mADC_Refclk_Freq PROJECT_PARAM.ARCHITECTURE PARAM_VALUE.ADC224_En PARAM_VALUE.mADC_Sampling_Rate MODELPARAM_VALUE.C_IP_Type} {
  set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set refclk      [get_property value ${PARAM_VALUE.ADC0_Refclk_Freq}]
  set samp_rate   [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set pll_en      [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]
  set setup       [get_property value ${PARAM_VALUE.Converter_Setup}]
  set mrefclk     [get_property value ${PARAM_VALUE.mADC_Refclk_Freq}]
  set TileOn      [get_property value ${PARAM_VALUE.ADC224_En}]
  set refclkDiv   [get_property value ${PARAM_VALUE.ADC0_Refclk_Div}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$adc0_Enable == 0} {
    set_property enabled false ${PARAM_VALUE.ADC0_Refclk_Freq}
  } else {
    set_property enabled true ${PARAM_VALUE.ADC0_Refclk_Freq}
  }

  if {$setup == 1} {
    set refclk_values [calculate_refclk_freq2 $samp_rate $pll_en $refclkDiv $ipType 0]
    #send_dbg_msg 1 "The returned list is: $refclk_values"
    # I need to remove the ',' to allow the use of lindex later in the code
    set myList [regsub -all "," $refclk_values " "]
    #send_dbg_msg 1 "Removed commas: $myList"

    # This will cause the refclk freq to default to div 8 when available
    set default_val [expr {(double($samp_rate)*1000)/8}]
    set rounded_val [getRoundedValue 3 $default_val]
    set freq_pos [find_refclk_pos $myList $rounded_val]
    set freq_pos_old [find_refclk_pos $myList $refclk]

    if {$freq_pos == -1 && $freq_pos_old == -1} {
      set position 0
    } elseif {$freq_pos_old != -1} {
      set position $freq_pos_old
    } elseif {$freq_pos != -1} {
      set position $freq_pos
    }

    set_property range_value "[lindex $myList $position], $refclk_values" ${PARAM_VALUE.ADC0_Refclk_Freq}
  } else {
    if {$TileOn} {
      set_property range $mrefclk ${PARAM_VALUE.ADC0_Refclk_Freq}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC0_Refclk_Freq {PARAM_VALUE.ADC0_Refclk_Freq MODELPARAM_VALUE.C_ADC0_Refclk_Freq} {
  set val [get_property value ${PARAM_VALUE.ADC0_Refclk_Freq}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_Refclk_Freq}
}

proc update_PARAM_VALUE.ADC0_Outclk_Freq {PARAM_VALUE.ADC0_Outclk_Freq PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC0_Fabric_Freq PARAM_VALUE.VNC_Testing PARAM_VALUE.Converter_Setup PARAM_VALUE.mADC_Outclk_Freq PARAM_VALUE.ADC224_En PARAM_VALUE.mADC_Sampling_Rate PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.SPEEDGRADE} {
  set adc0_enable    [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set outclk_freq    [get_property value ${PARAM_VALUE.ADC0_Outclk_Freq}]
  set samp_rate      [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set fabricClk_freq [get_property value ${PARAM_VALUE.ADC0_Fabric_Freq}]
  set isVnC          [get_property value ${PARAM_VALUE.VNC_Testing}]
  set moutclk_freq   [get_property value ${PARAM_VALUE.mADC_Outclk_Freq}]
  set TileOn         [get_property value ${PARAM_VALUE.ADC224_En}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set speedgrade     ${PROJECT_PARAM.SPEEDGRADE}

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$adc0_enable == 0} {
    set_property enabled false ${PARAM_VALUE.ADC0_Outclk_Freq}
  } else {
    set_property enabled true ${PARAM_VALUE.ADC0_Outclk_Freq}
  }

  if {$setup == 1} {
    set freq_values [get_valid_fabricclk_freq $samp_rate 0 $highSpeed $ipType $speedgrade $isVnC 0]
    # I need to remove the ',' to allow the use of lindex later in the code
    set myList [regsub -all "," $freq_values " "]
    #send_dbg_msg 1 "Removed commas: $myList"

    set data_pos_old [find_refclk_pos $myList $outclk_freq]
    set data_pos [find_refclk_pos $myList $fabricClk_freq]

    if {($data_pos_old == -1) && ($data_pos == -1)} {
      set position 0
    } elseif {$data_pos_old != -1}  {
      set position $data_pos_old
    } elseif {$data_pos != -1} {
      set position $data_pos
    }
    set_property range_value "[lindex $myList $position], $freq_values" ${PARAM_VALUE.ADC0_Outclk_Freq}
  } else {
    if {$TileOn} {
      set_property range $moutclk_freq ${PARAM_VALUE.ADC0_Outclk_Freq}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC0_Outclk_Freq {PARAM_VALUE.ADC0_Outclk_Freq MODELPARAM_VALUE.C_ADC0_Outclk_Freq} {
  set val [get_property value ${PARAM_VALUE.ADC0_Outclk_Freq}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_Outclk_Freq}
}

update_group {PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC0_Clock_Source PARAM_VALUE.ADC0_Refclk_Freq MODELPARAM_VALUE.C_IP_Type} {MODELPARAM_VALUE.C_ADC0_Outdiv MODELPARAM_VALUE.C_ADC0_Vco} {
  set samp_rate [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set pll_en    [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]
  set clkSrc    [get_property value ${PARAM_VALUE.ADC0_Clock_Source}]
  set refclk    [get_property value ${PARAM_VALUE.ADC0_Refclk_Freq}]
  set clkDist   [get_metaparam_value "clkDist"]
  set ipType    [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$pll_en} {
    set pllratelist_info [calc_pll_rate_list $samp_rate $ipType 0]
    set outdiv [lindex $pllratelist_info 1]
    set vco    [lindex $pllratelist_info 0]
    
    set_property value [lindex $outdiv 0] ${MODELPARAM_VALUE.C_ADC0_Outdiv}
    set_property value [lindex $vco 0] ${MODELPARAM_VALUE.C_ADC0_Vco}
  } else {
    set div [get_adcPllDiv 0 $refclk $clkSrc $clkDist]
    set_property value $div ${MODELPARAM_VALUE.C_ADC0_Outdiv}
  }
}
# proc update_PARAM_VALUE.ADC0_Outdiv {PARAM_VALUE.ADC0_Outdiv PARAM_VALUE.ADC0_Sampling_Rate PROJECT_PARAM.ARCHITECTURE PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.ADC0_Clock_Source PARAM_VALUE.ADC0_Refclk_Freq MODELPARAM_VALUE.C_IP_Type} {
#   set samp_rate [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
#   set pll_en    [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]
#   set clkSrc    [get_property value ${PARAM_VALUE.ADC0_Clock_Source}]
#   set refclk    [get_property value ${PARAM_VALUE.ADC0_Refclk_Freq}]
#   set clkDist   [get_metaparam_value "clkDist"]
#   set ipType    [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

#   if {$pll_en} {
#     set pllratelist_info [calc_pll_rate_list $samp_rate $ipType 0]
#     set outdiv [lindex $pllratelist_info 1]
#     set vco [lindex $pllratelist_info 0]
#     set_property value [lindex $outdiv 0] ${PARAM_VALUE.ADC0_Outdiv}
#   } elseif {$clkSrc != 0} {
#     set div [get_adcPllDiv 0 $refclk $clkSrc $clkDist]
#     set_property value $div ${PARAM_VALUE.ADC0_Outdiv}
#   }
# }

#proc update_MODELPARAM_VALUE.C_ADC0_Outdiv {PARAM_VALUE.ADC0_Outdiv MODELPARAM_VALUE.C_ADC0_Outdiv} {
#  set val [get_property value ${PARAM_VALUE.ADC0_Outdiv}]
#  set_property value $val ${MODELPARAM_VALUE.C_ADC0_Outdiv}
#}

# proc update_MODELPARAM_VALUE.C_ADC0_Vco {MODELPARAM_VALUE.C_ADC0_Vco PARAM_VALUE.ADC0_Outdiv PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC0_Sampling_Rate PROJECT_PARAM.ARCHITECTURE PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En MODELPARAM_VALUE.C_IP_Type} {
#   set outdiv    [get_property value ${PARAM_VALUE.ADC0_Outdiv}]
#   set samp_rate [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
#   set pll_en    [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]
#   set ipType    [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

#   if {$pll_en} {
#     set pllratelist_info [calc_pll_rate_list $samp_rate $ipType 0]
#     set vco [lindex $pllratelist_info 0]
#     # send_dbg_msg 1 "Are these my Vco values: $vco"

#     set_property value [lindex $vco 0] ${MODELPARAM_VALUE.C_ADC0_Vco}
#   }
# }

proc update_MODELPARAM_VALUE.C_ADC0_FBDIV {MODELPARAM_VALUE.C_ADC0_FBDIV PARAM_VALUE.ADC0_Sampling_Rate MODELPARAM_VALUE.C_ADC0_Outdiv PARAM_VALUE.ADC0_Refclk_Freq PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC0_Refclk_Div PROJECT_PARAM.ARCHITECTURE PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En} {
  set samp_rate [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set outdiv    [get_property value ${MODELPARAM_VALUE.C_ADC0_Outdiv}]
  set refclk    [get_property value ${PARAM_VALUE.ADC0_Refclk_Freq}]
  set pll_en    [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]
  set refclkDiv [get_property value ${PARAM_VALUE.ADC0_Refclk_Div}]

  if {$pll_en} {
    set fbdiv [expr {round(($refclkDiv*$samp_rate*$outdiv*1000)/$refclk)}]
    # send_dbg_msg 1 "Is  this my FBDIV value: $fbdiv"
    set_property value $fbdiv ${MODELPARAM_VALUE.C_ADC0_FBDIV}
  }
}

proc update_PARAM_VALUE.ADC0_Fabric_Freq {PARAM_VALUE.ADC0_Fabric_Freq PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Data_Width00 PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC_Decimation_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Data_Width01 PARAM_VALUE.ADC_Data_Type01 PARAM_VALUE.ADC_Decimation_Mode01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Data_Width02 PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.ADC_Decimation_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Data_Width03 PARAM_VALUE.ADC_Data_Type03 PARAM_VALUE.ADC_Decimation_Mode03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.mADC_Fabric_Freq PARAM_VALUE.mADC_Enable PARAM_VALUE.mADC_Sampling_Rate PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set ADC0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set samp_rate   [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set band        [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum    [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  # ----------------- Slice 0 Settings -----------------------
  set sample_width0 [get_property value ${PARAM_VALUE.ADC_Data_Width00}]
  set data_type0    [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set decimation0   [get_property value ${PARAM_VALUE.ADC_Decimation_Mode00}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]

  if {$slice0_enable} {
    set freq0 [get_fabric_clk_freq 0 $samp_rate $data_type0 $sample_width0 $decimation0 $highSpeed 0]
  } else {
    set freq0 0
  }
  #-----------------------------------------------------------

  # ----------------- Slice 1 Settings -----------------------
  set sample_width1 [get_property value ${PARAM_VALUE.ADC_Data_Width01}]
  set data_type1    [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set decimation1   [get_property value ${PARAM_VALUE.ADC_Decimation_Mode01}]
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]

  if {$slice1_enable || (($band == 1 || $band == 3 || $band == 4) && $slice0_enable)} {
    set freq1 [get_fabric_clk_freq 0 $samp_rate $data_type1 $sample_width1 $decimation1 $highSpeed 0]
  } else {
    set freq1 0
  }
  #-----------------------------------------------------------

  # ----------------- Slice 2 Settings -----------------------
  set sample_width2 [get_property value ${PARAM_VALUE.ADC_Data_Width02}]
  set data_type2    [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set decimation2   [get_property value ${PARAM_VALUE.ADC_Decimation_Mode02}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]

  if {$slice2_enable || (($band == 1 && $slice0_enable && $highSpeed) || ($band == 4 && $slice0_enable))} {
    set freq2 [get_fabric_clk_freq 0 $samp_rate $data_type2 $sample_width2 $decimation2 $highSpeed 0]
  } else {
    set freq2 0
  }
  #-----------------------------------------------------------

  # ----------------- Slice 3 Settings -----------------------
  set sample_width3 [get_property value ${PARAM_VALUE.ADC_Data_Width03}]
  set data_type3    [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
  set decimation3   [get_property value ${PARAM_VALUE.ADC_Decimation_Mode03}]
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]

  if {$slice3_enable || ($band == 4 && $slice0_enable) || (($band == 2 || $band == 3) && $slice2_enable)} {
    set freq3 [get_fabric_clk_freq 0 $samp_rate $data_type3 $sample_width3 $decimation3 $highSpeed 0]
  } else {
    set freq3 0
  }
  #-----------------------------------------------------------

  if {$ADC0_Enable == 0} {
    set_property value 0.0 ${PARAM_VALUE.ADC0_Fabric_Freq}
  } else {
    set axis_freq [set_axis_freq $freq0 $freq1 $freq2 $freq3]
    set_property value $axis_freq ${PARAM_VALUE.ADC0_Fabric_Freq}
  }
}

proc update_MODELPARAM_VALUE.C_ADC0_Fabric_Freq {PARAM_VALUE.ADC0_Fabric_Freq MODELPARAM_VALUE.C_ADC0_Fabric_Freq} {
  set val [get_property value ${PARAM_VALUE.ADC0_Fabric_Freq}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_Fabric_Freq}
}

proc update_PARAM_VALUE.ADC0_OBS_Fabric_Freq {PARAM_VALUE.ADC0_OBS_Fabric_Freq PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_OBS_Data_Width00 PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC_OBS_Decimation_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_OBS_Data_Width01 PARAM_VALUE.ADC_Data_Type01 PARAM_VALUE.ADC_OBS_Decimation_Mode01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_OBS_Data_Width02 PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.ADC_OBS_Decimation_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_OBS_Data_Width03 PARAM_VALUE.ADC_Data_Type03 PARAM_VALUE.ADC_OBS_Decimation_Mode03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_OBS00 PARAM_VALUE.ADC_OBS01 PARAM_VALUE.ADC_OBS02 PARAM_VALUE.ADC_OBS03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.mADC_Fabric_Freq PARAM_VALUE.mADC_Enable PARAM_VALUE.mADC_Sampling_Rate PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set ADC0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set samp_rate   [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set band        [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum    [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  # ----------------- Slice 0 Settings -----------------------
  set sample_width0 [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width00}]
  set data_type0    [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set decimation0   [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice0_obs    [get_property value ${PARAM_VALUE.ADC_OBS00}]

  if {$slice0_enable && $slice0_obs} {
    set freq0 [get_fabric_clk_freq 0 $samp_rate $data_type0 $sample_width0 $decimation0 $highSpeed 0]
  } else {
    set freq0 0
  }
  #-----------------------------------------------------------

  # ----------------- Slice 1 Settings -----------------------
  set sample_width1 [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width01}]
  set data_type1    [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set decimation1   [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode01}]
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice1_obs    [get_property value ${PARAM_VALUE.ADC_OBS01}]

  if {$slice1_obs && ($slice1_enable || (($band == 1 || $band == 3 || $band == 4) && $slice0_enable))} {
    set freq1 [get_fabric_clk_freq 0 $samp_rate $data_type1 $sample_width1 $decimation1 $highSpeed 0]
  } else {
    set freq1 0
  }
  #-----------------------------------------------------------

  # ----------------- Slice 2 Settings -----------------------
  set sample_width2 [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width02}]
  set data_type2    [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set decimation2   [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode02}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice2_obs    [get_property value ${PARAM_VALUE.ADC_OBS02}]

  if {$slice2_obs && ($slice2_enable || (($band == 1 && $slice0_enable && $highSpeed) || ($band == 4 && $slice0_enable)))} {
    set freq2 [get_fabric_clk_freq 0 $samp_rate $data_type2 $sample_width2 $decimation2 $highSpeed 0]
  } else {
    set freq2 0
  }
  #-----------------------------------------------------------

  # ----------------- Slice 3 Settings -----------------------
  set sample_width3 [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width03}]
  set data_type3    [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
  set decimation3   [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode03}]
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice3_obs    [get_property value ${PARAM_VALUE.ADC_OBS03}]

  if {$slice3_obs && ($slice3_enable || ($band == 4 && $slice0_enable) || (($band == 2 || $band == 3) && $slice2_enable))} {
    set freq3 [get_fabric_clk_freq 0 $samp_rate $data_type3 $sample_width3 $decimation3 $highSpeed 0]
  } else {
    set freq3 0
  }
  #-----------------------------------------------------------

  if {$ADC0_Enable == 0 || !($slice0_obs || $slice1_obs || $slice2_obs || $slice3_obs)} {
    set_property value 0.0 ${PARAM_VALUE.ADC0_OBS_Fabric_Freq}
  } else {
    set axis_freq [set_axis_freq $freq0 $freq1 $freq2 $freq3]
    set_property value $axis_freq ${PARAM_VALUE.ADC0_OBS_Fabric_Freq}
  }
}

proc update_MODELPARAM_VALUE.C_ADC0_OBS_Fabric_Freq {PARAM_VALUE.ADC0_OBS_Fabric_Freq MODELPARAM_VALUE.C_ADC0_OBS_Fabric_Freq} {
  set val [get_property value ${PARAM_VALUE.ADC0_OBS_Fabric_Freq}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_OBS_Fabric_Freq}
}

proc update_PARAM_VALUE.ADC0_Link_Coupling {PARAM_VALUE.ADC0_Link_Coupling PARAM_VALUE.ADC0_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.mADC_Link_Coupling} {
  set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set mCoupling [get_property value ${PARAM_VALUE.mADC_Link_Coupling}]
  set setup   [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn [get_property value ${PARAM_VALUE.ADC224_En}]

  if {$setup == 1} {
    if {$adc0_Enable == 0} {
      set_property enabled false ${PARAM_VALUE.ADC0_Link_Coupling}
    } else {
      set_property enabled true ${PARAM_VALUE.ADC0_Link_Coupling}
    }
  } else {
    if {$TileOn} {
      set_property value $mCoupling ${PARAM_VALUE.ADC0_Link_Coupling}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC0_Link_Coupling}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC0_Link_Coupling {PARAM_VALUE.ADC0_Link_Coupling MODELPARAM_VALUE.C_ADC0_Link_Coupling} {
  set val [get_property value ${PARAM_VALUE.ADC0_Link_Coupling}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_Link_Coupling}
}

proc update_PARAM_VALUE.ADC0_Multi_Tile_Sync {PARAM_VALUE.ADC0_Multi_Tile_Sync PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.mADC_Multi_Tile_Sync MODELPARAM_VALUE.C_ADC0_Decimation PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.ADC0_Enable} {
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileEn        [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set decim0        [get_property value ${MODELPARAM_VALUE.C_ADC0_Decimation}]
  set mSync         [get_property value ${PARAM_VALUE.mADC_Multi_Tile_Sync}]

  if {$setup == 1} {
    if {$TileEn && ($decim0 != -1) && $slice0_enable} {
      set_property enabled true ${PARAM_VALUE.ADC0_Multi_Tile_Sync}
    } else {
      set_property enabled false ${PARAM_VALUE.ADC0_Multi_Tile_Sync}
      set_property value false ${PARAM_VALUE.ADC0_Multi_Tile_Sync}
    }
  } else {
    if {$TileOn} {
      set_property value $mSync ${PARAM_VALUE.ADC0_Multi_Tile_Sync}
    } else {
      set_property value false ${PARAM_VALUE.ADC0_Multi_Tile_Sync}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC0_Multi_Tile_Sync {PARAM_VALUE.ADC0_Multi_Tile_Sync MODELPARAM_VALUE.C_ADC0_Multi_Tile_Sync} {
  set val [get_property value ${PARAM_VALUE.ADC0_Multi_Tile_Sync}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_Multi_Tile_Sync}
}

proc update_PARAM_VALUE.ADC0_Band {PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.mADC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set setup     [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn    [get_property value ${PARAM_VALUE.ADC224_En}]
  set mBand     [get_property value ${PARAM_VALUE.mADC_Band}]
  set sliceSum  [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set_property enabled true ${PARAM_VALUE.ADC0_Band}
  if {$setup == 1} {
    if {$highSpeed} {
      set_property range "0,1" ${PARAM_VALUE.ADC0_Band}
    } else {
      set_property range "0,1,2,3,4" ${PARAM_VALUE.ADC0_Band}
    }
  } else {
    if {$TileOn} {
      set_property value $mBand ${PARAM_VALUE.ADC0_Band}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC0_Band {PARAM_VALUE.ADC0_Band MODELPARAM_VALUE.C_ADC0_Band} {
  set val [get_property value ${PARAM_VALUE.ADC0_Band}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_Band}
}

proc update_PARAM_VALUE.ADC0_Refclk_Div {PARAM_VALUE.ADC0_Refclk_Div PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.mADC_Refclk_Div MODELPARAM_VALUE.C_IP_Type} {
  set refDiv     [get_property value ${PARAM_VALUE.ADC0_Refclk_Div}]
  set setup      [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn     [get_property value ${PARAM_VALUE.ADC224_En}]
  set pll_en     [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]
  set mrefclkDiv [get_property value ${PARAM_VALUE.mADC_Refclk_Div}]
  set ipType     [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {!($pll_en)} {
    set_property enabled false ${PARAM_VALUE.ADC0_Refclk_Div}
  } else {
    if {$setup == 1} {
      set_property enabled true ${PARAM_VALUE.ADC0_Refclk_Div}
    } else {
      if {$TileOn} {
        set_property value $mrefclkDiv ${PARAM_VALUE.ADC0_Refclk_Div}
      }
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC0_Refclk_Div {PARAM_VALUE.ADC0_Refclk_Div MODELPARAM_VALUE.C_ADC0_Refclk_Div} {
  set val [get_property value ${PARAM_VALUE.ADC0_Refclk_Div}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_Refclk_Div}
}

proc update_MODELPARAM_VALUE.C_ADC0_Decimation {MODELPARAM_VALUE.C_ADC0_Decimation PARAM_VALUE.ADC_Decimation_Mode00 PARAM_VALUE.ADC_Decimation_Mode01 PARAM_VALUE.ADC_Decimation_Mode02 PARAM_VALUE.ADC_Decimation_Mode03 PARAM_VALUE.ADC0_Enable} {
  set TileOn         [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set decimation0    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode00}]
  set decimation1    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode01}]
  set decimation2    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode02}]
  set decimation3    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode03}]

  if {$TileOn} {
    set val [set_commonVal $decimation0 $decimation1 $decimation2 $decimation3]
  } else {
    set val 0
  }
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_Decimation}
}

proc update_MODELPARAM_VALUE.C_ADC0_Slices {PARAM_VALUE.ADDACONFIG MODELPARAM_VALUE.C_ADC0_Slices PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}
  set ADDAConfig [get_property value ${PARAM_VALUE.ADDACONFIG}]

  set sliceTotal [get_totalSlices 0 0 $device $ADDAConfig]
  set_property value $sliceTotal ${MODELPARAM_VALUE.C_ADC0_Slices}
}

# proc update_PARAM_VALUE.ADC0_Clock_Source {PARAM_VALUE.ADC0_Clock_Source PARAM_VALUE.ADC0_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC0_Refclk_Freq PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC0_Clock_Dist
#                                            PARAM_VALUE.ADC1_Clock_Dist PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC1_Sampling_Rate PARAM_VALUE.ADC1_PLL_Enable PARAM_VALUE.ADC1_Refclk_Freq
#                                            PARAM_VALUE.ADC2_Clock_Dist PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC2_Sampling_Rate PARAM_VALUE.ADC2_PLL_Enable PARAM_VALUE.ADC2_Refclk_Freq
#                                            PARAM_VALUE.ADC3_Clock_Dist PARAM_VALUE.ADC3_Enable PARAM_VALUE.ADC3_Sampling_Rate PARAM_VALUE.ADC3_PLL_Enable PARAM_VALUE.ADC3_Refclk_Freq
#                                            PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC0_Refclk_Freq
#                                            PARAM_VALUE.DAC1_Clock_Dist PARAM_VALUE.DAC1_Enable PARAM_VALUE.DAC1_Sampling_Rate PARAM_VALUE.DAC1_PLL_Enable PARAM_VALUE.DAC1_Refclk_Freq
#                                            PARAM_VALUE.DAC2_Clock_Dist PARAM_VALUE.DAC2_Enable PARAM_VALUE.DAC2_Sampling_Rate PARAM_VALUE.DAC2_PLL_Enable PARAM_VALUE.DAC2_Refclk_Freq
#                                            PARAM_VALUE.DAC3_Clock_Dist PARAM_VALUE.DAC3_Enable PARAM_VALUE.DAC3_Sampling_Rate PARAM_VALUE.DAC3_PLL_Enable PARAM_VALUE.DAC3_Refclk_Freq} {
#   set tileOn     [get_property value ${PARAM_VALUE.ADC0_Enable}]
#   set source     [get_property value ${PARAM_VALUE.ADC0_Clock_Source}]
#   set refclk     [get_property value ${PARAM_VALUE.ADC0_Refclk_Freq}]
#   set sampRate   [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
#   set pll        [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]
#   set dist       [get_property value ${PARAM_VALUE.ADC0_Clock_Dist}]
#   set clkDist    [get_metaparam_value "clkDist"]
#   # send_dbg_msg 1 "The returned dict is from ADC0: $clkDist"

#   set clkSrc [get_clkSource 0 $tileOn $refclk $dist $sampRate $pll $clkDist 4]
#   if {$tileOn} {
#     set_property range [lindex $clkSrc 1] ${PARAM_VALUE.ADC0_Clock_Source}
#   } else {
#     set_property range_value "$source, [lindex $clkSrc 1]" ${PARAM_VALUE.ADC0_Clock_Source}
#   }
#   set_property enabled [lindex $clkSrc 0] ${PARAM_VALUE.ADC0_Clock_Source}
# }

proc update_MODELPARAM_VALUE.C_ADC0_Clock_Source {PARAM_VALUE.ADC0_Clock_Source MODELPARAM_VALUE.C_ADC0_Clock_Source} {
  set val [get_property value ${PARAM_VALUE.ADC0_Clock_Source}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_Clock_Source}
}

# proc validate_PARAM_VALUE.ADC0_Clock_Source {PARAM_VALUE.ADC0_Clock_Source PARAM_VALUE.ADC1_Clock_Source PARAM_VALUE.ADC2_Clock_Source PARAM_VALUE.ADC3_Clock_Source PARAM_VALUE.DAC0_Clock_Source PARAM_VALUE.DAC1_Clock_Source PARAM_VALUE.DAC2_Clock_Source PARAM_VALUE.DAC3_Clock_Source PARAM_VALUE.ADC0_Clock_Dist PARAM_VALUE.ADC1_Clock_Dist PARAM_VALUE.ADC2_Clock_Dist PARAM_VALUE.ADC3_Clock_Dist PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC1_Clock_Dist PARAM_VALUE.DAC2_Clock_Dist PARAM_VALUE.DAC3_Clock_Dist PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC1_Sampling_Rate PARAM_VALUE.ADC2_Sampling_Rate PARAM_VALUE.ADC3_Sampling_Rate PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC1_Sampling_Rate PARAM_VALUE.DAC2_Sampling_Rate PARAM_VALUE.DAC3_Sampling_Rate} {
#   set clkSrc     [get_property value ${PARAM_VALUE.ADC0_Clock_Source}]
#   set clkDist    [get_metaparam_value "clkDist"]

#   set result [validate_clkSrc 0 $clkSrc $clkDist]
#   if {$result == 1} {
#     set_property errmsg "Invalid configuration. Neighbouring Tile is not using the same Clock Source. Tile hopping is not allowed." ${PARAM_VALUE.ADC0_Clock_Source}
#   } elseif {$result == 2} {
#     set_property errmsg "Invalid configuration. Selected Tile is not distributing a clock." ${PARAM_VALUE.ADC0_Clock_Source}
#   }
#   return true
# }

proc update_PARAM_VALUE.ADC0_Clock_Dist {PARAM_VALUE.ADC0_Clock_Dist PARAM_VALUE.ADC0_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.ADC0_PLL_Enable} {
  set tileOn     [get_property value ${PARAM_VALUE.ADC0_Enable}]

  set clkDist     [get_clkDist 0 $tileOn]
  set_property enabled [lindex $clkDist 0] ${PARAM_VALUE.ADC0_Clock_Dist}
  if {!$tileOn} {
    set_property value 0 ${PARAM_VALUE.ADC0_Clock_Dist}
  }  
}

proc update_MODELPARAM_VALUE.C_ADC0_Clock_Dist {PARAM_VALUE.ADC0_Clock_Dist MODELPARAM_VALUE.C_ADC0_Clock_Dist} {
  set val [get_property value ${PARAM_VALUE.ADC0_Clock_Dist}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC0_Clock_Dist}
}

proc validate_PARAM_VALUE.ADC0_Clock_Dist {PARAM_VALUE.ADC0_Clock_Dist PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC0_Clock_Source} {
  set tileOn      [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set pll         [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]
  set dist        [get_property value ${PARAM_VALUE.ADC0_Clock_Dist}]
  set src         [get_property value ${PARAM_VALUE.ADC0_Clock_Source}]

  if {$tileOn} {
    set result [validate_distribution 0 $pll $src $dist]
    if {$result == 1} {
      set_property errmsg "Invalid configuration. Tile cannot redistribute clock." ${PARAM_VALUE.ADC0_Clock_Dist}
    } elseif {$result == 2} {
      set_property errmsg "Invalid configuration. Tile must enable PLL to distribute PLL output." ${PARAM_VALUE.ADC0_Clock_Dist}
    }
  }
  return true
}


# ************** Slice 0 Tab *************************
proc update_PARAM_VALUE.ADC_Slice00_Enable {PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC3_Enable PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC1_Enable MODELPARAM_VALUE.C_ADC3_Slices PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En} {
  set setup   [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn  [get_property value ${PARAM_VALUE.ADC224_En}]
  set mEnable [get_property value ${PARAM_VALUE.mADC_Slice00_Enable}]
  set adc1_en [get_property value ${PARAM_VALUE.ADC1_Enable}]
  set adc2_en [get_property value ${PARAM_VALUE.ADC2_Enable}]
  set adc3_en [get_property value ${PARAM_VALUE.ADC3_Enable}]
  set dac0_en [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set dac1_en [get_property value ${PARAM_VALUE.DAC1_Enable}]
  set adc3_slices [get_property value ${MODELPARAM_VALUE.C_ADC3_Slices}]
  
  if {$setup == 1} {
    if {$adc3_slices == 0 && $adc1_en == 0 && $adc2_en == 0 && $adc3_en == 0 && $dac0_en == 0 && $dac1_en == 0} {
      set_property value false ${PARAM_VALUE.ADC_Slice00_Enable}
      set_property enabled true ${PARAM_VALUE.ADC_Slice00_Enable}
    } else {
      set_property enabled true ${PARAM_VALUE.ADC_Slice00_Enable}
    }
  } else {
    if {$TileOn} {
      set_property value $mEnable ${PARAM_VALUE.ADC_Slice00_Enable}
    } else {
      set_property value false ${PARAM_VALUE.ADC_Slice00_Enable}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Slice00_Enable {PARAM_VALUE.ADC_Slice00_Enable MODELPARAM_VALUE.C_ADC_Slice00_Enable} {
  set val [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Slice00_Enable}
}

proc update_PARAM_VALUE.ADC_Dither00 {PARAM_VALUE.ADC_Dither00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.mADC_Dither00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En} {
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set dither        [get_property value ${PARAM_VALUE.ADC_Dither00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set mDither       [get_property value ${PARAM_VALUE.mADC_Dither00}]

  set dither_values [get_dither 0 $slice0_enable $dither 0 0 0]
  set_property enabled [lindex $dither_values 1] ${PARAM_VALUE.ADC_Dither00}
  if {$setup == 1} {
    set_property value [lindex $dither_values 0] ${PARAM_VALUE.ADC_Dither00}
  } else {
    if {$TileOn} {
      set_property value $mDither ${PARAM_VALUE.ADC_Dither00}
    } else {
      set_property value true ${PARAM_VALUE.ADC_Dither00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Dither00 {PARAM_VALUE.ADC_Dither00 MODELPARAM_VALUE.C_ADC_Dither00} {
  set val [get_property value ${PARAM_VALUE.ADC_Dither00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Dither00}
}

proc update_PARAM_VALUE.ADC_Data_Type00 {PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.mADC_Data_Type00} {
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mData         [get_property value ${PARAM_VALUE.mADC_Data_Type00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]

  set data_values [get_adcData 0 $slice0_enable 0 0 0 0 0 0 $band]
  set_property enabled [lindex $data_values 1] ${PARAM_VALUE.ADC_Data_Type00}
  if {$setup == 1} {
    set_property range [lindex $data_values 0] ${PARAM_VALUE.ADC_Data_Type00}
  } else {
    set_property enabled true ${PARAM_VALUE.ADC_Data_Type00}
    if {$TileOn} {
      set_property range $mData ${PARAM_VALUE.ADC_Data_Type00}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_Data_Type00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Data_Type00 {MODELPARAM_VALUE.C_ADC_Data_Type00 PARAM_VALUE.ADC_Data_Type00} {
  set data_type00 [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set_property value $data_type00 ${MODELPARAM_VALUE.C_ADC_Data_Type00}
}

proc update_PARAM_VALUE.ADC_Decimation_Mode00 {PARAM_VALUE.ADC_Decimation_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.mADC_Decimation_Mode00 MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE} {
  set slice0_enable  [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerMode      [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mDecimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode00}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sampleRate     [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]

  set decim_values [get_adcDecimation 0 $slice0_enable $mixerMode 0 0 0 0 0 $ipType $sampleRate]

  if {$setup == 1} {
    set_property enabled [lindex $decim_values 1] ${PARAM_VALUE.ADC_Decimation_Mode00}
    set_property range [lindex $decim_values 0] ${PARAM_VALUE.ADC_Decimation_Mode00}
  } else {
    set_property enabled true ${PARAM_VALUE.ADC_Decimation_Mode00}
    if {$TileOn} {
      set_property range $mDecimation ${PARAM_VALUE.ADC_Decimation_Mode00}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_Decimation_Mode00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Decimation_Mode00 {MODELPARAM_VALUE.C_ADC_Decimation_Mode00 PARAM_VALUE.ADC_Decimation_Mode00} {
  set val [get_property value ${PARAM_VALUE.ADC_Decimation_Mode00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Decimation_Mode00}
}

proc update_PARAM_VALUE.ADC_OBS_Decimation_Mode00 {PARAM_VALUE.ADC_OBS_Decimation_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.mADC_Slice00_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC_OBS00 PARAM_VALUE.ADC224_En PARAM_VALUE.mADC_Decimation_Mode00 MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE} {
  set slice0_enable  [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerMode      [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mDecimation    [get_property value ${PARAM_VALUE.mADC_Decimation_Mode00}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sampleRate     [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set adc_obs        [get_property value ${PARAM_VALUE.ADC_OBS00}]

  set decim_values [get_adcDecimation 0 $slice0_enable $mixerMode 0 0 0 0 0 $ipType $sampleRate]

  if {$setup == 1} {
    if {$adc_obs} {
      set_property enabled [lindex $decim_values 1] ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}
      set_property range [lindex $decim_values 0] ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}
    } else {
      set_property enabled false ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}
    }
  } else {
    set_property enabled true ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}
    if {$TileOn} {
      set_property range $mDecimation ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_OBS_Decimation_Mode00 {MODELPARAM_VALUE.C_ADC_OBS_Decimation_Mode00 PARAM_VALUE.ADC_OBS_Decimation_Mode00} {
  set val [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_OBS_Decimation_Mode00}
}

proc update_PARAM_VALUE.ADC_CalOpt_Mode00 {PARAM_VALUE.ADC_CalOpt_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_CalOpt_Mode00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.RESERVED_3 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set mCalOpt       [get_property value ${PARAM_VALUE.mADC_CalOpt_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  
  set adc_cal_mode_enable [get_vnc_en_cal_mode3 $ipType $vnc_enables]
  set dataIn $mixerMode
  
  set CalOpt_values [get_calOpt 0 $slice0_enable $mixerMode $mixerType $dataIn 0 0 0 0 $band $ipType $adc_cal_mode_enable]
  if {$setup == 1} {
    set_property enabled [lindex $CalOpt_values 1] ${PARAM_VALUE.ADC_CalOpt_Mode00}
    set_property range [lindex $CalOpt_values 0] ${PARAM_VALUE.ADC_CalOpt_Mode00}
  } else {
    if {$TileOn} {
      set_property range $mCalOpt ${PARAM_VALUE.ADC_CalOpt_Mode00}
    } else {
      set_property range "1" ${PARAM_VALUE.ADC_CalOpt_Mode00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_CalOpt_Mode00 {MODELPARAM_VALUE.C_ADC_CalOpt_Mode00 PARAM_VALUE.ADC_CalOpt_Mode00} {
  set CalOpt_mode00 [get_property value ${PARAM_VALUE.ADC_CalOpt_Mode00}]
  set_property value $CalOpt_mode00 ${MODELPARAM_VALUE.C_ADC_CalOpt_Mode00}
}

proc update_PARAM_VALUE.ADC_Mixer_Type00 {PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set mMixer        [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  set mixer_values [get_adcMixerType 0 $slice0_enable $data 0 0 0 0 0 0 $band $ipType]

  if {$setup == 1} {
    set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.ADC_Mixer_Type00}
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.ADC_Mixer_Type00}
  } else {
    if {$TileOn} {
      set_property range $mMixer ${PARAM_VALUE.ADC_Mixer_Type00}
    } else {
      set_property range "3" ${PARAM_VALUE.ADC_Mixer_Type00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Mixer_Type00 {MODELPARAM_VALUE.C_ADC_Mixer_Type00 PARAM_VALUE.ADC_Mixer_Type00} {
  set val [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Mixer_Type00}
}

proc update_PARAM_VALUE.ADC_Mixer_Mode00 {PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.mADC_Mixer_Mode00 PARAM_VALUE.ADC0_Band MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE} {
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set mMixerMode    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set mixer_values [get_adcMixerMode 0 $slice0_enable $data $mixerType 0 0 0 0 $band $sliceSum]

  if {$setup == 1} {
    set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.ADC_Mixer_Mode00}
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.ADC_Mixer_Mode00}
  } else {
    if {$TileOn} {
      set_property range $mMixerMode ${PARAM_VALUE.ADC_Mixer_Mode00}
    } else {
      set_property range "2" ${PARAM_VALUE.ADC_Mixer_Mode00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Mixer_Mode00 {MODELPARAM_VALUE.C_ADC_Mixer_Mode00 PARAM_VALUE.ADC_Mixer_Mode00} {
  set val [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Mixer_Mode00}
}

proc update_PARAM_VALUE.ADC_Data_Width00 {PARAM_VALUE.ADC_Data_Width00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Decimation_Mode00 PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Data_Width00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.ADC_Data_Width00}]
  set samp_rate     [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode00}]
  set mWidth        [get_property value ${PARAM_VALUE.mADC_Data_Width00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ip_type       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set myData [set_adcDataWidths 0 $slice0_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed 0 0 0 0 $band $ip_type $rf_analyzer]

  if {$setup == 1} {
    set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.ADC_Data_Width00}
    set_property enabled [lindex $myData 2] ${PARAM_VALUE.ADC_Data_Width00}
  } else {
    if {$TileOn} {
      set_property range $mWidth ${PARAM_VALUE.ADC_Data_Width00}
    } else {
      set_property range 8 ${PARAM_VALUE.ADC_Data_Width00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Data_Width00 {PARAM_VALUE.ADC_Data_Width00 MODELPARAM_VALUE.C_ADC_Data_Width00} {
  set val [get_property value ${PARAM_VALUE.ADC_Data_Width00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Data_Width00}
}

proc update_PARAM_VALUE.ADC_OBS_Data_Width00 {PARAM_VALUE.ADC_OBS_Data_Width00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_OBS_Decimation_Mode00 PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_OBS00 PARAM_VALUE.mADC_Data_Width00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width00}]
  set samp_rate     [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}]
  set mWidth        [get_property value ${PARAM_VALUE.mADC_Data_Width00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ip_type       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]
  set adc_obs       [get_property value ${PARAM_VALUE.ADC_OBS00}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set myData [set_adcDataWidths 0 $slice0_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed 0 0 0 0 $band $ip_type $rf_analyzer]

  if {$setup == 1} {
    if {$adc_obs} {
      set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.ADC_OBS_Data_Width00}
      set_property enabled [lindex $myData 2] ${PARAM_VALUE.ADC_OBS_Data_Width00}
    } else {
      set_property enabled false ${PARAM_VALUE.ADC_OBS_Data_Width00}
    }
  } else {
    if {$TileOn} {
      set_property range $mWidth ${PARAM_VALUE.ADC_OBS_Data_Width00}
    } else {
      set_property range 8 ${PARAM_VALUE.ADC_OBS_Data_Width00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_OBS_Data_Width00 {PARAM_VALUE.ADC_OBS_Data_Width00 MODELPARAM_VALUE.C_ADC_OBS_Data_Width00} {
  set val [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_OBS_Data_Width00}
}

# update_PARAM_VALUE.ADC_NCO_Freq00 and update_PARAM_VALUE.ADC_NCO_Phase00
update_group {PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.mADC_NCO_Freq00 PARAM_VALUE.mADC_NCO_Phase00 PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En} {PARAM_VALUE.ADC_NCO_Freq00 PARAM_VALUE.ADC_NCO_Phase00} {
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set ncoFreq       [get_property value ${PARAM_VALUE.ADC_NCO_Freq00}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mNco_freq     [get_property value ${PARAM_VALUE.mADC_NCO_Freq00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set ncoPhase      [get_property value ${PARAM_VALUE.ADC_NCO_Phase00}]
  set mPhase        [get_property value ${PARAM_VALUE.mADC_NCO_Phase00}]

  set_property range "-10.0,10.0" ${PARAM_VALUE.ADC_NCO_Freq00}
  set nco_frq_values [get_nco_settings 0 $slice0_enable $mixerMode $ncoFreq 0 0 $band]
  set nco_phase_values [get_nco_settings 0 $slice0_enable $mixerMode $ncoPhase 0 0 $band]

  if {$setup == 1} {
    set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.ADC_NCO_Freq00}
    set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.ADC_NCO_Phase00}
  } else {
    if {$TileOn} {
      set_property value $mNco_freq ${PARAM_VALUE.ADC_NCO_Freq00}
      set_property value $mPhase ${PARAM_VALUE.ADC_NCO_Phase00}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC_NCO_Freq00}
      set_property value 0 ${PARAM_VALUE.ADC_NCO_Phase00}
    }
  }
}

# proc update_PARAM_VALUE.ADC_NCO_Freq00 {PARAM_VALUE.ADC_NCO_Freq00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.mADC_NCO_Freq00 PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE} {
#   set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
#   set ncoFreq       [get_property value ${PARAM_VALUE.ADC_NCO_Freq00}]
#   set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
#   set mNco_freq     [get_property value ${PARAM_VALUE.mADC_NCO_Freq00}]
#   set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
#   set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
#   set device        ${PROJECT_PARAM.DEVICE}

#   set_property range "-10.0,10.0" ${PARAM_VALUE.ADC_NCO_Freq00}
#   set nco_frq_values [get_nco_settings 0 $slice0_enable $mixerMode $ncoFreq 0 0 $band]

#   if {$setup == 1} {
#     set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.ADC_NCO_Freq00}
#   } else {
#     if {$TileOn} {
#       set_property value $mNco_freq ${PARAM_VALUE.ADC_NCO_Freq00}
#     } else {
#       set_property value 0 ${PARAM_VALUE.ADC_NCO_Freq00}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_ADC_NCO_Freq00 {MODELPARAM_VALUE.C_ADC_NCO_Freq00 PARAM_VALUE.ADC_NCO_Freq00} {
  set val [get_property value ${PARAM_VALUE.ADC_NCO_Freq00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_NCO_Freq00}
}

# proc update_PARAM_VALUE.ADC_NCO_Phase00 {PARAM_VALUE.ADC_NCO_Phase00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_NCO_Phase00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE} {
#   set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
#   set ncoPhase      [get_property value ${PARAM_VALUE.ADC_NCO_Phase00}]
#   set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
#   set mPhase        [get_property value ${PARAM_VALUE.mADC_NCO_Phase00}]
#   set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
#   set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
#   set device        ${PROJECT_PARAM.DEVICE}

#   set nco_phase_values [get_nco_settings 0 $slice0_enable $mixerMode $ncoPhase 0 0 $band]

#   if {$setup == 1} {
#     set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.ADC_NCO_Phase00}
#   } else {
#     if {$TileOn} {
#       set_property value $mPhase ${PARAM_VALUE.ADC_NCO_Phase00}
#     } else {
#       set_property value 0 ${PARAM_VALUE.ADC_NCO_Phase00}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_ADC_NCO_Phase00 {MODELPARAM_VALUE.C_ADC_NCO_Phase00 PARAM_VALUE.ADC_NCO_Phase00} {
  set val [get_property value ${PARAM_VALUE.ADC_NCO_Phase00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_NCO_Phase00}
}

proc update_PARAM_VALUE.ADC_Neg_Quadrature00 {PARAM_VALUE.ADC_Neg_Quadrature00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Neg_Quadrature00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En} {
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set negQuad       [get_property value ${PARAM_VALUE.ADC_Neg_Quadrature00}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mQuad         [get_property value ${PARAM_VALUE.mADC_Neg_Quadrature00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]

  # To use the same proc as the DAC I use the mixerMode as the data input.
  set neg_quad_values [get_neg_quad 0 $slice0_enable $mixerType $mixerMode $negQuad 0 0 $band]

  if {$setup == 1} {
    set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.ADC_Neg_Quadrature00}
    set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.ADC_Neg_Quadrature00}
  } else {
    if {$TileOn} {
      set_property value $mQuad ${PARAM_VALUE.ADC_Neg_Quadrature00}
    } else {
      set_property value false ${PARAM_VALUE.ADC_Neg_Quadrature00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Neg_Quadrature00 {MODELPARAM_VALUE.C_ADC_Neg_Quadrature00 PARAM_VALUE.ADC_Neg_Quadrature00} {
  set val [get_property value ${PARAM_VALUE.ADC_Neg_Quadrature00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Neg_Quadrature00}
}

proc update_PARAM_VALUE.ADC_Coarse_Mixer_Freq00 {PARAM_VALUE.ADC_Coarse_Mixer_Freq00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Coarse_Mixer_Freq00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mFreq         [get_property value ${PARAM_VALUE.mADC_Coarse_Mixer_Freq00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  set frq_values [get_coarse_settings 0 $slice0_enable $mixerType $mixerMode 0 0 $band $ipType]
  if {$setup == 1} {
    set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.ADC_Coarse_Mixer_Freq00}
    set_property range [lindex $frq_values 0] ${PARAM_VALUE.ADC_Coarse_Mixer_Freq00}
  } else {
    if {$TileOn} {
      set_property range_value "$mFreq, [get_property range ${PARAM_VALUE.mADC_Coarse_Mixer_Freq00}]" ${PARAM_VALUE.ADC_Coarse_Mixer_Freq00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Coarse_Mixer_Freq00 {MODELPARAM_VALUE.C_ADC_Coarse_Mixer_Freq00 PARAM_VALUE.ADC_Coarse_Mixer_Freq00} {
  set val [get_property value ${PARAM_VALUE.ADC_Coarse_Mixer_Freq00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Coarse_Mixer_Freq00}

}

proc update_PARAM_VALUE.ADC_Nyquist00 {PARAM_VALUE.ADC_Nyquist00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Nyquist00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE} {
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set nyquist       [get_property value ${PARAM_VALUE.ADC_Nyquist00}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mNyquist      [get_property value ${PARAM_VALUE.mADC_Nyquist00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]

  # The mixer Mode will let me know what the data input of the ADC is
  # Allows me to use same proc as DAC.
  set dataIn $mixerMode
  set nyquist_values [get_nyquist 0 $slice0_enable $mixerMode 0 $dataIn 0 0 0 0 $band 4]

  if {$setup == 1} {
    set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.ADC_Nyquist00}
    set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.ADC_Nyquist00}
  } else {
    if {$TileOn} {
      set_property range $mNyquist ${PARAM_VALUE.ADC_Nyquist00}
    } else {
      set_property range 0 ${PARAM_VALUE.ADC_Nyquist00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Nyquist00 {PARAM_VALUE.ADC_Nyquist00 MODELPARAM_VALUE.C_ADC_Nyquist00} {
  set val [get_property value ${PARAM_VALUE.ADC_Nyquist00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Nyquist00}
}


proc update_PARAM_VALUE.ADC_Bypass_BG_Cal00 {PARAM_VALUE.ADC_Bypass_BG_Cal00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Data_Width00 PARAM_VALUE.ADC_Decimation_Mode00 PARAM_VALUE.mADC_Bypass_BG_Cal00 PARAM_VALUE.ADC224_En PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC0_Slices} {
  set enable        [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set dataWidth     [get_property value ${PARAM_VALUE.ADC_Data_Width00}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set mBgCal        [get_property value ${PARAM_VALUE.mADC_Bypass_BG_Cal00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set enableVal [get_bgCal $enable $mixerMode $dataWidth $decimation $sliceSum]

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.ADC_Bypass_BG_Cal00}
    if {!$enableVal} {
      # If property not eenabled set back to false
      set_property value false ${PARAM_VALUE.ADC_Bypass_BG_Cal00}
    }
  } else {
    if {$TileOn} {
      set_property value $mBgCal ${PARAM_VALUE.ADC_Bypass_BG_Cal00}
    } else {
      set_property value false ${PARAM_VALUE.ADC_Bypass_BG_Cal00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Bypass_BG_Cal00 {PARAM_VALUE.ADC_Bypass_BG_Cal00 MODELPARAM_VALUE.C_ADC_Bypass_BG_Cal00} {
  set val [get_property value ${PARAM_VALUE.ADC_Bypass_BG_Cal00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Bypass_BG_Cal00}
}

proc update_PARAM_VALUE.ADC_RESERVED_1_00 {PARAM_VALUE.ADC_RESERVED_1_00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Data_Width00 PARAM_VALUE.ADC_Decimation_Mode00 PARAM_VALUE.mADC_RESERVED_1_00 PARAM_VALUE.ADC224_En PARAM_VALUE.Converter_Setup PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type} {
  set enable        [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set dataWidth     [get_property value ${PARAM_VALUE.ADC_Data_Width00}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set mLM           [get_property value ${PARAM_VALUE.mADC_RESERVED_1_00}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  
  set adc_ll_enable [get_vnc_en_adc_ll $ipType $vnc_enables]
  set enableVal [get_ll $enable $mixerMode $decimation $ipType 0 $adc_ll_enable]

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.ADC_RESERVED_1_00}
    if {!$enableVal} {
      # If property not enabled set back to 0
      set_property value 0 ${PARAM_VALUE.ADC_RESERVED_1_00}
    }
  } else {
    if {$TileOn} {
      set_property value $mLM ${PARAM_VALUE.ADC_RESERVED_1_00}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC_RESERVED_1_00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_RESERVED_1_00 {PARAM_VALUE.ADC_RESERVED_1_00 MODELPARAM_VALUE.C_ADC_RESERVED_1_00} {
  set val [get_property value ${PARAM_VALUE.ADC_RESERVED_1_00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_RESERVED_1_00}
}

proc update_PARAM_VALUE.ADC_TDD_RTS00 {PARAM_VALUE.ADC_TDD_RTS00 PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.mADC_TDD_RTS00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En  MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mADC_TDD_RTS00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1} {
    set_property range "0,1" ${PARAM_VALUE.ADC_TDD_RTS00}
  } else {
    set_property range "0" ${PARAM_VALUE.ADC_TDD_RTS00}
  }
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.ADC_TDD_RTS00}
    if {!$enableVal} {
      set_property value 0 ${PARAM_VALUE.ADC_TDD_RTS00}
    }
  } else {
    if {$TileOn} {
      set_property value $mTDD_RTS ${PARAM_VALUE.ADC_TDD_RTS00}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC_TDD_RTS00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_TDD_RTS00 {PARAM_VALUE.ADC_TDD_RTS00 MODELPARAM_VALUE.C_ADC_TDD_RTS00} {
  set val [get_property value ${PARAM_VALUE.ADC_TDD_RTS00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_TDD_RTS00}
}

proc update_PARAM_VALUE.ADC_OBS00 {PARAM_VALUE.ADC_OBS00 PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.mADC_OBS00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En  MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set mOBS          [get_property value ${PARAM_VALUE.mADC_OBS00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.ADC_OBS00}
    if {!$enableVal} {
      set_property value false ${PARAM_VALUE.ADC_OBS00}
    }
  } else {
    if {$TileOn} {
      set_property value $mOBS ${PARAM_VALUE.ADC_OBS00}
    } else {
      set_property value false ${PARAM_VALUE.ADC_OBS00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_OBS00 {PARAM_VALUE.ADC_OBS00 MODELPARAM_VALUE.C_ADC_OBS00} {
  set val [get_property value ${PARAM_VALUE.ADC_OBS00}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_OBS00}
}

# ****************************************************

# ************** Slice 1 Tab *************************
  # When using a 4G part hide everything in this slice.
proc update_PARAM_VALUE.ADC_Slice01_Enable {PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.mADC_Slice01_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerMode0    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mEnable       [get_property value ${PARAM_VALUE.mADC_Slice01_Enable}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set_property enabled false ${PARAM_VALUE.ADC_Slice01_Enable}
    set_property value $slice0_enable ${PARAM_VALUE.ADC_Slice01_Enable}
  } else {
    if {$setup == 1} {
      set enable_list [get_adcEnable 1 $slice1_enable $mixerMode0 $slice0_enable $band]
      set_property value [lindex $enable_list 0] ${PARAM_VALUE.ADC_Slice01_Enable}
      set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.ADC_Slice01_Enable}
    } else {
      if {$TileOn} {
        set_property value $mEnable ${PARAM_VALUE.ADC_Slice01_Enable}
      } else {
        set_property value false ${PARAM_VALUE.ADC_Slice01_Enable}
      }
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Slice01_Enable {PARAM_VALUE.ADC_Slice01_Enable MODELPARAM_VALUE.C_ADC_Slice01_Enable} {
  set val [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Slice01_Enable}
}

proc update_PARAM_VALUE.ADC_Dither01 {PARAM_VALUE.ADC_Dither01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Dither00 PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.mADC_Dither01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set dither        [get_property value ${PARAM_VALUE.ADC_Dither01}]
  set dither0       [get_property value ${PARAM_VALUE.ADC_Dither00}]
  set mixer0        [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set mDither       [get_property value ${PARAM_VALUE.mADC_Dither01}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  set dither_values [get_dither 1 $slice1_enable $dither $mixer0 $dither0 $highSpeed]
  if {$setup == 1} {
    set_property enabled [lindex $dither_values 1] ${PARAM_VALUE.ADC_Dither01}
    set_property value [lindex $dither_values 0] ${PARAM_VALUE.ADC_Dither01}
  } else {
    if {$TileOn} {
      set_property value $mDither ${PARAM_VALUE.ADC_Dither01}
    } else {
      set_property value true ${PARAM_VALUE.ADC_Dither01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Dither01 {PARAM_VALUE.ADC_Dither01 MODELPARAM_VALUE.C_ADC_Dither01} {
  set val [get_property value ${PARAM_VALUE.ADC_Dither01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Dither01}
}

proc update_PARAM_VALUE.ADC_Data_Type01 {PARAM_VALUE.ADC_Data_Type01 PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.mADC_Data_Type01 PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set data0         [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set mixerMode0    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mData         [get_property value ${PARAM_VALUE.mADC_Data_Type01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set data_values [get_adcData 1 $slice1_enable $slice0_enable $data0 $mixerMode0 0 0 0 $band]

  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $data0 ${PARAM_VALUE.ADC_Data_Type01}
    } else {
      set_property enabled [lindex $data_values 1] ${PARAM_VALUE.ADC_Data_Type01}
      set_property range [lindex $data_values 0] ${PARAM_VALUE.ADC_Data_Type01}
    }
  } else {
    if {$TileOn} {
      set_property range $mData ${PARAM_VALUE.ADC_Data_Type01}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_Data_Type01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Data_Type01 {MODELPARAM_VALUE.C_ADC_Data_Type01 PARAM_VALUE.ADC_Data_Type01} {
  set data_type01 [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set_property value $data_type01 ${MODELPARAM_VALUE.C_ADC_Data_Type01}
}

proc update_PARAM_VALUE.ADC_Decimation_Mode01 {PARAM_VALUE.ADC_Decimation_Mode01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Decimation_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Decimation_Mode01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.ADC0_Sampling_Rate} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set decimation0   [get_property value ${PARAM_VALUE.ADC_Decimation_Mode00}]
  set mixerMode1    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set mDecimation   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set sampleRate    [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set decim_values [get_adcDecimation 1 $slice1_enable $mixerMode1 $slice0_enable $decimation0 0 0 $band $ipType $sampleRate]

  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $decimation0 ${PARAM_VALUE.ADC_Decimation_Mode01}
    } else {
      set_property enabled [lindex $decim_values 1] ${PARAM_VALUE.ADC_Decimation_Mode01}
      set_property range [lindex $decim_values 0] ${PARAM_VALUE.ADC_Decimation_Mode01}
    }
  } else {
    if {$TileOn} {
      set_property range $mDecimation ${PARAM_VALUE.ADC_Decimation_Mode01}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_Decimation_Mode01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Decimation_Mode01 {MODELPARAM_VALUE.C_ADC_Decimation_Mode01 PARAM_VALUE.ADC_Decimation_Mode01} {
  set val [get_property value ${PARAM_VALUE.ADC_Decimation_Mode01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Decimation_Mode01}
}

proc update_PARAM_VALUE.ADC_OBS_Decimation_Mode01 {PARAM_VALUE.ADC_OBS_Decimation_Mode01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_OBS_Decimation_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_OBS01 PARAM_VALUE.mADC_Decimation_Mode01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.ADC0_Sampling_Rate} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set decimation0   [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}]
  set mixerMode1    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set mDecimation   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set sampleRate    [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set adc_obs       [get_property value ${PARAM_VALUE.ADC_OBS01}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set decim_values [get_adcDecimation 1 $slice1_enable $mixerMode1 $slice0_enable $decimation0 0 0 $band $ipType $sampleRate]

  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $decimation0 ${PARAM_VALUE.ADC_OBS_Decimation_Mode01}
    } else {
      if {$adc_obs} {
        set_property enabled [lindex $decim_values 1] ${PARAM_VALUE.ADC_OBS_Decimation_Mode01}
        set_property range [lindex $decim_values 0] ${PARAM_VALUE.ADC_OBS_Decimation_Mode01}
      } else {
        set_property enabled false ${PARAM_VALUE.ADC_OBS_Decimation_Mode01}
      }
    }
  } else {
    if {$TileOn} {
      set_property range $mDecimation ${PARAM_VALUE.ADC_OBS_Decimation_Mode01}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_OBS_Decimation_Mode01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_OBS_Decimation_Mode01 {MODELPARAM_VALUE.C_ADC_OBS_Decimation_Mode01 PARAM_VALUE.ADC_OBS_Decimation_Mode01} {
  set val [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_OBS_Decimation_Mode01}
}

proc update_PARAM_VALUE.ADC_CalOpt_Mode01 {PARAM_VALUE.ADC_CalOpt_Mode01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_CalOpt_Mode00 PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_CalOpt_Mode01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.RESERVED_3 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set chop0         [get_property value ${PARAM_VALUE.ADC_CalOpt_Mode00}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set mCalOpt       [get_property value ${PARAM_VALUE.mADC_CalOpt_Mode01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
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

  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $chop0 ${PARAM_VALUE.ADC_CalOpt_Mode01}
      set_property enabled false ${PARAM_VALUE.ADC_CalOpt_Mode01}
    } else {
      set CalOpt_values [get_calOpt 1 $slice1_enable $mixerMode $mixerType $dataIn $slice0_enable $chop0 0 0 $band $ipType $adc_cal_mode_enable]
      set_property enabled [lindex $CalOpt_values 1] ${PARAM_VALUE.ADC_CalOpt_Mode01}
      set_property range [lindex $CalOpt_values 0] ${PARAM_VALUE.ADC_CalOpt_Mode01}
    }
  } else {
    if {$TileOn} {
      set_property range $mCalOpt ${PARAM_VALUE.ADC_CalOpt_Mode01}
    } else {
      set_property range "1" ${PARAM_VALUE.ADC_CalOpt_Mode01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_CalOpt_Mode01 {MODELPARAM_VALUE.C_ADC_CalOpt_Mode01 PARAM_VALUE.ADC_CalOpt_Mode01} {
  set CalOpt_mode01 [get_property value ${PARAM_VALUE.ADC_CalOpt_Mode01}]
  set_property value $CalOpt_mode01 ${MODELPARAM_VALUE.C_ADC_CalOpt_Mode01}
}

proc update_PARAM_VALUE.ADC_Mixer_Type01 {PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Data_Type01 PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Mixer_Type01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set mixerMode0    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mixerType0    [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set mMixer        [get_property value ${PARAM_VALUE.mADC_Mixer_Type01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set mixer_values [get_adcMixerType 1 $slice1_enable $data $slice0_enable $mixerType0 $mixerMode0 0 0 0 $band $ipType]

  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $mixerType0 ${PARAM_VALUE.ADC_Mixer_Type01}
    } else {
      set_property range [lindex $mixer_values 0] ${PARAM_VALUE.ADC_Mixer_Type01}
      set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.ADC_Mixer_Type01}
    }
  } else {
    if {$TileOn} {
      set_property range $mMixer ${PARAM_VALUE.ADC_Mixer_Type01}
    } else {
      set_property range "3" ${PARAM_VALUE.ADC_Mixer_Type01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Mixer_Type01 {MODELPARAM_VALUE.C_ADC_Mixer_Type01 PARAM_VALUE.ADC_Mixer_Type01} {
  set val [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Mixer_Type01}
}


proc update_PARAM_VALUE.ADC_Mixer_Mode01 {PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Data_Type01 PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Mixer_Mode01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set mixerMode0    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mMixerMode    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $mixerMode0 ${PARAM_VALUE.ADC_Mixer_Mode01}
    } else {
      set mixer_values [get_adcMixerMode 1 $slice1_enable $data $mixerType $slice0_enable $mixerMode0 0 0 $band 4]
      set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.ADC_Mixer_Mode01}
      set_property range [lindex $mixer_values 0] ${PARAM_VALUE.ADC_Mixer_Mode01}
    }
  } else {
    if {$TileOn} {
      set_property range $mMixerMode ${PARAM_VALUE.ADC_Mixer_Mode01}
    } else {
      set_property range "2" ${PARAM_VALUE.ADC_Mixer_Mode01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Mixer_Mode01 {MODELPARAM_VALUE.C_ADC_Mixer_Mode01 PARAM_VALUE.ADC_Mixer_Mode01} {
  set val [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Mixer_Mode01}
}

proc update_PARAM_VALUE.ADC_Data_Width01 {PARAM_VALUE.ADC_Data_Width01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Decimation_Mode01 PARAM_VALUE.ADC_Data_Type01 PARAM_VALUE.ADC_Data_Width00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Data_Width01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.ADC_Data_Width01}]
  set samp_rate     [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode01}]
  set sample_width0 [get_property value ${PARAM_VALUE.ADC_Data_Width00}]
  set mWidth        [get_property value ${PARAM_VALUE.mADC_Data_Width01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ip_type       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed == 1} {
      set_property range $sample_width0 ${PARAM_VALUE.ADC_Data_Width01}
      set_property enabled false ${PARAM_VALUE.ADC_Data_Width01}
    } else {
      set myData [set_adcDataWidths 1 $slice1_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed $slice0_enable $sample_width0 0 0 $band $ip_type $rf_analyzer]
      set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.ADC_Data_Width01}
      set_property enabled [lindex $myData 2] ${PARAM_VALUE.ADC_Data_Width01}
    }
  } else {
    if {$TileOn} {
      set_property range $mWidth ${PARAM_VALUE.ADC_Data_Width01}
    } else {
      set_property range "8" ${PARAM_VALUE.ADC_Data_Width01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Data_Width01 {PARAM_VALUE.ADC_Data_Width01 MODELPARAM_VALUE.C_ADC_Data_Width01} {
  set val [get_property value ${PARAM_VALUE.ADC_Data_Width01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Data_Width01}
}

proc update_PARAM_VALUE.ADC_OBS_Data_Width01 {PARAM_VALUE.ADC_OBS_Data_Width01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_OBS_Decimation_Mode01 PARAM_VALUE.ADC_Data_Type01 PARAM_VALUE.ADC_OBS_Data_Width00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_OBS01 PARAM_VALUE.mADC_Data_Width01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width01}]
  set samp_rate     [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode01}]
  set sample_width0 [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width00}]
  set mWidth        [get_property value ${PARAM_VALUE.mADC_Data_Width01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ip_type       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]
  set adc_obs       [get_property value ${PARAM_VALUE.ADC_OBS01}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed == 1} {
      set_property range $sample_width0 ${PARAM_VALUE.ADC_OBS_Data_Width01}
      set_property enabled false ${PARAM_VALUE.ADC_OBS_Data_Width01}
    } else {
      if {$adc_obs} {
        set myData [set_adcDataWidths 1 $slice1_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed $slice0_enable $sample_width0 0 0 $band $ip_type $rf_analyzer]
        set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.ADC_OBS_Data_Width01}
        set_property enabled [lindex $myData 2] ${PARAM_VALUE.ADC_OBS_Data_Width01}
      } else {
        set_property enabled false ${PARAM_VALUE.ADC_OBS_Data_Width01}
      }
    }
  } else {
    if {$TileOn} {
      set_property range $mWidth ${PARAM_VALUE.ADC_OBS_Data_Width01}
    } else {
      set_property range "8" ${PARAM_VALUE.ADC_OBS_Data_Width01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_OBS_Data_Width01 {PARAM_VALUE.ADC_OBS_Data_Width01 MODELPARAM_VALUE.C_ADC_OBS_Data_Width01} {
  set val [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_OBS_Data_Width01}
}

# update_PARAM_VALUE.ADC_NCO_Freq01 and update_PARAM_VALUE.ADC_NCO_Phase01
update_group {PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_NCO_Freq00 PARAM_VALUE.ADC_NCO_Phase00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_NCO_Freq01 PARAM_VALUE.mADC_NCO_Phase01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En MODELPARAM_VALUE.C_ADC0_Slices} {PARAM_VALUE.ADC_NCO_Freq01 PARAM_VALUE.ADC_NCO_Phase01} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set ncoFreq       [get_property value ${PARAM_VALUE.ADC_NCO_Freq01}]
  set ncoFreq0      [get_property value ${PARAM_VALUE.ADC_NCO_Freq00}]
  set mNco_freq     [get_property value ${PARAM_VALUE.mADC_NCO_Freq01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ncoPhase      [get_property value ${PARAM_VALUE.ADC_NCO_Phase01}]
  set ncoPhase0     [get_property value ${PARAM_VALUE.ADC_NCO_Phase00}]
  set mPhase        [get_property value ${PARAM_VALUE.mADC_NCO_Phase01}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set_property range "-10.0,10.0" ${PARAM_VALUE.ADC_NCO_Freq01}

  if {$setup == 1} {
    if {$highSpeed} {
      set_property enabled false ${PARAM_VALUE.ADC_NCO_Freq01}
      set_property value $ncoFreq0 ${PARAM_VALUE.ADC_NCO_Freq01}
      set_property enabled false ${PARAM_VALUE.ADC_NCO_Phase01}
      set_property value $ncoPhase0 ${PARAM_VALUE.ADC_NCO_Phase01}      
    } else {
      set nco_frq_values [get_nco_settings 1 $slice1_enable $mixerMode $ncoFreq $slice0_enable 0 $band]
      set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.ADC_NCO_Freq01}
      set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.ADC_NCO_Freq01}
      set nco_phase_values [get_nco_settings 1 $slice1_enable $mixerMode $ncoPhase $slice0_enable 0 $band]
      set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.ADC_NCO_Phase01}
      set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.ADC_NCO_Phase01}
    }
  } else {
    if {$TileOn} {
      set_property value $mNco_freq ${PARAM_VALUE.ADC_NCO_Freq01}
      set_property value $mPhase ${PARAM_VALUE.ADC_NCO_Phase01}
    } else {
      set_property value 0.0 ${PARAM_VALUE.ADC_NCO_Freq01}
      set_property value 0 ${PARAM_VALUE.ADC_NCO_Phase01}
    }
  }
}

# proc update_PARAM_VALUE.ADC_NCO_Freq01 {PARAM_VALUE.ADC_NCO_Freq01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_NCO_Freq00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_NCO_Freq01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
#   set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
#   set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
#   set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
#   set ncoFreq       [get_property value ${PARAM_VALUE.ADC_NCO_Freq01}]
#   set ncoFreq0      [get_property value ${PARAM_VALUE.ADC_NCO_Freq00}]
#   set mNco_freq     [get_property value ${PARAM_VALUE.mADC_NCO_Freq01}]
#   set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
#   set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
#   set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

#   if {$sliceSum == 2} {
#     set highSpeed 1
#   } else {
#     set highSpeed 0
#   }
#   set_property range "-10.0,10.0" ${PARAM_VALUE.ADC_NCO_Freq01}

#   if {$setup == 1} {
#     if {$highSpeed} {
#       set_property enabled false ${PARAM_VALUE.ADC_NCO_Freq01}
#       set_property value $ncoFreq0 ${PARAM_VALUE.ADC_NCO_Freq01}
#     } else {
#       set nco_frq_values [get_nco_settings 1 $slice1_enable $mixerMode $ncoFreq $slice0_enable 0 $band]
#       set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.ADC_NCO_Freq01}
#       set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.ADC_NCO_Freq01}
#     }
#   } else {
#     if {$TileOn} {
#       set_property value $mNco_freq ${PARAM_VALUE.ADC_NCO_Freq01}
#     } else {
#       set_property value 0.0 ${PARAM_VALUE.ADC_NCO_Freq01}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_ADC_NCO_Freq01 {MODELPARAM_VALUE.C_ADC_NCO_Freq01 PARAM_VALUE.ADC_NCO_Freq01} {
  set val [get_property value ${PARAM_VALUE.ADC_NCO_Freq01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_NCO_Freq01}
}

# proc update_PARAM_VALUE.ADC_NCO_Phase01 {PARAM_VALUE.ADC_NCO_Phase01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_NCO_Phase00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_NCO_Phase01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
#   set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
#   set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
#   set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
#   set ncoPhase      [get_property value ${PARAM_VALUE.ADC_NCO_Phase01}]
#   set ncoPhase0     [get_property value ${PARAM_VALUE.ADC_NCO_Phase00}]
#   set mPhase        [get_property value ${PARAM_VALUE.mADC_NCO_Phase01}]
#   set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
#   set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
#   set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

#   if {$sliceSum == 2} {
#     set highSpeed 1
#   } else {
#     set highSpeed 0
#   }

#   if {$setup == 1} {
#     if {$highSpeed} {
#       set_property enabled false ${PARAM_VALUE.ADC_NCO_Phase01}
#       set_property value $ncoPhase0 ${PARAM_VALUE.ADC_NCO_Phase01}
#     } else {
#       set nco_phase_values [get_nco_settings 1 $slice1_enable $mixerMode $ncoPhase $slice0_enable 0 $band]
#       set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.ADC_NCO_Phase01}
#       set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.ADC_NCO_Phase01}
#     }
#   } else {
#     if {$TileOn} {
#       set_property value $mPhase ${PARAM_VALUE.ADC_NCO_Phase01}
#     } else {
#       set_property value 0 ${PARAM_VALUE.ADC_NCO_Phase01}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_ADC_NCO_Phase01 {MODELPARAM_VALUE.C_ADC_NCO_Phase01 PARAM_VALUE.ADC_NCO_Phase01} {
  set val [get_property value ${PARAM_VALUE.ADC_NCO_Phase01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_NCO_Phase01}
}

proc update_PARAM_VALUE.ADC_Neg_Quadrature01 {PARAM_VALUE.ADC_Neg_Quadrature01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Neg_Quadrature00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Neg_Quadrature01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set negQuad       [get_property value ${PARAM_VALUE.ADC_Neg_Quadrature01}]
  set negQuad0      [get_property value ${PARAM_VALUE.ADC_Neg_Quadrature00}]
  set mQuad         [get_property value ${PARAM_VALUE.mADC_Neg_Quadrature01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed} {
      set_property value $negQuad0 ${PARAM_VALUE.ADC_Neg_Quadrature01}
      set_property enabled false ${PARAM_VALUE.ADC_Neg_Quadrature01}
    } else {
      set neg_quad_values [get_neg_quad 1 $slice1_enable $mixerType $mixerMode $negQuad $slice0_enable 0 $band]
      set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.ADC_Neg_Quadrature01}
      set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.ADC_Neg_Quadrature01}
    }
  } else {
    if {$TileOn} {
      set_property value $mQuad ${PARAM_VALUE.ADC_Neg_Quadrature01}
    } else {
      set_property value false ${PARAM_VALUE.ADC_Neg_Quadrature01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Neg_Quadrature01 {MODELPARAM_VALUE.C_ADC_Neg_Quadrature01 PARAM_VALUE.ADC_Neg_Quadrature01} {
  set val [get_property value ${PARAM_VALUE.ADC_Neg_Quadrature01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Neg_Quadrature01}
}

proc update_PARAM_VALUE.ADC_Coarse_Mixer_Freq01 {PARAM_VALUE.ADC_Coarse_Mixer_Freq01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Coarse_Mixer_Freq00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Coarse_Mixer_Freq01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set freq0         [get_property value ${PARAM_VALUE.ADC_Coarse_Mixer_Freq00}]
  set mFreq         [get_property value ${PARAM_VALUE.mADC_Coarse_Mixer_Freq01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed} {
      set_property range_value "$freq0, [get_property range ${PARAM_VALUE.ADC_Coarse_Mixer_Freq00}]" ${PARAM_VALUE.ADC_Coarse_Mixer_Freq01}
      set_property enabled false ${PARAM_VALUE.ADC_Coarse_Mixer_Freq01}
    } else {
      set frq_values [get_coarse_settings 1 $slice1_enable $mixerType $mixerMode $slice0_enable 0 $band $ipType]
      set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.ADC_Coarse_Mixer_Freq01}
      set_property range [lindex $frq_values 0] ${PARAM_VALUE.ADC_Coarse_Mixer_Freq01}
    }
  } else {
    if {$TileOn} {
      set_property range_value "$mFreq, [get_property range ${PARAM_VALUE.mADC_Coarse_Mixer_Freq01}]" ${PARAM_VALUE.ADC_Coarse_Mixer_Freq01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Coarse_Mixer_Freq01 {MODELPARAM_VALUE.C_ADC_Coarse_Mixer_Freq01 PARAM_VALUE.ADC_Coarse_Mixer_Freq01} {
  set val [get_property value ${PARAM_VALUE.ADC_Coarse_Mixer_Freq01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Coarse_Mixer_Freq01}

}

proc update_PARAM_VALUE.ADC_Nyquist01 {PARAM_VALUE.ADC_Nyquist01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Nyquist00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Nyquist01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set nyquist       [get_property value ${PARAM_VALUE.ADC_Nyquist01}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set nyquist0      [get_property value ${PARAM_VALUE.ADC_Nyquist00}]
  set mNyquist      [get_property value ${PARAM_VALUE.mADC_Nyquist01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set dataIn $mixerMode

  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $nyquist0 ${PARAM_VALUE.ADC_Nyquist01}
      set_property enabled false ${PARAM_VALUE.ADC_Nyquist01}
    } else {
      set nyquist_values [get_nyquist 1 $slice1_enable $mixerMode $mixerType $dataIn $slice0_enable $nyquist0 0 0 $band 4]
      set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.ADC_Nyquist01}
      set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.ADC_Nyquist01}
    }
  } else {
    if {$TileOn} {
      set_property range $mNyquist ${PARAM_VALUE.ADC_Nyquist01}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_Nyquist01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Nyquist01 {PARAM_VALUE.ADC_Nyquist01 MODELPARAM_VALUE.C_ADC_Nyquist01} {
  set val [get_property value ${PARAM_VALUE.ADC_Nyquist01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Nyquist01}
}

proc update_PARAM_VALUE.ADC_Bypass_BG_Cal01 {PARAM_VALUE.ADC_Bypass_BG_Cal01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Data_Width01 PARAM_VALUE.ADC_Decimation_Mode01 PARAM_VALUE.ADC_Bypass_BG_Cal00 PARAM_VALUE.mADC_Bypass_BG_Cal01 PARAM_VALUE.ADC224_En PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC0_Slices} {
  set enable        [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set dataWidth     [get_property value ${PARAM_VALUE.ADC_Data_Width01}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode01}]
  set BgCal0        [get_property value ${PARAM_VALUE.ADC_Bypass_BG_Cal00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set mBgCal        [get_property value ${PARAM_VALUE.mADC_Bypass_BG_Cal01}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set enableVal [get_bgCal $enable $mixerMode $dataWidth $decimation $sliceSum]

  if {$setup == 1} {
    if {$sliceSum == 1 || $sliceSum == 2} {
      set_property value $BgCal0 ${PARAM_VALUE.ADC_Bypass_BG_Cal01}
    } else {
      set_property enabled $enableVal ${PARAM_VALUE.ADC_Bypass_BG_Cal01}
      if {!$enableVal} {
        # If property not eenabled set back to false
        set_property value false ${PARAM_VALUE.ADC_Bypass_BG_Cal01}
      }
    }
  } else {
    if {$TileOn} {
      set_property value $mBgCal ${PARAM_VALUE.ADC_Bypass_BG_Cal01}
    } else {
      set_property value false ${PARAM_VALUE.ADC_Bypass_BG_Cal01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Bypass_BG_Cal01 {PARAM_VALUE.ADC_Bypass_BG_Cal01 MODELPARAM_VALUE.C_ADC_Bypass_BG_Cal01} {
  set val [get_property value ${PARAM_VALUE.ADC_Bypass_BG_Cal01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Bypass_BG_Cal01}
}
  
proc update_PARAM_VALUE.ADC_RESERVED_1_01 {PARAM_VALUE.ADC_RESERVED_1_01 PARAM_VALUE.ADC_RESERVED_1_00 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Data_Width01 PARAM_VALUE.ADC_Decimation_Mode01 PARAM_VALUE.mADC_RESERVED_1_01 PARAM_VALUE.ADC224_En PARAM_VALUE.Converter_Setup PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_ADC0_Slices} {
  set enable        [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set dataWidth     [get_property value ${PARAM_VALUE.ADC_Data_Width01}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set mLM           [get_property value ${PARAM_VALUE.mADC_RESERVED_1_01}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  set lm0           [get_property value ${PARAM_VALUE.ADC_RESERVED_1_00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  
  set adc_ll_enable [get_vnc_en_adc_ll $ipType $vnc_enables]
  set enableVal [get_ll $enable $mixerMode $decimation $ipType 0 $adc_ll_enable]

  if {$setup == 1} {
    if {$highSpeed} {
      set_property value $lm0 ${PARAM_VALUE.ADC_RESERVED_1_01}
      set_property enabled false ${PARAM_VALUE.ADC_RESERVED_1_01}
    } else {
      set_property enabled $enableVal ${PARAM_VALUE.ADC_RESERVED_1_01}
      if {!$enableVal} {
        # If property not enabled set back to 0
        set_property value 0 ${PARAM_VALUE.ADC_RESERVED_1_01}
      }
    }
  } else {
    if {$TileOn} {
      set_property value $mLM ${PARAM_VALUE.ADC_RESERVED_1_01}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC_RESERVED_1_01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_RESERVED_1_01 {PARAM_VALUE.ADC_RESERVED_1_01 MODELPARAM_VALUE.C_ADC_RESERVED_1_01} {
  set val [get_property value ${PARAM_VALUE.ADC_RESERVED_1_01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_RESERVED_1_01}
}

proc update_PARAM_VALUE.ADC_TDD_RTS01 {PARAM_VALUE.ADC_TDD_RTS01 PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.mADC_TDD_RTS01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.ADC_TDD_RTS00 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mADC_TDD_RTS01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set tdd0          [get_property value ${PARAM_VALUE.ADC_TDD_RTS00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1} {
    set_property range "0,1" ${PARAM_VALUE.ADC_TDD_RTS01}
  } else {
    set_property range "0" ${PARAM_VALUE.ADC_TDD_RTS01}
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
  
  if {$setup == 1} {
    if {$highSpeed} {
      set_property value $tdd0 ${PARAM_VALUE.ADC_TDD_RTS01}
      set_property enabled false ${PARAM_VALUE.ADC_TDD_RTS01}
    } else {
      if {$mixerMode == 1} {
        set_property value $tdd0 ${PARAM_VALUE.ADC_TDD_RTS01}
        set_property enabled false ${PARAM_VALUE.ADC_TDD_RTS01}
      } else {
        set_property enabled $enableVal ${PARAM_VALUE.ADC_TDD_RTS01}
        if {!$enableVal} {
          set_property value 0 ${PARAM_VALUE.ADC_TDD_RTS01}
        }
      }
    }
  } else {
    if {$TileOn} {
      set_property value $mTDD_RTS ${PARAM_VALUE.ADC_TDD_RTS01}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC_TDD_RTS01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_TDD_RTS01 {PARAM_VALUE.ADC_TDD_RTS01 MODELPARAM_VALUE.C_ADC_TDD_RTS01} {
  set val [get_property value ${PARAM_VALUE.ADC_TDD_RTS01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_TDD_RTS01}
}

proc update_PARAM_VALUE.ADC_OBS01 {PARAM_VALUE.ADC_OBS01 PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.mADC_OBS01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.ADC_OBS00 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set mOBS          [get_property value ${PARAM_VALUE.mADC_OBS01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set obs0          [get_property value ${PARAM_VALUE.ADC_OBS00}]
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
  
  if {$setup == 1} {
    if {$highSpeed} {
      set_property value $obs0 ${PARAM_VALUE.ADC_OBS01}
      set_property enabled false ${PARAM_VALUE.ADC_OBS01}
    } else {
      if {$mixerMode == 1} {
        set_property value $obs0 ${PARAM_VALUE.ADC_OBS01}
        set_property enabled false ${PARAM_VALUE.ADC_OBS01}
      } else {
        set_property enabled $enableVal ${PARAM_VALUE.ADC_OBS01}
        if {!$enableVal} {
          set_property value 0 ${PARAM_VALUE.ADC_OBS01}
        }
      }
    }
  } else {
    if {$TileOn} {
      set_property value $mOBS ${PARAM_VALUE.ADC_OBS01}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC_OBS01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_OBS01 {PARAM_VALUE.ADC_OBS01 MODELPARAM_VALUE.C_ADC_OBS01} {
  set val [get_property value ${PARAM_VALUE.ADC_OBS01}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_OBS01}
}

# ****************************************************

# ************** Slice 2 Tab *************************
proc update_PARAM_VALUE.ADC_Slice02_Enable {PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Slice02_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice2_enable  [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable  [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mEnable        [get_property value ${PARAM_VALUE.mADC_Slice02_Enable}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.ADC224_En}]
  set mixerMode      [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set band           [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$setup == 1} {
  	if {$sliceSum == 1} {
  	  set enable_list [list "false" "false"]
    } elseif {$sliceSum == 2} {
      set enable_list [get_adcEnable 1 $slice2_enable $mixerMode $slice0_enable $band]
    } else {
      set enable_list [get_adcEnable 2 $slice2_enable 0 $slice0_enable $band]
    }
    set_property value [lindex $enable_list 0] ${PARAM_VALUE.ADC_Slice02_Enable}
    set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.ADC_Slice02_Enable}
  } else {
    if {$TileOn} {
      set_property value $mEnable ${PARAM_VALUE.ADC_Slice02_Enable}
    } else {
      set_property value false ${PARAM_VALUE.ADC_Slice02_Enable}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Slice02_Enable {PARAM_VALUE.ADC_Slice02_Enable MODELPARAM_VALUE.C_ADC_Slice02_Enable} {
  set val [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Slice02_Enable}
}

proc update_PARAM_VALUE.ADC_Dither02 {PARAM_VALUE.ADC_Dither02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Dither00 PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.mADC_Dither02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set dither        [get_property value ${PARAM_VALUE.ADC_Dither02}]
  set dither0       [get_property value ${PARAM_VALUE.ADC_Dither00}]
  set mixer0        [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set mDither       [get_property value ${PARAM_VALUE.mADC_Dither02}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    set dither_values [get_dither 2 $slice2_enable $dither $mixer0 $dither0 $highSpeed]
    set_property enabled [lindex $dither_values 1] ${PARAM_VALUE.ADC_Dither02}
    set_property value [lindex $dither_values 0] ${PARAM_VALUE.ADC_Dither02}
  } else {
    if {$TileOn} {
      set_property value $mDither ${PARAM_VALUE.ADC_Dither02}
    } else {
      set_property value true ${PARAM_VALUE.ADC_Dither02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Dither02 {PARAM_VALUE.ADC_Dither02 MODELPARAM_VALUE.C_ADC_Dither02} {
  set val [get_property value ${PARAM_VALUE.ADC_Dither02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Dither02}
}

proc update_PARAM_VALUE.ADC_Data_Type02 {PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Data_Type02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set data0         [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set mixerMode0    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mData         [get_property value ${PARAM_VALUE.mADC_Data_Type02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed} {
      set data_values [get_adcData 1 $slice2_enable $slice0_enable $data0 $mixerMode0 0 0 0 $band]
    } else {
      set data_values [get_adcData 2 $slice2_enable $slice0_enable $data0 $mixerMode0 0 0 0 $band]
   }
    set_property enabled [lindex $data_values 1] ${PARAM_VALUE.ADC_Data_Type02}
    set_property range [lindex $data_values 0] ${PARAM_VALUE.ADC_Data_Type02}
  } else {
    if {$TileOn} {
      set_property range $mData ${PARAM_VALUE.ADC_Data_Type02}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_Data_Type02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Data_Type02 {MODELPARAM_VALUE.C_ADC_Data_Type02 PARAM_VALUE.ADC_Data_Type02} {
  set data_type02 [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set_property value $data_type02 ${MODELPARAM_VALUE.C_ADC_Data_Type02}
}

proc update_PARAM_VALUE.ADC_Decimation_Mode02 {PARAM_VALUE.ADC_Decimation_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Decimation_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Decimation_Mode02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.ADC0_Sampling_Rate} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set decimation0   [get_property value ${PARAM_VALUE.ADC_Decimation_Mode00}]
  set mixerMode2    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set mDecimation   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set sampleRate    [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed} {
      set decim_values [get_adcDecimation 1 $slice2_enable $mixerMode2 $slice0_enable $decimation0 0 0 $band $ipType $sampleRate]
    } else {
      set decim_values [get_adcDecimation 2 $slice2_enable $mixerMode2 $slice0_enable $decimation0 0 0 $band $ipType $sampleRate]
    }
    set_property enabled [lindex $decim_values 1] ${PARAM_VALUE.ADC_Decimation_Mode02}
    set_property range [lindex $decim_values 0] ${PARAM_VALUE.ADC_Decimation_Mode02}
  } else {
    set_property enabled true ${PARAM_VALUE.ADC_Decimation_Mode02}
    if {$TileOn} {
      set_property range $mDecimation ${PARAM_VALUE.ADC_Decimation_Mode02}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_Decimation_Mode02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Decimation_Mode02 {MODELPARAM_VALUE.C_ADC_Decimation_Mode02 PARAM_VALUE.ADC_Decimation_Mode02} {
  set val [get_property value ${PARAM_VALUE.ADC_Decimation_Mode02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Decimation_Mode02}
}

proc update_PARAM_VALUE.ADC_OBS_Decimation_Mode02 {PARAM_VALUE.ADC_OBS_Decimation_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_OBS_Decimation_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_OBS02 PARAM_VALUE.mADC_Decimation_Mode02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.ADC0_Sampling_Rate} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set decimation0   [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}]
  set mixerMode2    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set mDecimation   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set sampleRate    [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set adc_obs       [get_property value ${PARAM_VALUE.ADC_OBS02}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed} {
      set decim_values [get_adcDecimation 1 $slice2_enable $mixerMode2 $slice0_enable $decimation0 0 0 $band $ipType $sampleRate]
    } else {
      set decim_values [get_adcDecimation 2 $slice2_enable $mixerMode2 $slice0_enable $decimation0 0 0 $band $ipType $sampleRate]
    }
    if {$adc_obs} {
      set_property enabled [lindex $decim_values 1] ${PARAM_VALUE.ADC_OBS_Decimation_Mode02}
      set_property range [lindex $decim_values 0] ${PARAM_VALUE.ADC_OBS_Decimation_Mode02}
    } else {
      set_property enabled false ${PARAM_VALUE.ADC_OBS_Decimation_Mode02}
    }
  } else {
    set_property enabled true ${PARAM_VALUE.ADC_OBS_Decimation_Mode02}
    if {$TileOn} {
      set_property range $mDecimation ${PARAM_VALUE.ADC_OBS_Decimation_Mode02}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_OBS_Decimation_Mode02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_OBS_Decimation_Mode02 {MODELPARAM_VALUE.C_ADC_OBS_Decimation_Mode02 PARAM_VALUE.ADC_OBS_Decimation_Mode02} {
  set val [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_OBS_Decimation_Mode02}
}

proc update_PARAM_VALUE.ADC_CalOpt_Mode02 {PARAM_VALUE.ADC_CalOpt_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_CalOpt_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_CalOpt_Mode02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.RESERVED_3 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set chop0         [get_property value ${PARAM_VALUE.ADC_CalOpt_Mode00}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set mCalOpt       [get_property value ${PARAM_VALUE.mADC_CalOpt_Mode02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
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

  if {$setup == 1} {
    if {$highSpeed} {
      set CalOpt_values [get_calOpt 1 $slice2_enable $mixerMode $mixerType $dataIn $slice0_enable $chop0 0 0 $band $ipType $adc_cal_mode_enable]
    } else {
      set CalOpt_values [get_calOpt 2 $slice2_enable $mixerMode $mixerType $dataIn $slice0_enable $chop0 0 0 $band $ipType $adc_cal_mode_enable]
    }
    set_property enabled [lindex $CalOpt_values 1] ${PARAM_VALUE.ADC_CalOpt_Mode02}
    set_property range [lindex $CalOpt_values 0] ${PARAM_VALUE.ADC_CalOpt_Mode02}
  } else {
    if {$TileOn} {
      set_property range $mCalOpt ${PARAM_VALUE.ADC_CalOpt_Mode02}
    } else {
      set_property range "1" ${PARAM_VALUE.ADC_CalOpt_Mode02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_CalOpt_Mode02 {MODELPARAM_VALUE.C_ADC_CalOpt_Mode02 PARAM_VALUE.ADC_CalOpt_Mode02} {
  set CalOpt_mode02 [get_property value ${PARAM_VALUE.ADC_CalOpt_Mode02}]
  set_property value $CalOpt_mode02 ${MODELPARAM_VALUE.C_ADC_CalOpt_Mode02}
}

proc update_PARAM_VALUE.ADC_Mixer_Type02 {PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set mixerType0    [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set mixerMode0    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mMixer        [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed} {
      set mixer_values [get_adcMixerType 1 $slice2_enable $data $slice0_enable $mixerType0 $mixerMode0 0 0 0 $band $ipType]
    } else {
      set mixer_values [get_adcMixerType 2 $slice2_enable $data $slice0_enable $mixerType0 $mixerMode0 0 0 0 $band $ipType]
    }
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.ADC_Mixer_Type02}
    set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.ADC_Mixer_Type02}
  } else {
    if {$TileOn} {
      set_property range $mMixer ${PARAM_VALUE.ADC_Mixer_Type02}
    } else {
      set_property range "3" ${PARAM_VALUE.ADC_Mixer_Type02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Mixer_Type02 {MODELPARAM_VALUE.C_ADC_Mixer_Type02 PARAM_VALUE.ADC_Mixer_Type02} {
  set val [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Mixer_Type02}
}

proc update_PARAM_VALUE.ADC_Mixer_Mode02 {PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Mixer_Mode02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set mixerMode0    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mMixerMode    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed} {
      set mixer_values [get_adcMixerMode 1 $slice2_enable $data $mixerType $slice0_enable $mixerMode0 0 0 $band 2]
    } else {
      set mixer_values [get_adcMixerMode 2 $slice2_enable $data $mixerType $slice0_enable $mixerMode0 0 0 $band 4]
    }
    set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.ADC_Mixer_Mode02}
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.ADC_Mixer_Mode02}
  } else {
    if {$TileOn} {
      set_property range $mMixerMode ${PARAM_VALUE.ADC_Mixer_Mode02}
    } else {
      set_property range "2" ${PARAM_VALUE.ADC_Mixer_Mode02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Mixer_Mode02 {MODELPARAM_VALUE.C_ADC_Mixer_Mode02 PARAM_VALUE.ADC_Mixer_Mode02} {
  set val [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Mixer_Mode02}
}

proc update_PARAM_VALUE.ADC_Data_Width02 {PARAM_VALUE.ADC_Data_Width02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.ADC_Decimation_Mode02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Data_Width00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Data_Width02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.ADC_Data_Width02}]
  set samp_rate     [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode02}]
  set sample_width0 [get_property value ${PARAM_VALUE.ADC_Data_Width00}]
  set mWidth        [get_property value ${PARAM_VALUE.mADC_Data_Width02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ip_type       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed == 1} {
      set myData [set_adcDataWidths 1 $slice2_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed $slice0_enable $sample_width0 0 0 $band $ip_type $rf_analyzer]
    } else {
      set myData [set_adcDataWidths 2 $slice2_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed $slice0_enable $sample_width0 0 0 $band $ip_type $rf_analyzer]
    }
    set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.ADC_Data_Width02}
    set_property enabled [lindex $myData 2] ${PARAM_VALUE.ADC_Data_Width02}
  } else {
    if {$TileOn} {
      set_property range $mWidth ${PARAM_VALUE.ADC_Data_Width02}
    } else {
      set_property range "8" ${PARAM_VALUE.ADC_Data_Width02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Data_Width02 {PARAM_VALUE.ADC_Data_Width02 MODELPARAM_VALUE.C_ADC_Data_Width02} {
  set val [get_property value ${PARAM_VALUE.ADC_Data_Width02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Data_Width02}
}

proc update_PARAM_VALUE.ADC_OBS_Data_Width02 {PARAM_VALUE.ADC_OBS_Data_Width02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.ADC_OBS_Decimation_Mode02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_OBS_Data_Width00 PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_OBS02 PARAM_VALUE.mADC_Data_Width02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width02}]
  set samp_rate     [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode02}]
  set sample_width0 [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width00}]
  set mWidth        [get_property value ${PARAM_VALUE.mADC_Data_Width02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ip_type       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]
  set adc_obs       [get_property value ${PARAM_VALUE.ADC_OBS02}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed == 1} {
      set myData [set_adcDataWidths 1 $slice2_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed $slice0_enable $sample_width0 0 0 $band $ip_type $rf_analyzer]
    } else {
      set myData [set_adcDataWidths 2 $slice2_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed $slice0_enable $sample_width0 0 0 $band $ip_type $rf_analyzer]
    }
    if {$adc_obs} {
      set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.ADC_OBS_Data_Width02}
      set_property enabled [lindex $myData 2] ${PARAM_VALUE.ADC_OBS_Data_Width02}
    } else {
      set_property enabled false ${PARAM_VALUE.ADC_OBS_Data_Width02}
    }
  } else {
    if {$TileOn} {
      set_property range $mWidth ${PARAM_VALUE.ADC_OBS_Data_Width02}
    } else {
      set_property range "8" ${PARAM_VALUE.ADC_OBS_Data_Width02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_OBS_Data_Width02 {PARAM_VALUE.ADC_OBS_Data_Width02 MODELPARAM_VALUE.C_ADC_OBS_Data_Width02} {
  set val [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_OBS_Data_Width02}
}

# update_PARAM_VALUE.ADC_NCO_Freq02 and update_PARAM_VALUE.ADC_NCO_Phase02
update_group {PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.mADC_NCO_Freq02 PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.mADC_NCO_Phase02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En MODELPARAM_VALUE.C_ADC0_Slices} {PARAM_VALUE.ADC_NCO_Freq02 PARAM_VALUE.ADC_NCO_Phase02} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set ncoFreq       [get_property value ${PARAM_VALUE.ADC_NCO_Freq02}]
  set mNco_freq     [get_property value ${PARAM_VALUE.mADC_NCO_Freq02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ncoPhase      [get_property value ${PARAM_VALUE.ADC_NCO_Phase02}]
  set mPhase        [get_property value ${PARAM_VALUE.mADC_NCO_Phase02}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  set_property range "-10.0,10.0" ${PARAM_VALUE.ADC_NCO_Freq02}
  if {$setup == 1} {
    if {$highSpeed} {
      set nco_frq_values [get_nco_settings 1 $slice2_enable $mixerMode $ncoFreq $slice0_enable 0 $band]
      set nco_phase_values [get_nco_settings 1 $slice2_enable $mixerMode $ncoPhase $slice0_enable 0 $band]
    } else {
      set nco_frq_values [get_nco_settings 2 $slice2_enable $mixerMode $ncoFreq $slice0_enable 0 $band]
      set nco_phase_values [get_nco_settings 2 $slice2_enable $mixerMode $ncoPhase $slice0_enable 0 $band]
    }
    set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.ADC_NCO_Freq02}
    set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.ADC_NCO_Freq02}
    set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.ADC_NCO_Phase02}
    set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.ADC_NCO_Phase02}
  } else {
    if {$TileOn} {
      set_property value $mNco_freq ${PARAM_VALUE.ADC_NCO_Freq02}
      set_property value $mPhase ${PARAM_VALUE.ADC_NCO_Phase02}
    } else {
      set_property value 0.0 ${PARAM_VALUE.ADC_NCO_Freq02}
      set_property value 0 ${PARAM_VALUE.ADC_NCO_Phase02}
    }
  }
}

# proc update_PARAM_VALUE.ADC_NCO_Freq02 {PARAM_VALUE.ADC_NCO_Freq02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.mADC_NCO_Freq02 PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
#   set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
#   set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
#   set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
#   set ncoFreq       [get_property value ${PARAM_VALUE.ADC_NCO_Freq02}]
#   set mNco_freq     [get_property value ${PARAM_VALUE.mADC_NCO_Freq02}]
#   set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
#   set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
#   set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

#   if {$sliceSum == 2} {
#     set highSpeed 1
#   } else {
#     set highSpeed 0
#   }

#   if {$setup == 1} {
#     set_property range "-10.0,10.0" ${PARAM_VALUE.ADC_NCO_Freq02}
#     if {$highSpeed} {
#       set nco_frq_values [get_nco_settings 1 $slice2_enable $mixerMode $ncoFreq $slice0_enable 0 $band]
#     } else {
#       set nco_frq_values [get_nco_settings 2 $slice2_enable $mixerMode $ncoFreq $slice0_enable 0 $band]
#     }
#     set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.ADC_NCO_Freq02}
#     set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.ADC_NCO_Freq02}
#   } else {
#     if {$TileOn} {
#       set_property value $mNco_freq ${PARAM_VALUE.ADC_NCO_Freq02}
#     } else {
#       set_property value 0.0 ${PARAM_VALUE.ADC_NCO_Freq02}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_ADC_NCO_Freq02 {MODELPARAM_VALUE.C_ADC_NCO_Freq02 PARAM_VALUE.ADC_NCO_Freq02} {
  set val [get_property value ${PARAM_VALUE.ADC_NCO_Freq02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_NCO_Freq02}
}

# proc update_PARAM_VALUE.ADC_NCO_Phase02 {PARAM_VALUE.ADC_NCO_Phase02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_NCO_Phase02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
#   set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
#   set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
#   set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
#   set ncoPhase      [get_property value ${PARAM_VALUE.ADC_NCO_Phase02}]
#   set mPhase        [get_property value ${PARAM_VALUE.mADC_NCO_Phase02}]
#   set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
#   set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
#   set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

#   if {$sliceSum == 2} {
#     set highSpeed 1
#   } else {
#     set highSpeed 0
#   }

#   if {$setup == 1} {
#     if {$highSpeed} {
#       set nco_phase_values [get_nco_settings 1 $slice2_enable $mixerMode $ncoPhase $slice0_enable 0 $band]
#     } else {
#       set nco_phase_values [get_nco_settings 2 $slice2_enable $mixerMode $ncoPhase $slice0_enable 0 $band]
#     }
#     set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.ADC_NCO_Phase02}
#     set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.ADC_NCO_Phase02}
#   } else {
#     if {$TileOn} {
#       set_property value $mPhase ${PARAM_VALUE.ADC_NCO_Phase02}
#     } else {
#       set_property value 0 ${PARAM_VALUE.ADC_NCO_Phase02}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_ADC_NCO_Phase02 {MODELPARAM_VALUE.C_ADC_NCO_Phase02 PARAM_VALUE.ADC_NCO_Phase02} {
  set val [get_property value ${PARAM_VALUE.ADC_NCO_Phase02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_NCO_Phase02}
}

proc update_PARAM_VALUE.ADC_Neg_Quadrature02 {PARAM_VALUE.ADC_Neg_Quadrature02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Neg_Quadrature02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set negQuad       [get_property value ${PARAM_VALUE.ADC_Neg_Quadrature02}]
  set mQuad         [get_property value ${PARAM_VALUE.mADC_Neg_Quadrature02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed} {
      set neg_quad_values [get_neg_quad 1 $slice2_enable $mixerType $mixerMode $negQuad $slice0_enable 0 $band]
    } else {
      set neg_quad_values [get_neg_quad 2 $slice2_enable $mixerType $mixerMode $negQuad $slice0_enable 0 $band]
    }
    set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.ADC_Neg_Quadrature02}
    set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.ADC_Neg_Quadrature02}
  } else {
    if {$TileOn} {
      set_property value $mQuad ${PARAM_VALUE.ADC_Neg_Quadrature02}
    } else {
      set_property value false ${PARAM_VALUE.ADC_Neg_Quadrature02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Neg_Quadrature02 {MODELPARAM_VALUE.C_ADC_Neg_Quadrature02 PARAM_VALUE.ADC_Neg_Quadrature02} {
  set val [get_property value ${PARAM_VALUE.ADC_Neg_Quadrature02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Neg_Quadrature02}
}

proc update_PARAM_VALUE.ADC_Coarse_Mixer_Freq02 {PARAM_VALUE.ADC_Coarse_Mixer_Freq02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Coarse_Mixer_Freq02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set mFreq         [get_property value ${PARAM_VALUE.mADC_Coarse_Mixer_Freq02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed} {
      set frq_values [get_coarse_settings 1 $slice2_enable $mixerType $mixerMode $slice0_enable 0 $band $ipType]
    } else {
      set frq_values [get_coarse_settings 2 $slice2_enable $mixerType $mixerMode $slice0_enable 0 $band $ipType]
    }
    set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.ADC_Coarse_Mixer_Freq02}
    set_property range [lindex $frq_values 0] ${PARAM_VALUE.ADC_Coarse_Mixer_Freq02}
  } else {
    if {$TileOn} {
      set_property range_value "$mFreq, [get_property range ${PARAM_VALUE.mADC_Coarse_Mixer_Freq02}]" ${PARAM_VALUE.ADC_Coarse_Mixer_Freq02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Coarse_Mixer_Freq02 {MODELPARAM_VALUE.C_ADC_Coarse_Mixer_Freq02 PARAM_VALUE.ADC_Coarse_Mixer_Freq02} {
  set val [get_property value ${PARAM_VALUE.ADC_Coarse_Mixer_Freq02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Coarse_Mixer_Freq02}

}

proc update_PARAM_VALUE.ADC_Nyquist02 {PARAM_VALUE.ADC_Nyquist02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Nyquist00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Nyquist02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set nyquist       [get_property value ${PARAM_VALUE.ADC_Nyquist02}]
  set nyquist0      [get_property value ${PARAM_VALUE.ADC_Nyquist00}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set mNyquist      [get_property value ${PARAM_VALUE.mADC_Nyquist02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set dataIn $mixerMode

  if {$setup == 1} {
    if {$highSpeed} {
      set nyquist_values [get_nyquist 1 $slice2_enable $mixerMode $mixerType $dataIn $slice0_enable $nyquist0 0 0 $band 4]
    } else {
      set nyquist_values [get_nyquist 2 $slice2_enable $mixerMode $mixerType $dataIn $slice0_enable $nyquist0 0 0 $band 4]
    }
    set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.ADC_Nyquist02}
    set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.ADC_Nyquist02}
  } else {
    if {$TileOn} {
      set_property range $mNyquist ${PARAM_VALUE.ADC_Nyquist02}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_Nyquist02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Nyquist02 {PARAM_VALUE.ADC_Nyquist02 MODELPARAM_VALUE.C_ADC_Nyquist02} {
  set val [get_property value ${PARAM_VALUE.ADC_Nyquist02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Nyquist02}
}

proc update_PARAM_VALUE.ADC_Bypass_BG_Cal02 {PARAM_VALUE.ADC_Bypass_BG_Cal02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Data_Width02 PARAM_VALUE.ADC_Decimation_Mode02 PARAM_VALUE.mADC_Bypass_BG_Cal02 PARAM_VALUE.ADC224_En PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC0_Slices} {
  set enable        [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set dataWidth     [get_property value ${PARAM_VALUE.ADC_Data_Width02}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set mBgCal        [get_property value ${PARAM_VALUE.mADC_Bypass_BG_Cal02}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set enableVal [get_bgCal $enable $mixerMode $dataWidth $decimation $sliceSum]

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.ADC_Bypass_BG_Cal02}
    if {!$enableVal} {
      # If property not eenabled set back to false
      set_property value false ${PARAM_VALUE.ADC_Bypass_BG_Cal02}
    }
  } else {
    if {$TileOn} {
      set_property value $mBgCal ${PARAM_VALUE.ADC_Bypass_BG_Cal02}
    } else {
      set_property value false ${PARAM_VALUE.ADC_Bypass_BG_Cal02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Bypass_BG_Cal02 {PARAM_VALUE.ADC_Bypass_BG_Cal02 MODELPARAM_VALUE.C_ADC_Bypass_BG_Cal02} {
  set val [get_property value ${PARAM_VALUE.ADC_Bypass_BG_Cal02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Bypass_BG_Cal02}
}

proc update_PARAM_VALUE.ADC_RESERVED_1_02 {PARAM_VALUE.ADC_RESERVED_1_02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Data_Width02 PARAM_VALUE.ADC_Decimation_Mode02 PARAM_VALUE.mADC_RESERVED_1_02 PARAM_VALUE.ADC224_En PARAM_VALUE.Converter_Setup PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type} {
  set enable        [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set dataWidth     [get_property value ${PARAM_VALUE.ADC_Data_Width02}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set mLM           [get_property value ${PARAM_VALUE.mADC_RESERVED_1_02}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  
  set adc_ll_enable [get_vnc_en_adc_ll $ipType $vnc_enables]
  set enableVal [get_ll $enable $mixerMode $decimation $ipType 0 $adc_ll_enable]

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.ADC_RESERVED_1_02}
    if {!$enableVal} {
      # If property not enabled set back to 0
      set_property value 0 ${PARAM_VALUE.ADC_RESERVED_1_02}
    }
  } else {
    if {$TileOn} {
      set_property value $mLM ${PARAM_VALUE.ADC_RESERVED_1_02}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC_RESERVED_1_02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_RESERVED_1_02 {PARAM_VALUE.ADC_RESERVED_1_02 MODELPARAM_VALUE.C_ADC_RESERVED_1_02} {
  set val [get_property value ${PARAM_VALUE.ADC_RESERVED_1_02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_RESERVED_1_02}
}

proc update_PARAM_VALUE.ADC_TDD_RTS02 {PARAM_VALUE.ADC_TDD_RTS02 PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.mADC_TDD_RTS02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.ADC_TDD_RTS00 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set tdd0          [get_property value ${PARAM_VALUE.ADC_TDD_RTS00}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mADC_TDD_RTS02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1} {
    set_property range "0,1" ${PARAM_VALUE.ADC_TDD_RTS02}
  } else {
    set_property range "0" ${PARAM_VALUE.ADC_TDD_RTS02}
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

  if {$setup == 1} {
    if {$highSpeed && $mixerMode == 1} {
      set_property value $tdd0 ${PARAM_VALUE.ADC_TDD_RTS02}
      set_property enabled false ${PARAM_VALUE.ADC_TDD_RTS02}
    } else {
      set_property enabled $enableVal ${PARAM_VALUE.ADC_TDD_RTS02}
      if {!$enableVal} {
        set_property value 0 ${PARAM_VALUE.ADC_TDD_RTS02}
      }
    }
  } else {
    if {$TileOn} {
      set_property value $mTDD_RTS ${PARAM_VALUE.ADC_TDD_RTS02}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC_TDD_RTS02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_TDD_RTS02 {PARAM_VALUE.ADC_TDD_RTS02 MODELPARAM_VALUE.C_ADC_TDD_RTS02} {
  set val [get_property value ${PARAM_VALUE.ADC_TDD_RTS02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_TDD_RTS02}
}

proc update_PARAM_VALUE.ADC_OBS02 {PARAM_VALUE.ADC_OBS02 PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.mADC_OBS02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.ADC_OBS00 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set obs0          [get_property value ${PARAM_VALUE.ADC_OBS00}]
  set mOBS          [get_property value ${PARAM_VALUE.mADC_OBS02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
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

  if {$setup == 1} {
    if {$highSpeed && $mixerMode == 1} {
      set_property value $obs0 ${PARAM_VALUE.ADC_OBS02}
      set_property enabled false ${PARAM_VALUE.ADC_OBS02}
    } else {
      set_property enabled $enableVal ${PARAM_VALUE.ADC_OBS02}
      if {!$enableVal} {
        set_property value 0 ${PARAM_VALUE.ADC_OBS02}
      }
    }
  } else {
    if {$TileOn} {
      set_property value $mOBS ${PARAM_VALUE.ADC_OBS02}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC_OBS02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_OBS02 {PARAM_VALUE.ADC_OBS02 MODELPARAM_VALUE.C_ADC_OBS02} {
  set val [get_property value ${PARAM_VALUE.ADC_OBS02}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_OBS02}
}

# ****************************************************

# ************** Slice 3 Tab *************************
proc update_PARAM_VALUE.ADC_Slice03_Enable {PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.mADC_Slice03_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set mixerMode2    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set mEnable       [get_property value ${PARAM_VALUE.mADC_Slice03_Enable}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set_property enabled false ${PARAM_VALUE.ADC_Slice03_Enable}
    set_property value $slice2_enable ${PARAM_VALUE.ADC_Slice03_Enable}
  } else {
    if {$setup == 1} {
      set enable_list [get_adcEnable 3 $slice3_enable $mixerMode2 $slice2_enable $band]
      set_property value [lindex $enable_list 0] ${PARAM_VALUE.ADC_Slice03_Enable}
      set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.ADC_Slice03_Enable}
    } else {
      if {$TileOn} {
        set_property value $mEnable ${PARAM_VALUE.ADC_Slice03_Enable}
      } else {
        set_property value false ${PARAM_VALUE.ADC_Slice03_Enable}
      }
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Slice03_Enable {PARAM_VALUE.ADC_Slice03_Enable MODELPARAM_VALUE.C_ADC_Slice03_Enable} {
  set val [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Slice03_Enable}
}

proc update_PARAM_VALUE.ADC_Dither03 {PARAM_VALUE.ADC_Dither03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Dither02 PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.mADC_Dither03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set dither        [get_property value ${PARAM_VALUE.ADC_Dither03}]
  set dither2       [get_property value ${PARAM_VALUE.ADC_Dither02}]
  set mixer2        [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set mDither       [get_property value ${PARAM_VALUE.mADC_Dither03}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    set dither_values [get_dither 3 $slice3_enable $dither $mixer2 $dither2 $highSpeed]
    set_property enabled [lindex $dither_values 1] ${PARAM_VALUE.ADC_Dither03}
    set_property value [lindex $dither_values 0] ${PARAM_VALUE.ADC_Dither03}
  } else {
    if {$TileOn} {
      set_property value $mDither ${PARAM_VALUE.ADC_Dither03}
    } else {
      set_property value true ${PARAM_VALUE.ADC_Dither03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Dither03 {PARAM_VALUE.ADC_Dither03 MODELPARAM_VALUE.C_ADC_Dither03} {
  set val [get_property value ${PARAM_VALUE.ADC_Dither03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Dither03}
}

proc update_PARAM_VALUE.ADC_Data_Type03 {PARAM_VALUE.ADC_Data_Type03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.mADC_Data_Type03 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set data0         [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set mixerMode0    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set data2         [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set mixerMode2    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set mData         [get_property value ${PARAM_VALUE.mADC_Data_Type03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $data2 ${PARAM_VALUE.ADC_Data_Type03}
    } else {
      set data_values [get_adcData 3 $slice3_enable $slice0_enable $data0 $mixerMode0 $slice2_enable $data2 $mixerMode2 $band]
      set_property enabled [lindex $data_values 1] ${PARAM_VALUE.ADC_Data_Type03}
      set_property range [lindex $data_values 0] ${PARAM_VALUE.ADC_Data_Type03}
    }
  } else {
    if {$TileOn} {
      set_property range $mData ${PARAM_VALUE.ADC_Data_Type03}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_Data_Type03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Data_Type03 {MODELPARAM_VALUE.C_ADC_Data_Type03 PARAM_VALUE.ADC_Data_Type03} {
  set data_type03 [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
  set_property value $data_type03 ${MODELPARAM_VALUE.C_ADC_Data_Type03}
}

proc update_PARAM_VALUE.ADC_Decimation_Mode03 {PARAM_VALUE.ADC_Decimation_Mode03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_Decimation_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Decimation_Mode00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Decimation_Mode03 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.ADC0_Sampling_Rate} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set mixerMode3    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set decimation0   [get_property value ${PARAM_VALUE.ADC_Decimation_Mode00}]
  set decimation2   [get_property value ${PARAM_VALUE.ADC_Decimation_Mode02}]
  set mDecimation   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set sampleRate    [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set decim_values [get_adcDecimation 3 $slice3_enable $mixerMode3 $slice0_enable $decimation0 $slice2_enable $decimation2 $band $ipType $sampleRate]

  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $decimation2 ${PARAM_VALUE.ADC_Decimation_Mode03}
    } else {
      set_property enabled [lindex $decim_values 1] ${PARAM_VALUE.ADC_Decimation_Mode03}
      set_property range [lindex $decim_values 0] ${PARAM_VALUE.ADC_Decimation_Mode03}
    }
  } else {
    if {$TileOn} {
      set_property range $mDecimation ${PARAM_VALUE.ADC_Decimation_Mode03}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_Decimation_Mode03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Decimation_Mode03 {MODELPARAM_VALUE.C_ADC_Decimation_Mode03 PARAM_VALUE.ADC_Decimation_Mode03} {
  set val [get_property value ${PARAM_VALUE.ADC_Decimation_Mode03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Decimation_Mode03}
}

proc update_PARAM_VALUE.ADC_OBS_Decimation_Mode03 {PARAM_VALUE.ADC_OBS_Decimation_Mode03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_OBS_Decimation_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_OBS_Decimation_Mode00 PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_OBS03 PARAM_VALUE.mADC_Decimation_Mode03 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices PARAM_VALUE.ADC0_Sampling_Rate} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set mixerMode3    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set decimation0   [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}]
  set decimation2   [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode02}]
  set mDecimation   [get_property value ${PARAM_VALUE.mADC_Decimation_Mode03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set sampleRate    [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set adc_obs       [get_property value ${PARAM_VALUE.ADC_OBS03}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set decim_values [get_adcDecimation 3 $slice3_enable $mixerMode3 $slice0_enable $decimation0 $slice2_enable $decimation2 $band $ipType $sampleRate]

  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $decimation2 ${PARAM_VALUE.ADC_OBS_Decimation_Mode03}
    } else {
      if {$adc_obs} {
        set_property enabled [lindex $decim_values 1] ${PARAM_VALUE.ADC_OBS_Decimation_Mode03}
        set_property range [lindex $decim_values 0] ${PARAM_VALUE.ADC_OBS_Decimation_Mode03}
      } else {
        set_property enabled false ${PARAM_VALUE.ADC_OBS_Decimation_Mode03}
      }
    }
  } else {
    if {$TileOn} {
      set_property range $mDecimation ${PARAM_VALUE.ADC_OBS_Decimation_Mode03}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_OBS_Decimation_Mode03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_OBS_Decimation_Mode03 {MODELPARAM_VALUE.C_ADC_OBS_Decimation_Mode03 PARAM_VALUE.ADC_OBS_Decimation_Mode03} {
  set val [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_OBS_Decimation_Mode03}
}

proc update_PARAM_VALUE.ADC_CalOpt_Mode03 {PARAM_VALUE.ADC_CalOpt_Mode03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_CalOpt_Mode02 PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_Mixer_Type03 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_CalOpt_Mode00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_CalOpt_Mode03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.RESERVED_3 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set chop0         [get_property value ${PARAM_VALUE.ADC_CalOpt_Mode00}]
  set chop2         [get_property value ${PARAM_VALUE.ADC_CalOpt_Mode02}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set mCalOpt       [get_property value ${PARAM_VALUE.mADC_CalOpt_Mode03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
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
  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $chop2 ${PARAM_VALUE.ADC_CalOpt_Mode03}
      set_property enabled false ${PARAM_VALUE.ADC_CalOpt_Mode03}
    } else {
      set CalOpt_values [get_calOpt 3 $slice3_enable $mixerMode $mixerType $dataIn $slice0_enable $chop0 $slice2_enable $chop2 $band $ipType $adc_cal_mode_enable]
      set_property enabled [lindex $CalOpt_values 1] ${PARAM_VALUE.ADC_CalOpt_Mode03}
      set_property range [lindex $CalOpt_values 0] ${PARAM_VALUE.ADC_CalOpt_Mode03}
    }
  } else {
    if {$TileOn} {
      set_property range $mCalOpt ${PARAM_VALUE.ADC_CalOpt_Mode03}
    } else {
      set_property range "1" ${PARAM_VALUE.ADC_CalOpt_Mode03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_CalOpt_Mode03 {MODELPARAM_VALUE.C_ADC_CalOpt_Mode03 PARAM_VALUE.ADC_CalOpt_Mode03} {
  set CalOpt_mode03 [get_property value ${PARAM_VALUE.ADC_CalOpt_Mode03}]
  set_property value $CalOpt_mode03 ${MODELPARAM_VALUE.C_ADC_CalOpt_Mode03}
}

proc update_PARAM_VALUE.ADC_Mixer_Type03 {PARAM_VALUE.ADC_Mixer_Type03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Data_Type03 PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Mixer_Type03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
  set mixerType2    [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set mixerMode2    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set mMixer        [get_property value ${PARAM_VALUE.mADC_Mixer_Type03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $mixerType2 ${PARAM_VALUE.ADC_Mixer_Type03}
    } else {
      set mixer_values [get_adcMixerType 3 $slice3_enable $data $slice0_enable 0 0 $slice2_enable $mixerType2 $mixerMode2 $band $ipType]
      set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.ADC_Mixer_Type03}
      set_property range [lindex $mixer_values 0] ${PARAM_VALUE.ADC_Mixer_Type03}
    }
  } else {
    if {$TileOn} {
      set_property range $mMixer ${PARAM_VALUE.ADC_Mixer_Type03}
    } else {
      set_property range "3" ${PARAM_VALUE.ADC_Mixer_Type03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Mixer_Type03 {MODELPARAM_VALUE.C_ADC_Mixer_Type03 PARAM_VALUE.ADC_Mixer_Type03} {
  set val [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Mixer_Type03}
}

proc update_PARAM_VALUE.ADC_Mixer_Mode03 {PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Data_Type03 PARAM_VALUE.ADC_Mixer_Type03 PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Mixer_Mode03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set mixerMode2    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set mixerMode0    [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mMixerMode    [get_property value ${PARAM_VALUE.mADC_Mixer_Mode03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $mixerMode2 ${PARAM_VALUE.ADC_Mixer_Mode03}
    } else {
      set mixer_values [get_adcMixerMode 3 $slice3_enable $data $mixerType $slice0_enable $mixerMode0 $slice2_enable $mixerMode2 $band 4]
      set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.ADC_Mixer_Mode03}
      set_property range [lindex $mixer_values 0] ${PARAM_VALUE.ADC_Mixer_Mode03}
    }
  } else {
    if {$TileOn} {
      set_property range $mMixerMode ${PARAM_VALUE.ADC_Mixer_Mode03}
    } else {
      set_property range "2" ${PARAM_VALUE.ADC_Mixer_Mode03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Mixer_Mode03 {MODELPARAM_VALUE.C_ADC_Mixer_Mode03 PARAM_VALUE.ADC_Mixer_Mode03} {
  set val [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Mixer_Mode03}
}

proc update_PARAM_VALUE.ADC_Data_Width03 {PARAM_VALUE.ADC_Data_Width03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_Decimation_Mode03 PARAM_VALUE.ADC_Data_Type03 PARAM_VALUE.ADC_Data_Width02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Data_Width00 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Data_Width03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.ADC_Data_Width03}]
  set samp_rate     [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode03}]
  set sample_width0 [get_property value ${PARAM_VALUE.ADC_Data_Width00}]
  set sample_width2 [get_property value ${PARAM_VALUE.ADC_Data_Width02}]
  set mWidth        [get_property value ${PARAM_VALUE.mADC_Data_Width03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ip_type       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed == 1} {
      set_property range $sample_width2 ${PARAM_VALUE.ADC_Data_Width03}
      set_property enabled false ${PARAM_VALUE.ADC_Data_Width03}
    } else {
      set myData [set_adcDataWidths 3 $slice3_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed $slice0_enable $sample_width0 $slice2_enable $sample_width2 $band $ip_type $rf_analyzer]
      set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.ADC_Data_Width03}
      set_property enabled [lindex $myData 2] ${PARAM_VALUE.ADC_Data_Width03}
    }
  } else {
    if {$TileOn} {
      set_property range $mWidth ${PARAM_VALUE.ADC_Data_Width03}
    } else {
      set_property range "8" ${PARAM_VALUE.ADC_Data_Width03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Data_Width03 {PARAM_VALUE.ADC_Data_Width03 MODELPARAM_VALUE.C_ADC_Data_Width03} {
  set val [get_property value ${PARAM_VALUE.ADC_Data_Width03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Data_Width03}
}

proc update_PARAM_VALUE.ADC_OBS_Data_Width03 {PARAM_VALUE.ADC_OBS_Data_Width03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_OBS_Decimation_Mode03 PARAM_VALUE.ADC_Data_Type03 PARAM_VALUE.ADC_OBS_Data_Width02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_OBS_Data_Width00 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_OBS03 PARAM_VALUE.mADC_Data_Width03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width03}]
  set samp_rate     [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode03}]
  set sample_width0 [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width00}]
  set sample_width2 [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width02}]
  set mWidth        [get_property value ${PARAM_VALUE.mADC_Data_Width03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ip_type       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]
  set adc_obs       [get_property value ${PARAM_VALUE.ADC_OBS03}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  if {$setup == 1} {
    if {$highSpeed == 1} {
      set_property range $sample_width2 ${PARAM_VALUE.ADC_OBS_Data_Width03}
      set_property enabled false ${PARAM_VALUE.ADC_OBS_Data_Width03}
    } else {
      if {$adc_obs} {
        set myData [set_adcDataWidths 3 $slice3_enable $samp_rate $sample_width $mixerMode $decimation $data $highSpeed $slice0_enable $sample_width0 $slice2_enable $sample_width2 $band $ip_type $rf_analyzer]
        set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.ADC_OBS_Data_Width03}
        set_property enabled [lindex $myData 2] ${PARAM_VALUE.ADC_OBS_Data_Width03}
      } else {
        set_property enabled false ${PARAM_VALUE.ADC_OBS_Data_Width03}
      }
    }
  } else {
    if {$TileOn} {
      set_property range $mWidth ${PARAM_VALUE.ADC_OBS_Data_Width03}
    } else {
      set_property range "8" ${PARAM_VALUE.ADC_OBS_Data_Width03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_OBS_Data_Width03 {PARAM_VALUE.ADC_OBS_Data_Width03 MODELPARAM_VALUE.C_ADC_OBS_Data_Width03} {
  set val [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_OBS_Data_Width03}
}

# update_PARAM_VALUE.ADC_NCO_Freq03 and update_PARAM_VALUE.ADC_NCO_Phase03
update_group {PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_NCO_Freq02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_NCO_Phase02 PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_NCO_Freq03 PARAM_VALUE.mADC_NCO_Phase03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En MODELPARAM_VALUE.C_ADC0_Slices} {PARAM_VALUE.ADC_NCO_Freq03 PARAM_VALUE.ADC_NCO_Phase03} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set ncoFreq       [get_property value ${PARAM_VALUE.ADC_NCO_Freq03}]
  set ncoFreq2      [get_property value ${PARAM_VALUE.ADC_NCO_Freq02}]
  set mNco_freq     [get_property value ${PARAM_VALUE.mADC_NCO_Freq03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ncoPhase      [get_property value ${PARAM_VALUE.ADC_NCO_Phase03}]
  set ncoPhase2     [get_property value ${PARAM_VALUE.ADC_NCO_Phase02}]
  set mPhase        [get_property value ${PARAM_VALUE.mADC_NCO_Phase03}]  

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }

  set_property range "-10.0,10.0" ${PARAM_VALUE.ADC_NCO_Freq03}
  if {$setup == 1} {
    if {$highSpeed} {
      set_property enabled false ${PARAM_VALUE.ADC_NCO_Freq03}
      set_property value $ncoFreq2 ${PARAM_VALUE.ADC_NCO_Freq03}
      set_property enabled false ${PARAM_VALUE.ADC_NCO_Phase03}
      set_property value $ncoPhase2 ${PARAM_VALUE.ADC_NCO_Phase03}      
    } else {
      set nco_frq_values [get_nco_settings 3 $slice3_enable $mixerMode $ncoFreq $slice0_enable $slice2_enable $band]
      set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.ADC_NCO_Freq03}
      set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.ADC_NCO_Freq03}
      set nco_phase_values [get_nco_settings 3 $slice3_enable $mixerMode $ncoPhase $slice0_enable $slice2_enable $band]
      set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.ADC_NCO_Phase03}
      set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.ADC_NCO_Phase03}      
    }
  } else {
    if {$TileOn} {
      set_property value $mNco_freq ${PARAM_VALUE.ADC_NCO_Freq03}
      set_property value $mPhase ${PARAM_VALUE.ADC_NCO_Phase03}
    } else {
      set_property value 0.0 ${PARAM_VALUE.ADC_NCO_Freq03}
      set_property value 0 ${PARAM_VALUE.ADC_NCO_Phase03}
    }
  }
}

# proc update_PARAM_VALUE.ADC_NCO_Freq03 {PARAM_VALUE.ADC_NCO_Freq03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_NCO_Freq02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_NCO_Freq03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
#   set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
#   set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
#   set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
#   set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
#   set ncoFreq       [get_property value ${PARAM_VALUE.ADC_NCO_Freq03}]
#   set ncoFreq2      [get_property value ${PARAM_VALUE.ADC_NCO_Freq02}]
#   set mNco_freq     [get_property value ${PARAM_VALUE.mADC_NCO_Freq03}]
#   set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
#   set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
#   set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

#   if {$sliceSum == 2} {
#     set highSpeed 1
#   } else {
#     set highSpeed 0
#   }

#   set_property range "-10.0,10.0" ${PARAM_VALUE.ADC_NCO_Freq03}
#   if {$setup == 1} {
#     if {$highSpeed} {
#       set_property enabled false ${PARAM_VALUE.ADC_NCO_Freq03}
#       set_property value $ncoFreq2 ${PARAM_VALUE.ADC_NCO_Freq03}
#     } else {
#       set nco_frq_values [get_nco_settings 3 $slice3_enable $mixerMode $ncoFreq $slice0_enable $slice2_enable $band]
#       set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.ADC_NCO_Freq03}
#       set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.ADC_NCO_Freq03}
#     }
#   } else {
#     if {$TileOn} {
#       set_property value $mNco_freq ${PARAM_VALUE.ADC_NCO_Freq03}
#     } else {
#       set_property value 0.0 ${PARAM_VALUE.ADC_NCO_Freq03}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_ADC_NCO_Freq03 {MODELPARAM_VALUE.C_ADC_NCO_Freq03 PARAM_VALUE.ADC_NCO_Freq03} {
  set val [get_property value ${PARAM_VALUE.ADC_NCO_Freq03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_NCO_Freq03}
}

# proc update_PARAM_VALUE.ADC_NCO_Phase03 {PARAM_VALUE.ADC_NCO_Phase03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_NCO_Phase02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_NCO_Phase03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
#   set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
#   set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
#   set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
#   set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
#   set ncoPhase      [get_property value ${PARAM_VALUE.ADC_NCO_Phase03}]
#   set ncoPhase2     [get_property value ${PARAM_VALUE.ADC_NCO_Phase02}]
#   set mPhase        [get_property value ${PARAM_VALUE.mADC_NCO_Phase03}]
#   set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
#   set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
#   set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

#   if {$sliceSum == 2} {
#     set highSpeed 1
#   } else {
#     set highSpeed 0
#   }
#   if {$setup == 1} {
#     if {$highSpeed} {
#       set_property enabled false ${PARAM_VALUE.ADC_NCO_Phase03}
#       set_property value $ncoPhase2 ${PARAM_VALUE.ADC_NCO_Phase03}
#     } else {
#       set nco_phase_values [get_nco_settings 3 $slice3_enable $mixerMode $ncoPhase $slice0_enable $slice2_enable $band]
#       set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.ADC_NCO_Phase03}
#       set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.ADC_NCO_Phase03}
#     }
#   } else {
#     if {$TileOn} {
#       set_property value $mPhase ${PARAM_VALUE.ADC_NCO_Phase03}
#     } else {
#       set_property value 0 ${PARAM_VALUE.ADC_NCO_Phase03}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_ADC_NCO_Phase03 {MODELPARAM_VALUE.C_ADC_NCO_Phase03 PARAM_VALUE.ADC_NCO_Phase03} {
  set val [get_property value ${PARAM_VALUE.ADC_NCO_Phase03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_NCO_Phase03}
}

proc update_PARAM_VALUE.ADC_Neg_Quadrature03 {PARAM_VALUE.ADC_Neg_Quadrature03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Type03 PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_Neg_Quadrature02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Neg_Quadrature03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set negQuad       [get_property value ${PARAM_VALUE.ADC_Neg_Quadrature03}]
  set negQuad2      [get_property value ${PARAM_VALUE.ADC_Neg_Quadrature02}]
  set mQuad         [get_property value ${PARAM_VALUE.mADC_Neg_Quadrature03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$setup == 1} {
    if {$highSpeed} {
      set_property value $negQuad2 ${PARAM_VALUE.ADC_Neg_Quadrature03}
      set_property enabled false ${PARAM_VALUE.ADC_Neg_Quadrature03}
    } else {
      set neg_quad_values [get_neg_quad 3 $slice3_enable $mixerType $mixerMode $negQuad $slice0_enable $slice2_enable $band]
      set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.ADC_Neg_Quadrature03}
      set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.ADC_Neg_Quadrature03}
    }
  } else {
    if {$TileOn} {
      set_property value $mQuad ${PARAM_VALUE.ADC_Neg_Quadrature03}
    } else {
      set_property value false ${PARAM_VALUE.ADC_Neg_Quadrature03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Neg_Quadrature03 {MODELPARAM_VALUE.C_ADC_Neg_Quadrature03 PARAM_VALUE.ADC_Neg_Quadrature03} {
  set val [get_property value ${PARAM_VALUE.ADC_Neg_Quadrature03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Neg_Quadrature03}
}

proc update_PARAM_VALUE.ADC_Coarse_Mixer_Freq03 {PARAM_VALUE.ADC_Coarse_Mixer_Freq03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Type03 PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_Coarse_Mixer_Freq02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.mADC_Coarse_Mixer_Freq03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set freq2         [get_property value ${PARAM_VALUE.ADC_Coarse_Mixer_Freq02}]
  set mFreq         [get_property value ${PARAM_VALUE.mADC_Coarse_Mixer_Freq03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$setup == 1} {
    if {$highSpeed} {
      set_property range_value "$freq2, [get_property range ${PARAM_VALUE.ADC_Coarse_Mixer_Freq02}]" ${PARAM_VALUE.ADC_Coarse_Mixer_Freq03}
      set_property enabled false ${PARAM_VALUE.ADC_Coarse_Mixer_Freq03}
    } else {
      set frq_values [get_coarse_settings 3 $slice3_enable $mixerType $mixerMode $slice0_enable $slice2_enable $band $ipType]
      set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.ADC_Coarse_Mixer_Freq03}
      set_property range [lindex $frq_values 0] ${PARAM_VALUE.ADC_Coarse_Mixer_Freq03}
    }
  } else {
    if {$TileOn} {
      set_property range_value "$mFreq, [get_property range ${PARAM_VALUE.mADC_Coarse_Mixer_Freq03}]" ${PARAM_VALUE.ADC_Coarse_Mixer_Freq03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Coarse_Mixer_Freq03 {MODELPARAM_VALUE.C_ADC_Coarse_Mixer_Freq03 PARAM_VALUE.ADC_Coarse_Mixer_Freq03} {
  set val [get_property value ${PARAM_VALUE.ADC_Coarse_Mixer_Freq03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Coarse_Mixer_Freq03}

}

proc update_PARAM_VALUE.ADC_Nyquist03 {PARAM_VALUE.ADC_Nyquist03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_Mixer_Type03 PARAM_VALUE.ADC_Nyquist02 PARAM_VALUE.ADC_Nyquist00 PARAM_VALUE.mADC_Nyquist03 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set nyquist       [get_property value ${PARAM_VALUE.ADC_Nyquist03}]
  set nyquist0      [get_property value ${PARAM_VALUE.ADC_Nyquist00}]
  set nyquist2      [get_property value ${PARAM_VALUE.ADC_Nyquist02}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set mNyquist      [get_property value ${PARAM_VALUE.mADC_Nyquist03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set band          [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  set dataIn $mixerMode
  if {$setup == 1} {
    if {$highSpeed} {
      set_property range $nyquist2 ${PARAM_VALUE.ADC_Nyquist03}
      set_property enabled false ${PARAM_VALUE.ADC_Nyquist03}
    } else {
      set nyquist_values [get_nyquist 3 $slice3_enable $mixerMode $mixerType $dataIn $slice0_enable $nyquist0 $slice2_enable $nyquist2 $band 4]
      set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.ADC_Nyquist03}
      set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.ADC_Nyquist03}
    }
  } else {
    if {$TileOn} {
      set_property range $mNyquist ${PARAM_VALUE.ADC_Nyquist03}
    } else {
      set_property range "0" ${PARAM_VALUE.ADC_Nyquist03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Nyquist03 {PARAM_VALUE.ADC_Nyquist03 MODELPARAM_VALUE.C_ADC_Nyquist03} {
  set val [get_property value ${PARAM_VALUE.ADC_Nyquist03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Nyquist03}
}

proc update_PARAM_VALUE.ADC_Bypass_BG_Cal03 {PARAM_VALUE.ADC_Bypass_BG_Cal03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_Data_Width03 PARAM_VALUE.ADC_Decimation_Mode03 PARAM_VALUE.ADC_Bypass_BG_Cal02 PARAM_VALUE.mADC_Bypass_BG_Cal03 PARAM_VALUE.ADC224_En PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC0_Slices} {
  set enable        [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set dataWidth     [get_property value ${PARAM_VALUE.ADC_Data_Width03}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode03}]
  set BgCal2        [get_property value ${PARAM_VALUE.ADC_Bypass_BG_Cal02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set mBgCal        [get_property value ${PARAM_VALUE.mADC_Bypass_BG_Cal03}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set enableVal [get_bgCal $enable $mixerMode $dataWidth $decimation $sliceSum]

  if {$setup == 1} {
    if {$sliceSum == 1 || $sliceSum == 2} {
      set_property value $BgCal2 ${PARAM_VALUE.ADC_Bypass_BG_Cal03}
    } else {
      set_property enabled $enableVal ${PARAM_VALUE.ADC_Bypass_BG_Cal03}
      if {!$enableVal} {
        # If property not eenabled set back to false
        set_property value false ${PARAM_VALUE.ADC_Bypass_BG_Cal03}
      }
    }
  } else {
    if {$TileOn} {
      set_property value $mBgCal ${PARAM_VALUE.ADC_Bypass_BG_Cal03}
    } else {
      set_property value false ${PARAM_VALUE.ADC_Bypass_BG_Cal03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_Bypass_BG_Cal03 {PARAM_VALUE.ADC_Bypass_BG_Cal03 MODELPARAM_VALUE.C_ADC_Bypass_BG_Cal03} {
  set val [get_property value ${PARAM_VALUE.ADC_Bypass_BG_Cal03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Bypass_BG_Cal03}
}

proc update_PARAM_VALUE.ADC_RESERVED_1_03 {PARAM_VALUE.ADC_RESERVED_1_03 PARAM_VALUE.ADC_RESERVED_1_02 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_Data_Width03 PARAM_VALUE.ADC_Decimation_Mode03 PARAM_VALUE.mADC_RESERVED_1_03 PARAM_VALUE.ADC224_En PARAM_VALUE.Converter_Setup PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_ADC0_Slices} {
  set enable        [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set dataWidth     [get_property value ${PARAM_VALUE.ADC_Data_Width03}]
  set decimation    [get_property value ${PARAM_VALUE.ADC_Decimation_Mode03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set mLM           [get_property value ${PARAM_VALUE.mADC_RESERVED_1_03}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  set lm2           [get_property value ${PARAM_VALUE.ADC_RESERVED_1_02}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  
  set adc_ll_enable [get_vnc_en_adc_ll $ipType $vnc_enables]
  set enableVal [get_ll $enable $mixerMode $decimation $ipType 0 $adc_ll_enable]

  if {$setup == 1} {
    if {$highSpeed} {
      set_property value $lm2 ${PARAM_VALUE.ADC_RESERVED_1_03}
      set_property enabled false ${PARAM_VALUE.ADC_RESERVED_1_03}
    } else {
      set_property enabled $enableVal ${PARAM_VALUE.ADC_RESERVED_1_03}
      if {!$enableVal} {
        # If property not enabled set back to 0
        set_property value 0 ${PARAM_VALUE.ADC_RESERVED_1_03}
      }
    }
  } else {
    if {$TileOn} {
      set_property value $mLM ${PARAM_VALUE.ADC_RESERVED_1_03}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC_RESERVED_1_03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_RESERVED_1_03 {PARAM_VALUE.ADC_RESERVED_1_03 MODELPARAM_VALUE.C_ADC_RESERVED_1_03} {
  set val [get_property value ${PARAM_VALUE.ADC_RESERVED_1_03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_RESERVED_1_03}
}

proc update_PARAM_VALUE.ADC_TDD_RTS03 {PARAM_VALUE.ADC_TDD_RTS03 PARAM_VALUE.ADC_Mixer_Type03 PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.mADC_TDD_RTS03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.ADC_TDD_RTS00 PARAM_VALUE.ADC_TDD_RTS02 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mADC_TDD_RTS03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set tdd0          [get_property value ${PARAM_VALUE.ADC_TDD_RTS00}]
  set tdd2          [get_property value ${PARAM_VALUE.ADC_TDD_RTS02}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1} {
    set_property range "0,1" ${PARAM_VALUE.ADC_TDD_RTS03}
  } else {
    set_property range "0" ${PARAM_VALUE.ADC_TDD_RTS03}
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
  
  if {$setup == 1} {
    if {$highSpeed} {
      if {$mixerMode == 1} {
        set_property value $tdd0 ${PARAM_VALUE.ADC_TDD_RTS03}
      } else {
        set_property value $tdd2 ${PARAM_VALUE.ADC_TDD_RTS03}
      }
      set_property enabled false ${PARAM_VALUE.ADC_TDD_RTS03}
    } else {
      if {$mixerMode == 1} {
        set_property value $tdd2 ${PARAM_VALUE.ADC_TDD_RTS03}
        set_property enabled false ${PARAM_VALUE.ADC_TDD_RTS03}
      } else {
        set_property enabled $enableVal ${PARAM_VALUE.ADC_TDD_RTS03}
        if {!$enableVal} {
          set_property value 0 ${PARAM_VALUE.ADC_TDD_RTS03}
        }
      }
    }
  } else {
    if {$TileOn} {
      set_property value $mTDD_RTS ${PARAM_VALUE.ADC_TDD_RTS03}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC_TDD_RTS03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_TDD_RTS03 {PARAM_VALUE.ADC_TDD_RTS03 MODELPARAM_VALUE.C_ADC_TDD_RTS03} {
  set val [get_property value ${PARAM_VALUE.ADC_TDD_RTS03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_TDD_RTS03}
}

proc update_PARAM_VALUE.ADC_OBS03 {PARAM_VALUE.ADC_OBS03 PARAM_VALUE.ADC_Mixer_Type03 PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.mADC_OBS03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PARAM_VALUE.ADC_OBS00 PARAM_VALUE.ADC_OBS02 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set mixerMode     [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set mOBS          [get_property value ${PARAM_VALUE.mADC_OBS03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.ADC224_En}]
  set obs0          [get_property value ${PARAM_VALUE.ADC_OBS00}]
  set obs2          [get_property value ${PARAM_VALUE.ADC_OBS02}]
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
  
  if {$setup == 1} {
    if {$highSpeed} {
      if {$mixerMode == 1} {
        set_property value $obs0 ${PARAM_VALUE.ADC_OBS03}
      } else {
        set_property value $obs2 ${PARAM_VALUE.ADC_OBS03}
      }
      set_property enabled false ${PARAM_VALUE.ADC_OBS03}
    } else {
      if {$mixerMode == 1} {
        set_property value $obs2 ${PARAM_VALUE.ADC_OBS03}
        set_property enabled false ${PARAM_VALUE.ADC_OBS03}
      } else {
        set_property enabled $enableVal ${PARAM_VALUE.ADC_OBS03}
        if {!$enableVal} {
          set_property value 0 ${PARAM_VALUE.ADC_OBS03}
        }
      }
    }
  } else {
    if {$TileOn} {
      set_property value $mOBS ${PARAM_VALUE.ADC_OBS03}
    } else {
      set_property value 0 ${PARAM_VALUE.ADC_OBS03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_ADC_OBS03 {PARAM_VALUE.ADC_OBS03 MODELPARAM_VALUE.C_ADC_OBS03} {
  set val [get_property value ${PARAM_VALUE.ADC_OBS03}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_OBS03}
}

#------------------------ End of Slice 3 -------------------------------


proc update_MODELPARAM_VALUE.C_ADC00_Dig_Port {MODELPARAM_VALUE.C_ADC00_Dig_Port PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.ADC_Data_Type00 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set digPort [printADCaxis 0 $mixerType $data $sliceSum]
  set_property value $digPort ${MODELPARAM_VALUE.C_ADC00_Dig_Port}
}

proc update_MODELPARAM_VALUE.C_ADC01_Dig_Port {MODELPARAM_VALUE.C_ADC01_Dig_Port PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Data_Type01 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set digPort [printADCaxis 1 $mixerType $data $sliceSum]
  set_property value $digPort ${MODELPARAM_VALUE.C_ADC01_Dig_Port}
}

proc update_MODELPARAM_VALUE.C_ADC02_Dig_Port {MODELPARAM_VALUE.C_ADC02_Dig_Port PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Data_Type02 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set digPort [printADCaxis 2 $mixerType $data $sliceSum]
  set_property value $digPort ${MODELPARAM_VALUE.C_ADC02_Dig_Port}
}

proc update_MODELPARAM_VALUE.C_ADC03_Dig_Port {MODELPARAM_VALUE.C_ADC03_Dig_Port PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Type03 PARAM_VALUE.ADC_Data_Type03 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixerType     [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set data          [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  set digPort [printADCaxis 3 $mixerType $data $sliceSum]
  set_property value $digPort ${MODELPARAM_VALUE.C_ADC03_Dig_Port}
}
# ****************************************************


# --------------------------------------------------------------------------------
# ---------------------- Validate procs for Tile 0 -------------------------------
# --------------------------------------------------------------------------------
proc validate_PARAM_VALUE.ADC0_Fabric_Freq {PARAM_VALUE.ADC0_Fabric_Freq PARAM_VALUE.ADC0_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En} {
  set tile_enabled [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set freq [get_property value ${PARAM_VALUE.ADC0_Fabric_Freq}]

  if {$tile_enabled == 1 && $freq == 0.0} {
    set_property errmsg "Invalid configuration. Current settings do not generate the same AXI4-Stream clock frequency for all converters in tile" ${PARAM_VALUE.ADC0_Fabric_Freq}
  }
  return true
}

proc validate_PARAM_VALUE.ADC0_Band {PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Slice02_Enable} {
  set band           [get_property value ${PARAM_VALUE.ADC0_Band}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]

  if {$band != 0 } {
    set result [validate_band $band $slice0_enabled $slice2_enabled]
    if {$result == 1} {
      set_property errmsg "Selected Multiband Mode requires slice 0 to be enabled" ${PARAM_VALUE.ADC0_Band}
    } elseif {$result == 2} {
      set_property errmsg "Selected Multiband Mode requires slice 2 to be enabled" ${PARAM_VALUE.ADC0_Band}
    } elseif {$result == 3} {
      set_property errmsg "Selected Multiband Mode requires slice 0 and 2 to be enabled" ${PARAM_VALUE.ADC0_Band}
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Slice00_Enable {PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC1_Clock_Dist PARAM_VALUE.ADC2_Clock_Dist PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC1_Clock_Dist PROJECT_PARAM.DEVICE} {
  set enabled    [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set dist1      [get_property value ${PARAM_VALUE.ADC1_Clock_Dist}]
  set dist2      [get_property value ${PARAM_VALUE.ADC2_Clock_Dist}]
  set dist3      [get_property value ${PARAM_VALUE.DAC0_Clock_Dist}]
  set dist4      [get_property value ${PARAM_VALUE.DAC1_Clock_Dist}]
  set device ${PROJECT_PARAM.DEVICE}
  set bond       [get_clockBond 0 $device]

  if {$bond == 0} {
    if {$dist1 == 0 && $dist2 == 0 && $dist3 == 0 && $dist4 == 0 && $enabled} {
      set_property errmsg "Invalid configuration. Another tile must distribute a clock that can be used by ADC0." ${PARAM_VALUE.ADC_Slice00_Enable}
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Mixer_Mode00 {PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mixer1         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set mixer2         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set data0          [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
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
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.ADC_Mixer_Mode00}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.ADC_Mixer_Mode00}
      }
    } else {
      set result [validate_adc_mixer_modes $mixer0 $data0 $slice1_enabled $mixer1]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.ADC_Mixer_Mode00}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.ADC_Mixer_Mode00}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Mixer_Type00 {PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set mixer1         [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set mixer2         [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set data0          [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set band           [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$band == 0 || $band == 2} {
    if {$slice0_enabled} {
      if {$highSpeed == 1} {
        # Remember this is a 4G part so we are using slices 0 and 2 as the ADC pair.
        set result [validate_adc_mixer_types $mixer0 $data0 $slice2_enabled $mixer2]
        if {$result == 0} {
          set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Type." ${PARAM_VALUE.ADC_Mixer_Type00}
        }
      } else {
        set result [validate_adc_mixer_types $mixer0 $data0 $slice1_enabled $mixer1]
        if {$result == 0} {
          set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Type." ${PARAM_VALUE.ADC_Mixer_Type00}
        }
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_OBS_Decimation_Mode00 {PARAM_VALUE.ADC_OBS_Decimation_Mode00 PARAM_VALUE.ADC0_OBS_Fabric_Freq PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC_OBS00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En} {
  set tile_enabled [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set freq [get_property value ${PARAM_VALUE.ADC0_OBS_Fabric_Freq}]
  set obs  [get_property value ${PARAM_VALUE.ADC_OBS00}]

  if {$tile_enabled == 1 && $freq == 0.0 && $obs} {
    set_property errmsg "Invalid configuration. Current settings do not generate the same AXI4-Stream clock frequency for all converters in tile" ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Slice01_Enable {PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC1_Clock_Dist PARAM_VALUE.ADC2_Clock_Dist PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC1_Clock_Dist PROJECT_PARAM.DEVICE} {
  set enabled    [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set dist1      [get_property value ${PARAM_VALUE.ADC1_Clock_Dist}]
  set dist2      [get_property value ${PARAM_VALUE.ADC2_Clock_Dist}]
  set dist3      [get_property value ${PARAM_VALUE.DAC0_Clock_Dist}]
  set dist4      [get_property value ${PARAM_VALUE.DAC1_Clock_Dist}]
  set device ${PROJECT_PARAM.DEVICE}
  set bond       [get_clockBond 0 $device]

  if {$bond == 0} {
    if {$dist1 == 0 && $dist2 == 0 && $dist3 == 0 && $dist4 == 0 && $enabled} {
      set_property errmsg "Invalid configuration. Another tile must distribute a clock that can be used by ADC0." ${PARAM_VALUE.ADC_Slice01_Enable}
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Mixer_Mode01 {PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Data_Type01 PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mixer1         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set data1          [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set band           [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed == 0} {
    set result [validate_adc_mixer_modes $mixer1 $data1 $slice0_enabled $mixer0]
    if {$band == 0 || $band == 2} {
      if {$slice1_enabled} {
        if {$result == 0} {
          set_property errmsg "Invalid configuration. Converter 0 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.ADC_Mixer_Mode01}
        } elseif {$result == 1} {
          set_property errmsg "Invalid configuration. Converter 0 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.ADC_Mixer_Mode01}
        } elseif {$result == 2} {
          set_property errmsg "Invalid configuration. Mixer Modes do not match." ${PARAM_VALUE.ADC_Mixer_Mode01}
        }
      }
    } else {
      if {$result == 2} {
          set_property errmsg "Invalid configuration. Mixer Modes do not match." ${PARAM_VALUE.ADC_Mixer_Mode01}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Mixer_Type01 {PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Data_Type01 PARAM_VALUE.ADC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set mixer1         [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set data1          [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set band           [get_property value ${PARAM_VALUE.ADC0_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed == 0} {
    if {$band == 0 || $band == 2} {
      if {$slice1_enabled} {
        set result [validate_adc_mixer_types $mixer1 $data1 $slice0_enabled $mixer0]
        if {$result == 0} {
          set_property errmsg "Invalid configuration. Converter 0 must be enabled to use selected Mixer Type." ${PARAM_VALUE.ADC_Mixer_Type01}
        }
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Data_Type01 {PARAM_VALUE.ADC_Mixer_Mode01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Data_Type01 PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer1         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode01}]
  set mixer0         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set slice1_enabled [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set data0          [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set data1          [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$highSpeed == 0 && $slice1_enabled} {
    if {$mixer1 == 2 && $data1 == 1 && ($data0 != 1 || $mixer0 != 2)} {
      set_property errmsg "Invalid configuration. Converter 0 must have digital output data set to I/Q." ${PARAM_VALUE.ADC_Data_Type01}
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_OBS_Decimation_Mode01 {PARAM_VALUE.ADC_OBS_Decimation_Mode01 PARAM_VALUE.ADC0_OBS_Fabric_Freq PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC_OBS01 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En} {
  set tile_enabled [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set freq [get_property value ${PARAM_VALUE.ADC0_OBS_Fabric_Freq}]
  set obs  [get_property value ${PARAM_VALUE.ADC_OBS01}]

  if {$tile_enabled == 1 && $freq == 0.0 && $obs} {
    set_property errmsg "Invalid configuration. Current settings do not generate the same AXI4-Stream clock frequency for all converters in tile" ${PARAM_VALUE.ADC_OBS_Decimation_Mode01}
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Slice02_Enable {PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC1_Clock_Dist PARAM_VALUE.ADC2_Clock_Dist PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC1_Clock_Dist PROJECT_PARAM.DEVICE} {
  set enabled    [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set dist1      [get_property value ${PARAM_VALUE.ADC1_Clock_Dist}]
  set dist2      [get_property value ${PARAM_VALUE.ADC2_Clock_Dist}]
  set dist3      [get_property value ${PARAM_VALUE.DAC0_Clock_Dist}]
  set dist4      [get_property value ${PARAM_VALUE.DAC1_Clock_Dist}]
  set device ${PROJECT_PARAM.DEVICE}
  set bond       [get_clockBond 0 $device]

  if {$bond == 0} {
    if {$dist1 == 0 && $dist2 == 0 && $dist3 == 0 && $dist4 == 0 && $enabled} {
      set_property errmsg "Invalid configuration. Another tile must distribute a clock that can be used by ADC0." ${PARAM_VALUE.ADC_Slice02_Enable}
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Mixer_Mode02 {PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set mixer2         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set mixer3         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set data2          [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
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
        set_property errmsg "Invalid configuration. Converter 01 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.ADC_Mixer_Mode02}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 01 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.ADC_Mixer_Mode02}
      } elseif {$result == 2} {
        set_property errmsg "Invalid configuration. Mixer Modes do not match." ${PARAM_VALUE.ADC_Mixer_Mode02}
      }
    } else {
      set result [validate_adc_mixer_modes $mixer2 $data2 $slice3_enabled $mixer3]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 3 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.ADC_Mixer_Mode02}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 3 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.ADC_Mixer_Mode02}
      } elseif {$result == 2} {
        set_property errmsg "Invalid configuration. Mixer Modes do not match." ${PARAM_VALUE.ADC_Mixer_Mode02}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Mixer_Type02 {PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.ADC_Mixer_Type03 PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set mixer2         [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set mixer3         [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set data2          [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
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
        set_property errmsg "Invalid configuration. Converter 00 must be enabled to use selected Mixer Type." ${PARAM_VALUE.ADC_Mixer_Type02}
      }
    } else {
      set result [validate_adc_mixer_types $mixer2 $data2 $slice3_enabled $mixer3]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 3 must be enabled to use selected Mixer Type." ${PARAM_VALUE.ADC_Mixer_Type02}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Data_Type02 {PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC_Mixer_Mode00 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice2_enabled [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set mixer2         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set mixer0         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode00}]
  set data2          [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set data0          [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$slice2_enabled && $highSpeed == 1} {
    if {$mixer2 == 2 && $data2 == 1 && ($data0 != 1 || $mixer0 != 2)} {
      set_property errmsg "Invalid configuration. Converter 01 must set digital output data to I/Q." ${PARAM_VALUE.ADC_Data_Type02}
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_OBS_Decimation_Mode02 {PARAM_VALUE.ADC_OBS_Decimation_Mode02 PARAM_VALUE.ADC0_OBS_Fabric_Freq PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC_OBS02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En} {
  set tile_enabled [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set freq [get_property value ${PARAM_VALUE.ADC0_OBS_Fabric_Freq}]
  set obs  [get_property value ${PARAM_VALUE.ADC_OBS02}]

  if {$tile_enabled == 1 && $freq == 0.0 && $obs} {
    set_property errmsg "Invalid configuration. Current settings do not generate the same AXI4-Stream clock frequency for all converters in tile" ${PARAM_VALUE.ADC_OBS_Decimation_Mode02}
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Slice03_Enable {PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC1_Clock_Dist PARAM_VALUE.ADC2_Clock_Dist PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC1_Clock_Dist PROJECT_PARAM.DEVICE} {
  set enabled    [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set dist1      [get_property value ${PARAM_VALUE.ADC1_Clock_Dist}]
  set dist2      [get_property value ${PARAM_VALUE.ADC2_Clock_Dist}]
  set dist3      [get_property value ${PARAM_VALUE.DAC0_Clock_Dist}]
  set dist4      [get_property value ${PARAM_VALUE.DAC1_Clock_Dist}]
  set device ${PROJECT_PARAM.DEVICE}
  set bond       [get_clockBond 0 $device]

  if {$bond == 0} {
    if {$dist1 == 0 && $dist2 == 0 && $dist3 == 0 && $dist4 == 0 && $enabled} {
      set_property errmsg "Invalid configuration. Another tile must distribute a clock that can be used by ADC0." ${PARAM_VALUE.ADC_Slice03_Enable}
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Mixer_Mode03 {PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_Mixer_Type03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Data_Type03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer2         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set mixer3         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set slice2_enabled [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set data3          [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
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
        set_property errmsg "Invalid configuration. Converter 2 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.ADC_Mixer_Mode03}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 2 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.ADC_Mixer_Mode03}
      } elseif {$result == 2} {
        set_property errmsg "Invalid configuration. Mixer Modes do not match." ${PARAM_VALUE.ADC_Mixer_Mode03}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Mixer_Type03 {PARAM_VALUE.ADC_Mixer_Type03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Data_Type03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer2         [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set mixer3         [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set slice2_enabled [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set data3          [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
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
        set_property errmsg "Invalid configuration. Converter 2 must be enabled to use selected Mixer Type." ${PARAM_VALUE.ADC_Mixer_Type03}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_Data_Type03 {PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Data_Type03 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.ADC_Mixer_Mode03 PARAM_VALUE.ADC_Mixer_Mode02 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice3_enabled [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set mixer3         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode03}]
  set mixer2         [get_property value ${PARAM_VALUE.ADC_Mixer_Mode02}]
  set data3          [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
  set data2          [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum == 1 || $sliceSum == 2} {
    set highSpeed 1
  } else {
    set highSpeed 0
  }
  if {$slice3_enabled && $highSpeed == 0} {
    if {$mixer3 == 2 && $data3 == 1 && ($data2 != 1 || $mixer2 != 2)} {
      set_property errmsg "Invalid configuration. Converter 2 must set digital output data to I/Q." ${PARAM_VALUE.ADC_Data_Type03}
    }
  }
  return true
}

proc validate_PARAM_VALUE.ADC_OBS_Decimation_Mode03 {PARAM_VALUE.ADC_OBS_Decimation_Mode03 PARAM_VALUE.ADC0_OBS_Fabric_Freq PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC_OBS03 PARAM_VALUE.Converter_Setup PARAM_VALUE.ADC224_En} {
  set tile_enabled [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set freq [get_property value ${PARAM_VALUE.ADC0_OBS_Fabric_Freq}]
  set obs  [get_property value ${PARAM_VALUE.ADC_OBS03}]

  if {$tile_enabled == 1 && $freq == 0.0 && $obs} {
    set_property errmsg "Invalid configuration. Current settings do not generate the same AXI4-Stream clock frequency for all converters in tile" ${PARAM_VALUE.ADC_OBS_Decimation_Mode03}
  }
  return true
}

proc update_adc00_aclk {PARAM_VALUE.ADC_Data_Width00 PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC_Decimation_Mode00 PARAM_VALUE.ADC_Slice00_Enable PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width [get_property value ${PARAM_VALUE.ADC_Data_Width00}]
  set samp_rate [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set data_type [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set decimation [get_property value ${PARAM_VALUE.ADC_Decimation_Mode00}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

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

proc update_adc00_obs_aclk {PARAM_VALUE.ADC_OBS_Data_Width00 PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Data_Type00 PARAM_VALUE.ADC_OBS_Decimation_Mode00 PARAM_VALUE.ADC_Slice00_Enable PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width00}]
  set samp_rate [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set data_type [get_property value ${PARAM_VALUE.ADC_Data_Type00}]
  set decimation [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode00}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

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

proc update_adc01_aclk {PARAM_VALUE.ADC_Data_Width01 PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Data_Type01 PARAM_VALUE.ADC_Decimation_Mode01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice_enabled  [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.ADC_Data_Width01}]
  set samp_rate      [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set decimation     [get_property value ${PARAM_VALUE.ADC_Decimation_Mode01}]
  set band           [get_property value ${PARAM_VALUE.ADC0_Band}]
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

proc update_adc01_obs_aclk {PARAM_VALUE.ADC_OBS_Data_Width01 PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Data_Type01 PARAM_VALUE.ADC_OBS_Decimation_Mode01 PARAM_VALUE.ADC_Slice01_Enable PARAM_VALUE.ADC_Slice00_Enable PARAM_VALUE.ADC0_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice_enabled  [get_property value ${PARAM_VALUE.ADC_Slice01_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width01}]
  set samp_rate      [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.ADC_Data_Type01}]
  set decimation     [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode01}]
  set band           [get_property value ${PARAM_VALUE.ADC0_Band}]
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

proc update_adc02_aclk {PARAM_VALUE.ADC_Data_Width02 PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.ADC_Decimation_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_Slice00_Enable PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice_enabled  [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.ADC_Data_Width02}]
  set samp_rate      [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set band           [get_property value ${PARAM_VALUE.ADC0_Band}]
  set decimation     [get_property value ${PARAM_VALUE.ADC_Decimation_Mode02}]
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
    if {$slice_enabled || (($band == 1 && $slice0_enabled && $highSpeed) || ($band == 4 && $slice0_enabled))} {
      set freq [get_fabric_clk_freq 0 $samp_rate $data_type $sample_width $decimation $highSpeed 0]
      return "Required AXI4-Stream clock: $freq MHz"
    } else {
      return ""
    }
  }
}

proc update_adc02_obs_aclk {PARAM_VALUE.ADC_OBS_Data_Width02 PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Data_Type02 PARAM_VALUE.ADC_OBS_Decimation_Mode02 PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_Slice00_Enable PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice_enabled  [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width02}]
  set samp_rate      [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.ADC_Data_Type02}]
  set band           [get_property value ${PARAM_VALUE.ADC0_Band}]
  set decimation     [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode02}]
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
    if {$slice_enabled || (($band == 1 && $slice0_enabled && $highSpeed) || ($band == 4 && $slice0_enabled))} {
      set freq [get_fabric_clk_freq 0 $samp_rate $data_type $sample_width $decimation $highSpeed 0]
      return "Required AXI4-Stream clock: $freq MHz"
    } else {
      return ""
    }
  }
}

proc update_adc03_aclk {PARAM_VALUE.ADC_Data_Width03 PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Data_Type03 PARAM_VALUE.ADC_Decimation_Mode03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_Slice00_Enable PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice_enabled  [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.ADC_Data_Width03}]
  set samp_rate      [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
  set band           [get_property value ${PARAM_VALUE.ADC0_Band}]
  set decimation     [get_property value ${PARAM_VALUE.ADC_Decimation_Mode03}]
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

proc update_adc03_obs_aclk {PARAM_VALUE.ADC_OBS_Data_Width03 PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC_Data_Type03 PARAM_VALUE.ADC_OBS_Decimation_Mode03 PARAM_VALUE.ADC_Slice03_Enable PARAM_VALUE.ADC_Slice02_Enable PARAM_VALUE.ADC0_Band PARAM_VALUE.ADC_Slice00_Enable PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_ADC0_Slices} {
  set slice_enabled  [get_property value ${PARAM_VALUE.ADC_Slice03_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.ADC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.ADC_Slice02_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.ADC_OBS_Data_Width03}]
  set samp_rate      [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.ADC_Data_Type03}]
  set band           [get_property value ${PARAM_VALUE.ADC0_Band}]
  set decimation     [get_property value ${PARAM_VALUE.ADC_OBS_Decimation_Mode03}]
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

proc refclk0_warning {PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC0_Refclk_Freq PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC0_Refclk_Div MODELPARAM_VALUE.C_ADC0_FBDIV PROJECT_PARAM.DEVICE} {
  set tile_enabled [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set pll_enable   [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]
  set samp_rate    [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set refclk       [get_property value ${PARAM_VALUE.ADC0_Refclk_Freq}]
  set refclkDiv    [get_property value ${PARAM_VALUE.ADC0_Refclk_Div}]
  set fbdiv        [get_property value ${MODELPARAM_VALUE.C_ADC0_FBDIV}]

  set pllIn [expr {($refclk*1.0)/$refclkDiv}]

  if {$tile_enabled && $pll_enable && ($pllIn < 102.40625 || $pllIn > 615.0)} {
    return "ADC0 Warning: Current PLL reference clock may have negative impact on phase noise performance"
  } elseif {$tile_enabled && $pll_enable && ($fbdiv < 13 || $fbdiv > 128)} {
    return "ADC0 Warning: Current Feedback Divider (N) is outsiderecommended range of 13-128"
  } else {
    return ""
  }
}

proc pllRefClk0 {PARAM_VALUE.ADC0_Refclk_Freq PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC0_Refclk_Div PROJECT_PARAM.DEVICE} {
  set tile_enabled [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set pll_enable   [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]
  set refclk       [get_property value ${PARAM_VALUE.ADC0_Refclk_Freq}]
  set refclkDiv    [get_property value ${PARAM_VALUE.ADC0_Refclk_Div}]

  set pllIn [expr {($refclk*1.0)/$refclkDiv}]

  if {$tile_enabled && $pll_enable} {
    return "$pllIn"
  } else {
    return "-"
  }
}

proc pllRefClkDiv0 {PARAM_VALUE.ADC0_Refclk_Div} {
  set refclkDiv    [get_property value ${PARAM_VALUE.ADC0_Refclk_Div}]
  return "$refclkDiv"
}
