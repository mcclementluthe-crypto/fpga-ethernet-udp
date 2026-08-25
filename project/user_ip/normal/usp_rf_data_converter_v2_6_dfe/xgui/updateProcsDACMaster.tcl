source_ipfile "xgui/helper_procs.tcl"

# --------------------------------------------------------------------------------
# -------------------- Update procs for DAC Master Tile --------------------------
# --------------------------------------------------------------------------------

proc update_PARAM_VALUE.mDAC_Enable {PARAM_VALUE.mDAC_Enable PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.Converter_Setup} {
  set slice0 [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice1 [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice2 [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice3 [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]

  set tile_active [set_active_ADC_slice $slice0 $slice1 $slice2 $slice3]

  if {$tile_active == 0} {
    set_property value 0 ${PARAM_VALUE.mDAC_Enable}
  } else {
    set_property value 1 ${PARAM_VALUE.mDAC_Enable}
  }
}

proc update_PARAM_VALUE.mDAC_PLL_Enable {PARAM_VALUE.mDAC_PLL_Enable PARAM_VALUE.mDAC_Enable PARAM_VALUE.Converter_Setup} {
  set tile4_Enable [get_property value ${PARAM_VALUE.mDAC_Enable}]

  if {$tile4_Enable == 0} {
    set_property enabled false ${PARAM_VALUE.mDAC_PLL_Enable}
    set_property value   false ${PARAM_VALUE.mDAC_PLL_Enable}
  } else {
    set_property enabled true ${PARAM_VALUE.mDAC_PLL_Enable}
  }
}

proc update_PARAM_VALUE.mDAC_Sampling_Rate {PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Enable MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RESERVED_3 PROJECT_PARAM.SPEEDGRADE PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En MODELPARAM_VALUE.C_ADC3_Slices} {
  set DAC_Enable   [get_property value ${PARAM_VALUE.mDAC_Enable}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band         [get_property value ${PARAM_VALUE.mDAC_Band}]
  set vnc_enables  [get_property value ${MODELPARAM_VALUE.C_RESERVED_3}]
  set adc3_slices  [get_property value ${MODELPARAM_VALUE.C_ADC3_Slices}]
  set speedgrade   ${PROJECT_PARAM.SPEEDGRADE}
  set Tile0On      [get_property value ${PARAM_VALUE.DAC228_En}]
  set Tile1On      [get_property value ${PARAM_VALUE.DAC229_En}]
  set Tile2On      [get_property value ${PARAM_VALUE.DAC230_En}]
  set Tile3On      [get_property value ${PARAM_VALUE.DAC231_En}]
  set rate_limit_off [get_vnc_disable_max_checks $ipType $vnc_enables]

  if {$Tile0On} {
    set dataModeDict [get_metaparam_value "dac0_mode"]
  } elseif {$Tile1On} {
    set dataModeDict [get_metaparam_value "dac1_mode"]
  } elseif {$Tile2On} {
    set dataModeDict [get_metaparam_value "dac2_mode"]
  } else {
    set dataModeDict [get_metaparam_value "dac3_mode"]
  }
  set dataMode    [get_cmnMode $dataModeDict $band]

  if {$DAC_Enable == 0} {
    set_property enabled false ${PARAM_VALUE.mDAC_Sampling_Rate}
  } else {
    set dataMode    [get_cmnMode $dataModeDict $band]
    set sampleRange [get_dacSamplingRate $ipType $speedgrade $dataMode $rate_limit_off $adc3_slices]
    set_property range $sampleRange ${PARAM_VALUE.mDAC_Sampling_Rate}
    set_property enabled true ${PARAM_VALUE.mDAC_Sampling_Rate}
  }
}

proc update_PARAM_VALUE.mDAC_Refclk_Freq {PARAM_VALUE.mDAC_Refclk_Freq PARAM_VALUE.mDAC_Enable PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_PLL_Enable PARAM_VALUE.mDAC_Refclk_Div PROJECT_PARAM.ARCHITECTURE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set tile4_Enable [get_property value ${PARAM_VALUE.mDAC_Enable}]
  set refclk       [get_property value ${PARAM_VALUE.mDAC_Refclk_Freq}]
  set samp_rate    [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set pll_en       [get_property value ${PARAM_VALUE.mDAC_PLL_Enable}]
  set refclkDiv    [get_property value ${PARAM_VALUE.mDAC_Refclk_Div}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$tile4_Enable == 0} {
    set_property enabled false ${PARAM_VALUE.mDAC_Refclk_Freq}
  } else {
    set_property enabled true ${PARAM_VALUE.mDAC_Refclk_Freq}
  }

  set refclk_values [calculate_refclk_freq2 $samp_rate $pll_en $refclkDiv $ipType 1]
  # send_dbg_msg 1 "The returned list is: $refclk_values"
  # I need to remove the ',' to allow the use of lindex later in the code
  set myList [regsub -all "," $refclk_values " "]
  # send_dbg_msg 1 "Removed commas: $myList"

  # This will cause the refclk freq to default to div 16 when available
  set default_val [expr {(double($samp_rate)*1000)/16}]
  set rounded_val [getRoundedValue 3 $default_val]
  set freq_pos [find_refclk_pos $myList $rounded_val]
  if {$freq_pos == -1} {
    set position 0
  } else {
    set position $freq_pos
  }

  set_property range_value "[lindex $myList $position], $refclk_values" ${PARAM_VALUE.mDAC_Refclk_Freq}
}

proc update_PARAM_VALUE.mDAC_Outclk_Freq {PARAM_VALUE.mDAC_Outclk_Freq PARAM_VALUE.mDAC_Enable PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Fabric_Freq MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En PROJECT_PARAM.SPEEDGRADE PARAM_VALUE.Converter_Setup} {
  set dac0_enable    [get_property value ${PARAM_VALUE.mDAC_Enable}]
  set outclk_freq    [get_property value ${PARAM_VALUE.mDAC_Outclk_Freq}]
  set fabricClk_freq [get_property value ${PARAM_VALUE.mDAC_Fabric_Freq}]
  set samp_rate      [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]
  set speedgrade     ${PROJECT_PARAM.SPEEDGRADE}
  set Tile0On        [get_property value ${PARAM_VALUE.DAC228_En}]
  set Tile1On        [get_property value ${PARAM_VALUE.DAC229_En}]
  set Tile2On        [get_property value ${PARAM_VALUE.DAC230_En}]
  set Tile3On        [get_property value ${PARAM_VALUE.DAC231_En}]

  if {$Tile0On} {
    set dataModeDict [get_metaparam_value "dac0_mode"]
  } elseif {$Tile1On} {
    set dataModeDict [get_metaparam_value "dac1_mode"]
  } elseif {$Tile2On} {
    set dataModeDict [get_metaparam_value "dac2_mode"]
  } else {
    set dataModeDict [get_metaparam_value "dac3_mode"]
  }
  set dataMode    [get_cmnMode $dataModeDict $band]

  if {$dac0_enable == 0} {
    set_property enabled false ${PARAM_VALUE.mDAC_Outclk_Freq}
  } else {
    set_property enabled true ${PARAM_VALUE.mDAC_Outclk_Freq}
  }

  set freq_values [get_valid_fabricclk_freq $samp_rate 1 0 $ipType $speedgrade 0 $dataMode]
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

  set_property range_value "[lindex $myList $position], $freq_values" ${PARAM_VALUE.mDAC_Outclk_Freq}
}


proc update_PARAM_VALUE.mDAC_Fabric_Freq {PARAM_VALUE.mDAC_Fabric_Freq PARAM_VALUE.mDAC_Enable PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Data_Width00 PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Interpolation_Mode00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Data_Width01 PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.mDAC_Interpolation_Mode01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Data_Width02 PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Interpolation_Mode02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Data_Width03 PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Interpolation_Mode03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set DAC0_Enable [get_property value ${PARAM_VALUE.mDAC_Enable}]
  set samp_rate   [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set band        [get_property value ${PARAM_VALUE.mDAC_Band}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode0   [get_property value ${PARAM_VALUE.mDAC_Mode00}]
  set dataMode1   [get_property value ${PARAM_VALUE.mDAC_Mode01}]
  set dataMode2   [get_property value ${PARAM_VALUE.mDAC_Mode02}]
  set dataMode3   [get_property value ${PARAM_VALUE.mDAC_Mode03}]

  # ----------------- Slice 0 Settings -----------------------
  set sample_width0  [get_property value ${PARAM_VALUE.mDAC_Data_Width00}]
  set data_type0     [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set interpolation0 [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode00}]
  set slice0_enable  [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixer0         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]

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
  set sample_width1  [get_property value ${PARAM_VALUE.mDAC_Data_Width01}]
  set data_type1     [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set interpolation1 [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode01}]
  set slice1_enable  [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set mixer1         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]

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
  set sample_width2  [get_property value ${PARAM_VALUE.mDAC_Data_Width02}]
  set data_type2     [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set interpolation2 [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode02}]
  set slice2_enable  [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set mixer2         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]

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
  set sample_width3  [get_property value ${PARAM_VALUE.mDAC_Data_Width03}]
  set data_type3     [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set interpolation3 [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode03}]
  set slice3_enable  [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set mixer3         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]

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
    set_property value 0.0 ${PARAM_VALUE.mDAC_Fabric_Freq}
  } else {
    set axis_freq [set_axis_freq $freq0 $freq1 $freq2 $freq3]
    set_property value $axis_freq ${PARAM_VALUE.mDAC_Fabric_Freq}
  }
}

proc update_PARAM_VALUE.mDAC_Link_Coupling {PARAM_VALUE.mDAC_Link_Coupling PARAM_VALUE.mDAC_Enable PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_Silicon_Revision} {
  set dac0_Enable [get_property value ${PARAM_VALUE.mDAC_Enable}]
  set silicon_rev [get_property value ${MODELPARAM_VALUE.C_Silicon_Revision}]

  if {$dac0_Enable == 0 || $silicon_rev == 0} {
    set_property enabled false ${PARAM_VALUE.mDAC_Link_Coupling}
  } else {
    set_property enabled true ${PARAM_VALUE.mDAC_Link_Coupling}
  }
}

proc update_PARAM_VALUE.mDAC_Multi_Tile_Sync {PARAM_VALUE.mDAC_Multi_Tile_Sync PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Interpolation_Mode00 PARAM_VALUE.mDAC_Interpolation_Mode01 PARAM_VALUE.mDAC_Interpolation_Mode02 PARAM_VALUE.mDAC_Interpolation_Mode03 PARAM_VALUE.mDAC_Enable PARAM_VALUE.DAC228_En PARAM_VALUE.Converter_Setup} {
  set TileEn        [get_property value ${PARAM_VALUE.mDAC_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set tile0En       [get_property value ${PARAM_VALUE.DAC228_En}]
  set interp0       [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode00}]
  set interp1       [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode01}]
  set interp2       [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode02}]
  set interp3       [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode03}]

  if {$tile0En} {
    set cmnInterpolation [set_commonVal $interp0 $interp1 $interp2 $interp3]
  } else {
    set cmnInterpolation 0
  }

  if {$TileEn && $tile0En && ($cmnInterpolation != -1) && $slice0_enable} {
    set_property enabled true ${PARAM_VALUE.mDAC_Multi_Tile_Sync}
  } else {
    set_property enabled false ${PARAM_VALUE.mDAC_Multi_Tile_Sync}
    set_property value false ${PARAM_VALUE.mDAC_Multi_Tile_Sync}
  }
}

proc update_PARAM_VALUE.mDAC_Band {PARAM_VALUE.mDAC_Band MODELPARAM_VALUE.C_DAC0_Slices} {
  set mBand     [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum  [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set validBands [get_valid_dacBands 0 $sliceSum]
  set_property range $validBands ${PARAM_VALUE.mDAC_Band}
  set_property enabled true ${PARAM_VALUE.mDAC_Band}
}

proc update_PARAM_VALUE.mDAC_VOP {PARAM_VALUE.mDAC_VOP PARAM_VALUE.DAC_VOP_Mode PARAM_VALUE.mDAC_Link_Coupling PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_Silicon_Revision PARAM_VALUE.RESERVED_3} {
  set vop_mode    [get_property value ${PARAM_VALUE.DAC_VOP_Mode}]
  set setup       [get_property value ${PARAM_VALUE.Converter_Setup}]
  set mVOP        [get_property value ${PARAM_VALUE.mDAC_VOP}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables [get_property value ${PARAM_VALUE.RESERVED_3}]
  set silicon_rev [get_property value ${MODELPARAM_VALUE.C_Silicon_Revision}]
  set coupling    [get_property value ${PARAM_VALUE.mDAC_Link_Coupling}]

  set dac_vop_enable [get_vnc_en_dac_vop $ipType $vnc_enables]
  set enableVal [get_vop true $ipType $vop_mode $dac_vop_enable]
  
  if {$silicon_rev == 0 || $coupling == 1} {
    set_property range "6.4,32.0" ${PARAM_VALUE.mDAC_VOP}
  } else {
    set_property range "2.25,40.5" ${PARAM_VALUE.mDAC_VOP}
  }

  set_property enabled $enableVal ${PARAM_VALUE.mDAC_VOP}
  if {!$enableVal} {
    set_property value 20.0 ${PARAM_VALUE.mDAC_VOP}
  }
}

proc update_PARAM_VALUE.mDAC_Refclk_Div {PARAM_VALUE.mDAC_Refclk_Div PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_PLL_Enable} {
  set pll_en     [get_property value ${PARAM_VALUE.mDAC_PLL_Enable}]

  if {!($pll_en)} {
    set_property enabled false ${PARAM_VALUE.mDAC_Refclk_Div}
  } else {
    set_property enabled true ${PARAM_VALUE.mDAC_Refclk_Div}
  }
}

# ************** Slice 0 Tab *************************
proc update_PARAM_VALUE.mDAC_Slice00_Enable {PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.Converter_Setup} {
  set_property enabled true ${PARAM_VALUE.mDAC_Slice00_Enable}
}

proc update_PARAM_VALUE.mDAC_Invsinc_Ctrl00 {PARAM_VALUE.mDAC_Invsinc_Ctrl00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.Converter_Setup} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]

  if {!($slice0_enable)} {
    set_property enabled false ${PARAM_VALUE.mDAC_Invsinc_Ctrl00}
  } else {
    set_property enabled true ${PARAM_VALUE.mDAC_Invsinc_Ctrl00}
  }
}

proc update_PARAM_VALUE.mDAC_Data_Type00 {PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$sliceSum == 1} {
  	set data_values [list "0" "true"]
  } elseif {$sliceSum == 2} {
    set data_values [get_dacDataFastnet 0 $slice0_enable 0 0 0 0 $band]
  } else {
    set data_values [get_dacData 0 $slice0_enable 0 0 0 0 $band]
  }
  set_property enabled [lindex $data_values 1] ${PARAM_VALUE.mDAC_Data_Type00}
  set_property range [lindex $data_values 0] ${PARAM_VALUE.mDAC_Data_Type00}
}

proc update_PARAM_VALUE.mDAC_Interpolation_Mode00 {PARAM_VALUE.mDAC_Interpolation_Mode00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Band MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Mode00} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.mDAC_Mode00}]

  set interp_values [get_dacInterpolation 0 $slice0_enable 0 $mixerMode 0 0 0 0 0 $ipType $datapath]
  set_property enabled [lindex $interp_values 1] ${PARAM_VALUE.mDAC_Interpolation_Mode00}
  set_property range [lindex $interp_values 0] ${PARAM_VALUE.mDAC_Interpolation_Mode00}

}

proc update_PARAM_VALUE.mDAC_Decoder_Mode00 {PARAM_VALUE.mDAC_Decoder_Mode00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set decoder_values [get_nyquist 0 $slice0_enable 0 0 0 0 0 0 0 0 $$sliceSum]
  set_property enabled [lindex $decoder_values 1] ${PARAM_VALUE.mDAC_Decoder_Mode00}
  set_property range [lindex $decoder_values 0] ${PARAM_VALUE.mDAC_Decoder_Mode00}

}

proc update_PARAM_VALUE.mDAC_Mixer_Type00 {PARAM_VALUE.mDAC_Mixer_Type00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode00} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data0         [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.mDAC_Mode00}]

  set mixer_values [get_dacMixerType 0 $slice0_enable $data0 0 0 0 0 $band $ipType $datapath]
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mDAC_Mixer_Type00}
  set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mDAC_Mixer_Type00}

}

