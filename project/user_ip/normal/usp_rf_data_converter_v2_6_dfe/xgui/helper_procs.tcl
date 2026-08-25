proc set_active_ADC {ADC0 ADC1 ADC2 ADC3} {
  set active_ADC {}

  if {$ADC0 == 1} {
    lappend active_ADC "224,"
  }
  if {$ADC1 == 1} {
    lappend active_ADC "225,"
  }
  if {$ADC2 == 1} {
    lappend active_ADC "226,"
  }
  if {$ADC3 == 1} {
    lappend active_ADC "227"
  }

  # send_dbg_msg 1 "My list looks like: $active_ADC"
  return $active_ADC
}

proc set_active_ADC_slice {slice0 slice1 slice2 slice3 } {

  if {!($slice0) && !($slice1) && !($slice2) && !($slice3)} {
    set active_ADC_slice 0
  } else {
    set active_ADC_slice 1
  }

  # send_dbg_msg 1 "did it pick up and slices?: $slice0 $slice1 $slice2 $slice3"
  return $active_ADC_slice
}

proc set_active_DAC {DAC0 DAC1 DAC2 DAC3} {
  set active_DAC {}

  if {$DAC0 == 1} {
    lappend active_DAC "228,"
  }
  if {$DAC1 == 1} {
    lappend active_DAC "229,"
  }
  if {$DAC2 == 1} {
    lappend active_DAC "230,"
  }
  if {$DAC3 == 1} {
    lappend active_DAC "231"
  }

  # send_dbg_msg 1 "My list looks like: $active_DAC"
  return $active_DAC
}

# This proc is used to ensure that slices have valid mixer modes set-ups
# 0 -> Slice0 has selected I/Q->I/Q but paired slice disabled INVALID
# 1 -> Slice0 has selected I/Q->I/Q but paired slice is set to I/Q->I/Q
# 2 -> Valid configuration
proc validate_mixer_modes {mixer0 slice1_enabled mixer1} {

  if {$mixer0 == 1 && !($slice1_enabled)} {
    set result 0
  } elseif {$mixer0 == 1 && ($mixer1 != 1 && $slice1_enabled)} {
    set result 1
  } else {
    set result 2
  }

  return $result
}

# This proc is used to ensure that slices have valid mixer modes set-ups
# 0 -> Slice0 has data out I/Q and Mixer Bypass Invalid and pair is disabled
# 1 -> Slice0 has data out I/Q and Mixer I/Q->I/Q Invalid and pair is disabled
# 2 -> Valid configuration
proc validate_adc_mixer_modes {mixer0 data0 slice1_enabled mixer1} {

  if {$mixer0 == 2 && $data0 == 1 && !($slice1_enabled)} {
    set result 0
  } elseif {$mixer0 == 1 && !($slice1_enabled)} {
    set result 1
  } elseif {$slice1_enabled && ($mixer0 == 1 && ($mixer0 != $mixer1) )} {
    set result 2
  } else {
    set result 3
  }

  return $result
}

# This proc is used to ensure that slices have valid mixer modes set-ups
# 0 -> Slice0 has data out I/Q and Mixer Bypassed or Mixer is active and slice 1 is off. Invalid
# 1 -> Slice calling function is set to Bypass with IQ Data but paired slice is not. Invalid
proc validate_adc_mixer_types {mixer0 data0 slice1_enabled mixer1} {

  if {($mixer0 == 0 && $data0 == 1) && !($slice1_enabled)} {
    set result 0
  } elseif {($mixer0 == 0 && $data0 == 1) && ($mixer1 != 0)} {
    set result 1
  } else {
    return 2
  }

  return $result
}

# This proc is used to ensure that slices have valid data modes set-up
# 0 -> Slice0 has selected bypass and I/Q but paired slice disabled INVALID
# 1 -> Slice0 has selected bypass and I/Q but paired slice is set to I/Q
# 2 -> Valid configuration
proc validate_data_types {data0 slice1_enabled data1} {

  if {$data0 == 1 && !($slice1_enabled)} {
    set result 0
  } elseif {$data0 == 1 && ($data1 != 1 && $slice1_enabled)} {
    set result 1
  } else {
    set result 2
  }

  return $result
}

proc calculate_refclk_freq2 {sample_rate pll_en clk_div ipType isDac} {
  set min_ref_clk  100.000
  set max_ref_clk  [expr {1230.0 * $clk_div}]
  set max_ref_clk  312.500 
  set ref_freq {}
  set refclkList {}

  if {$pll_en} {
    set pllratelist_info [calc_pll_rate_list $sample_rate $ipType $isDac]
    set pllratelist [lindex $pllratelist_info 0]
    if { [llength $pllratelist] != 0 } {
      set pllrate [lindex $pllratelist 0]
      for { set n 13 } { $n <= 255 } { incr n } {
        set val [expr {($clk_div*$pllrate*1.0)/$n}]
        set round_val  [getRoundedValue 3 $val]
        # send_dbg_msg 1 "Before rounding: $val"
        # send_dbg_msg 1 "After rounding: $round_val"
        if { $round_val >= $min_ref_clk  && $round_val <= $max_ref_clk } {
          # send_dbg_msg 1 "Valid refclk is: $round_val"
          # send_dbg_msg 1 "FBDIV is: $n"
          lappend ref_freq $round_val
        }
      }
    }
  } else {
    set val1 [expr {(([expr double($sample_rate)]*1000)/1.0)}]
    set rounded_val [getRoundedValue 3 $val1]
    set ref_freq "$rounded_val"
  }
  # Reverse the list so its values are incrementing
  set ref_freq [lreverse $ref_freq]
  set refclkList [regsub -all " " $ref_freq ","]
  # send_dbg_msg 1 "My frequencies are: $refclkList"
  return $refclkList
}

# Proc will calculate pll ratio based on sampling rate and return
# a valid Vco. The proc returns a list with Vco and multiplier value
# Valid multipliers are 2,3 and all even numbers up to 64
proc calc_pll_rate_list {sample_rate ipType isDac} {
  set mul_val {}
  set multiplier {}
  set min_vco 8500.0
  if {$ipType < 2} {
    set max_vco 13112.0
    set M 2
  } else {
    if {$isDac} {
      set M 1
      set min_vco 7860.0
      set max_vco 13780.0
    } else {
      set M 2
      set max_vco 13200.0
    }
  }

  while {$M < 65} {
    set Vco  [expr {$sample_rate*1000*$M}]
    if { $Vco >= $min_vco && $Vco <= $max_vco } {
      # send_dbg_msg 1 "My Vco is: $Vco"
      # send_dbg_msg 1 "The multiplier : $M"
      lappend  mul_val $Vco
      lappend  multiplier $M
    }
    if {$M < 4} {
      incr M
    } else {
      set M [expr {$M + 2}]
    }
  }

  set mul_val [lsort -real $mul_val]
  return [list $mul_val $multiplier]

}

# This proc will check to see if the previous reference clock frequency is valid
# for the updated PLL or line rate, in this case it will not change the value
# in the drop down GUI.
proc find_refclk_pos {refclkList old_refclk} {

  set leng [llength $refclkList]
  set pos 0
  set match 0
  # send_dbg_msg 1 "The length of the list is: $leng"
  # send_dbg_msg 1 "The old value is: $old_refclk"
  foreach i $refclkList {
    if {$i == $old_refclk} {
      # send_dbg_msg 1 "I found a match in position: $pos"
      set match 1
      break
    }
    incr pos
  }

  if {$match} {
    return $pos
  } else {
    set pos -1
    return $pos
  }

}

# The proc will return a list with the valid fabric clock
# frequencies based on the sampling rate and converter type
proc get_valid_fabricclk_freq {sample_rate isdac is4G ipType speedgrade isVnC datapath_mode} {
  if {$isdac == 0} {
    if {$ipType == 0 || $ipType == 1} {
      set max_fabric 625.000
    } elseif {$ipType == 2 || $ipType == 3} {
      set max_fabric 614.000
    }
    # 4GSPS parts: Max Digital clock is Samp-Rate / 8
    # 2GSPS parts: Max Digital clock is Samp-Rate / 4
    if {$isVnC} {
      if {$is4G == 0} {
        set div_list {64 32 16 8 4}
      } else {
        set div_list {128 64 32 16 8}
      }
    } else {
      if {$is4G == 0} {
        set div_list {64 32 16 8}
      } else {
        set div_list {128 64 32 16}
      }
    }
  } else {
    if {$ipType == 0 || $ipType == 1} {
      set max_fabric 625.000
    } elseif {$ipType == 2 || $ipType == 3} {
      if {$datapath_mode != 3} {
        set max_fabric 614.000
      } else {
        set max_fabric 625.000
      }
    }
    # Setting max rate for DAC
    # Can't have div 1 in DAC.
    # Max Digital-clock = Sample-Rate/8  (always) also referred to as data-path clock
    # Output-clock = Digital-clock/2, 4, 8 (cannot be div1)
    set div_list {128 64 32 16 8}
  }

  set freq_list ""
  foreach x $div_list {
    set val1 [expr {(double($sample_rate)*1000)/$x}]
    set rounded_val [getRoundedValue 3 $val1]
    # This is a restriction put in by us
    # The clocking wizard has a minimum input of 10Mhz
    # we don't see anyone wanting to out of the chip with
    # this clock then bringing it back in.
    # If it causes a problem we need to remove the
    # if statement again
    if {$rounded_val >= 10.0 & $rounded_val <= $max_fabric} {
      lappend freq_list "$rounded_val"
    }
  }
  set valid_list [regsub -all " " $freq_list ","]
  # send_dbg_msg 1 "My frequencies are: $valid_list"
  return $valid_list
}

# The proc will return a list with the valid fabric clock
# frequencies based on the sampling rate and converter type
proc get_outclk_noRounding {sample_rate outclk} {
  set div_list {128 64 32 16 8}

  set divider [expr {(double($sample_rate)*1000)/$outclk}]
  set divider_rnd [expr {round($divider)}]

  set outclk [expr {(double($sample_rate)*1000)/$divider_rnd}]
  return $outclk
}

# The proc will return a list with the valid sample widths
# based on the sampling rate and converter type
proc get_valid_data_widths {sample_rate converter data_type factor speed_type ip_type datapath_mode speedgrade rf_analyzer} {
  if {$converter == 0} {
    # Setting max rate for ADC
    if {$ip_type == 0 || $ip_type == 1} {
    set max_fabric 625.000
    } elseif {$ip_type == 2 || $ip_type == 3} {
      set max_fabric 614.000
    }
    if {$ip_type < 2} {
    # For 2G parts when data is set to IQ odd values are invalid since I and Q must form pairs
    if {($data_type == 1) && ($speed_type == 0)} {
      set width_list {2 4 6 8}
    } else {
      set width_list {1 2 3 4 5 6 7 8}
    }
  } else {
      # For 2G parts when data is set to IQ odd values are invalid since I and Q must form pairs
      if {($data_type == 1) && ($speed_type == 0)} {
        set width_list {2 4 6 8 10 12}
      } else {
        set width_list {1 2 3 4 5 6 7 8 9 10 11 12}
      }
    }
  } else {
    # Setting max rate for DAC
    if {$ip_type == 0 || $ip_type == 1} {
    set max_fabric 625.000
    } elseif {$ip_type == 2 || $ip_type == 3} {
      if {$datapath_mode != 3} {
        set max_fabric 614.000
      } else {
        set max_fabric 625.000
      }
    }
    # When inputting IQ data the odd values are invalid
    if {$datapath_mode == 3} {
      set width_list {16}
    } else {
      if {$data_type == 0} {
        set width_list {1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16}
      } else {
        set width_list {2 4 6 8 10 12 14 16}
      }
    }
  }

  # When using IQ data the data is x2 the real
  if {$converter == 1} {
    #Special case where in bypass and data set to I/Q use 2 axis
    if {$data_type == 1 && $factor != 1} {
      set mult_factor 2
    } else {
      set mult_factor 1
    }
  } else {
    if {($data_type == 0) || ($speed_type == 1)} {
      set mult_factor 1
    } else {
      set mult_factor 2
    }
  }

  if {$factor == 0} {
    set div_factor 1
  } else {
    set div_factor $factor
  }

  # When IMR filter is in use the fabric clock is divided by 2
  if {$converter == 1 && ($datapath_mode == 1 || $datapath_mode == 2)} {
    set div_factor [expr {$div_factor * 2}]
  }

  set min_width   [expr {(([expr double($mult_factor*$sample_rate*1000.0/$div_factor)])/$max_fabric)}]
  # send_dbg_msg 1 "My min width is: $min_width"
  
  if {$rf_analyzer} {
    # Clock is output from a MMCM. This has a minimum frequency output
    # of 6.25MHz. Limit the width so that the clock is above this
    set max_width   [expr {(([expr double($mult_factor*$sample_rate*1000.0/$div_factor)])/6.250)}]
  } else {
    set max_width   16
  }

  set valid_width ""
  foreach x $width_list {
    if {$x >= $min_width && $x <= $max_width} {
      append valid_width " $x"
    }
  }

  set valid_list [regsub -all " " $valid_width ","]
  # send_dbg_msg 1 "My frequencies are: $valid_list"
  return $valid_list
}

proc get_fabric_clk_freq {converter sample_rate data_type sample_width factor speed_type datapath_mode} {
  # When using IQ data the data is x2 the real
  if {$converter == 1} {
    #Special case where in bypass and data set to I/Q use 2 axis
    if {$data_type == 1 && $factor != 1} {
      set mult_factor 2
    } else {
      set mult_factor 1
    }
  } else {
    if {($data_type == 0) || ($speed_type == 1)} {
      set mult_factor 1
    } else {
      set mult_factor 2
    }
  }

  if {$factor == 0} {
    set div_factor 1
  } else {
    set div_factor $factor
  }

  if {$converter == 1 && ($datapath_mode == 1 || $datapath_mode == 2)} {
    set div_factor [expr {$div_factor * 2}]
  }

  set fabric_freq [expr {(([expr double($mult_factor*$sample_rate*1000.0/$div_factor)])/$sample_width)}]
  set fabric_freq_rounded [getRoundedValue 3 $fabric_freq]

  return $fabric_freq_rounded

}

proc get_fabric_clk_freq_noRounding {isDac sample_rate data_type sample_width factor sliceSum datapath_mode} {
  # When using IQ data the data is x2 the real
  if {$isDac == 1} {
    #Special case where in bypass and data set to I/Q use 2 axis
    if {$data_type == 1 && $factor != 1} {
      set mult_factor 2
    } else {
      set mult_factor 1
    }
  } else {
    if {($data_type == 0) || ($sliceSum == 1 || $sliceSum == 2)} {
      set mult_factor 1
    } else {
      set mult_factor 2
    }
  }

  if {$factor == 0} {
    set div_factor 1
  } else {
    set div_factor $factor
  }
  
  if {$isDac == 1 && ($datapath_mode == 1 || $datapath_mode == 2)} {
    set div_factor [expr {$div_factor * 2}]
  }

  set fabric_freq [expr {(([expr double($mult_factor*$sample_rate*1000.0/$div_factor)])/$sample_width)}]
  return $fabric_freq
}

proc getRoundedValue {digits value} {
  #return [format %.${digits}f [expr round($value * pow(10,$digits)) * 1.0/ pow(10,$digits) ]]
  set val [expr $value * 1.0 * pow(10, $digits)]
  set lval [lindex [split $val .] 0]
  set rval [lindex [split $val .] 1]
  set l [string length $rval]
  set carrier 0
  for {set i [expr $l -1]} {$i >= 0} {incr i -1} {
    set v [string index $rval $i]
    set v [expr $v + $carrier]
    if {$v >= 5} {
      set carrier 1
    } else {
      set carrier 0
    }
  }

  set lval [expr $lval + $carrier]
  return [format %.${digits}f [expr $lval *1.0 /pow(10,$digits)]]
}

proc set_valid_data_widths {samp_rate sample_width converter data_type interpolation speed_type ip_type rf_analyzer} {

  set width_values [get_valid_data_widths $samp_rate $converter $data_type $interpolation $speed_type $ip_type 0 0 $rf_analyzer]
  # send_dbg_msg 1 "The returned list is: $width_values"

  # I need to remove the ',' to allow the use of lindex later in the code
  set myList [regsub -all "," $width_values " "]
  # send_dbg_msg 1 "Removed commas: $myList"

  set data_pos [find_refclk_pos $myList $sample_width]
  if {$data_pos == -1} {
    set position 0
  } else {
    set position $data_pos
  }

  set default [lindex $myList $position]
  return [list $default $width_values]
}

proc set_adcDataWidths {slice enable samp_rate sample_width mixMode decim data is4G enable1 sample_width1 enable2 sample_width2 band ip_type rf_analyzer} {

  set width_values [get_valid_data_widths $samp_rate 0 $data $decim $is4G $ip_type 0 0 $rf_analyzer]
  # send_dbg_msg 1 "The returned list is: $width_values"

  # I need to remove the ',' to allow the use of lindex later in the code
  set myList [regsub -all "," $width_values " "]

  set data_pos [find_refclk_pos $myList $sample_width]
  if {$data_pos == -1} {
    set position 0
  } else {
    set position $data_pos
  }

  set default [lindex $myList $position]

  if {$slice == 0} {
    if {!$enable} {
      return [list $default $width_values "false"]
    } else {
      return [list $default $width_values "true"]
    }
  } elseif {$slice == 1} {
    if {$band == 0 || $band == 2} {
      if {!$enable} {
        return [list $default $width_values "false"]
      } else {
        if {$mixMode == 1} {
          return [list $sample_width1 $sample_width1 "false"]
        } else {
          return [list $default $width_values "true"]
        }
      }
    } else {
      if {$enable1} {
        if {$mixMode == 1} {
          return [list $sample_width1 $sample_width1 "false"]
        } else {
          return [list $default $width_values "true"]
        }
      } else {
        return [list $default $width_values "false"]
      }
    }
  } elseif {$slice == 2} {
    if {$band != 4} {
      if {!$enable} {
        return [list $default $width_values "false"]
      } else {
        return [list $default $width_values "true"]
      }
    } else {
      if {$enable1} {
        if {$mixMode == 1} {
          return [list $sample_width1 $sample_width1 "false"]
        } else {
          return [list $default $width_values "true"]
        }
      } else {
        return [list $default $width_values "false"]
      }
    }
  } elseif {$slice == 3} {
    if {$band == 0 || $band == 1} {
      if {!$enable} {
        return [list $default $width_values "false"]
      } else {
        if {$mixMode == 1} {
          return [list $sample_width2 $sample_width2 "false"]
        } else {
          return [list $default $width_values "true"]
        }
      }
    } elseif {$band == 2 || $band == 3} {
      if {$enable2} {
        if {$mixMode == 1} {
          return [list $sample_width2 $sample_width2 "false"]
        } else {
          return [list $default $width_values "true"]
        }
      } else {
        return [list $default $width_values "false"]
      }
    } elseif {$band == 4} {
      if {$enable1} {
        if {$mixMode == 1} {
          return [list $sample_width1 $sample_width1 "false"]
        } else {
          return [list $default $width_values "true"]
        }
      } else {
        return [list $default $width_values "false"]
      }
    }
  }
}

