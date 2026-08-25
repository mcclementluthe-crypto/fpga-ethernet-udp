load librdi_iptasks[info sharedlibextension]
source_ipfile "xgui/updateProcsADC0.tcl"
source_ipfile "xgui/updateProcsADC1.tcl"
source_ipfile "xgui/updateProcsADC2.tcl"
source_ipfile "xgui/updateProcsADC3.tcl"
source_ipfile "xgui/updateProcsADCMaster.tcl"
source_ipfile "xgui/updateProcsDAC0.tcl"
source_ipfile "xgui/updateProcsDAC1.tcl"
source_ipfile "xgui/updateProcsDAC2.tcl"
source_ipfile "xgui/updateProcsDAC3.tcl"
source_ipfile "xgui/updateProcsDACMaster.tcl"
source_ipfile "xgui/helper_procs.tcl"


# -------------------------- PLL Enable Labels ----------------------

proc Label_ADC0_PLL_SetText {MODELPARAM_VALUE.C_ADC0_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC0_PLL_Enable]
  if {$en} {
  	return "ON"
  } else {
  	return "OFF"
  }
}

proc Label_ADC1_PLL_SetText {MODELPARAM_VALUE.C_ADC1_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC1_PLL_Enable]
  if {$en} {
    return "ON"
  } else {
  	return "OFF"
  }
}

proc Label_ADC2_PLL_SetText {MODELPARAM_VALUE.C_ADC2_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC2_PLL_Enable]
  if {$en} {
    return "ON"
  } else {
  	return "OFF"
  }
}

proc Label_ADC3_PLL_SetText {MODELPARAM_VALUE.C_ADC3_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC3_PLL_Enable]
  if {$en} {
    return "ON"
  } else {
  	return "OFF"
  }
}

proc Label_DAC0_PLL_SetText {MODELPARAM_VALUE.C_DAC0_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC0_PLL_Enable]
  if {$en} {
    return "ON"
  } else {
    return "OFF"
  }
}

proc Label_DAC1_PLL_SetText {MODELPARAM_VALUE.C_DAC1_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC1_PLL_Enable]
  if {$en} {
    return "ON"
  } else {
    return "OFF"
  }
}

proc Label_DAC2_PLL_SetText {MODELPARAM_VALUE.C_DAC2_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC2_PLL_Enable]
  if {$en} {
    return "ON"
  } else {
    return "OFF"
  }
}

proc Label_DAC3_PLL_SetText {MODELPARAM_VALUE.C_DAC3_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC3_PLL_Enable]
  if {$en} {
    return "ON"
  } else {
    return "OFF"
  }
}

# -------------------------- PLL Frequency Labels ----------------------

proc Label_ADC0_PllFreq_SetText {MODELPARAM_VALUE.C_ADC0_Refclk_Freq MODELPARAM_VALUE.C_ADC0_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC0_PLL_Enable]
  set pllFreq [get_property MODELPARAM_VALUE.C_ADC0_Refclk_Freq]

  if {$en} {
  	return "$pllFreq"
  } else {
  	return "-"
  }
}

proc Label_ADC1_PllFreq_SetText {MODELPARAM_VALUE.C_ADC1_Refclk_Freq MODELPARAM_VALUE.C_ADC1_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC1_PLL_Enable]
  set pllFreq [get_property MODELPARAM_VALUE.C_ADC1_Refclk_Freq]

  if {$en} {
  	return "$pllFreq"
  } else {
  	return "-"
  }
}

proc Label_ADC2_PllFreq_SetText {MODELPARAM_VALUE.C_ADC2_Refclk_Freq MODELPARAM_VALUE.C_ADC2_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC2_PLL_Enable]
  set pllFreq [get_property MODELPARAM_VALUE.C_ADC2_Refclk_Freq]

  if {$en} {
  	return "$pllFreq"
  } else {
  	return "-"
  }
}

proc Label_ADC3_PllFreq_SetText {MODELPARAM_VALUE.C_ADC3_Refclk_Freq MODELPARAM_VALUE.C_ADC3_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC3_PLL_Enable]
  set pllFreq [get_property MODELPARAM_VALUE.C_ADC3_Refclk_Freq]

  if {$en} {
  	return "$pllFreq"
  } else {
  	return "-"
  }
}