proc update_PARAM_VALUE.mDAC_Mixer_Mode00 {PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Mixer_Type00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Mode00}  {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set mixerType     [get_property value ${PARAM_VALUE.mDAC_Mixer_Type00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.mDAC_Mode00}]

  set mixer_values [get_dacMixerMode 0 $slice0_enable $data $mixerType 0 0 $band $ipType $datapath]
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mDAC_Mixer_Mode00}
  set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mDAC_Mixer_Mode00}
}

proc update_PARAM_VALUE.mDAC_Data_Width00 {PARAM_VALUE.mDAC_Data_Width00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Interpolation_Mode00 PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Band MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En PROJECT_PARAM.DEVICE PROJECT_PARAM.SPEEDGRADE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.mDAC_Data_Width00}]
  set samp_rate     [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set data          [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode00}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set speedgrade    ${PROJECT_PARAM.SPEEDGRADE}
  set dataMode      [get_property value ${PARAM_VALUE.mDAC_Mode00}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]

  set myData [set_valid_dacDataWidths 0 $slice0_enable $samp_rate $sample_width $mixerMode $data $interpolation 0 0 0 0 $band $ipType $dataMode $speedgrade $rf_analyzer]
  set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.mDAC_Data_Width00}
  set_property enabled [lindex $myData 2] ${PARAM_VALUE.mDAC_Data_Width00}
}

proc update_PARAM_VALUE.mDAC_NCO_Freq00 {PARAM_VALUE.mDAC_NCO_Freq00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set nco_freq      [get_property value ${PARAM_VALUE.mDAC_NCO_Freq00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]

  set_property range "-10.0,10.0" ${PARAM_VALUE.mDAC_NCO_Freq00}

  set nco_frq_values [get_nco_settings 0 $slice0_enable $mixerMode $nco_freq 0 0 $band]
  set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.mDAC_NCO_Freq00}
}

proc update_PARAM_VALUE.mDAC_NCO_Phase00 {PARAM_VALUE.mDAC_NCO_Phase00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set phase0        [get_property value ${PARAM_VALUE.mDAC_NCO_Phase00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]

  set nco_phase_values [get_nco_settings 0 $slice0_enable $mixerMode $phase0 0 0 $band]
  set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.mDAC_NCO_Phase00}
}

proc update_PARAM_VALUE.mDAC_Neg_Quadrature00 {PARAM_VALUE.mDAC_Neg_Quadrature00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Mixer_Type00 PARAM_VALUE.mDAC_Band PARAM_VALUE.Converter_Setup} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set negQuad0      [get_property value ${PARAM_VALUE.mDAC_Neg_Quadrature00}]
  set mixerType     [get_property value ${PARAM_VALUE.mDAC_Mixer_Type00}]
  set data0         [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]

  set neg_quad_values [get_neg_quad 0 $slice0_enable $mixerType $data0 $negQuad0 0 0 0]
  set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.mDAC_Neg_Quadrature00}
  set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.mDAC_Neg_Quadrature00}
}

proc update_PARAM_VALUE.mDAC_Coarse_Mixer_Freq00 {PARAM_VALUE.mDAC_Coarse_Mixer_Freq00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mixer_Type00 PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerType0    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type00}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  set frq_values [get_coarse_settings 0 $slice0_enable $mixerType0 $mixerMode 0 0 $band $ipType]
  set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq00}
  set_property range [lindex $frq_values 0] ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq00}
}