proc set_valid_dacDataWidths {slice enable samp_rate sample_width mixer data_type interpolation enable1 sample_width1 enable2 sample_width2 band ip_type datapath_mode speedgrade rf_analyzer} {
  if {$mixer == 0 || $mixer == 1 || ($mixer == 2 && $data_type == 1)} {
    set datain_IQ 1
  } else {
    set datain_IQ 0
  }

  set width_values [get_valid_data_widths $samp_rate 1 $datain_IQ $interpolation 0 $ip_type $datapath_mode $speedgrade $rf_analyzer]
  # I need to remove the ',' to allow the use of lindex later in the code
  set myList [regsub -all "," $width_values " "]
  # send_dbg_msg 1 "Removed commas: $myList"

  set data_pos [find_refclk_pos $myList $sample_width]
  if {$data_pos == -1} {
    set position 0
  } else {
    set position $data_pos
  }
  set default [lindex $myList $position]

  if {$slice == 0} {
    if {!$enable} {
      return [list $default $width_values "false"]
    } else {
      return [list $default $width_values "true"]
    }
  } elseif {$slice == 1} {
    if {$band == 0 || $band == 2} {
      if {!$enable} {
        return [list $default $width_values "false"]
      } else {
        if {$data_type == 1} {
          return [list $sample_width1 $sample_width1 "false"]
        } else {
          return [list $default $width_values "true"]
        }
      }
    } else {
      if {$enable1} {
        if {$data_type == 1} {
          return [list $sample_width1 $sample_width1 "false"]
        } else {
          return [list $default $width_values "true"]
        }
      } else {
        return [list $default $width_values "false"]
      }
    }
  } elseif {$slice == 2} {
    if {$band == 5} {
      # Mixer is not used in fastnet x2 MB
      return [list $default $width_values "false"]
    } elseif {$band != 4} {
      if {!$enable} {
        return [list $default $width_values "false"]
      } else {
        return [list $default $width_values "true"]
      }
    } else {
      if {$enable1} {
        if {$data_type == 1} {
          return [list $sample_width1 $sample_width1 "false"]
        } else {
          return [list $default $width_values "true"]
        }
      } else {
        return [list $default $width_values "false"]
      }
    }
  } elseif {$slice == 3} {
    if {$band == 0 || $band == 1} {
      if {!$enable} {
        return [list $default $width_values "false"]
      } else {
        if {$data_type == 1} {
          return [list $sample_width2 $sample_width2 "false"]
        } else {
          return [list $default $width_values "true"]
        }
      }
    } elseif {$band == 2 || $band == 3} {
      if {$enable2} {
        if {$data_type == 1} {
          return [list $sample_width2 $sample_width2 "false"]
        } else {
          return [list $default $width_values "true"]
        }
      } else {
        return [list $default $width_values "false"]
      }
    } elseif {$band == 4} {
      if {$enable1} {
        if {$data_type == 1} {
          return [list $sample_width1 $sample_width1 "false"]
        } else {
          return [list $default $width_values "true"]
        }
      } else {
        return [list $default $width_values "false"]
      }
    } else {
      # Mixer is not used in fastnet x2 MB
      return [list $default $width_values "false"]
    }
  }
}

# ---------------------------------------------------------
# Returns axis_aclk frequency
# ---------------------------------------------------------
proc set_axis_freq {freq0 freq1 freq2 freq3} {
  set freq [list $freq0 $freq1 $freq2 $freq3]
  set enabled_freq { }
  foreach i $freq {
    if {$i != 0} {
      lappend enabled_freq "$i"
    }
  }

  if {[llength $enabled_freq] == 1} {
    # This there is only 1 item in the list this is the frequency
    set axis_freq [lindex $enabled_freq 0]
  } else {
    set invalid 0
    # Subtract the length by 2 because I am looking at 2 values!
    for {set i 0} {$i <= [llength $enabled_freq]-2} {incr i} {
      set val1 [lindex $enabled_freq $i]
      set val2 [lindex $enabled_freq [expr {$i+1}]]
      # Checking to see if the values match
      if {$val1 != $val2} {
        set invalid 1
      }
    }
    if {$invalid == 1} {
      set axis_freq 0.0
    } else {
      set axis_freq [lindex $enabled_freq 0]
    }
  }
  return $axis_freq
}

# ---------------------------------------------------------
# Returns max sampling rate of ADCs
# ---------------------------------------------------------
proc get_is_4G {device} {
  if {([regexp -nocase -- {z.+29dr.*} $device] != 1) && ([regexp -nocase -- {z.+39dr.*} $device] != 1) && ([regexp -nocase -- {z.+49dr.*} $device] != 1) && ([regexp -nocase -- {z.+59dr.*} $device] != 1) && ([regexp -nocase -- {z.+38dr.*} $device] != 1)} {
    set is4G 1
  } else {
    set is4G 0
  }
  return $is4G
}

#-------------------------------------------
# Returns device family
# device: specific device being used
# returns 0 = Caher
#         1 = 5G Caher
#         2 = Fastnet
#         3 = Fastnet LD
#-------------------------------------------
proc get_deviceType {device} {
  if {([regexp -nocase -- {z.+2.*dr.*} $device] == 1 || [regexp -nocase -- {xcvu[39]+p.*} $device] == 1 || [regexp -nocase -- {xcvu2p_jfm9rf2p.*} $device] == 1 || [regexp -nocase -- {xcku11p.*} $device] == 1 || [regexp -nocase -- {xcvu2p_jfm9rf1p.*} $device] == 1 || [regexp -nocase -- {xczu67dr_jfmzq\d+dr.*} $device] == 1) && [regexp -nocase -- {z.+42dr.*} $device] == 0} {
    return 0;
  } elseif {[regexp -nocase -- {z.+39dr.*} $device] == 1} {
    return 1;
  } elseif {[regexp -nocase -- {z.+4.*dr.*} $device] == 1 || [regexp -nocase -- {z.+3.*dr.*} $device] == 1 || [regexp -nocase -- {z.+6.*dr.*} $device] == 1} {
    return 2;
  } elseif {[regexp -nocase -- {z.+5.*dr.*} $device] == 1} {
    return 3;
  }
}

# ---------------------------------------------------------
# Returns  the number of DAC tiles on the device
# ---------------------------------------------------------
proc get_dac_tiles {device} {
  set deviceType [get_deviceType $device]
  if {$deviceType == 0 || $deviceType == 1} {
    if {[regexp -nocase -- {xcvu[39]+p.*} $device] == 1} {
      set val 2
    } elseif {[regexp -nocase -- {xcvu2p_jfm9rf2p.*} $device] == 1 || [regexp -nocase -- {xcku11p.*} $device] == 1} {
      set val 1
    } elseif {[regexp -nocase -- {xcvu2p_jfm9rf1p.*} $device] == 1} {
      set val 1
    } elseif {[regexp -nocase -- {xczu67dr_jfmzq68dr.*} $device] == 1} {
      set val 2
    } elseif {[regexp -nocase -- {xczu67dr_jfmzq52dr.*} $device] == 1} {
      set val 1
    } elseif {([regexp -nocase -- {z.+29dr.*} $device] != 1) && ([regexp -nocase -- {z.+39dr.*} $device] != 1)} {
      set val 2
    } else {
      set val 4
    }
  } elseif {$deviceType == 2 || $deviceType == 3} {
    if {([regexp -nocase -- {z.+45dr.*} $device] == 1) || ([regexp -nocase -- {z.+31dr.*} $device] == 1) || ([regexp -nocase -- {z.+67dr.*} $device] == 1) || ([regexp -nocase -- {z.+65dr.*} $device] == 1)
     || ([regexp -nocase -- {z.+57dr.*} $device] == 1) || ([regexp -nocase -- {z.+55dr.*} $device] == 1) || ([regexp -nocase -- {z.+42dr.*} $device] == 1)} {
      set val 2
    } else {
      set val 4
    }
  }
  return $val
}

# ---------------------------------------------------------
# Returns  the number of ADC tiles on the device
# ---------------------------------------------------------
proc get_adc_tiles {device} {
  if {[regexp -nocase -- {z.+31.+} $device] == 1 || [regexp -nocase -- {z.+45.+} $device] == 1} {
    set val 2
  } elseif {[regexp -nocase -- {xcvu3p_jfm9rfvu4p.*} $device] == 1} {
    set val 4
  } elseif {[regexp -nocase -- {xcvu2p_jfm9rf2p.*} $device] == 1 || [regexp -nocase -- {xcku11p.*} $device] == 1} {
    set val 2
  } elseif {[regexp -nocase -- {xcvu2p_jfm9rf1p.*} $device] == 1} {
    set val 2
  } elseif {[regexp -nocase -- {xczu67dr_jfmzq68dr.*} $device] == 1} {
    set val 4
  } elseif {[regexp -nocase -- {xczu67dr_jfmzq52dr.*} $device] == 1} {
    set val 2
  } elseif {[regexp -nocase -- {z.+67.+} $device] == 1 || [regexp -nocase -- {z.+65.+} $device] == 1
         || [regexp -nocase -- {z.+57.+} $device] == 1 || [regexp -nocase -- {z.+55.+} $device] == 1 || [regexp -nocase -- {z.+42.+} $device] == 1 || [regexp -nocase -- {xcvu[39]+p.*} $device] == 1} {
    set val 3
  } else {
    set val 4
  }
  return $val
}

# ---------------------------------------------------------
# Returns  the index of the first DAC tile in the column
# ---------------------------------------------------------
proc get_dac_start {device} {
  if {[regexp -nocase -- {xcvu3p_jfm9rfvu4p.*} $device] == 1} {
    set val 4
  } elseif {[regexp -nocase -- {xcvu2p_jfm9rf2p.*} $device] == 1 || [regexp -nocase -- {xcku11p.*} $device] == 1} {
    set val 2
  } elseif {[regexp -nocase -- {xcvu2p_jfm9rf1p.*} $device] == 1} {
    set val 2
  } elseif {[regexp -nocase -- {xczu67dr_jfmzq68dr.*} $device] == 1} {
    set val 4
  } elseif {[regexp -nocase -- {xczu67dr_jfmzq52dr.*} $device] == 1} {
    set val 2
  } elseif {[regexp -nocase -- {z.+67.+} $device] == 1 || [regexp -nocase -- {z.+65.+} $device] == 1
   || [regexp -nocase -- {z.+57.+} $device] == 1 || [regexp -nocase -- {z.+55.+} $device] == 1 || [regexp -nocase -- {z.+42.+} $device] == 1 || [regexp -nocase -- {xcvu[39]+p.*} $device] == 1} {
    set val 3
  } else {
    set val 4
  }
  return $val
}

# ---------------------------------------------------------
# Returns valid ADC data types and if option is
# enabled/disabled based on config
# ---------------------------------------------------------
proc get_adcData {slice enable enable1 data1 mixerMode1 enable2 data2 mixerMode2 band} {
  if {$slice == 0} {
    if {$enable} {
      if {$band == 1 || $band == 3 || $band == 4} {
        return [list "1" "true"]
      } else {
        return [list "0,1" "true"]
      }
    } else {
      return [list "0,1" "false"]
    }
  } elseif {$slice == 1} {
    if {$band == 0 || $band == 2} {
      if {$enable} {
        if {($mixerMode1 == 1 || ($mixerMode1 == 2 && $data1 == 1)) && $enable1} {
          return [list $data1 "false"]
        } else {
          return [list "0,1" "true"]
        }
      } else {
        return [list "0" "false"]
      }
    } else {
      return [list $data1 "false"]
    }
  } elseif {$slice == 2} {
    if {$band != 4} {
      if {$enable} {
        if {$band == 2 || $band == 3 } {
          return [list "1" "true"]
        } else {
          return [list "0,1" "true"]
        }
      } else {
        return [list "0" "false"]
      }
    } else {
      if {$enable1} {
        return [list $data1 "false"]
      } else {
        return [list "0,1" "false"]
      }
    }
  } else {
    if {$band == 0 || $band == 1} {
      if {$enable} {
        if {($mixerMode2 == 1 || ($mixerMode2 == 2 && $data2 == 1)) && $enable2} {
          return [list $data2 "false"]
        } else {
          return [list "0,1" "true"]
        }
      } else {
        return [list "0" "false"]
      }
    } elseif {$band == 2 || $band == 3} {
      return [list $data2 "false"]
    } elseif {$band == 4} {
      return [list $data1 "false"]
    }
  }
}

# ---------------------------------------------------------
# Returns valid ADC mixer types (Bypass/Coarse/Fine) and
# if option is enabled/disabled based on config
# ---------------------------------------------------------
proc get_adcMixerType {slice enable data enable1 mixer_type1 mixer_mode1 enable2 mixer_type2 mixer_mode2 band deviceType} {
  if {$deviceType == 0 || $deviceType == 1} {
    if {$slice == 0} {
      if {$enable} {
        if {$data == 0} {
          # Bypass
          return [list "0" "true"]
        } elseif {$band == 0 || $band == 2} {
          # Single Band
          return [list "0,1,2" "true"]
        } else {
          # MultiBand
          return [list "1,2" "true"]
        }
      } else {
        return [list "3" "false"]
      }
    } elseif {$slice == 1} {
      if {$band == 0 || $band == 2} {
        if {$enable} {
          if {$data == 0} {
            # Bypass
            return [list "0" "true"]
          } elseif {$mixer_type1 == 0 && $mixer_mode1 == 1 && $data == 1 && $enable1} {
            # Bypass IQ->IQ
            return [list "3" "false"]
          } elseif {$mixer_mode1 == 1 &&  $enable1} {
            # Mixer IQ->IQ
            return [list "3" "false"]
          } else {
            # Real->IQ
            return [list "0,1,2" "true"]
          }
        } else {
          return [list "3" "false"]
        }
      } else {
        if {$enable1} {
          return [list "1,2" "true"]
        } else {
          return [list "3" "false"]
        }
      }
    } elseif {$slice == 2} {
      if {$band != 4} {
        if {$enable} {
          if {$data == 0} {
            return [list "0" "true"]
          }  elseif {$band == 0 || $band == 1} {
            # Single Band
            return [list "0,1,2" "true"]
          } else {
            # MultiBand
            return [list "1,2" "true"]
          }
        } else {
          return [list "3" "false"]
        }
      } else {
        if {$enable1} {
          return [list "1,2" "true"]
        } else {
          return [list "3" "false"]
        }
      }
    } elseif {$slice == 3} {
      if {$band == 0 || $band == 1} {
        if {$enable} {
          if {$data == 0} {
            # Bypass
            return [list "0" "true"]
          } elseif {$mixer_type2 == 0 && $mixer_mode2 == 1 && $data == 1 && $enable2} {
            # Bypass IQ->IQ
            return [list "3" "false"]
          } elseif {$mixer_mode2 == 1 && $enable2} {
            # Mixer IQ->IQ
            return [list "3" "false"]
          } else {
            # Real->IQ
            return [list "0,1,2" "true"]
          }
        } else {
          return [list "3" "false"]
        }
      } elseif {$band == 2 || $band == 3} {
        if {$enable2} {
          return [list "1,2" "true"]
        } else {
          return [list "3" "false"]
        }
      } else {
        if {$enable1} {
          return [list "1,2" "true"]
        } else {
          return [list "3" "false"]
        }
      }
    }
  } elseif {$deviceType == 2 || $deviceType == 3} {
    if {$slice == 0} {
      if {$enable} {
        if {$data == 0} {
          # Bypass
          return [list "1" "true"]
        } elseif {$band == 0 || $band == 2} {
          # Single Band
          return [list "1,2" "true"]
        } else {
          # MultiBand
          return [list "1,2" "true"]
        }
      } else {
        return [list "3" "false"]
      }
    } elseif {$slice == 1} {
      if {$band == 0 || $band == 2} {
        if {$enable} {
          if {$data == 0} {
            # Bypass
            return [list "1" "true"]
          } elseif {$mixer_type1 == 0 && $mixer_mode1 == 1 && $data == 1 && $enable1} {
            # Bypass IQ->IQ
            return [list "3" "false"]
          } elseif {$mixer_mode1 == 1 &&  $enable1} {
            # Mixer IQ->IQ
            return [list "3" "false"]
          } else {
            # Real->IQ
            return [list "1,2" "true"]
          }
        } else {
          return [list "3" "false"]
        }
      } else {
        if {$enable1} {
          return [list "1,2" "true"]
        } else {
          return [list "3" "false"]
        }
      }
    } elseif {$slice == 2} {
      if {$band != 4} {
        if {$enable} {
          if {$data == 0} {
            return [list "1" "true"]
          }  elseif {$band == 0 || $band == 1} {
            # Single Band
            return [list "1,2" "true"]
          } else {
            # MultiBand
            return [list "1,2" "true"]
          }
        } else {
          return [list "3" "false"]
        }
      } else {
        if {$enable1} {
          return [list "1,2" "true"]
        } else {
          return [list "3" "false"]
        }
      }
    } elseif {$slice == 3} {
      if {$band == 0 || $band == 1} {
        if {$enable} {
          if {$data == 0} {
            # Bypass
            return [list "1" "true"]
          } elseif {$mixer_type2 == 0 && $mixer_mode2 == 1 && $data == 1 && $enable2} {
            # Bypass IQ->IQ
            return [list "3" "false"]
          } elseif {$mixer_mode2 == 1 && $enable2} {
            # Mixer IQ->IQ
            return [list "3" "false"]
          } else {
            # Real->IQ
            return [list "1,2" "true"]
          }
        } else {
          return [list "3" "false"]
        }
      } elseif {$band == 2 || $band == 3} {
        if {$enable2} {
          return [list "1,2" "true"]
        } else {
          return [list "3" "false"]
        }
      } else {
        if {$enable1} {
          return [list "1,2" "true"]
        } else {
          return [list "3" "false"]
        }
      }
    }
  }
}

