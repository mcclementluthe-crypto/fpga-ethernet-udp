source_ipfile "xgui/helper_procs.tcl"

# --------------------------------------------------------------------------------
# ----------------------- Update procs for Tile 4 --------------------------------
# --------------------------------------------------------------------------------

proc update_PARAM_VALUE.DAC0_Enable {PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Enable PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup} {
  set slice0 [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice1 [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice2 [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice3 [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]

  set tile_active [set_active_ADC_slice $slice0 $slice1 $slice2 $slice3]

  if {$tile_active == 0} {
    set_property value 0 ${PARAM_VALUE.DAC0_Enable}
  } else {
    set_property value 1 ${PARAM_VALUE.DAC0_Enable}
  }
}

proc update_MODELPARAM_VALUE.C_DAC0_Enable {PARAM_VALUE.DAC0_Enable MODELPARAM_VALUE.C_DAC0_Enable} {
  set tile4_Enable [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set_property value $tile4_Enable ${MODELPARAM_VALUE.C_DAC0_Enable}
}

proc update_PARAM_VALUE.DAC0_PLL_Enable {PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC0_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_PLL_Enable PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type} {
  set tile4_Enable [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set mPLL         [get_property value ${PARAM_VALUE.mDAC_PLL_Enable}]
  set TileOn       [get_property value ${PARAM_VALUE.DAC228_En}]
  set setup        [get_property value ${PARAM_VALUE.Converter_Setup}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sampRate     [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]

  if {$setup == 1} {
    if {$tile4_Enable == 0} {
      set_property enabled false ${PARAM_VALUE.DAC0_PLL_Enable}
      set_property value   false ${PARAM_VALUE.DAC0_PLL_Enable}
    } else {
      if {$sampRate >= 6.90 && $sampRate < 7.860} {
        set_property enabled false ${PARAM_VALUE.DAC0_PLL_Enable}
        set_property value   false ${PARAM_VALUE.DAC0_PLL_Enable}
      } else {
        set_property enabled true ${PARAM_VALUE.DAC0_PLL_Enable}
      }
    }
  } else {
    if {$TileOn} {
      set_property enabled true ${PARAM_VALUE.DAC0_PLL_Enable}
      set_property value $mPLL ${PARAM_VALUE.DAC0_PLL_Enable}
    } else {
      set_property enabled false ${PARAM_VALUE.DAC0_PLL_Enable}
      set_property value   false ${PARAM_VALUE.DAC0_PLL_Enable}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC0_PLL_Enable {PARAM_VALUE.DAC0_PLL_Enable MODELPARAM_VALUE.C_DAC0_PLL_Enable} {
  set val [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_PLL_Enable}
}

proc update_PARAM_VALUE.DAC0_Sampling_Rate {PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC0_Enable PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RESERVED_3 PROJECT_PARAM.SPEEDGRADE PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 MODELPARAM_VALUE.C_ADC3_Slices} {
  set dac0_Enable  [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set mRate        [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set TileOn       [get_property value ${PARAM_VALUE.DAC228_En}]
  set setup        [get_property value ${PARAM_VALUE.Converter_Setup}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band         [get_property value ${PARAM_VALUE.DAC0_Band}]
  set vnc_enables  [get_property value ${MODELPARAM_VALUE.C_RESERVED_3}]
  set adc3_slices  [get_property value ${MODELPARAM_VALUE.C_ADC3_Slices}]
  set speedgrade  ${PROJECT_PARAM.SPEEDGRADE}
  set dataModeDict [get_metaparam_value "dac0_mode"]
  set rate_limit_off [get_vnc_disable_max_checks $ipType $vnc_enables]

  if {$dac0_Enable == 0} {
    set_property enabled false ${PARAM_VALUE.DAC0_Sampling_Rate}
  } else {
    set_property enabled true ${PARAM_VALUE.DAC0_Sampling_Rate}
  }

  set dataMode    [get_cmnMode $dataModeDict $band]
  set sampleRange [get_dacSamplingRate $ipType $speedgrade $dataMode $rate_limit_off $adc3_slices]
  if {$setup == 1} {
    set_property range $sampleRange ${PARAM_VALUE.DAC0_Sampling_Rate}
  } else {
    if {$TileOn} {
      set_property value $mRate ${PARAM_VALUE.DAC0_Sampling_Rate}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC0_Sampling_Rate {PARAM_VALUE.DAC0_Sampling_Rate MODELPARAM_VALUE.C_DAC0_Sampling_Rate} {
  set val [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_Sampling_Rate}
}

proc update_MODELPARAM_VALUE.C_DAC0_Fs_Max {MODELPARAM_VALUE.C_DAC0_Fs_Max MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.SPEEDGRADE PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 MODELPARAM_VALUE.C_RESERVED_3 MODELPARAM_VALUE.C_ADC3_Slices} {
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band         [get_property value ${PARAM_VALUE.DAC0_Band}]
  set vnc_enables  [get_property value ${MODELPARAM_VALUE.C_RESERVED_3}]
  set adc3_slices  [get_property value ${MODELPARAM_VALUE.C_ADC3_Slices}]
  set speedgrade   ${PROJECT_PARAM.SPEEDGRADE}
  set dataModeDict [get_metaparam_value "dac0_mode"]
  set rate_limit_off [get_vnc_disable_max_checks $ipType $vnc_enables]

  set dataMode    [get_cmnMode $dataModeDict $band]
  set maxFs       [get_maxFs $ipType $speedgrade $dataMode $rate_limit_off $adc3_slices]
  set_property value $maxFs ${MODELPARAM_VALUE.C_DAC0_Fs_Max}
}

proc update_PARAM_VALUE.DAC0_Refclk_Freq {PARAM_VALUE.DAC0_Refclk_Freq PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC0_Refclk_Div PARAM_VALUE.mDAC_PLL_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Refclk_Freq PROJECT_PARAM.ARCHITECTURE PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_Sampling_Rate MODELPARAM_VALUE.C_IP_Type} {
  set dac0_Enable [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set refclk      [get_property value ${PARAM_VALUE.DAC0_Refclk_Freq}]
  set samp_rate   [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set pll_en      [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
  set setup       [get_property value ${PARAM_VALUE.Converter_Setup}]
  set mrefclk     [get_property value ${PARAM_VALUE.mDAC_Refclk_Freq}]
  set TileOn      [get_property value ${PARAM_VALUE.DAC228_En}]
  set refclkDiv   [get_property value ${PARAM_VALUE.DAC0_Refclk_Div}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$dac0_Enable == 0} {
    set_property enabled false ${PARAM_VALUE.DAC0_Refclk_Freq}
  } else {
    set_property enabled true ${PARAM_VALUE.DAC0_Refclk_Freq}
  }

  if {$setup == 1} {
    set refclk_values [calculate_refclk_freq2 $samp_rate $pll_en $refclkDiv $ipType 1]
    # I need to remove the ',' to allow the use of lindex later in the code
    set myList [regsub -all "," $refclk_values " "]
    #send_dbg_msg 1 "Removed commas: $myList"

    # This will cause the refclk freq to default to div 8 when available
    set default_val [expr {(double($samp_rate)*1000)/16}]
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

    set_property range_value "[lindex $myList $position], $refclk_values" ${PARAM_VALUE.DAC0_Refclk_Freq}
  } else {
    if {$TileOn} {
      set_property range $mrefclk ${PARAM_VALUE.DAC0_Refclk_Freq}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC0_Refclk_Freq {PARAM_VALUE.DAC0_Refclk_Freq MODELPARAM_VALUE.C_DAC0_Refclk_Freq} {
  set val [get_property value ${PARAM_VALUE.DAC0_Refclk_Freq}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_Refclk_Freq}
}

proc update_PARAM_VALUE.DAC0_Outclk_Freq {PARAM_VALUE.DAC0_Outclk_Freq PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC0_Fabric_Freq PARAM_VALUE.VNC_Testing PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Outclk_Freq PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.SPEEDGRADE} {
  set dac0_enable    [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set outclk_freq    [get_property value ${PARAM_VALUE.DAC0_Outclk_Freq}]
  set samp_rate      [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set fabricClk_freq [get_property value ${PARAM_VALUE.DAC0_Fabric_Freq}]
  set isVnC          [get_property value ${PARAM_VALUE.VNC_Testing}]
  set moutclk_freq   [get_property value ${PARAM_VALUE.mDAC_Outclk_Freq}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set dataModeDict   [get_metaparam_value "dac0_mode"]
  set dataMode       [get_cmnMode $dataModeDict $band]
  set speedgrade     ${PROJECT_PARAM.SPEEDGRADE}
  set device         ${PROJECT_PARAM.DEVICE}
  set is4G [get_is_4G $device]

  if {$dac0_enable == 0} {
    set_property enabled false ${PARAM_VALUE.DAC0_Outclk_Freq}
  } else {
    set_property enabled true ${PARAM_VALUE.DAC0_Outclk_Freq}
  }

  if {$setup == 1} {
    set freq_values [get_valid_fabricclk_freq $samp_rate 1 $is4G $ipType $speedgrade $isVnC $dataMode]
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

    set_property range_value "[lindex $myList $position], $freq_values" ${PARAM_VALUE.DAC0_Outclk_Freq}
  } else {
    if {$TileOn} {
      set_property range $moutclk_freq ${PARAM_VALUE.DAC0_Outclk_Freq}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC0_Outclk_Freq {PARAM_VALUE.DAC0_Outclk_Freq MODELPARAM_VALUE.C_DAC0_Outclk_Freq} {
  set val [get_property value ${PARAM_VALUE.DAC0_Outclk_Freq}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_Outclk_Freq}
}

update_group {PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC0_Clock_Source PARAM_VALUE.DAC0_Refclk_Freq MODELPARAM_VALUE.C_IP_Type} {MODELPARAM_VALUE.C_DAC0_Outdiv MODELPARAM_VALUE.C_DAC0_Vco} {
  set samp_rate [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set pll_en    [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
  set clkSrc    [get_property value ${PARAM_VALUE.DAC0_Clock_Source}]
  set refclk    [get_property value ${PARAM_VALUE.DAC0_Refclk_Freq}]
  set clkDist   [get_metaparam_value "clkDist"]
  set ipType    [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$pll_en || $ipType < 2} {
    set pllratelist_info [calc_pll_rate_list $samp_rate $ipType 1]
    set outdiv [lindex $pllratelist_info 1]
    set vco    [lindex $pllratelist_info 0]
    # send_dbg_msg 1 "Are these my DAC0_Outdiv values: $outdiv"

    set_property value [lindex $outdiv 0] ${MODELPARAM_VALUE.C_DAC0_Outdiv}
    set_property value [lindex $vco 0] ${MODELPARAM_VALUE.C_DAC0_Vco}
  } else {
    set div [get_adcPllDiv 0 $refclk $clkSrc $clkDist]
    set_property value $div ${MODELPARAM_VALUE.C_DAC0_Outdiv}
  }
}
# proc update_PARAM_VALUE.DAC0_Outdiv { PARAM_VALUE.DAC0_Outdiv PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_Sampling_Rate PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type} {
#   set samp_rate [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
#   set pll_en    [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
#   set ipType    [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

#   if {$pll_en} {
#     set pllratelist_info [calc_pll_rate_list $samp_rate $ipType 1]
#     set outdiv [lindex $pllratelist_info 1]
#     # send_dbg_msg 1 "Are these my DAC0_Outdiv values: $outdiv"

#     set_property value [lindex $outdiv 0] ${PARAM_VALUE.DAC0_Outdiv}
#   }
# }

#proc update_MODELPARAM_VALUE.C_DAC0_Outdiv {PARAM_VALUE.DAC0_Outdiv MODELPARAM_VALUE.C_DAC0_Outdiv} {
#  set val [get_property value ${PARAM_VALUE.DAC0_Outdiv}]
#  set_property value $val ${MODELPARAM_VALUE.C_DAC0_Outdiv}
#}

# proc update_MODELPARAM_VALUE.C_DAC0_Vco {MODELPARAM_VALUE.C_DAC0_Vco PARAM_VALUE.DAC0_Outdiv PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC0_Sampling_Rate PROJECT_PARAM.ARCHITECTURE MODELPARAM_VALUE.C_IP_Type} {
#   set outdiv    [get_property value ${PARAM_VALUE.DAC0_Outdiv}]
#   set samp_rate [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
#   set pll_en    [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
#   set ipType    [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

#   if {$pll_en} {
#     set pllratelist_info [calc_pll_rate_list $samp_rate $ipType 1]
#     set vco [lindex $pllratelist_info 0]
#     # send_dbg_msg 1 "Are these my Vco values: $vco"

#     set_property value [lindex $vco 0] ${MODELPARAM_VALUE.C_DAC0_Vco}
#   }
# }

proc update_MODELPARAM_VALUE.C_DAC0_FBDIV {MODELPARAM_VALUE.C_DAC0_FBDIV PARAM_VALUE.DAC0_Sampling_Rate MODELPARAM_VALUE.C_DAC0_Outdiv PARAM_VALUE.DAC0_Refclk_Freq PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC0_Refclk_Div PROJECT_PARAM.ARCHITECTURE} {
  set samp_rate [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set outdiv    [get_property value ${MODELPARAM_VALUE.C_DAC0_Outdiv}]
  set refclk    [get_property value ${PARAM_VALUE.DAC0_Refclk_Freq}]
  set pll_en    [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
  set refclkDiv [get_property value ${PARAM_VALUE.DAC0_Refclk_Div}]

  if {$pll_en} {
    set fbdiv [expr {round(($refclkDiv*$samp_rate*$outdiv*1000)/$refclk)}]
    # send_dbg_msg 1 "Is  this my FBDIV value: $fbdiv"
    set_property value $fbdiv ${MODELPARAM_VALUE.C_DAC0_FBDIV}
  }
}

proc update_PARAM_VALUE.DAC0_Fabric_Freq {PARAM_VALUE.DAC0_Fabric_Freq PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Data_Width00 PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC_Interpolation_Mode00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Data_Width01 PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.DAC_Interpolation_Mode01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Data_Width02 PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC_Interpolation_Mode02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Data_Width03 PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.DAC_Interpolation_Mode03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 PARAM_VALUE.mDAC_Fabric_Freq PARAM_VALUE.mDAC_Enable PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Data_Width00 PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Interpolation_Mode00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Data_Width01 PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.mDAC_Interpolation_Mode01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Data_Width02 PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Interpolation_Mode02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Data_Width03 PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Interpolation_Mode03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.DAC0_Band PROJECT_PARAM.DEVICE} {
  set DAC0_Enable [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set samp_rate   [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set band        [get_property value ${PARAM_VALUE.DAC0_Band}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode0   [get_property value ${PARAM_VALUE.DAC_Mode00}]
  set dataMode1   [get_property value ${PARAM_VALUE.DAC_Mode01}]
  set dataMode2   [get_property value ${PARAM_VALUE.DAC_Mode02}]
  set dataMode3   [get_property value ${PARAM_VALUE.DAC_Mode03}]

  # ----------------- Slice 0 Settings -----------------------
  set sample_width0  [get_property value ${PARAM_VALUE.DAC_Data_Width00}]
  set data_type0     [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set interpolation0 [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode00}]
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixer0         [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]

  if {$mixer0 == 0 || $mixer0 == 1 || ($mixer0 == 2 && $data_type0 == 1)} {
    set datain0_IQ 1
  } else {
    set datain0_IQ 0
  }

  if {$slice0_enable} {
    set freq0 [get_fabric_clk_freq 1 $samp_rate $datain0_IQ $sample_width0 $interpolation0 0 $dataMode0]
  } else {
    set freq0 0
  }
  #-----------------------------------------------------------

  # ----------------- Slice 1 Settings -----------------------
  set sample_width1  [get_property value ${PARAM_VALUE.DAC_Data_Width01}]
  set data_type1     [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set interpolation1 [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode01}]
  set slice1_enable  [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set mixer1         [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]

  if {$mixer1 == 0 || $mixer1 == 1 || ($mixer1 == 2 && $data_type1 == 1)} {
    set datain1_IQ 1
  } else {
    set datain1_IQ 0
  }

  if {$slice1_enable || (($band == 1 || $band == 3 || $band == 4 || $band == 5) && $slice0_enable)} {
    set freq1 [get_fabric_clk_freq 1 $samp_rate $datain1_IQ $sample_width1 $interpolation1 0 $dataMode1]
  } else {
    set freq1 0
  }
  #-----------------------------------------------------------

  # ----------------- Slice 2 Settings -----------------------
  set sample_width2  [get_property value ${PARAM_VALUE.DAC_Data_Width02}]
  set data_type2     [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set interpolation2 [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode02}]
  set slice2_enable  [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set mixer2         [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]

  if {$mixer2 == 0 || $mixer2 == 1 || ($mixer2 == 2 && $data_type2 == 1)} {
    set datain2_IQ 1
  } else {
    set datain2_IQ 0
  }

  if {($slice2_enable || ($band == 4 && $slice0_enable)) && $band != 5} {
    set freq2 [get_fabric_clk_freq 1 $samp_rate $datain2_IQ $sample_width2 $interpolation2 0 $dataMode2]
  } else {
    set freq2 0
  }
  #-----------------------------------------------------------

  # ----------------- Slice 3 Settings -----------------------
  set sample_width3  [get_property value ${PARAM_VALUE.DAC_Data_Width03}]
  set data_type3     [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set interpolation3 [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode03}]
  set slice3_enable  [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set mixer3         [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]

  if {$mixer3 == 0 || $mixer3 == 1 || ($mixer3 == 2 && $data_type3 == 1)} {
    set datain3_IQ 1
  } else {
    set datain3_IQ 0
  }

  if {$slice3_enable || ($band == 4 && $slice0_enable) || (($band == 2 || $band == 3) && $slice2_enable)} {
    set freq3 [get_fabric_clk_freq 1 $samp_rate $datain3_IQ $sample_width3 $interpolation3 0 $dataMode3]
  } else {
    set freq3 0
  }
  #-----------------------------------------------------------

  if {$DAC0_Enable == 0} {
    set_property value 0.0 ${PARAM_VALUE.DAC0_Fabric_Freq}
  } else {
    set axis_freq [set_axis_freq $freq0 $freq1 $freq2 $freq3]
    set_property value $axis_freq ${PARAM_VALUE.DAC0_Fabric_Freq}
  }
}

proc update_MODELPARAM_VALUE.C_DAC0_Fabric_Freq {PARAM_VALUE.DAC0_Fabric_Freq MODELPARAM_VALUE.C_DAC0_Fabric_Freq} {
  set val [get_property value ${PARAM_VALUE.DAC0_Fabric_Freq}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_Fabric_Freq}
}

proc update_PARAM_VALUE.DAC0_Link_Coupling {PARAM_VALUE.DAC0_Link_Coupling PARAM_VALUE.DAC0_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_Link_Coupling MODELPARAM_VALUE.C_Silicon_Revision} {
  set dac0_Enable [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set mCoupling [get_property value ${PARAM_VALUE.mDAC_Link_Coupling}]
  set setup   [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn [get_property value ${PARAM_VALUE.DAC228_En}]
  set silicon_rev [get_property value ${MODELPARAM_VALUE.C_Silicon_Revision}]

  if {$setup == 1} {
    if {$dac0_Enable == 0 || $silicon_rev == 0} {
      set_property enabled false ${PARAM_VALUE.DAC0_Link_Coupling}
    } else {
      set_property enabled true ${PARAM_VALUE.DAC0_Link_Coupling}
    }
  } else {
    if {$TileOn} {
      set_property value $mCoupling ${PARAM_VALUE.DAC0_Link_Coupling}
    } else {
      set_property value 0 ${PARAM_VALUE.DAC0_Link_Coupling}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC0_Link_Coupling {PARAM_VALUE.DAC0_Link_Coupling MODELPARAM_VALUE.C_DAC0_Link_Coupling} {
  set val [get_property value ${PARAM_VALUE.DAC0_Link_Coupling}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_Link_Coupling}
}

proc update_PARAM_VALUE.DAC0_Multi_Tile_Sync {PARAM_VALUE.DAC0_Multi_Tile_Sync PARAM_VALUE.DAC_Slice00_Enable MODELPARAM_VALUE.C_DAC0_Interpolation PARAM_VALUE.mDAC_Multi_Tile_Sync PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.DAC0_Enable} {
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set TileEn        [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set interp0       [get_property value ${MODELPARAM_VALUE.C_DAC0_Interpolation}]
  set mSync         [get_property value ${PARAM_VALUE.mDAC_Multi_Tile_Sync}]

  if {$setup == 1} {
    if {$TileEn && ($interp0 != -1) && $slice0_enable} {
      set_property enabled true ${PARAM_VALUE.DAC0_Multi_Tile_Sync}
    } else {
      set_property enabled false ${PARAM_VALUE.DAC0_Multi_Tile_Sync}
      set_property value false ${PARAM_VALUE.DAC0_Multi_Tile_Sync}
    }
  } else {
    if {$TileOn} {
      set_property value $mSync ${PARAM_VALUE.DAC0_Multi_Tile_Sync}
    } else {
      set_property value false ${PARAM_VALUE.DAC0_Multi_Tile_Sync}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC0_Multi_Tile_Sync {PARAM_VALUE.DAC0_Multi_Tile_Sync MODELPARAM_VALUE.C_DAC0_Multi_Tile_Sync} {
  set val [get_property value ${PARAM_VALUE.DAC0_Multi_Tile_Sync}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_Multi_Tile_Sync}
}

proc update_PARAM_VALUE.DAC0_Band {PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_DAC0_Slices} {
  set setup     [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn    [get_property value ${PARAM_VALUE.DAC228_En}]
  set mBand     [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum  [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set validBands [get_valid_dacBands 0 $sliceSum]
  set_property range $validBands ${PARAM_VALUE.DAC0_Band}

  set_property enabled true ${PARAM_VALUE.DAC0_Band}
  if {$setup == 0 && $TileOn} {
    set_property value $mBand ${PARAM_VALUE.DAC0_Band}
  }
}

proc update_MODELPARAM_VALUE.C_DAC0_Band {PARAM_VALUE.DAC0_Band MODELPARAM_VALUE.C_DAC0_Band} {
  set val [get_property value ${PARAM_VALUE.DAC0_Band}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_Band}
}

proc update_PARAM_VALUE.DAC0_VOP {PARAM_VALUE.DAC0_VOP PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC0_Link_Coupling PARAM_VALUE.DAC_VOP_Mode PARAM_VALUE.mDAC_VOP PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_Silicon_Revision PARAM_VALUE.RESERVED_3} {
  set enable      [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set vop_mode    [get_property value ${PARAM_VALUE.DAC_VOP_Mode}]
  set setup       [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn      [get_property value ${PARAM_VALUE.DAC228_En}]
  set mVOP        [get_property value ${PARAM_VALUE.mDAC_VOP}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables [get_property value ${PARAM_VALUE.RESERVED_3}]
  set silicon_rev [get_property value ${MODELPARAM_VALUE.C_Silicon_Revision}]
  set coupling    [get_property value ${PARAM_VALUE.DAC0_Link_Coupling}]

  set dac_vop_enable [get_vnc_en_dac_vop $ipType $vnc_enables]
  set enableVal [get_vop $enable $ipType $vop_mode $dac_vop_enable]
  
  if {$silicon_rev == 0 || $coupling == 1} {
    set_property range "6.4,32.0" ${PARAM_VALUE.DAC0_VOP}
  } else {
    set_property range "2.25,40.5" ${PARAM_VALUE.DAC0_VOP}
  }

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.DAC0_VOP}
    if {!$enableVal} {
      # If property not enabled set back to default
      set_property value 20.0 ${PARAM_VALUE.DAC0_VOP}
    }
  } else {
    if {$TileOn} {
      set_property value $mVOP ${PARAM_VALUE.DAC0_VOP}
    } else {
      set_property value 20.0 ${PARAM_VALUE.DAC0_VOP}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC0_VOP {PARAM_VALUE.DAC0_VOP MODELPARAM_VALUE.C_DAC0_VOP} {
  set val [get_property value ${PARAM_VALUE.DAC0_VOP}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_VOP}
}

proc update_PARAM_VALUE.DAC0_Refclk_Div {PARAM_VALUE.DAC0_Refclk_Div PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.mDAC_Refclk_Div MODELPARAM_VALUE.C_IP_Type} {
  set setup      [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn     [get_property value ${PARAM_VALUE.DAC228_En}]
  set pll_en     [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
  set mrefclkDiv [get_property value ${PARAM_VALUE.mDAC_Refclk_Div}]
  set ipType     [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {!($pll_en)} {
    set_property enabled false ${PARAM_VALUE.DAC0_Refclk_Div}
  } else {
    if {$setup == 1} {
      set_property enabled true ${PARAM_VALUE.DAC0_Refclk_Div}
    } else {
      if {$TileOn} {
        set_property value $mrefclkDiv ${PARAM_VALUE.DAC0_Refclk_Div}
      }
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC0_Refclk_Div {PARAM_VALUE.DAC0_Refclk_Div MODELPARAM_VALUE.C_DAC0_Refclk_Div} {
  set val [get_property value ${PARAM_VALUE.DAC0_Refclk_Div}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_Refclk_Div}
}

proc update_MODELPARAM_VALUE.C_DAC0_Interpolation {MODELPARAM_VALUE.C_DAC0_Interpolation PARAM_VALUE.DAC_Interpolation_Mode00 PARAM_VALUE.DAC_Interpolation_Mode01 PARAM_VALUE.DAC_Interpolation_Mode02 PARAM_VALUE.DAC_Interpolation_Mode03 PARAM_VALUE.DAC0_Enable} {
  set TileOn            [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set interpolation0    [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode00}]
  set interpolation1    [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode01}]
  set interpolation2    [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode02}]
  set interpolation3    [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode03}]

  if {$TileOn} {
    set val [set_commonVal $interpolation0 $interpolation1 $interpolation2 $interpolation3]
  } else {
    set val 0
  }
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_Interpolation}
}

proc update_MODELPARAM_VALUE.C_DAC0_Slices {PARAM_VALUE.ADDACONFIG MODELPARAM_VALUE.C_DAC0_Slices PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}
  set ADDAConfig [get_property value ${PARAM_VALUE.ADDACONFIG}]

  set sliceTotal [get_totalSlices 0 1 $device $ADDAConfig]
  # send_dbg_msg 1 "Total number of slices on Tile D0 are: $sliceTotal"
  set_property value $sliceTotal ${MODELPARAM_VALUE.C_DAC0_Slices}
}

# proc update_PARAM_VALUE.DAC0_Clock_Source {PARAM_VALUE.DAC0_Clock_Source PARAM_VALUE.DAC0_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC0_Refclk_Freq PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC0_Clock_Dist MODELPARAM_VALUE.C_DAC0_Slices
#                                            PARAM_VALUE.ADC0_Clock_Dist PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC0_Refclk_Freq
#                                            PARAM_VALUE.ADC1_Clock_Dist PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC1_Sampling_Rate PARAM_VALUE.ADC1_PLL_Enable PARAM_VALUE.ADC1_Refclk_Freq
#                                            PARAM_VALUE.ADC2_Clock_Dist PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC2_Sampling_Rate PARAM_VALUE.ADC2_PLL_Enable PARAM_VALUE.ADC2_Refclk_Freq
#                                            PARAM_VALUE.ADC3_Clock_Dist PARAM_VALUE.ADC3_Enable PARAM_VALUE.ADC3_Sampling_Rate PARAM_VALUE.ADC3_PLL_Enable PARAM_VALUE.ADC3_Refclk_Freq
#                                            PARAM_VALUE.DAC1_Clock_Dist PARAM_VALUE.DAC1_Enable PARAM_VALUE.DAC1_Sampling_Rate PARAM_VALUE.DAC1_PLL_Enable PARAM_VALUE.DAC1_Refclk_Freq
#                                            PARAM_VALUE.DAC2_Clock_Dist PARAM_VALUE.DAC2_Enable PARAM_VALUE.DAC2_Sampling_Rate PARAM_VALUE.DAC2_PLL_Enable PARAM_VALUE.DAC2_Refclk_Freq
#                                            PARAM_VALUE.DAC3_Clock_Dist PARAM_VALUE.DAC3_Enable PARAM_VALUE.DAC3_Sampling_Rate PARAM_VALUE.DAC3_PLL_Enable PARAM_VALUE.DAC3_Refclk_Freq} {
#   set tileOn     [get_property value ${PARAM_VALUE.DAC0_Enable}]
#   set source     [get_property value ${PARAM_VALUE.DAC0_Clock_Source}]
#   set refclk     [get_property value ${PARAM_VALUE.DAC0_Refclk_Freq}]
#   set sampRate   [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
#   set pll        [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
#   set dist       [get_property value ${PARAM_VALUE.DAC0_Clock_Dist}]
#   set sliceSum   [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
#   set clkDist    [get_metaparam_value "clkDist"]

#   set clkSrc [get_clkSource 4 $tileOn $refclk $dist $sampRate $pll $clkDist $sliceSum]
#   if {$tileOn} {
#     set_property range [lindex $clkSrc 1] ${PARAM_VALUE.DAC0_Clock_Source}
#   } else {
#     set_property range_value "$source, [lindex $clkSrc 1]" ${PARAM_VALUE.DAC0_Clock_Source}
#   }
#   set_property enabled [lindex $clkSrc 0] ${PARAM_VALUE.DAC0_Clock_Source}
# }

# proc update_MODELPARAM_VALUE.C_DAC0_Clock_Source {PARAM_VALUE.DAC0_Clock_Source MODELPARAM_VALUE.C_DAC0_Clock_Source} {
#   set val [get_property value ${PARAM_VALUE.DAC0_Clock_Source}]
#   set_property value $val ${MODELPARAM_VALUE.C_DAC0_Clock_Source}
# }

# proc validate_PARAM_VALUE.DAC0_Clock_Source {PARAM_VALUE.ADC0_Clock_Source PARAM_VALUE.ADC1_Clock_Source PARAM_VALUE.ADC2_Clock_Source PARAM_VALUE.ADC3_Clock_Source PARAM_VALUE.DAC0_Clock_Source PARAM_VALUE.DAC1_Clock_Source PARAM_VALUE.DAC2_Clock_Source PARAM_VALUE.DAC3_Clock_Source PARAM_VALUE.ADC0_Clock_Dist PARAM_VALUE.ADC1_Clock_Dist PARAM_VALUE.ADC2_Clock_Dist PARAM_VALUE.ADC3_Clock_Dist PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC1_Clock_Dist PARAM_VALUE.DAC2_Clock_Dist PARAM_VALUE.DAC3_Clock_Dist PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC1_Sampling_Rate PARAM_VALUE.ADC2_Sampling_Rate PARAM_VALUE.ADC3_Sampling_Rate PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC1_Sampling_Rate PARAM_VALUE.DAC2_Sampling_Rate PARAM_VALUE.DAC3_Sampling_Rate} {
#   set clkSrc     [get_property value ${PARAM_VALUE.DAC0_Clock_Source}]
#   set clkDist    [get_metaparam_value "clkDist"]

#   set result [validate_clkSrc 4 $clkSrc $clkDist]
#   if {$result == 1} {
#     set_property errmsg "Invalid configuration. Neighbouring Tile is not using the same Clock Source. Tile hopping is not allowed." ${PARAM_VALUE.DAC0_Clock_Source}
#   } elseif {$result == 2} {
#     set_property errmsg "Invalid configuration. Selected Tile is not distributing a clock." ${PARAM_VALUE.DAC0_Clock_Source}
#   }
#   return true
# }

proc update_MODELPARAM_VALUE.C_DAC0_Clock_Source {PARAM_VALUE.DAC0_Clock_Source MODELPARAM_VALUE.C_DAC0_Clock_Source} {
  set val [get_property value ${PARAM_VALUE.DAC0_Clock_Source}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_Clock_Source}
}

proc update_PARAM_VALUE.DAC0_Clock_Dist {PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC0_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE} {
  set tileOn     [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set device ${PROJECT_PARAM.DEVICE}
  set num_of_adc [get_adc_tiles $device]
  set num_of_dac [get_dac_tiles $device]
  set clkDist    [get_clkDist $num_of_adc $tileOn]
  set_property enabled [lindex $clkDist 0] ${PARAM_VALUE.DAC0_Clock_Dist}
  if {!$tileOn} {
    set_property value 0 ${PARAM_VALUE.DAC0_Clock_Dist}
  }
}

proc update_MODELPARAM_VALUE.C_DAC0_Clock_Dist {PARAM_VALUE.DAC0_Clock_Dist MODELPARAM_VALUE.C_DAC0_Clock_Dist} {
  set val [get_property value ${PARAM_VALUE.DAC0_Clock_Dist}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC0_Clock_Dist}
}

proc validate_PARAM_VALUE.DAC0_Clock_Dist {PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC0_Clock_Source PROJECT_PARAM.DEVICE} {
  set tileOn      [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set pll         [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
  set dist        [get_property value ${PARAM_VALUE.DAC0_Clock_Dist}]
  set src         [get_property value ${PARAM_VALUE.DAC0_Clock_Source}]
  set device ${PROJECT_PARAM.DEVICE}
  set num_of_adc  [get_adc_tiles $device]
  set num_of_dac  [get_dac_tiles $device]

  if {$tileOn} {
    set result [validate_distribution $num_of_adc $pll $src $dist]
    if {$result == 1} {
      set_property errmsg "Invalid configuration. Tile cannot redistribute clock." ${PARAM_VALUE.DAC0_Clock_Dist}
    } elseif {$result == 2} {
      set_property errmsg "Invalid configuration. Tile must enable PLL to distribute PLL output." ${PARAM_VALUE.DAC0_Clock_Dist}
    }
  }
  return true
}



# ************** Slice 0 Tab *************************
proc update_PARAM_VALUE.DAC_Slice00_Enable {PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_Slice00_Enable MODELPARAM_VALUE.C_DAC0_Slices} {
  set enable    [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set setup     [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn    [get_property value ${PARAM_VALUE.DAC228_En}]
  set band      [get_property value ${PARAM_VALUE.DAC0_Band}]
  set mEnable   [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set sliceSum  [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$setup == 1} {
   set enable_list [get_dacEnable 0 $enable 0 0 0 0 $band $sliceSum]
   set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.DAC_Slice00_Enable}
  } else {
    if {$TileOn} {
      set_property value $mEnable ${PARAM_VALUE.DAC_Slice00_Enable}
    } else {
      set_property value false ${PARAM_VALUE.DAC_Slice00_Enable}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Slice00_Enable {PARAM_VALUE.DAC_Slice00_Enable MODELPARAM_VALUE.C_DAC_Slice00_Enable} {
  set val [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Slice00_Enable}
}

proc update_PARAM_VALUE.DAC_Invsinc_Ctrl00 {PARAM_VALUE.DAC_Invsinc_Ctrl00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_Invsinc_Ctrl00} {
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mInvSync       [get_property value ${PARAM_VALUE.mDAC_Invsinc_Ctrl00}]

  if {$setup == 1} {
    if {!($slice0_enable)} {
      set_property enabled false ${PARAM_VALUE.DAC_Invsinc_Ctrl00}
      set_property value false ${PARAM_VALUE.DAC_Invsinc_Ctrl00}
    } else {
      set_property enabled true ${PARAM_VALUE.DAC_Invsinc_Ctrl00}
    }
  } else {
    if {$TileOn} {
      set_property value $mInvSync ${PARAM_VALUE.DAC_Invsinc_Ctrl00}
    } else {
      set_property value false ${PARAM_VALUE.DAC_Invsinc_Ctrl00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Invsinc_Ctrl00 {PARAM_VALUE.DAC_Invsinc_Ctrl00 MODELPARAM_VALUE.C_DAC_Invsinc_Ctrl00} {
  set val [get_property value ${PARAM_VALUE.DAC_Invsinc_Ctrl00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Invsinc_Ctrl00}
}

proc update_PARAM_VALUE.DAC_Data_Type00 {PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_Data_Type00 MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mData         [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$sliceSum == 1} {
  	set data_values [list "0" "true"]
  } elseif {$sliceSum == 2} {
    set data_values [get_dacDataFastnet 0 $slice0_enable 0 0 0 0 $band]
  } else {
    set data_values [get_dacData 0 $slice0_enable 0 0 0 0 $band]
  }

  set_property enabled [lindex $data_values 1] ${PARAM_VALUE.DAC_Data_Type00}
  if {$setup == 1} {
    set_property range [lindex $data_values 0] ${PARAM_VALUE.DAC_Data_Type00}
  } else {
    if {$TileOn} {
      set_property range $mData ${PARAM_VALUE.DAC_Data_Type00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Data_Type00 {PARAM_VALUE.DAC_Data_Type00 MODELPARAM_VALUE.C_DAC_Data_Type00} {
  set val [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Data_Type00}
}

proc update_PARAM_VALUE.DAC_Interpolation_Mode00 {PARAM_VALUE.DAC_Interpolation_Mode00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_Interpolation_Mode00 MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE PARAM_VALUE.DAC_Mode00} {
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerMode      [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mInterp        [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode00}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath       [get_property value ${PARAM_VALUE.DAC_Mode00}]

  set interp_values [get_dacInterpolation 0 $slice0_enable 0 $mixerMode 0 0 0 0 0 $ipType $datapath]
  set_property enabled [lindex $interp_values 1] ${PARAM_VALUE.DAC_Interpolation_Mode00}

  if {$setup == 1} {
    set_property range [lindex $interp_values 0] ${PARAM_VALUE.DAC_Interpolation_Mode00}
  } else {
    if {$TileOn} {
      set_property range $mInterp ${PARAM_VALUE.DAC_Interpolation_Mode00}
    } else {
      set_property range "0" ${PARAM_VALUE.DAC_Interpolation_Mode00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Interpolation_Mode00 {PARAM_VALUE.DAC_Interpolation_Mode00 MODELPARAM_VALUE.C_DAC_Interpolation_Mode00} {
  set val [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Interpolation_Mode00}
}

proc update_PARAM_VALUE.DAC_Decoder_Mode00 {PARAM_VALUE.DAC_Decoder_Mode00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_Decoder_Mode00 MODELPARAM_VALUE.C_DAC0_Slices MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mDecoder      [get_property value ${PARAM_VALUE.mDAC_Decoder_Mode00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set decoder_values [get_nyquist 0 $slice0_enable 0 0 0 0 0 0 0 0 $sliceSum]
  set_property enabled [lindex $decoder_values 1] ${PARAM_VALUE.DAC_Decoder_Mode00}

  if {$setup == 1} {
    set_property range [lindex $decoder_values 0] ${PARAM_VALUE.DAC_Decoder_Mode00}
  } else {
    if {$TileOn} {
      set_property enabled true ${PARAM_VALUE.DAC_Decoder_Mode00}
      set_property range $mDecoder ${PARAM_VALUE.DAC_Decoder_Mode00}
    } else {
      set_property range "0" ${PARAM_VALUE.DAC_Decoder_Mode00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Decoder_Mode00 {PARAM_VALUE.DAC_Decoder_Mode00 MODELPARAM_VALUE.C_DAC_Decoder_Mode00} {
  set val [get_property value ${PARAM_VALUE.DAC_Decoder_Mode00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Decoder_Mode00}
}

proc update_PARAM_VALUE.DAC_Mixer_Type00 {PARAM_VALUE.DAC_Mixer_Type00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_Mixer_Type00 PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.DAC_Mode00} {
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set data0         [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mMixerType    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type00}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.DAC_Mode00}]

  set mixer_values [get_dacMixerType 0 $slice0_enable $data0 0 0 0 0 $band $ipType $datapath]
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.DAC_Mixer_Type00}

  if {$setup == 1} {
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.DAC_Mixer_Type00}
  } else {
    if {$TileOn} {
      set_property range $mMixerType ${PARAM_VALUE.DAC_Mixer_Type00}
    } else {
      set_property range "3" ${PARAM_VALUE.DAC_Mixer_Type00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Mixer_Type00 {MODELPARAM_VALUE.C_DAC_Mixer_Type00 PARAM_VALUE.DAC_Mixer_Type00} {
  set val [get_property value ${PARAM_VALUE.DAC_Mixer_Type00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Mixer_Type00}
}

proc update_PARAM_VALUE.DAC_Mixer_Mode00 {PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC_Mixer_Type00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE PARAM_VALUE.DAC_Mode00} {
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set mixerType     [get_property value ${PARAM_VALUE.DAC_Mixer_Type00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mMixerMode    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.DAC_Mode00}]

  set mixer_values [get_dacMixerMode 0 $slice0_enable $data $mixerType 0 0 $band $ipType $datapath]
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.DAC_Mixer_Mode00}

  if {$setup == 1} {
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.DAC_Mixer_Mode00}
  } else {
    if {$TileOn} {
      set_property range $mMixerMode ${PARAM_VALUE.DAC_Mixer_Mode00}
    } else {
      set_property range "0" ${PARAM_VALUE.DAC_Mixer_Mode00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Mixer_Mode00 {PARAM_VALUE.DAC_Mixer_Mode00 MODELPARAM_VALUE.C_DAC_Mixer_Mode00} {
  set val [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Mixer_Mode00}
}

proc update_PARAM_VALUE.DAC_Data_Width00 {PARAM_VALUE.DAC_Data_Width00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC_Interpolation_Mode00 PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.mDAC_Data_Width00 PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.PACKAGE PROJECT_PARAM.SPEEDGRADE MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.DAC_Data_Width00}]
  set samp_rate      [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set data           [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set interpolation  [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode00}]
  set mixerMode      [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mDataWidth     [get_property value ${PARAM_VALUE.mDAC_Data_Width00}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set dataMode       [get_property value ${PARAM_VALUE.DAC_Mode00}]
  set rf_analyzer    [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]
  set speedgrade     ${PROJECT_PARAM.SPEEDGRADE}

  set myData [set_valid_dacDataWidths 0 $slice0_enable $samp_rate $sample_width $mixerMode $data $interpolation 0 0 0 0 $band $ipType $dataMode $speedgrade $rf_analyzer]

  if {$setup == 1} {
    set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.DAC_Data_Width00}
    set_property enabled [lindex $myData 2] ${PARAM_VALUE.DAC_Data_Width00}
  } else {
    if {$TileOn} {
      set_property range $mDataWidth ${PARAM_VALUE.DAC_Data_Width00}
    } else {
      set_property range "16" ${PARAM_VALUE.DAC_Data_Width00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Data_Width00 {PARAM_VALUE.DAC_Data_Width00 MODELPARAM_VALUE.C_DAC_Data_Width00} {
  set val [get_property value ${PARAM_VALUE.DAC_Data_Width00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Data_Width00}
}


# update_PARAM_VALUE.DAC_NCO_Freq00 and update_PARAM_VALUE.DAC_NCO_Phase00
update_group {PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.mDAC_NCO_Freq00 PARAM_VALUE.mDAC_NCO_Phase00 PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE} {PARAM_VALUE.DAC_NCO_Freq00 PARAM_VALUE.DAC_NCO_Phase00} {
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set nco_freq      [get_property value ${PARAM_VALUE.DAC_NCO_Freq00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mNco_freq     [get_property value ${PARAM_VALUE.mDAC_NCO_Freq00}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set phase0        [get_property value ${PARAM_VALUE.DAC_NCO_Phase00}]
  set mNCOPhase     [get_property value ${PARAM_VALUE.mDAC_NCO_Phase00}]

  set_property range "-10.0,10.0" ${PARAM_VALUE.DAC_NCO_Freq00}
  set nco_frq_values [get_nco_settings 0 $slice0_enable $mixerMode $nco_freq 0 0 $band]

  set nco_phase_values [get_nco_settings 0 $slice0_enable $mixerMode $phase0 0 0 $band]
  set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.DAC_NCO_Phase00}

  if {$setup == 1} {
    set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.DAC_NCO_Freq00}
  } else {
    if {$TileOn} {
      set_property value $mNco_freq ${PARAM_VALUE.DAC_NCO_Freq00}
      set_property value $mNCOPhase ${PARAM_VALUE.DAC_NCO_Phase00}
    } else {
      set_property value 0.0 ${PARAM_VALUE.DAC_NCO_Freq00}
      set_property value 0 ${PARAM_VALUE.DAC_NCO_Phase00}
    }
  }
}

# proc update_PARAM_VALUE.DAC_NCO_Freq00 {PARAM_VALUE.DAC_NCO_Freq00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.mDAC_NCO_Freq00 PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE} {
#   set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
#   set mixerMode     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
#   set nco_freq      [get_property value ${PARAM_VALUE.DAC_NCO_Freq00}]
#   set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
#   set mNco_freq     [get_property value ${PARAM_VALUE.mDAC_NCO_Freq00}]
#   set band          [get_property value ${PARAM_VALUE.DAC0_Band}]

#   set_property range "-10.0,10.0" ${PARAM_VALUE.DAC_NCO_Freq00}
#   set nco_frq_values [get_nco_settings 0 $slice0_enable $mixerMode $nco_freq 0 0 $band]

#   if {$setup == 1} {
#     set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.DAC_NCO_Freq00}
#   } else {
#     if {$TileOn} {
#       set_property value $mNco_freq ${PARAM_VALUE.DAC_NCO_Freq00}
#     } else {
#       set_property value 0.0 ${PARAM_VALUE.DAC_NCO_Freq00}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_DAC_NCO_Freq00 {MODELPARAM_VALUE.C_DAC_NCO_Freq00 PARAM_VALUE.DAC_NCO_Freq00} {
  set val [get_property value ${PARAM_VALUE.DAC_NCO_Freq00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_NCO_Freq00}

}

# proc update_PARAM_VALUE.DAC_NCO_Phase00 {PARAM_VALUE.DAC_NCO_Phase00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_NCO_Phase00 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE} {
#   set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
#   set mixerMode     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
#   set phase0        [get_property value ${PARAM_VALUE.DAC_NCO_Phase00}]
#   set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
#   set mNCOPhase     [get_property value ${PARAM_VALUE.mDAC_NCO_Phase00}]
#   set band          [get_property value ${PARAM_VALUE.DAC0_Band}]

#   set nco_phase_values [get_nco_settings 0 $slice0_enable $mixerMode $phase0 0 0 $band]
#   set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.DAC_NCO_Phase00}

#   if {$setup == 0} {
#     if {$TileOn} {
#       set_property value $mNCOPhase ${PARAM_VALUE.DAC_NCO_Phase00}
#     } else {
#       set_property value 0 ${PARAM_VALUE.DAC_NCO_Phase00}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_DAC_NCO_Phase00 {MODELPARAM_VALUE.C_DAC_NCO_Phase00 PARAM_VALUE.DAC_NCO_Phase00} {
  set val [get_property value ${PARAM_VALUE.DAC_NCO_Phase00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_NCO_Phase00}
}

proc update_PARAM_VALUE.DAC_Neg_Quadrature00 {PARAM_VALUE.DAC_Neg_Quadrature00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Mixer_Type00 PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Neg_Quadrature00 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En} {
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set negQuad0      [get_property value ${PARAM_VALUE.DAC_Neg_Quadrature00}]
  set mixerType     [get_property value ${PARAM_VALUE.DAC_Mixer_Type00}]
  set data0         [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mNegQuad      [get_property value ${PARAM_VALUE.mDAC_Neg_Quadrature00}]

  set neg_quad_values [get_neg_quad 0 $slice0_enable $mixerType $data0 $negQuad0 0 0 0]
  set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.DAC_Neg_Quadrature00}

  if {$setup == 1} {
    set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.DAC_Neg_Quadrature00}
  } else {
    if {$TileOn} {
      set_property value $mNegQuad ${PARAM_VALUE.DAC_Neg_Quadrature00}
    } else {
      set_property value false ${PARAM_VALUE.DAC_Neg_Quadrature00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Neg_Quadrature00 {MODELPARAM_VALUE.C_DAC_Neg_Quadrature00 PARAM_VALUE.DAC_Neg_Quadrature00} {
  set val [get_property value ${PARAM_VALUE.DAC_Neg_Quadrature00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Neg_Quadrature00}
}

proc update_PARAM_VALUE.DAC_Coarse_Mixer_Freq00 {PARAM_VALUE.DAC_Coarse_Mixer_Freq00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Mixer_Type00 PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Coarse_Mixer_Freq00 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerType0    [get_property value ${PARAM_VALUE.DAC_Mixer_Type00}]
  set mixerMode     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mFreq         [get_property value ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq00}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  set frq_values [get_coarse_settings 0 $slice0_enable $mixerType0 $mixerMode 0 0 $band $ipType]
  set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.DAC_Coarse_Mixer_Freq00}
  set_property range [lindex $frq_values 0] ${PARAM_VALUE.DAC_Coarse_Mixer_Freq00}

  if {$setup == 0} {
    if {$TileOn} {
      set_property range_value "$mFreq, [get_property range ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq00}]" ${PARAM_VALUE.DAC_Coarse_Mixer_Freq00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Coarse_Mixer_Freq00 {MODELPARAM_VALUE.C_DAC_Coarse_Mixer_Freq00 PARAM_VALUE.DAC_Coarse_Mixer_Freq00} {
  set val [get_property value ${PARAM_VALUE.DAC_Coarse_Mixer_Freq00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Coarse_Mixer_Freq00}
}


proc update_PARAM_VALUE.DAC_Nyquist00 {PARAM_VALUE.DAC_Nyquist00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.mDAC_Nyquist00 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set nyquist0      [get_property value ${PARAM_VALUE.DAC_Nyquist00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mNyquist      [get_property value ${PARAM_VALUE.mDAC_Nyquist00}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set nyquist_values [get_nyquist 0 $slice0_enable 0 0 0 0 0 0 0 0 $sliceSum]
  set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.DAC_Nyquist00}

  if {$setup == 0} {
    if {$TileOn} {
      set_property value $mNyquist ${PARAM_VALUE.DAC_Nyquist00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Nyquist00 {PARAM_VALUE.DAC_Nyquist00 MODELPARAM_VALUE.C_DAC_Nyquist00} {
  set val [get_property value ${PARAM_VALUE.DAC_Nyquist00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Nyquist00}
}

proc update_PARAM_VALUE.DAC_Mode00 {PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_DAC0_Slices PROJECT_PARAM.DEVICE} {
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set mode          [get_property value ${PARAM_VALUE.DAC_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mMode         [get_property value ${PARAM_VALUE.mDAC_Mode00}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$ipType > 1} {
    if {$setup == 1} {
      set mode [get_dataPathMode 0 $slice0_enable $mode $data $band 0 0 0 0 $sliceSum]
      set_property enabled [lindex $mode 0] ${PARAM_VALUE.DAC_Mode00}
      set_property range [lindex $mode 1] ${PARAM_VALUE.DAC_Mode00}
    } else {
      if {$TileOn} {
        set_property range_value "$mMode, [get_property range ${PARAM_VALUE.mDAC_Mode00}]" ${PARAM_VALUE.DAC_Mode00}
      }
    }
  } else {
    set_property value 0 ${PARAM_VALUE.DAC_Mode00}
    set_property enabled false ${PARAM_VALUE.DAC_Mode00}
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Mode00 {PARAM_VALUE.DAC_Mode00 MODELPARAM_VALUE.C_DAC_Mode00} {
  set val [get_property value ${PARAM_VALUE.DAC_Mode00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Mode00}
}

proc update_PARAM_VALUE.DAC_RESERVED_1_00 {PARAM_VALUE.DAC_RESERVED_1_00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Interpolation_Mode00 PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC_Mode00 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_RESERVED_1_00 PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerMode      [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set interpolation  [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode00}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mLM            [get_property value ${PARAM_VALUE.mDAC_RESERVED_1_00}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set mode           [get_property value ${PARAM_VALUE.DAC_Mode00}]
  set vnc_enables    [get_property value ${PARAM_VALUE.RESERVED_3}]

  set dac_ll_enable [get_vnc_en_dac_ll $ipType $vnc_enables]  
  set enableVal [get_ll $slice0_enable $mixerMode $interpolation $ipType $mode $dac_ll_enable]

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.DAC_RESERVED_1_00}
    if {!$enableVal} {
      # If property not enabled set back to 0
      set_property value 0 ${PARAM_VALUE.DAC_RESERVED_1_00}
    }
  } else {
    if {$TileOn} {
      set_property value $mLM ${PARAM_VALUE.DAC_RESERVED_1_00}
    } else {
      set_property value 0 ${PARAM_VALUE.DAC_RESERVED_1_00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_RESERVED_1_00 {PARAM_VALUE.DAC_RESERVED_1_00 MODELPARAM_VALUE.C_DAC_RESERVED_1_00} {
  set val [get_property value ${PARAM_VALUE.DAC_RESERVED_1_00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_RESERVED_1_00}
}

proc update_PARAM_VALUE.DAC_TDD_RTS00 {PARAM_VALUE.DAC_TDD_RTS00 PARAM_VALUE.DAC_Mixer_Type00 PARAM_VALUE.mDAC_TDD_RTS00 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.DAC_Mixer_Type00}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mDAC_TDD_RTS00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.DAC_TDD_RTS00}
    if {!$enableVal} {
      set_property value 0 ${PARAM_VALUE.DAC_TDD_RTS00}
    }
  } else {
    if {$TileOn} {
      set_property value $mTDD_RTS ${PARAM_VALUE.DAC_TDD_RTS00}
    } else {
      set_property value 0 ${PARAM_VALUE.DAC_TDD_RTS00}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_TDD_RTS00 {PARAM_VALUE.DAC_TDD_RTS00 MODELPARAM_VALUE.C_DAC_TDD_RTS00} {
  set val [get_property value ${PARAM_VALUE.DAC_TDD_RTS00}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_TDD_RTS00}
}

# ****************************************************

# ************** Slice 1 Tab *************************
proc update_PARAM_VALUE.DAC_Slice01_Enable {PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_Slice01_Enable MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set mEnable       [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set enable_list [get_dacEnable 1 $slice1_enable $slice0_enable $data 0 0 $band $sliceSum]
  set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.DAC_Slice01_Enable}

  if {$setup == 0} {
    if {$TileOn} {
      set_property value $mEnable ${PARAM_VALUE.DAC_Slice01_Enable}
    } else {
      set_property value false ${PARAM_VALUE.DAC_Slice01_Enable}
    }
  } else {
    set_property value [lindex $enable_list 0] ${PARAM_VALUE.DAC_Slice01_Enable}
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Slice01_Enable {PARAM_VALUE.DAC_Slice01_Enable MODELPARAM_VALUE.C_DAC_Slice01_Enable} {
  set val [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Slice01_Enable}
}

proc update_PARAM_VALUE.DAC_Invsinc_Ctrl01 {PARAM_VALUE.DAC_Invsinc_Ctrl01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Invsinc_Ctrl00 PARAM_VALUE.mDAC_Invsinc_Ctrl01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En} {
  set slice1_enable  [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set data_type0     [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set sinc0          [get_property value ${PARAM_VALUE.DAC_Invsinc_Ctrl00}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mInvSync       [get_property value ${PARAM_VALUE.mDAC_Invsinc_Ctrl01}]

  if {!($slice1_enable)} {
    set_property enabled false ${PARAM_VALUE.DAC_Invsinc_Ctrl01}
    set_property value false ${PARAM_VALUE.DAC_Invsinc_Ctrl01}
  } else {
    if {$setup == 1} {
      if {$data_type0 == 1 && $slice0_enable} {
        set_property value $sinc0 ${PARAM_VALUE.DAC_Invsinc_Ctrl01}
        set_property enabled false ${PARAM_VALUE.DAC_Invsinc_Ctrl01}
      } else {
        set_property enabled true ${PARAM_VALUE.DAC_Invsinc_Ctrl01}
      }
    } else {
      set_property enabled true ${PARAM_VALUE.DAC_Invsinc_Ctrl01}
      if {$TileOn} {
        set_property value $mInvSync ${PARAM_VALUE.DAC_Invsinc_Ctrl01}
      } else {
        set_property value false ${PARAM_VALUE.DAC_Invsinc_Ctrl01}
      }
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Invsinc_Ctrl01 {PARAM_VALUE.DAC_Invsinc_Ctrl01 MODELPARAM_VALUE.C_DAC_Invsinc_Ctrl01} {
  set val [get_property value ${PARAM_VALUE.DAC_Invsinc_Ctrl01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Invsinc_Ctrl01}
}

proc update_PARAM_VALUE.DAC_Data_Type01 {PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set data0         [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mData         [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$sliceSum == 1} {
  	set data_values [list "0" "true"]
  } elseif {$sliceSum == 2} {
    set data_values [get_dacDataFastnet 1 $slice1_enable $slice0_enable $data0 0 0 $band]
  } else {
    set data_values [get_dacData 1 $slice1_enable $slice0_enable $data0 0 0 $band]
  }
  set_property enabled [lindex $data_values 1] ${PARAM_VALUE.DAC_Data_Type01}
  if {$setup == 1} {
    set_property range [lindex $data_values 0] ${PARAM_VALUE.DAC_Data_Type01}
  } else {
    if {$TileOn} {
      set_property range $mData ${PARAM_VALUE.DAC_Data_Type01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Data_Type01 {PARAM_VALUE.DAC_Data_Type01 MODELPARAM_VALUE.C_DAC_Data_Type01} {
  set val [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Data_Type01}
}

proc update_PARAM_VALUE.DAC_Interpolation_Mode01 {PARAM_VALUE.DAC_Interpolation_Mode01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Interpolation_Mode00 PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.mDAC_Interpolation_Mode01 PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.DAC_Mode01} {
  set slice1_enable  [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerMode      [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
  set data           [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set interpolation0 [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode00}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mInterp        [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode01}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
  set datapath       [get_property value ${PARAM_VALUE.DAC_Mode01}]

  if {$sliceSum == 2} {
    set interp_values [get_dacInterpolationFastnet 1 $slice1_enable $data $mixerMode $slice0_enable $interpolation0 0 0 $band $datapath]
  } else {
    set interp_values [get_dacInterpolation 1 $slice1_enable $data $mixerMode $slice0_enable $interpolation0 0 0 $band $ipType $datapath]
  }
  set_property enabled [lindex $interp_values 1] ${PARAM_VALUE.DAC_Interpolation_Mode01}

  if {$setup == 1} {
    set_property range [lindex $interp_values 0] ${PARAM_VALUE.DAC_Interpolation_Mode01}
  } else {
    if {$TileOn} {
      set_property range $mInterp ${PARAM_VALUE.DAC_Interpolation_Mode01}
    } else {
      set_property range "0" ${PARAM_VALUE.DAC_Interpolation_Mode01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Interpolation_Mode01 {PARAM_VALUE.DAC_Interpolation_Mode01 MODELPARAM_VALUE.C_DAC_Interpolation_Mode01} {
  set val [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Interpolation_Mode01}
}

proc update_PARAM_VALUE.DAC_Decoder_Mode01 {PARAM_VALUE.DAC_Decoder_Mode01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Decoder_Mode00 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Decoder_Mode01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerMode1    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
  set data1         [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set decoder0      [get_property value ${PARAM_VALUE.DAC_Decoder_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mDecoder      [get_property value ${PARAM_VALUE.mDAC_Decoder_Mode01}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set decode_values [get_nyquist 1 $slice1_enable $mixerMode1 0 $data1 $slice0_enable $decoder0 0 0 $band $sliceSum]
  set_property enabled [lindex $decode_values 1] ${PARAM_VALUE.DAC_Decoder_Mode01}

  if {$setup == 1} {
    set_property range [lindex $decode_values 0] ${PARAM_VALUE.DAC_Decoder_Mode01}
  } else {
     if {$TileOn} {
      set_property range $mDecoder ${PARAM_VALUE.DAC_Decoder_Mode01}
    } else {
      set_property range "0" ${PARAM_VALUE.DAC_Decoder_Mode01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Decoder_Mode01 {PARAM_VALUE.DAC_Decoder_Mode01 MODELPARAM_VALUE.C_DAC_Decoder_Mode01} {
  set val [get_property value ${PARAM_VALUE.DAC_Decoder_Mode01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Decoder_Mode01}
}

proc update_PARAM_VALUE.DAC_Mixer_Type01 {PARAM_VALUE.DAC_Mixer_Type01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Mixer_Type01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.DAC_Mode01} {
  set slice1_enable [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set data1         [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set mixerMode0    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mMixerType    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type01}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.DAC_Mode01}]

  set mixer_values [get_dacMixerType 1 $slice1_enable $data1 $slice0_enable $mixerMode0 0 0 $band $ipType $datapath]
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.DAC_Mixer_Type01}

  if {$setup == 1} {
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.DAC_Mixer_Type01}
  } else {
    if {$TileOn} {
      set_property range $mMixerType ${PARAM_VALUE.DAC_Mixer_Type01}
    } else {
      set_property range "3" ${PARAM_VALUE.DAC_Mixer_Type01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Mixer_Type01 {MODELPARAM_VALUE.C_DAC_Mixer_Type01 PARAM_VALUE.DAC_Mixer_Type01} {
  set val [get_property value ${PARAM_VALUE.DAC_Mixer_Type01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Mixer_Type01}
}

proc update_PARAM_VALUE.DAC_Mixer_Mode01 {PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.DAC_Mixer_Type01 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE PARAM_VALUE.DAC_Mode01} {
  set slice1_enable [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set data1         [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set mixerType1    [get_property value ${PARAM_VALUE.DAC_Mixer_Type01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mMixerMode    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.DAC_Mode01}]

  set mixer_values [get_dacMixerMode 1 $slice1_enable $data1 $mixerType1 $slice0_enable 0 $band $ipType $datapath]
  if {$setup == 1} {
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.DAC_Mixer_Mode01}
    set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.DAC_Mixer_Mode01}
  } else {
    if {$TileOn} {
      set_property range $mMixerMode ${PARAM_VALUE.DAC_Mixer_Mode01}
    } else {
      set_property range "0" ${PARAM_VALUE.DAC_Mixer_Mode01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Mixer_Mode01 {PARAM_VALUE.DAC_Mixer_Mode01 MODELPARAM_VALUE.C_DAC_Mixer_Mode01} {
  set val [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Mixer_Mode01}
}

proc update_PARAM_VALUE.DAC_Data_Width01 {PARAM_VALUE.DAC_Data_Width01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Data_Width00 PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.DAC_Interpolation_Mode01 PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Data_Width01 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE PROJECT_PARAM.SPEEDGRADE MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice1_enable  [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.DAC_Data_Width01}]
  set samp_rate      [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set sample_width0  [get_property value ${PARAM_VALUE.DAC_Data_Width00}]
  set data           [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set interpolation  [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode01}]
  set mixerMode      [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mDataWidth     [get_property value ${PARAM_VALUE.mDAC_Data_Width01}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set dataMode       [get_property value ${PARAM_VALUE.DAC_Mode01}]
  set rf_analyzer    [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]
  set speedgrade     ${PROJECT_PARAM.SPEEDGRADE}

  if {$setup == 1} {
    set myData [set_valid_dacDataWidths 1 $slice1_enable $samp_rate $sample_width $mixerMode $data $interpolation $slice0_enable $sample_width0 0 0 $band $ipType $dataMode $speedgrade $rf_analyzer]
    set_property enabled [lindex $myData 2] ${PARAM_VALUE.DAC_Data_Width01}
    set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.DAC_Data_Width01}
  } else {
    if {$TileOn} {
      set_property range $mDataWidth ${PARAM_VALUE.DAC_Data_Width01}
    } else {
      set_property range "16" ${PARAM_VALUE.DAC_Data_Width01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Data_Width01 {PARAM_VALUE.DAC_Data_Width01 MODELPARAM_VALUE.C_DAC_Data_Width01} {
  set val [get_property value ${PARAM_VALUE.DAC_Data_Width01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Data_Width01}
}

# update_PARAM_VALUE.DAC_NCO_Freq01 and update_PARAM_VALUE.DAC_NCO_Phase01
update_group {PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.mDAC_NCO_Freq01 PARAM_VALUE.mDAC_NCO_Phase01 PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE} {PARAM_VALUE.DAC_NCO_Freq01 PARAM_VALUE.DAC_NCO_Phase01} {
  set slice1_enable  [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerMode1     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
  set nco_freq1      [get_property value ${PARAM_VALUE.DAC_NCO_Freq01}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mNco_freq      [get_property value ${PARAM_VALUE.mDAC_NCO_Freq01}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set phase1         [get_property value ${PARAM_VALUE.DAC_NCO_Phase01}]
  set mNCOPhase      [get_property value ${PARAM_VALUE.mDAC_NCO_Phase01}]

  set_property range "-10.0,10.0" ${PARAM_VALUE.DAC_NCO_Freq01}
  set nco_frq_values [get_nco_settings 1 $slice1_enable $mixerMode1 $nco_freq1 $slice0_enable 0 $band]

  set nco_phase_values [get_nco_settings 1 $slice1_enable $mixerMode1 $phase1 $slice0_enable 0 $band]
  set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.DAC_NCO_Phase01}

  if {$setup == 1} {
    set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.DAC_NCO_Freq01}
    set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.DAC_NCO_Freq01}

    set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.DAC_NCO_Phase01}
  } else {
    if {$TileOn} {
      set_property value $mNco_freq ${PARAM_VALUE.DAC_NCO_Freq01}
      set_property value $mNCOPhase ${PARAM_VALUE.DAC_NCO_Phase01}
    } else {
      set_property value 0.0 ${PARAM_VALUE.DAC_NCO_Freq01}
      set_property value 0 ${PARAM_VALUE.DAC_NCO_Phase01}
    }
  }
}

# proc update_PARAM_VALUE.DAC_NCO_Freq01 {PARAM_VALUE.DAC_NCO_Freq01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.mDAC_NCO_Freq01 PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE} {
#   set slice1_enable  [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
#   set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
#   set mixerMode1     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
#   set nco_freq1      [get_property value ${PARAM_VALUE.DAC_NCO_Freq01}]
#   set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
#   set mNco_freq      [get_property value ${PARAM_VALUE.mDAC_NCO_Freq01}]
#   set band           [get_property value ${PARAM_VALUE.DAC0_Band}]

#   set_property range "-10.0,10.0" ${PARAM_VALUE.DAC_NCO_Freq01}
#   set nco_frq_values [get_nco_settings 1 $slice1_enable $mixerMode1 $nco_freq1 $slice0_enable 0 $band]

#   if {$setup == 1} {
#     set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.DAC_NCO_Freq01}
#     set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.DAC_NCO_Freq01}
#   } else {
#     if {$TileOn} {
#       set_property value $mNco_freq ${PARAM_VALUE.DAC_NCO_Freq01}
#     } else {
#       set_property value 0.0 ${PARAM_VALUE.DAC_NCO_Freq01}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_DAC_NCO_Freq01 {MODELPARAM_VALUE.C_DAC_NCO_Freq01 PARAM_VALUE.DAC_NCO_Freq01} {
  set val [get_property value ${PARAM_VALUE.DAC_NCO_Freq01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_NCO_Freq01}
}

# proc update_PARAM_VALUE.DAC_NCO_Phase01 {PARAM_VALUE.DAC_NCO_Phase01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_NCO_Phase01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE} {
#   set slice1_enable  [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
#   set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
#   set mixerMode1     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
#   set phase1         [get_property value ${PARAM_VALUE.DAC_NCO_Phase01}]
#   set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
#   set mNCOPhase      [get_property value ${PARAM_VALUE.mDAC_NCO_Phase01}]
#   set band           [get_property value ${PARAM_VALUE.DAC0_Band}]

#   set nco_phase_values [get_nco_settings 1 $slice1_enable $mixerMode1 $phase1 $slice0_enable 0 $band]
#   set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.DAC_NCO_Phase01}

#   if {$setup == 1} {
#     set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.DAC_NCO_Phase01}
#   } else {
#     if {$TileOn} {
#       set_property value $mNCOPhase ${PARAM_VALUE.DAC_NCO_Phase01}
#     } else {
#       set_property value 0 ${PARAM_VALUE.DAC_NCO_Phase01}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_DAC_NCO_Phase01 {MODELPARAM_VALUE.C_DAC_NCO_Phase01 PARAM_VALUE.DAC_NCO_Phase01} {
  set val [get_property value ${PARAM_VALUE.DAC_NCO_Phase01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_NCO_Phase01}
}

proc update_PARAM_VALUE.DAC_Neg_Quadrature01 {PARAM_VALUE.DAC_Neg_Quadrature01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Mixer_Type01 PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Neg_Quadrature01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE} {
  set slice1_enable  [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerType1     [get_property value ${PARAM_VALUE.DAC_Mixer_Type01}]
  set data1          [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set negQuad1       [get_property value ${PARAM_VALUE.DAC_Neg_Quadrature01}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mNegQuad       [get_property value ${PARAM_VALUE.mDAC_Neg_Quadrature01}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]

  set neg_quad_values [get_neg_quad 1 $slice1_enable $mixerType1 $data1 $negQuad1 $slice0_enable 0 $band]
  set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.DAC_Neg_Quadrature01}

  if {$setup == 1} {
    set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.DAC_Neg_Quadrature01}
  } else {
    if {$TileOn} {
      set_property value $mNegQuad ${PARAM_VALUE.DAC_Neg_Quadrature01}
    } else {
      set_property value false ${PARAM_VALUE.DAC_Neg_Quadrature01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Neg_Quadrature01 {MODELPARAM_VALUE.C_DAC_Neg_Quadrature01 PARAM_VALUE.DAC_Neg_Quadrature01} {
  set val [get_property value ${PARAM_VALUE.DAC_Neg_Quadrature01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Neg_Quadrature01}
}

proc update_PARAM_VALUE.DAC_Coarse_Mixer_Freq01 {PARAM_VALUE.DAC_Coarse_Mixer_Freq01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Mixer_Type01 PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Coarse_Mixer_Freq01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type} {
  set slice1_enable [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerType1    [get_property value ${PARAM_VALUE.DAC_Mixer_Type01}]
  set mixerMode     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mFreq         [get_property value ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq01}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  set frq_values [get_coarse_settings 1 $slice1_enable $mixerType1 $mixerMode $slice0_enable 0 $band $ipType]
  set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.DAC_Coarse_Mixer_Freq01}

  if {$setup == 1} {
    set_property range [lindex $frq_values 0] ${PARAM_VALUE.DAC_Coarse_Mixer_Freq01}
  } else {
    if {$TileOn} {
      set_property range_value "$mFreq, [get_property range ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq01}]" ${PARAM_VALUE.DAC_Coarse_Mixer_Freq01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Coarse_Mixer_Freq01 {MODELPARAM_VALUE.C_DAC_Coarse_Mixer_Freq01 PARAM_VALUE.DAC_Coarse_Mixer_Freq01} {
  set val [get_property value ${PARAM_VALUE.DAC_Coarse_Mixer_Freq01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Coarse_Mixer_Freq01}
}

proc update_PARAM_VALUE.DAC_Nyquist01 {PARAM_VALUE.DAC_Nyquist01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Nyquist00 PARAM_VALUE.mDAC_Nyquist01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerMode1    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
  set data1         [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set nyquist0      [get_property value ${PARAM_VALUE.DAC_Nyquist00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mNyquist      [get_property value ${PARAM_VALUE.mDAC_Nyquist01}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set nyquist_values [get_nyquist 1 $slice1_enable $mixerMode1 0 $data1 $slice0_enable $nyquist0 0 0 $band $sliceSum]
  set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.DAC_Nyquist01}

  if {$setup == 1} {
    set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.DAC_Nyquist01}
  } else {
    if {$TileOn} {
      set_property range $mNyquist ${PARAM_VALUE.DAC_Nyquist01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Nyquist01 {PARAM_VALUE.DAC_Nyquist01 MODELPARAM_VALUE.C_DAC_Nyquist01} {
  set val [get_property value ${PARAM_VALUE.DAC_Nyquist01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Nyquist01}
}

proc update_PARAM_VALUE.DAC_Mode01 {PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_DAC0_Slices PROJECT_PARAM.DEVICE} {
  set slice1_enable [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mode          [get_property value ${PARAM_VALUE.DAC_Mode01}]
  set mode0         [get_property value ${PARAM_VALUE.DAC_Mode00}]
  set data          [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mMode         [get_property value ${PARAM_VALUE.mDAC_Mode01}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$ipType > 1} {
    if {$setup == 1} {
      set mode [get_dataPathMode 1 $slice1_enable $mode $data $band $slice0_enable $mode0 0 0 $sliceSum]
      set_property enabled [lindex $mode 0] ${PARAM_VALUE.DAC_Mode01}
      set_property range [lindex $mode 1] ${PARAM_VALUE.DAC_Mode01}
    } else {
      if {$TileOn} {
        set_property range_value "$mMode, [get_property range ${PARAM_VALUE.mDAC_Mode01}]" ${PARAM_VALUE.DAC_Mode01}
      }
    }
  } else {
    set_property value 0 ${PARAM_VALUE.DAC_Mode01}
    set_property enabled false ${PARAM_VALUE.DAC_Mode01}
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Mode01 {PARAM_VALUE.DAC_Mode01 MODELPARAM_VALUE.C_DAC_Mode01} {
  set val [get_property value ${PARAM_VALUE.DAC_Mode01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Mode01}
}

proc update_PARAM_VALUE.DAC_RESERVED_1_01 {PARAM_VALUE.DAC_RESERVED_1_01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Interpolation_Mode01 PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_RESERVED_1_01 PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set mixerMode      [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
  set interpolation  [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode01}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mLM            [get_property value ${PARAM_VALUE.mDAC_RESERVED_1_01}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set mode           [get_property value ${PARAM_VALUE.DAC_Mode01}]
  set vnc_enables    [get_property value ${PARAM_VALUE.RESERVED_3}]

  set dac_ll_enable [get_vnc_en_dac_ll $ipType $vnc_enables]  
  set enableVal [get_ll $slice0_enable $mixerMode $interpolation $ipType $mode $dac_ll_enable]

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.DAC_RESERVED_1_01}
    if {!$enableVal} {
      # If property not enabled set back to 0
      set_property value 0 ${PARAM_VALUE.DAC_RESERVED_1_01}
    }
  } else {
    if {$TileOn} {
      set_property value $mLM ${PARAM_VALUE.DAC_RESERVED_1_01}
    } else {
      set_property value 0 ${PARAM_VALUE.DAC_RESERVED_1_01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_RESERVED_1_01 {PARAM_VALUE.DAC_RESERVED_1_01 MODELPARAM_VALUE.C_DAC_RESERVED_1_01} {
  set val [get_property value ${PARAM_VALUE.DAC_RESERVED_1_01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_RESERVED_1_01}
}

proc update_PARAM_VALUE.DAC_TDD_RTS01 {PARAM_VALUE.DAC_TDD_RTS01 PARAM_VALUE.DAC_Mixer_Type01 PARAM_VALUE.mDAC_TDD_RTS01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.DAC_Mixer_Type01}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mDAC_TDD_RTS01}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.DAC_TDD_RTS01}
    if {!$enableVal} {
      set_property value 0 ${PARAM_VALUE.DAC_TDD_RTS01}
    }
  } else {
    if {$TileOn} {
      set_property value $mTDD_RTS ${PARAM_VALUE.DAC_TDD_RTS01}
    } else {
      set_property value 0 ${PARAM_VALUE.DAC_TDD_RTS01}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_TDD_RTS01 {PARAM_VALUE.DAC_TDD_RTS01 MODELPARAM_VALUE.C_DAC_TDD_RTS01} {
  set val [get_property value ${PARAM_VALUE.DAC_TDD_RTS01}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_TDD_RTS01}
}

# ****************************************************

# ************** Slice 2 Tab *************************
proc update_PARAM_VALUE.DAC_Slice02_Enable {PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Data_Type00} {
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set data0         [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set mEnable       [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$sliceSum == 2} {
    # Case for Fastnet devices with 2 slices in a Tile
    set enable_list [get_dacEnable 2 $slice2_enable $slice0_enable $data0 0 0 $band $sliceSum]
  } else {
    set enable_list [get_dacEnable 2 $slice2_enable 0 0 0 0 $band $sliceSum]
  }
  set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.DAC_Slice02_Enable}

  if {$setup == 0} {
    if {$TileOn} {
      set_property value $mEnable ${PARAM_VALUE.DAC_Slice02_Enable}
    } else {
      set_property value false ${PARAM_VALUE.DAC_Slice02_Enable}
    }
  } else {
    set_property value [lindex $enable_list 0] ${PARAM_VALUE.DAC_Slice02_Enable}
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Slice02_Enable {PARAM_VALUE.DAC_Slice02_Enable MODELPARAM_VALUE.C_DAC_Slice02_Enable} {
  set val [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Slice02_Enable}
}

proc update_PARAM_VALUE.DAC_Invsinc_Ctrl02 {PARAM_VALUE.DAC_Invsinc_Ctrl02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.mDAC_Invsinc_Ctrl02 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En} {
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mInvSync      [get_property value ${PARAM_VALUE.mDAC_Invsinc_Ctrl02}]

  if {!($slice2_enable)} {
    set_property enabled false ${PARAM_VALUE.DAC_Invsinc_Ctrl02}
    set_property value false ${PARAM_VALUE.DAC_Invsinc_Ctrl02}
  } else {
    set_property enabled true ${PARAM_VALUE.DAC_Invsinc_Ctrl02}
  }
  if {$setup == 0} {
    if {$TileOn} {
      set_property value $mInvSync ${PARAM_VALUE.DAC_Invsinc_Ctrl02}
    } else {
      set_property value false ${PARAM_VALUE.DAC_Invsinc_Ctrl02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Invsinc_Ctrl02 {PARAM_VALUE.DAC_Invsinc_Ctrl02 MODELPARAM_VALUE.C_DAC_Invsinc_Ctrl02} {
  set val [get_property value ${PARAM_VALUE.DAC_Invsinc_Ctrl02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Invsinc_Ctrl02}
}


proc update_PARAM_VALUE.DAC_Data_Type02 {PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mData         [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set data0         [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$sliceSum == 1} {
  	set data_values [list "0" "true"]
  } elseif {$sliceSum == 2} {
    # Case for Fastnet devices with 2 slices in a Tile
    set data_values [get_dacDataFastnet 2 $slice2_enable $slice0_enable $data0 0 0 $band]
  } else {
    set data_values [get_dacData 2 $slice2_enable $slice0_enable $data0 0 0 $band]
  }

  set_property enabled [lindex $data_values 1] ${PARAM_VALUE.DAC_Data_Type02}
  if {$setup == 1} {
    set_property range [lindex $data_values 0] ${PARAM_VALUE.DAC_Data_Type02}
  } else {
    if {$TileOn} {
      set_property range $mData ${PARAM_VALUE.DAC_Data_Type02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Data_Type02 {PARAM_VALUE.DAC_Data_Type02 MODELPARAM_VALUE.C_DAC_Data_Type02} {
  set val [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Data_Type02}
}

proc update_PARAM_VALUE.DAC_Interpolation_Mode02 {PARAM_VALUE.DAC_Interpolation_Mode02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Interpolation_Mode00 PARAM_VALUE.mDAC_Interpolation_Mode02 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.DAC_Mode02} {
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set mixerMode     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set interp0       [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mInterp       [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode02}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
  set datapath      [get_property value ${PARAM_VALUE.DAC_Mode02}]

  if {$sliceSum == 2} {
    set interp_values [get_dacInterpolationFastnet 2 $slice2_enable $data $mixerMode $slice0_enable $interp0 0 0 $band $datapath]
  } else {
    set interp_values [get_dacInterpolation 2 $slice2_enable $data $mixerMode $slice0_enable $interp0 0 0 $band $ipType $datapath]
  }
  set_property enabled [lindex $interp_values 1] ${PARAM_VALUE.DAC_Interpolation_Mode02}

  if {$setup == 1} {
    set_property range [lindex $interp_values 0] ${PARAM_VALUE.DAC_Interpolation_Mode02}
  } else {
    if {$TileOn} {
      set_property range $mInterp ${PARAM_VALUE.DAC_Interpolation_Mode02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Interpolation_Mode02 {PARAM_VALUE.DAC_Interpolation_Mode02 MODELPARAM_VALUE.C_DAC_Interpolation_Mode02} {
  set val [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Interpolation_Mode02}
}

proc update_PARAM_VALUE.DAC_Decoder_Mode02 {PARAM_VALUE.DAC_Decoder_Mode02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.mDAC_Decoder_Mode02 PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Decoder_Mode00 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerMode2    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set data2         [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set decoder0      [get_property value ${PARAM_VALUE.DAC_Decoder_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mDecoder      [get_property value ${PARAM_VALUE.mDAC_Decoder_Mode02}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set decode_values [get_nyquist 2 $slice2_enable $mixerMode2 0 $data2 $slice0_enable $decoder0 0 0 $band $sliceSum]

  set_property enabled [lindex $decode_values 1] ${PARAM_VALUE.DAC_Decoder_Mode02}

  if {$setup == 1} {
    set_property range [lindex $decode_values 0] ${PARAM_VALUE.DAC_Decoder_Mode02}
  } else {
    if {$TileOn} {
      set_property range $mDecoder ${PARAM_VALUE.DAC_Decoder_Mode02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Decoder_Mode02 {PARAM_VALUE.DAC_Decoder_Mode02 MODELPARAM_VALUE.C_DAC_Decoder_Mode02} {
  set val [get_property value ${PARAM_VALUE.DAC_Decoder_Mode02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Decoder_Mode02}
}

proc update_PARAM_VALUE.DAC_Mixer_Type02 {PARAM_VALUE.DAC_Mixer_Type02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.mDAC_Mixer_Type02 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.DAC_Mode02} {
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set data2         [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set mixerMode0    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mMixerType    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type02}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
  set datapath      [get_property value ${PARAM_VALUE.DAC_Mode02}]

  if {$sliceSum == 2 && $band == 0} {
    set mixer_values [get_dacMixerType 1 $slice2_enable $data2 $slice0_enable $mixerMode0 0 0 $band $ipType $datapath]
  } else {
    set mixer_values [get_dacMixerType 2 $slice2_enable $data2 $slice0_enable $mixerMode0 0 0 $band $ipType $datapath]
  }
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.DAC_Mixer_Type02}

  if {$setup == 1} {
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.DAC_Mixer_Type02}
  } else {
    if {$TileOn} {
      set_property range $mMixerType ${PARAM_VALUE.DAC_Mixer_Type02}
    } else {
      set_property range "3" ${PARAM_VALUE.DAC_Mixer_Type02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Mixer_Type02 {MODELPARAM_VALUE.C_DAC_Mixer_Type02 PARAM_VALUE.DAC_Mixer_Type02} {
  set val [get_property value ${PARAM_VALUE.DAC_Mixer_Type02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Mixer_Type02}
}

proc update_PARAM_VALUE.DAC_Mixer_Mode02 {PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC_Mixer_Type02 PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.DAC_Mode02} {
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set data2         [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set mixerType2    [get_property value ${PARAM_VALUE.DAC_Mixer_Type02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mMixerMode    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.DAC_Mode02}]

  if {$sliceSum == 2 && $band == 0} {
    set mixer_values [get_dacMixerMode 1 $slice2_enable $data2 $mixerType2 $slice0_enable 0 $band $ipType $datapath]
  } else {
    set mixer_values [get_dacMixerMode 2 $slice2_enable $data2 $mixerType2 $slice0_enable 0 $band $ipType $datapath]
  }
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.DAC_Mixer_Mode02}

  if {$setup == 1} {
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.DAC_Mixer_Mode02}
  } else {
    if {$TileOn} {
      set_property range $mMixerMode ${PARAM_VALUE.DAC_Mixer_Mode02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Mixer_Mode02 {PARAM_VALUE.DAC_Mixer_Mode02 MODELPARAM_VALUE.C_DAC_Mixer_Mode02} {
  set val [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Mixer_Mode02}
}

proc update_PARAM_VALUE.DAC_Data_Width02 {PARAM_VALUE.DAC_Data_Width02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC_Interpolation_Mode02 PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.mDAC_Data_Width02 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Data_Width00 PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.SPEEDGRADE MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.DAC_Data_Width02}]
  set samp_rate     [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set data          [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set interpolation [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode02}]
  set mixerMode     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set sample_width0 [get_property value ${PARAM_VALUE.DAC_Data_Width00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mDataWidth    [get_property value ${PARAM_VALUE.mDAC_Data_Width02}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set dataMode      [get_property value ${PARAM_VALUE.DAC_Mode02}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]
  set speedgrade    ${PROJECT_PARAM.SPEEDGRADE}

  if {$setup == 1} {
    if {$sliceSum == 2 && $band == 0} {
      set myData [set_valid_dacDataWidths 1 $slice2_enable $samp_rate $sample_width $mixerMode $data $interpolation $slice0_enable $sample_width0 0 0 $band $ipType $dataMode $speedgrade $rf_analyzer]
    } else {
      set myData [set_valid_dacDataWidths 2 $slice2_enable $samp_rate $sample_width $mixerMode $data $interpolation $slice0_enable $sample_width0 0 0 $band $ipType $dataMode $speedgrade $rf_analyzer]
    }
    set_property enabled [lindex $myData 2] ${PARAM_VALUE.DAC_Data_Width02}
    set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.DAC_Data_Width02}
  } else {
    if {$TileOn} {
      set_property range $mDataWidth ${PARAM_VALUE.DAC_Data_Width02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Data_Width02 {PARAM_VALUE.DAC_Data_Width02 MODELPARAM_VALUE.C_DAC_Data_Width02} {
  set val [get_property value ${PARAM_VALUE.DAC_Data_Width02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Data_Width02}
}


# update_PARAM_VALUE.DAC_NCO_Freq02 and update_PARAM_VALUE.DAC_NCO_Phase02
update_group {PARAM_VALUE.DAC_NCO_Freq02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.mDAC_NCO_Freq02 PARAM_VALUE.mDAC_NCO_Phase02 PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE} {PARAM_VALUE.DAC_NCO_Freq02 PARAM_VALUE.DAC_NCO_Phase02} {
  set slice2_enable  [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerMode2     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set nco_freq2      [get_property value ${PARAM_VALUE.DAC_NCO_Freq02}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mNco_freq      [get_property value ${PARAM_VALUE.mDAC_NCO_Freq02}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set phase2         [get_property value ${PARAM_VALUE.DAC_NCO_Phase02}]
  set mNCOPhase      [get_property value ${PARAM_VALUE.mDAC_NCO_Phase02}]

  set_property range "-10.0,10.0" ${PARAM_VALUE.DAC_NCO_Freq02}
  set nco_frq_values [get_nco_settings 2 $slice2_enable $mixerMode2 $nco_freq2 $slice0_enable 0 $band]
  set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.DAC_NCO_Freq02}

  set nco_phase_values [get_nco_settings 2 $slice2_enable $mixerMode2 $phase2 $slice0_enable 0 $band]
  set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.DAC_NCO_Phase02}

  if {$setup == 0} {
    if {$TileOn} {
      set_property value $mNco_freq ${PARAM_VALUE.DAC_NCO_Freq02}
      set_property value $mNCOPhase ${PARAM_VALUE.DAC_NCO_Phase02}
    } else {
      set_property value 0 ${PARAM_VALUE.DAC_NCO_Phase02}
    }
  }
}

# proc update_PARAM_VALUE.DAC_NCO_Freq02 {PARAM_VALUE.DAC_NCO_Freq02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.mDAC_NCO_Freq02 PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE} {
#   set slice2_enable  [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
#   set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
#   set mixerMode2     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
#   set nco_freq2      [get_property value ${PARAM_VALUE.DAC_NCO_Freq02}]
#   set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
#   set mNco_freq      [get_property value ${PARAM_VALUE.mDAC_NCO_Freq02}]
#   set band           [get_property value ${PARAM_VALUE.DAC0_Band}]

#   set_property range "-10.0,10.0" ${PARAM_VALUE.DAC_NCO_Freq02}
#   set nco_frq_values [get_nco_settings 2 $slice2_enable $mixerMode2 $nco_freq2 $slice0_enable 0 $band]
#   set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.DAC_NCO_Freq02}

#   if {$setup == 0} {
#     if {$TileOn} {
#       set_property value $mNco_freq ${PARAM_VALUE.DAC_NCO_Freq02}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_DAC_NCO_Freq02 {MODELPARAM_VALUE.C_DAC_NCO_Freq02 PARAM_VALUE.DAC_NCO_Freq02} {
  set val [get_property value ${PARAM_VALUE.DAC_NCO_Freq02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_NCO_Freq02}
}

# proc update_PARAM_VALUE.DAC_NCO_Phase02 {PARAM_VALUE.DAC_NCO_Phase02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_NCO_Phase02 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE} {
#   set slice2_enable  [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
#   set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
#   set mixerMode2     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
#   set phase2         [get_property value ${PARAM_VALUE.DAC_NCO_Phase02}]
#   set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
#   set mNCOPhase      [get_property value ${PARAM_VALUE.mDAC_NCO_Phase02}]
#   set band           [get_property value ${PARAM_VALUE.DAC0_Band}]

#   set nco_phase_values [get_nco_settings 2 $slice2_enable $mixerMode2 $phase2 $slice0_enable 0 $band]
#   set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.DAC_NCO_Phase02}

#   if {$setup == 0} {
#     if {$TileOn} {
#       set_property value $mNCOPhase ${PARAM_VALUE.DAC_NCO_Phase02}
#     } else {
#       set_property value 0 ${PARAM_VALUE.DAC_NCO_Phase02}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_DAC_NCO_Phase02 {MODELPARAM_VALUE.C_DAC_NCO_Phase02 PARAM_VALUE.DAC_NCO_Phase02} {
  set val [get_property value ${PARAM_VALUE.DAC_NCO_Phase02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_NCO_Phase02}
}

proc update_PARAM_VALUE.DAC_Neg_Quadrature02 {PARAM_VALUE.DAC_Neg_Quadrature02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Mixer_Type02 PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Neg_Quadrature02 PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE} {
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerType2    [get_property value ${PARAM_VALUE.DAC_Mixer_Type02}]
  set data2         [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set negQuad2      [get_property value ${PARAM_VALUE.DAC_Neg_Quadrature02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mNegQuad      [get_property value ${PARAM_VALUE.mDAC_Neg_Quadrature02}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]

  set neg_quad_values [get_neg_quad 2 $slice2_enable $mixerType2 $data2 $negQuad2 $slice0_enable 0 $band]
  set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.DAC_Neg_Quadrature02}

  if {$setup == 1} {
    set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.DAC_Neg_Quadrature02}
  } else {
    if {$TileOn} {
      set_property value $mNegQuad ${PARAM_VALUE.DAC_Neg_Quadrature02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Neg_Quadrature02 {MODELPARAM_VALUE.C_DAC_Neg_Quadrature02 PARAM_VALUE.DAC_Neg_Quadrature02} {
  set val [get_property value ${PARAM_VALUE.DAC_Neg_Quadrature02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Neg_Quadrature02}
}

proc update_PARAM_VALUE.DAC_Coarse_Mixer_Freq02 {PARAM_VALUE.DAC_Coarse_Mixer_Freq02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Mixer_Type02 PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.mDAC_Coarse_Mixer_Freq02 PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type} {
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerType2    [get_property value ${PARAM_VALUE.DAC_Mixer_Type02}]
  set mixerMode     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mFreq         [get_property value ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq02}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  set frq_values [get_coarse_settings 2 $slice2_enable $mixerType2 $mixerMode $slice0_enable 0 $band $ipType]
  set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.DAC_Coarse_Mixer_Freq02}

  if {$setup == 1} {
    set_property range [lindex $frq_values 0] ${PARAM_VALUE.DAC_Coarse_Mixer_Freq02}
  } else {
    if {$TileOn} {
      set_property range_value "$mFreq, [get_property range ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq02}]" ${PARAM_VALUE.DAC_Coarse_Mixer_Freq02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Coarse_Mixer_Freq02 {MODELPARAM_VALUE.C_DAC_Coarse_Mixer_Freq02 PARAM_VALUE.DAC_Coarse_Mixer_Freq02 } {
  set val [get_property value ${PARAM_VALUE.DAC_Coarse_Mixer_Freq02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Coarse_Mixer_Freq02}
}

proc update_PARAM_VALUE.DAC_Nyquist02 {PARAM_VALUE.DAC_Nyquist02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.mDAC_Nyquist02 PARAM_VALUE.DAC_Nyquist00 PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mixerMode2    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set data2         [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set nyquist0      [get_property value ${PARAM_VALUE.DAC_Nyquist00}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mNyquist      [get_property value ${PARAM_VALUE.mDAC_Nyquist02}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set nyquist_values [get_nyquist 2 $slice2_enable $mixerMode2 0 $data2 $slice0_enable $nyquist0 0 0 $band $sliceSum]

  set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.DAC_Nyquist02}

  if {$setup == 1} {
    set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.DAC_Nyquist02}
  } else {
    if {$TileOn} {
      set_property range $mNyquist ${PARAM_VALUE.DAC_Nyquist02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Nyquist02 {PARAM_VALUE.DAC_Nyquist02 MODELPARAM_VALUE.C_DAC_Nyquist02} {
  set val [get_property value ${PARAM_VALUE.DAC_Nyquist02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Nyquist02}
}

proc update_PARAM_VALUE.DAC_Mode02 {PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mode          [get_property value ${PARAM_VALUE.DAC_Mode02}]
  set mode0         [get_property value ${PARAM_VALUE.DAC_Mode00}]
  set data          [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mMode         [get_property value ${PARAM_VALUE.mDAC_Mode02}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$ipType > 1} {
    if {$setup == 1} {
      set mode [get_dataPathMode 2 $slice2_enable $mode $data $band $slice0_enable $mode0 0 0 $sliceSum]
      set_property enabled [lindex $mode 0] ${PARAM_VALUE.DAC_Mode02}
      set_property range [lindex $mode 1] ${PARAM_VALUE.DAC_Mode02}
    } else {
      if {$TileOn} {
        set_property range_value "$mMode, [get_property range ${PARAM_VALUE.mDAC_Mode02}]" ${PARAM_VALUE.DAC_Mode02}
      }
    }
  } else {
    set_property value 0 ${PARAM_VALUE.DAC_Mode02}
    set_property enabled false ${PARAM_VALUE.DAC_Mode02}
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Mode02 {PARAM_VALUE.DAC_Mode02 MODELPARAM_VALUE.C_DAC_Mode02} {
  set val [get_property value ${PARAM_VALUE.DAC_Mode02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Mode02}
}

proc update_PARAM_VALUE.DAC_RESERVED_1_02 {PARAM_VALUE.DAC_RESERVED_1_02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Interpolation_Mode02 PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_RESERVED_1_02 PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set mixerMode      [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set interpolation  [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode02}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mLM            [get_property value ${PARAM_VALUE.mDAC_RESERVED_1_02}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set mode           [get_property value ${PARAM_VALUE.DAC_Mode02}]
  set vnc_enables    [get_property value ${PARAM_VALUE.RESERVED_3}]

  set dac_ll_enable [get_vnc_en_dac_ll $ipType $vnc_enables]  
  set enableVal [get_ll $slice0_enable $mixerMode $interpolation $ipType $mode $dac_ll_enable]

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.DAC_RESERVED_1_02}
    if {!$enableVal} {
      # If property not enabled set back to 0
      set_property value 0 ${PARAM_VALUE.DAC_RESERVED_1_02}
    }
  } else {
    if {$TileOn} {
      set_property value $mLM ${PARAM_VALUE.DAC_RESERVED_1_02}
    } else {
      set_property value 0 ${PARAM_VALUE.DAC_RESERVED_1_02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_RESERVED_1_02 {PARAM_VALUE.DAC_RESERVED_1_02 MODELPARAM_VALUE.C_DAC_RESERVED_1_02} {
  set val [get_property value ${PARAM_VALUE.DAC_RESERVED_1_02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_RESERVED_1_02}
}

proc update_PARAM_VALUE.DAC_TDD_RTS02 {PARAM_VALUE.DAC_TDD_RTS02 PARAM_VALUE.DAC_Mixer_Type02 PARAM_VALUE.mDAC_TDD_RTS02 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.DAC_Mixer_Type02}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mDAC_TDD_RTS02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.DAC_TDD_RTS02}
    if {!$enableVal} {
      set_property value 0 ${PARAM_VALUE.DAC_TDD_RTS02}
    }
  } else {
    if {$TileOn} {
      set_property value $mTDD_RTS ${PARAM_VALUE.DAC_TDD_RTS02}
    } else {
      set_property value 0 ${PARAM_VALUE.DAC_TDD_RTS02}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_TDD_RTS02 {PARAM_VALUE.DAC_TDD_RTS02 MODELPARAM_VALUE.C_DAC_TDD_RTS02} {
  set val [get_property value ${PARAM_VALUE.DAC_TDD_RTS02}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_TDD_RTS02}
}

# ****************************************************

# ************** Slice 3 Tab *************************
proc update_PARAM_VALUE.DAC_Slice03_Enable {PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set data0         [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set data2         [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set mEnable       [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set enable_list [get_dacEnable 3 $slice3_enable $slice0_enable $data0 $slice2_enable $data2 $band $sliceSum]
  set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.DAC_Slice03_Enable}

  if {$setup == 0} {
    if {$TileOn} {
      set_property value $mEnable ${PARAM_VALUE.DAC_Slice03_Enable}
    } else {
      set_property value false ${PARAM_VALUE.DAC_Slice03_Enable}
    }
  } else {
    set_property value [lindex $enable_list 0] ${PARAM_VALUE.DAC_Slice03_Enable}
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Slice03_Enable {PARAM_VALUE.DAC_Slice03_Enable MODELPARAM_VALUE.C_DAC_Slice03_Enable} {
  set val [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Slice03_Enable}
}

proc update_PARAM_VALUE.DAC_Invsinc_Ctrl03 {PARAM_VALUE.DAC_Invsinc_Ctrl03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC_Invsinc_Ctrl02 PARAM_VALUE.mDAC_Invsinc_Ctrl03 PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup} {
  set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set data_type2    [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set sinc2         [get_property value ${PARAM_VALUE.DAC_Invsinc_Ctrl02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mInvSync      [get_property value ${PARAM_VALUE.mDAC_Invsinc_Ctrl03}]

  if {!($slice3_enable)} {
    set_property enabled false ${PARAM_VALUE.DAC_Invsinc_Ctrl03}
    set_property value false ${PARAM_VALUE.DAC_Invsinc_Ctrl03}
  } else {
    if {$setup == 1} {
      if {$data_type2 == 1 && $slice2_enable} {
        set_property value $sinc2 ${PARAM_VALUE.DAC_Invsinc_Ctrl03}
        set_property enabled false ${PARAM_VALUE.DAC_Invsinc_Ctrl03}
      } else {
        set_property enabled true ${PARAM_VALUE.DAC_Invsinc_Ctrl03}
      }
    } else {
      set_property enabled true ${PARAM_VALUE.DAC_Invsinc_Ctrl03}
      if {$TileOn} {
        set_property value $mInvSync ${PARAM_VALUE.DAC_Invsinc_Ctrl03}
      } else {
        set_property value false ${PARAM_VALUE.DAC_Invsinc_Ctrl03}
      }
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Invsinc_Ctrl03 {PARAM_VALUE.DAC_Invsinc_Ctrl03 MODELPARAM_VALUE.C_DAC_Invsinc_Ctrl03} {
  set val [get_property value ${PARAM_VALUE.DAC_Invsinc_Ctrl03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Invsinc_Ctrl03}
}

proc update_PARAM_VALUE.DAC_Data_Type03 {PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set data0         [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set data2         [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mData         [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$sliceSum == 1} {
  	set data_values [list "0" "true"]
  } elseif {$sliceSum == 2} {
    set data_values [get_dacDataFastnet 3 $slice3_enable $slice0_enable $data0 $slice2_enable $data2 $band]
  } else {
    set data_values [get_dacData 3 $slice3_enable $slice0_enable $data0 $slice2_enable $data2 $band]
  }
  set_property enabled [lindex $data_values 1] ${PARAM_VALUE.DAC_Data_Type03}
  if {$setup == 1} {
    set_property range [lindex $data_values 0] ${PARAM_VALUE.DAC_Data_Type03}
  } else {
    if {$TileOn} {
      set_property range $mData ${PARAM_VALUE.DAC_Data_Type03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Data_Type03 {PARAM_VALUE.DAC_Data_Type03 MODELPARAM_VALUE.C_DAC_Data_Type03} {
  set val [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Data_Type03}
}

proc update_PARAM_VALUE.DAC_Interpolation_Mode03 {PARAM_VALUE.DAC_Interpolation_Mode03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.DAC_Interpolation_Mode02 PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Interpolation_Mode00 PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_Interpolation_Mode03 PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.DAC_Mode03} {
  set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
  set data          [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set interp2       [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mInterp       [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode03}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set interp0       [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode00}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
  set datapath      [get_property value ${PARAM_VALUE.DAC_Mode03}]

  if {$sliceSum == 2 && $band == 5} {
    set interp_values [get_dacInterpolationFastnet 3 $slice3_enable $data $mixerMode $slice0_enable $interp0 $slice2_enable $interp2 $band $datapath]
  } else {
    set interp_values [get_dacInterpolation 3 $slice3_enable $data $mixerMode $slice0_enable $interp0 $slice2_enable $interp2 $band $ipType $datapath]
  }
  set_property enabled [lindex $interp_values 1] ${PARAM_VALUE.DAC_Interpolation_Mode03}

  if {$setup == 1} {
    set_property range [lindex $interp_values 0] ${PARAM_VALUE.DAC_Interpolation_Mode03}
  } else {
    if {$TileOn} {
      set_property range $mInterp ${PARAM_VALUE.DAC_Interpolation_Mode03}
    } else {
      set_property range "0" ${PARAM_VALUE.DAC_Interpolation_Mode03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Interpolation_Mode03 {PARAM_VALUE.DAC_Interpolation_Mode03 MODELPARAM_VALUE.C_DAC_Interpolation_Mode03} {
  set val [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Interpolation_Mode03}
}

proc update_PARAM_VALUE.DAC_Decoder_Mode03 {PARAM_VALUE.DAC_Decoder_Mode03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Decoder_Mode00 PARAM_VALUE.DAC_Decoder_Mode02 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Decoder_Mode03 PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set mixerMode3    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
  set data3         [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set decoder0      [get_property value ${PARAM_VALUE.DAC_Decoder_Mode00}]
  set decoder2      [get_property value ${PARAM_VALUE.DAC_Decoder_Mode02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mDecoder      [get_property value ${PARAM_VALUE.mDAC_Decoder_Mode03}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set decode_values [get_nyquist 3 $slice3_enable $mixerMode3 0 $data3 $slice0_enable $decoder0 $slice2_enable $decoder2 $band $sliceSum]
  set_property enabled [lindex $decode_values 1] ${PARAM_VALUE.DAC_Decoder_Mode03}

  if {$setup == 1} {
    set_property range [lindex $decode_values 0] ${PARAM_VALUE.DAC_Decoder_Mode03}
  } else {
     if {$TileOn} {
      set_property range $mDecoder ${PARAM_VALUE.DAC_Decoder_Mode03}
    } else {
      set_property range "0" ${PARAM_VALUE.DAC_Decoder_Mode03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Decoder_Mode03 {PARAM_VALUE.DAC_Decoder_Mode03 MODELPARAM_VALUE.C_DAC_Decoder_Mode03} {
  set val [get_property value ${PARAM_VALUE.DAC_Decoder_Mode03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Decoder_Mode03}
}

proc update_PARAM_VALUE.DAC_Mixer_Type03 {PARAM_VALUE.DAC_Mixer_Type03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.mDAC_Mixer_Type03 PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.DAC_Mode03} {
  set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set data3         [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set mixerMode2    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mMixerType    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type03}]
  set mixerMode0    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.DAC_Mode03}]

  set mixer_values [get_dacMixerType 3 $slice3_enable $data3 $slice0_enable $mixerMode0 $slice2_enable $mixerMode2 $band $ipType $datapath]
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.DAC_Mixer_Type03}
  if {$setup == 1} {
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.DAC_Mixer_Type03}
  } else {
    if {$TileOn} {
      set_property range $mMixerType ${PARAM_VALUE.DAC_Mixer_Type03}
    } else {
      set_property range "3" ${PARAM_VALUE.DAC_Mixer_Type03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Mixer_Type03 {MODELPARAM_VALUE.C_DAC_Mixer_Type03 PARAM_VALUE.DAC_Mixer_Type03} {
  set val [get_property value ${PARAM_VALUE.DAC_Mixer_Type03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Mixer_Type03}
}

proc update_PARAM_VALUE.DAC_Mixer_Mode03 {PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.DAC_Mixer_Type03 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Mixer_Mode03 MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE PARAM_VALUE.DAC_Mode03} {
  set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set data3         [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set mixerType3    [get_property value ${PARAM_VALUE.DAC_Mixer_Type03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mMixerMode    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.DAC_Mode03}]

  set mixer_values [get_dacMixerMode 3 $slice3_enable $data3 $mixerType3 $slice0_enable $slice2_enable $band $ipType $datapath]
  if {$setup == 1} {
    set_property range [lindex $mixer_values 0] ${PARAM_VALUE.DAC_Mixer_Mode03}
    set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.DAC_Mixer_Mode03}
  } else {
    if {$TileOn} {
      set_property range $mMixerMode ${PARAM_VALUE.DAC_Mixer_Mode03}
    } else {
      set_property range "0" ${PARAM_VALUE.DAC_Mixer_Mode03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Mixer_Mode03 {PARAM_VALUE.DAC_Mixer_Mode03 MODELPARAM_VALUE.C_DAC_Mixer_Mode03} {
  set val [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Mixer_Mode03}
}

proc update_PARAM_VALUE.DAC_Data_Width03 {PARAM_VALUE.DAC_Data_Width03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Data_Width02 PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.DAC_Interpolation_Mode03 PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC_Data_Width00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Data_Width03 PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.PACKAGE PROJECT_PARAM.SPEEDGRADE MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice3_enable  [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enable  [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.DAC_Data_Width03}]
  set samp_rate      [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set sample_width0  [get_property value ${PARAM_VALUE.DAC_Data_Width00}]
  set sample_width2  [get_property value ${PARAM_VALUE.DAC_Data_Width02}]
  set data           [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set interpolation  [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode03}]
  set mixerMode      [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mDataWidth     [get_property value ${PARAM_VALUE.mDAC_Data_Width03}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set dataMode       [get_property value ${PARAM_VALUE.DAC_Mode03}]
  set rf_analyzer    [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]
  set speedgrade     ${PROJECT_PARAM.SPEEDGRADE}

  if {$setup == 1} {
    set myData [set_valid_dacDataWidths 3 $slice3_enable $samp_rate $sample_width $mixerMode $data $interpolation $slice0_enable $sample_width0 $slice2_enable $sample_width2 $band $ipType $dataMode $speedgrade $rf_analyzer]
    set_property enabled [lindex $myData 2] ${PARAM_VALUE.DAC_Data_Width03}
    set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.DAC_Data_Width03}
  } else {
    if {$TileOn} {
      set_property range $mDataWidth ${PARAM_VALUE.DAC_Data_Width03}
    } else {
      set_property range "16" ${PARAM_VALUE.DAC_Data_Width03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Data_Width03 {PARAM_VALUE.DAC_Data_Width03 MODELPARAM_VALUE.C_DAC_Data_Width03} {
  set val [get_property value ${PARAM_VALUE.DAC_Data_Width03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Data_Width03}
}

# update_PARAM_VALUE.DAC_NCO_Freq03 and update_PARAM_VALUE.DAC_NCO_Phase03
update_group {PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_NCO_Freq03 PARAM_VALUE.mDAC_NCO_Phase03 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE} {PARAM_VALUE.DAC_NCO_Freq03 PARAM_VALUE.DAC_NCO_Phase03} {
  set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set mixerMode3    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
  set nco_freq3     [get_property value ${PARAM_VALUE.DAC_NCO_Freq03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mNco_freq     [get_property value ${PARAM_VALUE.mDAC_NCO_Freq03}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set phase3        [get_property value ${PARAM_VALUE.DAC_NCO_Phase03}]
  set mNCOPhase     [get_property value ${PARAM_VALUE.mDAC_NCO_Phase03}]

  set_property range "-10.0,10.0" ${PARAM_VALUE.DAC_NCO_Freq03}
  set nco_frq_values [get_nco_settings 3 $slice3_enable $mixerMode3 $nco_freq3 $slice0_enable $slice2_enable $band]
  set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.DAC_NCO_Freq03}

  set nco_phase_values [get_nco_settings 3 $slice3_enable $mixerMode3 $phase3 $slice0_enable $slice2_enable $band]
  set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.DAC_NCO_Phase03}

  if {$setup == 1} {
    set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.DAC_NCO_Freq03}
    set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.DAC_NCO_Phase03}
  } else {
    if {$TileOn} {
      set_property value $mNco_freq ${PARAM_VALUE.DAC_NCO_Freq03}
      set_property value $mNCOPhase ${PARAM_VALUE.DAC_NCO_Phase03}
    } else {
      set_property value 0.0 ${PARAM_VALUE.DAC_NCO_Freq03}
      set_property value 0 ${PARAM_VALUE.DAC_NCO_Phase03}
    }
  }
}

# proc update_PARAM_VALUE.DAC_NCO_Freq03 {PARAM_VALUE.DAC_NCO_Freq03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_NCO_Freq03 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE} {
#   set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
#   set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
#   set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
#   set mixerMode3    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
#   set nco_freq3     [get_property value ${PARAM_VALUE.DAC_NCO_Freq03}]
#   set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
#   set mNco_freq     [get_property value ${PARAM_VALUE.mDAC_NCO_Freq03}]
#   set band          [get_property value ${PARAM_VALUE.DAC0_Band}]

#   set_property range "-10.0,10.0" ${PARAM_VALUE.DAC_NCO_Freq03}
#   set nco_frq_values [get_nco_settings 3 $slice3_enable $mixerMode3 $nco_freq3 $slice0_enable $slice2_enable $band]
#   set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.DAC_NCO_Freq03}

#   if {$setup == 1} {
#     set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.DAC_NCO_Freq03}
#   } else {
#     if {$TileOn} {
#       set_property value $mNco_freq ${PARAM_VALUE.DAC_NCO_Freq03}
#     } else {
#       set_property value 0.0 ${PARAM_VALUE.DAC_NCO_Freq03}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_DAC_NCO_Freq03 {MODELPARAM_VALUE.C_DAC_NCO_Freq03 PARAM_VALUE.DAC_NCO_Freq03} {
  set val [get_property value ${PARAM_VALUE.DAC_NCO_Freq03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_NCO_Freq03}
}

# proc update_PARAM_VALUE.DAC_NCO_Phase03 {PARAM_VALUE.DAC_NCO_Phase03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.mDAC_NCO_Phase03 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE} {
#   set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
#   set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
#   set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
#   set mixerMode3    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
#   set phase3        [get_property value ${PARAM_VALUE.DAC_NCO_Phase03}]
#   set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
#   set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
#   set mNCOPhase     [get_property value ${PARAM_VALUE.mDAC_NCO_Phase03}]
#   set band          [get_property value ${PARAM_VALUE.DAC0_Band}]

#   set nco_phase_values [get_nco_settings 3 $slice3_enable $mixerMode3 $phase3 $slice0_enable $slice2_enable $band]
#   set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.DAC_NCO_Phase03}

#   if {$setup == 1} {
#     set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.DAC_NCO_Phase03}
#   } else {
#     if {$TileOn} {
#       set_property value $mNCOPhase ${PARAM_VALUE.DAC_NCO_Phase03}
#     } else {
#       set_property value 0 ${PARAM_VALUE.DAC_NCO_Phase03}
#     }
#   }
# }

proc update_MODELPARAM_VALUE.C_DAC_NCO_Phase03 {MODELPARAM_VALUE.C_DAC_NCO_Phase03 PARAM_VALUE.DAC_NCO_Phase03} {
  set val [get_property value ${PARAM_VALUE.DAC_NCO_Phase03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_NCO_Phase03}
}

proc update_PARAM_VALUE.DAC_Neg_Quadrature03 {PARAM_VALUE.DAC_Neg_Quadrature03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mixer_Type03 PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Neg_Quadrature03 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE} {
  set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set mixerType3    [get_property value ${PARAM_VALUE.DAC_Mixer_Type03}]
  set negQuad3      [get_property value ${PARAM_VALUE.DAC_Neg_Quadrature03}]
  set data3         [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mNegQuad      [get_property value ${PARAM_VALUE.mDAC_Neg_Quadrature03}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]

  set neg_quad_values [get_neg_quad 3 $slice3_enable $mixerType3 $data3 $negQuad3 $slice0_enable $slice2_enable $band]
  set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.DAC_Neg_Quadrature03}

  if {$setup == 1} {
    set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.DAC_Neg_Quadrature03}
  } else {
    if {$TileOn} {
      set_property value $mNegQuad ${PARAM_VALUE.DAC_Neg_Quadrature03}
    } else {
      set_property value false ${PARAM_VALUE.DAC_Neg_Quadrature03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Neg_Quadrature03 {MODELPARAM_VALUE.C_DAC_Neg_Quadrature03 PARAM_VALUE.DAC_Neg_Quadrature03} {
  set val [get_property value ${PARAM_VALUE.DAC_Neg_Quadrature03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Neg_Quadrature03}
}

proc update_PARAM_VALUE.DAC_Coarse_Mixer_Freq03 {PARAM_VALUE.DAC_Coarse_Mixer_Freq03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mixer_Type03 PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.mDAC_Coarse_Mixer_Freq03 PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type} {
  set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set mixerType3    [get_property value ${PARAM_VALUE.DAC_Mixer_Type03}]
  set mixerMode     [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mFreq         [get_property value ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq03}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  set frq_values [get_coarse_settings 3 $slice3_enable $mixerType3 $mixerMode $slice0_enable $slice2_enable $band $ipType]
  set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.DAC_Coarse_Mixer_Freq03}

  if {$setup == 1} {
    set_property range [lindex $frq_values 0] ${PARAM_VALUE.DAC_Coarse_Mixer_Freq03}
  } else {
    if {$TileOn} {
      set_property range_value "$mFreq, [get_property range ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq03}]" ${PARAM_VALUE.DAC_Coarse_Mixer_Freq03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Coarse_Mixer_Freq03 {MODELPARAM_VALUE.C_DAC_Coarse_Mixer_Freq03 PARAM_VALUE.DAC_Coarse_Mixer_Freq03} {
  set val [get_property value ${PARAM_VALUE.DAC_Coarse_Mixer_Freq03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Coarse_Mixer_Freq03}
}

proc update_PARAM_VALUE.DAC_Nyquist03 {PARAM_VALUE.DAC_Nyquist03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Nyquist00 PARAM_VALUE.DAC_Nyquist02 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Nyquist03 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set mixerMode3    [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
  set dataType3     [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set nyquist0      [get_property value ${PARAM_VALUE.DAC_Nyquist00}]
  set nyquist2      [get_property value ${PARAM_VALUE.DAC_Nyquist02}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mNyquist      [get_property value ${PARAM_VALUE.mDAC_Nyquist03}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set nyquist_values [get_nyquist 3 $slice3_enable $mixerMode3 0 $dataType3 $slice0_enable $nyquist0 $slice2_enable $nyquist2 $band $sliceSum]
  set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.DAC_Nyquist03}

  if {$setup == 1} {
    set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.DAC_Nyquist03}
  } else {
    if {$TileOn} {
      set_property range $mNyquist ${PARAM_VALUE.DAC_Nyquist03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Nyquist03 {PARAM_VALUE.DAC_Nyquist03 MODELPARAM_VALUE.C_DAC_Nyquist03} {
  set val [get_property value ${PARAM_VALUE.DAC_Nyquist03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Nyquist03}
}

proc update_PARAM_VALUE.DAC_Mode03 {PARAM_VALUE.DAC_Mode03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC0_Band PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set mode          [get_property value ${PARAM_VALUE.DAC_Mode03}]
  set mode0         [get_property value ${PARAM_VALUE.DAC_Mode00}]
  set mode2         [get_property value ${PARAM_VALUE.DAC_Mode02}]
  set data          [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set mMode         [get_property value ${PARAM_VALUE.mDAC_Mode03}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band          [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$ipType > 1} {
    if {$setup == 1} {
      set mode [get_dataPathMode 3 $slice3_enable $mode $data $band $slice0_enable $mode0 $slice2_enable $mode2 $sliceSum]
      set_property enabled [lindex $mode 0] ${PARAM_VALUE.DAC_Mode03}
      set_property range [lindex $mode 1] ${PARAM_VALUE.DAC_Mode03}
    } else {
      if {$TileOn} {
        set_property range_value "$mMode, [get_property range ${PARAM_VALUE.mDAC_Mode03}]" ${PARAM_VALUE.DAC_Mode03}
      }
    }
  } else {
    set_property value 0 ${PARAM_VALUE.DAC_Mode03}
    set_property enabled false ${PARAM_VALUE.DAC_Mode03}
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Mode03 {PARAM_VALUE.DAC_Mode03 MODELPARAM_VALUE.C_DAC_Mode03} {
  set val [get_property value ${PARAM_VALUE.DAC_Mode03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Mode03}
}

proc update_PARAM_VALUE.DAC_RESERVED_1_03 {PARAM_VALUE.DAC_RESERVED_1_03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Interpolation_Mode03 PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC_Mode03 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.mDAC_RESERVED_1_03 PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable  [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set mixerMode      [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
  set interpolation  [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode03}]
  set setup          [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn         [get_property value ${PARAM_VALUE.DAC228_En}]
  set mLM            [get_property value ${PARAM_VALUE.mDAC_RESERVED_1_03}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set mode           [get_property value ${PARAM_VALUE.DAC_Mode03}]
  set vnc_enables    [get_property value ${PARAM_VALUE.RESERVED_3}]

  set dac_ll_enable [get_vnc_en_dac_ll $ipType $vnc_enables]  
  set enableVal [get_ll $slice0_enable $mixerMode $interpolation $ipType $mode $dac_ll_enable]

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.DAC_RESERVED_1_03}
    if {!$enableVal} {
      # If property not enabled set back to 0
      set_property value 0 ${PARAM_VALUE.DAC_RESERVED_1_03}
    }
  } else {
    if {$TileOn} {
      set_property value $mLM ${PARAM_VALUE.DAC_RESERVED_1_03}
    } else {
      set_property value 0 ${PARAM_VALUE.DAC_RESERVED_1_03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_RESERVED_1_03 {PARAM_VALUE.DAC_RESERVED_1_03 MODELPARAM_VALUE.C_DAC_RESERVED_1_03} {
  set val [get_property value ${PARAM_VALUE.DAC_RESERVED_1_03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_RESERVED_1_03}
}

proc update_PARAM_VALUE.DAC_TDD_RTS03 {PARAM_VALUE.DAC_TDD_RTS03 PARAM_VALUE.DAC_Mixer_Type03 PARAM_VALUE.mDAC_TDD_RTS03 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.DAC_Mixer_Type03}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mDAC_TDD_RTS03}]
  set setup         [get_property value ${PARAM_VALUE.Converter_Setup}]
  set TileOn        [get_property value ${PARAM_VALUE.DAC228_En}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  if {$setup == 1} {
    set_property enabled $enableVal ${PARAM_VALUE.DAC_TDD_RTS03}
    if {!$enableVal} {
      set_property value 0 ${PARAM_VALUE.DAC_TDD_RTS03}
    }
  } else {
    if {$TileOn} {
      set_property value $mTDD_RTS ${PARAM_VALUE.DAC_TDD_RTS03}
    } else {
      set_property value 0 ${PARAM_VALUE.DAC_TDD_RTS03}
    }
  }
}

proc update_MODELPARAM_VALUE.C_DAC_TDD_RTS03 {PARAM_VALUE.DAC_TDD_RTS03 MODELPARAM_VALUE.C_DAC_TDD_RTS03} {
  set val [get_property value ${PARAM_VALUE.DAC_TDD_RTS03}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_TDD_RTS03}
}

# ****************************************************



# --------------------------------------------------------------------------------
# ---------------------- Validate procs for Tile 4 -------------------------------
# --------------------------------------------------------------------------------
proc validate_PARAM_VALUE.DAC0_Fabric_Freq {PARAM_VALUE.DAC0_Fabric_Freq PARAM_VALUE.DAC0_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En} {
  set tile_enabled [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set freq [get_property value ${PARAM_VALUE.DAC0_Fabric_Freq}]

  if {$tile_enabled == 1 && $freq == 0.0} {
    set_property errmsg "Invalid configuration. Current settings do not generate the same AXI4-Stream clock frequency for all converters in tile" ${PARAM_VALUE.DAC0_Fabric_Freq}
  }
  return true
}

proc validate_PARAM_VALUE.DAC0_Band {PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice02_Enable} {
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set slice0_enabled [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]

  if {$band != 0 } {
    set result [validate_band $band $slice0_enabled $slice2_enabled]
    if {$result == 1} {
      set_property errmsg "Selected Multiband Mode requires slice 0 to be enabled" ${PARAM_VALUE.DAC0_Band}
    } elseif {$result == 2} {
      set_property errmsg "Selected Multiband Mode requires slice 2 to be enabled" ${PARAM_VALUE.DAC0_Band}
    } elseif {$result == 3} {
      set_property errmsg "Selected Multiband Mode requires slice 0 and 2 to be enabled" ${PARAM_VALUE.DAC0_Band}
    }
  }
  return true
}

proc validate_PARAM_VALUE.DAC_Data_Type00 {PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.DAC0_Band MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Data_Type02} {
  set data0          [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set data1          [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set data2          [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set slice0_enabled [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$slice0_enabled} {
    if {$sliceSum == 4} {
      set result [validate_data_types $data0 $slice1_enabled $data1]
    } else {
      set result [validate_data_types $data0 $slice2_enabled $data2]
    }
    # If the DAC is in multiband mode there is no need to validate
    if {$band == 0 || $band == 2} {
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to output I/Q data." ${PARAM_VALUE.DAC_Data_Type00}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 1 must also be set to I/Q data." ${PARAM_VALUE.DAC_Data_Type00}
      }
    }
  }

  return true
}

proc validate_PARAM_VALUE.DAC_Mixer_Mode00 {PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC_Slice02_Enable MODELPARAM_VALUE.C_DAC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set mixer1         [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
  set mixer2         [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set slice0_enabled [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$band == 0 || $band == 2} {
    if {$slice0_enabled} {
      if {$sliceSum == 4} {
        set result [validate_mixer_modes $mixer0 $slice1_enabled $mixer1]
      } else {
        set result [validate_mixer_modes $mixer0 $slice2_enabled $mixer2]
      }
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.DAC_Mixer_Mode00}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.DAC_NCO_Freq00 {PARAM_VALUE.DAC_NCO_Freq00 PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Mixer_Type00} {
  set freq       [get_property value ${PARAM_VALUE.DAC_NCO_Freq00}]
  set datapath   [get_property value ${PARAM_VALUE.DAC_Mode00}]
  set mixerType  [get_property value ${PARAM_VALUE.DAC_Mixer_Type00}]
  set sampleRate [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]

  if {($datapath == 1 || $datapath == 2) && $mixerType == 2} {
    set val [validate_fineFreq $sampleRate $freq $datapath]
    if {$val == 0} {
      set_property errmsg "Current NCO frequency is not supported in selected datapath mode. See PG269 for valid ranges." ${PARAM_VALUE.DAC_NCO_Freq00}
    }
  }
  return true
}


proc validate_PARAM_VALUE.DAC_Data_Type01 {PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC228_En} {
  set data0          [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set data1          [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set slice0_enabled [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]

  if {$band == 0 || $band == 2} {
    if {$slice1_enabled} {
      set result [validate_data_types $data1 $slice0_enabled $data0]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 0 must be enabled to output I/Q data." ${PARAM_VALUE.DAC_Data_Type01}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 0 must also be set to I/Q data." ${PARAM_VALUE.DAC_Data_Type01}
      }
    }
  }
  # Always return true becasue I want the mixer mode to update
  return true
}

proc validate_PARAM_VALUE.DAC_Mixer_Mode01 {PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En} {
  set mixer0         [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set mixer1         [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
  set slice0_enabled [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]

  if {$band == 0 || $band == 2} {
    if {$slice1_enabled} {
      set result [validate_mixer_modes $mixer1 $slice0_enabled $mixer0]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 0 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.DAC_Mixer_Mode01}
      # } elseif {$result == 1} {
      #   set_property errmsg "Invalid configuration. Converter 0 Mixer Mode must also be set to I/Q->I/Q." ${PARAM_VALUE.DAC_Mixer_Mode01}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.DAC_NCO_Freq01 {PARAM_VALUE.DAC_NCO_Freq01 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Mixer_Type01} {
  set freq       [get_property value ${PARAM_VALUE.DAC_NCO_Freq01}]
  set datapath   [get_property value ${PARAM_VALUE.DAC_Mode01}]
  set mixerType  [get_property value ${PARAM_VALUE.DAC_Mixer_Type01}]
  set sampleRate [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]

  if {($datapath == 1 || $datapath == 2) && $mixerType == 2} {
    set val [validate_fineFreq $sampleRate $freq $datapath]
    if {$val == 0} {
      set_property errmsg "Current NCO frequency is not supported in selected datapath mode. See PG269 for valid ranges." ${PARAM_VALUE.DAC_NCO_Freq01}
    }
  }
  return true
}

proc validate_PARAM_VALUE.DAC_Data_Type02 {PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.DAC0_Band MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC_Slice00_Enable} {
  set data2          [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set data3          [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set data0          [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set slice2_enabled [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$band == 0 || $band == 1} {
    if {$slice2_enabled} {
      if {$sliceSum == 4} {
        set result [validate_data_types $data2 $slice3_enabled $data3]
      } else {
        set result [validate_data_types $data2 $slice0_enabled $data0]
      }
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 3 must be enabled to output I/Q data." ${PARAM_VALUE.DAC_Data_Type02}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 3 must also be set to I/Q data." ${PARAM_VALUE.DAC_Data_Type02}
      }
    }
  }
   # Always return true becasue I want the mixer mode to update
  return true
}

proc validate_PARAM_VALUE.DAC_Mixer_Mode02 {PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC_Slice00_Enable MODELPARAM_VALUE.C_DAC0_Slices} {
  set mixer2         [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set mixer3         [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
  set mixer0         [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set slice2_enabled [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$band == 0 || $band == 1} {
    if {$slice2_enabled} {
      if {$sliceSum == 4} {
        set result [validate_mixer_modes $mixer2 $slice3_enabled $mixer3]
      } else {
        set result [validate_mixer_modes $mixer2 $slice0_enabled $mixer0]
      }
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 3 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.DAC_Mixer_Mode02}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.DAC_NCO_Freq02 {PARAM_VALUE.DAC_NCO_Freq02 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Mixer_Type02} {
  set freq       [get_property value ${PARAM_VALUE.DAC_NCO_Freq02}]
  set datapath   [get_property value ${PARAM_VALUE.DAC_Mode02}]
  set mixerType  [get_property value ${PARAM_VALUE.DAC_Mixer_Type02}]
  set sampleRate [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]

  if {($datapath == 1 || $datapath == 2) && $mixerType == 2} {
    set val [validate_fineFreq $sampleRate $freq $datapath]
    if {$val == 0} {
      set_property errmsg "Current NCO frequency is not supported in selected datapath mode. See PG269 for valid ranges." ${PARAM_VALUE.DAC_NCO_Freq02}
    }
  }
  return true
}

proc validate_PARAM_VALUE.DAC_Data_Type03 {PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En PARAM_VALUE.DAC0_Band} {
  set data0 [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set data1 [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set slice0_enabled [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set band [get_property value ${PARAM_VALUE.DAC0_Band}]

  if {$band == 0 || $band == 1} {
    if {$slice1_enabled} {
      set result [validate_data_types $data1 $slice0_enabled $data0]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 2 must be enabled to output I/Q data." ${PARAM_VALUE.DAC_Data_Type03}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 2 must also be set to I/Q data." ${PARAM_VALUE.DAC_Data_Type03}
      }
    }
  }
  # Always return true becasue I want the mixer mode to update
  return true
}

proc validate_PARAM_VALUE.DAC_Mixer_Mode03 {PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.DAC228_En} {
  set mixer2 [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set mixer3 [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
  set slice2_enabled [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set band [get_property value ${PARAM_VALUE.DAC0_Band}]

  if {$band == 0 || $band == 1} {
    if {$slice3_enabled} {
      set result [validate_mixer_modes $mixer3 $slice2_enabled $mixer2]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 2 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.DAC_Mixer_Mode03}
      # } elseif {$result == 1} {
      #   set_property errmsg "Invalid configuration. Converter 2 Mixer Mode must also be set to I/Q->I/Q." ${PARAM_VALUE.DAC_Mixer_Mode03}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.DAC_NCO_Freq03 {PARAM_VALUE.DAC_NCO_Freq03 PARAM_VALUE.DAC_Mode03 PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Mixer_Type03} {
  set freq       [get_property value ${PARAM_VALUE.DAC_NCO_Freq03}]
  set datapath   [get_property value ${PARAM_VALUE.DAC_Mode03}]
  set mixerType  [get_property value ${PARAM_VALUE.DAC_Mixer_Type03}]
  set sampleRate [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]

  if {($datapath == 1 || $datapath == 2) && $mixerType == 2} {
    set val [validate_fineFreq $sampleRate $freq $datapath]
    if {$val == 0} {
      set_property errmsg "Current NCO frequency is not supported in selected datapath mode. See PG269 for valid ranges." ${PARAM_VALUE.DAC_NCO_Freq03}
    }
  }
  return true
}

proc validate_PARAM_VALUE.DAC_Mode00 {PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 MODELPARAM_VALUE.C_IP_Type} {
  set enable       [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set dacMode      [get_property value ${PARAM_VALUE.DAC_Mode00}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set dataModeDict [get_metaparam_value "dac0_mode"]

  if {$ipType > 1 && $enable} {
    set val [validate_dataPathMode 0 $dacMode $dataModeDict]
    if {$val == 1} {
      set_property errmsg "Invalid Data Path Mode. All slices must be using Mode 0 to enable" ${PARAM_VALUE.DAC_Mode00}
    }
  }
  return true
}

proc validate_PARAM_VALUE.DAC_Mode01 {PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.DAC0_Band} {
  set enable       [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set enable0      [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set dacMode      [get_property value ${PARAM_VALUE.DAC_Mode01}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band         [get_property value ${PARAM_VALUE.DAC0_Band}]
  set dataModeDict [get_metaparam_value "dac0_mode"]

  if {$ipType > 1 && ($enable || (($band == 1 || $band == 3 || $band == 4 || $band == 5) && $enable0))} {
    set val [validate_dataPathMode 1 $dacMode $dataModeDict]
    if {$val == 1} {
      set_property errmsg "Invalid Data Path Mode. All slices must be using Mode 0 to enable" ${PARAM_VALUE.DAC_Mode01}
    }
  }
  return true
}

proc validate_PARAM_VALUE.DAC_Mode02 {PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode03 MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.DAC0_Band} {
  set enable       [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set enable0      [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set dacMode      [get_property value ${PARAM_VALUE.DAC_Mode02}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band         [get_property value ${PARAM_VALUE.DAC0_Band}]
  set dataModeDict [get_metaparam_value "dac0_mode"]

  if {$ipType > 1 && ($enable || ($band == 4 && $enable0))} {
    set val [validate_dataPathMode 2 $dacMode $dataModeDict]
    if {$val == 1} {
      set_property errmsg "Invalid Data Path Mode. All slices must be using Mode 0 to enable" ${PARAM_VALUE.DAC_Mode02}
    }
  }
  return true
}

proc validate_PARAM_VALUE.DAC_Mode03 {PARAM_VALUE.DAC_Mode03 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.DAC0_Band} {
  set enable       [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set enable0      [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set enable2      [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set dacMode      [get_property value ${PARAM_VALUE.DAC_Mode03}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band         [get_property value ${PARAM_VALUE.DAC0_Band}]
  set dataModeDict [get_metaparam_value "dac0_mode"]

  if {$ipType > 1  && ($enable || (($band == 2 || $band == 3) && $enable2) || ($band == 4 && $enable0))} {
    set val [validate_dataPathMode 3 $dacMode $dataModeDict]
    if {$val == 1} {
      set_property errmsg "Invalid Data Path Mode. All slices must be using Mode 0 to enable" ${PARAM_VALUE.DAC_Mode03}
    }
  }
  return true
}

proc update_dac00_aclk {PARAM_VALUE.DAC_Data_Width00 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Data_Type00 PARAM_VALUE.DAC_Interpolation_Mode00 PARAM_VALUE.DAC_Mixer_Mode00 PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 PROJECT_PARAM.DEVICE} {
  set slice_enabled [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set sample_width [get_property value ${PARAM_VALUE.DAC_Data_Width00}]
  set samp_rate [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set data_type [get_property value ${PARAM_VALUE.DAC_Data_Type00}]
  set interpolation [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode00}]
  set mixer [get_property value ${PARAM_VALUE.DAC_Mixer_Mode00}]
  set band [get_property value ${PARAM_VALUE.DAC0_Band}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode [get_property value ${PARAM_VALUE.DAC_Mode00}]

   if {$mixer == 0 || $mixer == 1 || ($mixer == 2 && $data_type == 1)} {
    set datain_IQ 1
  } else {
    set datain_IQ 0
  }

  if {$slice_enabled} {
    set freq [get_fabric_clk_freq 1 $samp_rate $datain_IQ $sample_width $interpolation 0 $dataMode]
    return "Required AXI4-Stream clock: $freq MHz"
  } else {
    return ""
  }
}

proc update_dac01_aclk {PARAM_VALUE.DAC_Data_Width01 PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Data_Type01 PARAM_VALUE.DAC_Interpolation_Mode01 PARAM_VALUE.DAC_Mixer_Mode01 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 PROJECT_PARAM.DEVICE} {
  set slice_enabled  [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.DAC_Data_Width01}]
  set samp_rate      [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.DAC_Data_Type01}]
  set interpolation  [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode01}]
  set mixer          [get_property value ${PARAM_VALUE.DAC_Mixer_Mode01}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode       [get_property value ${PARAM_VALUE.DAC_Mode01}]

  if {$mixer == 0 || $mixer == 1 || ($mixer == 2 && $data_type == 1)} {
    set datain_IQ 1
  } else {
    set datain_IQ 0
  }

  if {($slice_enabled) || (($band == 1 || $band == 3 || $band == 4 || $band == 5) && $slice0_enabled)} {
    set freq [get_fabric_clk_freq 1 $samp_rate $datain_IQ $sample_width $interpolation 0 $dataMode]
    return "Required AXI4-Stream clock: $freq MHz"
  } else {
    return ""
  }
}

proc update_dac02_aclk {PARAM_VALUE.DAC_Data_Width02 PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Data_Type02 PARAM_VALUE.DAC_Interpolation_Mode02 PARAM_VALUE.DAC_Mixer_Mode02 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 PROJECT_PARAM.DEVICE} {
  set slice_enabled  [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.DAC_Data_Width02}]
  set samp_rate      [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.DAC_Data_Type02}]
  set interpolation  [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode02}]
  set mixer          [get_property value ${PARAM_VALUE.DAC_Mixer_Mode02}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode       [get_property value ${PARAM_VALUE.DAC_Mode02}]

  if {$mixer == 0 || $mixer == 1 || ($mixer == 2 && $data_type == 1)} {
    set datain_IQ 1
  } else {
    set datain_IQ 0
  }
  if {($slice_enabled || ($band == 4 && $slice0_enabled)) && $band != 5} {
    set freq [get_fabric_clk_freq 1 $samp_rate $datain_IQ $sample_width $interpolation 0 $dataMode]
    return "Required AXI4-Stream clock: $freq MHz"
  } else {
    return ""
  }
}

proc update_dac03_aclk {PARAM_VALUE.DAC_Data_Width03 PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC_Data_Type03 PARAM_VALUE.DAC_Interpolation_Mode03 PARAM_VALUE.DAC_Mixer_Mode03 PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC0_Band PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 PROJECT_PARAM.DEVICE} {
  set slice_enabled  [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.DAC_Data_Width03}]
  set samp_rate      [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.DAC_Data_Type03}]
  set interpolation  [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode03}]
  set mixer          [get_property value ${PARAM_VALUE.DAC_Mixer_Mode03}]
  set band           [get_property value ${PARAM_VALUE.DAC0_Band}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode       [get_property value ${PARAM_VALUE.DAC_Mode03}]

  if {$mixer == 0 || $mixer == 1 || ($mixer == 2 && $data_type == 1)} {
    set datain_IQ 1
  } else {
    set datain_IQ 0
  }
  if {$slice_enabled || ($band == 4 && $slice0_enabled) || (($band == 2 || $band == 3) && $slice2_enabled)} {
    set freq [get_fabric_clk_freq 1 $samp_rate $datain_IQ $sample_width $interpolation 0 $dataMode]
    return "Required AXI4-Stream clock: $freq MHz"
  } else {
    return ""
  }
}

proc update_dac00_interpolation_rate {PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Interpolation_Mode00 PARAM_VALUE.DAC_Mode00 PROJECT_PARAM.DEVICE} {
  set slice_enabled [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set interpolation [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode00}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode [get_property value ${PARAM_VALUE.DAC_Mode00}]

  if {$slice_enabled} {
    if {$dataMode == 1 || $dataMode == 2} {
      set interp_rate [expr {$interpolation * 2}]
      return "Effective interpolation rate: x$interp_rate"
    } else {
      set interp_rate $interpolation
      return ""
    }
  } else {
    return ""
  }
}

proc update_dac01_interpolation_rate {PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Interpolation_Mode01 PARAM_VALUE.DAC_Mode01 PROJECT_PARAM.DEVICE} {
  set slice_enabled [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set interpolation [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode01}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode [get_property value ${PARAM_VALUE.DAC_Mode01}]

  if {$slice_enabled} {
    if {$dataMode == 1 || $dataMode == 2} {
      set interp_rate [expr {$interpolation * 2}]
      return "Effective interpolation rate: x$interp_rate"
    } else {
      set interp_rate $interpolation
      return ""
    }
  } else {
    return ""
  }
}

proc update_dac02_interpolation_rate {PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Interpolation_Mode02 PARAM_VALUE.DAC_Mode02 PROJECT_PARAM.DEVICE} {
  set slice_enabled [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set interpolation [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode02}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode [get_property value ${PARAM_VALUE.DAC_Mode02}]

  if {$slice_enabled} {
    if {$dataMode == 1 || $dataMode == 2} {
      set interp_rate [expr {$interpolation * 2}]
      return "Effective interpolation rate: x$interp_rate"
    } else {
      set interp_rate $interpolation
      return ""
    }
  } else {
    return ""
  }
}

proc update_dac03_interpolation_rate {PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Interpolation_Mode03 PARAM_VALUE.DAC_Mode03 PROJECT_PARAM.DEVICE} {
  set slice_enabled [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set interpolation [get_property value ${PARAM_VALUE.DAC_Interpolation_Mode03}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode [get_property value ${PARAM_VALUE.DAC_Mode03}]

  if {$slice_enabled} {
    if {$dataMode == 1 || $dataMode == 2} {
      set interp_rate [expr {$interpolation * 2}]
      return "Effective interpolation rate: x$interp_rate"
    } else {
      set interp_rate $interpolation
      return ""
    }
  } else {
    return ""
  }
}

proc dacrefclk0_warning {PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC0_Refclk_Freq PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC0_Refclk_Div MODELPARAM_VALUE.C_DAC0_FBDIV PROJECT_PARAM.DEVICE} {
  set tile_enabled [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set pll_enable   [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
  set samp_rate    [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set refclk       [get_property value ${PARAM_VALUE.DAC0_Refclk_Freq}]
  set refclkDiv    [get_property value ${PARAM_VALUE.DAC0_Refclk_Div}]
  set fbdiv        [get_property value ${MODELPARAM_VALUE.C_DAC0_FBDIV}]

  set pllIn [expr {($refclk*1.0)/$refclkDiv}]

  if {$tile_enabled && $pll_enable && ($pllIn < 102.40625 || $pllIn > 615.0)} {
    return "DAC228 Warning: Current PLL reference clock may have negative impact on phase noise performance"
  } elseif {$tile_enabled && $pll_enable && ($fbdiv < 13 || $fbdiv > 128)} {
    return "DAC228 Warning: Current Feedback Divider (N) is outside recommended range of 13-128"
  } else {
    return ""
  }
}

proc dacsamplerate0_warning {PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC0_PLL_Enable MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_ADC3_Slices PROJECT_PARAM.SPEEDGRADE PROJECT_PARAM.DEVICE} {
  set tile_enabled [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set samp_rate    [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set clk_dist     [get_property value ${PARAM_VALUE.DAC0_Clock_Dist}]
  set pll_enable   [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
  set adc3_slices  [get_property value ${MODELPARAM_VALUE.C_ADC3_Slices}]
  set speedgrade  ${PROJECT_PARAM.SPEEDGRADE}


  if {$tile_enabled} {
    if {$ipType == 2} {
      if {$adc3_slices == 0} {
        # Maxwell RoW parts
        if {$speedgrade == "-2"} {
          # Speedgrade is -2
          if {($clk_dist == 1 && !$pll_enable) || $clk_dist == 2} {
            # Sharing sample rate clock
            if {$samp_rate > 9.85} {
              return "DAC227 Warning: DAC operation over 9.85GSPS not supported when forwarding the RF sampling clock. Lower the sample rate or disable clock forwarding. Please see Article 000033466."
            } else {
              return ""
            }
          } else {
            # Not sharing clock or sharing PLL reference clock
            return ""
          }
        } elseif {$speedgrade == "-2L" || $speedgrade == "-2LV" || $speedgrade == "-2LVI"} {
          # Speedgrade is -2L
          if {($clk_dist == 1 && !$pll_enable) || $clk_dist == 2} {
            # Sharing sample rate clock
            if {$samp_rate > 9.85} {
              return "DAC227 Warning: DAC operation over 9.85GSPS not supported when forwarding the RF sampling clock. Lower the sample rate or disable clock forwarding. Please see Article 000033466."
            } elseif {$samp_rate > 9.7} {
              return "DAC227 Warning: DAC operation over 9.7GSPS is not guaranteed on standard -2LI devices when forwarding the RF sample clock. Please see Article 000033466 for more information."
            } else {
              return ""
            }
          } else {
            # Not sharing clock or sharing PLL reference clock
            if {$samp_rate > 9.85} {
              return "DAC227 Warning: DAC operation over 9.85GSPS is not guaranteed on standard -2LI devices. Please see Article 000033466 for more information on supported clock rates."
            } else {
              return ""
            }
          }
        } else {
          # Speedgrade is -1
          if {$speedgrade == "-1M"} {
            if {$samp_rate > 8.92} {
              return "DAC227 Warning: DAC operation over 8.92GSPS is not guaranteed on standard -1M devices. Please see Article 000033466 for more information on supported clock rates."
            } else {
              return ""
            }
          } else {
            return ""
          }
        }
      } else {
        # Fastnet RoW parts
        if {$speedgrade == "-2" || $speedgrade == "-2L" || $speedgrade == "-2LV" || $speedgrade == "-2LVI"} {
          # Speedgrade is -2
          if {($clk_dist == 1 && !$pll_enable) || $clk_dist == 2} {
            # Sharing sample rate clock
            if {$samp_rate > 9.85} {
              return "DAC228 Warning: DAC operation at over 9.85GSPS not supported when distributing the sampling clock. Lower the sample rate or disable clock forwarding. Please see AR76313."
            } elseif {$samp_rate > 9.7} {
              return "DAC228 Warning: DAC operation at over 9.7GSPS when distributing the sampling clock is not guaranteed. Please see AR76313 for more information on supported sample rates."
            } else {
              return ""
            }
          } else {
            # Not sharing clock or sharing PLL reference clock
            if {$samp_rate > 9.85} {
              return "DAC228 Warning: DAC operation at over 9.85GSPS is not guaranteed. Please see AR76313 for more information on supported sample rates."
            } else {
              return ""
            }
          }
        } else {
          # Speedgrade is -1
          return ""
        }
      }
    } elseif {$ipType == 3} {
      # Fastnet and Maxwell LD parts
      if {$speedgrade == "-2" || $speedgrade == "-2L" || $speedgrade == "-2LV" || $speedgrade == "-2LVI"} {
        # Speedgrade is -2
        if {($clk_dist == 1 && !$pll_enable) || $clk_dist == 2} {
          # Sharing sample rate clock
          if {$samp_rate > 9.85} {
            if {$adc3_slices == 0} {
              return "DAC227 Warning: DAC operation at over 9.85GSPS not supported when distributing the sampling clock. Lower the sample rate or disable clock forwarding. Please see Article 000033466."
            } else {
              return "DAC228 Warning: DAC operation at over 9.85GSPS not supported when distributing the sampling clock. Lower the sample rate or disable clock forwarding. Please see AR76313."
            }
          } else {
            return ""
          }
        } else {
          # Not sharing clock or sharing PLL reference clock
          return ""
        }
      } else {
        # Speedgrade is -1
        if {$speedgrade == "-1M"} {
          if {$samp_rate > 8.92} {
            if {$adc3_slices == 0} {
              return "DAC227 Warning: DAC operation over 8.92GSPS is not guaranteed on standard -1M devices. Please see Article 000033466 for more information on supported clock rates."
            } else {
              return "DAC228 Warning: DAC operation over 8.92GSPS is not guaranteed on standard -1M devices. Please see AR76313 for more information on supported clock rates."
            }
          } else {
            return ""
          }
        } else {
          return ""
        }
      }
    } else {
      # Caher part
      return ""
    }
  } else {
    # Tile not enabled
    return ""
  }
}

proc dacpllRefClk0 {PARAM_VALUE.DAC0_Refclk_Freq PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC0_Refclk_Div PROJECT_PARAM.DEVICE} {
  set tile_enabled [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set pll_enable   [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
  set refclk       [get_property value ${PARAM_VALUE.DAC0_Refclk_Freq}]
  set refclkDiv    [get_property value ${PARAM_VALUE.DAC0_Refclk_Div}]

  set pllIn [expr {($refclk*1.0)/$refclkDiv}]

  if {$tile_enabled && $pll_enable} {
    return "$pllIn"
  } else {
    return "-"
  }
}

proc dacpllRefClkDiv0 {PARAM_VALUE.DAC0_Refclk_Div} {
  set refclkDiv    [get_property value ${PARAM_VALUE.DAC0_Refclk_Div}]
  return "$refclkDiv"
}

proc coarseFreqText00 {PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mixer_Type00 PARAM_VALUE.DAC_Coarse_Mixer_Freq00} {
  set datapath    [get_property value ${PARAM_VALUE.DAC_Mode00}]
  set mixerType   [get_property value ${PARAM_VALUE.DAC_Mixer_Type00}]
  set freq        [get_property value ${PARAM_VALUE.DAC_Coarse_Mixer_Freq00}]

  if {$mixerType == 1 && ($datapath == 1 || $datapath == 2)} {
    if {$datapath == 1} {
      if {$freq == 0} {
        return "Actual frequency in this mode is Fs/4"
      } elseif {$freq == 1} {
        return "Actual frequency in this mode is Fs/8"
      } elseif {$freq == 2} {
        return "Actual frequency in this mode is -Fs/8"
      } else {
        return "Actual frequency in this mode is 0"
      }
    } else {
      if {$freq == 0} {
        return "Actual frequency in this mode is 3*Fs/4"
      } elseif {$freq == 1} {
        return "Actual frequency in this mode is 5*Fs/8"
      } elseif {$freq == 2} {
        return "Actual frequency in this mode is 3*Fs/8"
      } else {
        return "Actual frequency in this mode is 0"
      }
    }
  } else {
    return ""
  }
}

proc coarseFreqText01 {PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mixer_Type01 PARAM_VALUE.DAC_Coarse_Mixer_Freq01} {
  set datapath    [get_property value ${PARAM_VALUE.DAC_Mode01}]
  set mixerType   [get_property value ${PARAM_VALUE.DAC_Mixer_Type01}]
  set freq        [get_property value ${PARAM_VALUE.DAC_Coarse_Mixer_Freq01}]

  if {$mixerType == 1 && ($datapath == 1 || $datapath == 2)} {
    if {$datapath == 1} {
      if {$freq == 0} {
        return "Actual frequency in this mode is Fs/4"
      } elseif {$freq == 1} {
        return "Actual frequency in this mode is Fs/8"
      } elseif {$freq == 2} {
        return "Actual frequency in this mode is -Fs/8"
      } else {
        return "Actual frequency in this mode is 0"
      }
    } else {
      if {$freq == 0} {
        return "Actual frequency in this mode is 3*Fs/4"
      } elseif {$freq == 1} {
        return "Actual frequency in this mode is 5*Fs/8"
      } elseif {$freq == 2} {
        return "Actual frequency in this mode is 3*Fs/8"
      } else {
        return "Actual frequency in this mode is 0"
      }
    }
  } else {
    return ""
  }
}

proc coarseFreqText02 {PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mixer_Type02 PARAM_VALUE.DAC_Coarse_Mixer_Freq02} {
  set datapath    [get_property value ${PARAM_VALUE.DAC_Mode02}]
  set mixerType   [get_property value ${PARAM_VALUE.DAC_Mixer_Type02}]
  set freq        [get_property value ${PARAM_VALUE.DAC_Coarse_Mixer_Freq02}]

  if {$mixerType == 1 && ($datapath == 1 || $datapath == 2)} {
    if {$datapath == 1} {
      if {$freq == 0} {
        return "Actual frequency in this mode is Fs/4"
      } elseif {$freq == 1} {
        return "Actual frequency in this mode is Fs/8"
      } elseif {$freq == 2} {
        return "Actual frequency in this mode is -Fs/8"
      } else {
        return "Actual frequency in this mode is 0"
      }
    } else {
      if {$freq == 0} {
        return "Actual frequency in this mode is 3*Fs/4"
      } elseif {$freq == 1} {
        return "Actual frequency in this mode is 5*Fs/8"
      } elseif {$freq == 2} {
        return "Actual frequency in this mode is 3*Fs/8"
      } else {
        return "Actual frequency in this mode is 0"
      }
    }
  } else {
    return ""
  }
}

proc coarseFreqText03 {PARAM_VALUE.DAC_Mode03 PARAM_VALUE.DAC_Mixer_Type03 PARAM_VALUE.DAC_Coarse_Mixer_Freq03} {
  set datapath    [get_property value ${PARAM_VALUE.DAC_Mode03}]
  set mixerType   [get_property value ${PARAM_VALUE.DAC_Mixer_Type03}]
  set freq        [get_property value ${PARAM_VALUE.DAC_Coarse_Mixer_Freq03}]

  if {$mixerType == 1 && ($datapath == 1 || $datapath == 2)} {
    if {$datapath == 1} {
      if {$freq == 0} {
        return "Actual frequency in this mode is Fs/4"
      } elseif {$freq == 1} {
        return "Actual frequency in this mode is Fs/8"
      } elseif {$freq == 2} {
        return "Actual frequency in this mode is -Fs/8"
      } else {
        return "Actual frequency in this mode is 0"
      }
    } else {
      if {$freq == 0} {
        return "Actual frequency in this mode is 3*Fs/4"
      } elseif {$freq == 1} {
        return "Actual frequency in this mode is 5*Fs/8"
      } elseif {$freq == 2} {
        return "Actual frequency in this mode is 3*Fs/8"
      } else {
        return "Actual frequency in this mode is 0"
      }
    }
  } else {
    return ""
  }
}
