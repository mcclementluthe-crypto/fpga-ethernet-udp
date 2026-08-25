# IP Integrator Tcl
# bd/bd.tcl


proc post_config_ip {cellPath otherInfo} {
  set ip                 [get_bd_cells $cellPath]
  set adc0_en            [get_property CONFIG.ADC0_Enable $ip]
  set adc1_en            [get_property CONFIG.ADC1_Enable $ip]
  set adc2_en            [get_property CONFIG.ADC2_Enable $ip]
  set adc3_en            [get_property CONFIG.ADC3_Enable $ip]
  set dac0_en            [get_property CONFIG.DAC0_Enable $ip]
  set dac1_en            [get_property CONFIG.DAC1_Enable $ip]
  set dac2_en            [get_property CONFIG.DAC2_Enable $ip]
  set dac3_en            [get_property CONFIG.DAC3_Enable $ip]

  if {$adc0_en} {
    set adc0_outclk_freq   [expr {int([get_property CONFIG.ADC0_Outclk_Freq $ip] * 1000000)} ]
    set adc0_clk_freq_obj  [get_bd_pin ${cellPath}/clk_adc0]
    set_property CONFIG.FREQ_HZ $adc0_outclk_freq $adc0_clk_freq_obj
    puts "INFO: Ultrascale+ RF Data Converter instance: Clock port 'adc0_clk' frequency is set to $adc0_outclk_freq"
  }
  if {$adc1_en} {
    set adc1_outclk_freq   [expr {int([get_property CONFIG.ADC1_Outclk_Freq $ip] * 1000000)} ]
    set adc1_clk_freq_obj  [get_bd_pin ${cellPath}/clk_adc1]
    set_property CONFIG.FREQ_HZ $adc1_outclk_freq $adc1_clk_freq_obj
    puts "INFO: Ultrascale+ RF Data Converter instance: Clock port 'adc1_clk' frequency is set to $adc1_outclk_freq"
  }
  if {$adc2_en} {
    set adc2_outclk_freq   [expr {int([get_property CONFIG.ADC2_Outclk_Freq $ip] * 1000000)} ]
    set adc2_clk_freq_obj  [get_bd_pin ${cellPath}/clk_adc2]
    set_property CONFIG.FREQ_HZ $adc2_outclk_freq $adc2_clk_freq_obj
    puts "INFO: Ultrascale+ RF Data Converter instance: Clock port 'adc2_clk' frequency is set to $adc2_outclk_freq"
  }
  if {$adc3_en} {
    set adc3_outclk_freq   [expr {int([get_property CONFIG.ADC3_Outclk_Freq $ip] * 1000000)} ]
    set adc3_clk_freq_obj  [get_bd_pin ${cellPath}/clk_adc3]
    set_property CONFIG.FREQ_HZ $adc3_outclk_freq $adc3_clk_freq_obj
    puts "INFO: Ultrascale+ RF Data Converter instance: Clock port 'adc3_clk' frequency is set to $adc3_outclk_freq"
  }
  
  if {$dac0_en} {
    set dac0_outclk_freq   [expr {int([get_property CONFIG.dac0_Outclk_Freq $ip] * 1000000)} ]
    set dac0_clk_freq_obj  [get_bd_pin ${cellPath}/clk_dac0]
    set_property CONFIG.FREQ_HZ $dac0_outclk_freq $dac0_clk_freq_obj
    puts "INFO: Ultrascale+ RF Data Converter instance: Clock port 'dac0_clk' frequency is set to $dac0_outclk_freq"
  }
  if {$dac1_en} {
    set dac1_outclk_freq   [expr {int([get_property CONFIG.dac1_Outclk_Freq $ip] * 1000000)} ]
    set dac1_clk_freq_obj  [get_bd_pin ${cellPath}/clk_dac1]
    set_property CONFIG.FREQ_HZ $dac1_outclk_freq $dac1_clk_freq_obj
    puts "INFO: Ultrascale+ RF Data Converter instance: Clock port 'dac1_clk' frequency is set to $dac1_outclk_freq"
  }
  if {$dac2_en} {
    set dac2_outclk_freq   [expr {int([get_property CONFIG.dac2_Outclk_Freq $ip] * 1000000)} ]
    set dac2_clk_freq_obj  [get_bd_pin ${cellPath}/clk_dac2]
    set_property CONFIG.FREQ_HZ $dac2_outclk_freq $dac2_clk_freq_obj
    puts "INFO: Ultrascale+ RF Data Converter instance: Clock port 'dac2_clk' frequency is set to $dac2_outclk_freq"
  }
  if {$dac3_en} {
    set dac3_outclk_freq   [expr {int([get_property CONFIG.dac3_Outclk_Freq $ip] * 1000000)} ]
    set dac3_clk_freq_obj  [get_bd_pin ${cellPath}/clk_dac3]
    set_property CONFIG.FREQ_HZ $dac3_outclk_freq $dac3_clk_freq_obj
    puts "INFO: Ultrascale+ RF Data Converter instance: Clock port 'dac3_clk' frequency is set to $dac3_outclk_freq"
  }

}