proc update_PARAM_VALUE.mDAC_Nyquist00 {PARAM_VALUE.mDAC_Nyquist00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set nyquist0      [get_property value ${PARAM_VALUE.mDAC_Nyquist00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set nyquist_values [get_nyquist 0 $slice0_enable 0 0 0 0 0 0 0 0 $sliceSum]
  set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.mDAC_Nyquist00}
}

proc update_PARAM_VALUE.mDAC_Mode00 {PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Band MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_DAC0_Slices PROJECT_PARAM.DEVICE} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mode          [get_property value ${PARAM_VALUE.mDAC_Mode00}]
  set data          [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  #As we can set the sample rate to different values for each tile, the
  #only safe DAC mode is 0. Otherwise the valid NCO frequencies could be
  #different for each tile.
  #if {$ipType > 1} {
  #  set mode [get_dataPathMode 0 $slice0_enable $mode $data $band 0 0 0 0 $sliceSum]
  #  set_property enabled [lindex $mode 0] ${PARAM_VALUE.mDAC_Mode00}
  #  set_property range [lindex $mode 1] ${PARAM_VALUE.mDAC_Mode00}
  #} else {
    set_property value 0 ${PARAM_VALUE.mDAC_Mode00}
    set_property enabled false ${PARAM_VALUE.mDAC_Mode00}
  #}
}

proc update_PARAM_VALUE.mDAC_RESERVED_1_00 {PARAM_VALUE.mDAC_RESERVED_1_00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Interpolation_Mode00 PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set mode          [get_property value ${PARAM_VALUE.mDAC_Mode00}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode00}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  set dac_ll_enable [get_vnc_en_dac_ll $ipType $vnc_enables]
  
  set enableVal [get_ll $slice0_enable $mixerMode $interpolation $ipType $mode $dac_ll_enable]

  set_property enabled $enableVal ${PARAM_VALUE.mDAC_RESERVED_1_00}
  if {!$enableVal} {
    set_property value 0 ${PARAM_VALUE.mDAC_RESERVED_1_00}
  }
}

proc update_PARAM_VALUE.mDAC_TDD_RTS00 {PARAM_VALUE.mDAC_TDD_RTS00 PARAM_VALUE.mDAC_Mixer_Type00 MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type00}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mDAC_TDD_RTS00}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  set_property enabled $enableVal ${PARAM_VALUE.mDAC_TDD_RTS00}
  if {!$enableVal} {
    set_property value 0 ${PARAM_VALUE.mDAC_TDD_RTS00}
  }
} 


# ****************************************************

# ************** Slice 1 Tab *************************
proc update_PARAM_VALUE.mDAC_Slice01_Enable {PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set enable_list [get_dacEnable 1 $slice1_enable $slice0_enable $data 0 0 $band $sliceSum]
  set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.mDAC_Slice01_Enable}
  set_property value [lindex $enable_list 0] ${PARAM_VALUE.mDAC_Slice01_Enable}
}

proc update_PARAM_VALUE.mDAC_Invsinc_Ctrl01 {PARAM_VALUE.mDAC_Invsinc_Ctrl01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Invsinc_Ctrl00 PARAM_VALUE.Converter_Setup} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data_type0    [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set sinc0         [get_property value ${PARAM_VALUE.mDAC_Invsinc_Ctrl00}]

  if {!($slice1_enable)} {
    set_property enabled false ${PARAM_VALUE.mDAC_Invsinc_Ctrl01}
  } else {
    if {$data_type0 == 1 && $slice0_enable} {
      set_property value $sinc0 ${PARAM_VALUE.mDAC_Invsinc_Ctrl01}
      set_property enabled false ${PARAM_VALUE.mDAC_Invsinc_Ctrl01}
    } else {
      set_property enabled true ${PARAM_VALUE.mDAC_Invsinc_Ctrl01}
    }
  }
}

proc update_PARAM_VALUE.mDAC_Data_Type01 {PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data0         [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$sliceSum == 1} {
  	set data_values [list "0" "true"]
  } elseif {$sliceSum == 2} {
    set data_values [get_dacDataFastnet 1 $slice1_enable $slice0_enable $data0 0 0 $band]
  } else {
    set data_values [get_dacData 1 $slice1_enable $slice0_enable $data0 0 0 $band]
  }
  set_property enabled [lindex $data_values 1] ${PARAM_VALUE.mDAC_Data_Type01}
  set_property range [lindex $data_values 0] ${PARAM_VALUE.mDAC_Data_Type01}

}

proc update_PARAM_VALUE.mDAC_Interpolation_Mode01 {PARAM_VALUE.mDAC_Interpolation_Mode01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Interpolation_Mode00 PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.mDAC_Band MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.mDAC_Mode01} {
  set slice1_enable  [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable  [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerMode      [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]
  set data           [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set interpolation0 [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode00}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType         [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
  set datapath       [get_property value ${PARAM_VALUE.mDAC_Mode01}]

  if {$sliceSum == 2} {
    set interp_values [get_dacInterpolationFastnet 1 $slice1_enable $data $mixerMode $slice0_enable $interpolation0 0 0 $band $datapath]
  } else {
    set interp_values [get_dacInterpolation 1 $slice1_enable $data $mixerMode $slice0_enable $interpolation0 0 0 $band $ipType $datapath]
  }
  set_property enabled [lindex $interp_values 1] ${PARAM_VALUE.mDAC_Interpolation_Mode01}
  set_property range [lindex $interp_values 0] ${PARAM_VALUE.mDAC_Interpolation_Mode01}
}

proc update_PARAM_VALUE.mDAC_Decoder_Mode01 {PARAM_VALUE.mDAC_Decoder_Mode01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Decoder_Mode00 PARAM_VALUE.mDAC_Band PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerMode1    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]
  set data1         [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set decoder0      [get_property value ${PARAM_VALUE.mDAC_Decoder_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set decode_values [get_nyquist 1 $slice1_enable $mixerMode1 0 $data1 $slice0_enable $decoder0 0 0 $band $sliceSum]
  set_property enabled [lindex $decode_values 1] ${PARAM_VALUE.mDAC_Decoder_Mode01}
  set_property range [lindex $decode_values 0] ${PARAM_VALUE.mDAC_Decoder_Mode01}
}

proc update_PARAM_VALUE.mDAC_Mixer_Type01 {PARAM_VALUE.mDAC_Mixer_Type01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.mDAC_Mode01} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data1         [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set mixerMode0    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.mDAC_Mode01}]

  set mixer_values [get_dacMixerType 1 $slice1_enable $data1 $slice0_enable $mixerMode0 0 0 $band $ipType $datapath]
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mDAC_Mixer_Type01}
  set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mDAC_Mixer_Type01}
}

proc update_PARAM_VALUE.mDAC_Mixer_Mode01 {PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Mixer_Type01 PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Mode01} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data1         [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set mixerType1    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type01}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.mDAC_Mode01}]

  set mixer_values [get_dacMixerMode 1 $slice1_enable $data1 $mixerType1 $slice0_enable 0 $band $ipType $datapath]
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mDAC_Mixer_Mode01}
  set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mDAC_Mixer_Mode01}
}

proc update_PARAM_VALUE.mDAC_Data_Width01 {PARAM_VALUE.mDAC_Data_Width01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Data_Width00 PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.mDAC_Interpolation_Mode01 PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En PROJECT_PARAM.PACKAGE PROJECT_PARAM.SPEEDGRADE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.mDAC_Data_Width01}]
  set samp_rate     [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set sample_width0 [get_property value ${PARAM_VALUE.mDAC_Data_Width00}]
  set data          [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode01}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set dataMode      [get_property value ${PARAM_VALUE.mDAC_Mode01}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]
  set speedgrade    ${PROJECT_PARAM.SPEEDGRADE}

  set myData [set_valid_dacDataWidths 1 $slice1_enable $samp_rate $sample_width $mixerMode $data $interpolation $slice0_enable $sample_width0 0 0 $band $ipType $dataMode $speedgrade $rf_analyzer]
  set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.mDAC_Data_Width01}
  set_property enabled [lindex $myData 2] ${PARAM_VALUE.mDAC_Data_Width01}
}

proc update_PARAM_VALUE.mDAC_NCO_Freq01 {PARAM_VALUE.mDAC_NCO_Freq01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerMode1    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]
  set nco_freq1     [get_property value ${PARAM_VALUE.mDAC_NCO_Freq01}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]

  set_property range "-10.0,10.0" ${PARAM_VALUE.mDAC_NCO_Freq01}

  set nco_frq_values [get_nco_settings 1 $slice1_enable $mixerMode1 $nco_freq1 $slice0_enable 0 $band]
  set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.mDAC_NCO_Freq01}
  set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.mDAC_NCO_Freq01}
}

proc update_PARAM_VALUE.mDAC_NCO_Phase01 {PARAM_VALUE.mDAC_NCO_Phase01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerMode1    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]
  set phase1        [get_property value ${PARAM_VALUE.mDAC_NCO_Phase01}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]

  set nco_phase_values [get_nco_settings 1 $slice1_enable $mixerMode1 $phase1 $slice0_enable 0 $band]
  set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.mDAC_NCO_Phase01}
  set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.mDAC_NCO_Phase01}
}

proc update_PARAM_VALUE.mDAC_Neg_Quadrature01 {PARAM_VALUE.mDAC_Neg_Quadrature01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.mDAC_Mixer_Type01 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerType1    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type01}]
  set data1         [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set negQuad1      [get_property value ${PARAM_VALUE.mDAC_Neg_Quadrature01}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]

  set neg_quad_values [get_neg_quad 1 $slice1_enable $mixerType1 $data1 $negQuad1 $slice0_enable 0 $band]
  set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.mDAC_Neg_Quadrature01}
  set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.mDAC_Neg_Quadrature01}
}

proc update_PARAM_VALUE.mDAC_Coarse_Mixer_Freq01 {PARAM_VALUE.mDAC_Coarse_Mixer_Freq01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Mixer_Type01 PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerType1    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type01}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  set frq_values [get_coarse_settings 1 $slice1_enable $mixerType1 $mixerMode $slice0_enable 0 $band $ipType]
  set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq01}
  set_property range [lindex $frq_values 0] ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq01}

}

proc update_PARAM_VALUE.mDAC_Nyquist01 {PARAM_VALUE.mDAC_Nyquist01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Data_Type01  PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Nyquist00 PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerMode1    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]
  set data1         [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set nyquist0      [get_property value ${PARAM_VALUE.mDAC_Nyquist00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set nyquist_values [get_nyquist 1 $slice1_enable $mixerMode1 0 $data1 $slice0_enable $nyquist0 0 0 $band $sliceSum]
  set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.mDAC_Nyquist01}
  set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.mDAC_Nyquist01}
}

