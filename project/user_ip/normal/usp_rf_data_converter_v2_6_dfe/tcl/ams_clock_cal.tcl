 proc cahar_returnMhxInPs { rate } { 
 	return  [expr round(1000000000000 * 1/($rate * 1000000)) ] 
 } 
 proc cahar_returnGhxInPs { rate } { 
 	return  [expr round(1000000000 * 1/($rate * 1000000)) ] 
 }
 proc cahar_returnGhxInPsReal { rate } { 
 	return  [expr (1000000000 * 1/($rate * 1000000)) ] 
 } 
 proc cahar_calHighLowPhases { period } { 
    set bitclk_period_d2_h  [expr round($period)  >> 1] 
    set bitclk_period_d2_l  [expr (round($period) >> 1) + (round($period) % 2)] 
    return "HighPhase=$bitclk_period_d2_h LowPhase=$bitclk_period_d2_l" 
 } 
 proc cahar_calDacClkRate { fabricRateInMhz words } { 
 	 
 	set dacClkRateInMhz   [expr 1.0 * $fabricRateInMhz * $words] 
 	set dacClkRateInPs    [ cahar_returnMhxInPs $dacClkRateInMhz ] 
 	set fabricClkRateInPs [ cahar_returnMhxInPs $fabricRateInMhz ] 
  
 	puts "DAC    = [format %6.3f $dacClkRateInMhz] [format %6s $dacClkRateInPs] [ cahar_calHighLowPhases $dacClkRateInPs]" 
 	puts "Fabric = [format %6.3f $fabricRateInMhz] [format %6s $fabricClkRateInPs] [ cahar_calHighLowPhases $fabricClkRateInPs]" 
  
 } 
 proc cahar_calFabricClkRate { dacClkRateInMhz words interDec } { 
 	 
 	set fabricClkRateInMhz [expr 1.0 * $dacClkRateInMhz / $words / $interDec] 
 	set dacClkRateInPs     [ cahar_returnMhxInPs $dacClkRateInMhz ] 
 	set fabricClkRateInPs  [ cahar_returnMhxInPs $fabricClkRateInMhz ] 
  
 	puts "DAC    = [format %6.3f $dacClkRateInMhz] [format %10s $dacClkRateInPs] [ cahar_calHighLowPhases $dacClkRateInPs]" 
 	puts "Fabric = [format %6.3f $fabricClkRateInMhz] [format %10s $fabricClkRateInPs] [ cahar_calHighLowPhases $fabricClkRateInPs]" 
  
 } 
 proc cahar_samp2fabric { sampleRateInMHz words modeMult interDec } { 
 	 
 	dict set clk sampleRateInMHz    [expr $sampleRateInMHz * 1.0] 
 	dict set clk fabricClkRateInMhz [expr $modeMult * [dict get $clk sampleRateInMHz] / $words / $interDec] 
 	dict set clk sampleRateInPs     [ cahar_returnMhxInPs [dict get $clk sampleRateInMHz]    ] 
 	dict set clk fabricClkRateInPs  [ cahar_returnMhxInPs [dict get $clk fabricClkRateInMhz] ] 
 	 
 	return $clk 
 } 
 # Decode the decimation interpolation value 
 proc decIntDecode {sel} {set d {0 1 1 1 2 2 3 4 4 8 5 2 6 2 7 4}; return [dict get $d $sel ]} 
 proc calFabPsFromSamp { samp  decm  word  pllfb pllod pllen dType mMode slices dMode converter } { 
    #set sampPeriodInPs [cahar_returnGhxInPsReal $samp]
    set sampPeriodInPs [cahar_returnGhxInPs $samp] 
# SPECIAL CASE DIVFACTOR: Taken from xGUI helper procs, amended to include DAC variable update external to proc 
    if {$converter == 1} { 
#
      # DAC: if (Interpolating) and (mixerMode== r->IQ or r->IQ or bypassAndIQ) x2 factor else x1
      # Note decm has been decoded at this point, original code did not. This should not affect results as 1==1 (or 0, which is off) 
      # When using IQ data the data is x2 the real 
      if { ($mMode == 0 || $mMode == 1 || ($mMode == 2 && $dType == 1)) && $decm != 1 } { 
        set mult_factor 2 
      } else { 
        set mult_factor 1 
      }
      if {$dMode == 1 || $dMode == 2} {
        set div_factor 2
      } else {
        set div_factor 1
      }
    } else { 
#    ADC: if (dataType == REAL) or (part is 4G) x1 factor else x2
      set div_factor 1
      if {($dType == 0) || ($slices == 2)} { 
        set mult_factor 1 
      } else { 
        set mult_factor 2 
      } 
    } 
# SPECIAL CASE END 
    #set calPeriodInPsReal  [expr $sampPeriodInPs * $word * $decm * $div_factor/ $mult_factor] 
    #set calPeriodInPs      [expr round($calPeriodInPsReal) ]
    set calPeriodInPs  [expr $sampPeriodInPs * $word * $decm * $div_factor/ $mult_factor] 
#    puts "DEBUG_SPECIAL_CASE $calPeriodInPs = $sampPeriodInPs * $word * $decm / $mult_factor   = TYPE==$dType 4G=$is4G" 
    return $calPeriodInPs 
 } 
 proc calRefPsFromSamp { samp  decm  word  pllfb pllod pllid pllen } { 
    #set sampPeriodInPsReal [cahar_returnGhxInPsReal $samp] 
    #set sampPeriodInPs     [expr round($sampPeriodInPsReal) ] 
    set sampPeriodInPs [cahar_returnGhxInPs $samp] 
    if { $pllen == "true"} {
# Should include pllid when model is fixed for R>1.
#       set calPeriodInPsReal  [expr ($sampPeriodInPsReal * $pllfb) / $pllod]
#       set calPeriodInPs      [expr round($calPeriodInPsReal) ] 
#       set calPeriodInPs  [expr ($sampPeriodInPs * $pllfb) / $pllod]
      set calPeriodInPs  [expr ($sampPeriodInPs * $pllfb) / ($pllod * $pllid)] 
#       puts "DEBUGPLL_CASE $calPeriodInPs = $sampPeriodInPs * $pllfb / $pllod " 
       return $calPeriodInPs 
    	} else { 
       return $sampPeriodInPs 
    	} 
 } 
 proc retClkHighPhase { period } { 
	 # add 1 to the high phase if period is odd 
	 return [expr ($period >> 1) + ($period & 0x1)] 
 } 
 proc retClkLowPhase { period } { 
	 # add 1 to the high phase if period is odd 
	 return [expr ($period >> 1)] 
 } 
 # Return a list of the clock details for enabled tiles 
 proc return_enabled_clocks_list {} { 
    set clocks {} 
    for {set t 0} {$t < [::dotd::dget cfg.NUM_DAC_TILES]} {incr t} { 
       for {set s 0} {$s < [::dotd::dget cfg.NUM_DAC_SLICE_PER_TILE]} {incr s} { 
          if {[::dotd::dget ams.dac.t.$t.s.$s.en] && [::dotd::dget ams.dac.t.$t.s.$s.mixer_type] != 3} { 
             dict set clocks "dac_$t" fab [::dotd::dget ams.dac.t.$t.c.axis_aclk_period] 
             dict set clocks "dac_$t" ref [::dotd::dget ams.dac.t.$t.c.refclk_period]
             dict set clocks "dac_$t" fab_freq [::dotd::dget ams.dac.t.$t.c.axis_aclk_freq] 
             dict set clocks "dac_$t" ref_freq [::dotd::dget ams.dac.t.$t.c.refclk_freq]
#
             set samp   [::dotd::dget ams.dac.t.$t.c.samp] 
             set decm   [::dotd::dget ams.dac.t.$t.s.$s.decim]
             set word   [::dotd::dget ams.dac.t.$t.s.$s.Data_Width] 
             set dType  [::dotd::dget ams.dac.t.$t.s.$s.data] 
             set mMode  [::dotd::dget ams.dac.t.$t.s.$s.mixer] 
             set dMode  [::dotd::dget ams.dac.t.$t.s.$s.datapath_mode] 
             set pllfb  [::dotd::dget ams.dac.t.$t.c.fbdiv] 
             set pllod  [::dotd::dget ams.dac.t.$t.c.outdiv] 
             set pllen  [::dotd::dget ams.dac.t.$t.c.pll] 
             set pllid  [::dotd::dget ams.dac.t.$t.c.indiv]
             set slices [::dotd::dget ams.dac.t.$t.c.slices]
#
             dict set clocks "dac_$t" fabPs   [calFabPsFromSamp $samp  $decm  $word  $pllfb $pllod $pllen $dType $mMode $slices $dMode 1] 
             dict set clocks "dac_$t" fabPsLp [ retClkLowPhase  [dict get $clocks "dac_$t" fabPs]] 
             dict set clocks "dac_$t" fabPsHp [ retClkHighPhase [dict get $clocks "dac_$t" fabPs]] 
#
             dict set clocks "dac_$t" refPs   [calRefPsFromSamp $samp  $decm  $word  $pllfb $pllod $pllid $pllen] 
             dict set clocks "dac_$t" refPsLp [ retClkLowPhase  [dict get $clocks "dac_$t" refPs]] 
             dict set clocks "dac_$t" refPsHp [ retClkHighPhase [dict get $clocks "dac_$t" refPs]] 
#
             dict set clocks "dac_$t" samp    [cahar_returnGhxInPs $samp] 
#
          } 
       } 
    } 
    for {set t 0} {$t < [::dotd::dget cfg.NUM_ADC_TILES]} {incr t} { 
       for {set s 0} {$s < [::dotd::dget cfg.NUM_ADC_SLICE_PER_TILE]} {incr s} { 
          if {[::dotd::dget ams.adc.t.$t.s.$s.en] && [::dotd::dget ams.adc.t.$t.s.$s.mixer_type] != 3} { 
             dict set clocks "adc_$t" fab [::dotd::dget ams.adc.t.$t.c.axis_aclk_period] 
             dict set clocks "adc_$t" ref [::dotd::dget ams.adc.t.$t.c.refclk_period]
             dict set clocks "adc_$t" fab_freq [::dotd::dget ams.adc.t.$t.c.axis_aclk_freq] 
             dict set clocks "adc_$t" ref_freq [::dotd::dget ams.adc.t.$t.c.refclk_freq] 
#
             set samp   [::dotd::dget ams.adc.t.$t.c.samp] 
             set decm   [::dotd::dget ams.adc.t.$t.s.$s.decim]
             set word   [::dotd::dget ams.adc.t.$t.s.$s.Data_Width] 
             set dType  [::dotd::dget ams.adc.t.$t.s.$s.data] 
             set mMode  [::dotd::dget ams.adc.t.$t.s.$s.mixer] 
             set pllfb  [::dotd::dget ams.adc.t.$t.c.fbdiv] 
             set pllod  [::dotd::dget ams.adc.t.$t.c.outdiv] 
             set pllen  [::dotd::dget ams.adc.t.$t.c.pll] 
             set pllid  [::dotd::dget ams.adc.t.$t.c.indiv] 
             set slices [::dotd::dget ams.adc.t.$t.c.slices]
#
             dict set clocks "adc_$t" fabPs   [calFabPsFromSamp $samp  $decm  $word  $pllfb $pllod $pllen $dType $mMode $slices 0 0] 
             dict set clocks "adc_$t" fabPsLp [ retClkLowPhase  [dict get $clocks "adc_$t" fabPs]] 
             dict set clocks "adc_$t" fabPsHp [ retClkHighPhase [dict get $clocks "adc_$t" fabPs]] 
#
             dict set clocks "adc_$t" refPs   [calRefPsFromSamp $samp  $decm  $word  $pllfb $pllod $pllid $pllen] 
             dict set clocks "adc_$t" refPsLp [ retClkLowPhase  [dict get $clocks "adc_$t" refPs]] 
             dict set clocks "adc_$t" refPsHp [ retClkHighPhase [dict get $clocks "adc_$t" refPs]] 
#
             dict set clocks "adc_$t" samp    [cahar_returnGhxInPs $samp] 
#
          } 
       } 
    } 
    return $clocks 
 } 
 proc return_enabled_dac_list {} { 
    set enabled "" 
    for {set t 0} {$t < [::dotd::dget cfg.NUM_DAC_TILES]} {incr t} { 
       for {set s 0} {$s < [::dotd::dget cfg.NUM_DAC_SLICE_PER_TILE]} {incr s} { 
          if {[::dotd::dget ams.dac.t.$t.s.$s.en]} { 
             lappend enabled "$t$s" 
          } 
       } 
    } 
    return $enabled 
 } 
 proc return_enabled_adc_list {} { 
    set enabled "" 
    for {set t 0} {$t < [::dotd::dget cfg.NUM_ADC_TILES]} {incr t} { 
       for {set s 0} {$s < [::dotd::dget cfg.NUM_ADC_SLICE_PER_TILE]} {incr s} { 
          if {[::dotd::dget ams.adc.t.$t.s.$s.en]} { 
             lappend enabled "$t$s" 
          } 
       } 
    } 
    return $enabled 
 } 
 #
 # KAG: Update for Multi-Band : 24th May 2018 
 # 
 # The band setting is per tile - so should be the same for all slices 
 # 
 proc return_enabled_data_list { uKey lKey dataListRef anaPortListRef } { 
    upvar 1 $dataListRef dataList 
    upvar 1 $anaPortListRef anaPortList 
    set multi_band_tiles ""
    set slice_incr 1
    set adc_is_4gsps 0
#
    for {set t 0} {$t < [::dotd::dget cfg.NUM_${uKey}_TILES]} {incr t} { 
       set band      [::dotd::dget ams.${lKey}.t.$t.s.0.band]
       set slices    [::dotd::dget ams.${lKey}.t.$t.c.slices]
       if { $slices == 2 && $lKey == "adc" } {
         set slice_incr 2
       } else {
         set slice_incr 1
       }
       set tmp_dataList "" 
       set enabled 0 
#
       for {set s 0} {$s < [::dotd::dget cfg.NUM_${uKey}_SLICE_PER_TILE]} {incr s $slice_incr} {  
          set enable    [::dotd::dget ams.${lKey}.t.$t.s.$s.en]
          # puts "KAG: - second for loop  ${lKey} ($t) ($s) ($enable)"	 
          #  
          # Calculate ports as before: 
          # 
          if {($enable == "true")} { 
             return_enabled_data_list_gen_ports $t $s ${lKey} tmp_dataList anaPortList 
             #puts "KAG: - return_enabled_data_list_gen_ports =   ${lKey} ($t) ($s) (${tmp_dataList}) (${anaPortList})"	 
	       set enabled 1 
	    } 
          #if {($band == 0)}  { 
          #   puts "KAG: Singleband ${lKey} ($t) ($s) $band"	 
	  #} 
       } 
       # per tile 
       # puts "KAG: - tmp_dataList =   ${lKey} ($t) (${tmp_dataList})"	 
       if {($enabled == 1)} { 
          if {($band > 0)}  { 
             lappend multi_band_tiles "$t" 
             #puts "KAG: SET_MULTI-band ${lKey} ${multi_band_tiles} :: $t"  
	    } else { 
            foreach p $tmp_dataList { 
                lappend dataList $p 
	    } 
       #puts "KAG: - dataList =   ${lKey} ($t) (${dataList})"	 
       } 
    } 
 } 
#
    set tmp_dataList ""  

    if {($multi_band_tiles != "")}  { 
       set slice_incr 1 
#
       # 
       # Multi-band dataport list handling... 
       # 
       foreach t $multi_band_tiles { 
          #puts "KAG: MULTI-band ${lKey} ${multi_band_tiles} :: $t"  
          set tmp_dataList "" 
          for {set s 0} {$s < [::dotd::dget cfg.NUM_${uKey}_SLICE_PER_TILE]} {incr s $slice_incr} { 
             set enable_s0    [::dotd::dget ams.${lKey}.t.$t.s.0.en] 
             set enable_s2    [::dotd::dget ams.${lKey}.t.$t.s.2.en] 
             set band         [::dotd::dget ams.${lKey}.t.$t.s.$s.band] 
             set enable       [::dotd::dget ams.${lKey}.t.$t.s.$s.en]
             set slices       [::dotd::dget ams.${lKey}.t.$t.c.slices]
             if { $slices == 2 && $lKey == "adc" } {
               set adc_is_4gsps 1
             } else {
               set adc_is_4gsps 0
             }
             set tmp_anaPortList "" 
             set sb_dataList     ""
             # 
             # Multi-band support - Multi x2(pair 01): 1  
             # 
             if {($band == 1 || $band == 5)}  { 
	          if {($adc_is_4gsps == 0)} { 
	             if {($s == 0) && ($enable_s0 == "true")} {  
                      #puts "KAG: Multiband (Multi x2(pair 01)) - s0:: ${lKey} ($t) ($s) en_0($enable_s0) band($band)" 
                      lappend tmp_dataList "$t$s" 
		     } 
	             if {($s == 1) && ($enable_s0 == "true")} {  
                      #puts "KAG: Multiband (Multi x2(pair 01)) - s1:: ${lKey} ($t) ($s) en_0($enable_s0) band($band)" 
                      lappend tmp_dataList "$t$s" 
		     } 
                     # Ports 2/3 can be used in single-band mode if enabled (note anaPortList set up previously...)
                     #
		     if {($s > 1) && ($enable == "true")} {  
                       return_enabled_data_list_gen_ports $t $s ${lKey} sb_dataList tmp_anaPortList
                       foreach p $sb_dataList { 
                         lappend tmp_dataList $p 
		       }
		     }
	          } else { 
                   if {($enable_s0 == "true")} {  
                      #puts "KAG: Multiband (Multi x2(pair 01)) - 4GSPS:: ${lKey} ($t) ($s) en_0($enable_s0) band($band)" 
                      lappend tmp_dataList "$t$s" 
		     } 
		  } 
	       } 
             # 
             # Multi-band support - Multi x2(pair 23): 2 
             # 
             if {($band == 2)}  {                 
	          if {($s == 2) && ($enable_s2 == "true")} { 
                   #puts "KAG: Multiband (Multi x2(pair 23)) - s2:: ${lKey} ($t) ($s) en_0($enable_s0) en_2($enable_s2) band($band)" 
                   lappend tmp_dataList "$t$s" 
	          } 
	          if {($s == 3) && ($enable_s2 == "true")} { 
                   #puts "KAG: Multiband (Multi x2(pair 23)) - s3:: ${lKey} ($t) ($s) en_0($enable_s0) en_2($enable_s2) band($band)" 
                   lappend tmp_dataList "$t$s" 
	          } 
                  # Ports 0/1 can be used in single-band mode if enabled (note anaPortList set up previously...)
                  #
		  if {($s < 2) && ($enable == "true")} {                  
                    return_enabled_data_list_gen_ports $t $s ${lKey} sb_dataList tmp_anaPortList
                    #puts "KAG: Multiband (Multi x2(pair 23)) - s2:: ${lKey} ($t) ($s) en($enable) en_0($enable_s0) en_2($enable_s2) band($band) - add $sb_dataList" 
                    foreach p $sb_dataList { 
                      lappend tmp_dataList $p 
		    }
		  }
	       } 
             # 
             # Multi-band support - Multi x2(all): 3 
             # 
             if {($band == 3)}  { 
	          if {($s == 0) && ($enable_s0 == "true")} { 
                   #puts "KAG: Multiband (Multi x2(all): 3) - s0:: ${lKey} ($t) ($s) en_0($enable_s0) band($band)" 
                   lappend tmp_dataList "$t$s" 
	          } 
                if {($s == 1) && ($enable_s0 == "true")} { 
                   #puts "KAG: Multiband (Multi x2(all): 3) - s1:: ${lKey} ($t) ($s) en_0($enable_s0) band($band)" 
                   lappend tmp_dataList "$t$s" 
	          }
                if {($s == 2) && ($enable_s2 == "true")} { 
                   #puts "KAG: Multiband (Multi x2(all): 3) - s2:: ${lKey} ($t) ($s) en_2($enable_s2) band($band)" 
                   lappend tmp_dataList "$t$s" 
	          } 
	          if {($s == 3) && ($enable_s2 == "true")} {  
                   #puts "KAG: Multiband (Multi x2(all): 3) - s3:: ${lKey} ($t) ($s) en_2($enable_s2) band($band)" 
                   lappend tmp_dataList "$t$s" 
	          } 
	       } 
             # 
             # Multi-band support - Multi x4: 4  
             # 
             if {($band == 4)}  { 
	          if {($s == 0) && ($enable_s0 == "true")} { 
                   #puts "KAG: Multiband (Multi x4: 4) - s0:: ${lKey} ($t) ($s) en_0($enable_s0) band($band)" 
                   lappend tmp_dataList "$t$s" 
	          } 
	          if {($s > 0) && ($enable_s0 == "true")} { 
                   #puts "KAG: Multiband (Multi x4: 4) - s>0:: ${lKey} ($t) ($s) en_0($enable_s0) band($band)" 
                   lappend tmp_dataList "$t$s" 
	          } 
	       }
          } 
          foreach p $tmp_dataList { 
             lappend dataList $p 
          } 
       } 
    } 
 } 
 # 
 # KAG: Update for Multi-Band : 24th May 2018 
 # 
 proc return_enabled_data_list_gen_ports { t s lKey dataListRef anaPortListRef } {  
    upvar 1 $dataListRef dataList  
    upvar 1 $anaPortListRef anaPortList  
    set dataOut    [::dotd::dget ams.${lKey}.t.${t}.s.${s}.data]  
    set mixer      [::dotd::dget ams.${lKey}.t.${t}.s.${s}.mixer]
    set mixer_type [::dotd::dget ams.${lKey}.t.${t}.s.${s}.mixer_type]
    set slices     [::dotd::dget ams.${lKey}.t.${t}.c.slices]
    set adc_is_4gsps 0
    if { $slices == 2 && $lKey == "adc"} {
      set adc_is_4gsps 1
    } else {
      set adc_is_4gsps 0
    }
 
    #puts "KAG: gen_ports ${lKey} ($t) ($s): dataout: ($dataOut): mixer ($mixer)" 
  
    # is output data real or IQ   
    if { $dataOut == 0} {   
       ## REAL data output
       if {$lKey == "dac"} {
         if {$mixer_type != 3} {
           lappend dataList "$t$s"
         }
       } else {
         if {$s == 0 || $s == 2 || $slices == 4} {
           if {$mixer_type != 3} {
             lappend dataList "$t$s"
           }
         }
       }
       if { $adc_is_4gsps } { 
          lappend anaPortList "${t}_$s[expr $s + 1]" 
       } else { 
          lappend anaPortList "$t$s" 
       } 
    } else { 
       if { $mixer == 0 } { 
          # Real -> IQ
          if {$mixer_type != 3} {
            lappend dataList "$t$s"
          }
          if { $adc_is_4gsps } {
             if {$mixer_type != 3} {
               lappend dataList "$t[expr $s + 1]"
             }
             lappend anaPortList "${t}_$s[expr $s + 1]" 
	    } else { 
             lappend anaPortList "$t$s" 
	    } 
       } else { 
	    if { $mixer == 1 } { 
             # IQ -> IQ 
	       if { $adc_is_4gsps } { 
	          if { ($s == 0) } { 
                   # Only enable lower data interface 
                   lappend dataList "$t$s" 
                   lappend dataList "$t[expr $s + 1]" 
		  } 
                lappend anaPortList "${t}_$s[expr $s + 1]" 
	       } else { 
                   if {$mixer_type != 3} {
                     lappend dataList "$t$s"
                   }
                lappend anaPortList "${t}$s" 
	       } 
	    } else { 
	       if { $mixer == 2 } { 
                # Bypass, or "real"
                if {$mixer_type != 3} {
                  lappend dataList "$t$s"
                }
                if { $adc_is_4gsps } { 
                   lappend anaPortList "${t}_$s[expr $s + 1]" 
		  } else { 
                   lappend anaPortList "$t$s" 
		  } 
	       } else { 
                puts "ERROR in return_enabled_data_list invalid settings" 
	       } 
	    } 
       }  
    } 
 }
 proc return_enabled_adc_tb_slices { uKey lKey tbSliceListRef } {
   upvar 1 $tbSliceListRef tbSliceList
   for {set t 0} {$t < [::dotd::dget cfg.NUM_${uKey}_TILES]} {incr t} {
     set band      [::dotd::dget ams.${lKey}.t.$t.s.0.band]
     set enabled 0
     set adc_is_4gsps 0
     for {set s 0} {$s < [::dotd::dget cfg.NUM_${uKey}_SLICE_PER_TILE]} {incr s 1} {
       set mixer     [::dotd::dget ams.${lKey}.t.${t}.s.${s}.mixer]
       set enable    [::dotd::dget ams.${lKey}.t.${t}.s.${s}.en]
       set slices    [::dotd::dget ams.${lKey}.t.${t}.c.slices]
       if { $slices == 2 && $lKey == "adc"} {
         set adc_is_4gsps 1
       } else {
         set adc_is_4gsps 0
       }
       if {$enable == "true"} {
         if {$adc_is_4gsps == 0} {
           # 2GSPS
           if {$s < 2} {
             if {$band == 0 || $band == 2} {
               lappend tbSliceList "${t}_${s}"
             } elseif {$band == 1 || $band == 3} {
               lappend tbSliceList "${t}_${s}"
               if {$mixer != 1} {
                 lappend tbSliceList "${t}_[expr {${s}+1}]"
               }
             } else {
               lappend tbSliceList "${t}_${s}"
               if {$mixer != 1} {
                 lappend tbSliceList "${t}_[expr {${s}+1}]"
               }
               lappend tbSliceList "${t}_[expr {${s}+2}]"
               if {$mixer != 1} {
                 lappend tbSliceList "${t}_[expr {${s}+3}]"
               }
             }
           } else {
             if {$band == 0 || $band == 1 || $band == 4} {
               lappend tbSliceList "${t}_${s}"
             } else {
               lappend tbSliceList "${t}_${s}"
               if {$mixer != 1} {
                 lappend tbSliceList "${t}_[expr {${s}+1}]"
               }
             }
           }
         } else {
           # 4GSPS
           if {$s == 0} {
             if {$band == 0 || $band == 2} {
               lappend tbSliceList "${t}_${s}"
             } else {
               lappend tbSliceList "${t}_${s}"
               if {$mixer != 1} {
                 lappend tbSliceList "${t}_[expr {${s}+2}]"
               }
             }
           } elseif {$s == 2} {
             lappend tbSliceList "${t}_${s}"
           }
         }
       }
     }
   }
 }
 proc return_enabled_adcData_list { adc_is_4gsps } { 
    set anaPortList "" 
    set dataPortList "" 
    return_enabled_data_list ADC adc dataPortList anaPortList 
    return $dataPortList 
 } 
 proc return_enabled_dacData_list { } { 
    set anaPortList "" 
    set dataPortList "" 
    return_enabled_data_list DAC dac dataPortList dataList 
    return $dataPortList 
 } 
 proc return_enabled_adcAnaPort_list { adc_is_4gsps } { 
    set anaPortList "" 
    set dataPortList "" 
    return_enabled_data_list ADC adc dataPortList anaPortList 
    return $anaPortList 
 } 
 proc return_enabled_dacAnaPort_list { } { 
    set anaPortList "" 
    set dataPortList "" 
    return_enabled_data_list DAC dac dataPortList anaPortList 
    return $anaPortList 
 }
 proc return_enabled_adcTBSlice_list { adc_is_4gsps } {
    set tbSliceList ""
    return_enabled_adc_tb_slices ADC adc tbSliceList
    return $tbSliceList
 }
 proc return_enabled_dac_tile_list {} { 
    set enabled "" 
    for {set t 0} {$t < [::dotd::dget cfg.NUM_DAC_TILES]} {incr t} { 
       set count 0 
       for {set s 0} {$s < [::dotd::dget cfg.NUM_DAC_SLICE_PER_TILE]} {incr s} { 
          if {[::dotd::dget ams.dac.t.$t.s.$s.en]} { 
             incr count 
          } 
       } 
       if { $count != 0 } { 
          lappend enabled "$t" 
       } 
    } 
    return $enabled 
 } 
 proc return_enabled_adc_tile_list {} { 
    set enabled "" 
    for {set t 0} {$t < [::dotd::dget cfg.NUM_ADC_TILES]} {incr t} { 
       set count 0 
       for {set s 0} {$s < [::dotd::dget cfg.NUM_ADC_SLICE_PER_TILE]} {incr s} { 
          if {[::dotd::dget ams.adc.t.$t.s.$s.en]} { 
             incr count 
          } 
       } 
       if { $count != 0 } { 
          lappend enabled "$t" 
       } 
    } 
    return $enabled 
 } 
 proc return_enabled_adc_dict_with_data_width { adc_4gsps } { 
    # Override for CUA2 May change in future 
    set adc_4gsps 0 
    set enabled {} 
    if {$adc_4gsps == 0} { 
       set incSliceVal 1 
       set dataWidth   127 
    } else { 
       set incSliceVal 2 
       set dataWidth   255 
    } 
    for {set t 0} {$t < [::dotd::dget cfg.NUM_ADC_TILES]} {incr t} { 
       for {set s 0} {$s < [::dotd::dget cfg.NUM_ADC_SLICE_PER_TILE]} {incr s $incSliceVal} { 
          if {[::dotd::dget ams.adc.t.$t.s.$s.en]} { 
             if {$adc_4gsps == 0} { 
                set sNo $s 
             } else { 
                set sNo [expr $s >> 1] 
             } 
             dict set enabled "$t$sNo" $dataWidth 
          } 
       } 
    } 
    return $enabled 
 } 