# ---------------------------------------------------------
# Returns valid ADC mixer Mode and if option is
# enabled/disabled based on config
# valid returns are Real->Real
# Real->IQ and IQ->IQ
# ---------------------------------------------------------
proc get_adcMixerMode {slice enable data mixer_type enable1 mixMode1 enable2 mixMode2 band sliceSum} {
  if {$slice == 0} {
    if {$enable} {
      if {$sliceSum == 1} {
        if {$data == 0} {
          # Only valid option is Real->Real
          return [list "2" "true"]
        } else {
          # Only valid option is Real->IQ
          return [list "0" "true"]
        }
      } else {
        if {$data == 0} {
          # Only valid option is Real->Real
          return [list "2" "true"]
        } elseif {$mixer_type == 0 && $data == 1} {
          #Bypass IQ->IQ
          return [list "1" "true"]
        } else {
          return [list "0,1" "true"]
        }
      }
    } else {
      return [list "0,1,2" "false"]
    }
  } elseif {$slice == 1} {
    if {$band == 0 || $band == 2} {
      if {$enable} {
        if {($mixer_type == 0 && $data == 1)} {
          # Bypass IQ->IQ
          return [list "1" "true"]
        } elseif {$data == 0} {
          # Bypass Real->Real
          return [list "2" "true"]
        } elseif {$mixMode1 == 1 && $enable1} {
          # Mix IQ->IQ
          return [list "1" "false"]
        } else {
          # Mix Real->IQ
          return [list "0" "true"]
        }
      } else {
        return [list "0,1,2" "false"]
      }
    } else {
      if {$enable1} {
        if {$mixMode1 == 1} {
          # Mix IQ->IQ
          return [list "1" "true"]
        } else {
          # Mix Real->IQ
          return [list "0" "true"]
        }
      } else {
        return [list "0,1" "false"]
      }
    }
  } elseif {$slice == 2} {
    if {$band != 4} {
      if {$enable} {
        if {$data == 0} {
          # Only valid option is Real->Real
          return [list "2" "true"]
        } elseif {$mixer_type == 0 && $data == 1} {
          return [list "1" "true"]
        } else {
          return [list "0,1" "true"]
        }
      } else {
        return [list "0,1,2" "false"]
      }
    } else {
      if {$enable1} {
        if {$mixMode1 == 1} {
          # Mix IQ->IQ
          return [list "1" "true"]
        } else {
          # Mix Real->IQ
          return [list "0" "true"]
        }
      } else {
        return [list "0,1" "false"]
      }
    }
  } elseif {$slice == 3} {
    if {$band == 0 || $band == 1} {
      if {$enable} {
        if {($mixer_type == 0 && $data == 1)} {
          # Bypass IQ->IQ
          return [list "1" "true"]
        } elseif {$data == 0} {
          # Bypass Real->Real
          return [list "2" "true"]
        } elseif {$mixMode2 == 1 && $enable2} {
          # Mix IQ->IQ
          return [list "1" "true"]
        } else {
          # Mix Real->IQ
          return [list "0" "true"]
        }
      } else {
        return [list "0,1,2" "false"]
      }
    } elseif {$band == 2 || $band == 3} {
      if {$enable2} {
        if {$mixMode2 == 1} {
          # Mix IQ->IQ
          return [list "1" "true"]
        } else {
          # Mix Real->IQ
          return [list "0" "true"]
        }
      } else {
        return [list "0,1" "false"]
      }
    } else {
      if {$enable1} {
        if {$mixMode1 == 1} {
          # Mix IQ->IQ
          return [list "1" "true"]
        } else {
          # Mix Real->IQ
          return [list "0" "true"]
        }
      } else {
        return [list "0,1" "false"]
      }
    }
  }
}

# ---------------------------------------------------------
# Returns valid ADC decimation modes and if option is
# enabled/disabled based on config
# ---------------------------------------------------------
proc get_adcDecimation {slice enable mixMode enable0 decim0 enable1 decim1 band ipType sampleRate} {
  if {$ipType == 0 || $ipType == 1} {
    if {$slice == 0} {
      if {!($enable)} {
        return [list "0" "false"]
      } else {
        if {$sampleRate > 2.080 && $ipType == 1 && $mixMode != 2} {
          return [list "2,4,8" "true"]
        } else {
          return [list "1,2,4,8" "true"]
        }
      }
    } elseif {$slice == 1} {
      if {$band == 0 || $band == 2} {
        if {!($enable)} {
          return [list "0" "false"]
        } elseif {$mixMode == 1} {
          return [list $decim0 "false"]
        } else {
          if {$sampleRate > 2.080 && $ipType == 1 && $mixMode != 2} {
            return [list "2,4,8" "true"]
          } else {
            return [list "1,2,4,8" "true"]
          }
        }
      } else {
        if {$enable0} {
          if {$mixMode == 1} {
            return [list $decim0 "false"]
          } else {
            if {$sampleRate > 2.080 && $ipType == 1 && $mixMode != 2} {
              return [list "2,4,8" "true"]
            } else {
              return [list "1,2,4,8" "true"]
            }
          }
        } else {
          return [list "0" "false"]
        }
      }
    } elseif {$slice == 2} {
      if {$band != 4} {
        if {!($enable)} {
          return [list "0" "false"]
        } else {
          if {$sampleRate > 2.080 && $ipType == 1 && $mixMode != 2} {
            return [list "2,4,8" "true"]
          } else {
            return [list "1,2,4,8" "true"]
          }
        }
      } else {
        if {$enable0} {
          if {$mixMode == 1} {
            return [list $decim0 "false"]
          } else {
            if {$sampleRate > 2.080 && $ipType == 1 && $mixMode != 2} {
              return [list "2,4,8" "true"]
            } else {
              return [list "1,2,4,8" "true"]
            }
          }
        } else {
          return [list "0" "false"]
        }
      }
    } elseif {$slice == 3} {
      if {$band == 0 || $band == 1} {
        if {!($enable)} {
          return [list "0" "false"]
        } elseif {$mixMode == 1} {
          return [list $decim1 "false"]
        } else {
          if {$sampleRate > 2.080 && $ipType == 1 && $mixMode != 2} {
            return [list "2,4,8" "true"]
          } else {
            return [list "1,2,4,8" "true"]
          }
        }
      } elseif {$band == 2 || $band == 3} {
        if {$enable1} {
          if {$mixMode == 1} {
            return [list $decim1 "false"]
          } else {
            if {$sampleRate > 2.080 && $ipType == 1 && $mixMode != 2} {
              return [list "2,4,8" "true"]
            } else {
              return [list "1,2,4,8" "true"]
            }
          }
        } else {
          return [list "0" "false"]
        }
      } elseif {$band == 4} {
        if {$enable0} {
          if {$mixMode == 1} {
            return [list $decim0 "false"]
          } else {
            if {$sampleRate > 2.080 && $ipType == 1 && $mixMode != 2} {
              return [list "2,4,8" "true"]
            } else {
              return [list "1,2,4,8" "true"]
            }
          }
        } else {
          return [list "0" "false"]
        }
      }
    }
  } elseif {$ipType == 2 || $ipType == 3} {
    if {$slice == 0} {
      if {!($enable)} {
        return [list "0" "false"]
      } else {
        return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
      }
    } elseif {$slice == 1} {
      if {$band == 0 || $band == 2} {
        if {!($enable)} {
          return [list "0" "false"]
        } elseif {$mixMode == 1} {
          return [list $decim0 "false"]
        } else {
          return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
        }
      } else {
        if {$enable0} {
          if {$mixMode == 1} {
            return [list $decim0 "false"]
          } else {
            return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
          }
        } else {
          return [list "0" "false"]
        }
      }
    } elseif {$slice == 2} {
      if {$band != 4} {
        if {!($enable)} {
          return [list "0" "false"]
        } else {
          return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
        }
      } else {
        if {$enable0} {
          if {$mixMode == 1} {
            return [list $decim0 "false"]
          } else {
            return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
          }
        } else {
          return [list "0" "false"]
        }
      }
    } elseif {$slice == 3} {
      if {$band == 0 || $band == 1} {
        if {!($enable)} {
          return [list "0" "false"]
        } elseif {$mixMode == 1} {
          return [list $decim1 "false"]
        } else {
          return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
        }
      } elseif {$band == 2 || $band == 3} {
        if {$enable1} {
          if {$mixMode == 1} {
            return [list $decim1 "false"]
          } else {
            return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
          }
        } else {
          return [list "0" "false"]
        }
      } elseif {$band == 4} {
        if {$enable0} {
          if {$mixMode == 1} {
            return [list $decim0 "false"]
          } else {
            return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
          }
        } else {
          return [list "0" "false"]
        }
      }
    }
  }
}

# ---------------------------------------------------------
# Returns valid ADC chopping modes and if option is
# enabled/disabled based on config
# ---------------------------------------------------------
proc get_adcCalOpt {slice enable enable0 data0 mixer0 chop0 is4G} {
  if {$slice == 0} {
    if {!($enable)} {
      return [list "1" "false"]
    } else {
      return [list "0,1" "true"]
    }
  } elseif {$slice == 1 || $slice == 3} {
    if {$is4G == 1 || (($mixer0 == 1 || ($mixer0 == 2 && $data0 == 1)) && $enable)} {
      return [list $chop0 "false"]
    } else {
      if {!($enable)} {
        return [list "1" "false"]
      } else {
        return [list "0,1" "true"]
      }
    }
  } else {
    if {!($enable)} {
      return [list "1" "false"]
    } else {
      if {$is4G == 1 && (($mixer0 == 1 || ($mixer0 == 2 && $data0 == 1)) && $enable0)} {
        return [list $chop0 "false"]
      } else {
        return [list "0,1" "true"]
      }
    }
  }
}


# ---------------------------------------------------------
# Returns valid DAC data types and if option is
# enabled/disabled based on config
# ---------------------------------------------------------
proc get_dacData {slice enable enable0 data0 enable1 data1 band} {
  if {$slice == 0} {
    if {!($enable)} {
      return [list "0,1" "false"]
    } else {
      return [list "0,1" "true"]
    }
  } elseif {$slice == 1} {
    if {$band == 0 || $band == 2} {
      if {!($enable)} {
        return [list "0,1" "false"]
      } else {
        if {$data0 == 1 && $enable0} {
          return [list "1" "false"]
        } else {
          return [list "0,1" "true"]
        }
      }
    } else {
      return [list $data0 "false"]
    }
  } elseif {$slice == 2} {
    if {$band != 4} {
      if {!($enable)} {
        return [list "0,1" "false"]
      } else {
        return [list "0,1" "true"]
      }
    } else {
      return [list $data0 "false"]
    }
  } elseif {$slice == 3} {
    if {$band == 0 || $band == 1} {
      if {!($enable)} {
        return [list "0,1" "false"]
      } else {
        if {$data1 == 1 && $enable1} {
          return [list "1" "false"]
        } else {
          return [list "0,1" "true"]
        }
      }
    } elseif {$band == 2 || $band == 3} {
      return [list $data1 "false"]
    } else {
      return [list $data0 "false"]
    }
  }
}

# ---------------------------------------------------------
# Returns valid DAC data types and if option is enabled/disabled
# based on config. Used only on DACs with 2 slices
# ---------------------------------------------------------
proc get_dacDataFastnet {slice enable enable0 data0 enable1 data1 band} {
  if {$slice == 0} {
    if {!($enable)} {
      return [list "0,1" "false"]
    } else {
      if {$band == 0 || $band == 4} {
        return [list "0,1" "true"]
      } elseif {$band != 5} {
        return [list "0" "true"]
      } else {
        return [list "1" "true"]
      }

    }
  } elseif {$slice == 1} {
    if {$band == 0} {
      # This DAC will never be used in single band
      return [list "0,1" "false"]
    } else {
      # DAC not used in MB but change to simplify other settings
      return [list $data0 "false"]
    }
  } elseif {$slice == 2} {
    if {$band != 4 && $band != 5} {
      if {!($enable)} {
        return [list "0,1" "false"]
      } else {
        if {$data0 == 1 && $enable0} {
          # Single band IQ->IQ
          return [list "1" "false"]
        } else {
          # Single band IQ->Real, IQ is not an option here
          return [list "0" "true"]
        }
      }
    } else {
      # MB x2 or x4
      if {$enable0} {
        return [list $data0 "false"]
      } else {
        return [list "0,1" "false"]
      }
    }
  } elseif {$slice == 3} {
    if {$band == 0} {
      # This DAC will never be used in single or x2 band
      return [list "0,1" "false"]
    } else {
      # DAC not used in MB but change to simplify other settings
      return [list $data1 "false"]
    }
  }
}

# ---------------------------------------------------------
# Returns valid DAC Interpolation modes and if option is
# enabled/disabled based on config
# ---------------------------------------------------------
proc get_dacInterpolation {slice enable data mixer enable0 interp0 enable1 interp1 band ipType datapath} {
  if {$ipType == 0  || $ipType == 1} {
    if {$slice == 0} {
      if {!($enable)} {
        return [list "0" "false"]
      } elseif {$mixer == 2} {
        return [list "1,2,4,8" "true"]
      } else {
        return [list "2,4,8" "true"]
      }
    } elseif {$slice == 1} {
      if {$band == 0 || $band == 2} {
        if {!($enable)} {
          return [list "0" "false"]
        } elseif {$data == 1} {
          return [list $interp0 "false"]
        } elseif {$mixer == 2} {
          return [list "1,2,4,8" "true"]
        } else {
          return [list "2,4,8" "true"]
        }
      } else {
        if {$enable0} {
          if {$data == 1} {
            return [list $interp0 "false"]
          } elseif {$mixer == 2} {
            return [list "1,2,4,8" "true"]
          } else {
            return [list "2,4,8" "true"]
          }
        } else {
          return [list "0" "false"]
        }
      }
    } elseif {$slice == 2} {
      if {$band != 4} {
        if {!($enable)} {
          return [list "0" "false"]
        } elseif {$mixer == 2} {
          return [list "1,2,4,8" "true"]
        } else {
          return [list "2,4,8" "true"]
        }
      } else {
        if {$enable0} {
          if {$data == 1} {
            return [list $interp0 "false"]
          } elseif {$mixer == 2} {
            return [list "1,2,4,8" "true"]
          } else {
            return [list "2,4,8" "true"]
          }
        } else {
          return [list "0" "false"]
        }
      }
    } elseif {$slice == 3} {
      if {$band == 0 || $band == 1} {
        if {!($enable)} {
          return [list "0" "false"]
        } elseif {$data == 1} {
          return [list $interp1 "false"]
        } elseif {$mixer == 2} {
          return [list "1,2,4,8" "true"]
        } else {
          return [list "2,4,8" "true"]
        }
      } elseif {$band == 2 || $band == 3} {
        if {$enable1} {
          if {$data == 1} {
            return [list $interp1 "false"]
          } elseif {$mixer == 2} {
            return [list "1,2,4,8" "true"]
          } else {
            return [list "2,4,8" "true"]
          }
        } else {
          return [list "0" "false"]
        }
      } elseif {$band == 4} {
        if {$enable0} {
          if {$data == 1} {
            return [list $interp0 "false"]
          } elseif {$mixer == 2} {
            return [list "1,2,4,8" "true"]
          } else {
            return [list "2,4,8" "true"]
          }
        } else {
          return [list "0" "false"]
        }
      }
    }
  # Fastnet Interpolation values
  } elseif {$ipType == 2 || $ipType == 3} {
    if {$slice == 0} {
      if {!($enable)} {
        return [list "0" "false"]
      } elseif {$datapath == 3} {
        return [list "1" "true"]
      } elseif {$mixer == 2} {
        return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
      } else {
        return [list "2,3,4,5,6,8,10,12,16,20,24,40" "true"]
      }
    } elseif {$slice == 1} {
      if {$band == 0 || $band == 2} {
        if {!($enable)} {
          return [list "0" "false"]
        } elseif {$data == 1} {
          return [list $interp0 "false"]
        } elseif {$datapath == 3} {
          return [list "1" "true"]
        } elseif {$mixer == 2} {
          return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
        } else {
          return [list "2,3,4,5,6,8,10,12,16,20,24,40" "true"]
        }
      } else {
        if {$enable0} {
          if {$data == 1} {
            return [list $interp0 "false"]
          } elseif {$mixer == 2} {
            return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
          } else {
            return [list "2,3,4,5,6,8,10,12,16,20,24,40" "true"]
          }
        } else {
          return [list "0" "false"]
        }
      }
    } elseif {$slice == 2} {
      if {$band != 4} {
        if {!($enable)} {
          return [list "0" "false"]
        } elseif {$datapath == 3} {
          return [list "1" "true"]
        } elseif {$mixer == 2} {
          return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
        } else {
          return [list "2,3,4,5,6,8,10,12,16,20,24,40" "true"]
        }
      } else {
        if {$enable0} {
          if {$data == 1} {
            return [list $interp0 "false"]
          } elseif {$mixer == 2} {
            return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
          } else {
            return [list "2,3,4,5,6,8,10,12,16,20,24,40" "true"]
          }
        } else {
          return [list "0" "false"]
        }
      }
    } elseif {$slice == 3} {
      if {$band == 0 || $band == 1} {
        if {!($enable)} {
          return [list "0" "false"]
        } elseif {$data == 1} {
          return [list $interp1 "false"]
        } elseif {$datapath == 3} {
          return [list "1" "true"]
        } elseif {$mixer == 2} {
          return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
        } else {
          return [list "2,3,4,5,6,8,10,12,16,20,24,40" "true"]
        }
      } elseif {$band == 2 || $band == 3} {
        if {$enable1} {
          if {$data == 1} {
            return [list $interp1 "false"]
          } elseif {$mixer == 2} {
            return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
          } else {
            return [list "2,3,4,5,6,8,10,12,16,20,24,40" "true"]
          }
        } else {
          return [list "0" "false"]
        }
      } elseif {$band == 4} {
        if {$enable0} {
          if {$data == 1} {
            return [list $interp0 "false"]
          } elseif {$mixer == 2} {
            return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
          } else {
            return [list "2,3,4,5,6,8,10,12,16,20,24,40" "true"]
          }
        } else {
          return [list "0" "false"]
        }
      }
    }
  }
}

# ---------------------------------------------------------
# Returns valid DAC Interpolation modes and if option is
# enabled/disabled based on config
# ---------------------------------------------------------
proc get_dacInterpolationFastnet {slice enable data mixer enable0 interp0 enable1 interp1 band datapath} {
  if {$slice == 1} {
    if {$band == 0 || $band == 2} {
      # DAC never used in this device config
      return [list "0" "false"]
    } else {
      if {$enable0} {
        if {$data == 1} {
          return [list $interp0 "false"]
        } elseif {$datapath == 3} {
          return [list "1" "true"]
        } else {
          return [list "2,3,4,5,6,8,10,12,16,20,24,40" "true"]
        }
      } else {
        return [list "0" "false"]
      }
    }
  } elseif {$slice == 2} {
    if {$band != 4 && $band != 5} {
      # Single band operates just like in Caher
      if {!($enable)} {
        return [list "0" "false"]
      } elseif {$data == 1} {
        return [list $interp0 "false"]
      } elseif {$datapath == 3} {
        return [list "1" "true"]
      } elseif {$mixer == 2} {
        return [list "1,2,3,4,5,6,8,10,12,16,20,24,40" "true"]
      } else {
        return [list "2,3,4,5,6,8,10,12,16,20,24,40" "true"]
      }
    } else {
      if {$enable0} {
        if {$data == 1} {
          return [list $interp0 "false"]
        } else {
          return [list "2,3,4,5,6,8,10,12,16,20,24,40" "true"]
        }
      } else {
        return [list "0" "false"]
      }
    }
  } elseif {$slice == 3} {
    if {$band == 0 || $band == 5} {
      # Never used in single or x2 MB
      return [list "0" "false"]
    } elseif {$band == 4} {
      if {$enable0} {
        if {$data == 1} {
          return [list $interp0 "false"]
        } elseif {$datapath == 3} {
          return [list "1" "true"]
        } else {
          return [list "2,3,4,5,6,8,10,12,16,20,24,40" "true"]
        }
      } else {
        return [list "0" "false"]
      }
    }
  }
}