proc Label_DAC0_PllFreq_SetText {MODELPARAM_VALUE.C_DAC0_Refclk_Freq MODELPARAM_VALUE.C_DAC0_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC0_PLL_Enable]
  set pllFreq [get_property MODELPARAM_VALUE.C_DAC0_Refclk_Freq]

  if {$en} {
    return "$pllFreq"
  } else {
    return "-"
  }
}

proc Label_DAC1_PllFreq_SetText {MODELPARAM_VALUE.C_DAC1_Refclk_Freq MODELPARAM_VALUE.C_DAC1_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC1_PLL_Enable]
  set pllFreq [get_property MODELPARAM_VALUE.C_DAC1_Refclk_Freq]

  if {$en} {
    return "$pllFreq"
  } else {
    return "-"
  }
}

proc Label_DAC2_PllFreq_SetText {MODELPARAM_VALUE.C_DAC2_Refclk_Freq MODELPARAM_VALUE.C_DAC2_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC2_PLL_Enable]
  set pllFreq [get_property MODELPARAM_VALUE.C_DAC2_Refclk_Freq]

  if {$en} {
    return "$pllFreq"
  } else {
    return "-"
  }
}

proc Label_DAC3_PllFreq_SetText {MODELPARAM_VALUE.C_DAC3_Refclk_Freq MODELPARAM_VALUE.C_DAC3_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC3_PLL_Enable]
  set pllFreq [get_property MODELPARAM_VALUE.C_DAC3_Refclk_Freq]

  if {$en} {
    return "$pllFreq"
  } else {
    return "-"
  }
}

# -------------------------- Vco Frequency Labels ----------------------

proc Label_ADC0_Vco_SetText {MODELPARAM_VALUE.C_ADC0_Vco MODELPARAM_VALUE.C_ADC0_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC0_PLL_Enable]
  set vco_freq [get_property MODELPARAM_VALUE.C_ADC0_Vco]

  if {$en} {
  	return "$vco_freq"
  } else {
  	return "-"
  }
}

proc Label_ADC1_Vco_SetText {MODELPARAM_VALUE.C_ADC1_Vco MODELPARAM_VALUE.C_ADC1_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC1_PLL_Enable]
  set vco_freq [get_property MODELPARAM_VALUE.C_ADC1_Vco]

  if {$en} {
    return "$vco_freq"
  } else {
    return "-"
  }
}

proc Label_ADC2_Vco_SetText {MODELPARAM_VALUE.C_ADC2_Vco MODELPARAM_VALUE.C_ADC2_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC2_PLL_Enable]
  set vco_freq [get_property MODELPARAM_VALUE.C_ADC2_Vco]

  if {$en} {
    return "$vco_freq"
  } else {
    return "-"
  }
}

proc Label_ADC3_Vco_SetText {MODELPARAM_VALUE.C_ADC3_Vco MODELPARAM_VALUE.C_ADC3_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC3_PLL_Enable]
  set vco_freq [get_property MODELPARAM_VALUE.C_ADC3_Vco]

  if {$en} {
    return "$vco_freq"
  } else {
    return "-"
  }
}

proc Label_DAC0_Vco_SetText {MODELPARAM_VALUE.C_DAC0_Vco MODELPARAM_VALUE.C_DAC0_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC0_PLL_Enable]
  set vco_freq [get_property MODELPARAM_VALUE.C_DAC0_Vco]

  if {$en} {
    return "$vco_freq"
  } else {
    return "-"
  }
}

proc Label_DAC1_Vco_SetText {MODELPARAM_VALUE.C_DAC1_Vco MODELPARAM_VALUE.C_DAC1_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC1_PLL_Enable]
  set vco_freq [get_property MODELPARAM_VALUE.C_DAC1_Vco]

  if {$en} {
    return "$vco_freq"
  } else {
    return "-"
  }
}

proc Label_DAC2_Vco_SetText {MODELPARAM_VALUE.C_DAC2_Vco MODELPARAM_VALUE.C_DAC2_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC2_PLL_Enable]
  set vco_freq [get_property MODELPARAM_VALUE.C_DAC2_Vco]

  if {$en} {
    return "$vco_freq"
  } else {
    return "-"
  }
}

