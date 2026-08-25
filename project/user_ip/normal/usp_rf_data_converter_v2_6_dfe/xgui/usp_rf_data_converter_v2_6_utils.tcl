namespace eval usp_rf_data_converter_v2_6_utils {

  # Version 2.0 Upgrade
  proc upgrade_from_usp_rf_data_converter_v2_0 {xciValues} {
    namespace import ::xcoUpgradeLib::*
    namespace import ::ipxit::*
    upvar $xciValues valueArray
    removeParameter ADC0_Outdiv valueArray
    removeParameter ADC1_Outdiv valueArray
    removeParameter ADC2_Outdiv valueArray
    removeParameter ADC3_Outdiv valueArray
    removeParameter DAC0_Outdiv valueArray
    removeParameter DAC1_Outdiv valueArray
    removeParameter DAC2_Outdiv valueArray
    removeParameter DAC3_Outdiv valueArray
    removeParameter DAC1_Output_Current valueArray
    removeParameter DAC2_Output_Current valueArray
    removeParameter SYSREF_Master valueArray
    for {set tile  0} {$tile < 4} {incr tile} {
      for {set slice  0} {$slice < 4} {incr slice} {
        removeParameter DAC_Adder${tile}${slice}_Enable valueArray
        removeParameter DAC_Fifo${tile}${slice}_Enable valueArray

        removeParameter ADC_Fifo${tile}${slice}_Enable valueArray
        addParameter ADC_Bypass_BG_Cal${tile}${slice} false valueArray
      }
    }
    removeParameter mDAC_Adder00_Enable valueArray
    removeParameter mDAC_Adder01_Enable valueArray
    removeParameter mDAC_Adder02_Enable valueArray
    removeParameter mDAC_Adder03_Enable valueArray
    removeParameter mDAC_Fifo00_Enable valueArray
    removeParameter mDAC_Fifo01_Enable valueArray
    removeParameter mDAC_Fifo02_Enable valueArray
    removeParameter mDAC_Fifo03_Enable valueArray

    removeParameter mADC_Fifo00_Enable valueArray
    removeParameter mADC_Fifo01_Enable valueArray
    removeParameter mADC_Fifo02_Enable valueArray
    removeParameter mADC_Fifo03_Enable valueArray
    addParameter mADC_Bypass_BG_Cal00 false valueArray
    addParameter mADC_Bypass_BG_Cal01 false valueArray
    addParameter mADC_Bypass_BG_Cal02 false valueArray
    addParameter mADC_Bypass_BG_Cal03 false valueArray

    set is4G  [getModelParameter c_high_speed_adc valueArray]
    if {$is4G} {
      addParameter C_ADC0_Slices 2 valueArray
      addParameter C_ADC1_Slices 2 valueArray
      addParameter C_ADC2_Slices 2 valueArray
      addParameter C_ADC3_Slices 2 valueArray

      addParameter C_DAC0_Slices 4 valueArray
      addParameter C_DAC1_Slices 4 valueArray
      addParameter C_DAC2_Slices 0 valueArray
      addParameter C_DAC3_Slices 0 valueArray
    } else {
      addParameter C_ADC0_Slices 4 valueArray
      addParameter C_ADC1_Slices 4 valueArray
      addParameter C_ADC2_Slices 4 valueArray
      addParameter C_ADC3_Slices 4 valueArray

      addParameter C_DAC0_Slices 4 valueArray
      addParameter C_DAC1_Slices 4 valueArray
      addParameter C_DAC2_Slices 4 valueArray
      addParameter C_DAC3_Slices 4 valueArray
    }
    
    setParameter disable_bg_cal_en 1 valueArray
    
    # For the disabled slices I need to change the default value of Mixer Type to off
    for {set tile  0} {$tile < 4} {incr tile} {
      for {set slice  0} {$slice < 4} {incr slice} {
        set adcSliceEn [getParameter ADC_Slice${tile}${slice}_Enable valueArray]
        set dacSliceEn [getParameter DAC_Slice${tile}${slice}_Enable valueArray]
        if {!($adcSliceEn)} {
          setParameter ADC_Mixer_Type${tile}${slice} 3 valueArray
          setParameter ADC_Data_Type${tile}${slice} 0 valueArray
        }
        if {!($dacSliceEn)} {
          setParameter DAC_Mixer_Type${tile}${slice} 3 valueArray
        }
      }
    }
    # Do the same for the simple set-up tab
    for {set slice  0} {$slice < 4} {incr slice} {
      set adcSliceEn [getParameter mADC_Slice0${slice}_Enable valueArray]
      set dacSliceEn [getParameter mDAC_Slice0${slice}_Enable valueArray]
       if {!($adcSliceEn)} {
         setParameter mADC_Mixer_Type0${slice} 3 valueArray
       }
       if {!($dacSliceEn)} {
         setParameter mDAC_Mixer_Type0${slice} 3 valueArray
       }
    }

    # Upgrade value of Mixer type when 0 or 2 are IQ->IQ
    for {set tile  0} {$tile < 4} {incr tile} {
      for {set slice  0} {$slice < 4} {incr slice} {
      set slice1 [expr {$slice + 1}]
        set dacMixerMode [getParameter DAC_Mixer_Mode${tile}${slice} valueArray]
        if {$dacMixerMode == 1} {
          setParameter DAC_Mixer_Type${tile}${slice1} 3 valueArray
          setParameter DAC_NCO_Freq${tile}${slice1} 0 valueArray
        }
        set slice [expr {$slice + 1}]
      }
    }
  # Do the same for the simple set-up tab
    for {set slice  0} {$slice < 4} {incr slice} {
    set slice1 [expr {$slice + 1}]
      set dacMixerMode [getParameter mDAC_Mixer_Mode0${slice} valueArray]
      if {$dacMixerMode == 1} {
        setParameter mDAC_Mixer_Type0${slice1} 3 valueArray
        setParameter mDAC_NCO_Freq0${slice1} 0 valueArray
      }
      set slice [expr {$slice + 1}]
    }

    # Upgrade new DAC interpolation values
    for {set tile  0} {$tile < 4} {incr tile} {
      for {set slice  0} {$slice < 4} {incr slice} {
        set interpolation [getParameter DAC_Interpolation_Mode${tile}${slice} valueArray]
        if {$interpolation == 3} {
          setParameter DAC_Interpolation_Mode${tile}${slice} 4 valueArray
        } elseif {$interpolation == 4} {
          setParameter DAC_Interpolation_Mode${tile}${slice} 8 valueArray
        }
      }
    }
  # Do the same for the simple set-up tab
    for {set slice  0} {$slice < 4} {incr slice} {
      set interpolation [getParameter mDAC_Interpolation_Mode0${slice} valueArray]
      if {$interpolation == 3} {
        setParameter mDAC_Interpolation_Mode0${slice} 4 valueArray
      } elseif {$interpolation == 4} {
        setParameter mDAC_Interpolation_Mode0${slice} 8 valueArray
      }
    }

    set is4G  [getModelParameter c_high_speed_adc valueArray]
    for {set tile  0} {$tile < 4} {incr tile} {
      for {set slice  0} {$slice < 4} {incr slice} {
      set adcSliceEn [getParameter ADC_Slice${tile}${slice}_Enable valueArray]
      if {$adcSliceEn} {
          if {$is4G} {
            set slice1 [expr {$slice + 2}]
            set slice2 [expr {$slice + 3}]
          } else {
            set slice1 [expr {$slice + 1}]
          }
          set adcMixerMode [getParameter ADC_Mixer_Mode${tile}${slice} valueArray]
          set adcMixerType [getParameter ADC_Mixer_Type${tile}${slice} valueArray]
          if {$adcMixerMode == 1} {
            setParameter ADC_NCO_Freq${tile}${slice1} 0 valueArray
            setParameter ADC_Mixer_Type${tile}${slice1} 3 valueArray
            if {$is4G} {
              setParameter ADC_Mixer_Type${tile}${slice2} 3 valueArray
              setParameter ADC_NCO_Freq${tile}${slice2} 0 valueArray
            }
          }
          if {$is4G} {
            set slice 3
          } else {
            set slice [expr {$slice + 1}]
          }
      }
      }
    }
  # Do the same for the simple set-up tab
    for {set slice  0} {$slice < 4} {incr slice} {
    set adcSliceEn [getParameter mADC_Slice0${slice}_Enable valueArray]
    if {$adcSliceEn} {
        if {$is4G} {
          set slice1 [expr {$slice + 2}]
          set slice2 [expr {$slice + 3}]
        } else {
          set slice1 [expr {$slice + 1}]
        }
        set adcMixerMode [getParameter mADC_Mixer_Mode0${slice} valueArray]
        set adcMixerType [getParameter mADC_Mixer_Type0${slice} valueArray]

        if {$adcMixerMode == 1} {
          setParameter mADC_NCO_Freq0${slice1} 0 valueArray
          setParameter mADC_Mixer_Type0${slice1} 3 valueArray
          if {$is4G} {
            setParameter mADC_Mixer_Type0${slice2} 3 valueArray
            setParameter mADC_NCO_Freq0${slice2} 0 valueArray
          }
        }
        if {$is4G} {
          set slice 3
        } else {
          set slice [expr {$slice + 1}]
        }
    }
    }

    for {set tile  0} {$tile < 4} {incr tile} {
      for {set slice  0} {$slice < 4} {incr slice} {
        set decimation [getParameter ADC_Decimation_Mode${tile}${slice} valueArray]
        if {$decimation == 3} {
          setParameter ADC_Decimation_Mode${tile}${slice} 4 valueArray
        } elseif {$decimation == 4} {
          setParameter ADC_Decimation_Mode${tile}${slice} 8 valueArray
        }
      }
    }
  # Do the same for the simple set-up tab
    for {set slice  0} {$slice < 4} {incr slice} {
      set decimation [getParameter mADC_Decimation_Mode0${slice} valueArray]
      if {$decimation == 3} {
        setParameter mADC_Decimation_Mode0${slice} 4 valueArray
      } elseif {$decimation == 4} {
        setParameter mADC_Decimation_Mode0${slice} 8 valueArray
      }
    }

    namespace forget ::xcoUpgradeLib::*
  }

  proc warning_for_upgrade_from_usp_rf_data_converter_v2_0 {} {
    return "Version 2.5 is a minor revision.\n"
  }

  # Version 2.1 Upgrade
  proc upgrade_from_usp_rf_data_converter_v2_1 {xciValues} {
    namespace import ::xcoUpgradeLib::*
    namespace import ::ipxit::*
    upvar $xciValues valueArray
    removeParameter ADC0_Outdiv valueArray
    removeParameter ADC1_Outdiv valueArray
    removeParameter ADC2_Outdiv valueArray
    removeParameter ADC3_Outdiv valueArray
    removeParameter DAC0_Outdiv valueArray
    removeParameter DAC1_Outdiv valueArray
    removeParameter DAC2_Outdiv valueArray
    removeParameter DAC3_Outdiv valueArray
    removeParameter ADC_LM00 valueArray
    removeParameter ADC_LM01 valueArray
    removeParameter ADC_LM02 valueArray
    removeParameter ADC_LM03 valueArray
    removeParameter ADC_LM10 valueArray
    removeParameter ADC_LM11 valueArray
    removeParameter ADC_LM12 valueArray
    removeParameter ADC_LM13 valueArray
    removeParameter ADC_LM20 valueArray
    removeParameter ADC_LM21 valueArray
    removeParameter ADC_LM22 valueArray
    removeParameter ADC_LM23 valueArray
    removeParameter ADC_LM30 valueArray
    removeParameter ADC_LM31 valueArray
    removeParameter ADC_LM32 valueArray
    removeParameter ADC_LM33 valueArray
    removeParameter DAC_LM00 valueArray
    removeParameter DAC_LM01 valueArray
    removeParameter DAC_LM02 valueArray
    removeParameter DAC_LM03 valueArray
    removeParameter DAC_LM10 valueArray
    removeParameter DAC_LM11 valueArray
    removeParameter DAC_LM12 valueArray
    removeParameter DAC_LM13 valueArray
    removeParameter DAC_LM20 valueArray
    removeParameter DAC_LM21 valueArray
    removeParameter DAC_LM22 valueArray
    removeParameter DAC_LM23 valueArray
    removeParameter DAC_LM30 valueArray
    removeParameter DAC_LM31 valueArray
    removeParameter DAC_LM32 valueArray
    removeParameter DAC_LM33 valueArray
    removeParameter mADC_LM00 valueArray
    removeParameter mADC_LM01 valueArray
    removeParameter mADC_LM02 valueArray
    removeParameter mADC_LM03 valueArray
    removeParameter mDAC_LM00 valueArray
    removeParameter mDAC_LM01 valueArray
    removeParameter mDAC_LM02 valueArray
    removeParameter mDAC_LM03 valueArray
    removeParameter DAC1_Output_Current valueArray
    removeParameter DAC2_Output_Current valueArray
    removeParameter SYSREF_Master valueArray
    for {set tile  0} {$tile < 4} {incr tile} {
      for {set slice  0} {$slice < 4} {incr slice} {
        removeParameter DAC_Adder${tile}${slice}_Enable valueArray
        removeParameter DAC_Fifo${tile}${slice}_Enable valueArray

        removeParameter ADC_Fifo${tile}${slice}_Enable valueArray
        addParameter ADC_Bypass_BG_Cal${tile}${slice} false valueArray
      }
    }
    removeParameter mDAC_Adder00_Enable valueArray
    removeParameter mDAC_Adder01_Enable valueArray
    removeParameter mDAC_Adder02_Enable valueArray
    removeParameter mDAC_Adder03_Enable valueArray
    removeParameter mDAC_Fifo00_Enable valueArray
    removeParameter mDAC_Fifo01_Enable valueArray
    removeParameter mDAC_Fifo02_Enable valueArray
    removeParameter mDAC_Fifo03_Enable valueArray

    removeParameter mADC_Fifo00_Enable valueArray
    removeParameter mADC_Fifo01_Enable valueArray
    removeParameter mADC_Fifo02_Enable valueArray
    removeParameter mADC_Fifo03_Enable valueArray
    addParameter mADC_Bypass_BG_Cal00 false valueArray
    addParameter mADC_Bypass_BG_Cal01 false valueArray
    addParameter mADC_Bypass_BG_Cal02 false valueArray
    addParameter mADC_Bypass_BG_Cal03 false valueArray

    set is4G  [getModelParameter c_high_speed_adc valueArray]
    if {$is4G} {
      addParameter C_ADC0_Slices 2 valueArray
      addParameter C_ADC1_Slices 2 valueArray
      addParameter C_ADC2_Slices 2 valueArray
      addParameter C_ADC3_Slices 2 valueArray

      addParameter C_DAC0_Slices 4 valueArray
      addParameter C_DAC1_Slices 4 valueArray
      addParameter C_DAC2_Slices 0 valueArray
      addParameter C_DAC3_Slices 0 valueArray
    } else {
      addParameter C_ADC0_Slices 4 valueArray
      addParameter C_ADC1_Slices 4 valueArray
      addParameter C_ADC2_Slices 4 valueArray
      addParameter C_ADC3_Slices 4 valueArray

      addParameter C_DAC0_Slices 4 valueArray
      addParameter C_DAC1_Slices 4 valueArray
      addParameter C_DAC2_Slices 4 valueArray
      addParameter C_DAC3_Slices 4 valueArray
    }
    
    setParameter disable_bg_cal_en 1 valueArray
    
    for {set tile  0} {$tile < 4} {incr tile} {
      for {set slice  0} {$slice < 4} {incr slice} {
        if {$is4G} {
          set slice1 [expr {$slice + 2}]
          set slice2 [expr {$slice + 3}]
        } else {
          set slice1 [expr {$slice + 1}]
        }
        set adcMixerMode [getParameter ADC_Mixer_Mode${tile}${slice} valueArray]
        set adcMixerType [getParameter ADC_Mixer_Type${tile}${slice} valueArray]
        # Setting Bypass to Off for IQ->IQ
        if {$adcMixerMode == 1 && $adcMixerType == 0} {
          setParameter ADC_Mixer_Type${tile}${slice1} 3 valueArray
          if {$is4G} {
            setParameter ADC_Mixer_Type${tile}${slice2} 3 valueArray
          }
        }
        if {$is4G} {
          set slice 3
        } else {
          set slice [expr {$slice + 1}]
        }
      }
    }

    # Do the same for simple set up
    for {set slice  0} {$slice < 4} {incr slice} {
      if {$is4G} {
        set slice1 [expr {$slice + 2}]
        set slice2 [expr {$slice + 3}]
      } else {
        set slice1 [expr {$slice + 1}]
      }
      set adcMixerMode [getParameter mADC_Mixer_Mode0${slice} valueArray]
      set adcMixerType [getParameter mADC_Mixer_Type0${slice} valueArray]
      # Setting Bypass to Off for IQ->IQ
      if {$adcMixerMode == 1 && $adcMixerType == 0} {
        setParameter mADC_Mixer_Type0${slice1} 3 valueArray
        if {$is4G} {
          setParameter mADC_Mixer_Type0${slice2} 3 valueArray
        }
      }
      if {$is4G} {
        set slice 3
      } else {
        set slice [expr {$slice + 1}]
      }
    }

    set ip_type  [getModelParameter c_ip_type valueArray]
    if {$ip_type > 1} {
      if {[getParameter Converter_Setup valueArray] == 0} {
        set dac0_en [getParameter DAC228_En valueArray]
        set dac1_en [getParameter DAC229_En valueArray]
        set dac2_en [getParameter DAC230_En valueArray]
        set dac3_en [getParameter DAC231_En valueArray]
        if {$dac0_en} {
          set outclk [getParameter DAC0_Outclk_Freq valueArray]
          setParameter mDAC_Outclk_Freq $outclk valueArray
          set refclk [getParameter DAC0_Refclk_Freq valueArray]
          setParameter mDAC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter DAC0_PLL_Enable valueArray]
          setParameter mDAC_PLL_Enable $pll_en valueArray
          set samp [getParameter DAC0_Sampling_Rate valueArray]
          setParameter mDAC_Sampling_Rate $samp valueArray
          set div [getParameter DAC0_Refclk_Div valueArray]
          setParameter mDAC_Refclk_Div $div valueArray
        } elseif {$dac1_en} {
          set outclk [getParameter DAC1_Outclk_Freq valueArray]
          setParameter mDAC_Outclk_Freq $outclk valueArray
          set refclk [getParameter DAC1_Refclk_Freq valueArray]
          setParameter mDAC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter DAC1_PLL_Enable valueArray]
          setParameter mDAC_PLL_Enable $pll_en valueArray
          set samp [getParameter DAC1_Sampling_Rate valueArray]
          setParameter mDAC_Sampling_Rate $samp valueArray
          set div [getParameter DAC1_Refclk_Div valueArray]
          setParameter mDAC_Refclk_Div $div valueArray
        } elseif {$dac2_en} {
          set outclk [getParameter DAC2_Outclk_Freq valueArray]
          setParameter mDAC_Outclk_Freq $outclk valueArray
          set refclk [getParameter DAC2_Refclk_Freq valueArray]
          setParameter mDAC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter DAC2_PLL_Enable valueArray]
          setParameter mDAC_PLL_Enable $pll_en valueArray
          set samp [getParameter DAC2_Sampling_Rate valueArray]
          setParameter mDAC_Sampling_Rate $samp valueArray
          set div [getParameter DAC2_Refclk_Div valueArray]
          setParameter mDAC_Refclk_Div $div valueArray
        } elseif {$dac3_en} {
          set outclk [getParameter DAC3_Outclk_Freq valueArray]
          setParameter mDAC_Outclk_Freq $outclk valueArray
          set refclk [getParameter DAC3_Refclk_Freq valueArray]
          setParameter mDAC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter DAC3_PLL_Enable valueArray]
          setParameter mDAC_PLL_Enable $pll_en valueArray
          set samp [getParameter DAC3_Sampling_Rate valueArray]
          setParameter mDAC_Sampling_Rate $samp valueArray
          set div [getParameter DAC3_Refclk_Div valueArray]
          setParameter mDAC_Refclk_Div $div valueArray
        }
        set adc0_en [getParameter ADC224_En valueArray]
        set adc1_en [getParameter ADC225_En valueArray]
        set adc2_en [getParameter ADC226_En valueArray]
        set adc3_en [getParameter ADC227_En valueArray]
        if {$adc0_en} {
          set outclk [getParameter ADC0_Outclk_Freq valueArray]
          setParameter mADC_Outclk_Freq $outclk valueArray
          set refclk [getParameter ADC0_Refclk_Freq valueArray]
          setParameter mADC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter ADC0_PLL_Enable valueArray]
          setParameter mADC_PLL_Enable $pll_en valueArray
          set samp [getParameter ADC0_Sampling_Rate valueArray]
          setParameter mADC_Sampling_Rate $samp valueArray
          set div [getParameter ADC0_Refclk_Div valueArray]
          setParameter mADC_Refclk_Div $div valueArray
        } elseif {$adc1_en} {
          set outclk [getParameter ADC1_Outclk_Freq valueArray]
          setParameter mADC_Outclk_Freq $outclk valueArray
          set refclk [getParameter ADC1_Refclk_Freq valueArray]
          setParameter mADC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter ADC1_PLL_Enable valueArray]
          setParameter mADC_PLL_Enable $pll_en valueArray
          set samp [getParameter ADC1_Sampling_Rate valueArray]
          setParameter mADC_Sampling_Rate $samp valueArray
          set div [getParameter ADC1_Refclk_Div valueArray]
          setParameter mADC_Refclk_Div $div valueArray
        } elseif {$adc2_en} {
          set outclk [getParameter ADC2_Outclk_Freq valueArray]
          setParameter mADC_Outclk_Freq $outclk valueArray
          set refclk [getParameter ADC2_Refclk_Freq valueArray]
          setParameter mADC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter ADC2_PLL_Enable valueArray]
          setParameter mADC_PLL_Enable $pll_en valueArray
          set samp [getParameter ADC2_Sampling_Rate valueArray]
          setParameter mADC_Sampling_Rate $samp valueArray
          set div [getParameter ADC2_Refclk_Div valueArray]
          setParameter mADC_Refclk_Div $div valueArray
        } elseif {$adc3_en} {
          set outclk [getParameter ADC3_Outclk_Freq valueArray]
          setParameter mADC_Outclk_Freq $outclk valueArray
          set refclk [getParameter ADC3_Refclk_Freq valueArray]
          setParameter mADC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter ADC3_PLL_Enable valueArray]
          setParameter mADC_PLL_Enable $pll_en valueArray
          set samp [getParameter ADC3_Sampling_Rate valueArray]
          setParameter mADC_Sampling_Rate $samp valueArray
          set div [getParameter ADC3_Refclk_Div valueArray]
          setParameter mADC_Refclk_Div $div valueArray
        }
      }
      
      set warning_message 0
      for {set tile  0} {$tile < 4} {incr tile} {
        set adcPLL  [getParameter ADC${tile}_PLL_Enable valueArray]
        set adcSrc  [getParameter ADC${tile}_Clock_Source valueArray]
        set adcDist [getParameter ADC${tile}_Clock_Dist valueArray]
        if {!$adcPLL} {
          if {$adcSrc != 1 && $adcSrc != 2 && $adcSrc != 5 && $adcSrc != 6 && $adcSrc != $tile} {
            setParameter ADC${tile}_Clock_Source $tile valueArray
            setParameter ADC${tile}_Clock_Dist 0 valueArray
            set warning_message 1
          }
          if {($tile == 0 || $tile == 3) && $adcDist != 0} {
            setParameter ADC${tile}_Clock_Dist 0 valueArray
            set warning_message 1
          }
        } else {
          if {($tile == 0 || $tile == 3) && $adcDist == 2} {
            setParameter ADC${tile}_Clock_Dist 0 valueArray
            set warning_message 1
          }
        }
      }
      set dac0Slices [getModelParameter c_dac0_slices valueArray]
      for {set tile  0} {$tile < 4} {incr tile} {
        set dacEn     [getParameter DAC${tile}_Enable valueArray]
        set dacPLL    [getParameter DAC${tile}_PLL_Enable valueArray]
        set dacSrc    [getParameter DAC${tile}_Clock_Source valueArray]
        set dacDist   [getParameter DAC${tile}_Clock_Dist valueArray]
        if {$dac0Slices == 4} {
          if {!$dacPLL} {
            if {$dacSrc != 5 && $dacSrc != 6 && $dacSrc != [expr {$tile + 4}]} {
              setParameter DAC${tile}_Clock_Source [expr {$tile + 4}] valueArray
              setParameter DAC${tile}_Clock_Dist 0 valueArray
              set warning_message 1
            }
            if {($tile == 0 || $tile == 3) && $dacDist != 0} {
              setParameter DAC${tile}_Clock_Dist 0 valueArray
              set warning_message 1
            }
          } else {
            if {($tile == 0 || $tile == 3) && $dacDist == 2} {
              setParameter DAC${tile}_Clock_Dist 0 valueArray
              set warning_message 1
            }
          }
        } else {
          if {!$dacPLL} {
            if {$tile == 1 && $dacEn == 1 && $dacSrc != [expr {$tile + 5}]} {
              send_msg CRITICAL_WARNING 3 "Chosen clock configuration is not supported. If driving in clock from tile 228 Internal PLL must be used, or source full rate clock from tile 230"
            }
            if {$tile == 2 && $dacEn == 1 && $dacSrc != [expr {$tile + 4}]} {
              setParameter DAC${tile}_Clock_Source [expr {$tile + 4}] valueArray
              set warning_message 1
            }
            if {$tile == 3 && $dacEn == 1 && $dacSrc != [expr {$tile + 3}]} {
              set srcDist1    [getParameter DAC0_Clock_Dist valueArray]
              set srcPLL1     [getParameter DAC0_PLL_Enable valueArray]
              setParameter DAC${tile}_Clock_Source [expr {$tile + 3}] valueArray
              setParameter DAC2_Clock_Dist $srcDist1 valueArray
              setParameter DAC2_PLL_Enable $srcPLL1 valueArray
              set warning_message 1
            }
          }
        }
      }
      if {$warning_message != 0} {
        send_msg CRITICAL_WARNING 4 "Previous clock configuration is not supported. Please review selection in System Clocking tab"
      }
    }
    
    namespace forget ::xcoUpgradeLib::*
  }

  proc warning_for_upgrade_from_usp_rf_data_converter_v2_1 {} {
    return "Version 2.5 is a minor revision.\n"
  }
  
  # Version 2.2 Upgrade
  proc upgrade_from_usp_rf_data_converter_v2_2 {xciValues} {
    namespace import ::xcoUpgradeLib::*
    namespace import ::ipxit::*
    upvar $xciValues valueArray

    set ip_type  [getModelParameter c_ip_type valueArray]
    if {$ip_type > 1} {
      if {[getParameter Converter_Setup valueArray] == 0} {
        set dac0_en [getParameter DAC228_En valueArray]
        set dac1_en [getParameter DAC229_En valueArray]
        set dac2_en [getParameter DAC230_En valueArray]
        set dac3_en [getParameter DAC231_En valueArray]
        if {$dac0_en} {
          set outclk [getParameter DAC0_Outclk_Freq valueArray]
          setParameter mDAC_Outclk_Freq $outclk valueArray
          set refclk [getParameter DAC0_Refclk_Freq valueArray]
          setParameter mDAC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter DAC0_PLL_Enable valueArray]
          setParameter mDAC_PLL_Enable $pll_en valueArray
          set samp [getParameter DAC0_Sampling_Rate valueArray]
          setParameter mDAC_Sampling_Rate $samp valueArray
          set div [getParameter DAC0_Refclk_Div valueArray]
          setParameter mDAC_Refclk_Div $div valueArray
        } elseif {$dac1_en} {
          set outclk [getParameter DAC1_Outclk_Freq valueArray]
          setParameter mDAC_Outclk_Freq $outclk valueArray
          set refclk [getParameter DAC1_Refclk_Freq valueArray]
          setParameter mDAC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter DAC1_PLL_Enable valueArray]
          setParameter mDAC_PLL_Enable $pll_en valueArray
          set samp [getParameter DAC1_Sampling_Rate valueArray]
          setParameter mDAC_Sampling_Rate $samp valueArray
          set div [getParameter DAC1_Refclk_Div valueArray]
          setParameter mDAC_Refclk_Div $div valueArray
        } elseif {$dac2_en} {
          set outclk [getParameter DAC2_Outclk_Freq valueArray]
          setParameter mDAC_Outclk_Freq $outclk valueArray
          set refclk [getParameter DAC2_Refclk_Freq valueArray]
          setParameter mDAC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter DAC2_PLL_Enable valueArray]
          setParameter mDAC_PLL_Enable $pll_en valueArray
          set samp [getParameter DAC2_Sampling_Rate valueArray]
          setParameter mDAC_Sampling_Rate $samp valueArray
          set div [getParameter DAC2_Refclk_Div valueArray]
          setParameter mDAC_Refclk_Div $div valueArray
        } elseif {$dac3_en} {
          set outclk [getParameter DAC3_Outclk_Freq valueArray]
          setParameter mDAC_Outclk_Freq $outclk valueArray
          set refclk [getParameter DAC3_Refclk_Freq valueArray]
          setParameter mDAC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter DAC3_PLL_Enable valueArray]
          setParameter mDAC_PLL_Enable $pll_en valueArray
          set samp [getParameter DAC3_Sampling_Rate valueArray]
          setParameter mDAC_Sampling_Rate $samp valueArray
          set div [getParameter DAC3_Refclk_Div valueArray]
          setParameter mDAC_Refclk_Div $div valueArray
        }
        set adc0_en [getParameter ADC224_En valueArray]
        set adc1_en [getParameter ADC225_En valueArray]
        set adc2_en [getParameter ADC226_En valueArray]
        set adc3_en [getParameter ADC227_En valueArray]
        if {$adc0_en} {
          set outclk [getParameter ADC0_Outclk_Freq valueArray]
          setParameter mADC_Outclk_Freq $outclk valueArray
          set refclk [getParameter ADC0_Refclk_Freq valueArray]
          setParameter mADC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter ADC0_PLL_Enable valueArray]
          setParameter mADC_PLL_Enable $pll_en valueArray
          set samp [getParameter ADC0_Sampling_Rate valueArray]
          setParameter mADC_Sampling_Rate $samp valueArray
          set div [getParameter ADC0_Refclk_Div valueArray]
          setParameter mADC_Refclk_Div $div valueArray
        } elseif {$adc1_en} {
          set outclk [getParameter ADC1_Outclk_Freq valueArray]
          setParameter mADC_Outclk_Freq $outclk valueArray
          set refclk [getParameter ADC1_Refclk_Freq valueArray]
          setParameter mADC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter ADC1_PLL_Enable valueArray]
          setParameter mADC_PLL_Enable $pll_en valueArray
          set samp [getParameter ADC1_Sampling_Rate valueArray]
          setParameter mADC_Sampling_Rate $samp valueArray
          set div [getParameter ADC1_Refclk_Div valueArray]
          setParameter mADC_Refclk_Div $div valueArray
        } elseif {$adc2_en} {
          set outclk [getParameter ADC2_Outclk_Freq valueArray]
          setParameter mADC_Outclk_Freq $outclk valueArray
          set refclk [getParameter ADC2_Refclk_Freq valueArray]
          setParameter mADC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter ADC2_PLL_Enable valueArray]
          setParameter mADC_PLL_Enable $pll_en valueArray
          set samp [getParameter ADC2_Sampling_Rate valueArray]
          setParameter mADC_Sampling_Rate $samp valueArray
          set div [getParameter ADC2_Refclk_Div valueArray]
          setParameter mADC_Refclk_Div $div valueArray
        } elseif {$adc3_en} {
          set outclk [getParameter ADC3_Outclk_Freq valueArray]
          setParameter mADC_Outclk_Freq $outclk valueArray
          set refclk [getParameter ADC3_Refclk_Freq valueArray]
          setParameter mADC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter ADC3_PLL_Enable valueArray]
          setParameter mADC_PLL_Enable $pll_en valueArray
          set samp [getParameter ADC3_Sampling_Rate valueArray]
          setParameter mADC_Sampling_Rate $samp valueArray
          set div [getParameter ADC3_Refclk_Div valueArray]
          setParameter mADC_Refclk_Div $div valueArray
        }
      }
      
      set warning_message 0
      for {set tile  0} {$tile < 4} {incr tile} {
        set adcPLL  [getParameter ADC${tile}_PLL_Enable valueArray]
        set adcSrc  [getParameter ADC${tile}_Clock_Source valueArray]
        set adcDist [getParameter ADC${tile}_Clock_Dist valueArray]
        if {!$adcPLL} {
          if {$adcSrc != 1 && $adcSrc != 2 && $adcSrc != 5 && $adcSrc != 6 && $adcSrc != $tile} {
            setParameter ADC${tile}_Clock_Source $tile valueArray
            setParameter ADC${tile}_Clock_Dist 0 valueArray
            set warning_message 1
          }
          if {($tile == 0 || $tile == 3) && $adcDist != 0} {
            setParameter ADC${tile}_Clock_Dist 0 valueArray
            set warning_message 1
          }
        } else {
          if {($tile == 0 || $tile == 3) && $adcDist == 2} {
            setParameter ADC${tile}_Clock_Dist 0 valueArray
            set warning_message 1
          }
        }
      }
      set dac0Slices [getModelParameter c_dac0_slices valueArray]
      for {set tile  0} {$tile < 4} {incr tile} {
        set dacEn     [getParameter DAC${tile}_Enable valueArray]
        set dacPLL    [getParameter DAC${tile}_PLL_Enable valueArray]
        set dacSrc    [getParameter DAC${tile}_Clock_Source valueArray]
        set dacDist   [getParameter DAC${tile}_Clock_Dist valueArray]
        if {$dac0Slices == 4} {
          if {!$dacPLL} {
            if {$dacSrc != 5 && $dacSrc != 6 && $dacSrc != [expr {$tile + 4}]} {
              setParameter DAC${tile}_Clock_Source [expr {$tile + 4}] valueArray
              setParameter DAC${tile}_Clock_Dist 0 valueArray
              set warning_message 1
            }
            if {($tile == 0 || $tile == 3) && $dacDist != 0} {
              setParameter DAC${tile}_Clock_Dist 0 valueArray
              set warning_message 1
            }
          } else {
            if {($tile == 0 || $tile == 3) && $dacDist == 2} {
              setParameter DAC${tile}_Clock_Dist 0 valueArray
              set warning_message 1
            }
          }
        } else {
          if {!$dacPLL} {
            if {$tile == 1 && $dacEn == 1 && $dacSrc != [expr {$tile + 5}]} {
              send_msg CRITICAL_WARNING 5 "Chosen clock configuration is not supported. If driving in clock from tile 228 Internal PLL must be used, or source full rate clock from tile 230"
            }
            if {$tile == 2 && $dacEn == 1 && $dacSrc != [expr {$tile + 4}]} {
              setParameter DAC${tile}_Clock_Source [expr {$tile + 4}] valueArray
              set warning_message 1
            }
            if {$tile == 3 && $dacEn == 1 && $dacSrc != [expr {$tile + 3}]} {
              set srcDist1    [getParameter DAC0_Clock_Dist valueArray]
              set srcPLL1     [getParameter DAC0_PLL_Enable valueArray]
              setParameter DAC${tile}_Clock_Source [expr {$tile + 3}] valueArray
              setParameter DAC2_Clock_Dist $srcDist1 valueArray
              setParameter DAC2_PLL_Enable $srcPLL1 valueArray
              set warning_message 1
            }
          }
        }
      }
      if {$warning_message != 0} {
        send_msg CRITICAL_WARNING 6 "Previous clock configuration is not supported. Please review selection in System Clocking tab"
      }
    }
    
    for {set tile  0} {$tile < 4} {incr tile} {
      for {set slice  0} {$slice < 4} {incr slice} {
        set rts [getParameter ADC_TDD_RTS${tile}${slice} valueArray]
        if {$rts == 2} {
          set decimation [getParameter ADC_Decimation_Mode${tile}${slice} valueArray]
          addParameter ADC_OBS_Decimation_Mode${tile}${slice} $decimation valueArray
          set data_width [getParameter ADC_Data_Width${tile}${slice} valueArray]
          addParameter ADC_OBS_Data_Width${tile}${slice} $data_width valueArray
        }
      }
    }
    
    namespace forget ::xcoUpgradeLib::*
  }
  
  proc warning_for_upgrade_from_usp_rf_data_converter_v2_2 {} {
    return "Version 2.5 is a minor revision.\n"
  }
  
  # Version 2.3 Upgrade
  proc upgrade_from_usp_rf_data_converter_v2_3 {xciValues} {
    namespace import ::xcoUpgradeLib::*
    namespace import ::ipxit::*
    upvar $xciValues valueArray

    set ip_type  [getModelParameter c_ip_type valueArray]
    if {$ip_type > 1} {
      if {[getParameter Converter_Setup valueArray] == 0} {
        set dac0_en [getParameter DAC228_En valueArray]
        set dac1_en [getParameter DAC229_En valueArray]
        set dac2_en [getParameter DAC230_En valueArray]
        set dac3_en [getParameter DAC231_En valueArray]
        if {$dac0_en} {
          set outclk [getParameter DAC0_Outclk_Freq valueArray]
          setParameter mDAC_Outclk_Freq $outclk valueArray
          set refclk [getParameter DAC0_Refclk_Freq valueArray]
          setParameter mDAC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter DAC0_PLL_Enable valueArray]
          setParameter mDAC_PLL_Enable $pll_en valueArray
          set samp [getParameter DAC0_Sampling_Rate valueArray]
          setParameter mDAC_Sampling_Rate $samp valueArray
          set div [getParameter DAC0_Refclk_Div valueArray]
          setParameter mDAC_Refclk_Div $div valueArray
        } elseif {$dac1_en} {
          set outclk [getParameter DAC1_Outclk_Freq valueArray]
          setParameter mDAC_Outclk_Freq $outclk valueArray
          set refclk [getParameter DAC1_Refclk_Freq valueArray]
          setParameter mDAC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter DAC1_PLL_Enable valueArray]
          setParameter mDAC_PLL_Enable $pll_en valueArray
          set samp [getParameter DAC1_Sampling_Rate valueArray]
          setParameter mDAC_Sampling_Rate $samp valueArray
          set div [getParameter DAC1_Refclk_Div valueArray]
          setParameter mDAC_Refclk_Div $div valueArray
        } elseif {$dac2_en} {
          set outclk [getParameter DAC2_Outclk_Freq valueArray]
          setParameter mDAC_Outclk_Freq $outclk valueArray
          set refclk [getParameter DAC2_Refclk_Freq valueArray]
          setParameter mDAC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter DAC2_PLL_Enable valueArray]
          setParameter mDAC_PLL_Enable $pll_en valueArray
          set samp [getParameter DAC2_Sampling_Rate valueArray]
          setParameter mDAC_Sampling_Rate $samp valueArray
          set div [getParameter DAC2_Refclk_Div valueArray]
          setParameter mDAC_Refclk_Div $div valueArray
        } elseif {$dac3_en} {
          set outclk [getParameter DAC3_Outclk_Freq valueArray]
          setParameter mDAC_Outclk_Freq $outclk valueArray
          set refclk [getParameter DAC3_Refclk_Freq valueArray]
          setParameter mDAC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter DAC3_PLL_Enable valueArray]
          setParameter mDAC_PLL_Enable $pll_en valueArray
          set samp [getParameter DAC3_Sampling_Rate valueArray]
          setParameter mDAC_Sampling_Rate $samp valueArray
          set div [getParameter DAC3_Refclk_Div valueArray]
          setParameter mDAC_Refclk_Div $div valueArray
        }
        set adc0_en [getParameter ADC224_En valueArray]
        set adc1_en [getParameter ADC225_En valueArray]
        set adc2_en [getParameter ADC226_En valueArray]
        set adc3_en [getParameter ADC227_En valueArray]
        if {$adc0_en} {
          set outclk [getParameter ADC0_Outclk_Freq valueArray]
          setParameter mADC_Outclk_Freq $outclk valueArray
          set refclk [getParameter ADC0_Refclk_Freq valueArray]
          setParameter mADC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter ADC0_PLL_Enable valueArray]
          setParameter mADC_PLL_Enable $pll_en valueArray
          set samp [getParameter ADC0_Sampling_Rate valueArray]
          setParameter mADC_Sampling_Rate $samp valueArray
          set div [getParameter ADC0_Refclk_Div valueArray]
          setParameter mADC_Refclk_Div $div valueArray
        } elseif {$adc1_en} {
          set outclk [getParameter ADC1_Outclk_Freq valueArray]
          setParameter mADC_Outclk_Freq $outclk valueArray
          set refclk [getParameter ADC1_Refclk_Freq valueArray]
          setParameter mADC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter ADC1_PLL_Enable valueArray]
          setParameter mADC_PLL_Enable $pll_en valueArray
          set samp [getParameter ADC1_Sampling_Rate valueArray]
          setParameter mADC_Sampling_Rate $samp valueArray
          set div [getParameter ADC1_Refclk_Div valueArray]
          setParameter mADC_Refclk_Div $div valueArray
        } elseif {$adc2_en} {
          set outclk [getParameter ADC2_Outclk_Freq valueArray]
          setParameter mADC_Outclk_Freq $outclk valueArray
          set refclk [getParameter ADC2_Refclk_Freq valueArray]
          setParameter mADC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter ADC2_PLL_Enable valueArray]
          setParameter mADC_PLL_Enable $pll_en valueArray
          set samp [getParameter ADC2_Sampling_Rate valueArray]
          setParameter mADC_Sampling_Rate $samp valueArray
          set div [getParameter ADC2_Refclk_Div valueArray]
          setParameter mADC_Refclk_Div $div valueArray
        } elseif {$adc3_en} {
          set outclk [getParameter ADC3_Outclk_Freq valueArray]
          setParameter mADC_Outclk_Freq $outclk valueArray
          set refclk [getParameter ADC3_Refclk_Freq valueArray]
          setParameter mADC_Refclk_Freq $refclk valueArray
          set pll_en [getParameter ADC3_PLL_Enable valueArray]
          setParameter mADC_PLL_Enable $pll_en valueArray
          set samp [getParameter ADC3_Sampling_Rate valueArray]
          setParameter mADC_Sampling_Rate $samp valueArray
          set div [getParameter ADC3_Refclk_Div valueArray]
          setParameter mADC_Refclk_Div $div valueArray
        }
      }
      
      set warning_message 0
      for {set tile  0} {$tile < 4} {incr tile} {
        set adcPLL  [getParameter ADC${tile}_PLL_Enable valueArray]
        set adcSrc  [getParameter ADC${tile}_Clock_Source valueArray]
        set adcDist [getParameter ADC${tile}_Clock_Dist valueArray]
        if {!$adcPLL} {
          if {$adcSrc != 1 && $adcSrc != 2 && $adcSrc != 5 && $adcSrc != 6 && $adcSrc != $tile} {
            setParameter ADC${tile}_Clock_Source $tile valueArray
            setParameter ADC${tile}_Clock_Dist 0 valueArray
            set warning_message 1
          }
          if {($tile == 0 || $tile == 3) && $adcDist != 0} {
            setParameter ADC${tile}_Clock_Dist 0 valueArray
            set warning_message 1
          }
        } else {
          if {($tile == 0 || $tile == 3) && $adcDist == 2} {
            setParameter ADC${tile}_Clock_Dist 0 valueArray
            set warning_message 1
          }
        }
      }
      set dac0Slices [getModelParameter c_dac0_slices valueArray]
      for {set tile  0} {$tile < 4} {incr tile} {
        set dacEn     [getParameter DAC${tile}_Enable valueArray]
        set dacPLL    [getParameter DAC${tile}_PLL_Enable valueArray]
        set dacSrc    [getParameter DAC${tile}_Clock_Source valueArray]
        set dacDist   [getParameter DAC${tile}_Clock_Dist valueArray]
        if {$dac0Slices == 4} {
          if {!$dacPLL} {
            if {$dacSrc != 5 && $dacSrc != 6 && $dacSrc != [expr {$tile + 4}]} {
              setParameter DAC${tile}_Clock_Source [expr {$tile + 4}] valueArray
              setParameter DAC${tile}_Clock_Dist 0 valueArray
              set warning_message 1
            }
            if {($tile == 0 || $tile == 3) && $dacDist != 0} {
              setParameter DAC${tile}_Clock_Dist 0 valueArray
              set warning_message 1
            }
          } else {
            if {($tile == 0 || $tile == 3) && $dacDist == 2} {
              setParameter DAC${tile}_Clock_Dist 0 valueArray
              set warning_message 1
            }
          }
        } else {
          if {!$dacPLL} {
            if {$tile == 1 && $dacEn == 1 && $dacSrc != [expr {$tile + 5}]} {
              send_msg CRITICAL_WARNING 7 "Chosen clock configuration is not supported. If driving in clock from tile 228 Internal PLL must be used, or source full rate clock from tile 230"
            }
            if {$tile == 2 && $dacEn == 1 && $dacSrc != [expr {$tile + 4}]} {
              setParameter DAC${tile}_Clock_Source [expr {$tile + 4}] valueArray
              set warning_message 1
            }
            if {$tile == 3 && $dacEn == 1 && $dacSrc != [expr {$tile + 3}]} {
              set srcDist1    [getParameter DAC0_Clock_Dist valueArray]
              set srcPLL1     [getParameter DAC0_PLL_Enable valueArray]
              setParameter DAC${tile}_Clock_Source [expr {$tile + 3}] valueArray
              setParameter DAC2_Clock_Dist $srcDist1 valueArray
              setParameter DAC2_PLL_Enable $srcPLL1 valueArray
              set warning_message 1
            }
          }
        }
      }
      if {$warning_message != 0} {
        send_msg CRITICAL_WARNING 8 "Previous clock configuration is not supported. Please review selection in System Clocking tab"
      }
    }
    
    for {set tile  0} {$tile < 4} {incr tile} {
      for {set slice  0} {$slice < 4} {incr slice} {
        set rts [getParameter ADC_TDD_RTS${tile}${slice} valueArray]
        if {$rts == 2} {
          set decimation [getParameter ADC_Decimation_Mode${tile}${slice} valueArray]
          addParameter ADC_OBS_Decimation_Mode${tile}${slice} $decimation valueArray
          set data_width [getParameter ADC_Data_Width${tile}${slice} valueArray]
          addParameter ADC_OBS_Data_Width${tile}${slice} $data_width valueArray
        }
      }
    }
    
    namespace forget ::xcoUpgradeLib::*
  }

  proc warning_for_upgrade_from_usp_rf_data_converter_v2_3 {} {
    return "Version 2.5 is a minor revision.\n"
  }
  
  # Version 2.4 Upgrade
  proc upgrade_from_usp_rf_data_converter_v2_4 {xciValues} {
    namespace import ::xcoUpgradeLib::*
    namespace import ::ipxit::*
    upvar $xciValues valueArray
    
    for {set tile  0} {$tile < 4} {incr tile} {
      for {set slice  0} {$slice < 4} {incr slice} {
        set obs [getParameter ADC_OBS${tile}${slice} valueArray]
        set rts [getParameter ADC_TDD_RTS${tile}${slice} valueArray]
        if {$rts == 2 || $obs} {
          set decimation [getParameter ADC_Decimation_Mode${tile}${slice} valueArray]
          addParameter ADC_OBS_Decimation_Mode${tile}${slice} $decimation valueArray
          set data_width [getParameter ADC_Data_Width${tile}${slice} valueArray]
          addParameter ADC_OBS_Data_Width${tile}${slice} $data_width valueArray
        }
      }
    }
    
    namespace forget ::xcoUpgradeLib::*
  }

  proc warning_for_upgrade_from_usp_rf_data_converter_v2_4 {} {
    return "Version 2.5 is a minor revision.\n"
  }
  
  proc warning_for_upgrade_from_usp_rf_data_converter_v2_5 {} {
    return "Version 2.6 is a minor revision.\n"
  }
  
  proc warning_for_upgrade_from_usp_rf_data_converter_v2_6 {xciValues} {
    namespace import ::xcoUpgradeLib::*
    upvar $xciValues valueArray
    
    set ip_type     [getModelParameter c_ip_type valueArray]
    set adc3_slices [getModelParameter c_adc3_slices valueArray]
    set new_device  [getOption part valueArray]
    
    set new_ip_type 0
    if {([regexp -nocase -- {z.+2.*dr.*} $new_device] == 1 || [regexp -nocase -- {xcvu\d+p.*} $new_device] == 1 || [regexp -nocase -- {xcvu2p_jfm9rf2p.*} $new_device] == 1 || [regexp -nocase -- {xcku11p.*} $new_device] == 1 || [regexp -nocase -- {xcvu2p_jfm9rf1p.*} $new_device] == 1 || [regexp -nocase -- {xczu67dr_jfmzq\d+dr.*} $new_device] == 1) && [regexp -nocase -- {z.+42dr.*} $new_device] == 0} {
      set new_ip_type 0
    } elseif {[regexp -nocase -- {z.+39dr.*} $new_device] == 1} {
      set new_ip_type 1
    } elseif {[regexp -nocase -- {z.+4.*dr.*} $new_device] == 1 || [regexp -nocase -- {z.+3.*dr.*} $new_device] == 1 || [regexp -nocase -- {z.+6.*dr.*} $new_device] == 1} {
      set new_ip_type 2
    } elseif {[regexp -nocase -- {z.+5.*dr.*} $new_device] == 1} {
      set new_ip_type 3
    }
    
    set new_is_maxwell 0
    if {[regexp -nocase -- {z.+67.+} $new_device] == 1 || [regexp -nocase -- {z.+65.+} $new_device] == 1
     || [regexp -nocase -- {z.+57.+} $new_device] == 1 || [regexp -nocase -- {z.+55.+} $new_device] == 1 || [regexp -nocase -- {z.+42.+} $new_device] == 1} {
      set new_is_maxwell 1
    } else {
      set new_is_maxwell 0
    }
    
    set is_maxwell 0
    if {$adc3_slices == 0} {
      set is_maxwell 1
    } else {
      set is_maxwell 0
    }
    
    set warningString ""
    if {$is_maxwell != $new_is_maxwell || $ip_type != $new_ip_type} {
      append warningString "Upgrade between different RFSoC familes is not allowed. Please re-generate the RF Data Converter IP for the new device.\n"
    }
    namespace forget ::xcoUpgradeLib::*
     
    return $warningString
  }  

} ;# end namespace