# ---------------------------------------------------------
# Returns valid DAC mixer mode and if option is
# enabled/disabled based on config
# ---------------------------------------------------------
proc get_dacMixerMode {slice enable data mixer_type slice0_enable slice1_enable band ipType datapath} {
  if {$slice == 0} {
    if {!($enable) || $mixer_type == 0} {
      # Covers Caher Bypass Real->Real
      return [list "2" "false"]
    } else {
      if {$data == 0} {
        if {$mixer_type == 1 && ($band == 0 || $band == 2)} {
          if {$ipType < 2} {
            return [list "0" "true"]
          } else {
            if {$datapath != 3} {
              # Covers Bypass for Fastnet
              return [list "0,2" "true"]
            } else {
              return [list "2" "true"]
            }
          }
        } else {
          # Fine mixer can't do Real->Real
          return [list "0" "true"]
        }
      } else {
        return [list "1" "true"]
      }
    }
  } elseif {$slice == 1} {
    if {$band == 0 || $band == 2} {
      if {!($enable) || $mixer_type == 0} {
        return [list "2" "false"]
      } else {
        if {$data == 1} {
          return [list "1" "true"]
        } else {
          if {$mixer_type == 1} {
            if {$ipType < 2} {
              return [list "0" "true"]
            } else {
              if {$datapath != 3} {
                # Covers Bypass for Fastnet
                return [list "0,2" "true"]
              } else {
                return [list "2" "true"]
              }
            }
          } else {
            # Fine mixer can't do Real->Real
            return [list "0" "true"]
          }
        }
      }
    } else {
      if {$slice0_enable} {
        if {$data == 1} {
          return [list "1" "true"]
        } else {
          return [list "0" "true"]
        }
      } else {
        return [list "2" "false"]
      }
    }
  } elseif {$slice == 2} {
    if {$band != 4} {
      if {!($enable) || $mixer_type == 0} {
        return [list "2" "false"]
      } elseif {$band == 5} {
        # Covers DACs with 2 slices in x2 mode
        return [list "2" "false"]
      } else {
        if {$data == 0} {
          if {$mixer_type == 1 && ($band == 0 || $band == 1)} {
            if {$ipType < 2} {
              return [list "0" "true"]
            } else {
              if {$datapath != 3} {
                # Covers Bypass for Fastnet
                return [list "0,2" "true"]
              } else {
                return [list "2" "true"]
              }
            }
          } else {
            # Fine mixer can't do Real->Real
            return [list "0" "true"]
          }
        } else {
          return [list "1" "true"]
        }
      }
    } else {
      if {$slice0_enable} {
        if {$data == 1} {
          return [list "1" "true"]
        } else {
          return [list "0" "true"]
        }
      } else {
        return [list "2" "false"]
      }
    }
  } elseif {$slice == 3} {
    if {$band == 0 || $band == 1} {
      if {!($enable) || $mixer_type == 0} {
        return [list "2" "false"]
      } else {
        if {$data == 1} {
          return [list "1" "true"]
        } else {
          if {$mixer_type == 1} {
            if {$ipType < 2} {
              return [list "0" "true"]
            } else {
              if {$datapath != 3} {
                # Covers Bypass for Fastnet
                return [list "0,2" "true"]
              } else {
                return [list "2" "true"]
              }
            }
          } else {
            # Fine mixer can't do Real->Real
            return [list "0" "true"]
          }
        }
      }
    } elseif {$band == 2 || $band == 3} {
      if {$slice1_enable} {
        if {$data == 1} {
          return [list "1" "true"]
        } else {
          return [list "0" "true"]
        }
      } else {
        return [list "2" "false"]
      }
    } elseif {$band == 5} {
      # Covers DACs with 2 slices in x2 mode
      return [list "2" "false"]
    } else {
      if {$slice0_enable} {
        if {$data == 1} {
          return [list "1" "true"]
        } else {
          return [list "0" "true"]
        }
      } else {
        return [list "2" "false"]
      }
    }
  }
}

# ---------------------------------------------------------
# Returns valid DAC mixer types and if option is
# enabled/disabled based on config
# ---------------------------------------------------------
proc get_dacMixerType {slice enable data enable0 mixer_mode0 enable1 mixer_mode1 band deviceType datapath} {
  if {$deviceType == 0 || $deviceType == 1} {
    if {$slice == 0} {
      if {!($enable)} {
        return [list "3" "false"]
      } else {
        if {$band == 0 || $band == 2} {
          if {$data == 1} {
            return [list "1,2" "true"]
          } else {
            return [list "0,1,2" "true"]
          }
        } else {
          return [list "2,1" "true"]
        }
      }
    } elseif {$slice == 1} {
      if {$band == 0 || $band == 2} {
        if {!($enable)} {
          return [list "3" "false"]
        } else {
          if {$mixer_mode0 == 1} {
            return [list "3" "false"]
          } else {
            if {$data == 1} {
              return [list "1,2" "true"]
            } else {
              return [list "0,1,2" "true"]
            }
          }
        }
      } else {
        if {!($enable0)} {
          return [list "3" "false"]
        } else {
          return [list "2,1" "true"]
        }
      }
    } elseif {$slice == 2} {
      if {$band == 0 || $band == 1} {
        if {!($enable)} {
          return [list "3" "false"]
        } else {
          if {$data == 1} {
            return [list "1,2" "true"]
          } else {
            return [list "0,1,2" "true"]
          }
        }
      } elseif {$band == 2 || $band == 3} {
        if {!($enable)} {
          return [list "3" "false"]
        } else {
          return [list "2,1" "true"]
        }
      } elseif {$band == 4} {
        if {!($enable0)} {
          return [list "3" "false"]
        } else {
          return [list "2,1" "true"]
        }
      }
    } elseif {$slice == 3} {
      if {$band == 0 || $band == 1} {
        if {!($enable)} {
          return [list "3" "false"]
        } else {
          if {$mixer_mode1 == 1} {
            return [list "3" "false"]
          } else {
            if {$data == 1} {
              return [list "1,2" "true"]
            } else {
              return [list "0,1,2" "true"]
            }
          }
        }
      } elseif {$band == 2 || $band == 3} {
        if {!($enable1)} {
          return [list "3" "false"]
        } else {
          return [list "2,1" "true"]
        }
      } else {
        if {!($enable0)} {
          return [list "3" "false"]
        } else {
          return [list "2,1" "true"]
        }
      }
    }
  } elseif {$deviceType == 2 || $deviceType == 3} {
    if {$slice == 0} {
      if {!($enable)} {
        return [list "3" "false"]
      } else {
        if {$band == 0 || $band == 2} {
          if {$data == 1} {
            return [list "1,2" "true"]
          } else {
            if {$datapath != 3} {
              return [list "1,2" "true"]
            } else {
              return [list "1" "true"]
            }
          }
        } else {
          return [list "2,1" "true"]
        }
      }
    } elseif {$slice == 1} {
      if {$band == 0 || $band == 2} {
        if {!($enable)} {
          return [list "3" "false"]
        } else {
          if {$mixer_mode0 == 1} {
            return [list "3" "false"]
          } else {
            if {$data == 1} {
              return [list "1,2" "true"]
            } else {
              if {$datapath != 3} {
                return [list "1,2" "true"]
              } else {
                return [list "1" "true"]
              }
            }
          }
        }
      } else {
        if {!($enable0)} {
          return [list "3" "false"]
        } else {
          return [list "2,1" "true"]
        }
      }
    } elseif {$slice == 2} {
      if {$band == 0 || $band == 1} {
        if {!($enable)} {
          return [list "3" "false"]
        } else {
          if {$data == 1} {
            return [list "1,2" "true"]
          } else {
            if {$datapath != 3} {
              return [list "1,2" "true"]
            } else {
              return [list "1" "true"]
            }
          }
        }
      } elseif {$band == 2 || $band == 3} {
        if {!($enable)} {
          return [list "3" "false"]
        } else {
          return [list "2,1" "true"]
        }
      } elseif {$band == 4} {
        if {!($enable0)} {
          return [list "3" "false"]
        } else {
          return [list "2,1" "true"]
        }
      } else {
        # Covers DACs with 2 slices for x2 MB
        return [list "3" "false"]
      }
    } elseif {$slice == 3} {
      if {$band == 0 || $band == 1} {
        if {!($enable)} {
          return [list "3" "false"]
        } else {
          if {$mixer_mode1 == 1} {
            return [list "3" "false"]
          } else {
            if {$data == 1} {
              return [list "1,2" "true"]
            } else {
              if {$datapath != 3} {
                return [list "1,2" "true"]
              } else {
                return [list "1" "true"]
              }
            }
          }
        }
      } elseif {$band == 2 || $band == 3} {
        if {!($enable1)} {
          return [list "3" "false"]
        } else {
          return [list "2,1" "true"]
        }
      } elseif {$band == 4} {
        if {!($enable0)} {
          return [list "3" "false"]
        } else {
          return [list "2,1" "true"]
        }
      } else {
        # Covers DACs with 2 slices for x2 MB
        return [list "3" "false"]
      }
    }
  }
}

# ---------------------------------------------------------
# Returns valid DAC mixer types and if option is
# enabled/disabled based on config
# ---------------------------------------------------------
proc get_dacDecoderMode {slice enable mixer_mode decoder0} {
  if {!($enable)} {
    return [list "0" "false"]
  } else {
    if {$slice ==0 || $slice ==2} {
      return [list "0,1" "true"]
    } elseif {$slice == 1 || $slice == 3} {
      if {$mixer_mode == 1} {
        return [list $decoder0 "false"]
      } else {
        return [list "0,1" "true"]
      }
    }
  }
}

# ---------------------------------------------------------
# The following procs are used in the variables.tcl file
# ---------------------------------------------------------
proc printDACaxis {mixerType} {
  if {$mixerType != 3} {
    return 1
  } else {
    return 0
  }
}

# ---------------------------------------------------------
# Used to indicate if the axis ports need to be printed or not
# ---------------------------------------------------------
proc printADCaxis {slice mixerType data sliceSum} {
  if {$sliceSum == 1 || $sliceSum == 2} {
    if {$slice == 0 || $slice == 2} {
      if {$mixerType != 3} {
        return 1
      } else {
        return 0
      }
    } elseif {$slice == 1 || $slice == 3} {
      if {$data == 1 && $mixerType != 3} {
        return 1
      } else {
        return 0;
      }
    }
  } else {
    if {$mixerType != 3} {
      return 1
    } else {
      return 0
    }
  }
}

# ---------------------------------------------------------
# The following proc will be used to set the NCO fine mixer
# procs. This includes frequency and phase
# ---------------------------------------------------------
proc get_nco_settings {slice enable mixer nco_param enable1 enable2 band} {
  if {$mixer == 2} {
    return [list $nco_param "false"]
  } else {
    if {$slice == 0} {
      if {!($enable)} {
        return [list $nco_param "false"]
      } else {
        return [list $nco_param "true"]
      }
    } elseif {$slice == 1} {
      if {$band == 0 || $band == 2} {
        if {!($enable)} {
          return [list $nco_param "false"]
        } else {
          if {$mixer == 1} {
            return [list 0 "false"]
          } else {
            return [list $nco_param "true"]
          }
        }
      } else {
        if {$enable1} {
          return [list $nco_param "true"]
        } else {
          return [list $nco_param "false"]
        }
      }
    } elseif {$slice == 2} {
      if {$band != 4} {
        if {!($enable)} {
          return [list $nco_param "false"]
        } else {
          return [list $nco_param "true"]
        }
      } else {
        if {$enable1} {
          return [list $nco_param "true"]
        } else {
          return [list $nco_param "false"]
        }
      }
    } elseif {$slice == 3} {
      if {$band == 0 || $band == 1} {
        if {!($enable)} {
          return [list $nco_param "false"]
        } else {
          if {$mixer == 1} {
            return [list 0 "false"]
          } else {
            return [list $nco_param "true"]
          }
        }
      } elseif {$band == 2 || $band == 3} {
        if {$enable2} {
          return [list $nco_param "true"]
        } else {
          return [list $nco_param "false"]
        }
      } elseif {$band == 4} {
        if {$enable1} {
          return [list $nco_param "true"]
        } else {
          return [list $nco_param "false"]
        }
      }
    }
  }
}

# ---------------------------------------------------------
# The following proc will be used to set the  Negative Quadrature
# This option is available only when the fine mixer has been selected.
# ---------------------------------------------------------
proc get_neg_quad {slice enable mixer data neg_quad enable1 enable2 band} {
  if {$mixer != 2} {
    return [list "false" "false"]
  } else {
    if {$slice == 0} {
      if {$enable} {
        return [list $neg_quad "true"]
      } else {
        return [list "false" "true"]
      }
    } elseif {$slice == 1} {
      if {$band == 0 || $band == 2} {
        if {$enable} {
          if {$data == 1} {
            return [list "false" "false"]
          } else {
            return [list $neg_quad "true"]
          }
        } else {
          return [list "false" "false"]
        }
      } else {
        if {$enable1} {
          return [list $neg_quad "true"]
        } else {
          return [list "false" "false"]
        }
      }
    } elseif {$slice == 2} {
      if {$band != 4} {
        if {$enable} {
          return [list $neg_quad "true"]
        } else {
          return [list "false" "false"]
        }
      } else {
        if {$enable1} {
          return [list $neg_quad "true"]
        } else {
          return [list "false" "false"]
        }
      }
    } elseif {$slice == 3} {
      if {$band == 0 || $band == 1} {
        if {$enable} {
          if {$data == 1} {
            return [list "false" "false"]
          } else {
            return [list $neg_quad "true"]
          }
        } else {
          return [list "false" "false"]
        }
      } elseif {$band == 2 || $band == 3} {
        if {$enable2} {
          return [list $neg_quad "true"]
        } else {
          return [list "false" "false"]
        }
      } else {
        if {$enable1} {
          return [list $neg_quad "true"]
        } else {
          return [list "false" "false"]
        }
      }
    }
  }
}

# ---------------------------------------------------------
# The following proc will be used to get the correct coarse
# mixer frequency
# ---------------------------------------------------------
proc get_coarse_settings {slice enable mixerType mixerMode enable1 enable2 band ipType} {
  if {$ipType == 0 || $ipType == 1} {
    if {$mixerType != 1} {
      return [list "0,1,2" "false"]
    } else {
      if {$slice == 0}  {
        if {$enable} {
          return [list "0,1,2" "true"]
        } else {
          return [list "0,1,2" "false"]
        }
      } elseif {$slice == 1} {
        if {$band == 0 || $band == 2} {
          if {!($enable)}  {
            return [list "0,1,2" "false"]
          } else {
            if {$mixerType == 3} {
              # Mixer is Off IQ->IQ Mode
              return [list "0,1,2" "false"]
            } else {
              return [list "0,1,2" "true"]
            }
          }
        } else {
          if {$enable1} {
            return [list "0,1,2" "true"]
          } else {
            return [list "0,1,2" "false"]
          }
        }
      } elseif {$slice == 2} {
        if {$band != 4} {
          if {!($enable)}  {
            return [list "0,1,2" "false"]
          } else {
            return [list "0,1,2" "true"]
          }
        } else {
          if {$enable1} {
            return [list "0,1,2" "true"]
          } else {
            return [list "0,1,2" "false"]
          }
        }
      } elseif {$slice == 3} {
        if {$band == 0 || $band == 1} {
          if {!($enable)}  {
            return [list "0,1,2" "false"]
          } else {
            if {$mixerType == 3} {
              # Mixer is Off IQ->IQ Mode
              return [list "0,1,2" "false"]
            } else {
              return [list "0,1,2" "true"]
            }
          }
        } elseif {$band == 2 || $band == 3} {
          if {$enable2} {
            return [list "0,1,2" "true"]
          } else {
            return [list "0,1,2" "false"]
          }
        } else {
          if {$enable1} {
            return [list "0,1,2" "true"]
          } else {
            return [list "0,1,2" "false"]
          }
        }
      }
    }
  } elseif {$ipType == 2 || $ipType == 3} {
    if {$mixerType != 1} {
      return [list "0,1,2,3" "false"]
    } else {
      if {$slice == 0}  {
        if {$enable} {
          if {$mixerMode == 2} {
            # Bypass Real->Real
            return [list "3" "true"]
          } elseif {$mixerMode == 0} {
            #IQ->Real or Real->IQ 0 is not an option
            return [list "0,1,2" "true"]
          } else {
            if {$band == 0 || $band == 2} {
              return [list "0,1,2,3" "true"]
            } else {
              # Multiband 0 is not an option
              return [list "0,1,2" "true"]
            }
          }
        } else {
          return [list "0,1,2,3" "false"]
        }
      } elseif {$slice == 1} {
        if {$band == 0 || $band == 2} {
          if {!($enable)}  {
            return [list "0,1,2,3" "false"]
          } else {
            if {$mixerMode == 2} {
              # Bypass Real->Real
              return [list "3" "true"]
            } elseif {$mixerMode == 0} {
              #IQ->Real or Real->IQ 0 is not an option
              return [list "0,1,2" "true"]
            } else {
              # IQ->IQ so Mixer is off
              return [list "0,1,2,3" "false"]
            }
          }
        } else {
          if {$enable1} {
            # 0 is not an option in Multiband
            return [list "0,1,2" "true"]
          } else {
            return [list "0,1,2,3" "false"]
          }
        }
      } elseif {$slice == 2} {
        if {$band != 4} {
          if {!($enable)}  {
            return [list "0,1,2,3" "false"]
          } else {
            if {$mixerMode == 2} {
              # Bypass Real->Real
              return [list "3" "true"]
            } elseif {$mixerMode == 0} {
              #IQ->Real or Real->IQ 0 is not an option
              return [list "0,1,2" "true"]
            } else {
              return [list "0,1,2,3" "true"]
            }
          }
        } else {
          if {$enable1} {
            return [list "0,1,2" "true"]
          } else {
            return [list "0,1,2,3" "false"]
          }
        }
      } elseif {$slice == 3} {
        if {$band == 0 || $band == 1} {
          if {!($enable)}  {
            return [list "0,1,2,3" "false"]
          } else {
            if {$mixerMode == 2} {
              # Bypass Real->Real
              return [list "3" "true"]
            } elseif {$mixerMode == 0} {
              #IQ->Real or Real->IQ 0 is not an option
              return [list "0,1,2" "true"]
            } else {
              # IQ->IQ so Mixer is off
              return [list "0,1,2,3" "false"]
            }
          }
        } elseif {$band == 2 || $band == 3} {
          if {$enable2} {
            return [list "0,1,2" "true"]
          } else {
            return [list "0,1,2" "false"]
          }
        } else {
          if {$enable1} {
            return [list "0,1,2" "true"]
          } else {
            return [list "0,1,2" "false"]
          }
        }
      }
    }
  }
}

proc dec2hex {value} {
  # Creates a 24 bit hex number from a signed decimal number
  # Replace all non-decimal characters
  regsub -all {[^0-9\.\-]} $value {} newtemp
  set value [string trim $newtemp]
  if {$value < 8388607 && $value > -8388608} {
    set tempvalue [format "%#010X" [expr $value]]
    return [string range $tempvalue 4 9]
  } elseif {$value < -8388607} {
    return 800000
  } else {
    return 7FFFFF
  }
}