proc Label_DAC3_Vco_SetText {MODELPARAM_VALUE.C_DAC3_Vco MODELPARAM_VALUE.C_DAC3_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC3_PLL_Enable]
  set vco_freq [get_property MODELPARAM_VALUE.C_DAC3_Vco]

  if {$en} {
    return "$vco_freq"
  } else {
    return "-"
  }
}


# -------------------------- FBDiv Labels ----------------------

proc Label_ADC0_FbDiv_SetText {MODELPARAM_VALUE.C_ADC0_FBDIV MODELPARAM_VALUE.C_ADC0_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC0_PLL_Enable]
  set fbDiv [get_property MODELPARAM_VALUE.C_ADC0_FBDIV]

  if {$en} {
    return "$fbDiv"
  } else {
    return "-"
  }
}

proc Label_ADC1_FbDiv_SetText {MODELPARAM_VALUE.C_ADC1_FBDIV MODELPARAM_VALUE.C_ADC1_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC1_PLL_Enable]
  set fbDiv [get_property MODELPARAM_VALUE.C_ADC1_FBDIV]

  if {$en} {
    return "$fbDiv"
  } else {
    return "-"
  }
}

proc Label_ADC2_FbDiv_SetText {MODELPARAM_VALUE.C_ADC2_FBDIV MODELPARAM_VALUE.C_ADC2_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC2_PLL_Enable]
  set fbDiv [get_property MODELPARAM_VALUE.C_ADC2_FBDIV]

  if {$en} {
    return "$fbDiv"
  } else {
    return "-"
  }
}

proc Label_ADC3_FbDiv_SetText {MODELPARAM_VALUE.C_ADC3_FBDIV MODELPARAM_VALUE.C_ADC3_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC3_PLL_Enable]
  set fbDiv [get_property MODELPARAM_VALUE.C_ADC3_FBDIV]

  if {$en} {
    return "$fbDiv"
  } else {
    return "-"
  }
}


proc Label_DAC0_FbDiv_SetText {MODELPARAM_VALUE.C_DAC0_FBDIV MODELPARAM_VALUE.C_DAC0_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC0_PLL_Enable]
  set fbDiv [get_property MODELPARAM_VALUE.C_DAC0_FBDIV]

  if {$en} {
    return "$fbDiv"
  } else {
    return "-"
  }
}

proc Label_DAC1_FbDiv_SetText {MODELPARAM_VALUE.C_DAC1_FBDIV MODELPARAM_VALUE.C_DAC1_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC1_PLL_Enable]
  set fbDiv [get_property MODELPARAM_VALUE.C_DAC1_FBDIV]

  if {$en} {
    return "$fbDiv"
  } else {
    return "-"
  }
}

proc Label_DAC2_FbDiv_SetText {MODELPARAM_VALUE.C_DAC2_FBDIV MODELPARAM_VALUE.C_DAC2_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC2_PLL_Enable]
  set fbDiv [get_property MODELPARAM_VALUE.C_DAC2_FBDIV]

  if {$en} {
    return "$fbDiv"
  } else {
    return "-"
  }
}

proc Label_DAC3_FbDiv_SetText {MODELPARAM_VALUE.C_DAC3_FBDIV MODELPARAM_VALUE.C_DAC3_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC3_PLL_Enable]
  set fbDiv [get_property MODELPARAM_VALUE.C_DAC3_FBDIV]

  if {$en} {
    return "$fbDiv"
  } else {
    return "-"
  }
}


# -------------------------- OutputDiv Labels ----------------------

proc Label_ADC0_OutDiv_SetText {MODELPARAM_VALUE.C_ADC0_Outdiv MODELPARAM_VALUE.C_ADC0_PLL_Enable MODELPARAM_VALUE.C_ADC0_Clock_Source} {
  set en     [get_property MODELPARAM_VALUE.C_ADC0_PLL_Enable]
  set outDiv [get_property MODELPARAM_VALUE.C_ADC0_Outdiv]
  set clkSrc [get_property MODELPARAM_VALUE.C_ADC0_Clock_Source]

  if {$en} {
    return "$outDiv"
  } elseif {$clkSrc > 3} {
    return "$outDiv"
  } else {
    return "-"
  }
}