proc update_PARAM_VALUE.mDAC_Mode01 {PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Data_Type01 MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_DAC0_Slices PROJECT_PARAM.DEVICE} {
  set slice1_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set mode          [get_property value ${PARAM_VALUE.mDAC_Mode01}]
  set mode0         [get_property value ${PARAM_VALUE.mDAC_Mode00}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  #As we can set the sample rate to different values for each tile, the
  #only safe DAC mode is 0. Otherwise the valid NCO frequencies could be
  #different for each tile.
  #if {$ipType > 1} {
  #  set mode [get_dataPathMode 1 $slice1_enable $mode $data $band $slice0_enable $mode0 0 0 $sliceSum]
  #  set_property enabled [lindex $mode 0] ${PARAM_VALUE.mDAC_Mode01}
  #  set_property range [lindex $mode 1] ${PARAM_VALUE.mDAC_Mode01}
  #} else {
    set_property value 0 ${PARAM_VALUE.mDAC_Mode01}
    set_property enabled false ${PARAM_VALUE.mDAC_Mode01}
  #}
}

proc update_PARAM_VALUE.mDAC_RESERVED_1_01 {PARAM_VALUE.mDAC_RESERVED_1_01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Interpolation_Mode01 PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]
  set mode          [get_property value ${PARAM_VALUE.mDAC_Mode01}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode01}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  set dac_ll_enable [get_vnc_en_dac_ll $ipType $vnc_enables]
  
  set enableVal [get_ll $slice0_enable $mixerMode $interpolation $ipType $mode $dac_ll_enable]

  set_property enabled $enableVal ${PARAM_VALUE.mDAC_RESERVED_1_01}
  if {!$enableVal} {
    set_property value 0 ${PARAM_VALUE.mDAC_RESERVED_1_01}
  }
}

proc update_PARAM_VALUE.mDAC_TDD_RTS01 {PARAM_VALUE.mDAC_TDD_RTS01 PARAM_VALUE.mDAC_Mixer_Type01 MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type01}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mDAC_TDD_RTS01}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  set_property enabled $enableVal ${PARAM_VALUE.mDAC_TDD_RTS01}
  if {!$enableVal} {
    set_property value 0 ${PARAM_VALUE.mDAC_TDD_RTS01}
  }
} 

# ****************************************************

# ************** Slice 2 Tab *************************
proc update_PARAM_VALUE.mDAC_Slice02_Enable {PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Band PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Data_Type00 MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data0         [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$sliceSum == 2} {
    # Case for Fastnet devices with 2 slices in a Tile
    set enable_list [get_dacEnable 2 $slice2_enable $slice0_enable $data0 0 0 $band $sliceSum]
  } else {
    set enable_list [get_dacEnable 2 $slice2_enable 0 0 0 0 $band $sliceSum]
  }
  set_property value [lindex $enable_list 0] ${PARAM_VALUE.mDAC_Slice02_Enable}
  set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.mDAC_Slice02_Enable}
}

proc update_PARAM_VALUE.mDAC_Invsinc_Ctrl02 {PARAM_VALUE.mDAC_Invsinc_Ctrl02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.Converter_Setup} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]

  if {!($slice2_enable)} {
    set_property enabled false ${PARAM_VALUE.mDAC_Invsinc_Ctrl02}
  } else {
    set_property enabled true ${PARAM_VALUE.mDAC_Invsinc_Ctrl02}
  }
}

proc update_PARAM_VALUE.mDAC_Data_Type02 {PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Band PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data0         [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$sliceSum == 1} {
  	set data_values [list "0" "true"]
  } elseif {$sliceSum == 2} {
    # Case for Fastnet devices with 2 slices in a Tile
    set data_values [get_dacDataFastnet 2 $slice2_enable $slice0_enable $data0 0 0 $band]
  } else {
    set data_values [get_dacData 2 $slice2_enable $slice0_enable $data0 0 0 $band]
  }
  set_property enabled [lindex $data_values 1] ${PARAM_VALUE.mDAC_Data_Type02}
  set_property range [lindex $data_values 0] ${PARAM_VALUE.mDAC_Data_Type02}

}

proc update_PARAM_VALUE.mDAC_Interpolation_Mode02 {PARAM_VALUE.mDAC_Interpolation_Mode02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Interpolation_Mode00 PARAM_VALUE.mDAC_Band MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.mDAC_Mode02} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data          [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set interp0       [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
  set datapath      [get_property value ${PARAM_VALUE.mDAC_Mode02}]

  if {$sliceSum == 2} {
    set interp_values [get_dacInterpolationFastnet 2 $slice2_enable $data $mixerMode $slice0_enable $interp0 0 0 $band $datapath]
  } else {
    set interp_values [get_dacInterpolation 2 $slice2_enable $data $mixerMode $slice0_enable $interp0 0 0 $band $ipType $datapath]
  }
  set_property enabled [lindex $interp_values 1] ${PARAM_VALUE.mDAC_Interpolation_Mode02}
  set_property range [lindex $interp_values 0] ${PARAM_VALUE.mDAC_Interpolation_Mode02}

}

proc update_PARAM_VALUE.mDAC_Decoder_Mode02 {PARAM_VALUE.mDAC_Decoder_Mode02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Decoder_Mode00 PARAM_VALUE.mDAC_Band PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerMode2    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set data2         [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set decoder0      [get_property value ${PARAM_VALUE.mDAC_Decoder_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set decode_values [get_nyquist 2 $slice2_enable $mixerMode2 0 $data2 $slice0_enable $decoder0 0 0 $band $sliceSum]
  set_property enabled [lindex $decode_values 1] ${PARAM_VALUE.mDAC_Decoder_Mode02}
  set_property range [lindex $decode_values 0] ${PARAM_VALUE.mDAC_Decoder_Mode02}
}

proc update_PARAM_VALUE.mDAC_Mixer_Type02 {PARAM_VALUE.mDAC_Mixer_Type02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.mDAC_Mode02} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data2         [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set mixerMode0    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
  set datapath      [get_property value ${PARAM_VALUE.mDAC_Mode02}]

  if {$sliceSum == 2 && $band == 0} {
    set mixer_values [get_dacMixerType 1 $slice2_enable $data2 $slice0_enable $mixerMode0 0 0 $band $ipType $datapath]
  } else {
    set mixer_values [get_dacMixerType 2 $slice2_enable $data2 $slice0_enable $mixerMode0 0 0 $band $ipType $datapath]
  }
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mDAC_Mixer_Type02}
  set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mDAC_Mixer_Type02}

}

proc update_PARAM_VALUE.mDAC_Mixer_Mode02 {PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Mixer_Type02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.mDAC_Mode02} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set data2         [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set mixerType2    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type02}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.mDAC_Mode02}]

  if {$sliceSum == 2 && $band == 0} {
    set mixer_values [get_dacMixerMode 1 $slice2_enable $data2 $mixerType2 $slice0_enable 0 $band $ipType $datapath]
  } else {
    set mixer_values [get_dacMixerMode 2 $slice2_enable $data2 $mixerType2 $slice0_enable 0 $band $ipType $datapath]
  }
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mDAC_Mixer_Mode02}
  set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mDAC_Mixer_Mode02}
}

proc update_PARAM_VALUE.mDAC_Data_Width02 {PARAM_VALUE.mDAC_Data_Width02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Interpolation_Mode02 PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Data_Width00 PARAM_VALUE.mDAC_Band PROJECT_PARAM.PACKAGE PROJECT_PARAM.SPEEDGRADE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.mDAC_Data_Width02}]
  set samp_rate     [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set data          [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode02}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set sample_width0 [get_property value ${PARAM_VALUE.mDAC_Data_Width00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set dataMode      [get_property value ${PARAM_VALUE.mDAC_Mode02}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]
  set speedgrade    ${PROJECT_PARAM.SPEEDGRADE}

  if {$sliceSum == 2 && $band == 0} {
    set myData [set_valid_dacDataWidths 1 $slice2_enable $samp_rate $sample_width $mixerMode $data $interpolation $slice0_enable $sample_width0 0 0 $band $ipType $dataMode $speedgrade $rf_analyzer]
  } else {
    set myData [set_valid_dacDataWidths 2 $slice2_enable $samp_rate $sample_width $mixerMode $data $interpolation $slice0_enable $sample_width0 0 0 $band $ipType $dataMode $speedgrade $rf_analyzer]
  }
  set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.mDAC_Data_Width02}
  set_property enabled [lindex $myData 2] ${PARAM_VALUE.mDAC_Data_Width02}
}

proc update_PARAM_VALUE.mDAC_NCO_Freq02 {PARAM_VALUE.mDAC_NCO_Freq02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerMode2    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set nco_freq2     [get_property value ${PARAM_VALUE.mDAC_NCO_Freq02}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]

  set_property range "-10.0,10.0" ${PARAM_VALUE.mDAC_NCO_Freq02}

  set nco_frq_values [get_nco_settings 2 $slice2_enable $mixerMode2 $nco_freq2 $slice0_enable 0 $band]
  set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.mDAC_NCO_Freq02}
}

proc update_PARAM_VALUE.mDAC_NCO_Phase02 {PARAM_VALUE.mDAC_NCO_Phase02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerMode2    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set phase2        [get_property value ${PARAM_VALUE.mDAC_NCO_Phase02}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]

  set nco_phase_values [get_nco_settings 2 $slice2_enable $mixerMode2 $phase2 $slice0_enable 0 $band]
  set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.mDAC_NCO_Phase02}
}

proc update_PARAM_VALUE.mDAC_Neg_Quadrature02 {PARAM_VALUE.mDAC_Neg_Quadrature02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Mixer_Type02 PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerType2    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type02}]
  set data2         [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set negQuad2      [get_property value ${PARAM_VALUE.mDAC_Neg_Quadrature02}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]

  set neg_quad_values [get_neg_quad 2 $slice2_enable $mixerType2 $data2 $negQuad2 $slice0_enable 0 $band]
  set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.mDAC_Neg_Quadrature02}
  set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.mDAC_Neg_Quadrature02}
}

proc update_PARAM_VALUE.mDAC_Coarse_Mixer_Freq02 {PARAM_VALUE.mDAC_Coarse_Mixer_Freq02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Mixer_Type02 PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerType2    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type02}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  set frq_values [get_coarse_settings 2 $slice2_enable $mixerType2 $mixerMode $slice0_enable 0 $band $ipType]
  set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq02}
  set_property range [lindex $frq_values 0] ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq02}
}