proc dec2hex_unsigned {value} {
  # Creates a 24 bit hex number from an unsigned decimal number
  # Replace all non-decimal characters
  regsub -all {[^0-9\.\-]} $value {} newtemp
  set value [string trim $newtemp]
  if {$value < 16777216} {
    set tempvalue [format "%#010X" [expr $value]]
    return [string range $tempvalue 4 9]
  } else {
    return FFFFFF
  }
}

# ---------------------------------------------------------
# Used to calculate the phase offset of the NCO fine mixer
# based on the offset provided via the GUI
# ---------------------------------------------------------
proc get_phase_offset {phase} {
  set offset [expr (($phase/180.0)*(2**17))]
  return $offset
}

# ---------------------------------------------------------
# Used to calculate the the frequency control word (FCW) of
# the NCO fine mixer based on the nco output frequency and
# sampling rate of the converter.
# if cal mode is Mode1 (chopping = 0) then the user NCO
# frequency should be decremented by Fs/2.
# ---------------------------------------------------------
proc get_freq_ctrl_word {nco_freq samp_rate chopping dac_mode ipType} {
  # Cope with frequencies above Fs/2
  set samp_rate_int [expr {$samp_rate * 1.0}]
  set nco_int $nco_freq
  set zone 1
  if {$nco_freq > ($samp_rate_int / 2)} {
    while {$nco_int > ($samp_rate_int / 2)} {
      set nco_int [expr ($nco_int - $samp_rate_int)]
      if {$nco_int >= 0} {
        set zone [expr ($zone + 2)]
      } else {
        set zone [expr ($zone + 1)]
      }
    }
  }
  if {$nco_freq < (-$samp_rate_int / 2)} {
    while {$nco_int < (-$samp_rate_int / 2)} {
      set nco_int [expr ($nco_int + $samp_rate_int)]
      if {$nco_int <= 0} {
        set zone [expr ($zone + 2)]
      } else {
        set zone [expr ($zone + 1)]
      }
    }
  }
  if {[expr ($zone % 2)] == 0} {
    set nco_int [expr -($nco_int)]
  }
  if {$chopping == 1 || $ipType > 1} {
    if {$dac_mode == 1} {
      set fcw [expr round(($nco_int/$samp_rate_int)*(2**48)*2)]
    } elseif {$dac_mode == 2} {
      if {$nco_int >= 0} {
        set fcw [expr round((($nco_int-($samp_rate_int/2))/$samp_rate_int)*(2**48)*2)]
      } else {
        set fcw [expr round((($nco_int+($samp_rate_int/2))/$samp_rate_int)*(2**48)*2)]
      }
    } else {
      set fcw [expr round(($nco_int/$samp_rate_int)*(2**48))]
    }
  } else {
    if {[expr ($nco_int-($samp_rate_int/2))] < [expr (-($samp_rate_int/2))]} {
      set fcw [expr round((($nco_int+($samp_rate_int/2))/$samp_rate_int)*(2**48))]
    } else {
      set fcw [expr round((($nco_int-($samp_rate_int/2))/$samp_rate_int)*(2**48))]
    }
  }
  #puts "DAC Mode = $dac_mode, NCO Freq = $nco_freq, Sample rate = $samp_rate, FCW = $fcw"
  return $fcw
}

# ---------------------------------------------------------
# Used to calculate the correct coarse frequency setting
# when cal mode is Mode1 (chopping = 0). The frequency should be modified
# by subtracting Fs/2 from it. In the case where the coarse
# frequency should be Fs/2 this results in the bypassing of the
# mixer. Fs/4 becomes -Fs/4 and -Fs/4 becomes Fs/4. If the mixer
# should be bypassed then the frequency should be set to Fs/2.
# ---------------------------------------------------------
proc get_coarse_freq {coarse_freq mixer_type chopping ipType} {
  if {$chopping == 1 || $ipType > 1} {
    set cf $coarse_freq
  } else {
    if {$mixer_type == 0} {
      set cf 0
    } else {
      if {$coarse_freq == 2} {
        set cf 1
      } elseif {$coarse_freq == 1} {
        set cf 2
      } else {
        set cf 0
      }
    }
  }
  return $cf
}


proc get_active_slice {converter0 converter1 converter2 converter3 sliceSum} {
  # I will always pass in sliceSum = 0 for the DAC so I don't need to add if it is a
  # DAC or ADC in the proc.
  if {$sliceSum == 1 || $sliceSum == 2} {
    set sum [expr ($converter0 + $converter2)]
    if {$sum == 1} {
      return "1I"
    } elseif {$sum == 2} {
      return "2I"
    } else {
      return "0"
    }
  } else {
    set sum [expr ($converter0 + $converter1 + $converter2 + $converter3)]
    if {$sum == 1} {
      return "1"
    } elseif {$sum == 2} {
      return "2"
    } elseif {$sum == 3} {
      return "3"
    } elseif {$sum == 4} {
      return "4"
    } else {
      return "0"
    }
  }
}

proc set_ddc {sliceNum mixerType sliceSum} {
  if {$sliceSum == 1 || $sliceSum == 2} {
    if {$sliceNum == 1 || $sliceNum == 3} {
      return 0
    } else {
      # No DDC when mixer is off or bypassed
      if {$mixerType == 3 || $mixerType == 0} {
        return 0
      } else {
        return 1
      }
    }
  } else {
    if {$mixerType == 3 || $mixerType == 0} {
      return 0
    } else {
      return 1
    }
  }
}

proc set_duc {sliceNum mixerMode} {
  if {$sliceNum == 0} {
    if {$mixerMode != 2} {
      return 1
    } else {
      return 0
    }
  } elseif {$sliceNum == 1} {
    if {$mixerMode == 0} {
      return 1
    } else {
      return 0
    }
  } elseif {$sliceNum == 2} {
    if {$mixerMode != 2} {
      return 1
    } else {
      return 0
    }
  } else {
    if {$mixerMode == 0} {
      return 1
    } else {
      return 0
    }
  }
}

proc set_outclk_div {sliceSum isadc sample_rate outclk_freq} {
  if {($isadc == 1) && ($sliceSum == 4)} {
    set divValue [expr {($sample_rate*1000)/($outclk_freq*4)}]
  } else {
    set divValue [expr {($sample_rate*1000)/($outclk_freq*8)}]
  }
  return $divValue
}

proc set_datapath_clk {sample_rate converter sliceSum} {
  if {$converter == 0} {
    # 4GSPS parts: Max Digital clock is Samp-Rate / 8
    # 2GSPS parts: Max Digital clock is Samp-Rate / 4
    if {$sliceSum == 4} {
      set dataclk [expr {($sample_rate/4.0)*1000}]
    } else {
      set dataclk [expr {($sample_rate/8.0)*1000}]
    }
  } else {
    # Max Digital-clock = Sample-Rate/8  (always) also referred to as data-path clock
    set dataclk [expr {($sample_rate/8.0)*1000}]
  }
  return $dataclk
}

# ---------------------------------------------------------
# The following proc will be used to set the Nyquist Zone
# NOTE: For ADC always pass in 4 as total slices.
# ---------------------------------------------------------
proc get_nyquist {slice enable mixerMode mixerType data enable1 nyquist1 enable2 nyquist2 band totalSlices} {
  if {$slice == 0} {
    if {!$enable} {
      return [list "0" "false"]
    } else {
      return [list "0,1" "true"]
    }
  } elseif {$slice == 1} {
    if {$totalSlices == 2} {
      return [list "0" "false"]
    } else {
      if {$band == 0 || $band == 2} {
        if {!$enable} {
          return [list "0" "false"]
        } else {
          if {$mixerMode == 1} {
            return [list $nyquist1 "true"]
          } else {
            return [list "0,1" "true"]
          }
        }
      } elseif {$band == 5} {
        # For two sliced DAC, not bonded out
        return [list "0" "false"]
      } else {
        if {$enable1 && $data == 1} {
          return [list $nyquist1 "true"]
        } else {
          return [list "0" "false"]
        }
      }
    }
  } elseif {$slice == 2} {
    if {$band == 5} {
      if {$enable1} {
        return [list $nyquist1 "true"]
      } else {
        return [list "0" "false"]
      }
    } elseif {$band != 4} {
      if {!$enable} {
        return [list "0" "false"]
      } else {
        if {$totalSlices == 2 && $mixerMode == 1} {
          # Special case for DAC with 2 slices
          return [list $nyquist1 "true"]
        } else {
          return [list "0,1" "true"]
        }
      }
    } else {
      if {$enable1 && $data == 1} {
        return [list $nyquist1 "true"]
      } else {
        return [list "0" "false"]
      }
    }
  } elseif {$slice == 3} {
    if {$totalSlices == 2} {
      return [list "0" "false"]
    } else {
      if {$band == 0 || $band == 1} {
        if {!$enable} {
          return [list "0" "false"]
        } else {
          if {$mixerMode == 1} {
            return [list $nyquist2 "true"]
          } else {
            return [list "0,1" "true"]
          }
        }
      } elseif {$band == 2 || $band == 3} {
        if {$enable2 && $data == 1} {
          return [list $nyquist2 "true"]
        } else {
          return [list "0" "false"]
        }
      } elseif {$band == 4} {
        if {$enable1 && $data == 1} {
          return [list $nyquist1 "true"]
        } else {
          return [list "0" "false"]
        }
      } else {
        return [list "0" "false"]
      }
    }
  }
}

# ---------------------------------------------------------
# The following proc will be used to set the Nyquist Zone
# ---------------------------------------------------------
proc get_calOpt {slice enable mixerMode mixerType data enable1 calopt1 enable2 calopt2 band ipType vnc_enable} {
  if {$ipType == 0 || $ipType == 1} {
    if {$slice == 0} {
      if {!$enable} {
        return [list "1" "false"]
      } else {
        return [list "0,1" "true"]
      }
    } elseif {$slice == 1} {
      if {$band == 0 || $band == 2} {
        if {!$enable} {
          return [list "1" "false"]
        } else {
          if {$mixerMode == 1} {
            return [list $calopt1 "true"]
          } else {
            return [list "0,1" "true"]
          }
        }
      } else {
        if {$enable1 && $data == 1} {
          return [list $calopt1 "true"]
        } else {
          return [list "1" "false"]
        }
      }
    } elseif {$slice == 2} {
      if {$band != 4} {
        if {!$enable} {
          return [list "1" "false"]
        } else {
          return [list "0,1" "true"]
        }
      } else {
        if {$enable1 && $data == 1} {
          return [list $calopt1 "true"]
        } else {
          return [list "1" "false"]
        }
      }
    } elseif {$slice == 3} {
      if {$band == 0 || $band == 1} {
        if {!$enable} {
          return [list "1" "false"]
        } else {
          if {$mixerMode == 1} {
            return [list $calopt2 "true"]
          } else {
            return [list "0,1" "true"]
          }
        }
      } elseif {$band == 2 || $band == 3} {
        if {$enable2 && $data == 1} {
          return [list $calopt2 "true"]
        } else {
          return [list "1" "false"]
        }
      } else {
        if {$enable1 && $data == 1} {
          return [list $calopt1 "true"]
        } else {
          return [list "1" "false"]
        }
      }
    }
  } elseif {$ipType == 2 || $ipType == 3} {
    if {$slice == 0} {
      if {!$enable} {
        return [list "1" "false"]
      } else {
        if {$vnc_enable == 1} {
          return [list "2,0,1" "true"]
        } else {
          return [list "2,0,1" "true"]
        }
      }
    } elseif {$slice == 1} {
      if {$band == 0 || $band == 2} {
        if {!$enable} {
          return [list "1" "false"]
        } else {
          if {$mixerMode == 1} {
            return [list $calopt1 "true"]
          } else {
            if {$vnc_enable == 1} {
              return [list "2,0,1" "true"]
            } else {
              return [list "2,0,1" "true"]
            }
          }
        }
      } else {
        if {$enable1 && $data == 1} {
          return [list $calopt1 "true"]
        } else {
          return [list "1" "false"]
        }
      }
    } elseif {$slice == 2} {
      if {$band != 4} {
        if {!$enable} {
          return [list "1" "false"]
        } else {
          if {$vnc_enable == 1} {
            return [list "2,0,1" "true"]
          } else {
            return [list "2,0,1" "true"]
          }
        }
      } else {
        if {$enable1 && $data == 1} {
          return [list $calopt1 "true"]
        } else {
          return [list "1" "false"]
        }
      }
    } elseif {$slice == 3} {
      if {$band == 0 || $band == 1} {
        if {!$enable} {
          return [list "1" "false"]
        } else {
          if {$mixerMode == 1} {
            return [list $calopt2 "true"]
          } else {
            if {$vnc_enable == 1} {
              return [list "2,0,1" "true"]
            } else {
              return [list "2,0,1" "true"]
            }
          }
        }
      } elseif {$band == 2 || $band == 3} {
        if {$enable2 && $data == 1} {
          return [list $calopt2 "true"]
        } else {
          return [list "1" "false"]
        }
      } else {
        if {$enable1 && $data == 1} {
          return [list $calopt1 "true"]
        } else {
          return [list "1" "false"]
        }
      }
    }
  }
}

# ---------------------------------------------------------
# The following proc will return the value for dither and
# define if it is enabled or not
# ---------------------------------------------------------
proc get_dither {sliceNum enable dither mixerMode0 dither0 is4g} {
  if {!$enable} {
    return [list $dither "false"]
  } else {
    if {$sliceNum == 0} {
      return [list $dither "true"]
    } elseif {$sliceNum == 1 || $sliceNum == 3} {
      if {$is4g == 1} {
        return [list $dither0 "false"]
      } else {
        if {$mixerMode0 == 1} {
          return [list $dither0 "false"]
        } else {
          return [list $dither "true"]
        }
      }
    } else {
      if {($is4g == 1) && ($mixerMode0 == 1)} {
        return [list $dither0 "false"]
      } else {
        return [list $dither "true"]
      }
    }
  }
}

proc get_dacEnable {sliceNum enable enable1 data1 enable2 data2 band totalSlices} {
  if {$sliceNum == 0} {
    return [list $enable "true"]
  } elseif {$sliceNum == 1} {
    if {$totalSlices == 2} {
      return [list "false" "false"]
    } else {
      if {$band == 0 || $band == 2} {
        return [list $enable "true"]
      } else {
        if {$enable1} {
          if {$data1 == 1} {
            return [list "true" "false"]
          } else {
            return [list "false" "false"]
          }
        } else {
          return [list "false" "false"]
        }
      }
    }
  } elseif {$sliceNum == 2} {
    # This is to support Fastnet DACs with 2 slices
    # MB IQ->IQ
    if {$totalSlices == 2} {
      if {$band != 5 && $band != 4} {
        return [list $enable "true"]
      } else {
        if {$enable1 && $data1 == 1} {
          return [list "true" "false"]
        } else {
          return [list "false" "false"]
        }
      }
    } else {
      if {$band == 4} {
        return [list "false" "false"]
      } else {
        return [list $enable "true"]
      }
    }
  } elseif {$sliceNum == 3} {
    if {$totalSlices == 2} {
      return [list "false" "false"]
    } else {
      if {$band == 0 || $band == 1} {
        return [list $enable "true"]
      } elseif {($band == 2 || $band == 3) && $enable2} {
        if {$data2 == 1} {
          return [list "true" "false"]
        } else {
          return [list "false" "false"]
        }
      } elseif {($band == 4) && $enable1} {
        if {$data1 == 1} {
          return [list "false" "false"]
        } else {
          return [list "false" "false"]
        }
      } else {
        return [list "false" "false"]
      }
    }
  }
}

proc get_adcEnable {sliceNum enable mixMode enable1 band} {
  if {$sliceNum == 0} {
    return [list $enable "true"]
  } elseif {$sliceNum == 1} {
    if {$band == 0 || $band == 2} {
      return [list $enable "true"]
    } else {
      if {$enable1} {
        if {$mixMode == 1} {
          return [list "true" "false"]
        } else {
          return [list "false" "false"]
        }
      } else {
        return [list "false" "false"]
      }
    }
  } elseif {$sliceNum == 2} {
    if {$band == 4} {
      return [list "false" "false"]
    } else {
      return [list $enable "true"]
    }
  } elseif {$sliceNum == 3} {
    if {$band == 0 || $band == 1} {
      return [list $enable "true"]
    } elseif {($band == 2 || $band == 3) && $enable1} {
      if {$mixMode == 1} {
        return [list "true" "false"]
      } else {
        return [list "false" "false"]
      }
    } else {
      return [list "false" "false"]
    }
  }
}

proc set_commonVal {val0 val1 val2 val3} {
  set cmnVal 0
  if {$val0 != 0} {
    set cmnVal $val0
    set cmnVal [compareVal $cmnVal $val1]
    set cmnVal [compareVal $cmnVal $val2]
    set cmnVal [compareVal $cmnVal $val3]
  } elseif {$val1 != 0} {
    set cmnVal $val1
    set cmnVal [compareVal $cmnVal $val2]
    set cmnVal [compareVal $cmnVal $val3]
  } elseif {$val2 != 0} {
    set cmnVal $val2
    set cmnVal [compareVal $cmnVal $val3]
  } elseif {$val3 != 0} {
    set cmnVal $val3
  }
  return $cmnVal
}

proc compareVal {val0 val1} {
  if {$val1 == 0 || $val1 == $val0} {
    return $val0
  } else {
    return -1
  }
}