proc Label_ADC1_OutDiv_SetText {MODELPARAM_VALUE.C_ADC1_Outdiv MODELPARAM_VALUE.C_ADC1_PLL_Enable MODELPARAM_VALUE.C_ADC1_Clock_Source} {
  set en     [get_property MODELPARAM_VALUE.C_ADC1_PLL_Enable]
  set outDiv [get_property MODELPARAM_VALUE.C_ADC1_Outdiv]
  set clkSrc [get_property MODELPARAM_VALUE.C_ADC1_Clock_Source]

  if {$en} {
    return "$outDiv"
  } elseif {$clkSrc > 3} {
    return "$outDiv"
  } else {
    return "-"
  }
}

proc Label_ADC2_OutDiv_SetText {MODELPARAM_VALUE.C_ADC2_Outdiv MODELPARAM_VALUE.C_ADC2_PLL_Enable MODELPARAM_VALUE.C_ADC2_Clock_Source} {
  set en     [get_property MODELPARAM_VALUE.C_ADC2_PLL_Enable]
  set outDiv [get_property MODELPARAM_VALUE.C_ADC2_Outdiv]
  set clkSrc [get_property MODELPARAM_VALUE.C_ADC2_Clock_Source]

  if {$en} {
    return "$outDiv"
  } elseif {$clkSrc > 3} {
    return "$outDiv"
  } else {
    return "-"
  }
}

proc Label_ADC3_OutDiv_SetText {MODELPARAM_VALUE.C_ADC3_Outdiv MODELPARAM_VALUE.C_ADC3_PLL_Enable MODELPARAM_VALUE.C_ADC3_Clock_Source} {
  set en     [get_property MODELPARAM_VALUE.C_ADC3_PLL_Enable]
  set outDiv [get_property MODELPARAM_VALUE.C_ADC3_Outdiv]
  set clkSrc [get_property MODELPARAM_VALUE.C_ADC3_Clock_Source]

  if {$en} {
    return "$outDiv"
  } elseif {$clkSrc > 3} {
    return "$outDiv"
  } else {
    return "-"
  }
}


proc Label_DAC0_OutDiv_SetText {MODELPARAM_VALUE.C_DAC0_Outdiv MODELPARAM_VALUE.C_DAC0_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC0_PLL_Enable]
  set outDiv [get_property MODELPARAM_VALUE.C_DAC0_Outdiv]

  if {$en} {
    return "$outDiv"
  } else {
    return "-"
  }
}

proc Label_DAC1_OutDiv_SetText {MODELPARAM_VALUE.C_DAC1_Outdiv MODELPARAM_VALUE.C_DAC1_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC1_PLL_Enable]
  set outDiv [get_property MODELPARAM_VALUE.C_DAC1_Outdiv]

  if {$en} {
    return "$outDiv"
  } else {
    return "-"
  }
}

proc Label_DAC2_OutDiv_SetText {MODELPARAM_VALUE.C_DAC2_Outdiv MODELPARAM_VALUE.C_DAC2_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC2_PLL_Enable]
  set outDiv [get_property MODELPARAM_VALUE.C_DAC2_Outdiv]

  if {$en} {
    return "$outDiv"
  } else {
    return "-"
  }
}

proc Label_DAC3_OutDiv_SetText {MODELPARAM_VALUE.C_DAC3_Outdiv MODELPARAM_VALUE.C_DAC3_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC3_PLL_Enable]
  set outDiv [get_property MODELPARAM_VALUE.C_DAC3_Outdiv]

  if {$en} {
    return "$outDiv"
  } else {
    return "-"
  }
}


# -------------------------- RefClkDiv Labels ----------------------

proc Label_ADC0_RefDiv_SetText {MODELPARAM_VALUE.C_ADC0_Refclk_Div MODELPARAM_VALUE.C_ADC0_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC0_PLL_Enable]
  set refDiv [get_property MODELPARAM_VALUE.C_ADC0_Refclk_Div]

  if {$en} {
    return "$refDiv"
  } else {
    return "-"
  }
}

proc Label_ADC1_RefDiv_SetText {MODELPARAM_VALUE.C_ADC1_Refclk_Div MODELPARAM_VALUE.C_ADC1_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC1_PLL_Enable]
  set refDiv [get_property MODELPARAM_VALUE.C_ADC1_Refclk_Div]

  if {$en} {
    return "$refDiv"
  } else {
    return "-"
  }
}