proc update_PARAM_VALUE.mDAC_Nyquist02 {PARAM_VALUE.mDAC_Nyquist02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Nyquist00 PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mixerMode2    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set data2         [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set nyquist0      [get_property value ${PARAM_VALUE.mDAC_Nyquist00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set nyquist_values [get_nyquist 2 $slice2_enable $mixerMode2 0 $data2 $slice0_enable $nyquist0 0 0 $band $sliceSum]
  set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.mDAC_Nyquist02}
  set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.mDAC_Nyquist02}
}

proc update_PARAM_VALUE.mDAC_Mode02 {PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Data_Type02 MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mode          [get_property value ${PARAM_VALUE.mDAC_Mode02}]
  set mode0         [get_property value ${PARAM_VALUE.mDAC_Mode00}]
  set data          [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  #As we can set the sample rate to different values for each tile, the
  #only safe DAC mode is 0. Otherwise the valid NCO frequencies could be
  #different for each tile.
  #if {$ipType > 1} {
  #  set mode [get_dataPathMode 2 $slice2_enable $mode $data $band $slice0_enable $mode0 0 0 $sliceSum]
  #  set_property enabled [lindex $mode 0] ${PARAM_VALUE.mDAC_Mode02}
  #  set_property range [lindex $mode 1] ${PARAM_VALUE.mDAC_Mode02}
  #} else {
    set_property value 0 ${PARAM_VALUE.mDAC_Mode02}
    set_property enabled false ${PARAM_VALUE.mDAC_Mode02}
  #}
}

proc update_PARAM_VALUE.mDAC_RESERVED_1_02 {PARAM_VALUE.mDAC_RESERVED_1_02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Interpolation_Mode02 PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set mode          [get_property value ${PARAM_VALUE.mDAC_Mode02}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode02}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  set dac_ll_enable [get_vnc_en_dac_ll $ipType $vnc_enables]
  
  set enableVal [get_ll $slice0_enable $mixerMode $interpolation $ipType $mode $dac_ll_enable]

  set_property enabled $enableVal ${PARAM_VALUE.mDAC_RESERVED_1_02}
  if {!$enableVal} {
    set_property value 0 ${PARAM_VALUE.mDAC_RESERVED_1_02}
  }
}

proc update_PARAM_VALUE.mDAC_TDD_RTS02 {PARAM_VALUE.mDAC_TDD_RTS02 PARAM_VALUE.mDAC_Mixer_Type02 MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type02}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mDAC_TDD_RTS02}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  set_property enabled $enableVal ${PARAM_VALUE.mDAC_TDD_RTS02}
  if {!$enableVal} {
    set_property value 0 ${PARAM_VALUE.mDAC_TDD_RTS02}
  }
} 

# ****************************************************

# ************** Slice 3 Tab *************************
proc update_PARAM_VALUE.mDAC_Slice03_Enable {PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Band PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set data0         [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set data2         [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set enable_list [get_dacEnable 3 $slice3_enable $slice0_enable $data0 $slice2_enable $data2 $band $sliceSum]
  set_property value [lindex $enable_list 0] ${PARAM_VALUE.mDAC_Slice03_Enable}
  set_property enabled [lindex $enable_list 1] ${PARAM_VALUE.mDAC_Slice03_Enable}
}

proc update_PARAM_VALUE.mDAC_Invsinc_Ctrl03 {PARAM_VALUE.mDAC_Invsinc_Ctrl03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Invsinc_Ctrl02 PARAM_VALUE.Converter_Setup} {
  set slice43_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice02_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set data_type2     [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set sinc2          [get_property value ${PARAM_VALUE.mDAC_Invsinc_Ctrl02}]

  if {!($slice43_enable)} {
    set_property enabled false ${PARAM_VALUE.mDAC_Invsinc_Ctrl03}
  } else {
    if {$data_type2 == 1 && $slice02_enable} {
      set_property value $sinc2 ${PARAM_VALUE.mDAC_Invsinc_Ctrl03}
      set_property enabled false ${PARAM_VALUE.mDAC_Invsinc_Ctrl03}
    } else {
      set_property enabled true ${PARAM_VALUE.mDAC_Invsinc_Ctrl03}
    }
  }
}

proc update_PARAM_VALUE.mDAC_Data_Type03 {PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Band PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set data0         [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set data2         [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$sliceSum == 1} {
  	set data_values [list "0" "true"]
  } elseif {$sliceSum == 2} {
    set data_values [get_dacDataFastnet 3 $slice3_enable $slice0_enable $data0 $slice2_enable $data2 $band]
  } else {
    set data_values [get_dacData 3 $slice3_enable $slice0_enable $data0 $slice2_enable $data2 $band]
  }
  set_property enabled [lindex $data_values 1] ${PARAM_VALUE.mDAC_Data_Type03}
  set_property range [lindex $data_values 0] ${PARAM_VALUE.mDAC_Data_Type03}
}

proc update_PARAM_VALUE.mDAC_Interpolation_Mode03 {PARAM_VALUE.mDAC_Interpolation_Mode03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Interpolation_Mode02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Interpolation_Mode00 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Band MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices PARAM_VALUE.mDAC_Mode03} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]
  set data          [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set interp2       [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode02}]
  set interp0       [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]
  set datapath      [get_property value ${PARAM_VALUE.mDAC_Mode03}]

  if {$sliceSum == 2 && $band == 5} {
    set interp_values [get_dacInterpolationFastnet 3 $slice3_enable $data $mixerMode $slice0_enable $interp0 $slice2_enable $interp2 $band $datapath]
  } else {
    set interp_values [get_dacInterpolation 3 $slice3_enable $data $mixerMode $slice0_enable $interp0 $slice2_enable $interp2 $band $ipType $datapath]
  }
  set_property enabled [lindex $interp_values 1] ${PARAM_VALUE.mDAC_Interpolation_Mode03}
  set_property range [lindex $interp_values 0] ${PARAM_VALUE.mDAC_Interpolation_Mode03}

}

proc update_PARAM_VALUE.mDAC_Decoder_Mode03 {PARAM_VALUE.mDAC_Decoder_Mode03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Decoder_Mode02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Decoder_Mode00 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Band PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set mixerMode3    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]
  set data3         [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set decoder0      [get_property value ${PARAM_VALUE.mDAC_Decoder_Mode00}]
  set decoder2      [get_property value ${PARAM_VALUE.mDAC_Decoder_Mode02}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set decode_values [get_nyquist 3 $slice3_enable $mixerMode3 0 $data3 $slice0_enable $decoder0 $slice2_enable $decoder2 $band $sliceSum]
  set_property enabled [lindex $decode_values 1] ${PARAM_VALUE.mDAC_Decoder_Mode03}
  set_property range [lindex $decode_values 0] ${PARAM_VALUE.mDAC_Decoder_Mode03}
}

proc update_PARAM_VALUE.mDAC_Mixer_Type03 {PARAM_VALUE.mDAC_Mixer_Type03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.mDAC_Mode03} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set data3         [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set mixerMode2    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set mixerMode0    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.mDAC_Mode03}]

  set mixer_values [get_dacMixerType 3 $slice3_enable $data3 $slice0_enable $mixerMode0 $slice2_enable $mixerMode2 $band $ipType $datapath]
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mDAC_Mixer_Type03}
  set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mDAC_Mixer_Type03}
}

proc update_PARAM_VALUE.mDAC_Mixer_Mode03 {PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Mixer_Type03 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Mode03} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set data3         [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set mixerType3    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type03}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set datapath      [get_property value ${PARAM_VALUE.mDAC_Mode03}]

  set mixer_values [get_dacMixerMode 3 $slice3_enable $data3 $mixerType3 $slice0_enable $slice2_enable $band $ipType $datapath]
  set_property enabled [lindex $mixer_values 1] ${PARAM_VALUE.mDAC_Mixer_Mode03}
  set_property range [lindex $mixer_values 0] ${PARAM_VALUE.mDAC_Mixer_Mode03}
}

proc update_PARAM_VALUE.mDAC_Data_Width03 {PARAM_VALUE.mDAC_Data_Width03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Data_Width02 PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Interpolation_Mode03 PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Data_Width00 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Band MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En PROJECT_PARAM.PACKAGE PROJECT_PARAM.SPEEDGRADE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_RF_Analyzer} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set sample_width  [get_property value ${PARAM_VALUE.mDAC_Data_Width03}]
  set samp_rate     [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set sample_width0 [get_property value ${PARAM_VALUE.mDAC_Data_Width00}]
  set sample_width2 [get_property value ${PARAM_VALUE.mDAC_Data_Width02}]
  set data          [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode03}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set dataMode      [get_property value ${PARAM_VALUE.mDAC_Mode03}]
  set rf_analyzer   [get_property value ${MODELPARAM_VALUE.C_RF_Analyzer}]
  set speedgrade    ${PROJECT_PARAM.SPEEDGRADE}

  set myData [set_valid_dacDataWidths 3 $slice3_enable $samp_rate $sample_width $mixerMode $data $interpolation $slice0_enable $sample_width0 $slice2_enable $sample_width2 $band $ipType $dataMode $speedgrade $rf_analyzer]
  set_property enabled [lindex $myData 2] ${PARAM_VALUE.mDAC_Data_Width03}
  set_property range_value "[lindex $myData 0], [lindex $myData 1]" ${PARAM_VALUE.mDAC_Data_Width03}
}

proc update_PARAM_VALUE.mDAC_NCO_Freq03 {PARAM_VALUE.mDAC_NCO_Freq03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set mixerMode3    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]
  set nco_freq3     [get_property value ${PARAM_VALUE.mDAC_NCO_Freq03}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]

  set_property range "-10.0,10.0" ${PARAM_VALUE.mDAC_NCO_Freq03}
  set nco_frq_values [get_nco_settings 3 $slice3_enable $mixerMode3 $nco_freq3 $slice0_enable $slice2_enable $band]
  set_property enabled [lindex $nco_frq_values 1] ${PARAM_VALUE.mDAC_NCO_Freq03}
  set_property value [lindex $nco_frq_values 0] ${PARAM_VALUE.mDAC_NCO_Freq03}

}

proc update_PARAM_VALUE.mDAC_NCO_Phase03 {PARAM_VALUE.mDAC_NCO_Phase03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set mixerMode3    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]
  set phase3        [get_property value ${PARAM_VALUE.mDAC_NCO_Phase03}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]

  set nco_phase_values [get_nco_settings 3 $slice3_enable $mixerMode3 $phase3 $slice0_enable $slice2_enable $band]
  set_property enabled [lindex $nco_phase_values 1] ${PARAM_VALUE.mDAC_NCO_Phase03}
  set_property value [lindex $nco_phase_values 0] ${PARAM_VALUE.mDAC_NCO_Phase03}
}

proc update_PARAM_VALUE.mDAC_Neg_Quadrature03 {PARAM_VALUE.mDAC_Neg_Quadrature03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Mixer_Type03 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set mixerType3    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type03}]
  set negQuad3      [get_property value ${PARAM_VALUE.mDAC_Neg_Quadrature03}]
  set data3         [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]

  set neg_quad_values [get_neg_quad 3 $slice3_enable $mixerType3 $data3 $negQuad3 $slice0_enable $slice2_enable $band]
  set_property enabled [lindex $neg_quad_values 1] ${PARAM_VALUE.mDAC_Neg_Quadrature03}
  set_property value [lindex $neg_quad_values 0] ${PARAM_VALUE.mDAC_Neg_Quadrature03}
}