#-------------------------------------------
# Return the total number of slices
# tile:   Tile number 0-3
# type:   0=ADC, 1=DAC
# device: specific device being used
#-------------------------------------------
proc get_totalSlices {tile type device ADDAConfig} {
  set deviceType [get_deviceType $device]

  if {$type == 0} {
    # ADC Slices
    if {$deviceType == 0} {
      if {[regexp -nocase -- {z.+29dr.*} $device] == 1} {
        return 4;
      } else {
        if {[regexp -nocase -- {xcvu3p_jfm9rfvu4p.*} $device] == 1} {
          return 2;
        }
        if {[regexp -nocase -- {xczu67dr_jfmzq68dr.*} $device] == 1} {
          return 2;
        }
        if {[regexp -nocase -- {xczu67dr_jfmzq52dr.*} $device] == 1} {
          return 2;
        }
        if {([regexp -nocase -- {xcvu[39]+p.*} $device] == 1) && ($ADDAConfig == 0)} {
	  		if {$tile == 0 || $tile == 1} {
              return 4;
          	} elseif {$tile == 2} {
              return 2;
          	} else {
              return 0;
          	}
        }
        if {([regexp -nocase -- {xcvu2p_jfm9rf2p.*} $device] == 1 || [regexp -nocase -- {xcku11p.*} $device] == 1)} {
          return 2;
        }
        if {[regexp -nocase -- {xcvu2p_jfm9rf1p.*} $device] == 1} {
          return 2;
        }
        return 2;
      }
    } elseif {$deviceType == 1} {
      return 4;
    } elseif {$deviceType == 2} {
      if {[regexp -nocase -- {z.+45dr.*} $device] == 1 || [regexp -nocase -- {z.+31dr.*} $device] == 1} {
        if {$tile == 0 || $tile == 1} {
          return 2;
        } else {
          return 0;
        }
      } elseif {[regexp -nocase -- {z.+46dr.*} $device] == 1 || [regexp -nocase -- {z.+37dr.*} $device] == 1} {
        if {$tile == 0 || $tile == 1} {
          return 4;
        } else {
          return 2;
        }
      } elseif {[regexp -nocase -- {z.+67dr.*} $device] == 1 || [regexp -nocase -- {z.+42dr.*} $device] == 1} {
        if {$tile == 0 || $tile == 1} {
          return 4;
        } elseif {$tile == 2} {
          return 2;
        } else {
          return 0;
        }
      } elseif {[regexp -nocase -- {z.+65dr.*} $device] == 1} {
        if {$tile < 3} {
          return 2;
        } else {
          return 0;
        }
      } elseif {[regexp -nocase -- {z.+4(7|8)dr.*} $device] == 1 || [regexp -nocase -- {z.+3(3|5)dr.*} $device] == 1} {
        return 2;
      } elseif {[regexp -nocase -- {z.+43dr.*} $device] == 1} {
        return 1;
      } elseif {[regexp -nocase -- {z.+49dr.*} $device] == 1 || [regexp -nocase -- {z.+38dr.*} $device] == 1} {
        return 4;
      }
    } elseif {$deviceType == 3} {
      if {[regexp -nocase -- {z.+58dr.*} $device] == 1} {
        return 2;
      } elseif {[regexp -nocase -- {z.+59dr.*} $device] == 1} {
        return 4;
      } elseif {[regexp -nocase -- {z.+57dr.*} $device] == 1} {
        if {$tile == 0 || $tile == 1} {
          return 4;
        } elseif {$tile == 2} {
          return 2;
        } else {
          return 0;
        }
      } elseif {[regexp -nocase -- {z.+55dr.*} $device] == 1} {
        if {$tile < 3} {
          return 2;
        } else {
          return 0;
        }
      }
    }
  } else {
    # DAC Slices
    if {$deviceType == 0} {
      if {[regexp -nocase -- {z.+29dr.*} $device] == 1} {
        return 4;
      } else {
        if {$tile == 0 || $tile == 1} {
          return 4;
        } else {
          return 0;
        }
      }
    } elseif {$deviceType == 1} {
      return 4;
    } elseif {$deviceType == 2} {
      if {[regexp -nocase -- {z.+45dr.*} $device] == 1 || [regexp -nocase -- {z.+31dr.*} $device] == 1} {
        if {$tile == 0 || $tile == 1} {
          return 2;
        } else {
          return 0;
        }
      } elseif {[regexp -nocase -- {z.+46dr.*} $device] == 1 || [regexp -nocase -- {z.+37dr.*} $device] == 1} {
        if {$tile == 0 || $tile == 1} {
          return 4;
        } else {
          return 2;
        }
      } elseif {[regexp -nocase -- {z.+4(7|8)dr.*} $device] == 1 || [regexp -nocase -- {z.+3(3|5)dr.*} $device] == 1} {
        return 2;
      } elseif {[regexp -nocase -- {z.+43dr.*} $device] == 1} {
        return 1;
      } elseif {[regexp -nocase -- {z.+49dr.*} $device] == 1 || [regexp -nocase -- {z.+38dr.*} $device] == 1} {
        return 4;
      } elseif {[regexp -nocase -- {z.+67dr.*} $device] == 1 || [regexp -nocase -- {z.+42dr.*} $device] == 1} {
        if {$tile == 0 || $tile == 1} {
          return 4;
        } else {
          return 0;
        }
      } elseif {[regexp -nocase -- {z.+65dr.*} $device] == 1} {
        if {$tile == 0} {
          return 4;
        } elseif {$tile == 1} {
          return 2;
        } else {
          return 0;
        }
      }
    } elseif {$deviceType == 3} {
      if {[regexp -nocase -- {z.+58dr.*} $device] == 1} {
        return 2;
      } elseif {[regexp -nocase -- {z.+59dr.*} $device] == 1} {
        return 4;
      } elseif {[regexp -nocase -- {z.+57dr.*} $device] == 1} {
        if {$tile == 0 || $tile == 1} {
          return 4;
        } else {
          return 0;
        }
      } elseif {[regexp -nocase -- {z.+55dr.*} $device] == 1} {
        if {$tile == 0} {
          return 4;
        } elseif {$tile == 1} {
          return 2;
        } else {
          return 0;
        }
      }
    }
  }
}

#-------------------------------------------
# Return whether the tile has a bonded in
# clock or not.
#-------------------------------------------
proc get_clockBond {tile device} {
  set deviceType [get_deviceType $device]
  if {$deviceType == 0 || $deviceType == 1} {
    return 1;
  } elseif {$deviceType == 2} {
    if {[regexp -nocase -- {z.+46dr.*} $device] == 1 || [regexp -nocase -- {z.+37dr.*} $device] == 1 || [regexp -nocase -- {z.+49dr.*} $device] == 1 || [regexp -nocase -- {z.+38dr.*} $device] == 1} {
      return 1;
    } elseif {[regexp -nocase -- {z.+67dr.*} $device] == 1 || [regexp -nocase -- {z.+65dr.*} $device] == 1 || [regexp -nocase -- {z.+42dr.*} $device] == 1} {
      if {$tile == 0} {
        return 0;
      } else {
        return 1;
      }
    } else {
      if {$tile < 4 || $tile == 4 || $tile == 6} {
        return 1;
      } else {
        return 0;
      }
    }
  } elseif {$deviceType == 3} {
    if {[regexp -nocase -- {z.+59dr.*} $device] == 1} {
      return 1;
    } elseif {[regexp -nocase -- {z.+57dr.*} $device] == 1 || [regexp -nocase -- {z.+55dr.*} $device] == 1} {
      if {$tile == 0} {
        return 0;
      } else {
        return 1;
      }
    } else {
      if {$tile < 4 || $tile == 4 || $tile == 6} {
        return 1;
      } else {
        return 0;
      }
    }
  }
}   

#-------------------------------------------
# Return the Sampling Rate Range for a specific
# DAC IP type
# deviceType: 0=Caher, 1=5G Caher, 2=Fastnet, 3=Fastnet LD
#-------------------------------------------
proc get_dacSamplingRate {deviceType speedgrade DatapathMode rate_limit_off adc3_slices} {
  if {$rate_limit_off == 0} {
    if {$deviceType == 0 || $deviceType == 1} {
      return "0.5,6.554";
    } elseif {$deviceType == 2} {
      if {$adc3_slices == 0} {
        if {$DatapathMode == 0} {
          return "0.5,7.0";
        } else {
          if {$speedgrade == "-2" || $speedgrade == "-2L" || $speedgrade == "-2LV" || $speedgrade == "-2LVI" || $speedgrade == "-1M"} {
            return "0.5,10.0";
          } else {
            return "0.5,8.92";
          }
        }
      } else {
        if {$DatapathMode == 0} {
          return "0.5,7.0";
        } else {
          if {$speedgrade == "-2" || $speedgrade == "-2L" || $speedgrade == "-2LV" || $speedgrade == "-2LVI"} {
            return "0.5,10.0";
          } else {
            return "0.5,8.92"; # Originally 0.5 to 8.0
          }
        }
      }
    } elseif {$deviceType == 3} {
      if {$adc3_slices == 0} {
        if {$speedgrade == "-2" || $speedgrade == "-2L" || $speedgrade == "-2LV" || $speedgrade == "-2LVI" || $speedgrade == "-1M"} {
          if {$DatapathMode == 0} {
            return "0.5,7.0";
            } else {
            return "0.5,10.0";
          }
        } else {
          if {$DatapathMode == 0} {
            return "0.5,7";
          } else {
            return "0.5,8.92";
          }
        }
      } else {
        if {$speedgrade == "-2" || $speedgrade == "-2L" || $speedgrade == "-2LV" || $speedgrade == "-2LVI"} {
          if {$DatapathMode == 0} {
            return "0.5,7.0";
            } else {
            return "0.5,10.0";
          }
        } else {
          if {$DatapathMode == 0} {
            return "0.5,7.0";
          } else {
            return "0.5,8.92"; # Originally 0.5 to 8.0
          }
        }
      }
    } else {
      return "0.0,0.0";
    
    }
  } else {
    return "0.0,50.0";
  }
}

#-------------------------------------------
# Return the Max Fs for a specific IP type
# deviceType: 0=Caher, 1=5G Caher, 2=Fastnet, 3=Fastnet LD
#-------------------------------------------
proc get_maxFs {deviceType speedgrade DatapathMode rate_limit_off adc3_slices} {
  if {$rate_limit_off == 0} {
    if {$deviceType == 0 || $deviceType == 1} {
      return 6.554;
    } elseif {$deviceType == 2} {
      if {$DatapathMode == 0} {
        if {$adc3_slices == 0} {
          return 7.000;
        } else {
          return 7.000;
        }
      } elseif {$DatapathMode == 1 || $DatapathMode == 2} {
        if {$speedgrade == "-2" || $speedgrade == "-2L" || $speedgrade == "-2LV" || $speedgrade == "-2LVI" || ($speedgrade == "-1M" && $adc3_slices == 0)} {
          return 10.000;
        } else {
          return 8.920; # Originally 8.000
        }
      } else {
        if {$speedgrade == "-2" || $speedgrade == "-2L" || $speedgrade == "-2LV" || $speedgrade == "-2LVI" || ($speedgrade == "-1M" && $adc3_slices == 0)} {
          return 10.000;
        } else {
          return 8.920; # Originally 8.000
        }
      }
    } elseif {$deviceType == 3} {
      if {$speedgrade == "-2" || $speedgrade == "-2L" || $speedgrade == "-2LV" || $speedgrade == "-2LVI" || ($speedgrade == "-1M" && $adc3_slices == 0)} {
        if {$DatapathMode == 0} {
          return 7.000;
        } else {
          return 10.000;
        }
      } else {
        if {$DatapathMode == 0} {
          return 7.000;
        } else {
          return 8.920; # Originally 8.000
        }
      }
    } else {
      return 0.0;
    }
  } else {
    return 50.000
  }
}

#-------------------------------------------
# Return the Sampling Rate Range for a specific
# ADC IP type
# deviceType: 0=Caher, 1=5G Caher, 2=Fastnet, 3=Fastnet LD
#-------------------------------------------
proc get_adcSamplingRate {deviceType speedgrade sliceSum rate_limit_off adc3_slices is_42dr} {
  if {$rate_limit_off == 0} {
    if {$deviceType == 0} {
      if {$sliceSum == 1 || $sliceSum == 2} {
        return "1.0,5.0";
      } else {
        return "0.5,2.5";
      }
    } elseif {$deviceType == 1} {
      return "0.5,2.220";
    } elseif {$deviceType == 2} {
      if {$adc3_slices == 0 && !$is_42dr} {
        if {$sliceSum == 1 || $sliceSum == 2} {
          return "1.0,5.9";
        } else {
          return "0.5,2.95";
        }
      } else {
        if {$sliceSum == 1 || $sliceSum == 2} {
          return "1.0,5.0";
        } else {
          return "0.5,2.5";
        }
      }
    } elseif {$deviceType == 3} {
      if {$sliceSum == 1 || $sliceSum == 2} {
        if {$adc3_slices == 0} {
          return "1.0,5.9";
        } else {
          if {$speedgrade == "-2"} {
            return "1.0,5.4";
          } else {
            return "1.0,5.0";
          }
        }
      } else {
        if {$adc3_slices == 0} {
          return "0.5,2.95";
        } else {
          if {$speedgrade == "-2"} {
            return "0.5,2.7";
          } else {
            return "0.5,2.5";
          }
        }
      }
    }
  } else {
    return "0.0,50.0";
  }
}

#-------------------------------------------
# Return the Max Fs for a specific IP type
# deviceType: 0=Caher, 1=5G Caher, 2=Fastnet, 3=Fastnet LD
#-------------------------------------------
proc get_adcMaxFs {deviceType speedgrade sliceSum rate_limit_off adc3_slices is_42dr} {
  if {$rate_limit_off == 0} {
    if {$deviceType == 0} {
      if {$sliceSum == 1 || $sliceSum == 2} {
        return 5.000;
      } else {
        return 2.500;
      }
    } elseif {$deviceType == 1} {
      if {$sliceSum == 1 || $sliceSum == 2} {
        return 5.000;
      } else {
        return 2.220;
      }
    } elseif {$deviceType == 2} {
      if {$adc3_slices == 0 && !$is_42dr} {
        if {$sliceSum == 1 || $sliceSum == 2} {
          return 5.900;
        } else {
          return 2.950;
        }
      } else {
        if {$sliceSum == 1 || $sliceSum == 2} {
          return 5.000;
        } else {
          return 2.500;
        }
      }
    } elseif {$deviceType == 3} {
      if {$adc3_slices == 0} {
        if {$sliceSum == 1 || $sliceSum == 2} {
          return 5.900;
        } else {
          return 2.950;
        }
      } else {
        if {$sliceSum == 1 || $sliceSum == 2} {
          if {$speedgrade == "-2"} {
            return 5.400;
          } else {
            return 5.000;
          }
        } else {
          if {$speedgrade == "-2"} {
            return 2.700;
          } else {
            return 2.500;
          }
        }
      }
    }
  } else {
    return 50.000;
  }
}

#-------------------------------------------
# Return Valid MB configs
# tile:   Tile number 0-3
# sliceSum: Total number of slices in Tile
# returns valid list of MB configurations
#-------------------------------------------
proc get_valid_dacBands {tile sliceSum} {
  if {$sliceSum == 2} {
    return "0,1,2,3,5,4"
  } elseif {$sliceSum == 1} {
    return "0,1,4"
  } else {
    return "0,1,2,3,4"
  }
}

#-------------------------------------------
# Returns enablement value of Bypass Background
# calibration parameter
#-------------------------------------------
proc get_bgCal {enable mixMode dataWidth decimation sliceSum} {
  if {$sliceSum == 1 || $sliceSum == 2} {
    set width 8
  } else {
    set width 4
  }

#mod_by_tzhang_20260106_Supports_IQ_Mode
    if {(($sliceSum == 4  && ($dataWidth == 4 || $dataWidth == 8)) || $dataWidth == 8) && $decimation == 1} {
    	if {(($mixMode == 0 || $mixMode == 1) && $dataWidth == 8) || $mixMode == 2} {
      	  return true
		} else {
			return false
		}
    } else {
      return false
    }
#mod_by_tzhang_20260106_End
}

#-------------------------------------------
# Returns enablement value of low latency
# mode parameter
#-------------------------------------------
proc get_ll {enable mixMode decimation ipType datapath_mode vnc_enable} {
  if {$enable} {
    if {$mixMode == 2 && $decimation == 1 && ($datapath_mode == 0 || $datapath_mode == 3) && $vnc_enable == 1} {
      return true
    } else {
      return false
    }
  } else {
    return false
  }
}

#-------------------------------------------
# Returns enablement value of variable
# output power parameter
#-------------------------------------------
proc get_vop {enable ipType vop_mode vnc_enable} {
  if {$enable} {
    if {$vnc_enable == 1 && $vop_mode == 1} {
      return true
    } else {
      return false
    }
  } else {
    return false
  }
}

#-------------------------------------------
# Returns the VNC_Enable setting for disabling
# the maximum sample rate checks
#-------------------------------------------
proc get_vnc_disable_max_checks {ipType vnc_enables} {
  if {$ipType > 1} {
    set max_check_disable [string index [format %08s $vnc_enables] 7]
  } else {
    set max_check_disable 0
  }
  return $max_check_disable
}

#-------------------------------------------
# Returns the VNC_Enable setting for enabling
# calibration mode 3
#-------------------------------------------
proc get_vnc_en_cal_mode3 {ipType vnc_enables} {
  if {$ipType == 3 || $ipType == 2} {
    set cal_mode3_enable [string index [format %08s $vnc_enables] 6]
  } else {
    set cal_mode3_enable 0
  }
  return $cal_mode3_enable
}

#-------------------------------------------
# Returns the VNC_Enable setting for enabling
# the full clock sharing capability
#-------------------------------------------
proc get_vnc_en_full_clocking {ipType vnc_enables} {
  if {$ipType == 3} {
    set full_clock_enable 1
  } elseif {$ipType == 2} {
    set full_clock_enable [string index [format %08s $vnc_enables] 6]
  } else {
    set full_clock_enable 0
  }
  return $full_clock_enable
}

#-------------------------------------------
# Returns the VNC_Enable setting for the ADC
# low latency mode
#-------------------------------------------
proc get_vnc_en_adc_ll {ipType vnc_enables} {
  if {$ipType == 3} {
    set adc_ll_enable 1
  } elseif {$ipType == 2} {
    set adc_ll_enable [string index [format %08s $vnc_enables] 5]
  } else {
    set adc_ll_enable 0
  }
  return $adc_ll_enable
}

#-------------------------------------------
# Returns the VNC_Enable setting for the DAC
# low latency mode
#-------------------------------------------
proc get_vnc_en_dac_ll {ipType vnc_enables} {
  if {$ipType == 3} {
    set dac_ll_enable 1
  } elseif {$ipType == 2} {
    set dac_ll_enable [string index [format %08s $vnc_enables] 4]
  } else {
    set dac_ll_enable 0
  }
  return $dac_ll_enable
}

#-------------------------------------------
# Returns the VNC_Enable setting for the ADC
# difital signal attenuation mode
#-------------------------------------------
proc get_vnc_en_adc_dsa {ipType vnc_enables} {
  if {$ipType > 1} {
    set adc_dsa_enable [string index [format %08s $vnc_enables] 3]
  } else {
    set adc_dsa_enable 0
  }
  return $adc_dsa_enable
}

#-------------------------------------------
# Returns the VNC_Enable setting for the DAC
# variable output power mode
#-------------------------------------------
proc get_vnc_en_dac_vop {ipType vnc_enables} {
  if {$ipType > 1} {
    set dac_vop_enable [string index [format %08s $vnc_enables] 2]
  } else {
    set dac_vop_enable 0
  }
  return $dac_vop_enable
}

#-------------------------------------------
# Returns true if 2 numbers are multiples
# Round to 3 decimal places
#-------------------------------------------
proc are_multiple {val1 val2} {
  if {$val1 <= $val2} {
    set result1  [expr {$val2 / $val1}]
    set result2  [format "%.3f" $result1]
    set fraction [expr {fmod($result2,1.)}]
  } else {
    set result1  [expr {$val1 / $val2}]
    set result2  [format "%.3f" $result1]
    set fraction [expr {fmod($result2,1.)}]
  }

  if {$fraction == 0.0} {
    return true
  } else {
    return false
  }
}

#-------------------------------------------
# Return Valid list of clock clocking Structure
# tile:   Tile number 0-3
# tileOn: Tile enable
# refclk: Refclk frequency
# dist: Clock distribution value
# sampRate: Sample Rate
# pll: PLL Enable
# clkdist: Meta param with all the clock info of the IP