proc Label_ADC2_RefDiv_SetText {MODELPARAM_VALUE.C_ADC2_Refclk_Div MODELPARAM_VALUE.C_ADC2_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC2_PLL_Enable]
  set refDiv [get_property MODELPARAM_VALUE.C_ADC2_Refclk_Div]

  if {$en} {
    return "$refDiv"
  } else {
    return "-"
  }
}

proc Label_ADC3_RefDiv_SetText {MODELPARAM_VALUE.C_ADC3_Refclk_Div MODELPARAM_VALUE.C_ADC3_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_ADC3_PLL_Enable]
  set refDiv [get_property MODELPARAM_VALUE.C_ADC3_Refclk_Div]

  if {$en} {
    return "$refDiv"
  } else {
    return "-"
  }
}


proc Label_DAC0_RefDiv_SetText {MODELPARAM_VALUE.C_DAC0_Refclk_Div MODELPARAM_VALUE.C_DAC0_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC0_PLL_Enable]
  set refDiv [get_property MODELPARAM_VALUE.C_DAC0_Refclk_Div]

  if {$en} {
    return "$refDiv"
  } else {
    return "-"
  }
}

proc Label_DAC1_RefDiv_SetText {MODELPARAM_VALUE.C_DAC1_Refclk_Div MODELPARAM_VALUE.C_DAC1_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC1_PLL_Enable]
  set refDiv [get_property MODELPARAM_VALUE.C_DAC1_Refclk_Div]

  if {$en} {
    return "$refDiv"
  } else {
    return "-"
  }
}

proc Label_DAC2_RefDiv_SetText {MODELPARAM_VALUE.C_DAC2_Refclk_Div MODELPARAM_VALUE.C_DAC2_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC2_PLL_Enable]
  set refDiv [get_property MODELPARAM_VALUE.C_DAC2_Refclk_Div]

  if {$en} {
    return "$refDiv"
  } else {
    return "-"
  }
}

proc Label_DAC3_RefDiv_SetText {MODELPARAM_VALUE.C_DAC3_Refclk_Div MODELPARAM_VALUE.C_DAC3_PLL_Enable} {
  set en [get_property MODELPARAM_VALUE.C_DAC3_PLL_Enable]
  set refDiv [get_property MODELPARAM_VALUE.C_DAC3_Refclk_Div]

  if {$en} {
    return "$refDiv"
  } else {
    return "-"
  }
}

# -------------------------- Max Fs Labels ----------------------

proc Label_ADC0_Fs_Max_SetText {MODELPARAM_VALUE.C_ADC0_Fs_Max} {
  set fsMax [get_property MODELPARAM_VALUE.C_ADC0_Fs_Max]
  return "$fsMax"
}

proc Label_ADC1_Fs_Max_SetText {MODELPARAM_VALUE.C_ADC1_Fs_Max} {
  set fsMax [get_property MODELPARAM_VALUE.C_ADC1_Fs_Max]
  return "$fsMax"
}

proc Label_ADC2_Fs_Max_SetText {MODELPARAM_VALUE.C_ADC2_Fs_Max} {
  set fsMax [get_property MODELPARAM_VALUE.C_ADC2_Fs_Max]
  return "$fsMax"
}

proc Label_ADC3_Fs_Max_SetText {MODELPARAM_VALUE.C_ADC3_Fs_Max} {
  set fsMax [get_property MODELPARAM_VALUE.C_ADC3_Fs_Max]
  return "$fsMax"
}

proc Label_DAC0_Fs_Max_SetText {MODELPARAM_VALUE.C_DAC0_Fs_Max} {
  set fsMax [get_property MODELPARAM_VALUE.C_DAC0_Fs_Max]
  return "$fsMax"
}

proc Label_DAC1_Fs_Max_SetText {MODELPARAM_VALUE.C_DAC1_Fs_Max} {
  set fsMax [get_property MODELPARAM_VALUE.C_DAC1_Fs_Max]
  return "$fsMax"
}

proc Label_DAC2_Fs_Max_SetText {MODELPARAM_VALUE.C_DAC2_Fs_Max} {
  set fsMax [get_property MODELPARAM_VALUE.C_DAC2_Fs_Max]
  return "$fsMax"
}

proc Label_DAC3_Fs_Max_SetText {MODELPARAM_VALUE.C_DAC3_Fs_Max} {
  set fsMax [get_property MODELPARAM_VALUE.C_DAC3_Fs_Max]
  return "$fsMax"
}