proc update_PARAM_VALUE.mDAC_Coarse_Mixer_Freq03 {PARAM_VALUE.mDAC_Coarse_Mixer_Freq03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Mixer_Type03 PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set mixerType3    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type03}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  set frq_values [get_coarse_settings 3 $slice3_enable $mixerType3 $mixerMode $slice0_enable $slice2_enable $band $ipType]
  set_property enabled [lindex $frq_values 1] ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq03}
  set_property range [lindex $frq_values 0] ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq03}
}

proc update_PARAM_VALUE.mDAC_Nyquist03 {PARAM_VALUE.mDAC_Nyquist03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Nyquist02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Nyquist00 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Band PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set mixerMode3    [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]
  set dataType3     [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set nyquist0      [get_property value ${PARAM_VALUE.mDAC_Nyquist00}]
  set nyquist2      [get_property value ${PARAM_VALUE.mDAC_Nyquist02}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  set nyquist_values [get_nyquist 3 $slice3_enable $mixerMode3 0 $dataType3 $slice0_enable $nyquist0 $slice2_enable $nyquist2 $band $sliceSum]
  set_property enabled [lindex $nyquist_values 1] ${PARAM_VALUE.mDAC_Nyquist03}
  set_property range [lindex $nyquist_values 0] ${PARAM_VALUE.mDAC_Nyquist03}
}

proc update_PARAM_VALUE.mDAC_Mode03 {PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Data_Type03 MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_DAC0_Slices} {
  set slice3_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice2_enable [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set mode          [get_property value ${PARAM_VALUE.mDAC_Mode03}]
  set mode0         [get_property value ${PARAM_VALUE.mDAC_Mode00}]
  set mode2         [get_property value ${PARAM_VALUE.mDAC_Mode02}]
  set data          [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set band          [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  #As we can set the sample rate to different values for each tile, the
  #only safe DAC mode is 0. Otherwise the valid NCO frequencies could be
  #different for each tile.
  #if {$ipType > 1} {
  #  set mode [get_dataPathMode 3 $slice3_enable $mode $data $band $slice0_enable $mode0 $slice2_enable $mode2 $sliceSum]
  #  set_property enabled [lindex $mode 0] ${PARAM_VALUE.mDAC_Mode03}
  #  set_property range [lindex $mode 1] ${PARAM_VALUE.mDAC_Mode03}
  #} else {
    set_property value 0 ${PARAM_VALUE.mDAC_Mode03}
    set_property enabled false ${PARAM_VALUE.mDAC_Mode03}
  #}
}

proc update_PARAM_VALUE.mDAC_RESERVED_1_03 {PARAM_VALUE.mDAC_RESERVED_1_03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.Converter_Setup PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.mDAC_Interpolation_Mode03 PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type} {
  set slice0_enable [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set mixerMode     [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]
  set mode          [get_property value ${PARAM_VALUE.mDAC_Mode03}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode03}]
  set vnc_enables   [get_property value ${PARAM_VALUE.RESERVED_3}]
  set dac_ll_enable [get_vnc_en_dac_ll $ipType $vnc_enables]
  
  set enableVal [get_ll $slice0_enable $mixerMode $interpolation $ipType $mode $dac_ll_enable]

  set_property enabled $enableVal ${PARAM_VALUE.mDAC_RESERVED_1_03}
  if {!$enableVal} {
    set_property value 0 ${PARAM_VALUE.mDAC_RESERVED_1_03}
  }
}

proc update_PARAM_VALUE.mDAC_TDD_RTS03 {PARAM_VALUE.mDAC_TDD_RTS03 PARAM_VALUE.mDAC_Mixer_Type03 MODELPARAM_VALUE.C_IP_Type} {
  set mixer_type    [get_property value ${PARAM_VALUE.mDAC_Mixer_Type03}]
  set mTDD_RTS      [get_property value ${PARAM_VALUE.mDAC_TDD_RTS03}]
  set ipType        [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  if {$ipType > 1 && $mixer_type != 3} {
    set enableVal true
  } else {
  	set enableVal false
  }

  set_property enabled $enableVal ${PARAM_VALUE.mDAC_TDD_RTS03}
  if {!$enableVal} {
    set_property value 0 ${PARAM_VALUE.mDAC_TDD_RTS03}
  }
} 

# ****************************************************



# --------------------------------------------------------------------------------
# ---------------------- Validate procs for Tile 4 -------------------------------
# --------------------------------------------------------------------------------
proc validate_PARAM_VALUE.mDAC_Fabric_Freq {PARAM_VALUE.mDAC_Fabric_Freq PARAM_VALUE.mDAC_Enable} {
  set tile_enabled [get_property value ${PARAM_VALUE.mDAC_Enable}]
  set freq [get_property value ${PARAM_VALUE.mDAC_Fabric_Freq}]

  if {$tile_enabled == 1 && $freq == 0.0} {
    set_property errmsg "Invalid configuration. Current settings do not generate the same AXI4-Stream clock frequency for all converters in tile" ${PARAM_VALUE.mDAC_Fabric_Freq}
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_Band {PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice02_Enable} {
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]

  if {$band != 0 } {
    set result [validate_band $band $slice0_enabled $slice2_enabled]
    if {$result == 1} {
      set_property errmsg "Selected Multiband Mode requires slice 0 to be enabled" ${PARAM_VALUE.mDAC_Band}
    } elseif {$result == 2} {
      set_property errmsg "Selected Multiband Mode requires slice 2 to be enabled" ${PARAM_VALUE.mDAC_Band}
    } elseif {$result == 3} {
      set_property errmsg "Selected Multiband Mode requires slice 0 and 2 to be enabled" ${PARAM_VALUE.mDAC_Band}
    }
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_Data_Type00 {PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Slice02_Enable MODELPARAM_VALUE.C_DAC0_Slices} {
  set data0          [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set data1          [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set data2          [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$slice0_enabled} {
    if {$sliceSum == 4} {
      set result [validate_data_types $data0 $slice1_enabled $data1]
    } else {
      set result [validate_data_types $data0 $slice2_enabled $data2]
    }
    if {$band == 0 || $band == 2} {
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to output I/Q data." ${PARAM_VALUE.mDAC_Data_Type00}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 1 must also be set to I/Q data." ${PARAM_VALUE.mDAC_Data_Type00}
      }
    }
  }
  # Always return true because I want the mixer mode to update
  return true
}

proc validate_PARAM_VALUE.mDAC_Mixer_Mode00 {PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Slice02_Enable MODELPARAM_VALUE.C_DAC0_Slices} {
  set mixer0         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set mixer1         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]
  set mixer2         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$band == 0 || $band == 2} {
    if {$slice0_enabled} {
      if {$sliceSum == 4} {
        set result [validate_mixer_modes $mixer0 $slice1_enabled $mixer1]
      } else {
        set result [validate_mixer_modes $mixer0 $slice2_enabled $mixer2]
      }
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 1 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mDAC_Mixer_Mode00}
      # } elseif {$result == 1} {
      #   set_property errmsg "Invalid configuration. Converter 1 Mixer Mode must also be set to I/Q->I/Q." ${PARAM_VALUE.mDAC_Mixer_Mode00}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_Data_Type01 {PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.mDAC_Band} {
  set data0          [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set data1          [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]

  if {$band == 0 || $band == 2} {
    if {$slice1_enabled} {
      set result [validate_data_types $data1 $slice0_enabled $data0]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 0 must be enabled to output I/Q data." ${PARAM_VALUE.mDAC_Data_Type01}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 0 must also be set to I/Q data." ${PARAM_VALUE.mDAC_Data_Type01}
      }
    }
  }
  # Always return true becasue I want the mixer mode to update
  return true
}

proc validate_PARAM_VALUE.mDAC_Mixer_Mode01 {PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band} {
  set mixer0         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set mixer1         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]

  if {$band == 0 || $band == 2} {
    if {$slice1_enabled} {
      set result [validate_mixer_modes $mixer1 $slice0_enabled $mixer0]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 0 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mDAC_Mixer_Mode01}
      # } elseif {$result == 1} {
      #   set_property errmsg "Invalid configuration. Converter 0 Mixer Mode must also be set to I/Q->I/Q." ${PARAM_VALUE.mDAC_Mixer_Mode01}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_Data_Type02 {PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Slice00_Enable MODELPARAM_VALUE.C_DAC0_Slices} {
  set data2          [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set data3          [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set data0          [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$slice2_enabled} {
    if {$sliceSum == 4} {
      set result [validate_data_types $data2 $slice3_enabled $data3]
    } else {
      set result [validate_data_types $data2 $slice0_enabled $data0]
    }
    if {$result == 0} {
      set_property errmsg "Invalid configuration. Converter 3 must be enabled to output I/Q data." ${PARAM_VALUE.mDAC_Data_Type02}
    } elseif {$result == 1} {
      set_property errmsg "Invalid configuration. Converter 3 must also be set to I/Q data." ${PARAM_VALUE.mDAC_Data_Type02}
    }
  }
   # Always return true becasue I want the mixer mode to update
  return true
}

proc validate_PARAM_VALUE.mDAC_Data_Type02 {PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Slice00_Enable MODELPARAM_VALUE.C_DAC0_Slices} {
  set data2          [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set data3          [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set data0          [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$band == 0 || $band == 1} {
    if {$slice2_enabled} {
      if {$sliceSum == 4} {
        set result [validate_data_types $data2 $slice3_enabled $data3]
      } else {
        set result [validate_data_types $data2 $slice0_enabled $data0]
      }
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 3 must be enabled to output I/Q data." ${PARAM_VALUE.mDAC_Data_Type02}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 3 must also be set to I/Q data." ${PARAM_VALUE.mDAC_Data_Type02}
      }
    }
  }
   # Always return true becasue I want the mixer mode to update
  return true
}

proc validate_PARAM_VALUE.mDAC_Mixer_Mode02 {PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Slice00_Enable MODELPARAM_VALUE.C_DAC0_Slices} {
  set mixer2         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set mixer3         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]
  set mixer0         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]
  set sliceSum       [get_property value ${MODELPARAM_VALUE.C_DAC0_Slices}]

  if {$band == 0 || $band == 1} {
    if {$slice2_enabled} {
      if {$sliceSum == 4} {
        set result [validate_mixer_modes $mixer2 $slice3_enabled $mixer3]
      } else {
        set result [validate_mixer_modes $mixer2 $slice0_enabled $mixer0]
      }
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 3 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mDAC_Mixer_Mode02}
      # } elseif {$result == 1} {
      #   set_property errmsg "Invalid configuration. Converter 3 Mixer Mode must also be set to I/Q->I/Q." ${PARAM_VALUE.mDAC_Mixer_Mode02}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_Data_Type03 {PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Band} {
  set data0          [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set data1          [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice1_enabled [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]

  if {$band == 0 || $band == 1} {
    if {$slice1_enabled} {
      set result [validate_data_types $data1 $slice0_enabled $data0]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 2 must be enabled to output I/Q data." ${PARAM_VALUE.mDAC_Data_Type03}
      } elseif {$result == 1} {
        set_property errmsg "Invalid configuration. Converter 2 must also be set to I/Q data." ${PARAM_VALUE.mDAC_Data_Type03}
      }
    }
  }
  # Always return true becasue I want the mixer mode to update
  return true
}

proc validate_PARAM_VALUE.mDAC_Mixer_Mode03 {PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Band} {
  set mixer2         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set mixer3         [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice3_enabled [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]

  if {$band == 0 || $band == 1} {
    if {$slice3_enabled} {
      set result [validate_mixer_modes $mixer3 $slice2_enabled $mixer2]
      if {$result == 0} {
        set_property errmsg "Invalid configuration. Converter 2 must be enabled to use selected Mixer Mode." ${PARAM_VALUE.mDAC_Mixer_Mode03}
      # } elseif {$result == 1} {
      #   set_property errmsg "Invalid configuration. Converter 2 Mixer Mode must also be set to I/Q->I/Q." ${PARAM_VALUE.mDAC_Mixer_Mode03}
      }
    }
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_Mode00 {PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En} {
  set enable       [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set dacMode      [get_property value ${PARAM_VALUE.mDAC_Mode00}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set Tile0On      [get_property value ${PARAM_VALUE.DAC228_En}]
  set Tile1On      [get_property value ${PARAM_VALUE.DAC229_En}]
  set Tile2On      [get_property value ${PARAM_VALUE.DAC230_En}]
  set Tile3On      [get_property value ${PARAM_VALUE.DAC231_En}]

  set validate 0
  if {$Tile0On} {
    set dataModeDict [get_metaparam_value "dac0_mode"]
    set validate 1
  } elseif {$Tile1On} {
    set dataModeDict [get_metaparam_value "dac1_mode"]
    set validate 1
  } elseif {$Tile2On} {
    set dataModeDict [get_metaparam_value "dac2_mode"]
    set validate 1
  } elseif {$Tile3On} {
    set dataModeDict [get_metaparam_value "dac3_mode"]
    set validate 1
  }


  if {$ipType > 1 && $enable && $validate == 1} {
    set val [validate_dataPathMode 0 $dacMode $dataModeDict]
    if {$val == 1} {
      set_property errmsg "Invalid Data Path Mode. All slices must be using Mode 0 to enable" ${PARAM_VALUE.mDAC_Mode00}
    }
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_NCO_Freq00 {PARAM_VALUE.mDAC_NCO_Freq00 PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Mixer_Type00} {
  set freq       [get_property value ${PARAM_VALUE.mDAC_NCO_Freq00}]
  set datapath   [get_property value ${PARAM_VALUE.mDAC_Mode00}]
  set mixerType  [get_property value ${PARAM_VALUE.mDAC_Mixer_Type00}]
  set sampleRate [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]

  if {($datapath == 1 || $datapath == 2) && $mixerType == 2} {
    set val [validate_fineFreq $sampleRate $freq $datapath]
    if {$val == 0} {
      set_property errmsg "Current NCO frequency is not supported in selected datapath mode. See PG269 for valid ranges." ${PARAM_VALUE.mDAC_NCO_Freq00}
    }    
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_Mode01 {PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En PARAM_VALUE.mDAC_Band} {
  set enable       [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set enable0      [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set dacMode      [get_property value ${PARAM_VALUE.mDAC_Mode01}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set Tile0On      [get_property value ${PARAM_VALUE.DAC228_En}]
  set Tile1On      [get_property value ${PARAM_VALUE.DAC229_En}]
  set Tile2On      [get_property value ${PARAM_VALUE.DAC230_En}]
  set Tile3On      [get_property value ${PARAM_VALUE.DAC231_En}]
  set band         [get_property value ${PARAM_VALUE.mDAC_Band}]

  set validate 0
  if {$Tile0On} {
    set dataModeDict [get_metaparam_value "dac0_mode"]
    set validate 1
  } elseif {$Tile1On} {
    set dataModeDict [get_metaparam_value "dac1_mode"]
    set validate 1
  } elseif {$Tile2On} {
    set dataModeDict [get_metaparam_value "dac2_mode"]
    set validate 1
  } elseif {$Tile3On} {
    set dataModeDict [get_metaparam_value "dac3_mode"]
    set validate 1
  }

  if {$ipType > 1 && ($enable || (($band == 1 || $band == 3 || $band == 4 || $band == 5) && $enable0)) && $validate == 1} {
    set val [validate_dataPathMode 1 $dacMode $dataModeDict]
    if {$val == 1} {
      set_property errmsg "Invalid Data Path Mode. All slices must be using Mode 0 to enable" ${PARAM_VALUE.mDAC_Mode01}
    }
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_NCO_Freq01 {PARAM_VALUE.mDAC_NCO_Freq01 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Mixer_Type01} {
  set freq       [get_property value ${PARAM_VALUE.mDAC_NCO_Freq01}]
  set datapath   [get_property value ${PARAM_VALUE.mDAC_Mode01}]
  set mixerType  [get_property value ${PARAM_VALUE.mDAC_Mixer_Type01}]
  set sampleRate [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]

  if {($datapath == 1 || $datapath == 2) && $mixerType == 2} {
    set val [validate_fineFreq $sampleRate $freq $datapath]
    if {$val == 0} {
      set_property errmsg "Current NCO frequency is not supported in selected datapath mode. See PG269 for valid ranges." ${PARAM_VALUE.mDAC_NCO_Freq01}
    }    
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_Mode02 {PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode03 MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En PARAM_VALUE.mDAC_Band} {
  set enable       [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set enable0      [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set dacMode      [get_property value ${PARAM_VALUE.mDAC_Mode02}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set Tile0On      [get_property value ${PARAM_VALUE.DAC228_En}]
  set Tile1On      [get_property value ${PARAM_VALUE.DAC229_En}]
  set Tile2On      [get_property value ${PARAM_VALUE.DAC230_En}]
  set Tile3On      [get_property value ${PARAM_VALUE.DAC231_En}]
  set band         [get_property value ${PARAM_VALUE.mDAC_Band}]

  set validate 0
  if {$Tile0On} {
    set dataModeDict [get_metaparam_value "dac0_mode"]
    set validate 1
  } elseif {$Tile1On} {
    set dataModeDict [get_metaparam_value "dac1_mode"]
    set validate 1
  } elseif {$Tile2On} {
    set dataModeDict [get_metaparam_value "dac2_mode"]
    set validate 1
  } elseif {$Tile3On} {
    set dataModeDict [get_metaparam_value "dac3_mode"]
    set validate 1
  }

  if {$ipType > 1 && ($enable || ($band == 4 && $enable0)) && $validate == 1} {
    set val [validate_dataPathMode 2 $dacMode $dataModeDict]
    if {$val == 1} {
      set_property errmsg "Invalid Data Path Mode. All slices must be using Mode 0 to enable" ${PARAM_VALUE.mDAC_Mode02}
    }
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_NCO_Freq02 {PARAM_VALUE.mDAC_NCO_Freq02 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Mixer_Type02} {
  set freq       [get_property value ${PARAM_VALUE.mDAC_NCO_Freq02}]
  set datapath   [get_property value ${PARAM_VALUE.mDAC_Mode02}]
  set mixerType  [get_property value ${PARAM_VALUE.mDAC_Mixer_Type02}]
  set sampleRate [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]

  if {($datapath == 1 || $datapath == 2) && $mixerType == 2} {
    set val [validate_fineFreq $sampleRate $freq $datapath]
    if {$val == 0} {
      set_property errmsg "Current NCO frequency is not supported in selected datapath mode. See PG269 for valid ranges." ${PARAM_VALUE.mDAC_NCO_Freq02}
    }    
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_Mode03 {PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Mode02 MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En PARAM_VALUE.mDAC_Band} {
  set enable       [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set enable0      [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set enable2      [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set dacMode      [get_property value ${PARAM_VALUE.mDAC_Mode03}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set Tile0On      [get_property value ${PARAM_VALUE.DAC228_En}]
  set Tile1On      [get_property value ${PARAM_VALUE.DAC229_En}]
  set Tile2On      [get_property value ${PARAM_VALUE.DAC230_En}]
  set Tile3On      [get_property value ${PARAM_VALUE.DAC231_En}]
  set band         [get_property value ${PARAM_VALUE.mDAC_Band}]

  set validate 0
  if {$Tile0On} {
    set dataModeDict [get_metaparam_value "dac0_mode"]
    set validate 1
  } elseif {$Tile1On} {
    set dataModeDict [get_metaparam_value "dac1_mode"]
    set validate 1
  } elseif {$Tile2On} {
    set dataModeDict [get_metaparam_value "dac2_mode"]
    set validate 1
  } elseif {$Tile3On} {
    set dataModeDict [get_metaparam_value "dac3_mode"]
    set validate 1
  }

  if {$ipType > 1  && ($enable || (($band == 2 || $band == 3) && $enable2) || ($band == 4 && $enable0)) && $validate == 1} {
    set val [validate_dataPathMode 3 $dacMode $dataModeDict]
    if {$val == 1} {
      set_property errmsg "Invalid Data Path Mode. All slices must be using Mode 0 to enable" ${PARAM_VALUE.mDAC_Mode03}
    }
  }
  return true
}

proc validate_PARAM_VALUE.mDAC_NCO_Freq03 {PARAM_VALUE.mDAC_NCO_Freq03 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Mixer_Type03} {
  set freq       [get_property value ${PARAM_VALUE.mDAC_NCO_Freq03}]
  set datapath   [get_property value ${PARAM_VALUE.mDAC_Mode03}]
  set mixerType  [get_property value ${PARAM_VALUE.mDAC_Mixer_Type03}]
  set sampleRate [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]

  if {($datapath == 1 || $datapath == 2) && $mixerType == 2} {
    set val [validate_fineFreq $sampleRate $freq $datapath]
    if {$val == 0} {
      set_property errmsg "Current NCO frequency is not supported in selected datapath mode. See PG269 for valid ranges." ${PARAM_VALUE.mDAC_NCO_Freq03}
    }    
  }
  return true
}

proc update_mdac00_aclk {PARAM_VALUE.mDAC_Data_Width00 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Data_Type00 PARAM_VALUE.mDAC_Interpolation_Mode00 PARAM_VALUE.mDAC_Mixer_Mode00 PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En PROJECT_PARAM.DEVICE} {
  set slice_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set sample_width [get_property value ${PARAM_VALUE.mDAC_Data_Width00}]
  set samp_rate [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set data_type [get_property value ${PARAM_VALUE.mDAC_Data_Type00}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode00}]
  set mixer [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode00}]
  set band [get_property value ${PARAM_VALUE.mDAC_Band}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode [get_property value ${PARAM_VALUE.mDAC_Mode00}]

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

proc update_mdac01_aclk {PARAM_VALUE.mDAC_Data_Width01 PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Data_Type01 PARAM_VALUE.mDAC_Interpolation_Mode01 PARAM_VALUE.mDAC_Mixer_Mode01 PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En PROJECT_PARAM.DEVICE} {
  set slice_enabled  [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.mDAC_Data_Width01}]
  set samp_rate      [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.mDAC_Data_Type01}]
  set interpolation  [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode01}]
  set mixer          [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode01}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]
  set dataMode       [get_property value ${PARAM_VALUE.mDAC_Mode01}]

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

proc update_mdac02_aclk {PARAM_VALUE.mDAC_Data_Width02 PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Data_Type02 PARAM_VALUE.mDAC_Interpolation_Mode02 PARAM_VALUE.mDAC_Mixer_Mode02 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En PROJECT_PARAM.DEVICE} {
  set slice_enabled  [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.mDAC_Data_Width02}]
  set samp_rate      [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.mDAC_Data_Type02}]
  set interpolation  [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode02}]
  set mixer          [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode02}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]
  set dataMode       [get_property value ${PARAM_VALUE.mDAC_Mode02}]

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

proc update_mdac03_aclk {PARAM_VALUE.mDAC_Data_Width03 PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Data_Type03 PARAM_VALUE.mDAC_Interpolation_Mode03 PARAM_VALUE.mDAC_Mixer_Mode03 PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Band PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.DAC228_En PARAM_VALUE.DAC229_En PARAM_VALUE.DAC230_En PARAM_VALUE.DAC231_En PROJECT_PARAM.DEVICE} {
  set slice_enabled  [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set slice0_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set slice2_enabled [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set sample_width   [get_property value ${PARAM_VALUE.mDAC_Data_Width03}]
  set samp_rate      [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set data_type      [get_property value ${PARAM_VALUE.mDAC_Data_Type03}]
  set interpolation  [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode03}]
  set mixer          [get_property value ${PARAM_VALUE.mDAC_Mixer_Mode03}]
  set band           [get_property value ${PARAM_VALUE.mDAC_Band}]
  set dataMode       [get_property value ${PARAM_VALUE.mDAC_Mode03}]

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

proc update_mdac00_interpolation_rate {PARAM_VALUE.mDAC_Slice00_Enable PARAM_VALUE.mDAC_Interpolation_Mode00 PARAM_VALUE.mDAC_Mode00 PROJECT_PARAM.DEVICE} {
  set slice_enabled [get_property value ${PARAM_VALUE.mDAC_Slice00_Enable}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode00}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode [get_property value ${PARAM_VALUE.mDAC_Mode00}]

  if {$slice_enabled} {
    if {$dataMode == 1 || $dataMode == 2} {
      set interp_rate [expr {$interpolation * 2}]
    } else {
      set interp_rate $interpolation
    }
    return "Effective interpolation rate: x$interp_rate"
  } else {
    return ""
  }
}

proc update_mdac01_interpolation_rate {PARAM_VALUE.mDAC_Slice01_Enable PARAM_VALUE.mDAC_Interpolation_Mode01 PARAM_VALUE.mDAC_Mode01 PROJECT_PARAM.DEVICE} {
  set slice_enabled [get_property value ${PARAM_VALUE.mDAC_Slice01_Enable}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode01}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode [get_property value ${PARAM_VALUE.mDAC_Mode01}]

  if {$slice_enabled} {
    if {$dataMode == 1 || $dataMode == 2} {
      set interp_rate [expr {$interpolation * 2}]
    } else {
      set interp_rate $interpolation
    }
    return "Effective interpolation rate: x$interp_rate"
  } else {
    return ""
  }
}

proc update_mdac02_interpolation_rate {PARAM_VALUE.mDAC_Slice02_Enable PARAM_VALUE.mDAC_Interpolation_Mode02 PARAM_VALUE.mDAC_Mode02 PROJECT_PARAM.DEVICE} {
  set slice_enabled [get_property value ${PARAM_VALUE.mDAC_Slice02_Enable}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode02}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode [get_property value ${PARAM_VALUE.mDAC_Mode02}]

  if {$slice_enabled} {
    if {$dataMode == 1 || $dataMode == 2} {
      set interp_rate [expr {$interpolation * 2}]
    } else {
      set interp_rate $interpolation
    }
    return "Effective interpolation rate: x$interp_rate"
  } else {
    return ""
  }
}

proc update_mdac03_interpolation_rate {PARAM_VALUE.mDAC_Slice03_Enable PARAM_VALUE.mDAC_Interpolation_Mode03 PARAM_VALUE.mDAC_Mode03 PROJECT_PARAM.DEVICE} {
  set slice_enabled [get_property value ${PARAM_VALUE.mDAC_Slice03_Enable}]
  set interpolation [get_property value ${PARAM_VALUE.mDAC_Interpolation_Mode03}]
  set device ${PROJECT_PARAM.DEVICE}
  set dataMode [get_property value ${PARAM_VALUE.mDAC_Mode03}]

  if {$slice_enabled} {
    if {$dataMode == 1 || $dataMode == 2} {
      set interp_rate [expr {$interpolation * 2}]
    } else {
      set interp_rate $interpolation
    }
    return "Effective interpolation rate: x$interp_rate"
  } else {
    return ""
  }
}

proc mdacrefclk_warning {PARAM_VALUE.mDAC_Sampling_Rate PARAM_VALUE.mDAC_Refclk_Freq PARAM_VALUE.mDAC_Enable PARAM_VALUE.mDAC_PLL_Enable PARAM_VALUE.mDAC_Refclk_Div PROJECT_PARAM.DEVICE MODELPARAM_VALUE.C_IP_Type} {
  set tile_enabled [get_property value ${PARAM_VALUE.mDAC_Enable}]
  set pll_enable   [get_property value ${PARAM_VALUE.mDAC_PLL_Enable}]
  set samp_rate    [get_property value ${PARAM_VALUE.mDAC_Sampling_Rate}]
  set refclk       [get_property value ${PARAM_VALUE.mDAC_Refclk_Freq}]
  set refclkDiv    [get_property value ${PARAM_VALUE.mDAC_Refclk_Div}]
  set ipType       [get_property value ${MODELPARAM_VALUE.C_IP_Type}]


  if {$tile_enabled && $pll_enable} {
    set pllratelist_info [calc_pll_rate_list $samp_rate $ipType 1]
    set outdiv           [lindex $pllratelist_info 1]
    set outdivVal        [lindex $outdiv 0]
    set fbdiv            [expr {round(($refclkDiv*$samp_rate*$outdivVal*1000)/$refclk)}]
    set pllIn            [expr {($refclk*1.0)/$refclkDiv}]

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

proc mdacpllRefClk {PARAM_VALUE.mDAC_Refclk_Freq PARAM_VALUE.mDAC_Enable PARAM_VALUE.mDAC_PLL_Enable PARAM_VALUE.mDAC_Refclk_Div PROJECT_PARAM.DEVICE} {
  set tile_enabled [get_property value ${PARAM_VALUE.mDAC_Enable}]
  set pll_enable   [get_property value ${PARAM_VALUE.mDAC_PLL_Enable}]
  set refclk       [get_property value ${PARAM_VALUE.mDAC_Refclk_Freq}]
  set refclkDiv    [get_property value ${PARAM_VALUE.mDAC_Refclk_Div}]

  set pllIn [expr {($refclk*1.0)/$refclkDiv}]

  if {$tile_enabled && $pll_enable} {
    return "PLL Reference Frequency: $pllIn MHz"
  } else {
    return ""
  }
}

proc mdacpllRefClkDiv {PARAM_VALUE.mDAC_Refclk_Div} {
  set refclkDiv    [get_property value ${PARAM_VALUE.mDAC_Refclk_Div}]

  return "Reference Clock Divider: $refclkDiv"
}

proc mcoarseFreqText00 {PARAM_VALUE.mDAC_Mode00 PARAM_VALUE.mDAC_Mixer_Type00 PARAM_VALUE.mDAC_Coarse_Mixer_Freq00} {
  set datapath    [get_property value ${PARAM_VALUE.mDAC_Mode00}]
  set mixerType   [get_property value ${PARAM_VALUE.mDAC_Mixer_Type00}]
  set freq        [get_property value ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq00}]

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

proc mcoarseFreqText01 {PARAM_VALUE.mDAC_Mode01 PARAM_VALUE.mDAC_Mixer_Type01 PARAM_VALUE.mDAC_Coarse_Mixer_Freq01} {
  set datapath    [get_property value ${PARAM_VALUE.mDAC_Mode01}]
  set mixerType   [get_property value ${PARAM_VALUE.mDAC_Mixer_Type01}]
  set freq        [get_property value ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq01}]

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

proc mcoarseFreqText02 {PARAM_VALUE.mDAC_Mode02 PARAM_VALUE.mDAC_Mixer_Type02 PARAM_VALUE.mDAC_Coarse_Mixer_Freq02} {
  set datapath    [get_property value ${PARAM_VALUE.mDAC_Mode02}]
  set mixerType   [get_property value ${PARAM_VALUE.mDAC_Mixer_Type02}]
  set freq        [get_property value ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq02}]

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

proc mcoarseFreqText03 {PARAM_VALUE.mDAC_Mode03 PARAM_VALUE.mDAC_Mixer_Type03 PARAM_VALUE.mDAC_Coarse_Mixer_Freq03} {
  set datapath    [get_property value ${PARAM_VALUE.mDAC_Mode03}]
  set mixerType   [get_property value ${PARAM_VALUE.mDAC_Mixer_Type03}]
  set freq        [get_property value ${PARAM_VALUE.mDAC_Coarse_Mixer_Freq03}]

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