# returns valid list of clock source for specific tile
#-------------------------------------------
proc get_clkSource {tile tileOn refclk dist sampRate pll clkdist clkBond clock_route_en num_adcs num_dacs slices top_adc_slices} {
  set distList {}
  
  set num_converters [expr {$num_adcs + $num_dacs}]
  set adc_loop [expr {$num_adcs - 1}]
  set converter_loop [expr {$num_converters - 1}]
  
  # Find matching reference clocks in the ADCs
  # First get the DAC distributing its clock
  set dacDistributing 0
  for { set i $converter_loop } { $i >= $num_adcs } { incr i -1 } {
    set distSettings [dict get $clkdist converter $i settings]
    set dacDist      [dict get $distSettings dist]
    if {$dacDist != 0} {
      set dacRefclk    [dict get $distSettings refclk]
      set dacSampRate  [dict get $distSettings sampRate]
      set dacClock        $dacDist
      set dacDistributing $i
    }
  }
  
  # Now check if the ADC rates match the lowest DAC that's distributing
  # It can also be a division of 2 or 4 but 4 is only available on the 
  # 4 channel ADCs. 
  # As the division is carried out in the top ADC then the allowable configurations
  # depend on whether this has 2 or 4 channels.
  if {$dacDistributing != 0} {
    set div1_match 0
    set div2_match 0
    set div4_match 0
    for { set i $adc_loop } { $i >= 0 } { incr i -1 } {
      set distSettings [dict get $clkdist converter $i settings]
      set adcRefclk    [dict get $distSettings refclk]
      set adcSampRate  [dict get $distSettings sampRate]
      set div2 [expr {($dacRefclk)/2}]
      set dacRefclkDiv2 [getRoundedValue 3 $div2]
      set div4 [expr {($dacRefclk)/4}]
      set dacRefclkDiv4 [getRoundedValue 3 $div4]      
      set div2 [expr {($dacSampRate*1000)/2}]
      set dacSampRateDiv2 [getRoundedValue 3 $div2]
      set div4 [expr {($dacSampRate*1000)/4}]
      set dacSampRateDiv4 [getRoundedValue 3 $div4]
      
      if {$dacClock == 1} {
        # Full rate clock
        if {$adcRefclk == $dacRefclk && ($i == $adc_loop || $div1_match == 1)} {
          set div1_match 1
          set div2_match 0
          set div4_match 0
        } elseif {$adcRefclk == $dacRefclkDiv2 && ($i == $adc_loop || $div2_match == 1 || $div4_match == 1)} {
          set div2_match 1
          set div1_match 0
          set div4_match 0
        } elseif {$adcRefclk == $dacRefclkDiv4 && (($i == $adc_loop && $top_adc_slices == 4) || $div2_match == 1 || $div4_match == 1)} {
          set div4_match 1
          set div1_match 0
          set div2_match 0
        } else {
          set div1_match 0
          set div2_match 0
          set div4_match 0
        }
      } else {     	  
      # PLL reference clock
        if {$adcSampRate == $dacSampRate && ($i == $adc_loop || $div1_match == 1)} {
          set div1_match 1
          set div2_match 0
          set div4_match 0
        } elseif {$adcRefclk == $dacSampRateDiv2 && ($i == $adc_loop || $div2_match == 1 || $div4_match == 1)} {
          set div2_match 1
          set div1_match 0
          set div4_match 0
        } elseif {$adcRefclk == $dacSampRateDiv4 && (($i == $adc_loop && $top_adc_slices == 4) || $div2_match == 1 || $div4_match == 1)} {
          set div4_match 1
          set div1_match 0
          set div2_match 0
        } else {
          set div1_match 0
          set div2_match 0
          set div4_match 0
        }
      }
      #puts "ADC Tile = $i, adcRefclk = $adcRefclk, dacRefclk = $dacRefclk, adcSampRate = $adcSampRate, dacSampRate = $dacSampRate, dacRefclkDiv2 = $dacRefclkDiv2, dacRefclkDiv4 = $dacRefclkDiv4, dacSampRateDiv2 = $dacSampRateDiv2, dacSampRateDiv4 = $dacSampRateDiv4, div1_match = $div1_match, div2_match = $div2_match, div4_match = $div4_match"
      dict set adcDict converter $i settings [dict create div1Match $div1_match div2Match $div2_match div4Match $div4_match]
    }
  }

  if {$tileOn} {
    if {$clkBond == 1} {
      lappend distList "$tile"
    }
    for { set i 0 } { $i < $num_converters } { incr i } {
      if {$i != $tile} {
        set distSettings [dict get $clkdist converter $i settings]
        set distEn       [dict get $distSettings en]
        set distRefclk   [dict get $distSettings refclk]
        set distPll      [dict get $distSettings pll]
        set distSrc      [dict get $distSettings src]
        set distDist     [dict get $distSettings dist]
        set distSampRate [dict get $distSettings sampRate]
        # Calculate the divide clocks for the ADCs and DACs. Output PLL clock divider can be used.
        set div2 [expr {($distRefclk)/2}]
        set refclkDiv2 [getRoundedValue 3 $div2]
        set div3 [expr {($distRefclk)/3}]
        set refclkDiv3 [getRoundedValue 3 $div3]
        set div4 [expr {($distRefclk)/4}]
        set refclkDiv4 [getRoundedValue 3 $div4]
        
        set div2 [expr {($distSampRate*1000)/2}]
        set sampleDiv2 [getRoundedValue 3 $div2]
        set div3 [expr {($distSampRate*1000)/3}]
        set sampleDiv3 [getRoundedValue 3 $div3]
        set div4 [expr {($distSampRate*1000)/4}]
        set sampleDiv4 [getRoundedValue 3 $div4]
        #puts "Tile = $tile, refclk = $refclk, sampRate = $sampRate, i = $i, distDist = $distDist, distRefclk = $distRefclk, distSampRate = $distSampRate, refclkDiv2 = $refclkDiv2, refclkDiv4 = $refclkDiv4, sampleDiv2 = $sampleDiv2, sampleDiv4 = $sampleDiv4"
        # The other tile must be on and sharing one of its clocks
        # Fastnet can route clock from ADC tiles 1 and 2 and DAC tiles 5 and 6 ( plus special case for DAC tile 4 when clock not bonded out).
        # Maxwell can route clock from ADC tiles 1 and 2 and DAC tiles 3 and 4.
        if {$distEn && $distDist != 0 && ((($num_adcs == 4 && (($i == 4 && $clkBond == 0 && $tile == 5) || $i == 1 || $i == 2 || $i == 5 || $i == 6)) || ($num_adcs == 3 && ($i == 1 || $i == 2 || $i == 3 || $i == 4))) || $pll)} {
          if {$distDist == 1 && $i > $adc_loop && $tile > $adc_loop && ($refclk == $distRefclk || $refclk == $refclkDiv2)} {
            # DACs sharing full rate clk between DACs, Sampling rates must match or be a divisor of 2
            lappend distList "$i"
          } elseif {($distDist == 2 && !$pll) && $i > $adc_loop && $tile > $adc_loop && ($sampRate == $distSampRate || $refclk == $sampleDiv2)} {
            # DACs sharing PLL input clk between DACs, Reference clock must match or be a divisor of 2
            lappend distList "$i"
          } elseif {$distDist == 1 && $i < $num_adcs && $tile < $num_adcs && ($refclk == $distRefclk || $refclk == $refclkDiv2 || ($refclk == $refclkDiv4 && $slices == 4))} {
            # ADCs sharing full rate clk between ADCs, Sampling rates must match or be divisors of 2 or 4
            lappend distList "$i"
          } elseif {($distDist == 2 && !$pll) && $i < $num_adcs && $tile < $num_adcs && ($sampRate == $distSampRate || $refclk == $sampleDiv2 || ($refclk == $sampleDiv4 && $slices == 4))} {
            # ADCs sharing PLL input clk between ADCs, Sampling rates must match or be divisors of 2 or 4
            lappend distList "$i"
          } elseif {$i > $adc_loop && $distDist == 1 && $refclk == $distRefclk && $pll && $distPll} {
            # DACs sharing PLL input clk can share with all tiles
            lappend distList "$i"
          } elseif {$i < $num_adcs && $tile < $num_adcs && $distDist == 1 && $refclk == $distRefclk && $pll && $distPll} {
            # ADCs sharing PLL input clk can share with all ADCs
            lappend distList "$i"
          } elseif {$dacDistributing != 0 && $tile < $num_adcs} {
            set adcSettings [dict get $adcDict converter $tile settings]
            set adc_div1    [dict get $adcSettings div1Match]
            set adc_div2    [dict get $adcSettings div2Match]
            set adc_div4    [dict get $adcSettings div4Match]
            # DACs sharing clocks with ADCs
            # If DAC is sharing full rate clock and ADC sample rates all match
            # Fastnet can only route to ADC tiles 0 and 1 in LD parts
            # Maxwell can only route to ADC tile 0 in LD parts
            if {$i > $adc_loop && (($num_adcs == 4 && $tile > 1) || $clock_route_en == 1 || $num_adcs == 3) && ($adc_div1 == 1 || $adc_div2 == 1 || ($adc_div4 == 1 && $slices == 4))} {
              if {$distDist == 1 || ($distDist == 2 && !$pll)} {
                lappend distList "$i"
              }
            }
          }
        }
      }
    }
    # GUI requires ',' so replace spaces
    if {[llength $distList] != 0} {
      set valid_list [regsub -all " " $distList ","]
      return [list "true" $valid_list]
    } else {
      return [list "false" $tile]
    }
  } else {
    return [list "false" $tile]
  }
}

proc get_clkDist {tile enable} {
  if {$enable} {
    return [list "true" "0,1,2"]
  } else {
    return [list "false" "0,1,2"]
  }
}

proc validate_distribution {tile pll src dist} {

  if {($src != $tile) && ($dist != 0)} {
    return 1
  } elseif {$dist == 2 && !$pll} {
    return 2
  #} elseif {$src == $tile} {
  #  #Check if the ClkSrc is distributing to nowhere
  #  if {$tile < 7} {
  #    set nextTile     [expr {$tile+1}]
  #    set distSettings [dict get $clkdist converter $nextTile settings]
  #    set distNext     [dict get $distSettings src]
  #  } else {
  #    set distNext     [expr {$tile+1}]
  #  }
  #  if {$tile > 0} {
  #    set prevTile     [expr {$tile-1}]
  #    set distSettings [dict get $clkdist converter $prevTile settings]
  #    set distPrev     [dict get $distSettings src]
  #  } else {
  #    set distPrev     [expr {$tile-1}]
  #  }
  #  if { $dist != 0 && $distNext != $tile && $distPrev != $tile} {
  #    return 3
  #  } else {
  #    return 0
  #  }
  } else {
    return 0
  }
}

#-------------------------------------------
# Return 1 if clock source is invalid 0 if ok
# tile:   Tile number 0-7
# clkSrc: Clock Source of Tile
# clkdist: Meta param with all the clock info of the IP
#-------------------------------------------
proc validate_clkSrc {tile clkSrc clkdist clk_bond enable} {
  set val 0

  if {$clkSrc > $tile} {
    set nextTile [expr {$tile+1}]
    set distSettings [dict get $clkdist converter $nextTile settings]
    set distSrc      [dict get $distSettings src]
    set distEn       [dict get $distSettings en]
    if {$clkSrc != $distSrc || $distEn == 0} {
      # The tile above is not using the same clk source. Invalid.
      set val 1
    }
  } elseif {$clkSrc < $tile} {
    set prevTile [expr {$tile-1}]
    set distSettings [dict get $clkdist converter $prevTile settings]
    set distSrc      [dict get $distSettings src]
    set distEn       [dict get $distSettings en]
    if {$clkSrc != $distSrc || $distEn == 0} {
      # The tile below is not using the same clk source. Invalid.
      set val 1
    }
  }
  if {$clkSrc != $tile} {
    #Check if the ClkSrc is actually distributing
    set distSettings [dict get $clkdist converter $clkSrc settings]
    set dist         [dict get $distSettings dist]
    if { $dist == 0 } {
      set val 2
    }
  } elseif {$clk_bond == 0 && $enable == 1} {
    set val 3
  }
  
  return $val
}

proc get_adcPllDiv {tile refclk clkSrc clkDist} {
  # from the meta param get the distclk and check frequncies
  set distSettings [dict get $clkDist converter $clkSrc settings]
  set distRefclk   [dict get $distSettings refclk]
  set distDist     [dict get $distSettings dist]
  set distSampRate [dict get $distSettings sampRate]
  if {$distDist == 1} {
    # In this case DAC is sharing the refclk input
    set div [expr {int($distRefclk/$refclk)}]
  } elseif {$distDist == 2} {
    # In this case DAC is sharing the PLL output clock
    set div [expr {int(($distSampRate*1000)/$refclk)}]
  } else {
    # This is the default value
    set div 1
  }
  return $div
}


#-------------------------------------------
# Return 1 if data path mode is invalid
# dapaPathDict: Meta param with all the data path modes of tile
#-------------------------------------------
proc get_dataPathMode {slice enable dataPathMode dataType band enable1 dataPathMode1 enable2 dataPathMode2 sliceSum} {
  if {$slice == 0} {
    if {$enable} {
      if {$band == 0 || $band == 2} {
        if {$dataType == 1} {
          return [list "true" "0,1,2"]
        } else {
          return [list "true" "0,1,2,3"]
        }
      } else {
        return [list "true" "0,1,2"]
      }
    } else {
      return [list "false" "0"]
    }
  } elseif {$slice == 1} {
    if {$band == 0 || $band == 2} {
      if {$sliceSum == 1 || $sliceSum == 2} {
        # Never used in single band
        return [list "false" "0"]
      } else {
        if {$enable} {
          if {$dataType == 1} {
            return [list "false" $dataPathMode1]
          } else {
            return [list "true" "0,1,2,3"]
          }
        } else {
          return [list "false" "0"]
        }
      }
    } else {
      if {$enable1} {
        return [list "false" $dataPathMode1]
      } else {
        return [list "false" "0"]
      }
    }
  } elseif {$slice == 2} {
    if {$band == 0 || $band == 1 || $band == 2 || $band == 3} {
      if {$enable} {
        if {$band == 0 || $band == 1} {
          if {$dataType == 1} {
            return [list "true" "0,1,2"]
          } else {
            return [list "true" "0,1,2,3"]
          }
        } else {
          return [list "true" "0,1,2"]
        }
      } else {
        return [list "false" "0"]
      }
    } elseif {$band == 4} {
      if {$enable1} {
       return [list "false" $dataPathMode1]
      } else {
        return [list "false" "0"]
      }
    } elseif {$band == 5} {
      if {$enable1} {
        return [list "false" $dataPathMode1]
      } else {
        return [list "false" 0]
      }
    }
  } elseif {$slice == 3} {
    if {$band == 0 || $band == 1} {
      if {$sliceSum == 1 || $sliceSum == 2} {
        # Never used in single band
        return [list "false" "0"]
      } else {
        if {$enable} {
          if {$dataType == 1} {
            return [list "false" $dataPathMode2]
          } else {
            return [list "true" "0,1,2,3"]
          }
        } else {
          return [list "false" "0"]
        }
      }
    } elseif {$band == 2 || $band == 3} {
      if {$enable2} {
        return [list "false" $dataPathMode2]
      } else {
        return [list "false" "0"]
      }
    } elseif {$band == 4} {
      if {$enable1} {
        return [list "false" $dataPathMode1]
      } else {
        return [list "false" "0"]
      }
    } elseif {$band == 5} {
      # Never used in this mode
      return [list "false" "0"]
    }
  }
}

#-------------------------------------------
# Return 1 if data path mode is invalid
# dataPathDict: Meta param with all the data path modes of tile
#-------------------------------------------
proc validate_dataPathMode {slice dataPathMode dataPathDict} {
  set val 0
    for { set i 0 } { $i < 4 } { incr i } {
      if {$slice != $i} {
        set settings [dict get $dataPathDict converter $i settings]
        set mode     [dict get $settings mode]
        set en       [dict get $settings en]
        if {$en && (($dataPathMode == 0 && $mode != 0) || ($dataPathMode != 0 && $mode == 0))} {
          set val 1
        }
      }
    }
  return $val
}

#-------------------------------------------
# Will return which datapath mode shoulod be used to
# set max Fs.
#-------------------------------------------
proc get_cmnMode {dataPathDict band} {
  set modeList {}
  for { set i 0 } { $i < 4 } { incr i } {
    set settings [dict get $dataPathDict converter $i settings]
    set mode     [dict get $settings mode]
    set en       [dict get $settings en]
    if {$i == 0 && $en} {
      lappend modeList "$mode"
    } elseif {$i == 1 && ($en || $band == 1 || $band == 3 || $band == 4 || $band == 5)} {
      lappend modeList "$mode"
    } elseif {$i == 2 && ($en || $band == 4)} {
      lappend modeList "$mode"
    } elseif {$i == 3 && ($en || $band == 2 || $band == 3 || $band == 4)} {
      lappend modeList "$mode"
    }
  }
  set modeList [lsort -increasing $modeList]
  set len [expr {[llength $modeList] - 1}]
  if {[lindex $modeList 0] == 0} {
    return 0
  } elseif {[lindex $modeList $len] == 3} {
    return 3
  } else {
    return 1
  }
}

#-------------------------------------------------------------------------------------------
# This proc returns a dict containing the clock routing of the device.
# adcTiles: number of ADC tiles - Currently always 4
# dacTiles: Number of DAC Tiles
# dac_tile_config: Dict containing dac tile configuration. See varialbes.ttcl
# adc_tile_config: Dict containing adc tile configuration. See varialbes.ttcl
# Returns dict containing clock distribution for device. first key is Tile distributing
# second key Settings contains a list of tiles in clock network.
# Example: tile {6 {dist {4 5 6 7}} 1 {dist {0 1 2}} 3 {dist 3}}
#-------------------------------------------------------------------------------------------
proc set_clockNetwork {adcTiles dacTiles dac_tile_config adc_tile_config} {
  set clockNetwork {}
  # I am setting the clock network regardless of if the Tile is on or off
  # might come in handy when I need to skip a tile.
  for { set i 0 } { $i < $dacTiles } { incr i } {
    set conf     [dict get $dac_tile_config dac $i settings]
    set clkSrc   [dict get $conf clkSrc]
    set clkDist  [dict get $conf clkDist]

    # DAC Tile numbers are 4-7
    if {$clkSrc == [expr {$adcTiles + $i}]} {
      # I need to check if I have already created the network with a previous tile
      if {[dict exists $clockNetwork tile [expr {$adcTiles + $i}]] == 1} {
        set distList [dict get $clockNetwork tile [expr {$adcTiles + $i}] dist]
        lappend distList [expr {$adcTiles + $i}]
        dict set clockNetwork tile $clkSrc dist $distList
      } else {
        dict set clockNetwork tile [expr {$adcTiles + $i}] dist [expr {$adcTiles + $i}]
      }
    } else {
      if {[dict exists $clockNetwork tile $clkSrc] == 1} {
        set distList [dict get $clockNetwork tile $clkSrc dist]
        lappend distList [expr {$adcTiles + $i}]
        dict set clockNetwork tile $clkSrc dist $distList
      } else {
        dict set clockNetwork tile $clkSrc dist [expr {$adcTiles + $i}]
      }
    }
  }

  for { set i 0 } { $i < $adcTiles } { incr i } {
    set conf     [dict get $adc_tile_config adc $i settings]
    set clkSrc   [dict get $conf clkSrc]
    set clkDist  [dict get $conf clkDist]

    if {$clkSrc == $i} {
      if {[dict exists $clockNetwork tile $i] == 1} {
        set distList [dict get $clockNetwork tile $i dist]
        lappend distList $i
        dict set clockNetwork tile $clkSrc dist $distList
      } else {
        dict set clockNetwork tile $i dist $i
      }
    } else {
      if {[dict exists $clockNetwork tile $clkSrc] == 1} {
        set distList [dict get $clockNetwork tile $clkSrc dist]
        lappend distList $i
        dict set clockNetwork tile $clkSrc dist $distList
      } else {
        dict set clockNetwork tile $clkSrc dist $i
      }
    }
  }
  return $clockNetwork
}