# -------------------------- DAC Tile Number Labels -------------

proc Label_DAC0_Tile_SetText {PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}
  set num_of_adc [get_adc_tiles $device]
  if {[regexp -nocase {VU4P.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 123
  } elseif {[regexp -nocase {xcvu\d+p.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 124
  } elseif {[regexp -nocase {xczu67dr_jfmzq52dr.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 226
  } else {
    set adc_start 224
  }
  if {[regexp -nocase {xcvu2p_jfm9rf[12]+p.*} ${PROJECT_PARAM.DEVICE}]} {
    set dac_no 127
  } else {
    set dac_no [expr {$adc_start + $num_of_adc}]
  }
  set dac_label "DAC "
  append dac_label $dac_no
  return "<b>$dac_label</b>"
}

proc Label_DAC1_Tile_SetText {PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}
  set num_of_adc [get_adc_tiles $device]
  if {[regexp -nocase {VU4P.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 123
  } elseif {[regexp -nocase {xcvu\d+p.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 124
  } elseif {[regexp -nocase {xczu67dr_jfmzq52dr.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 226
  } else {
    set adc_start 224
  }
  set dac_no [expr {$adc_start + $num_of_adc + 1}]
  set dac_label "DAC "
  append dac_label $dac_no
  return "<b>$dac_label</b>"
}

proc Label_DAC2_Tile_SetText {PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}
  set num_of_adc [get_adc_tiles $device]
  if {[regexp -nocase {VU4P.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 123
  } elseif {[regexp -nocase {xcvu\d+p.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 124
  } elseif {[regexp -nocase {xczu67dr_jfmzq52dr.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 226
  } else {
    set adc_start 224
  }
  set dac_no [expr {$adc_start + $num_of_adc + 2}]
  set dac_label "DAC "
  append dac_label $dac_no
  return "<b>$dac_label</b>"
}

proc Label_DAC3_Tile_SetText {PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}
  set num_of_adc [get_adc_tiles $device]
  if {[regexp -nocase {VU4P.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 123
  } elseif {[regexp -nocase {xcvu\d+p.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 124
  } elseif {[regexp -nocase {xczu67dr_jfmzq52dr.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 226
  } else {
    set adc_start 224
  }
  set dac_no [expr {$adc_start + $num_of_adc + 3}]
  set dac_label "DAC "
  append dac_label $dac_no
  return "<b>$dac_label</b>"
}

# -------------------------- ADC Master Labels -------------

proc Label_ADC0_Sampling_Rate {MODELPARAM_VALUE.C_ADC0_Sampling_Rate} {
  set samp_rate [get_property MODELPARAM_VALUE.C_ADC0_Sampling_Rate]
  return "$samp_rate"
}

proc Label_ADC0_Refclk_Freq {MODELPARAM_VALUE.C_ADC0_Refclk_Freq} {
  set ref_clk [get_property MODELPARAM_VALUE.C_ADC0_Refclk_Freq]
  return "$ref_clk"
}

proc Label_ADC0_Refclk_Div {MODELPARAM_VALUE.C_ADC0_Refclk_Div} {
  set ref_div [get_property MODELPARAM_VALUE.C_ADC0_Refclk_Div]
  return "$ref_div"
}

proc Label_ADC0_Outclk_Freq {MODELPARAM_VALUE.C_ADC0_Outclk_Freq} {
  set out_freq [get_property MODELPARAM_VALUE.C_ADC0_Outclk_Freq]
  return "$out_freq"
}

proc Label_ADC0_Fabric_Freq {MODELPARAM_VALUE.C_ADC0_Fabric_Freq} {
  set fabric_freq [get_property MODELPARAM_VALUE.C_ADC0_Fabric_Freq]
  return "$fabric_freq"
}

proc Label_ADC1_Sampling_Rate {MODELPARAM_VALUE.C_ADC1_Sampling_Rate} {
  set samp_rate [get_property MODELPARAM_VALUE.C_ADC1_Sampling_Rate]
  return "$samp_rate"
}

proc Label_ADC1_Refclk_Freq {MODELPARAM_VALUE.C_ADC1_Refclk_Freq} {
  set ref_clk [get_property MODELPARAM_VALUE.C_ADC1_Refclk_Freq]
  return "$ref_clk"
}

proc Label_ADC1_Refclk_Div {MODELPARAM_VALUE.C_ADC1_Refclk_Div} {
  set ref_div [get_property MODELPARAM_VALUE.C_ADC1_Refclk_Div]
  return "$ref_div"
}

proc Label_ADC1_Outclk_Freq {MODELPARAM_VALUE.C_ADC1_Outclk_Freq} {
  set out_freq [get_property MODELPARAM_VALUE.C_ADC1_Outclk_Freq]
  return "$out_freq"
}

proc Label_ADC1_Fabric_Freq {MODELPARAM_VALUE.C_ADC1_Fabric_Freq} {
  set fabric_freq [get_property MODELPARAM_VALUE.C_ADC1_Fabric_Freq]
  return "$fabric_freq"
}

proc Label_ADC2_Sampling_Rate {MODELPARAM_VALUE.C_ADC2_Sampling_Rate} {
  set samp_rate [get_property MODELPARAM_VALUE.C_ADC2_Sampling_Rate]
  return "$samp_rate"
}

proc Label_ADC2_Refclk_Freq {MODELPARAM_VALUE.C_ADC2_Refclk_Freq} {
  set ref_clk [get_property MODELPARAM_VALUE.C_ADC2_Refclk_Freq]
  return "$ref_clk"
}

proc Label_ADC2_Refclk_Div {MODELPARAM_VALUE.C_ADC2_Refclk_Div} {
  set ref_div [get_property MODELPARAM_VALUE.C_ADC2_Refclk_Div]
  return "$ref_div"
}

proc Label_ADC2_Outclk_Freq {MODELPARAM_VALUE.C_ADC2_Outclk_Freq} {
  set out_freq [get_property MODELPARAM_VALUE.C_ADC2_Outclk_Freq]
  return "$out_freq"
}

proc Label_ADC2_Fabric_Freq {MODELPARAM_VALUE.C_ADC2_Fabric_Freq} {
  set fabric_freq [get_property MODELPARAM_VALUE.C_ADC2_Fabric_Freq]
  return "$fabric_freq"
}

proc Label_ADC3_Sampling_Rate {MODELPARAM_VALUE.C_ADC3_Sampling_Rate} {
  set samp_rate [get_property MODELPARAM_VALUE.C_ADC3_Sampling_Rate]
  return "$samp_rate"
}

proc Label_ADC3_Refclk_Freq {MODELPARAM_VALUE.C_ADC3_Refclk_Freq} {
  set ref_clk [get_property MODELPARAM_VALUE.C_ADC3_Refclk_Freq]
  return "$ref_clk"
}

proc Label_ADC3_Refclk_Div {MODELPARAM_VALUE.C_ADC3_Refclk_Div} {
  set ref_div [get_property MODELPARAM_VALUE.C_ADC3_Refclk_Div]
  return "$ref_div"
}

proc Label_ADC3_Outclk_Freq {MODELPARAM_VALUE.C_ADC3_Outclk_Freq} {
  set out_freq [get_property MODELPARAM_VALUE.C_ADC3_Outclk_Freq]
  return "$out_freq"
}

proc Label_ADC3_Fabric_Freq {MODELPARAM_VALUE.C_ADC3_Fabric_Freq} {
  set fabric_freq [get_property MODELPARAM_VALUE.C_ADC3_Fabric_Freq]
  return "$fabric_freq"
}

# -------------------------- DAC Master Labels -------------

proc Label_DAC0_Sampling_Rate {MODELPARAM_VALUE.C_DAC0_Sampling_Rate} {
  set samp_rate [get_property MODELPARAM_VALUE.C_DAC0_Sampling_Rate]
  return "$samp_rate"
}

proc Label_DAC0_Refclk_Freq {MODELPARAM_VALUE.C_DAC0_Refclk_Freq} {
  set ref_clk [get_property MODELPARAM_VALUE.C_DAC0_Refclk_Freq]
  return "$ref_clk"
}

proc Label_DAC0_Refclk_Div {MODELPARAM_VALUE.C_DAC0_Refclk_Div} {
  set ref_div [get_property MODELPARAM_VALUE.C_DAC0_Refclk_Div]
  return "$ref_div"
}

proc Label_DAC0_Outclk_Freq {MODELPARAM_VALUE.C_DAC0_Outclk_Freq} {
  set out_freq [get_property MODELPARAM_VALUE.C_DAC0_Outclk_Freq]
  return "$out_freq"
}

proc Label_DAC0_Fabric_Freq {MODELPARAM_VALUE.C_DAC0_Fabric_Freq} {
  set fabric_freq [get_property MODELPARAM_VALUE.C_DAC0_Fabric_Freq]
  return "$fabric_freq"
}

proc Label_DAC1_Sampling_Rate {MODELPARAM_VALUE.C_DAC1_Sampling_Rate} {
  set samp_rate [get_property MODELPARAM_VALUE.C_DAC1_Sampling_Rate]
  return "$samp_rate"
}

proc Label_DAC1_Refclk_Freq {MODELPARAM_VALUE.C_DAC1_Refclk_Freq} {
  set ref_clk [get_property MODELPARAM_VALUE.C_DAC1_Refclk_Freq]
  return "$ref_clk"
}

proc Label_DAC1_Refclk_Div {MODELPARAM_VALUE.C_DAC1_Refclk_Div} {
  set ref_div [get_property MODELPARAM_VALUE.C_DAC1_Refclk_Div]
  return "$ref_div"
}

proc Label_DAC1_Outclk_Freq {MODELPARAM_VALUE.C_DAC1_Outclk_Freq} {
  set out_freq [get_property MODELPARAM_VALUE.C_DAC1_Outclk_Freq]
  return "$out_freq"
}

proc Label_DAC1_Fabric_Freq {MODELPARAM_VALUE.C_DAC1_Fabric_Freq} {
  set fabric_freq [get_property MODELPARAM_VALUE.C_DAC1_Fabric_Freq]
  return "$fabric_freq"
}

proc Label_DAC2_Sampling_Rate {MODELPARAM_VALUE.C_DAC2_Sampling_Rate} {
  set samp_rate [get_property MODELPARAM_VALUE.C_DAC2_Sampling_Rate]
  return "$samp_rate"
}

proc Label_DAC2_Refclk_Freq {MODELPARAM_VALUE.C_DAC2_Refclk_Freq} {
  set ref_clk [get_property MODELPARAM_VALUE.C_DAC2_Refclk_Freq]
  return "$ref_clk"
}

proc Label_DAC2_Refclk_Div {MODELPARAM_VALUE.C_DAC2_Refclk_Div} {
  set ref_div [get_property MODELPARAM_VALUE.C_DAC2_Refclk_Div]
  return "$ref_div"
}

proc Label_DAC2_Outclk_Freq {MODELPARAM_VALUE.C_DAC2_Outclk_Freq} {
  set out_freq [get_property MODELPARAM_VALUE.C_DAC2_Outclk_Freq]
  return "$out_freq"
}

proc Label_DAC2_Fabric_Freq {MODELPARAM_VALUE.C_DAC2_Fabric_Freq} {
  set fabric_freq [get_property MODELPARAM_VALUE.C_DAC2_Fabric_Freq]
  return "$fabric_freq"
}

proc Label_DAC3_Sampling_Rate {MODELPARAM_VALUE.C_DAC3_Sampling_Rate} {
  set samp_rate [get_property MODELPARAM_VALUE.C_DAC3_Sampling_Rate]
  return "$samp_rate"
}

proc Label_DAC3_Refclk_Freq {MODELPARAM_VALUE.C_DAC3_Refclk_Freq} {
  set ref_clk [get_property MODELPARAM_VALUE.C_DAC3_Refclk_Freq]
  return "$ref_clk"
}

proc Label_DAC3_Refclk_Div {MODELPARAM_VALUE.C_DAC3_Refclk_Div} {
  set ref_div [get_property MODELPARAM_VALUE.C_DAC3_Refclk_Div]
  return "$ref_div"
}

proc Label_DAC3_Outclk_Freq {MODELPARAM_VALUE.C_DAC3_Outclk_Freq} {
  set out_freq [get_property MODELPARAM_VALUE.C_DAC3_Outclk_Freq]
  return "$out_freq"
}

proc Label_DAC3_Fabric_Freq {MODELPARAM_VALUE.C_DAC3_Fabric_Freq} {
  set fabric_freq [get_property MODELPARAM_VALUE.C_DAC3_Fabric_Freq]
  return "$fabric_freq"
}