#-------------------------------------------------------------------------------------------
# This proc returns a dict with the MUX register values for a given distribution
# clkNetwork: dict returned from set_clockNetwork. Contains required information about clock network
# returns a dict 1st key Tile and second key a list with MUX register values for that tile.
# Variables containing the work 'up' indicate tiles to the north of the device (DAC3 being the tile furthest to the north)
# 'Down' indicates tiles to the South (ADC0 being the tile furthest to the south). Driver uses left for up and
# right for down.
#-------------------------------------------------------------------------------------------
proc set_clkNetworkReg {clkNetwork num_adcs} {
  # Loop through all the distributions
  foreach dist [dict keys [dict get $clkNetwork tile]] {
    set network [dict get $clkNetwork tile $dist dist]
    set networkSize [llength $network]
    # I need to arrange the list assending order
    set network [lsort $network]
    set lowerBound [lindex $network 0]
    set upperBound [lindex $network [expr ($networkSize-1)]]
    set delayDown [expr {$dist - $lowerBound}]
    set delayUp [expr {$upperBound - $dist}]
    set feedbackLeft 0
    if {$networkSize == 1} {
      # Clock is self contained no distribution
      set mux4a 0
      set mux6 0
      set mux7 0
      set mux8 0
      set mux9 0
      dict set distReg tile $dist settings [dict create mux4a $mux4a mux6 $mux6 mux7 $mux7 mux8 $mux8 mux9 $mux9]
    } else {
      # Set up the clock distribution for the tile distributing the clock
      if {$delayUp > 0 && $delayDown > 0} {
        if {$dist % 2 == 1 || $dist == $num_adcs} {
          # If the clock is being routed up and down the chain then:
          # Route the local clock to MUX7
          # Route the output of MUX7 to MUX8 (to the north) and MUX9 (back into the tile)
          # Route the output of MUX9 to MUX6 (to the south)
          # Take the clock for the tile from the south distribution input.
          # Delay = 4
          set mux7 2
          set mux8 1
          set mux6 1
          set mux9 0
        } else {
          # Route the local clock to MUX6
          # Route the output of MUX7 to MUX8 (to the north) and MUX9 (back into the tile)
          # Route the south input to MUX7
          # Take the clock for the tile from the north distribution input.
          # Delay = 4
          set mux7 1
          set mux8 1
          set mux6 2
          set mux9 0
        }
        if {$dist == $num_adcs || $dist % 2 == 0} {
          set mux4a 1
          # As the delay is only 2 switch the order of the tiles so that the
          # tile up the chain start with a delay of 1, rather than 3. This is to
          # balance the clock delays.
          set offsetUp 1
        } else {
          set mux4a 0
          # Next tile up will have a delay of 3.
          set offsetUp 0
        }
        if {$dist == $num_adcs || $dist % 2 == 0} {
          # In DAC0 the delay is only 2 and so also switch the order of the
          # tiles so that those down the chain start with a delay of 1 rather
          # than 3.
          # If this is an even numbered tile and there are an even number of 
          # tiles down in the chain also switch the order. 
          # This will balance the delays in pairs.
          set offsetDown 1
        } else {
          # Tiles down will start with a delay of 3.
          set offsetDown 0
        }
      } elseif {$delayUp > 0} {
        # If the clock is being routed up but not down in the chain then:
        # Route the local clock to MUX7
        # Route the output of MUX7 to MUX8 (to the north) and MUX9 (back into the tile)
        # Turn MUX6 off (to the south)
        # Take the clock for the tile from the north distribution input.
        # Delay = 2
        set mux7 2
        set mux8 1
        set mux9 0
        set mux6 0
        set mux4a 1
        set offsetUp 1
        set offsetDown 0
      } elseif {$delayDown > 0} {
        # If the clock is being routed down but not up in the chain then:
        # Route the local clock to MUX7
        # Route the output of MUX7 to MUX9 (back into the tile)
        # Route the output of MUX9 to MUX6 (to the south)
        # Set MUX8 to loopback the clock from the north (which will be off as
        # the previous tile was the lowest in the chain or was distributing up).
        # Take the clock for the tile from the south distribution input.
        # Delay = 4
        if {$delayDown == 1 && $dist != $num_adcs} {
          set mux7 0
        } else {
      	  set mux7 2
      	}
      	set mux8 0
      	# For DAC0 there is no loopback path from the south (ADC3)
        # Take the clock from the north distribution input instead.
        # Delay = 2
        if {$dist == $num_adcs} {
          set mux4a 1
        } else {
          set mux4a 0
        }
        # T1 allowed problem
        # Need to ensure that CLK_DISTR_CTRL[7] is low and CLK_DISTR_CTRL[6] is high.
        # If the PLL is off bits [11,6] are set to be 01 in reg_maps in this case.
        # This sets T1 allowed south high.
        # Delay = 2.
        if {$dist == [expr {$num_adcs-1}] || ($delayDown == 1&& $dist != $num_adcs)} {
          set mux6 2
          set mux9 0
        } else {
          set mux6 1
          set mux9 0
        }
        set offsetUp 0
        if {$dist == $num_adcs || ($dist % 2 == 0 && $delayDown % 2 == 0)} {
          # In DAC0 the delay is only 2 and so also switch the order of the
          # tiles so that those down the chain start with a delay of 1 rather
          # than 3.
          # If this is an even numbered tile and there are an even number of 
          # tiles down in the chain also switch the order. 
          # This will balance the delays in pairs.
          set offsetDown 1
        } else {
          set offsetDown 0
        }
      } else {
        set mux7 0
        set mux8 0
        set mux9 0
        set mux6 0
        set mux4a 0
        set offsetUp 0
        set offsetDown 0
      }
      # Put tile = dist into dict
      dict set distReg tile $dist settings [dict create mux4a $mux4a mux6 $mux6 mux7 $mux7 mux8 $mux8 mux9 $mux9]

      # Now loop through the rest of the tiles in the chain.
      if {$delayUp > 0} {
        for {set tile [expr {$dist+1}]} {$tile <= $upperBound} {incr tile} {
          # Tile in the chain going up.
          if {($tile + $offsetUp - $dist) % 2 == 1} {
            # Route south input to MUX7
            # Route the output of MUX7 to MUX9
            # Set MUX8 to send the clock northward unless this is the last tile
            # in the chain.
            # Switch MUX6 off.
            # Take the clock from the north distribution.
            # Delay = 3.
            set mux7 1
            if {$tile != $upperBound} {
              set mux8 1
            } else {
              set mux8 0
            }
            set mux9 0
            set mux6 0
            set mux4a 1
          }
          if {($tile + $offsetUp - $dist) % 2 == 0} {
            # Route south input to MUX7 unless its the top tile in the chain in
            # which case turn MUX7 off. Route this to the north via MUX8.
            # Route the output of MUX7 to MUX9.
            # Switch MUX6 off.
            # Take the clock from the south distribution.
            # Delay = 1.
            if {$tile != $upperBound} {
              set mux7 1
            } else {
              set mux7 0
            }
            if {$tile != $upperBound} {
              set mux8 1
            } else {
              set mux8 0
            }
            set mux9 0
            set mux6 0
            set mux4a 0
          }
          dict set distReg tile $tile settings [dict create mux4a $mux4a mux6 $mux6 mux7 $mux7 mux8 $mux8 mux9 $mux9]
        }
      }

      if {$delayDown > 0} {
        for {set tile [expr {$dist-1}]} {$tile >= $lowerBound} {incr tile -1} {
          # tiles in the chain going down.
          if {($dist + $offsetDown - $tile) % 2 == 1} {
            # Turn MUX7 off
            # Set MUX9 to take the input from the north
            # Set MUX8 to take loop the clock from the north back, unless 
            # this is ADC3 as there is no path to DAC0.
            # Route the output of MUX9 to MUX6 southward (unless it's the
            # last tile in the chain).
            # Take the clock from the north distribution.
            # Delay = 1.
            set mux7 0
            if {$tile != [expr {$num_adcs-1}]} {
              set mux8 0
            } else {
              set mux8 1
            }
            set mux9 1
            if {$tile != $lowerBound} {
              set mux6 1
            } else {
              set mux6 0
            }
            set mux4a 1
          }
          if {($dist + $offsetDown - $tile) % 2 == 0} {
            # Turn MUX7 off
            # Set MUX9 to take the input from the north
            # Route MUX7 output (off) to MUX8 
            # unless this is the first tile down in the chain and the distributer
            # only has a delay of 2. In this case the distributing tile is
            # expecting a clock on its south input so loopback north clock.
            # Route the output of MUX9 to MUX6 southward (unless it's the
            # last tile in the chain).
            # Take the clock from the south distribution unless it's DAC0.
            # in which case take it from the north.
            # Delay = 3.
            set mux7 0
            if {$offsetDown == 1 && $tile == [expr {$dist-1}]} {
              set mux8 0
            } else {
              set mux8 1
            }
            set mux9 1
            if {$tile != $lowerBound} {
              if {$tile == $num_adcs} {
                set mux6 1
                set mux4a 1
              } else {
                set mux6 1
                set mux4a 0
              }
            } else {
              set mux6 0
              set mux4a 1
            }
          }
          dict set distReg tile $tile settings [dict create mux4a $mux4a mux6 $mux6 mux7 $mux7 mux8 $mux8 mux9 $mux9]
        }
      }
    }
  }
  return $distReg
}

proc validate_refClk {refclk sampRate clkSrc pll clkdist} {
  set distSettings [dict get $clkdist converter $clkSrc settings]
  set distRefclk   [dict get $distSettings refclk]
  set distDist     [dict get $distSettings dist]
  set distSampRate [dict get $distSettings sampRate]

  set val 0
  # DACs sharing PLL clock, Sampling rates must match when PLL not enabled
  if {($distDist == 2) && ($sampRate != $distSampRate) && !$pll} {
    set val 1
  } elseif {($distDist == 2) && ($refclk != $distSampRate) && $pll} {
    set val 1
  }

  if {$distDist == 1 && ($refclk != $distRefclk)} {
    set val 1
  }

  return $val
}

#-------------------------------------------------------------------------------------------
# This proc returns 1 when given NCO frequency is valaid based on datapath mode
# sampRate: Sampling Rate, range depends on device
# mixerFreq: NCO Fine Mixer frequency
# datapath: Data path mode. Only 1 and 2 should be used.
#-------------------------------------------------------------------------------------------
proc validate_fineFreq {sampRate mixerFreq datapath} {
  # Calculate Fs/2
  set Fs_div2 [expr $sampRate/2.0]

  # Move neg freq over to positive end. Bins should remain the same
  if {$mixerFreq < 0} {
    set mixerFreq [expr $mixerFreq*(-1.0)]
  }

  # Set initial min and max of first bin based on datapath
  if {$datapath == 1} {
    set min 0
    set max [expr {$sampRate/4.0}]
  } else {
    set min [expr {($sampRate/4.0)}]
    set max [expr {$min + $Fs_div2}]
  }
  set valid 0

  # If fine mixer frequency fits into a bin valid will be set to 1
  # by the end of the while loop
  while {$min <= 10.0} {
    if {$mixerFreq >= $min && $mixerFreq <= $max} {
      set valid 1
    }
    set min [expr {$max + $Fs_div2}]
    set max [expr {$min + $Fs_div2}]
  }

  return $valid
}

#-------------------------------------------------------------------------------------------
# proc returns clock detection register in hex format
# clkNetwork: Dict containg info on clock distribution
# enable_dict: Dict input with all the Enable values of each tile. See varialbes.ttcl
#-------------------------------------------------------------------------------------------
proc get_clkDetectReg {clkNetwork enable_dict} {
  set reg 0
  # Loop through all the distributions
  foreach dist [dict keys [dict get $clkNetwork tile]] {
    set network [dict get $clkNetwork tile $dist dist]
    set networkSize [llength $network]
    # I need to arrange the list assending order
    set network [lsort $network]
    set lowerBound [lindex $network 0]
    set upperBound [lindex $network [expr ($networkSize-1)]]

    # Set the register value for the distributor
    # this tile only needs to check that it is getting a clock
    set en [dict get $enable_dict tile_num $dist on]
    if {$en} {
      set reg [expr 1<<($dist*2)]
      dict set distReg tile $dist regValue [format %x $reg]
    } else {
      dict set distReg tile $dist regValue 0
    }

    if {$networkSize > 1} {
      # Set all the other tiles in the network
      for {set tile [expr {$dist+1}]} {$tile <= $upperBound} {incr tile} {
        set reg 0
        set en [dict get $enable_dict tile_num $tile on]
        if {$en} {
          #first set the bits of the distributor
          set distBit0 [expr 1<<$dist*2]
          set distBit1 [expr 1<<(($dist*2)+1)]

          #Get all the inbetween tiles
          set allBits 0
          for {set i [expr {$dist+1}]} {$i < $tile} {incr i} {
            set bit [expr 1<<(($i*2)+1)]
            set allBits [expr $allBits|$bit]
          }
          set reg [expr $allBits|$distBit0|$distBit1]
          dict set distReg tile $tile regValue [format %x $reg]
        } else {
          # Tile is off but included in the dist chain. Only set dist bit of specific tile
          set bit [expr 1<<(($tile*2)+1)]
          dict set distReg tile $tile regValue [format %x $bit]
        }
      }

      for {set tile [expr {$dist-1}]} {$tile >= $lowerBound} {incr tile -1} {
        set reg 0
        set en [dict get $enable_dict tile_num $tile on]
        if {$en} {
          #first set the bits of the distributor
          set distBit0 [expr 1<<$dist*2]
          set distBit1 [expr 1<<(($dist*2)+1)]

          #Get all the inbetween tiles
          set allBits 0
          for {set i [expr {$dist-1}]} {$i > $tile} {incr i -1} {
            set bit [expr 1<<(($i*2)+1)]
            set allBits [expr $allBits|$bit]
          }
          set reg [expr $allBits|$distBit0|$distBit1]
          dict set distReg tile $tile regValue [format %x $reg]
        } else {
          # Tile is off but included in the dist chain. Only set dist bit of specific tile
          set bit [expr 1<<(($tile*2)+1)]
          dict set distReg tile $tile regValue [format %x $bit]
        }
      }
    }
  }
  return $distReg
}

proc validate_band {band enable0 enable1} {
  if {($band == 1 || $band == 4 || $band == 5) && !$enable0} {
    return 1
  } elseif {$band == 2 && !$enable1} { 
    return 2
  } elseif {$band == 3 && (!$enable0 && !$enable1)} {
    return 3
  } else {
    return 0
  }
}

proc get_xpa_cfg0 {decim0 decim1 decim2 decim3 en0 en1 en2 en3} {

  # New 'odd' rates are expected to be more power hungry than the
  # power of 2 ones. Use the odd value if one of the slices has it set.
  # The larger the rate the more filters stages are used and so this
  # will also consume more power
  set decim0_odd 0
  set decim1_odd 0
  set decim2_odd 0
  set decim3_odd 0
  set decim0_biggest 0
  set decim1_biggest 0
  set decim2_biggest 0
  set decim3_biggest 0
  set xpa_cfg0 0
  if {$en0 && ($decim0 == 3 || $decim0 == 5 || $decim0 == 6 || $decim0 == 10 || $decim0 == 12 || $decim0 == 20 || $decim0 == 24)} {
    set decim0_odd 1
  }
  if {$en1 && ($decim1 == 3 || $decim1 == 5 || $decim1 == 6 || $decim1 == 10 || $decim1 == 12 || $decim1 == 20 || $decim1 == 24)} {
    set decim1_odd 1
  }
  if {$en2 && ($decim2 == 3 || $decim2 == 5 || $decim2 == 6 || $decim2 == 10 || $decim2 == 12 || $decim2 == 20 || $decim2 == 24)} {
    set decim2_odd 1
  }
  if {$en3 && ($decim3 == 3 || $decim3 == 5 || $decim3 == 6 || $decim3 == 10 || $decim3 == 12 || $decim3 == 20 || $decim3 == 24)} {
    set decim3_odd 1
  }
  if {$en0 && $decim0 >= $decim1 && $decim0 >= $decim2 && $decim0 >= $decim3} {
    set decim0_biggest 1
  }
  if {$en1 && $decim1 >= $decim0 && $decim1 >= $decim2 && $decim1 >= $decim3} {
    set decim1_biggest 1
  }
  if {$en2 && $decim2 >= $decim0 && $decim2 >= $decim1 && $decim2 >= $decim3} {
    set decim2_biggest 1
  }
  if {$en3 && $decim3 >= $decim0 && $decim3 >= $decim1 && $decim3 >= $decim2} {
    set decim3_biggest 1
  }
  if {$decim0_biggest == 1 || $decim0_odd == 1} {
    if {$decim0_odd == 1 || ($decim1_odd == 0 && $decim2_odd == 0 && $decim3_odd == 0)} {
      set xpa_cfg0 $decim0
    }
  } elseif {$decim1_biggest == 1 || $decim1_odd == 1} {
    if {$decim1_odd == 1 || ($decim0_odd == 0 && $decim2_odd == 0 && $decim3_odd == 0)} {
      set xpa_cfg0 $decim1
    }
  } elseif {$decim2_biggest == 1 || $decim2_odd == 1} {
    if {$decim2_odd == 1 || ($decim0_odd == 0 && $decim1_odd == 0 && $decim3_odd == 0)} {
      set xpa_cfg0 $decim2
    }
  } elseif {$decim3_biggest == 1 || $decim3_odd == 1} {
    if {$decim3_odd == 1 || ($decim0_odd == 0 && $decim1_odd == 0 && $decim2_odd == 0)} {
      set xpa_cfg0 $decim3
    }
  } else {
    set xpa_cfg0 0
  }
  return $xpa_cfg0
}

proc get_xpa_cfg2 {mode0 mode1 mode2 mode3 en0 en1 en2 en3} {

  # Set XPA_CFG2 parmater depending on the DAC mode
  # Presume that the original full speed mode (0) is the most power hungry.
  set xpa_cfg2 0
  if {$en0} {
    if {$mode0 == 2} {
      set xpa_cfg2 1
    } else {
      set xpa_cfg2 $mode0
    }
  }
  if {$en1 && $xpa_cfg2 != 0 && $mode1 == 0} {
    set xpa_cfg2 $mode1
  }
  if {$en2 && $xpa_cfg2 != 0 && $mode2 == 0} {
    set xpa_cfg2 $mode2
  }
  if {$en3 && $xpa_cfg2 != 0 && $mode3 == 0} {
    set xpa_cfg2 $mode3
  }
  return $xpa_cfg2
}

