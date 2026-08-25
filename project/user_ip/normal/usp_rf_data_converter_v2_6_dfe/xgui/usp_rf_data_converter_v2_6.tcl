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
source_ipfile "xgui/labelProcs.tcl"

#Definitional proc to organize widgets for parameters.
proc init_gui { IPINST PROJECT_PARAM.ARCHITECTURE PROJECT_PARAM.DEVICE PROJECT_PARAM.PACKAGE} {
  set device ${PROJECT_PARAM.DEVICE}
  set c_package ${PROJECT_PARAM.PACKAGE}
  set is4G [get_is_4G $device]
  set num_of_dac [get_dac_tiles $device]
  set num_of_adc [get_adc_tiles $device]
  set deviceType [get_deviceType $device]

  set Component_Name [ ipgui::add_param  $IPINST  -parent  $IPINST  -name Component_Name ]

  if {[regexp -nocase {VU4P.*} ${PROJECT_PARAM.DEVICE}]} {
	set adc0 124
	set adc1 125
	set adc2 126
	set adc3 123
	set dac0 127
	set dac1 128
	set dac2 121
	set dac3 122
  } elseif {[regexp -nocase {xcvu\d+p.*} ${PROJECT_PARAM.DEVICE}]} {
	set adc0 124
	set adc1 125
	set adc2 126
	set adc3 997
	set dac0 127
	set dac1 128
	set dac2 998
	set dac3 999
  } elseif {[regexp -nocase {xczu67dr_jfmzq52dr.*} ${PROJECT_PARAM.DEVICE}]} {
	set adc0 226
	set adc1 227
	set adc2 995
	set adc3 996
	set dac0 228
	set dac1 997
	set dac2 998
	set dac3 999
  } else {
	set adc0 224
	set adc1 225
	set adc2 226
	set adc3 227
	set dac0 228
	set dac1 229
	set dac2 230
	set dac3 231
  }

  set page1 [ipgui::add_page $IPINST -parent $IPINST -name page1]
  set_property display_name "Basic" $page1
  set page4 [ipgui::add_page $IPINST -parent  $IPINST -name page4]
  set_property display_name "System Clocking" $page4
  set page2 [ipgui::add_page $IPINST -parent  $IPINST -name page2]
  set_property display_name "Advanced" $page2
  # set page3 [ipgui::add_page $IPINST -parent  $IPINST -name page3]
  # set_property display_name "Summary" $page3

  set topPanel [ipgui::add_panel $IPINST -parent $page1 -name topPanel -layout horizontal]

  # Create a Group for the Preset Configuration
  set SystemConfig [ipgui::add_group $IPINST -parent $topPanel -name SystemConfig -layout vertical]
  set_property display_name "System Configuration" $SystemConfig
  # Add preset option to GUI
  set PRESET [ipgui::add_param $IPINST -parent $SystemConfig -name PRESET -widget presetComboBox]
  set ADDACONFIG [ipgui::add_param $IPINST -parent $SystemConfig -name ADDACONFIG -widget comboBox]
  set SLRSELECT  [ipgui::add_param $IPINST -parent $SystemConfig -name SLRSELECT  -widget comboBox]
  set TESTMODE   [ipgui::add_param $IPINST -parent $SystemConfig -name TESTMODE  -widget comboBox]
  set_property visible false [ ipgui::get_guiparamspec TESTMODE -of $IPINST ]

  set SysRefConfig [ipgui::add_group $IPINST -parent $topPanel -name SysRefConfig -layout vertical]
  set_property display_name "SYSREF Configuration" $SysRefConfig

  set Sysref_Source [ipgui::add_param $IPINST -parent $SysRefConfig -name Sysref_Source -widget comboBox]
  set_property display_name "SYSREF Source" $Sysref_Source
  set_property tooltip "Select the generation source. For Internal SYSREF option, DAC Tile $dac0 must be enabled." $Sysref_Source

  set_property visible false [ ipgui::get_groupspec SysRefConfig -of $IPINST ]

  ipgui::add_row $IPINST -parent $topPanel

  set SetupConfig [ipgui::add_group $IPINST -parent $topPanel -name SetupConfig -layout vertical]
  set_property display_name "Converter Setup" $SetupConfig
  set_property visible true [ ipgui::get_groupspec SetupConfig -of $IPINST ]

  set Converter_Setup [ipgui::add_param $IPINST -parent $SetupConfig -name Converter_Setup -widget comboBox]
  set_property tooltip "Select how to configure the converters. With Advanced selected user has complete control over each tile. With Simple selected user applies same configurations to selected Tiles." $Converter_Setup
  ipgui::add_dynamic_text $IPINST -parent $SetupConfig -name setUp_warning  -tclproc setupText

  ipgui::add_row $IPINST -parent $SetupConfig
  set SimplePanel [ipgui::add_panel $IPINST -parent $SetupConfig -name SimplePanel -layout horizontal]

  set AdcTile [ipgui::add_group $IPINST -parent $SimplePanel -name AdcTile -layout horizontal]
  set_property display_name "ADC Tiles" $AdcTile

  set ADC224_En [ipgui::add_param $IPINST -parent $AdcTile -name ADC224_En]
  set ADC225_En [ipgui::add_param $IPINST -parent $AdcTile -name ADC225_En]
  set ADC226_En [ipgui::add_param $IPINST -parent $AdcTile -name ADC226_En]
  set ADC227_En [ipgui::add_param $IPINST -parent $AdcTile -name ADC227_En]

  set DacTile [ipgui::add_group $IPINST -parent $SimplePanel -name DacTile -layout horizontal]
  set_property display_name "DAC Tiles" $DacTile

  set DAC228_En [ipgui::add_param $IPINST -parent $DacTile -name DAC228_En]
  set DAC229_En [ipgui::add_param $IPINST -parent $DacTile -name DAC229_En]
  set DAC230_En [ipgui::add_param $IPINST -parent $DacTile -name DAC230_En]
  set DAC231_En [ipgui::add_param $IPINST -parent $DacTile -name DAC231_En]

  # Create Tabs for the Tiles
  set HSADC_tab [ipgui::add_page $IPINST -parent  $page1 -name HSADC_tab]
  set_property display_name "RF-ADC" $HSADC_tab
  set HSDAC_tab [ipgui::add_page $IPINST -parent  $page1 -name HSDAC_tab]
  set_property display_name "RF-DAC" $HSDAC_tab

  # I need to create a panel for the tile tabs or else any time I change a setting it returns to Tile 0.
  set ADC_panel [ipgui::add_panel $IPINST -parent $HSADC_tab -name ADC_panel -layout vertical]
  set SimpleADC_panel [ipgui::add_panel $IPINST -parent $HSADC_tab -name SimpleADC_panel -layout vertical]

  # Create Tabs for the Tiles
  set adc0_tab [ipgui::add_page $IPINST -parent $ADC_panel -name adc0_tab -layout horizontal]
  set_property display_name "ADC Tile $adc0" $adc0_tab
  set adc1_tab [ipgui::add_page $IPINST -parent $ADC_panel -name adc1_tab -layout horizontal]
  set_property display_name "ADC Tile $adc1" $adc1_tab
  set adc2_tab [ipgui::add_page $IPINST -parent $ADC_panel -name adc2_tab -layout horizontal]
  set_property display_name "ADC Tile $adc2" $adc2_tab
  set adc3_tab [ipgui::add_page $IPINST -parent $ADC_panel -name adc3_tab -layout horizontal]
  set_property display_name "ADC Tile $adc3" $adc3_tab

  if {$num_of_adc == 2} {
    set_property visible false [ ipgui::get_pagespec adc2_tab -of $IPINST ]
    set_property visible false [ ipgui::get_pagespec adc3_tab -of $IPINST ]
  }
  if {$num_of_adc == 3} {
    set_property visible false [ ipgui::get_pagespec adc3_tab -of $IPINST ]
  }
  if {[string toupper ${PROJECT_PARAM.ARCHITECTURE}] != "VIRTEXUPLUS"} {
  	set_property visible false [ ipgui::get_guiparamspec ADDACONFIG  -of $IPINST ]
  }
  if {[string toupper ${PROJECT_PARAM.DEVICE}] != "XCVU3P" && [string toupper ${PROJECT_PARAM.DEVICE}] != "XCVU3P_JFM9RFVU3P" && [string toupper ${PROJECT_PARAM.DEVICE}] != "XCVU3P_JFM9RFVU3P5G"} {
	#for xcvu\d+p and other RFFPGAs
  	set_property visible false [ ipgui::get_guiparamspec ADDACONFIG  -of $IPINST ]
  } 
  if {![regexp -nocase {VU9P} ${PROJECT_PARAM.DEVICE}]} {
	#for xcvu\d+p and other RFFPGAs
  	set_property visible false [ ipgui::get_guiparamspec SLRSELECT  -of $IPINST ]
  } 

  # --------------------------------------------------------------------------------
  # -------------------------------- Tile 0 ----------------------------------------
  # --------------------------------------------------------------------------------
  set sliceNum [get_totalSlices 0 0 $device 0]

  # Creating Multi Tile Sync Group
  set ADC0_Multi_Sync [ipgui::add_group $IPINST -parent $adc0_tab -name ADC0_Multi_Sync -layout vertical]
  set_property display_name "Multi Tile Sync" $ADC0_Multi_Sync
  set ADC0_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $ADC0_Multi_Sync -name ADC0_Multi_Tile_Sync]
  set_property tooltip "This option will enable Multi Tile Sync for ADC Tile $adc0" $ADC0_Multi_Tile_Sync

  # Creating Multi Band Group
  set ADC0_Band_Group [ipgui::add_group $IPINST -parent $adc0_tab -name ADC0_Band_Group]
  set_property display_name "Converter Band Mode" $ADC0_Band_Group
  set ADC0_Band [ipgui::add_param $IPINST -parent $ADC0_Band_Group -name ADC0_Band -widget comboBox]

  # Creating Link Coupling Group
  set ADC0_Coupling [ipgui::add_group $IPINST -parent $adc0_tab -name ADC0_Coupling -layout vertical]
  set_property display_name "Link Coupling" $ADC0_Coupling
  set ADC0_Link_Coupling [ipgui::add_param $IPINST -widget comboBox -parent $ADC0_Coupling -name ADC0_Link_Coupling]
  # -------------------- End of Tile Panel --------------------

  ipgui::add_row $IPINST -parent $adc0_tab

  # Create a Group for the nested ADC tabs
  set ADC0Config [ipgui::add_group $IPINST -parent $adc0_tab -name ADC0Config -layout vertical]
  set_property display_name "Converter Configuration" $ADC0Config
  
  if {$sliceNum == 1} {
    set ADC_Slice00_Enable [ipgui::add_param $IPINST -parent $ADC0Config -name ADC_Slice00_Enable]
  }

  if {$sliceNum == 4 || $sliceNum == 0} {
    # Create the tabs for each slice within the Tile
    set slice00_tab [ipgui::add_group $IPINST -parent $ADC0Config -layout horizontal -name slice00_tab]
    set_property display_name "ADC Pair 0,1" $slice00_tab
  } else {
    # A page is not required in the 4G configuration. Simply create a panel
    set slice00_tab [ipgui::add_panel $IPINST -parent $ADC0Config -layout horizontal -name slice00_tab]
    set_property display_name "ADC Pair 0,1" $slice00_tab
  }

  if {$sliceNum == 1} {
    set adc00_panel [ipgui::add_group $IPINST -parent $slice00_tab -name adc00_panel -layout horizontal]
    set_property display_name "DDC 0" $adc00_panel
    set adc01_panel [ipgui::add_group $IPINST -parent $slice00_tab -name adc01_panel -layout horizontal]
    set_property display_name "DDC 1" $adc01_panel
  } else {
    set adc00_panel [ipgui::add_group $IPINST -parent $slice00_tab -name adc00_panel -layout horizontal]
    set_property display_name "" $adc00_panel
    ipgui::add_static_text  $IPINST -name adc00_name -parent $adc00_panel -text "<font color=black><b> ADC 0 </b></font>"
    ipgui::add_row $IPINST -parent $adc00_panel
    set adc01_panel [ipgui::add_group $IPINST -parent $slice00_tab -name adc01_panel -layout horizontal]
    set_property display_name "" $adc01_panel
    ipgui::add_static_text  $IPINST -name adc01_name -parent $adc01_panel -text "<font color=black><b> ADC 1 </b></font>"
    ipgui::add_row $IPINST -parent $adc01_panel
  }

  # Adding a dummy panel so the second ADC panel doesn't stretch out too much
  set dummyPanel [ipgui::add_panel $IPINST -parent $slice00_tab -name dummyPanel -layout horizontal]
  set blank [ipgui::add_static_text  $IPINST -name blank -parent $dummyPanel -text " "]

  if {$sliceNum == 4 || $sliceNum == 0} {
    # Create the tab for each slice within the Tile
    set slice02_tab [ipgui::add_group $IPINST -parent $ADC0Config -layout horizontal -name slice02_tab]
    set_property display_name "ADC Pair 2,3" $slice02_tab

    set adc02_panel [ipgui::add_group $IPINST -parent $slice02_tab -name adc02_panel -layout horizontal]
    set_property display_name "" $adc02_panel
    ipgui::add_dynamic_text $IPINST -parent $adc02_panel -name adc02_name  -tclproc panel_name
    ipgui::add_row $IPINST -parent $adc02_panel
    set adc03_panel [ipgui::add_group $IPINST -parent $slice02_tab -name adc03_panel -layout horizontal]
    set_property display_name "" $adc03_panel
    ipgui::add_static_text  $IPINST -name adc03_name -parent $adc03_panel -text "<font color=black><b> ADC 3 </b></font>"
    ipgui::add_row $IPINST -parent $adc03_panel

    set dummyPanel1 [ipgui::add_panel $IPINST -parent $slice02_tab -name dummyPanel1 -layout horizontal]
    set blank1 [ipgui::add_static_text  $IPINST -name blank1 -parent $dummyPanel1 -text " "]
  }

  # ************** Slice 0 Tab *************************
  if {$sliceNum != 1} {
    set ADC_Slice00_Enable [ipgui::add_param $IPINST -parent $adc00_panel -name ADC_Slice00_Enable]
  }
  set ADC_Neg_Quadrature00 [ipgui::add_param $IPINST -parent $adc00_panel -name ADC_Neg_Quadrature00]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature00

  ipgui::add_row $IPINST -parent $adc00_panel

  set ADC_Dither00 [ipgui::add_param $IPINST -parent $adc00_panel -name ADC_Dither00]
  if {$deviceType == 0 || $deviceType == 1} {
    set ADC_Bypass_BG_Cal00 [ipgui::add_param $IPINST -parent $adc00_panel -name ADC_Bypass_BG_Cal00]
  }
  
  ipgui::add_row $IPINST -parent $adc00_panel
  
  #ADC Low Latency Enable and TDD Real Time Signals
  if {$deviceType == 3} {
	set ADC_RESERVED_1_00 [ipgui::add_param $IPINST -parent $adc00_panel -name ADC_RESERVED_1_00]
	set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_00
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set ADC_TDD_RTS00 [ipgui::add_param $IPINST -parent $adc00_panel -name ADC_TDD_RTS00 -widget comboBox]
    set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS00
  }
  
  ipgui::add_row $IPINST -parent $adc00_panel

  set DataSettings00 [ipgui::add_group $IPINST -parent $adc00_panel -name DataSettings00 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DataSettings00

  if {$deviceType > 1} {
  	set DecimationSettings00 [ipgui::add_panel $IPINST -parent $DataSettings00 -name DecimationSettings00 -layout vertical]
  	set_property display_name "" $DecimationSettings00
  	
  	set MainDecimationSettings00 [ipgui::add_panel $IPINST -parent $DecimationSettings00 -name MainDecimationSettings00 -layout vertical]
  	set_property display_name "" $MainDecimationSettings00
  	
  	set ADC_Data_Type00 [ipgui::add_param $IPINST -parent $MainDecimationSettings00 -name ADC_Data_Type00 -widget comboBox]
    set_property display_name "Digital Output Data" $ADC_Data_Type00
    set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type00
  
    set ADC_Decimation_Mode00 [ipgui::add_param $IPINST -parent $MainDecimationSettings00 -name ADC_Decimation_Mode00 -widget comboBox]
    set_property tooltip "Decimation factor" $ADC_Decimation_Mode00
    
    set ADC_Data_Width00 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings00  -name ADC_Data_Width00 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width00

    ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings00 -name adc00_aclk  -tclproc update_adc00_aclk
    
    set ObsDecimationSettings00 [ipgui::add_group $IPINST -parent $DecimationSettings00 -name ObsDecimationSettings00 -layout vertical -collapsed true]
    set_property display_name "Observation Channel" $ObsDecimationSettings00
    set ADC_OBS00 [ipgui::add_param $IPINST -parent $ObsDecimationSettings00 -name ADC_OBS00]
    set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS00
    set ADC_OBS_Decimation_Mode00 [ipgui::add_param $IPINST -parent $ObsDecimationSettings00 -name ADC_OBS_Decimation_Mode00 -widget comboBox]
    set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode00
    
    set ADC_OBS_Data_Width00 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings00  -name ADC_OBS_Data_Width00 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width00

    ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings00 -name adc00_obs_aclk  -tclproc update_adc00_obs_aclk

    ipgui::add_row $IPINST -parent $adc00_panel
  } else {
  	  
  	set ADC_Data_Type00 [ipgui::add_param $IPINST -parent $DataSettings00 -name ADC_Data_Type00 -widget comboBox]
    set_property display_name "Digital Output Data" $ADC_Data_Type00
    set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type00
  
    set ADC_Decimation_Mode00 [ipgui::add_param $IPINST -parent $DataSettings00 -name ADC_Decimation_Mode00 -widget comboBox]
    set_property tooltip "Decimation factor" $ADC_Decimation_Mode00
    
    set ADC_Data_Width00 [ ipgui::add_param  $IPINST -parent $DataSettings00  -name ADC_Data_Width00 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width00

    ipgui::add_dynamic_text $IPINST -parent $DataSettings00 -name adc00_aclk  -tclproc update_adc00_aclk

    ipgui::add_row $IPINST -parent $adc00_panel
  }

  set MixerSettings00 [ipgui::add_group $IPINST -parent $adc00_panel -name MixerSettings00 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $MixerSettings00

  set ADC_Mixer_Type00 [ipgui::add_param $IPINST -parent $MixerSettings00 -name ADC_Mixer_Type00 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type00

  set ADC_Mixer_Mode00 [ipgui::add_param $IPINST -parent $MixerSettings00 -name ADC_Mixer_Mode00 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode00

  set ADC_NCO_Freq00 [ipgui::add_param $IPINST -parent $MixerSettings00 -name ADC_NCO_Freq00 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq00 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq00

  set ADC_NCO_Phase00 [ipgui::add_param $IPINST -parent $MixerSettings00 -name ADC_NCO_Phase00 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase00 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase00

  set ADC_Coarse_Mixer_Freq00 [ipgui::add_param $IPINST -parent $MixerSettings00 -name ADC_Coarse_Mixer_Freq00 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq00

  ipgui::add_row $IPINST -parent $adc00_panel

  set AnalogSettings00 [ipgui::add_group $IPINST -parent $adc00_panel -name AnalogSettings00 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $AnalogSettings00

  set ADC_Nyquist00 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings00 -name ADC_Nyquist00]
  set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist00

  set ADC_CalOpt_Mode00 [ipgui::add_param $IPINST -parent $AnalogSettings00 -name ADC_CalOpt_Mode00 -widget comboBox]
  if {$deviceType != 0 && $deviceType != 1} {
    set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode00
  } else {
    set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode00
  }

  # ****************************************************
  if {$sliceNum == 1 || $sliceNum == 2} {
    # ************** Slice 2 Tab *************************
    if {$sliceNum == 2} {
      set ADC_Slice02_Enable [ipgui::add_param $IPINST -parent $adc01_panel -name ADC_Slice02_Enable]
    }
    set ADC_Neg_Quadrature02 [ipgui::add_param $IPINST -parent $adc01_panel -name ADC_Neg_Quadrature02]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature02
    
    ipgui::add_row $IPINST -parent $adc01_panel
    
    set ADC_Dither02 [ipgui::add_param $IPINST -parent $adc01_panel -name ADC_Dither02]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal02 [ipgui::add_param $IPINST -parent $adc01_panel -name ADC_Bypass_BG_Cal02]
    }
  
    ipgui::add_row $IPINST -parent $adc01_panel
     
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
         set ADC_RESERVED_1_02 [ipgui::add_param $IPINST -parent $adc01_panel -name ADC_RESERVED_1_02]
         set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_02
    }
    
    if {$deviceType != 0 && $deviceType != 1} {
      set ADC_TDD_RTS02 [ipgui::add_param $IPINST -parent $adc01_panel -name ADC_TDD_RTS02 -widget comboBox]
      set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS02
    }
	
    ipgui::add_row $IPINST -parent $adc01_panel

    set DataSettings02 [ipgui::add_group $IPINST -parent $adc01_panel -name DataSettings02 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings02

    if {$deviceType > 1} {
      set DecimationSettings02 [ipgui::add_panel $IPINST -parent $DataSettings02 -name DecimationSettings02 -layout vertical]
      set_property display_name "" $DecimationSettings02
      
      set MainDecimationSettings02 [ipgui::add_panel $IPINST -parent $DecimationSettings02 -name MainDecimationSettings02 -layout vertical]
      set_property display_name "" $MainDecimationSettings02
      
      set ADC_Data_Type02 [ipgui::add_param $IPINST -parent $MainDecimationSettings02 -name ADC_Data_Type02 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type02
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type02
    
      set ADC_Decimation_Mode02 [ipgui::add_param $IPINST -parent $MainDecimationSettings02 -name ADC_Decimation_Mode02 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode02
      
      set ADC_Data_Width02 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings02  -name ADC_Data_Width02 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width02
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings02 -name adc02_aclk  -tclproc update_adc02_aclk
      
      set ObsDecimationSettings02 [ipgui::add_group $IPINST -parent $DecimationSettings02 -name ObsDecimationSettings02 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings02
      set ADC_OBS02 [ipgui::add_param $IPINST -parent $ObsDecimationSettings02 -name ADC_OBS02]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS02
      set ADC_OBS_Decimation_Mode02 [ipgui::add_param $IPINST -parent $ObsDecimationSettings02 -name ADC_OBS_Decimation_Mode02 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode02
      
      set ADC_OBS_Data_Width02 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings02  -name ADC_OBS_Data_Width02 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width02
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings02 -name adc02_obs_aclk  -tclproc update_adc02_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc01_panel
    } else {
    	
      set ADC_Data_Type02 [ipgui::add_param $IPINST -parent $DataSettings02 -name ADC_Data_Type02 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type02
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type02
    
      set ADC_Decimation_Mode02 [ipgui::add_param $IPINST -parent $DataSettings02 -name ADC_Decimation_Mode02 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode02
      
      set ADC_Data_Width02 [ ipgui::add_param  $IPINST -parent $DataSettings02  -name ADC_Data_Width02 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width02
      ipgui::add_dynamic_text $IPINST -parent $DataSettings02 -name adc02_aclk  -tclproc update_adc02_aclk
      
      ipgui::add_row $IPINST -parent $adc01_panel
    }

    set MixerSettings02 [ipgui::add_group $IPINST -parent $adc01_panel -name MixerSettings02 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings02

    set ADC_Mixer_Type02 [ipgui::add_param $IPINST -parent $MixerSettings02 -name ADC_Mixer_Type02 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type02

    set ADC_Mixer_Mode02 [ipgui::add_param $IPINST -parent $MixerSettings02 -name ADC_Mixer_Mode02 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode02

    set ADC_NCO_Freq02 [ipgui::add_param $IPINST -parent $MixerSettings02 -name ADC_NCO_Freq02 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq02 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq02

    set ADC_NCO_Phase02 [ipgui::add_param $IPINST -parent $MixerSettings02 -name ADC_NCO_Phase02 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase02 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase02

    set ADC_Coarse_Mixer_Freq02 [ipgui::add_param $IPINST -parent $MixerSettings02 -name ADC_Coarse_Mixer_Freq02 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq02

    ipgui::add_row $IPINST -parent $adc01_panel

    set AnalogSettings02 [ipgui::add_group $IPINST -parent $adc01_panel -name AnalogSettings02 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings02

    set ADC_Nyquist02 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings02 -name ADC_Nyquist02]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist02

    set ADC_CalOpt_Mode02 [ipgui::add_param $IPINST -parent $AnalogSettings02 -name ADC_CalOpt_Mode02 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode02
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode02
    }

    # ****************************************************
  } elseif {$sliceNum == 4 || $sliceNum == 0} {
    # ************** Slice 1 Tab *************************
    set ADC_Slice01_Enable [ipgui::add_param $IPINST -parent $adc01_panel -name ADC_Slice01_Enable]
    set ADC_Neg_Quadrature01 [ipgui::add_param $IPINST -parent $adc01_panel -name ADC_Neg_Quadrature01]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature01

    ipgui::add_row $IPINST -parent $adc01_panel

    set ADC_Dither01 [ipgui::add_param $IPINST -parent $adc01_panel -name ADC_Dither01]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal01 [ipgui::add_param $IPINST -parent $adc01_panel -name ADC_Bypass_BG_Cal01]
    }
	
	ipgui::add_row $IPINST -parent $adc01_panel
  
	#ADC Low Latency Enable and TDD Real Time Signals
	if {$deviceType == 3} {
		set ADC_RESERVED_1_01 [ipgui::add_param $IPINST -parent $adc01_panel -name ADC_RESERVED_1_01]
		set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_01
    }

    if {$deviceType != 0 && $deviceType != 1} {
		set ADC_TDD_RTS01 [ipgui::add_param $IPINST -parent $adc01_panel -name ADC_TDD_RTS01 -widget comboBox]
		set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS01
    }

    ipgui::add_row $IPINST -parent $adc01_panel

    set DataSettings01 [ipgui::add_group $IPINST -parent $adc01_panel -name DataSettings01 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings01
    
    if {$deviceType > 1} {
      set DecimationSettings01 [ipgui::add_panel $IPINST -parent $DataSettings01 -name DecimationSettings01 -layout vertical]
      set_property display_name "" $DecimationSettings01
      
      set MainDecimationSettings01 [ipgui::add_panel $IPINST -parent $DecimationSettings01 -name MainDecimationSettings01 -layout vertical]
      set_property display_name "" $MainDecimationSettings01
      
      set ADC_Data_Type01 [ipgui::add_param $IPINST -parent $MainDecimationSettings01 -name ADC_Data_Type01 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type01
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type01
    
      set ADC_Decimation_Mode01 [ipgui::add_param $IPINST -parent $MainDecimationSettings01 -name ADC_Decimation_Mode01 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode01
      
      set ADC_Data_Width01 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings01  -name ADC_Data_Width01 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width01
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings01 -name adc01_aclk  -tclproc update_adc01_aclk
      
      set ObsDecimationSettings01 [ipgui::add_group $IPINST -parent $DecimationSettings01 -name ObsDecimationSettings01 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings01
      set ADC_OBS01 [ipgui::add_param $IPINST -parent $ObsDecimationSettings01 -name ADC_OBS01]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS01
      set ADC_OBS_Decimation_Mode01 [ipgui::add_param $IPINST -parent $ObsDecimationSettings01 -name ADC_OBS_Decimation_Mode01 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode01
      
      set ADC_OBS_Data_Width01 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings01  -name ADC_OBS_Data_Width01 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width01
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings01 -name adc01_obs_aclk  -tclproc update_adc01_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc01_panel
    } else {
    	
      set ADC_Data_Type01 [ipgui::add_param $IPINST -parent $DataSettings01 -name ADC_Data_Type01 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type01
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type01

      set ADC_Decimation_Mode01 [ipgui::add_param $IPINST -parent $DataSettings01 -name ADC_Decimation_Mode01 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode01
      
      set ADC_Data_Width01 [ ipgui::add_param  $IPINST -parent $DataSettings01  -name ADC_Data_Width01 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width01
      ipgui::add_dynamic_text $IPINST -parent $DataSettings01 -name adc01_aclk  -tclproc update_adc01_aclk
      
      ipgui::add_row $IPINST -parent $adc01_panel
    }

    set MixerSettings01 [ipgui::add_group $IPINST -parent $adc01_panel -name MixerSettings01 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings01

    set ADC_Mixer_Type01 [ipgui::add_param $IPINST -parent $MixerSettings01 -name ADC_Mixer_Type01 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type01

    set MixerSettings [ipgui::add_group $IPINST -parent $MixerSettings01 -name MixerSettings -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings

    set ADC_Mixer_Mode01 [ipgui::add_param $IPINST -parent $MixerSettings01 -name ADC_Mixer_Mode01 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode01

    set ADC_NCO_Freq01 [ipgui::add_param $IPINST -parent $MixerSettings01 -name ADC_NCO_Freq01 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq01 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq01

    set ADC_NCO_Phase01 [ipgui::add_param $IPINST -parent $MixerSettings01 -name ADC_NCO_Phase01 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase01 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase01

    set ADC_Coarse_Mixer_Freq01 [ipgui::add_param $IPINST -parent $MixerSettings01 -name ADC_Coarse_Mixer_Freq01 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq01

    ipgui::add_row $IPINST -parent $adc01_panel

    set AnalogSettings01 [ipgui::add_group $IPINST -parent $adc01_panel -name AnalogSettings01 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings01

    set ADC_Nyquist01 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings01 -name ADC_Nyquist01]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist01

    set ADC_CalOpt_Mode01 [ipgui::add_param $IPINST -parent $AnalogSettings01 -name ADC_CalOpt_Mode01 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode01
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode01
    }

    # ****************************************************

    # ************** Slice 2 Tab *************************
    set ADC_Slice02_Enable [ipgui::add_param $IPINST -parent $adc02_panel -name ADC_Slice02_Enable]
    set ADC_Neg_Quadrature02 [ipgui::add_param $IPINST -parent $adc02_panel -name ADC_Neg_Quadrature02]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature02

    ipgui::add_row $IPINST -parent $adc02_panel

    set ADC_Dither02 [ipgui::add_param $IPINST -parent $adc02_panel -name ADC_Dither02]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal02 [ipgui::add_param $IPINST -parent $adc02_panel -name ADC_Bypass_BG_Cal02]
    }
	
	ipgui::add_row $IPINST -parent $adc02_panel
  
	#ADC Low Latency Enable and TDD Real Time Signals
	if {$deviceType == 3} {
		set ADC_RESERVED_1_02 [ipgui::add_param $IPINST -parent $adc02_panel -name ADC_RESERVED_1_02]
		set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_02
    }

    if {$deviceType != 0 && $deviceType != 1} {
		set ADC_TDD_RTS02 [ipgui::add_param $IPINST -parent $adc02_panel -name ADC_TDD_RTS02 -widget comboBox]
		set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS02
    }

    ipgui::add_row $IPINST -parent $adc02_panel

    set DataSettings02 [ipgui::add_group $IPINST -parent $adc02_panel -name DataSettings02 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings02
    
    if {$deviceType > 1} {
      set DecimationSettings02 [ipgui::add_panel $IPINST -parent $DataSettings02 -name DecimationSettings02 -layout vertical]
      set_property display_name "" $DecimationSettings02
      
      set MainDecimationSettings02 [ipgui::add_panel $IPINST -parent $DecimationSettings02 -name MainDecimationSettings02 -layout vertical]
      set_property display_name "" $MainDecimationSettings02
      
      set ADC_Data_Type02 [ipgui::add_param $IPINST -parent $MainDecimationSettings02 -name ADC_Data_Type02 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type02
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type02
    
      set ADC_Decimation_Mode02 [ipgui::add_param $IPINST -parent $MainDecimationSettings02 -name ADC_Decimation_Mode02 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode02
      
      set ADC_Data_Width02 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings02  -name ADC_Data_Width02 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width02
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings02 -name adc02_aclk  -tclproc update_adc02_aclk
      
      set ObsDecimationSettings02 [ipgui::add_group $IPINST -parent $DecimationSettings02 -name ObsDecimationSettings02 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings02
      set ADC_OBS02 [ipgui::add_param $IPINST -parent $ObsDecimationSettings02 -name ADC_OBS02]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS02
      set ADC_OBS_Decimation_Mode02 [ipgui::add_param $IPINST -parent $ObsDecimationSettings02 -name ADC_OBS_Decimation_Mode02 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode02
      
      set ADC_OBS_Data_Width02 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings02  -name ADC_OBS_Data_Width02 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width02
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings02 -name adc02_obs_aclk  -tclproc update_adc02_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc02_panel
    } else {
    	
      set ADC_Data_Type02 [ipgui::add_param $IPINST -parent $DataSettings02 -name ADC_Data_Type02 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type02
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type02

      set ADC_Decimation_Mode02 [ipgui::add_param $IPINST -parent $DataSettings02 -name ADC_Decimation_Mode02 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode02
      
      set ADC_Data_Width02 [ ipgui::add_param  $IPINST -parent $DataSettings02  -name ADC_Data_Width02 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width02
      ipgui::add_dynamic_text $IPINST -parent $DataSettings02 -name adc02_aclk  -tclproc update_adc02_aclk
      
      ipgui::add_row $IPINST -parent $adc02_panel
    }

    set MixerSettings02 [ipgui::add_group $IPINST -parent $adc02_panel -name MixerSettings02 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings02

    set ADC_Mixer_Type02 [ipgui::add_param $IPINST -parent $MixerSettings02 -name ADC_Mixer_Type02 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type02

    set ADC_Mixer_Mode02 [ipgui::add_param $IPINST -parent $MixerSettings02 -name ADC_Mixer_Mode02 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode02

    set ADC_NCO_Freq02 [ipgui::add_param $IPINST -parent $MixerSettings02 -name ADC_NCO_Freq02 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq02 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq02

    set ADC_NCO_Phase02 [ipgui::add_param $IPINST -parent $MixerSettings02 -name ADC_NCO_Phase02 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase02 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase02

    set ADC_Coarse_Mixer_Freq02 [ipgui::add_param $IPINST -parent $MixerSettings02 -name ADC_Coarse_Mixer_Freq02 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq02

    ipgui::add_row $IPINST -parent $adc02_panel

    set AnalogSettings02 [ipgui::add_group $IPINST -parent $adc02_panel -name AnalogSettings02 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings02

    set ADC_Nyquist02 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings02 -name ADC_Nyquist02]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist02

    set ADC_CalOpt_Mode02 [ipgui::add_param $IPINST -parent $AnalogSettings02 -name ADC_CalOpt_Mode02 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode02
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode02
    }

    # ****************************************************

    # ************** Slice 3 Tab *************************
    set ADC_Slice03_Enable [ipgui::add_param $IPINST -parent $adc03_panel -name ADC_Slice03_Enable]
    set ADC_Neg_Quadrature03 [ipgui::add_param $IPINST -parent $adc03_panel -name ADC_Neg_Quadrature03]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature03

    ipgui::add_row $IPINST -parent $adc03_panel

    set ADC_Dither03 [ipgui::add_param $IPINST -parent $adc03_panel -name ADC_Dither03]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal03 [ipgui::add_param $IPINST -parent $adc03_panel -name ADC_Bypass_BG_Cal03]
    }
	
	ipgui::add_row $IPINST -parent $adc03_panel
  
	#ADC Low Latency Enable and TDD Real Time Signals
	if {$deviceType == 3} {
		set ADC_RESERVED_1_03 [ipgui::add_param $IPINST -parent $adc03_panel -name ADC_RESERVED_1_03]
		set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_03
    }

    if {$deviceType != 0 && $deviceType != 1} {
      set ADC_TDD_RTS03 [ipgui::add_param $IPINST -parent $adc03_panel -name ADC_TDD_RTS03 -widget comboBox]
      set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS03
    }

    ipgui::add_row $IPINST -parent $adc03_panel

    set DataSettings03 [ipgui::add_group $IPINST -parent $adc03_panel -name DataSettings03 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings03
    
    if {$deviceType > 1} {
      set DecimationSettings03 [ipgui::add_panel $IPINST -parent $DataSettings03 -name DecimationSettings03 -layout vertical]
      set_property display_name "" $DecimationSettings03
      
      set MainDecimationSettings03 [ipgui::add_panel $IPINST -parent $DecimationSettings03 -name MainDecimationSettings03 -layout vertical]
      set_property display_name "" $MainDecimationSettings03
      
      set ADC_Data_Type03 [ipgui::add_param $IPINST -parent $MainDecimationSettings03 -name ADC_Data_Type03 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type03
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type03
    
      set ADC_Decimation_Mode03 [ipgui::add_param $IPINST -parent $MainDecimationSettings03 -name ADC_Decimation_Mode03 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode03
      
      set ADC_Data_Width03 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings03  -name ADC_Data_Width03 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width03
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings03 -name adc03_aclk  -tclproc update_adc03_aclk
      
      set ObsDecimationSettings03 [ipgui::add_group $IPINST -parent $DecimationSettings03 -name ObsDecimationSettings03 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings03
      set ADC_OBS03 [ipgui::add_param $IPINST -parent $ObsDecimationSettings03 -name ADC_OBS03]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS03
      set ADC_OBS_Decimation_Mode03 [ipgui::add_param $IPINST -parent $ObsDecimationSettings03 -name ADC_OBS_Decimation_Mode03 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode03
      
      set ADC_OBS_Data_Width03 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings03  -name ADC_OBS_Data_Width03 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width03
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings03 -name adc03_obs_aclk  -tclproc update_adc03_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc03_panel
    } else {
    	
      set ADC_Data_Type03 [ipgui::add_param $IPINST -parent $DataSettings03 -name ADC_Data_Type03 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type03
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type03

      set ADC_Decimation_Mode03 [ipgui::add_param $IPINST -parent $DataSettings03 -name ADC_Decimation_Mode03 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode03
      
      set ADC_Data_Width03 [ ipgui::add_param  $IPINST -parent $DataSettings03  -name ADC_Data_Width03 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width03
      ipgui::add_dynamic_text $IPINST -parent $DataSettings03 -name adc03_aclk  -tclproc update_adc03_aclk
      
      ipgui::add_row $IPINST -parent $adc03_panel
    }

    set MixerSettings03 [ipgui::add_group $IPINST -parent $adc03_panel -name MixerSettings03 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings03

    set ADC_Mixer_Type03 [ipgui::add_param $IPINST -parent $MixerSettings03 -name ADC_Mixer_Type03 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type03

    set ADC_Mixer_Mode03 [ipgui::add_param $IPINST -parent $MixerSettings03 -name ADC_Mixer_Mode03 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode03

    set ADC_NCO_Freq03 [ipgui::add_param $IPINST -parent $MixerSettings03 -name ADC_NCO_Freq03 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq03 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq03

    set ADC_NCO_Phase03 [ipgui::add_param $IPINST -parent $MixerSettings03 -name ADC_NCO_Phase03 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase03 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase03

    set ADC_Coarse_Mixer_Freq03 [ipgui::add_param $IPINST -parent $MixerSettings03 -name ADC_Coarse_Mixer_Freq03 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq03

    ipgui::add_row $IPINST -parent $adc03_panel

    set AnalogSettings03 [ipgui::add_group $IPINST -parent $adc03_panel -name AnalogSettings03 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings03

    set ADC_Nyquist03 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings03 -name ADC_Nyquist03]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist03

    set ADC_CalOpt_Mode03 [ipgui::add_param $IPINST -parent $AnalogSettings03 -name ADC_CalOpt_Mode03 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode03
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode03
    }

  }

  # ****************************************************

  # --------------------------------------------------------------------------------
  # -------------------------------- Tile 1 ----------------------------------------
  # --------------------------------------------------------------------------------
  set sliceNum [get_totalSlices 1 0 $device 0]

  # Creating Multi Tile Sync Group
  set ADC1_Multi_Sync [ipgui::add_group $IPINST -parent $adc1_tab -name ADC1_Multi_Sync -layout vertical]
  set_property display_name "Multi Tile Sync" $ADC1_Multi_Sync
  set ADC1_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $ADC1_Multi_Sync -name ADC1_Multi_Tile_Sync]
  set_property tooltip "This option will enable Multi Tile Sync for ADC Tile $adc1" $ADC1_Multi_Tile_Sync

  # Creating Multi Band Group
  set ADC1_Band_Group [ipgui::add_group $IPINST -parent $adc1_tab -name ADC1_Band_Group]
  set_property display_name "Converter Band Mode" $ADC1_Band_Group
  set ADC1_Band [ipgui::add_param $IPINST -parent $ADC1_Band_Group -name ADC1_Band -widget comboBox]

  # Creating Link Coupling Group
  set ADC1_Coupling [ipgui::add_group $IPINST -parent $adc1_tab -name ADC1_Coupling -layout vertical]
  set_property display_name "Link Coupling" $ADC1_Coupling
  set ADC1_Link_Coupling [ipgui::add_param $IPINST -widget comboBox -parent $ADC1_Coupling -name ADC1_Link_Coupling]
  # -------------------- End of Tile Panel --------------------

  ipgui::add_row $IPINST -parent $adc1_tab

  # Create a Group for the nested ADC tabs
  set ADC1Config [ipgui::add_group $IPINST -parent $adc1_tab -name ADC1Config -layout vertical]
  set_property display_name "Converter Configuration" $ADC1Config
  
  if {$sliceNum == 1} {
    set ADC_Slice10_Enable [ipgui::add_param $IPINST -parent $ADC1Config -name ADC_Slice10_Enable]
  }

  if {$sliceNum == 4 || $sliceNum == 0} {
    # Create the tabs for each slice within the Tile
    set slice10_tab [ipgui::add_group $IPINST -parent $ADC1Config -layout horizontal -name slice10_tab]
    set_property display_name "ADC Pair 0,1" $slice10_tab
  } else {
    # A page is not requires in the 4G configuration. Simply create a panel
    set slice10_tab [ipgui::add_panel $IPINST -parent $ADC1Config -layout horizontal -name slice10_tab]
    set_property display_name "ADC Pair 0,1" $slice10_tab
  }

  if {$sliceNum == 1} {
    set adc10_panel [ipgui::add_group $IPINST -parent $slice10_tab -name adc10_panel -layout horizontal]
    set_property display_name "DDC 0" $adc10_panel
    set adc11_panel [ipgui::add_group $IPINST -parent $slice10_tab -name adc11_panel -layout horizontal]
    set_property display_name "DDC 1" $adc11_panel
  } else {
    set adc10_panel [ipgui::add_group $IPINST -parent $slice10_tab -name adc10_panel -layout horizontal]
    set_property display_name "" $adc10_panel
    ipgui::add_static_text  $IPINST -name adc10_name -parent $adc10_panel -text "<font color=black><b> ADC 0 </b></font>"
    ipgui::add_row $IPINST -parent $adc10_panel
    set adc11_panel [ipgui::add_group $IPINST -parent $slice10_tab -name adc11_panel -layout horizontal]
    set_property display_name "" $adc11_panel
    ipgui::add_static_text  $IPINST -name adc11_name -parent $adc11_panel -text "<font color=black><b> ADC 1 </b></font>"
    ipgui::add_row $IPINST -parent $adc11_panel
  }

  # Adding a dummy panel so the second ADC panel doesn't stretch out too much
  set dummyPanel2 [ipgui::add_panel $IPINST -parent $slice10_tab -name dummyPanel2 -layout horizontal]
  set blank2 [ipgui::add_static_text  $IPINST -name blank2 -parent $dummyPanel2 -text " "]

  if {$sliceNum == 4 || $sliceNum == 0} {
    # Create the tab for each slice within the Tile
    set slice12_tab [ipgui::add_group $IPINST -parent $ADC1Config -layout horizontal -name slice12_tab]
    set_property display_name "ADC Pair 2,3" $slice12_tab

    set adc12_panel [ipgui::add_group $IPINST -parent $slice12_tab -name adc12_panel -layout horizontal]
    set_property display_name "" $adc12_panel
    ipgui::add_dynamic_text $IPINST -parent $adc12_panel -name adc12_name  -tclproc panel_name
    ipgui::add_row $IPINST -parent $adc12_panel
    set adc13_panel [ipgui::add_group $IPINST -parent $slice12_tab -name adc13_panel -layout horizontal]
    set_property display_name "" $adc13_panel
    ipgui::add_static_text  $IPINST -name adc13_name -parent $adc13_panel -text "<font color=black><b> ADC 3 </b></font>"
    ipgui::add_row $IPINST -parent $adc13_panel

    set dummyPanel3 [ipgui::add_panel $IPINST -parent $slice12_tab -name dummyPanel3 -layout horizontal]
    set blank3 [ipgui::add_static_text  $IPINST -name blank3 -parent $dummyPanel3 -text " "]
  }

  # ************** Slice 0 Tab *************************
  if {$sliceNum != 1} {
    set ADC_Slice10_Enable [ipgui::add_param $IPINST -parent $adc10_panel -name ADC_Slice10_Enable]
  }
  set ADC_Neg_Quadrature10 [ipgui::add_param $IPINST -parent $adc10_panel -name ADC_Neg_Quadrature10]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature10

  ipgui::add_row $IPINST -parent $adc10_panel

  set ADC_Dither10 [ipgui::add_param $IPINST -parent $adc10_panel -name ADC_Dither10]
  if {$deviceType == 0 || $deviceType == 1} {
    set ADC_Bypass_BG_Cal10 [ipgui::add_param $IPINST -parent $adc10_panel -name ADC_Bypass_BG_Cal10]
  }
  
  ipgui::add_row $IPINST -parent $adc10_panel
  
  #ADC Low Latency Enable and TDD Real Time Signals
  if {$deviceType == 3} {
	set ADC_RESERVED_1_10 [ipgui::add_param $IPINST -parent $adc10_panel -name ADC_RESERVED_1_10]
	set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_10
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set ADC_TDD_RTS10 [ipgui::add_param $IPINST -parent $adc10_panel -name ADC_TDD_RTS10 -widget comboBox]
    set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS10
  }

  ipgui::add_row $IPINST -parent $adc10_panel

  set DataSettings10 [ipgui::add_group $IPINST -parent $adc10_panel -name DataSettings10 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DataSettings10
  
  if {$deviceType > 1} {
  	set DecimationSettings10 [ipgui::add_panel $IPINST -parent $DataSettings10 -name DecimationSettings10 -layout vertical]
  	set_property display_name "" $DecimationSettings10
  	
  	set MainDecimationSettings10 [ipgui::add_panel $IPINST -parent $DecimationSettings10 -name MainDecimationSettings10 -layout vertical]
  	set_property display_name "" $MainDecimationSettings10
  	
  	set ADC_Data_Type10 [ipgui::add_param $IPINST -parent $MainDecimationSettings10 -name ADC_Data_Type10 -widget comboBox]
    set_property display_name "Digital Output Data" $ADC_Data_Type10
    set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type10
  
    set ADC_Decimation_Mode10 [ipgui::add_param $IPINST -parent $MainDecimationSettings10 -name ADC_Decimation_Mode10 -widget comboBox]
    set_property tooltip "Decimation factor" $ADC_Decimation_Mode10
    
    set ADC_Data_Width10 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings10  -name ADC_Data_Width10 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width10

    ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings10 -name adc10_aclk  -tclproc update_adc10_aclk
    
    set ObsDecimationSettings10 [ipgui::add_group $IPINST -parent $DecimationSettings10 -name ObsDecimationSettings10 -layout vertical -collapsed true]
    set_property display_name "Observation Channel" $ObsDecimationSettings10
    set ADC_OBS10 [ipgui::add_param $IPINST -parent $ObsDecimationSettings10 -name ADC_OBS10]
    set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS10
    set ADC_OBS_Decimation_Mode10 [ipgui::add_param $IPINST -parent $ObsDecimationSettings10 -name ADC_OBS_Decimation_Mode10 -widget comboBox]
    set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode10
    
    set ADC_OBS_Data_Width10 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings10  -name ADC_OBS_Data_Width10 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width10

    ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings10 -name adc10_obs_aclk  -tclproc update_adc10_obs_aclk

    ipgui::add_row $IPINST -parent $adc10_panel
  } else {
  	  
  	set ADC_Data_Type10 [ipgui::add_param $IPINST -parent $DataSettings10 -name ADC_Data_Type10 -widget comboBox]
    set_property display_name "Digital Output Data" $ADC_Data_Type10
    set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type10

    set ADC_Decimation_Mode10 [ipgui::add_param $IPINST -parent $DataSettings10 -name ADC_Decimation_Mode10 -widget comboBox]
    set_property tooltip "Decimation factor" $ADC_Decimation_Mode10
    
    set ADC_Data_Width10 [ ipgui::add_param  $IPINST -parent $DataSettings10  -name ADC_Data_Width10 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width10
    ipgui::add_dynamic_text $IPINST -parent $DataSettings10 -name adc10_aclk  -tclproc update_adc10_aclk
    
    ipgui::add_row $IPINST -parent $adc10_panel
  }

  set MixerSettings10 [ipgui::add_group $IPINST -parent $adc10_panel -name MixerSettings10 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $MixerSettings10

  set ADC_Mixer_Type10 [ipgui::add_param $IPINST -parent $MixerSettings10 -name ADC_Mixer_Type10 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type10

  set ADC_Mixer_Mode10 [ipgui::add_param $IPINST -parent $MixerSettings10 -name ADC_Mixer_Mode10 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode10

  set ADC_NCO_Freq10 [ipgui::add_param $IPINST -parent $MixerSettings10 -name ADC_NCO_Freq10 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq10 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq10

  set ADC_NCO_Phase10 [ipgui::add_param $IPINST -parent $MixerSettings10 -name ADC_NCO_Phase10 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase10 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase10

  set ADC_Coarse_Mixer_Freq10 [ipgui::add_param $IPINST -parent $MixerSettings10 -name ADC_Coarse_Mixer_Freq10 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq10

  ipgui::add_row $IPINST -parent $adc10_panel

  set AnalogSettings10 [ipgui::add_group $IPINST -parent $adc10_panel -name AnalogSettings10 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $AnalogSettings10

  # Nyquist option
  set ADC_Nyquist10 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings10 -name ADC_Nyquist10]
  set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist10

  set ADC_CalOpt_Mode10 [ipgui::add_param $IPINST -parent $AnalogSettings10 -name ADC_CalOpt_Mode10 -widget comboBox]
  if {$deviceType != 0 && $deviceType != 1} {
    set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode10
  } else {
    set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode10
  }

  # ****************************************************
  if {$sliceNum == 1 || $sliceNum == 2} {
    # ************** Slice 2 Tab *************************
    if {$sliceNum == 2} {
      set ADC_Slice12_Enable [ipgui::add_param $IPINST -parent $adc11_panel -name ADC_Slice12_Enable]
    }
    set ADC_Neg_Quadrature12 [ipgui::add_param $IPINST -parent $adc11_panel -name ADC_Neg_Quadrature12]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature12
    
    ipgui::add_row $IPINST -parent $adc11_panel
    
    set ADC_Dither12 [ipgui::add_param $IPINST -parent $adc11_panel -name ADC_Dither12]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal12 [ipgui::add_param $IPINST -parent $adc11_panel -name ADC_Bypass_BG_Cal12]
    }
    
    ipgui::add_row $IPINST -parent $adc11_panel
    
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
      set ADC_RESERVED_1_12 [ipgui::add_param $IPINST -parent $adc11_panel -name ADC_RESERVED_1_12]
      set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_12
    }
    
    if {$deviceType != 0 && $deviceType != 1} {
      set ADC_TDD_RTS12 [ipgui::add_param $IPINST -parent $adc11_panel -name ADC_TDD_RTS12 -widget comboBox]
      set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS12
    }

    ipgui::add_row $IPINST -parent $adc11_panel

    set DataSettings12 [ipgui::add_group $IPINST -parent $adc11_panel -name DataSettings12 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings12
    
    if {$deviceType > 1} {
      set DecimationSettings12 [ipgui::add_panel $IPINST -parent $DataSettings12 -name DecimationSettings12 -layout vertical]
      set_property display_name "" $DecimationSettings12
      
      set MainDecimationSettings12 [ipgui::add_panel $IPINST -parent $DecimationSettings12 -name MainDecimationSettings12 -layout vertical]
      set_property display_name "" $MainDecimationSettings12
      
      set ADC_Data_Type12 [ipgui::add_param $IPINST -parent $MainDecimationSettings12 -name ADC_Data_Type12 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type12
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type12
    
      set ADC_Decimation_Mode12 [ipgui::add_param $IPINST -parent $MainDecimationSettings12 -name ADC_Decimation_Mode12 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode12
      
      set ADC_Data_Width12 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings12  -name ADC_Data_Width12 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width12
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings12 -name adc12_aclk  -tclproc update_adc12_aclk
      
      set ObsDecimationSettings12 [ipgui::add_group $IPINST -parent $DecimationSettings12 -name ObsDecimationSettings12 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings12
      set ADC_OBS12 [ipgui::add_param $IPINST -parent $ObsDecimationSettings12 -name ADC_OBS12]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS12
      set ADC_OBS_Decimation_Mode12 [ipgui::add_param $IPINST -parent $ObsDecimationSettings12 -name ADC_OBS_Decimation_Mode12 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode12
      
      set ADC_OBS_Data_Width12 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings12  -name ADC_OBS_Data_Width12 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width12
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings12 -name adc12_obs_aclk  -tclproc update_adc12_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc11_panel
    } else {
    	
      set ADC_Data_Type12 [ipgui::add_param $IPINST -parent $DataSettings12 -name ADC_Data_Type12 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type12
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type12

      set ADC_Decimation_Mode12 [ipgui::add_param $IPINST -parent $DataSettings12 -name ADC_Decimation_Mode12 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode12
      
      set ADC_Data_Width12 [ ipgui::add_param  $IPINST -parent $DataSettings12  -name ADC_Data_Width12 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width12
      ipgui::add_dynamic_text $IPINST -parent $DataSettings12 -name adc12_aclk  -tclproc update_adc12_aclk
      
      ipgui::add_row $IPINST -parent $adc11_panel
    }

    set MixerSettings12 [ipgui::add_group $IPINST -parent $adc11_panel -name MixerSettings12 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings12

    set ADC_Mixer_Type12 [ipgui::add_param $IPINST -parent $MixerSettings12 -name ADC_Mixer_Type12 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type12

    set ADC_Mixer_Mode12 [ipgui::add_param $IPINST -parent $MixerSettings12 -name ADC_Mixer_Mode12 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode12

    set ADC_NCO_Freq12 [ipgui::add_param $IPINST -parent $MixerSettings12 -name ADC_NCO_Freq12 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq12 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq12

    set ADC_NCO_Phase12 [ipgui::add_param $IPINST -parent $MixerSettings12 -name ADC_NCO_Phase12 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase12 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase12

    set ADC_Coarse_Mixer_Freq12 [ipgui::add_param $IPINST -parent $MixerSettings12 -name ADC_Coarse_Mixer_Freq12 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq12

    ipgui::add_row $IPINST -parent $adc11_panel

    set AnalogSettings12 [ipgui::add_group $IPINST -parent $adc11_panel -name AnalogSettings12 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings12

    # Nyquist option
    set ADC_Nyquist12 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings12 -name ADC_Nyquist12]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist12

    set ADC_CalOpt_Mode12 [ipgui::add_param $IPINST -parent $AnalogSettings12 -name ADC_CalOpt_Mode12 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode12
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode12
    }

    # ****************************************************
  } elseif {$sliceNum == 4 || $sliceNum == 0} {
    # ************** Slice 1 Tab *************************
    set ADC_Slice11_Enable [ipgui::add_param $IPINST -parent $adc11_panel -name ADC_Slice11_Enable]
    set ADC_Neg_Quadrature11 [ipgui::add_param $IPINST -parent $adc11_panel -name ADC_Neg_Quadrature11]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature11

    ipgui::add_row $IPINST -parent $adc11_panel

    set ADC_Dither11 [ipgui::add_param $IPINST -parent $adc11_panel -name ADC_Dither11]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal11 [ipgui::add_param $IPINST -parent $adc11_panel -name ADC_Bypass_BG_Cal11]
    }
	
	ipgui::add_row $IPINST -parent $adc11_panel
  
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
		set ADC_RESERVED_1_11 [ipgui::add_param $IPINST -parent $adc11_panel -name ADC_RESERVED_1_11]
		set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_11
    }
	
    if {$deviceType != 0 && $deviceType != 1} {
      set ADC_TDD_RTS11 [ipgui::add_param $IPINST -parent $adc11_panel -name ADC_TDD_RTS11 -widget comboBox]
      set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS11
    }

    ipgui::add_row $IPINST -parent $adc11_panel

    set DataSettings11 [ipgui::add_group $IPINST -parent $adc11_panel -name DataSettings11 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings11
    
    if {$deviceType > 1} {
      set DecimationSettings11 [ipgui::add_panel $IPINST -parent $DataSettings11 -name DecimationSettings11 -layout vertical]
      set_property display_name "" $DecimationSettings11
      
      set MainDecimationSettings11 [ipgui::add_panel $IPINST -parent $DecimationSettings11 -name MainDecimationSettings11 -layout vertical]
      set_property display_name "" $MainDecimationSettings11
      
      set ADC_Data_Type11 [ipgui::add_param $IPINST -parent $MainDecimationSettings11 -name ADC_Data_Type11 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type11
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type11
    
      set ADC_Decimation_Mode11 [ipgui::add_param $IPINST -parent $MainDecimationSettings11 -name ADC_Decimation_Mode11 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode11
      
      set ADC_Data_Width11 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings11  -name ADC_Data_Width11 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width11
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings11 -name adc11_aclk  -tclproc update_adc11_aclk
      
      set ObsDecimationSettings11 [ipgui::add_group $IPINST -parent $DecimationSettings11 -name ObsDecimationSettings11 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings11
      set ADC_OBS11 [ipgui::add_param $IPINST -parent $ObsDecimationSettings11 -name ADC_OBS11]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS11
      set ADC_OBS_Decimation_Mode11 [ipgui::add_param $IPINST -parent $ObsDecimationSettings11 -name ADC_OBS_Decimation_Mode11 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode11
      
      set ADC_OBS_Data_Width11 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings11  -name ADC_OBS_Data_Width11 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width11
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings11 -name adc11_obs_aclk  -tclproc update_adc11_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc11_panel
    } else {
    	
      set ADC_Data_Type11 [ipgui::add_param $IPINST -parent $DataSettings11 -name ADC_Data_Type11 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type11
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type11

      set ADC_Decimation_Mode11 [ipgui::add_param $IPINST -parent $DataSettings11 -name ADC_Decimation_Mode11 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode11
      
      set ADC_Data_Width11 [ ipgui::add_param  $IPINST -parent $DataSettings11  -name ADC_Data_Width11 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width11
      ipgui::add_dynamic_text $IPINST -parent $DataSettings11 -name adc11_aclk  -tclproc update_adc11_aclk
      
      ipgui::add_row $IPINST -parent $adc11_panel
    }

    set MixerSettings11 [ipgui::add_group $IPINST -parent $adc11_panel -name MixerSettings11 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings11

    set ADC_Mixer_Type11 [ipgui::add_param $IPINST -parent $MixerSettings11 -name ADC_Mixer_Type11 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type11

    set ADC_Mixer_Mode11 [ipgui::add_param $IPINST -parent $MixerSettings11 -name ADC_Mixer_Mode11 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode11

    set ADC_NCO_Freq11 [ipgui::add_param $IPINST -parent $MixerSettings11 -name ADC_NCO_Freq11 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq11 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq11

    set ADC_NCO_Phase11 [ipgui::add_param $IPINST -parent $MixerSettings11 -name ADC_NCO_Phase11 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase11 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase11

    set ADC_Coarse_Mixer_Freq11 [ipgui::add_param $IPINST -parent $MixerSettings11 -name ADC_Coarse_Mixer_Freq11 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq11

    ipgui::add_row $IPINST -parent $adc11_panel

    set AnalogSettings11 [ipgui::add_group $IPINST -parent $adc11_panel -name AnalogSettings11 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings11

    # Nyquist option
    set ADC_Nyquist11 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings11 -name ADC_Nyquist11]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist11

    set ADC_CalOpt_Mode11 [ipgui::add_param $IPINST -parent $AnalogSettings11 -name ADC_CalOpt_Mode11 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode11
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode11
    }

    # ****************************************************

    # ************** Slice 2 Tab *************************
    set ADC_Slice12_Enable [ipgui::add_param $IPINST -parent $adc12_panel -name ADC_Slice12_Enable]
    set ADC_Neg_Quadrature12 [ipgui::add_param $IPINST -parent $adc12_panel -name ADC_Neg_Quadrature12]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature12

    ipgui::add_row $IPINST -parent $adc12_panel

    set ADC_Dither12 [ipgui::add_param $IPINST -parent $adc12_panel -name ADC_Dither12]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal12 [ipgui::add_param $IPINST -parent $adc12_panel -name ADC_Bypass_BG_Cal12]
    }
	
	ipgui::add_row $IPINST -parent $adc12_panel
	
	#ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
		set ADC_RESERVED_1_12 [ipgui::add_param $IPINST -parent $adc12_panel -name ADC_RESERVED_1_12]
		set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_12
    }

    if {$deviceType != 0 && $deviceType != 1} {
      set ADC_TDD_RTS12 [ipgui::add_param $IPINST -parent $adc12_panel -name ADC_TDD_RTS12 -widget comboBox]
      set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS12
    }

    ipgui::add_row $IPINST -parent $adc12_panel

    set DataSettings12 [ipgui::add_group $IPINST -parent $adc12_panel -name DataSettings12 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings12
    
    if {$deviceType > 1} {
      set DecimationSettings12 [ipgui::add_panel $IPINST -parent $DataSettings12 -name DecimationSettings12 -layout vertical]
      set_property display_name "" $DecimationSettings12
      
      set MainDecimationSettings12 [ipgui::add_panel $IPINST -parent $DecimationSettings12 -name MainDecimationSettings12 -layout vertical]
      set_property display_name "" $MainDecimationSettings12
      
      set ADC_Data_Type12 [ipgui::add_param $IPINST -parent $MainDecimationSettings12 -name ADC_Data_Type12 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type12
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type12
    
      set ADC_Decimation_Mode12 [ipgui::add_param $IPINST -parent $MainDecimationSettings12 -name ADC_Decimation_Mode12 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode12
      
      set ADC_Data_Width12 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings12  -name ADC_Data_Width12 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width12
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings12 -name adc12_aclk  -tclproc update_adc12_aclk
      
      set ObsDecimationSettings12 [ipgui::add_group $IPINST -parent $DecimationSettings12 -name ObsDecimationSettings12 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings12
      set ADC_OBS12 [ipgui::add_param $IPINST -parent $ObsDecimationSettings12 -name ADC_OBS12]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS12
      set ADC_OBS_Decimation_Mode12 [ipgui::add_param $IPINST -parent $ObsDecimationSettings12 -name ADC_OBS_Decimation_Mode12 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode12
      
      set ADC_OBS_Data_Width12 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings12  -name ADC_OBS_Data_Width12 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width12
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings12 -name adc12_obs_aclk  -tclproc update_adc12_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc12_panel
    } else {
    	
      set ADC_Data_Type12 [ipgui::add_param $IPINST -parent $DataSettings12 -name ADC_Data_Type12 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type12
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type12

      set ADC_Decimation_Mode12 [ipgui::add_param $IPINST -parent $DataSettings12 -name ADC_Decimation_Mode12 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode12
      
      set ADC_Data_Width12 [ ipgui::add_param  $IPINST -parent $DataSettings12  -name ADC_Data_Width12 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width12
      ipgui::add_dynamic_text $IPINST -parent $DataSettings12 -name adc12_aclk  -tclproc update_adc12_aclk
      
      ipgui::add_row $IPINST -parent $adc12_panel
    }

    set MixerSettings12 [ipgui::add_group $IPINST -parent $adc12_panel -name MixerSettings12 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings12

    set ADC_Mixer_Type12 [ipgui::add_param $IPINST -parent $MixerSettings12 -name ADC_Mixer_Type12 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type12

    set ADC_Mixer_Mode12 [ipgui::add_param $IPINST -parent $MixerSettings12 -name ADC_Mixer_Mode12 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode12

    set ADC_NCO_Freq12 [ipgui::add_param $IPINST -parent $MixerSettings12 -name ADC_NCO_Freq12 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq12 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq12

    set ADC_NCO_Phase12 [ipgui::add_param $IPINST -parent $MixerSettings12 -name ADC_NCO_Phase12 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase12 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase12

    set ADC_Coarse_Mixer_Freq12 [ipgui::add_param $IPINST -parent $MixerSettings12 -name ADC_Coarse_Mixer_Freq12 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq12

    ipgui::add_row $IPINST -parent $adc12_panel

    set AnalogSettings12 [ipgui::add_group $IPINST -parent $adc12_panel -name AnalogSettings12 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings12

    # Nyquist option
    set ADC_Nyquist12 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings12 -name ADC_Nyquist12]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist12

    set ADC_CalOpt_Mode12 [ipgui::add_param $IPINST -parent $AnalogSettings12 -name ADC_CalOpt_Mode12 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode12
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode12
    }

    # ****************************************************

    # ************** Slice 3 Tab *************************
    set ADC_Slice13_Enable [ipgui::add_param $IPINST -parent $adc13_panel -name ADC_Slice13_Enable]
    set ADC_Neg_Quadrature13 [ipgui::add_param $IPINST -parent $adc13_panel -name ADC_Neg_Quadrature13]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature13

    ipgui::add_row $IPINST -parent $adc13_panel

    set ADC_Dither13 [ipgui::add_param $IPINST -parent $adc13_panel -name ADC_Dither13]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal13 [ipgui::add_param $IPINST -parent $adc13_panel -name ADC_Bypass_BG_Cal13]
    }
	
	ipgui::add_row $IPINST -parent $adc13_panel
	
	#ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
		set ADC_RESERVED_1_13 [ipgui::add_param $IPINST -parent $adc13_panel -name ADC_RESERVED_1_13]
		set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_13
    }

    if {$deviceType != 0 && $deviceType != 1} {
      set ADC_TDD_RTS13 [ipgui::add_param $IPINST -parent $adc13_panel -name ADC_TDD_RTS13 -widget comboBox]
      set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS13
    }

    ipgui::add_row $IPINST -parent $adc13_panel

    set DataSettings13 [ipgui::add_group $IPINST -parent $adc13_panel -name DataSettings13 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings13

    ipgui::add_row $IPINST -parent $adc13_panel
    
    if {$deviceType > 1} {
      set DecimationSettings13 [ipgui::add_panel $IPINST -parent $DataSettings13 -name DecimationSettings13 -layout vertical]
      set_property display_name "" $DecimationSettings13
      
      set MainDecimationSettings13 [ipgui::add_panel $IPINST -parent $DecimationSettings13 -name MainDecimationSettings13 -layout vertical]
      set_property display_name "" $MainDecimationSettings13
      
      set ADC_Data_Type13 [ipgui::add_param $IPINST -parent $MainDecimationSettings13 -name ADC_Data_Type13 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type13
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type13
    
      set ADC_Decimation_Mode13 [ipgui::add_param $IPINST -parent $MainDecimationSettings13 -name ADC_Decimation_Mode13 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode13
      
      set ADC_Data_Width13 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings13  -name ADC_Data_Width13 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width13
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings13 -name adc13_aclk  -tclproc update_adc13_aclk
      
      set ObsDecimationSettings13 [ipgui::add_group $IPINST -parent $DecimationSettings13 -name ObsDecimationSettings13 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings13
      set ADC_OBS13 [ipgui::add_param $IPINST -parent $ObsDecimationSettings13 -name ADC_OBS13]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS13
      set ADC_OBS_Decimation_Mode13 [ipgui::add_param $IPINST -parent $ObsDecimationSettings13 -name ADC_OBS_Decimation_Mode13 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode13
      
      set ADC_OBS_Data_Width13 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings13  -name ADC_OBS_Data_Width13 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width13
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings13 -name adc13_obs_aclk  -tclproc update_adc13_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc13_panel
    } else {
    	
      set ADC_Data_Type13 [ipgui::add_param $IPINST -parent $DataSettings13 -name ADC_Data_Type13 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type13
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type13

      set ADC_Decimation_Mode13 [ipgui::add_param $IPINST -parent $DataSettings13 -name ADC_Decimation_Mode13 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode13
      
      set ADC_Data_Width13 [ ipgui::add_param  $IPINST -parent $DataSettings13  -name ADC_Data_Width13 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width13
      ipgui::add_dynamic_text $IPINST -parent $DataSettings13 -name adc13_aclk  -tclproc update_adc13_aclk
      
      ipgui::add_row $IPINST -parent $adc13_panel
    }

    set MixerSettings13 [ipgui::add_group $IPINST -parent $adc13_panel -name MixerSettings13 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings13

    set ADC_Mixer_Type13 [ipgui::add_param $IPINST -parent $MixerSettings13 -name ADC_Mixer_Type13 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type13

    set ADC_Mixer_Mode13 [ipgui::add_param $IPINST -parent $MixerSettings13 -name ADC_Mixer_Mode13 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode13

    set ADC_NCO_Freq13 [ipgui::add_param $IPINST -parent $MixerSettings13 -name ADC_NCO_Freq13 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq13 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq13

    set ADC_NCO_Phase13 [ipgui::add_param $IPINST -parent $MixerSettings13 -name ADC_NCO_Phase13 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase13 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase13

    set ADC_Coarse_Mixer_Freq13 [ipgui::add_param $IPINST -parent $MixerSettings13 -name ADC_Coarse_Mixer_Freq13 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq13

    ipgui::add_row $IPINST -parent $adc13_panel

    set AnalogSettings13 [ipgui::add_group $IPINST -parent $adc13_panel -name AnalogSettings13 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings13

    # Nyquist option
    set ADC_Nyquist13 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings13 -name ADC_Nyquist13]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist13

    set ADC_CalOpt_Mode13 [ipgui::add_param $IPINST -parent $AnalogSettings13 -name ADC_CalOpt_Mode13 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode13
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode13
    }

  }

  # ****************************************************

  # --------------------------------------------------------------------------------
  # -------------------------------- Tile 2 ----------------------------------------
  # --------------------------------------------------------------------------------
  set sliceNum [get_totalSlices 2 0 $device 0]
  # Creating Multi Tile Sync Group
  set ADC2_Multi_Sync [ipgui::add_group $IPINST -parent $adc2_tab -name ADC2_Multi_Sync -layout vertical]
  set_property display_name "Multi Tile Sync" $ADC2_Multi_Sync
  set ADC2_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $ADC2_Multi_Sync -name ADC2_Multi_Tile_Sync]
  set_property tooltip "This option will enable Multi Tile Sync for ADC Tile $adc2" $ADC2_Multi_Tile_Sync

  # Creating Multi Band Group
  set ADC2_Band_Group [ipgui::add_group $IPINST -parent $adc2_tab -name ADC2_Band_Group]
  set_property display_name "Converter Band Mode" $ADC2_Band_Group
  set ADC2_Band [ipgui::add_param $IPINST -parent $ADC2_Band_Group -name ADC2_Band -widget comboBox]

  # Creating Link Coupling Group
  set ADC2_Coupling [ipgui::add_group $IPINST -parent $adc2_tab -name ADC2_Coupling -layout vertical]
  set_property display_name "Link Coupling" $ADC2_Coupling
  set ADC2_Link_Coupling [ipgui::add_param $IPINST -widget comboBox -parent $ADC2_Coupling -name ADC2_Link_Coupling]
  # -------------------- End of Tile Panel --------------------

  ipgui::add_row $IPINST -parent $adc2_tab

  # Create a Group for the nested ADC tabs
  set ADC2Config [ipgui::add_group $IPINST -parent $adc2_tab -name ADC2Config -layout vertical]
  set_property display_name "Converter Configuration" $ADC2Config
  
  if {$sliceNum == 1} {
    set ADC_Slice20_Enable [ipgui::add_param $IPINST -parent $ADC2Config -name ADC_Slice20_Enable]
  }

  if {$sliceNum == 1 || $sliceNum == 2} {
    # A page is not requires in the 4G configuration. Simply create a panel
    set slice20_tab [ipgui::add_panel $IPINST -parent $ADC2Config -layout horizontal -name slice20_tab]
    set_property display_name "ADC Pair 0,1" $slice20_tab
  } else {
    # Create the tabs for each slice within the Tile
    set slice20_tab [ipgui::add_page $IPINST -parent $ADC2Config -layout horizontal -name slice20_tab]
    set_property display_name "ADC Pair 0,1" $slice20_tab
  }

  if {$sliceNum == 1} {
    set adc20_panel [ipgui::add_group $IPINST -parent $slice20_tab -name adc20_panel -layout horizontal]
    set_property display_name "DDC 0" $adc20_panel
    set adc21_panel [ipgui::add_group $IPINST -parent $slice20_tab -name adc21_panel -layout horizontal]
    set_property display_name "DDC 1" $adc21_panel
  } else {
    set adc20_panel [ipgui::add_group $IPINST -parent $slice20_tab -name adc20_panel -layout horizontal]
    set_property display_name "ADC 0" $adc20_panel
    set adc21_panel [ipgui::add_group $IPINST -parent $slice20_tab -name adc21_panel -layout horizontal]
    set_property display_name "ADC 1" $adc21_panel
  }

  set dummyPanel4 [ipgui::add_panel $IPINST -parent $slice20_tab -name dummyPanel4 -layout horizontal]
  set blank4 [ipgui::add_static_text  $IPINST -name blank4 -parent $dummyPanel4 -text " "]

  if {$sliceNum == 4 || $sliceNum == 0} {
    # Create the tab for each slice within the Tile
    set slice22_tab [ipgui::add_page $IPINST -parent $ADC2Config -layout horizontal -name slice22_tab]
    set_property display_name "ADC Pair 2,3" $slice22_tab

    set adc22_panel [ipgui::add_group $IPINST -parent $slice22_tab -name adc22_panel -layout horizontal]
    set_property display_name "ADC 2" $adc22_panel
    set adc23_panel [ipgui::add_group $IPINST -parent $slice22_tab -name adc23_panel -layout horizontal]
    set_property display_name "ADC 3" $adc23_panel

    set dummyPanel5 [ipgui::add_panel $IPINST -parent $slice22_tab -name dummyPanel5 -layout horizontal]
    set blank5 [ipgui::add_static_text  $IPINST -name blank5 -parent $dummyPanel5 -text " "]
  }

  # ************** Slice 0 Tab *************************
  if {$sliceNum != 1} {
    set ADC_Slice20_Enable [ipgui::add_param $IPINST -parent $adc20_panel -name ADC_Slice20_Enable]
  }
  set ADC_Neg_Quadrature20 [ipgui::add_param $IPINST -parent $adc20_panel -name ADC_Neg_Quadrature20]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature20
  
  ipgui::add_row $IPINST -parent $adc20_panel

  set ADC_Dither20 [ipgui::add_param $IPINST -parent $adc20_panel -name ADC_Dither20]
  if {$deviceType == 0 || $deviceType == 1} {
    set ADC_Bypass_BG_Cal20 [ipgui::add_param $IPINST -parent $adc20_panel -name ADC_Bypass_BG_Cal20]
  }
  
  ipgui::add_row $IPINST -parent $adc20_panel
  
  #ADC Low Latency Enable and TDD Real Time Signals
  if {$deviceType == 3} {
	set ADC_RESERVED_1_20 [ipgui::add_param $IPINST -parent $adc20_panel -name ADC_RESERVED_1_20]
	set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_20
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set ADC_TDD_RTS20 [ipgui::add_param $IPINST -parent $adc20_panel -name ADC_TDD_RTS20 -widget comboBox]
    set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS20
  }

  ipgui::add_row $IPINST -parent $adc20_panel

  set DataSettings20 [ipgui::add_group $IPINST -parent $adc20_panel -name DataSettings20 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DataSettings20
  
  if {$deviceType > 1} {
  	set DecimationSettings20 [ipgui::add_panel $IPINST -parent $DataSettings20 -name DecimationSettings20 -layout vertical]
  	set_property display_name "" $DecimationSettings20
  	
  	set MainDecimationSettings20 [ipgui::add_panel $IPINST -parent $DecimationSettings20 -name MainDecimationSettings20 -layout vertical]
  	set_property display_name "" $MainDecimationSettings20
  	
  	set ADC_Data_Type20 [ipgui::add_param $IPINST -parent $MainDecimationSettings20 -name ADC_Data_Type20 -widget comboBox]
    set_property display_name "Digital Output Data" $ADC_Data_Type20
    set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type20
  
    set ADC_Decimation_Mode20 [ipgui::add_param $IPINST -parent $MainDecimationSettings20 -name ADC_Decimation_Mode20 -widget comboBox]
    set_property tooltip "Decimation factor" $ADC_Decimation_Mode20
    
    set ADC_Data_Width20 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings20  -name ADC_Data_Width20 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width20

    ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings20 -name adc20_aclk  -tclproc update_adc20_aclk
    
    set ObsDecimationSettings20 [ipgui::add_group $IPINST -parent $DecimationSettings20 -name ObsDecimationSettings20 -layout vertical -collapsed true]
    set_property display_name "Observation Channel" $ObsDecimationSettings20
    set ADC_OBS20 [ipgui::add_param $IPINST -parent $ObsDecimationSettings20 -name ADC_OBS20]
    set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS20
    set ADC_OBS_Decimation_Mode20 [ipgui::add_param $IPINST -parent $ObsDecimationSettings20 -name ADC_OBS_Decimation_Mode20 -widget comboBox]
    set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode20
    
    set ADC_OBS_Data_Width20 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings20  -name ADC_OBS_Data_Width20 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width20

    ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings20 -name adc20_obs_aclk  -tclproc update_adc20_obs_aclk

    ipgui::add_row $IPINST -parent $adc20_panel
  } else {
  	  
  	set ADC_Data_Type20 [ipgui::add_param $IPINST -parent $DataSettings20 -name ADC_Data_Type20 -widget comboBox]
    set_property display_name "Digital Output Data" $ADC_Data_Type20
    set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type20

    set ADC_Decimation_Mode20 [ipgui::add_param $IPINST -parent $DataSettings20 -name ADC_Decimation_Mode20 -widget comboBox]
    set_property tooltip "Decimation factor" $ADC_Decimation_Mode20
    
    set ADC_Data_Width20 [ ipgui::add_param  $IPINST -parent $DataSettings20  -name ADC_Data_Width20 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width20
    ipgui::add_dynamic_text $IPINST -parent $DataSettings20 -name adc20_aclk  -tclproc update_adc20_aclk
    
    ipgui::add_row $IPINST -parent $adc20_panel
  }

  set MixerSettings20 [ipgui::add_group $IPINST -parent $adc20_panel -name MixerSettings20 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $MixerSettings20

  set ADC_Mixer_Type20 [ipgui::add_param $IPINST -parent $MixerSettings20 -name ADC_Mixer_Type20 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type20

  set ADC_Mixer_Mode20 [ipgui::add_param $IPINST -parent $MixerSettings20 -name ADC_Mixer_Mode20 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode20

  set ADC_NCO_Freq20 [ipgui::add_param $IPINST -parent $MixerSettings20 -name ADC_NCO_Freq20 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq20 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq20

  set ADC_NCO_Phase20 [ipgui::add_param $IPINST -parent $MixerSettings20 -name ADC_NCO_Phase20 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase20 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase20

  set ADC_Coarse_Mixer_Freq20 [ipgui::add_param $IPINST -parent $MixerSettings20 -name ADC_Coarse_Mixer_Freq20 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq20

  ipgui::add_row $IPINST -parent $adc20_panel

  set AnalogSettings20 [ipgui::add_group $IPINST -parent $adc20_panel -name AnalogSettings20 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $AnalogSettings20

  # Nyquist option
  set ADC_Nyquist20 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings20 -name ADC_Nyquist20]
  set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist20

  set ADC_CalOpt_Mode20 [ipgui::add_param $IPINST -parent $AnalogSettings20 -name ADC_CalOpt_Mode20 -widget comboBox]
  if {$deviceType != 0 && $deviceType != 1} {
    set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode20
  } else {
    set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode20
  }

  # ****************************************************
  if {$sliceNum == 1 || $sliceNum == 2} {
    # ************** Slice 2 Tab *************************
    if {$sliceNum == 2} {
      set ADC_Slice22_Enable [ipgui::add_param $IPINST -parent $adc21_panel -name ADC_Slice22_Enable]
    }
    set ADC_Neg_Quadrature22 [ipgui::add_param $IPINST -parent $adc21_panel -name ADC_Neg_Quadrature22]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature22
    
    ipgui::add_row $IPINST -parent $adc21_panel
    
    set ADC_Dither22 [ipgui::add_param $IPINST -parent $adc21_panel -name ADC_Dither22]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal22 [ipgui::add_param $IPINST -parent $adc21_panel -name ADC_Bypass_BG_Cal22]
    }
	
	ipgui::add_row $IPINST -parent $adc21_panel
    
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
      set ADC_RESERVED_1_22 [ipgui::add_param $IPINST -parent $adc21_panel -name ADC_RESERVED_1_22]
      set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_22
    }
    
    if {$deviceType != 0 && $deviceType != 1} {
      set ADC_TDD_RTS22 [ipgui::add_param $IPINST -parent $adc21_panel -name ADC_TDD_RTS22 -widget comboBox]
      set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS22
    }

    ipgui::add_row $IPINST -parent $adc21_panel

    set DataSettings22 [ipgui::add_group $IPINST -parent $adc21_panel -name DataSettings22 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings22
    
    if {$deviceType > 1} {
      set DecimationSettings22 [ipgui::add_panel $IPINST -parent $DataSettings22 -name DecimationSettings22 -layout vertical]
      set_property display_name "" $DecimationSettings22
      
      set MainDecimationSettings22 [ipgui::add_panel $IPINST -parent $DecimationSettings22 -name MainDecimationSettings22 -layout vertical]
      set_property display_name "" $MainDecimationSettings22
      
      set ADC_Data_Type22 [ipgui::add_param $IPINST -parent $MainDecimationSettings22 -name ADC_Data_Type22 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type22
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type22
    
      set ADC_Decimation_Mode22 [ipgui::add_param $IPINST -parent $MainDecimationSettings22 -name ADC_Decimation_Mode22 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode22
      
      set ADC_Data_Width22 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings22  -name ADC_Data_Width22 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width22
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings22 -name adc22_aclk  -tclproc update_adc22_aclk
      
      set ObsDecimationSettings22 [ipgui::add_group $IPINST -parent $DecimationSettings22 -name ObsDecimationSettings22 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings22
      set ADC_OBS22 [ipgui::add_param $IPINST -parent $ObsDecimationSettings22 -name ADC_OBS22]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS22
      set ADC_OBS_Decimation_Mode22 [ipgui::add_param $IPINST -parent $ObsDecimationSettings22 -name ADC_OBS_Decimation_Mode22 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode22
      
      set ADC_OBS_Data_Width22 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings22  -name ADC_OBS_Data_Width22 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width22
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings22 -name adc22_obs_aclk  -tclproc update_adc22_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc21_panel
    } else {
    	
      set ADC_Data_Type22 [ipgui::add_param $IPINST -parent $DataSettings22 -name ADC_Data_Type22 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type22
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type22

      set ADC_Decimation_Mode22 [ipgui::add_param $IPINST -parent $DataSettings22 -name ADC_Decimation_Mode22 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode22
      
      set ADC_Data_Width22 [ ipgui::add_param  $IPINST -parent $DataSettings22  -name ADC_Data_Width22 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width22
      ipgui::add_dynamic_text $IPINST -parent $DataSettings22 -name adc22_aclk  -tclproc update_adc22_aclk
      
      ipgui::add_row $IPINST -parent $adc21_panel
    }

    set MixerSettings22 [ipgui::add_group $IPINST -parent $adc21_panel -name MixerSettings22 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings22

    set ADC_Mixer_Type22 [ipgui::add_param $IPINST -parent $MixerSettings22 -name ADC_Mixer_Type22 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type22

    set ADC_Mixer_Mode22 [ipgui::add_param $IPINST -parent $MixerSettings22 -name ADC_Mixer_Mode22 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode22

    set ADC_NCO_Freq22 [ipgui::add_param $IPINST -parent $MixerSettings22 -name ADC_NCO_Freq22 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq22 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq22

    set ADC_NCO_Phase22 [ipgui::add_param $IPINST -parent $MixerSettings22 -name ADC_NCO_Phase22 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase22 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase22

    set ADC_Coarse_Mixer_Freq22 [ipgui::add_param $IPINST -parent $MixerSettings22 -name ADC_Coarse_Mixer_Freq22 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq22

    ipgui::add_row $IPINST -parent $adc21_panel

    set AnalogSettings22 [ipgui::add_group $IPINST -parent $adc21_panel -name AnalogSettings22 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings22

    # Nyquist option
    set ADC_Nyquist22 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings22 -name ADC_Nyquist22]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist22

    set ADC_CalOpt_Mode22 [ipgui::add_param $IPINST -parent $AnalogSettings22 -name ADC_CalOpt_Mode22 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode22
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode22
    }

    # ****************************************************
  } elseif {$sliceNum == 4 || $sliceNum == 0} {
    # ************** Slice 1 Tab *************************
    set ADC_Slice21_Enable [ipgui::add_param $IPINST -parent $adc21_panel -name ADC_Slice21_Enable]
    set ADC_Neg_Quadrature21 [ipgui::add_param $IPINST -parent $adc21_panel -name ADC_Neg_Quadrature21]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature21

    ipgui::add_row $IPINST -parent $adc21_panel

    set ADC_Dither21 [ipgui::add_param $IPINST -parent $adc21_panel -name ADC_Dither21]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal21 [ipgui::add_param $IPINST -parent $adc21_panel -name ADC_Bypass_BG_Cal21]
    }
	
	ipgui::add_row $IPINST -parent $adc21_panel
  
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
	  set ADC_RESERVED_1_21 [ipgui::add_param $IPINST -parent $adc21_panel -name ADC_RESERVED_1_21]
	  set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_21
    }

    if {$deviceType != 0 && $deviceType != 1} {
	  set ADC_TDD_RTS21 [ipgui::add_param $IPINST -parent $adc21_panel -name ADC_TDD_RTS21 -widget comboBox]
	  set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS21
    }
	
    ipgui::add_row $IPINST -parent $adc21_panel

    set DataSettings21 [ipgui::add_group $IPINST -parent $adc21_panel -name DataSettings21 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings21
    
    if {$deviceType > 1} {
      set DecimationSettings21 [ipgui::add_panel $IPINST -parent $DataSettings21 -name DecimationSettings21 -layout vertical]
      set_property display_name "" $DecimationSettings21
      
      set MainDecimationSettings21 [ipgui::add_panel $IPINST -parent $DecimationSettings21 -name MainDecimationSettings21 -layout vertical]
      set_property display_name "" $MainDecimationSettings21
      
      set ADC_Data_Type21 [ipgui::add_param $IPINST -parent $MainDecimationSettings21 -name ADC_Data_Type21 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type21
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type21
    
      set ADC_Decimation_Mode21 [ipgui::add_param $IPINST -parent $MainDecimationSettings21 -name ADC_Decimation_Mode21 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode21
      
      set ADC_Data_Width21 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings21  -name ADC_Data_Width21 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width21
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings21 -name adc21_aclk  -tclproc update_adc21_aclk
      
      set ObsDecimationSettings21 [ipgui::add_group $IPINST -parent $DecimationSettings21 -name ObsDecimationSettings21 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings21
      set ADC_OBS21 [ipgui::add_param $IPINST -parent $ObsDecimationSettings21 -name ADC_OBS21]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS21
      set ADC_OBS_Decimation_Mode21 [ipgui::add_param $IPINST -parent $ObsDecimationSettings21 -name ADC_OBS_Decimation_Mode21 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode21
      
      set ADC_OBS_Data_Width21 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings21  -name ADC_OBS_Data_Width21 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width21
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings21 -name adc21_obs_aclk  -tclproc update_adc21_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc21_panel
    } else {
    	
      set ADC_Data_Type21 [ipgui::add_param $IPINST -parent $DataSettings21 -name ADC_Data_Type21 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type21
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type21

      set ADC_Decimation_Mode21 [ipgui::add_param $IPINST -parent $DataSettings21 -name ADC_Decimation_Mode21 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode21
      
      set ADC_Data_Width21 [ ipgui::add_param  $IPINST -parent $DataSettings21  -name ADC_Data_Width21 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width21
      ipgui::add_dynamic_text $IPINST -parent $DataSettings21 -name adc21_aclk  -tclproc update_adc21_aclk
      
      ipgui::add_row $IPINST -parent $adc21_panel
    }

    set MixerSettings21 [ipgui::add_group $IPINST -parent $adc21_panel -name MixerSettings21 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings21

    set ADC_Mixer_Type21 [ipgui::add_param $IPINST -parent $MixerSettings21 -name ADC_Mixer_Type21 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type21

    set ADC_Mixer_Mode21 [ipgui::add_param $IPINST -parent $MixerSettings21 -name ADC_Mixer_Mode21 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode21

    set ADC_NCO_Freq21 [ipgui::add_param $IPINST -parent $MixerSettings21 -name ADC_NCO_Freq21 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq21 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq21

    set ADC_NCO_Phase21 [ipgui::add_param $IPINST -parent $MixerSettings21 -name ADC_NCO_Phase21 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase21 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase21

    set ADC_Coarse_Mixer_Freq21 [ipgui::add_param $IPINST -parent $MixerSettings21 -name ADC_Coarse_Mixer_Freq21 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq21

    ipgui::add_row $IPINST -parent $adc21_panel

    set AnalogSettings21 [ipgui::add_group $IPINST -parent $adc21_panel -name AnalogSettings21 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings21

    # Nyquist option
    set ADC_Nyquist21 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings21 -name ADC_Nyquist21]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist21

    set ADC_CalOpt_Mode21 [ipgui::add_param $IPINST -parent $AnalogSettings21 -name ADC_CalOpt_Mode21 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode21
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode21
    }

    # ****************************************************

    # ************** Slice 2 Tab *************************
    set ADC_Slice22_Enable [ipgui::add_param $IPINST -parent $adc22_panel -name ADC_Slice22_Enable]
    set ADC_Neg_Quadrature22 [ipgui::add_param $IPINST -parent $adc22_panel -name ADC_Neg_Quadrature22]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature22

    ipgui::add_row $IPINST -parent $adc22_panel

    set ADC_Dither22 [ipgui::add_param $IPINST -parent $adc22_panel -name ADC_Dither22]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal22 [ipgui::add_param $IPINST -parent $adc22_panel -name ADC_Bypass_BG_Cal22]
    }
	
	ipgui::add_row $IPINST -parent $adc22_panel
  
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
	  set ADC_RESERVED_1_22 [ipgui::add_param $IPINST -parent $adc22_panel -name ADC_RESERVED_1_22]
	  set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_22
    }

    if {$deviceType != 0 && $deviceType != 1} {
	  set ADC_TDD_RTS22 [ipgui::add_param $IPINST -parent $adc22_panel -name ADC_TDD_RTS22 -widget comboBox]
	  set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS22
    }

    ipgui::add_row $IPINST -parent $adc22_panel

    set DataSettings22 [ipgui::add_group $IPINST -parent $adc22_panel -name DataSettings22 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings22
    
    if {$deviceType > 1} {
      set DecimationSettings22 [ipgui::add_panel $IPINST -parent $DataSettings22 -name DecimationSettings22 -layout vertical]
      set_property display_name "" $DecimationSettings22
      
      set MainDecimationSettings22 [ipgui::add_panel $IPINST -parent $DecimationSettings22 -name MainDecimationSettings22 -layout vertical]
      set_property display_name "" $MainDecimationSettings22
      
      set ADC_Data_Type22 [ipgui::add_param $IPINST -parent $MainDecimationSettings22 -name ADC_Data_Type22 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type22
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type22
    
      set ADC_Decimation_Mode22 [ipgui::add_param $IPINST -parent $MainDecimationSettings22 -name ADC_Decimation_Mode22 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode22
      
      set ADC_Data_Width22 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings22  -name ADC_Data_Width22 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width22
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings22 -name adc22_aclk  -tclproc update_adc22_aclk
      
      set ObsDecimationSettings22 [ipgui::add_group $IPINST -parent $DecimationSettings22 -name ObsDecimationSettings22 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings22
      set ADC_OBS22 [ipgui::add_param $IPINST -parent $ObsDecimationSettings22 -name ADC_OBS22]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS22
      set ADC_OBS_Decimation_Mode22 [ipgui::add_param $IPINST -parent $ObsDecimationSettings22 -name ADC_OBS_Decimation_Mode22 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode22
      
      set ADC_OBS_Data_Width22 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings22  -name ADC_OBS_Data_Width22 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width22
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings22 -name adc22_obs_aclk  -tclproc update_adc22_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc22_panel
    } else {
    	
      set ADC_Data_Type22 [ipgui::add_param $IPINST -parent $DataSettings22 -name ADC_Data_Type22 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type22
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type22

      set ADC_Decimation_Mode22 [ipgui::add_param $IPINST -parent $DataSettings22 -name ADC_Decimation_Mode22 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode22
      
      set ADC_Data_Width22 [ ipgui::add_param  $IPINST -parent $DataSettings22  -name ADC_Data_Width22 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width22
      ipgui::add_dynamic_text $IPINST -parent $DataSettings22 -name adc22_aclk  -tclproc update_adc22_aclk
      
      ipgui::add_row $IPINST -parent $adc22_panel
    }

    set MixerSettings22 [ipgui::add_group $IPINST -parent $adc22_panel -name MixerSettings22 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings22

    set ADC_Mixer_Type22 [ipgui::add_param $IPINST -parent $MixerSettings22 -name ADC_Mixer_Type22 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type22

    set ADC_Mixer_Mode22 [ipgui::add_param $IPINST -parent $MixerSettings22 -name ADC_Mixer_Mode22 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode22

    set ADC_NCO_Freq22 [ipgui::add_param $IPINST -parent $MixerSettings22 -name ADC_NCO_Freq22 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq22 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq22

    set ADC_NCO_Phase22 [ipgui::add_param $IPINST -parent $MixerSettings22 -name ADC_NCO_Phase22 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase22 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase22

    set ADC_Coarse_Mixer_Freq22 [ipgui::add_param $IPINST -parent $MixerSettings22 -name ADC_Coarse_Mixer_Freq22 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq22

    ipgui::add_row $IPINST -parent $adc22_panel

    set AnalogSettings22 [ipgui::add_group $IPINST -parent $adc22_panel -name AnalogSettings22 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings22

    # Nyquist option
    set ADC_Nyquist22 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings22 -name ADC_Nyquist22]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist22

    set ADC_CalOpt_Mode22 [ipgui::add_param $IPINST -parent $AnalogSettings22 -name ADC_CalOpt_Mode22 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode22
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode22
    }

    # ****************************************************

    # ************** Slice 3 Tab *************************
    set ADC_Slice23_Enable [ipgui::add_param $IPINST -parent $adc23_panel -name ADC_Slice23_Enable]
    set ADC_Neg_Quadrature23 [ipgui::add_param $IPINST -parent $adc23_panel -name ADC_Neg_Quadrature23]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature23

    ipgui::add_row $IPINST -parent $adc23_panel

    set ADC_Dither23 [ipgui::add_param $IPINST -parent $adc23_panel -name ADC_Dither23]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal23 [ipgui::add_param $IPINST -parent $adc23_panel -name ADC_Bypass_BG_Cal23]
    }
	
	ipgui::add_row $IPINST -parent $adc23_panel
  
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
	  set ADC_RESERVED_1_23 [ipgui::add_param $IPINST -parent $adc23_panel -name ADC_RESERVED_1_23]
	  set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_23
    }

    if {$deviceType != 0 && $deviceType != 1} {
	  set ADC_TDD_RTS23 [ipgui::add_param $IPINST -parent $adc23_panel -name ADC_TDD_RTS23 -widget comboBox]
	  set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS23
    }

    ipgui::add_row $IPINST -parent $adc23_panel

    set DataSettings23 [ipgui::add_group $IPINST -parent $adc23_panel -name DataSettings23 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings23
    
    if {$deviceType > 1} {
      set DecimationSettings23 [ipgui::add_panel $IPINST -parent $DataSettings23 -name DecimationSettings23 -layout vertical]
      set_property display_name "" $DecimationSettings23
      
      set MainDecimationSettings23 [ipgui::add_panel $IPINST -parent $DecimationSettings23 -name MainDecimationSettings23 -layout vertical]
      set_property display_name "" $MainDecimationSettings23
      
      set ADC_Data_Type23 [ipgui::add_param $IPINST -parent $MainDecimationSettings23 -name ADC_Data_Type23 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type23
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type23
    
      set ADC_Decimation_Mode23 [ipgui::add_param $IPINST -parent $MainDecimationSettings23 -name ADC_Decimation_Mode23 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode23
      
      set ADC_Data_Width23 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings23  -name ADC_Data_Width23 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width23
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings23 -name adc23_aclk  -tclproc update_adc23_aclk
      
      set ObsDecimationSettings23 [ipgui::add_group $IPINST -parent $DecimationSettings23 -name ObsDecimationSettings23 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings23
      set ADC_OBS23 [ipgui::add_param $IPINST -parent $ObsDecimationSettings23 -name ADC_OBS23]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS23
      set ADC_OBS_Decimation_Mode23 [ipgui::add_param $IPINST -parent $ObsDecimationSettings23 -name ADC_OBS_Decimation_Mode23 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode23
      
      set ADC_OBS_Data_Width23 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings23  -name ADC_OBS_Data_Width23 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width23
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings23 -name adc23_obs_aclk  -tclproc update_adc23_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc23_panel
    } else {
    	
      set ADC_Data_Type23 [ipgui::add_param $IPINST -parent $DataSettings23 -name ADC_Data_Type23 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type23
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type23

      set ADC_Decimation_Mode23 [ipgui::add_param $IPINST -parent $DataSettings23 -name ADC_Decimation_Mode23 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode23
      
      set ADC_Data_Width23 [ ipgui::add_param  $IPINST -parent $DataSettings23  -name ADC_Data_Width23 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width23
      ipgui::add_dynamic_text $IPINST -parent $DataSettings23 -name adc23_aclk  -tclproc update_adc23_aclk
      
      ipgui::add_row $IPINST -parent $adc23_panel
    }

    set MixerSettings23 [ipgui::add_group $IPINST -parent $adc23_panel -name MixerSettings23 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings23

    set ADC_Mixer_Type23 [ipgui::add_param $IPINST -parent $MixerSettings23 -name ADC_Mixer_Type23 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type23

    set ADC_Mixer_Mode23 [ipgui::add_param $IPINST -parent $MixerSettings23 -name ADC_Mixer_Mode23 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode23

    set ADC_NCO_Freq23 [ipgui::add_param $IPINST -parent $MixerSettings23 -name ADC_NCO_Freq23 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq23 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq23

    set ADC_NCO_Phase23 [ipgui::add_param $IPINST -parent $MixerSettings23 -name ADC_NCO_Phase23 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase23 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase23

    set ADC_Coarse_Mixer_Freq23 [ipgui::add_param $IPINST -parent $MixerSettings23 -name ADC_Coarse_Mixer_Freq23 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq23

    ipgui::add_row $IPINST -parent $adc23_panel

    set AnalogSettings23 [ipgui::add_group $IPINST -parent $adc23_panel -name AnalogSettings23 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings23

    # Nyquist option
    set ADC_Nyquist23 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings23 -name ADC_Nyquist23]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist23

    set ADC_CalOpt_Mode23 [ipgui::add_param $IPINST -parent $AnalogSettings23 -name ADC_CalOpt_Mode23 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode23
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode23
    }

  }

  # ****************************************************


  # --------------------------------------------------------------------------------
  # -------------------------------- Tile 3 ----------------------------------------
  # --------------------------------------------------------------------------------
  set sliceNum [get_totalSlices 3 0 $device 0]
  # Creating Multi Tile Sync Group
  set ADC3_Multi_Sync [ipgui::add_group $IPINST -parent $adc3_tab -name ADC3_Multi_Sync -layout vertical]
  set_property display_name "Multi Tile Sync" $ADC3_Multi_Sync
  set ADC3_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $ADC3_Multi_Sync -name ADC3_Multi_Tile_Sync]
  set_property tooltip "This option will enable Multi Tile Sync for ADC Tile $adc3" $ADC3_Multi_Tile_Sync

  # Creating Multi Band Group
  set ADC3_Band_Group [ipgui::add_group $IPINST -parent $adc3_tab -name ADC3_Band_Group]
  set_property display_name "Converter Band Mode" $ADC3_Band_Group
  set ADC3_Band [ipgui::add_param $IPINST -parent $ADC3_Band_Group -name ADC3_Band -widget comboBox]

  # Creating Link Coupling Group
  set ADC3_Coupling [ipgui::add_group $IPINST -parent $adc3_tab -name ADC3_Coupling -layout vertical]
  set_property display_name "Link Coupling" $ADC3_Coupling
  set ADC3_Link_Coupling [ipgui::add_param $IPINST -widget comboBox -parent $ADC3_Coupling -name ADC3_Link_Coupling]
  # -------------------- End of Tile Panel --------------------

  ipgui::add_row $IPINST -parent $adc3_tab

  # Create a Group for the nested ADC tabs
  set ADC3Config [ipgui::add_group $IPINST -parent $adc3_tab -name ADC3Config -layout vertical]
  set_property display_name "Converter Configuration" $ADC3Config
  
  if {$sliceNum == 1} {
    set ADC_Slice30_Enable [ipgui::add_param $IPINST -parent $ADC3Config -name ADC_Slice30_Enable]
  }

  if {$sliceNum == 1 || $sliceNum == 2} {
    # A page is not requires in the 4G configuration. Simply create a panel
    set slice30_tab [ipgui::add_panel $IPINST -parent $ADC3Config -layout horizontal -name slice30_tab]
    set_property display_name "ADC Pair 0,1" $slice30_tab
  } else {
    # Create the tabs for each slice within the Tile
    set slice30_tab [ipgui::add_page $IPINST -parent $ADC3Config -layout horizontal -name slice30_tab]
    set_property display_name "ADC Pair 0,1" $slice30_tab
  }

  if {$sliceNum == 1} {
    set adc30_panel [ipgui::add_group $IPINST -parent $slice30_tab -name adc30_panel -layout horizontal]
    set_property display_name "DDC 0" $adc30_panel
    set adc31_panel [ipgui::add_group $IPINST -parent $slice30_tab -name adc31_panel -layout horizontal]
    set_property display_name "DDC 1" $adc31_panel
  } else {
    set adc30_panel [ipgui::add_group $IPINST -parent $slice30_tab -name adc30_panel -layout horizontal]
    set_property display_name "ADC 0" $adc30_panel
    set adc31_panel [ipgui::add_group $IPINST -parent $slice30_tab -name adc31_panel -layout horizontal]
    set_property display_name "ADC 1" $adc31_panel
  }

   set dummyPanel6 [ipgui::add_panel $IPINST -parent $slice30_tab -name dummyPanel6 -layout horizontal]
   set blank6 [ipgui::add_static_text  $IPINST -name blank6 -parent $dummyPanel6 -text " "]

  if {$sliceNum == 4 || $sliceNum == 0} {
    # Create the tab for each slice within the Tile
    set slice32_tab [ipgui::add_page $IPINST -parent $ADC3Config -layout horizontal -name slice32_tab]
    set_property display_name "ADC Pair 2,3" $slice32_tab

    set adc32_panel [ipgui::add_group $IPINST -parent $slice32_tab -name adc32_panel -layout horizontal]
    set_property display_name "ADC 2" $adc32_panel
    set adc33_panel [ipgui::add_group $IPINST -parent $slice32_tab -name adc33_panel -layout horizontal]
    set_property display_name "ADC 3" $adc33_panel

    set dummyPanel7 [ipgui::add_panel $IPINST -parent $slice32_tab -name dummyPanel7 -layout horizontal]
    set blank7 [ipgui::add_static_text  $IPINST -name blank7 -parent $dummyPanel7 -text " "]
  }

  # ************** Slice 0 Tab *************************
  if {$sliceNum != 1} {
    set ADC_Slice30_Enable [ipgui::add_param $IPINST -parent $adc30_panel -name ADC_Slice30_Enable]
  }
  set ADC_Neg_Quadrature30 [ipgui::add_param $IPINST -parent $adc30_panel -name ADC_Neg_Quadrature30]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature30

  ipgui::add_row $IPINST -parent $adc30_panel

  set ADC_Dither30 [ipgui::add_param $IPINST -parent $adc30_panel -name ADC_Dither30]
  if {$deviceType == 0 || $deviceType == 1} {
    set ADC_Bypass_BG_Cal30 [ipgui::add_param $IPINST -parent $adc30_panel -name ADC_Bypass_BG_Cal30]
  }
  
  ipgui::add_row $IPINST -parent $adc30_panel
  
  #ADC Low Latency Enable and TDD Real Time Signals
  if {$deviceType == 3} {
	set ADC_RESERVED_1_30 [ipgui::add_param $IPINST -parent $adc30_panel -name ADC_RESERVED_1_30]
	set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_30
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set ADC_TDD_RTS30 [ipgui::add_param $IPINST -parent $adc30_panel -name ADC_TDD_RTS30 -widget comboBox]
    set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS30
  }

  ipgui::add_row $IPINST -parent $adc30_panel

  set DataSettings30 [ipgui::add_group $IPINST -parent $adc30_panel -name DataSettings30 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DataSettings30
  
  if {$deviceType > 1} {
  	set DecimationSettings30 [ipgui::add_panel $IPINST -parent $DataSettings30 -name DecimationSettings30 -layout vertical]
  	set_property display_name "" $DecimationSettings30
  	
  	set MainDecimationSettings30 [ipgui::add_panel $IPINST -parent $DecimationSettings30 -name MainDecimationSettings30 -layout vertical]
  	set_property display_name "" $MainDecimationSettings30
  	
  	set ADC_Data_Type30 [ipgui::add_param $IPINST -parent $MainDecimationSettings30 -name ADC_Data_Type30 -widget comboBox]
    set_property display_name "Digital Output Data" $ADC_Data_Type30
    set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type30
  
    set ADC_Decimation_Mode30 [ipgui::add_param $IPINST -parent $MainDecimationSettings30 -name ADC_Decimation_Mode30 -widget comboBox]
    set_property tooltip "Decimation factor" $ADC_Decimation_Mode30
    
    set ADC_Data_Width30 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings30  -name ADC_Data_Width30 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width30

    ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings30 -name adc30_aclk  -tclproc update_adc30_aclk
    
    set ObsDecimationSettings30 [ipgui::add_group $IPINST -parent $DecimationSettings30 -name ObsDecimationSettings30 -layout vertical -collapsed true]
    set_property display_name "Observation Channel" $ObsDecimationSettings30
    set ADC_OBS30 [ipgui::add_param $IPINST -parent $ObsDecimationSettings30 -name ADC_OBS30]
    set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS30
    set ADC_OBS_Decimation_Mode30 [ipgui::add_param $IPINST -parent $ObsDecimationSettings30 -name ADC_OBS_Decimation_Mode30 -widget comboBox]
    set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode30
    
    set ADC_OBS_Data_Width30 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings30  -name ADC_OBS_Data_Width30 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width30

    ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings30 -name adc30_obs_aclk  -tclproc update_adc30_obs_aclk

    ipgui::add_row $IPINST -parent $adc30_panel
  } else {
  	  
  	set ADC_Data_Type30 [ipgui::add_param $IPINST -parent $DataSettings30 -name ADC_Data_Type30 -widget comboBox]
    set_property display_name "Digital Output Data" $ADC_Data_Type30
    set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type30

    set ADC_Decimation_Mode30 [ipgui::add_param $IPINST -parent $DataSettings30 -name ADC_Decimation_Mode30 -widget comboBox]
    set_property tooltip "Decimation factor" $ADC_Decimation_Mode30
    
    set ADC_Data_Width30 [ ipgui::add_param  $IPINST -parent $DataSettings30  -name ADC_Data_Width30 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width30
    ipgui::add_dynamic_text $IPINST -parent $DataSettings30 -name adc30_aclk  -tclproc update_adc30_aclk
    
    ipgui::add_row $IPINST -parent $adc30_panel
  }

  set MixerSettings30 [ipgui::add_group $IPINST -parent $adc30_panel -name MixerSettings30 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $MixerSettings30

  set ADC_Mixer_Type30 [ipgui::add_param $IPINST -parent $MixerSettings30 -name ADC_Mixer_Type30 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type30

  set ADC_Mixer_Mode30 [ipgui::add_param $IPINST -parent $MixerSettings30 -name ADC_Mixer_Mode30 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode30

  set ADC_NCO_Freq30 [ipgui::add_param $IPINST -parent $MixerSettings30 -name ADC_NCO_Freq30 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq30 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq30

  set ADC_NCO_Phase30 [ipgui::add_param $IPINST -parent $MixerSettings30 -name ADC_NCO_Phase30 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase30 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase30

  set ADC_Coarse_Mixer_Freq30 [ipgui::add_param $IPINST -parent $MixerSettings30 -name ADC_Coarse_Mixer_Freq30 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq30

  ipgui::add_row $IPINST -parent $adc30_panel

  set AnalogSettings30 [ipgui::add_group $IPINST -parent $adc30_panel -name AnalogSettings30 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $AnalogSettings30

  # Nyquist Option
  set ADC_Nyquist30 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings30 -name ADC_Nyquist30]
  set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist30

  set ADC_CalOpt_Mode30 [ipgui::add_param $IPINST -parent $AnalogSettings30 -name ADC_CalOpt_Mode30 -widget comboBox]
  if {$deviceType != 0 && $deviceType != 1} {
    set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode30
  } else {
    set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode30
  }

  # ****************************************************
  if {$sliceNum == 1 || $sliceNum == 2} {
    # ************** Slice 2 Tab *************************
    if {$sliceNum == 2} {
      set ADC_Slice32_Enable [ipgui::add_param $IPINST -parent $adc31_panel -name ADC_Slice32_Enable]
    }
    set ADC_Neg_Quadrature32 [ipgui::add_param $IPINST -parent $adc31_panel -name ADC_Neg_Quadrature32]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature32
    
    ipgui::add_row $IPINST -parent $adc31_panel
    
    set ADC_Dither32 [ipgui::add_param $IPINST -parent $adc31_panel -name ADC_Dither32]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal32 [ipgui::add_param $IPINST -parent $adc31_panel -name ADC_Bypass_BG_Cal32]
    }
	
	ipgui::add_row $IPINST -parent $adc31_panel
    
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
      set ADC_RESERVED_1_32 [ipgui::add_param $IPINST -parent $adc31_panel -name ADC_RESERVED_1_32]
      set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_32
    }
    
    if {$deviceType != 0 && $deviceType != 1} {
      set ADC_TDD_RTS32 [ipgui::add_param $IPINST -parent $adc31_panel -name ADC_TDD_RTS32 -widget comboBox]
      set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS32
    }

    ipgui::add_row $IPINST -parent $adc31_panel

    set DataSettings32 [ipgui::add_group $IPINST -parent $adc31_panel -name DataSettings32 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings32
    
    if {$deviceType > 1} {
      set DecimationSettings32 [ipgui::add_panel $IPINST -parent $DataSettings32 -name DecimationSettings32 -layout vertical]
      set_property display_name "" $DecimationSettings32
      
      set MainDecimationSettings32 [ipgui::add_panel $IPINST -parent $DecimationSettings32 -name MainDecimationSettings32 -layout vertical]
      set_property display_name "" $MainDecimationSettings32
      
      set ADC_Data_Type32 [ipgui::add_param $IPINST -parent $MainDecimationSettings32 -name ADC_Data_Type32 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type32
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type32
    
      set ADC_Decimation_Mode32 [ipgui::add_param $IPINST -parent $MainDecimationSettings32 -name ADC_Decimation_Mode32 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode32
      
      set ADC_Data_Width32 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings32  -name ADC_Data_Width32 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width32
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings32 -name adc32_aclk  -tclproc update_adc32_aclk
      
      set ObsDecimationSettings32 [ipgui::add_group $IPINST -parent $DecimationSettings32 -name ObsDecimationSettings32 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings32
      set ADC_OBS32 [ipgui::add_param $IPINST -parent $ObsDecimationSettings32 -name ADC_OBS32]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS32
      set ADC_OBS_Decimation_Mode32 [ipgui::add_param $IPINST -parent $ObsDecimationSettings32 -name ADC_OBS_Decimation_Mode32 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode32
      
      set ADC_OBS_Data_Width32 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings32  -name ADC_OBS_Data_Width32 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width32
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings32 -name adc32_obs_aclk  -tclproc update_adc32_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc31_panel
    } else {
    	
      set ADC_Data_Type32 [ipgui::add_param $IPINST -parent $DataSettings32 -name ADC_Data_Type32 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type32
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type32

      set ADC_Decimation_Mode32 [ipgui::add_param $IPINST -parent $DataSettings32 -name ADC_Decimation_Mode32 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode32
      
      set ADC_Data_Width32 [ ipgui::add_param  $IPINST -parent $DataSettings32  -name ADC_Data_Width32 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width32
      ipgui::add_dynamic_text $IPINST -parent $DataSettings32 -name adc32_aclk  -tclproc update_adc32_aclk
      
      ipgui::add_row $IPINST -parent $adc31_panel
    }

    set MixerSettings32 [ipgui::add_group $IPINST -parent $adc31_panel -name MixerSettings32 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings32

    set ADC_Mixer_Type32 [ipgui::add_param $IPINST -parent $MixerSettings32 -name ADC_Mixer_Type32 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type32

    set ADC_Mixer_Mode32 [ipgui::add_param $IPINST -parent $MixerSettings32 -name ADC_Mixer_Mode32 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode32

    set ADC_NCO_Freq32 [ipgui::add_param $IPINST -parent $MixerSettings32 -name ADC_NCO_Freq32 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq32 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq32

    set ADC_NCO_Phase32 [ipgui::add_param $IPINST -parent $MixerSettings32 -name ADC_NCO_Phase32 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase32 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase32

    set ADC_Coarse_Mixer_Freq32 [ipgui::add_param $IPINST -parent $MixerSettings32 -name ADC_Coarse_Mixer_Freq32 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq32

    ipgui::add_row $IPINST -parent $adc31_panel

    set AnalogSettings32 [ipgui::add_group $IPINST -parent $adc31_panel -name AnalogSettings32 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings32

    # Nyquist Option
    set ADC_Nyquist32 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings32 -name ADC_Nyquist32]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist32

    set ADC_CalOpt_Mode32 [ipgui::add_param $IPINST -parent $AnalogSettings32 -name ADC_CalOpt_Mode32 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode32
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode32
    }

    # ****************************************************
  } elseif {$sliceNum == 4 || $sliceNum == 0} {
    # ************** Slice 1 Tab *************************
    set ADC_Slice31_Enable [ipgui::add_param $IPINST -parent $adc31_panel -name ADC_Slice31_Enable]
    set ADC_Neg_Quadrature31 [ipgui::add_param $IPINST -parent $adc31_panel -name ADC_Neg_Quadrature31]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature31

    ipgui::add_row $IPINST -parent $adc31_panel

    set ADC_Dither31 [ipgui::add_param $IPINST -parent $adc31_panel -name ADC_Dither31]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal31 [ipgui::add_param $IPINST -parent $adc31_panel -name ADC_Bypass_BG_Cal31]
    }
	
	ipgui::add_row $IPINST -parent $adc31_panel
  
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
	  set ADC_RESERVED_1_31 [ipgui::add_param $IPINST -parent $adc31_panel -name ADC_RESERVED_1_31]
	  set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_31
    }

    if {$deviceType != 0 && $deviceType != 1} {
	  set ADC_TDD_RTS31 [ipgui::add_param $IPINST -parent $adc31_panel -name ADC_TDD_RTS31 -widget comboBox]
	  set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS31
    }

    ipgui::add_row $IPINST -parent $adc31_panel

    set DataSettings31 [ipgui::add_group $IPINST -parent $adc31_panel -name DataSettings31 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings31
    
    if {$deviceType > 1} {
      set DecimationSettings31 [ipgui::add_panel $IPINST -parent $DataSettings31 -name DecimationSettings31 -layout vertical]
      set_property display_name "" $DecimationSettings31
      
      set MainDecimationSettings31 [ipgui::add_panel $IPINST -parent $DecimationSettings31 -name MainDecimationSettings31 -layout vertical]
      set_property display_name "" $MainDecimationSettings31
      
      set ADC_Data_Type31 [ipgui::add_param $IPINST -parent $MainDecimationSettings31 -name ADC_Data_Type31 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type31
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type31
    
      set ADC_Decimation_Mode31 [ipgui::add_param $IPINST -parent $MainDecimationSettings31 -name ADC_Decimation_Mode31 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode31
      
      set ADC_Data_Width31 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings31  -name ADC_Data_Width31 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width31
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings31 -name adc31_aclk  -tclproc update_adc31_aclk
      
      set ObsDecimationSettings31 [ipgui::add_group $IPINST -parent $DecimationSettings31 -name ObsDecimationSettings31 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings31
      set ADC_OBS31 [ipgui::add_param $IPINST -parent $ObsDecimationSettings31 -name ADC_OBS31]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS31
      set ADC_OBS_Decimation_Mode31 [ipgui::add_param $IPINST -parent $ObsDecimationSettings31 -name ADC_OBS_Decimation_Mode31 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode31
      
      set ADC_OBS_Data_Width31 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings31  -name ADC_OBS_Data_Width31 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width31
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings31 -name adc31_obs_aclk  -tclproc update_adc31_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc31_panel
    } else {
    	
      set ADC_Data_Type31 [ipgui::add_param $IPINST -parent $DataSettings31 -name ADC_Data_Type31 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type31
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type31

      set ADC_Decimation_Mode31 [ipgui::add_param $IPINST -parent $DataSettings31 -name ADC_Decimation_Mode31 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode31
      
      set ADC_Data_Width31 [ ipgui::add_param  $IPINST -parent $DataSettings31  -name ADC_Data_Width31 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width31
      ipgui::add_dynamic_text $IPINST -parent $DataSettings31 -name adc31_aclk  -tclproc update_adc31_aclk
      
      ipgui::add_row $IPINST -parent $adc31_panel
    }

    set MixerSettings31 [ipgui::add_group $IPINST -parent $adc31_panel -name MixerSettings31 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings31

    set ADC_Mixer_Type31 [ipgui::add_param $IPINST -parent $MixerSettings31 -name ADC_Mixer_Type31 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type31

    set ADC_Mixer_Mode31 [ipgui::add_param $IPINST -parent $MixerSettings31 -name ADC_Mixer_Mode31 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode31

    set ADC_NCO_Freq31 [ipgui::add_param $IPINST -parent $MixerSettings31 -name ADC_NCO_Freq31 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq31 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq31

    set ADC_NCO_Phase31 [ipgui::add_param $IPINST -parent $MixerSettings31 -name ADC_NCO_Phase31 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase31 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase31

    set ADC_Coarse_Mixer_Freq31 [ipgui::add_param $IPINST -parent $MixerSettings31 -name ADC_Coarse_Mixer_Freq31 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq31

    ipgui::add_row $IPINST -parent $adc31_panel

    set AnalogSettings31 [ipgui::add_group $IPINST -parent $adc31_panel -name AnalogSettings31 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings31

    # Nyquist Option
    set ADC_Nyquist31 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings31 -name ADC_Nyquist31]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist31

    set ADC_CalOpt_Mode31 [ipgui::add_param $IPINST -parent $AnalogSettings31 -name ADC_CalOpt_Mode31 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode31
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode31
    }
    # ****************************************************

    # ************** Slice 2 Tab *************************
    set ADC_Slice32_Enable [ipgui::add_param $IPINST -parent $adc32_panel -name ADC_Slice32_Enable]
    set ADC_Neg_Quadrature32 [ipgui::add_param $IPINST -parent $adc32_panel -name ADC_Neg_Quadrature32]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature32

    ipgui::add_row $IPINST -parent $adc32_panel

    set ADC_Dither32 [ipgui::add_param $IPINST -parent $adc32_panel -name ADC_Dither32]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal32 [ipgui::add_param $IPINST -parent $adc32_panel -name ADC_Bypass_BG_Cal32]
    }
	
	ipgui::add_row $IPINST -parent $adc32_panel
  
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
	  set ADC_RESERVED_1_32 [ipgui::add_param $IPINST -parent $adc32_panel -name ADC_RESERVED_1_32]
	  set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_32
    }

    if {$deviceType != 0 && $deviceType != 1} {
	  set ADC_TDD_RTS32 [ipgui::add_param $IPINST -parent $adc32_panel -name ADC_TDD_RTS32 -widget comboBox]
	  set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS32
    }

    ipgui::add_row $IPINST -parent $adc32_panel

    set DataSettings32 [ipgui::add_group $IPINST -parent $adc32_panel -name DataSettings32 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings32
    
    if {$deviceType > 1} {
      set DecimationSettings32 [ipgui::add_panel $IPINST -parent $DataSettings32 -name DecimationSettings32 -layout vertical]
      set_property display_name "" $DecimationSettings32
      
      set MainDecimationSettings32 [ipgui::add_panel $IPINST -parent $DecimationSettings32 -name MainDecimationSettings32 -layout vertical]
      set_property display_name "" $MainDecimationSettings32
      
      set ADC_Data_Type32 [ipgui::add_param $IPINST -parent $MainDecimationSettings32 -name ADC_Data_Type32 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type32
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type32
    
      set ADC_Decimation_Mode32 [ipgui::add_param $IPINST -parent $MainDecimationSettings32 -name ADC_Decimation_Mode32 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode32
      
      set ADC_Data_Width32 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings32  -name ADC_Data_Width32 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width32
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings32 -name adc32_aclk  -tclproc update_adc32_aclk
      
      set ObsDecimationSettings32 [ipgui::add_group $IPINST -parent $DecimationSettings32 -name ObsDecimationSettings32 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings32
      set ADC_OBS32 [ipgui::add_param $IPINST -parent $ObsDecimationSettings32 -name ADC_OBS32]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS32
      set ADC_OBS_Decimation_Mode32 [ipgui::add_param $IPINST -parent $ObsDecimationSettings32 -name ADC_OBS_Decimation_Mode32 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode32
      
      set ADC_OBS_Data_Width32 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings32  -name ADC_OBS_Data_Width32 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width32
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings32 -name adc32_obs_aclk  -tclproc update_adc32_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc32_panel
    } else {
    	
      set ADC_Data_Type32 [ipgui::add_param $IPINST -parent $DataSettings32 -name ADC_Data_Type32 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type32
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type32

      set ADC_Decimation_Mode32 [ipgui::add_param $IPINST -parent $DataSettings32 -name ADC_Decimation_Mode32 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode32
      
      set ADC_Data_Width32 [ ipgui::add_param  $IPINST -parent $DataSettings32  -name ADC_Data_Width32 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width32
      ipgui::add_dynamic_text $IPINST -parent $DataSettings32 -name adc32_aclk  -tclproc update_adc32_aclk
      
      ipgui::add_row $IPINST -parent $adc32_panel
    }

    set MixerSettings32 [ipgui::add_group $IPINST -parent $adc32_panel -name MixerSettings32 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings32

    set ADC_Mixer_Type32 [ipgui::add_param $IPINST -parent $MixerSettings32 -name ADC_Mixer_Type32 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type32

    set ADC_Mixer_Mode32 [ipgui::add_param $IPINST -parent $MixerSettings32 -name ADC_Mixer_Mode32 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode32

    set ADC_NCO_Freq32 [ipgui::add_param $IPINST -parent $MixerSettings32 -name ADC_NCO_Freq32 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq32 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq32

    set ADC_NCO_Phase32 [ipgui::add_param $IPINST -parent $MixerSettings32 -name ADC_NCO_Phase32 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase32 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase32

    set ADC_Coarse_Mixer_Freq32 [ipgui::add_param $IPINST -parent $MixerSettings32 -name ADC_Coarse_Mixer_Freq32 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq32

    ipgui::add_row $IPINST -parent $adc32_panel

    set AnalogSettings32 [ipgui::add_group $IPINST -parent $adc32_panel -name AnalogSettings32 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings32

    # Nyquist Option
    set ADC_Nyquist32 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings32 -name ADC_Nyquist32]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist32

    set ADC_CalOpt_Mode32 [ipgui::add_param $IPINST -parent $AnalogSettings32 -name ADC_CalOpt_Mode32 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode32
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode32
    }
    # ****************************************************

    # ************** Slice 3 Tab *************************
    set ADC_Slice33_Enable [ipgui::add_param $IPINST -parent $adc33_panel -name ADC_Slice33_Enable]
    set ADC_Neg_Quadrature33 [ipgui::add_param $IPINST -parent $adc33_panel -name ADC_Neg_Quadrature33]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $ADC_Neg_Quadrature33

    ipgui::add_row $IPINST -parent $adc33_panel

    set ADC_Dither33 [ipgui::add_param $IPINST -parent $adc33_panel -name ADC_Dither33]
    if {$deviceType == 0 || $deviceType == 1} {
      set ADC_Bypass_BG_Cal33 [ipgui::add_param $IPINST -parent $adc33_panel -name ADC_Bypass_BG_Cal33]
    }
	
	ipgui::add_row $IPINST -parent $adc33_panel
  
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
	  set ADC_RESERVED_1_33 [ipgui::add_param $IPINST -parent $adc33_panel -name ADC_RESERVED_1_33]
	  set_property tooltip "Enable low latency mode with option 2" $ADC_RESERVED_1_33
    }

    if {$deviceType != 0 && $deviceType != 1} {
	  set ADC_TDD_RTS33 [ipgui::add_param $IPINST -parent $adc33_panel -name ADC_TDD_RTS33 -widget comboBox]
	  set_property tooltip "Enable the ADC TDD real time signals for this channel" $ADC_TDD_RTS33
    }

    ipgui::add_row $IPINST -parent $adc33_panel

    set DataSettings33 [ipgui::add_group $IPINST -parent $adc33_panel -name DataSettings33 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $DataSettings33
    
    if {$deviceType > 1} {
      set DecimationSettings33 [ipgui::add_panel $IPINST -parent $DataSettings33 -name DecimationSettings33 -layout vertical]
      set_property display_name "" $DecimationSettings33
      
      set MainDecimationSettings33 [ipgui::add_panel $IPINST -parent $DecimationSettings33 -name MainDecimationSettings33 -layout vertical]
      set_property display_name "" $MainDecimationSettings33
      
      set ADC_Data_Type33 [ipgui::add_param $IPINST -parent $MainDecimationSettings33 -name ADC_Data_Type33 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type33
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type33
    
      set ADC_Decimation_Mode33 [ipgui::add_param $IPINST -parent $MainDecimationSettings33 -name ADC_Decimation_Mode33 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode33
      
      set ADC_Data_Width33 [ ipgui::add_param  $IPINST -parent $MainDecimationSettings33  -name ADC_Data_Width33 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width33
    
      ipgui::add_dynamic_text $IPINST -parent $MainDecimationSettings33 -name adc33_aclk  -tclproc update_adc33_aclk
      
      set ObsDecimationSettings33 [ipgui::add_group $IPINST -parent $DecimationSettings33 -name ObsDecimationSettings33 -layout vertical -collapsed true]
      set_property display_name "Observation Channel" $ObsDecimationSettings33
      set ADC_OBS33 [ipgui::add_param $IPINST -parent $ObsDecimationSettings33 -name ADC_OBS33]
      set_property tooltip "Enable the ADC observation channel for this channel" $ADC_OBS33
      set ADC_OBS_Decimation_Mode33 [ipgui::add_param $IPINST -parent $ObsDecimationSettings33 -name ADC_OBS_Decimation_Mode33 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_OBS_Decimation_Mode33
      
      set ADC_OBS_Data_Width33 [ ipgui::add_param  $IPINST -parent $ObsDecimationSettings33  -name ADC_OBS_Data_Width33 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_OBS_Data_Width33
    
      ipgui::add_dynamic_text $IPINST -parent $ObsDecimationSettings33 -name adc33_obs_aclk  -tclproc update_adc33_obs_aclk
    
      ipgui::add_row $IPINST -parent $adc33_panel
    } else {
    	
      set ADC_Data_Type33 [ipgui::add_param $IPINST -parent $DataSettings33 -name ADC_Data_Type33 -widget comboBox]
      set_property display_name "Digital Output Data" $ADC_Data_Type33
      set_property tooltip "Defines the digital output data type from the ADC converter" $ADC_Data_Type33

      set ADC_Decimation_Mode33 [ipgui::add_param $IPINST -parent $DataSettings33 -name ADC_Decimation_Mode33 -widget comboBox]
      set_property tooltip "Decimation factor" $ADC_Decimation_Mode33
      
      set ADC_Data_Width33 [ ipgui::add_param  $IPINST -parent $DataSettings33  -name ADC_Data_Width33 -widget comboBox]
      set_property display_name "Samples per AXI4-Stream Cycle" $ADC_Data_Width33
      ipgui::add_dynamic_text $IPINST -parent $DataSettings33 -name adc33_aclk  -tclproc update_adc33_aclk
      
      ipgui::add_row $IPINST -parent $adc33_panel
    }

    set MixerSettings33 [ipgui::add_group $IPINST -parent $adc33_panel -name MixerSettings33 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings33

    set ADC_Mixer_Type33 [ipgui::add_param $IPINST -parent $MixerSettings33 -name ADC_Mixer_Type33 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $ADC_Mixer_Type33

    set ADC_Mixer_Mode33 [ipgui::add_param $IPINST -parent $MixerSettings33 -name ADC_Mixer_Mode33 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $ADC_Mixer_Mode33

    set ADC_NCO_Freq33 [ipgui::add_param $IPINST -parent $MixerSettings33 -name ADC_NCO_Freq33 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Freq33 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $ADC_NCO_Freq33

    set ADC_NCO_Phase33 [ipgui::add_param $IPINST -parent $MixerSettings33 -name ADC_NCO_Phase33 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec ADC_NCO_Phase33 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $ADC_NCO_Phase33

    set ADC_Coarse_Mixer_Freq33 [ipgui::add_param $IPINST -parent $MixerSettings33 -name ADC_Coarse_Mixer_Freq33 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $ADC_Coarse_Mixer_Freq33

    ipgui::add_row $IPINST -parent $adc33_panel

    set AnalogSettings33 [ipgui::add_group $IPINST -parent $adc33_panel -name AnalogSettings33 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $AnalogSettings33

    # Nyquist Option
    set ADC_Nyquist33 [ipgui::add_param $IPINST -widget comboBox -parent $AnalogSettings33 -name ADC_Nyquist33]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $ADC_Nyquist33

    set ADC_CalOpt_Mode33 [ipgui::add_param $IPINST -parent $AnalogSettings33 -name ADC_CalOpt_Mode33 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $ADC_CalOpt_Mode33
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $ADC_CalOpt_Mode33
    }

  }
  # ****************************************************


  # ////////////////////////////////////////////////////////////////////////////////
  # ---------------------------------- DAC -----------------------------------------
  # ////////////////////////////////////////////////////////////////////////////////

  set DAC_panel [ipgui::add_panel $IPINST -parent $HSDAC_tab -name DAC_panel -layout vertical]
  set SimpleDAC_panel [ipgui::add_panel $IPINST -parent $HSDAC_tab -name SimpleDAC_panel -layout vertical]

  # Create Tabs for the Tiles
  set dac0_tab [ipgui::add_page $IPINST -parent $DAC_panel -name dac0_tab -layout horizontal]
  set dac_no $dac0
  set dac_label "DAC Tile "
  append dac_label $dac_no
  set_property display_name "$dac_label" $dac0_tab
  set dac1_tab [ipgui::add_page $IPINST -parent $DAC_panel -name dac1_tab -layout horizontal]
  set dac_no $dac1
  set dac_label "DAC Tile "
  append dac_label $dac_no
  set_property display_name "$dac_label" $dac1_tab
  set dac2_tab [ipgui::add_page $IPINST -parent $DAC_panel -name dac2_tab -layout horizontal]
  set dac_no $dac2
  set dac_label "DAC Tile "
  append dac_label $dac_no
  set_property display_name "$dac_label" $dac2_tab
  set dac3_tab [ipgui::add_page $IPINST -parent $DAC_panel -name dac3_tab -layout horizontal]
  set dac_no $dac3
  set dac_label "DAC Tile "
  append dac_label $dac_no
  set_property display_name "$dac_label" $dac3_tab

  if {$num_of_dac == 2} {
    set_property visible false [ ipgui::get_pagespec dac2_tab -of $IPINST ]
    set_property visible false [ ipgui::get_pagespec dac3_tab -of $IPINST ]
  }
  #for xcvu\d+p and other RFFPGAs
  if {$num_of_dac == 1} {
    set_property visible false [ ipgui::get_pagespec dac1_tab -of $IPINST ]
    set_property visible false [ ipgui::get_pagespec dac2_tab -of $IPINST ]
    set_property visible false [ ipgui::get_pagespec dac3_tab -of $IPINST ]
  }

  # --------------------------------------------------------------------------------
  # -------------------------------- Tile 4 ----------------------------------------
  # --------------------------------------------------------------------------------
  set sliceNum [get_totalSlices 0 1 $device 0]
  
  if {$deviceType == 0 || $deviceType == 1} {
    # Creating Multi Tile Sync Group
    set DAC0_Multi_Sync [ipgui::add_group $IPINST -parent $dac0_tab -name DAC0_Multi_Sync -layout vertical]
    set_property display_name "Multi Tile Sync" $DAC0_Multi_Sync
    set DAC0_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $DAC0_Multi_Sync -name DAC0_Multi_Tile_Sync]
    set_property tooltip "This option will enable Multi Tile Sync for DAC Tile $dac0" $DAC0_Multi_Tile_Sync
    
    # Creating Multi Band Group
    set DAC0_Band_Group [ipgui::add_group $IPINST -parent $dac0_tab -name DAC0_Band_Group]
    set_property display_name "Converter Band Mode" $DAC0_Band_Group
    set DAC0_Band [ipgui::add_param $IPINST -parent $DAC0_Band_Group -name DAC0_Band -widget comboBox]
  } else {  
    set dac0_top_panel [ipgui::add_panel $IPINST -parent $dac0_tab -name dac0_top_panel -layout horizontal]
    set_property display_name "" $dac0_top_panel
    
    set dac0_mts_panel [ipgui::add_panel $IPINST -parent $dac0_top_panel -name dac0_mts_panel -layout vertical]
    set_property display_name "" $dac0_mts_panel
    # Creating Multi Tile Sync Group
    set DAC0_Multi_Sync [ipgui::add_group $IPINST -parent $dac0_mts_panel -name DAC0_Multi_Sync -layout vertical]
    set_property display_name "Multi Tile Sync" $DAC0_Multi_Sync
    set DAC0_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $DAC0_Multi_Sync -name DAC0_Multi_Tile_Sync]
    set_property tooltip "This option will enable Multi Tile Sync for DAC Tile $dac0" $DAC0_Multi_Tile_Sync
    
    # Creating Multi Band Group
    set DAC0_Band_Group [ipgui::add_group $IPINST -parent $dac0_mts_panel -name DAC0_Band_Group]
    set_property display_name "Converter Band Mode" $DAC0_Band_Group
    set DAC0_Band [ipgui::add_param $IPINST -parent $DAC0_Band_Group -name DAC0_Band -widget comboBox]
    
    # Creating VOP Group
    set dac0_vop_panel [ipgui::add_panel $IPINST -parent $dac0_top_panel -name dac0_vop_panel -layout vertical]
    set_property display_name "" $dac0_vop_panel
    
    # Creating Link Coupling Group
    set DAC0_Coupling_Group [ipgui::add_group $IPINST -parent $dac0_vop_panel -name DAC0_Coupling_Group]
    set_property display_name "Coupling Mode" $DAC0_Coupling_Group
    set DAC0_Link_Coupling [ipgui::add_param $IPINST -widget comboBox -parent $DAC0_Coupling_Group -name DAC0_Link_Coupling]
    set_property tooltip "This option will set the coupling mode for DAC Tile $dac0" $DAC0_Link_Coupling
    
    set DAC0_VOP_Group [ipgui::add_group $IPINST -parent $dac0_vop_panel -name DAC0_VOP_Group]
    set_property display_name "Variable Output Current" $DAC0_VOP_Group
    set DAC0_VOP [ipgui::add_param $IPINST -parent $DAC0_VOP_Group -name DAC0_VOP]
    set_property tooltip "This option will set the Variable Output Current for DAC Tile $dac0 if DAC VOP Mode is enabled" $DAC0_VOP
  }

  ipgui::add_row $IPINST -parent $dac0_tab

  # Create a Group for the nested DAC tabs
  set DAC0Config [ipgui::add_group $IPINST -parent $dac0_tab -name DAC0Config -layout vertical]
  set_property display_name "Converter Configuration" $DAC0Config

  # Create the tabs for each slice within the Tile
  if {$sliceNum == 4 || $sliceNum == 0} {
    set slice40_tab [ipgui::add_page $IPINST -parent $DAC0Config -layout horizontal -name slice40_tab]
    set_property display_name "DAC Pair 0,1" $slice40_tab
    set slice42_tab [ipgui::add_page $IPINST -parent $DAC0Config -layout horizontal -name slice42_tab]
    set_property display_name "DAC Pair 2,3" $slice42_tab

    set dac00_panel [ipgui::add_group $IPINST -parent $slice40_tab -name dac00_panel -layout horizontal]
    set_property display_name "DAC 0" $dac00_panel
    set dac01_panel [ipgui::add_group $IPINST -parent $slice40_tab -name dac01_panel -layout horizontal]
    set_property display_name "DAC 1" $dac01_panel

    set dac02_panel [ipgui::add_group $IPINST -parent $slice42_tab -name dac02_panel -layout horizontal]
    set_property display_name "DAC 2" $dac02_panel
    set dac03_panel [ipgui::add_group $IPINST -parent $slice42_tab -name dac03_panel -layout horizontal]
    set_property display_name "DAC 3" $dac03_panel  
  } elseif {$sliceNum == 2} {    
    set slice40_tab [ipgui::add_page $IPINST -parent $DAC0Config -layout vertical -name slice40_tab]
    set_property display_name "DAC 0" $slice40_tab
    set slice42_tab [ipgui::add_page $IPINST -parent $DAC0Config -layout vertical -name slice42_tab]
    set_property display_name "DAC 1" $slice42_tab
  } else {    
    set slice40_tab [ipgui::add_page $IPINST -parent $DAC0Config -layout vertical -name slice40_tab]
    set_property display_name "DUC Pair 0,1" $slice40_tab
    set slice42_tab [ipgui::add_page $IPINST -parent $DAC0Config -layout vertical -name slice42_tab]
    set_property display_name "DUC Pair 2,3" $slice42_tab
  }

  set dummyPanel8 [ipgui::add_panel $IPINST -parent $slice40_tab -name dummyPanel8 -layout horizontal]
  set blank8 [ipgui::add_static_text  $IPINST -name blank8 -parent $dummyPanel8 -text " "]
  set dummyPanel9 [ipgui::add_panel $IPINST -parent $slice42_tab -name dummyPanel9 -layout horizontal]
  set blank9 [ipgui::add_static_text  $IPINST -name blank9 -parent $dummyPanel9 -text " "]


  # ************** Slice 0 Tab *************************
  if {$sliceNum == 2 || $sliceNum == 1} {
    set DAC_Slice00_Enable [ipgui::add_param $IPINST -parent $slice40_tab -name DAC_Slice00_Enable -layout vertical]
    set dac00_sub_panel [ipgui::add_group $IPINST -parent $slice40_tab -name "DUC Configuration" -layout horizontal]
    
    set dac00_panel [ipgui::add_group $IPINST -parent $dac00_sub_panel -name dac00_panel -layout horizontal]
    set_property display_name "DUC 0" $dac00_panel
    set dac01_panel [ipgui::add_group $IPINST -parent $dac00_sub_panel -name dac01_panel -layout horizontal]
    set_property display_name "DUC 1" $dac01_panel    
  } else {
    set DAC_Slice00_Enable [ipgui::add_param $IPINST -parent $dac00_panel -name DAC_Slice00_Enable]
  }
  set DAC_Neg_Quadrature00 [ipgui::add_param $IPINST -parent $dac00_panel -name DAC_Neg_Quadrature00]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature00
  
  ipgui::add_row $IPINST -parent $dac00_panel
  set DAC_Invsinc_Ctrl00 [ipgui::add_param $IPINST -parent $dac00_panel -name DAC_Invsinc_Ctrl00]
  
  ipgui::add_row $IPINST -parent $dac00_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_00 [ ipgui::add_param  $IPINST -parent $dac00_panel  -name DAC_RESERVED_1_00]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_00
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS00 [ ipgui::add_param  $IPINST -parent $dac00_panel  -name DAC_TDD_RTS00 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS00
  }
 
  ipgui::add_row $IPINST -parent $dac00_panel

  set DacDataSettings00 [ipgui::add_group $IPINST -parent $dac00_panel -name DacDataSettings00 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings00

  set DAC_Data_Type00 [ipgui::add_param $IPINST -parent $DacDataSettings00 -name DAC_Data_Type00 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type00
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type00

  set DAC_Interpolation_Mode00 [ipgui::add_param $IPINST -parent $DacDataSettings00 -name DAC_Interpolation_Mode00 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode00
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings00 -name dac00_interp -tclproc update_dac00_interpolation_rate
  }

  set DAC_Data_Width00 [ ipgui::add_param  $IPINST -parent $DacDataSettings00  -name DAC_Data_Width00 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width00
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings00 -name dac00_aclk -tclproc update_dac00_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode00 [ ipgui::add_param  $IPINST -parent $DacDataSettings00  -name DAC_Mode00 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode00
  }

  ipgui::add_row $IPINST -parent $dac00_panel

  set DacMixerSettings00 [ipgui::add_group $IPINST -parent $dac00_panel -name DacMixerSettings00 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings00

  set DAC_Mixer_Type00 [ipgui::add_param $IPINST -parent $DacMixerSettings00 -name DAC_Mixer_Type00 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type00

  set DAC_Mixer_Mode00 [ipgui::add_param $IPINST -parent $DacMixerSettings00 -name DAC_Mixer_Mode00 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode00

  set DAC_NCO_Freq00 [ipgui::add_param $IPINST -parent $DacMixerSettings00 -name DAC_NCO_Freq00 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq00 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq00

  set DAC_NCO_Phase00 [ipgui::add_param $IPINST -parent $DacMixerSettings00 -name DAC_NCO_Phase00 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase00 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase00

  set DAC_Coarse_Mixer_Freq00 [ipgui::add_param $IPINST -parent $DacMixerSettings00 -name DAC_Coarse_Mixer_Freq00 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq00

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings00 -name dac00_freqText -tclproc coarseFreqText00
  }

  ipgui::add_row $IPINST -parent $dac00_panel

  set DacAnalogSettings00 [ipgui::add_group $IPINST -parent $dac00_panel -name DacAnalogSettings00 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings00

  set DAC_Nyquist00 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings00 -name DAC_Nyquist00]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist00

  set DAC_Decoder_Mode00 [ipgui::add_param $IPINST -parent $DacAnalogSettings00 -name DAC_Decoder_Mode00 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode00

  # ****************************************************

  # ************** Slice 1 Tab *************************
  if {$sliceNum == 4} {
    set DAC_Slice01_Enable [ipgui::add_param $IPINST -parent $dac01_panel -name DAC_Slice01_Enable]
  }
  set DAC_Neg_Quadrature01 [ipgui::add_param $IPINST -parent $dac01_panel -name DAC_Neg_Quadrature01]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature01
  ipgui::add_row $IPINST -parent $dac01_panel
  set DAC_Invsinc_Ctrl01 [ipgui::add_param $IPINST -parent $dac01_panel -name DAC_Invsinc_Ctrl01]

  ipgui::add_row $IPINST -parent $dac01_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_01 [ ipgui::add_param  $IPINST -parent $dac01_panel  -name DAC_RESERVED_1_01]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_01
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS01 [ ipgui::add_param  $IPINST -parent $dac01_panel  -name DAC_TDD_RTS01 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS01
  }
  
  ipgui::add_row $IPINST -parent $dac01_panel

  set DacDataSettings01 [ipgui::add_group $IPINST -parent $dac01_panel -name DacDataSettings01 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings01

  set DAC_Data_Type01 [ipgui::add_param $IPINST -parent $DacDataSettings01 -name DAC_Data_Type01 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type01
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type01

  set DAC_Interpolation_Mode01 [ipgui::add_param $IPINST -parent $DacDataSettings01 -name DAC_Interpolation_Mode01 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode01
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings01 -name dac01_interp -tclproc update_dac01_interpolation_rate
  }

  set DAC_Data_Width01 [ ipgui::add_param  $IPINST -parent $DacDataSettings01  -name DAC_Data_Width01 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width01
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings01 -name dac01_aclk -tclproc update_dac01_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode01 [ ipgui::add_param  $IPINST -parent $DacDataSettings01  -name DAC_Mode01 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode01
  }

  ipgui::add_row $IPINST -parent $dac01_panel

  set DacMixerSettings01 [ipgui::add_group $IPINST -parent $dac01_panel -name DacMixerSettings01 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings01

  set DAC_Mixer_Type01 [ipgui::add_param $IPINST -parent $DacMixerSettings01 -name DAC_Mixer_Type01 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type01

  set DAC_Mixer_Mode01 [ipgui::add_param $IPINST -parent $DacMixerSettings01 -name DAC_Mixer_Mode01 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode01

  set DAC_NCO_Freq01 [ipgui::add_param $IPINST -parent $DacMixerSettings01 -name DAC_NCO_Freq01 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq01 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq01

  set DAC_NCO_Phase01 [ipgui::add_param $IPINST -parent $DacMixerSettings01 -name DAC_NCO_Phase01 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase01 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase01

  set DAC_Coarse_Mixer_Freq01 [ipgui::add_param $IPINST -parent $DacMixerSettings01 -name DAC_Coarse_Mixer_Freq01 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq01

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings01 -name dac01_freqText -tclproc coarseFreqText01
  }

  ipgui::add_row $IPINST -parent $dac01_panel

  set DacAnalogSettings01 [ipgui::add_group $IPINST -parent $dac01_panel -name DacAnalogSettings01 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings01

  set DAC_Nyquist01 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings01 -name DAC_Nyquist01]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist01

  set DAC_Decoder_Mode01 [ipgui::add_param $IPINST -parent $DacAnalogSettings01 -name DAC_Decoder_Mode01 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode01

  # ****************************************************

  # ************** Slice 2 Tab *************************
  if {$sliceNum == 4} {
    set DAC_Slice02_Enable [ipgui::add_param $IPINST -parent $dac02_panel -name DAC_Slice02_Enable]
  } elseif {$sliceNum == 2} {
    set DAC_Slice02_Enable [ipgui::add_param $IPINST -parent $slice42_tab -name DAC_Slice02_Enable -layout vertical]
  }
  
  if {$sliceNum == 2 || $sliceNum == 1} {
    set dac02_sub_panel [ipgui::add_group $IPINST -parent $slice42_tab -name "DUC Configuration" -layout horizontal]
    
    set dac02_panel [ipgui::add_group $IPINST -parent $dac02_sub_panel -name dac02_panel -layout horizontal]
    set_property display_name "DUC 2" $dac02_panel
    set dac03_panel [ipgui::add_group $IPINST -parent $dac02_sub_panel -name dac03_panel -layout horizontal]
    set_property display_name "DUC 3" $dac03_panel
    
  }
  
  set DAC_Neg_Quadrature02 [ipgui::add_param $IPINST -parent $dac02_panel -name DAC_Neg_Quadrature02]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature02
  ipgui::add_row $IPINST -parent $dac02_panel
  set DAC_Invsinc_Ctrl02 [ipgui::add_param $IPINST -parent $dac02_panel -name DAC_Invsinc_Ctrl02]

  ipgui::add_row $IPINST -parent $dac02_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_02 [ ipgui::add_param  $IPINST -parent $dac02_panel  -name DAC_RESERVED_1_02]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_02
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS02 [ ipgui::add_param  $IPINST -parent $dac02_panel  -name DAC_TDD_RTS02 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS02
  }
  
  ipgui::add_row $IPINST -parent $dac02_panel

  set DacDataSettings02 [ipgui::add_group $IPINST -parent $dac02_panel -name DacDataSettings02 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings02

  set DAC_Data_Type02 [ipgui::add_param $IPINST -parent $DacDataSettings02 -name DAC_Data_Type02 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type02
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type02

  set DAC_Interpolation_Mode02 [ipgui::add_param $IPINST -parent $DacDataSettings02 -name DAC_Interpolation_Mode02 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode02
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings02 -name dac02_interp -tclproc update_dac02_interpolation_rate
  }

  set DAC_Data_Width02 [ ipgui::add_param  $IPINST -parent $DacDataSettings02  -name DAC_Data_Width02 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width02
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings02 -name dac02_aclk -tclproc update_dac02_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode02 [ ipgui::add_param  $IPINST -parent $DacDataSettings02  -name DAC_Mode02 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode02
  }

  ipgui::add_row $IPINST -parent $dac02_panel

  set DacMixerSettings02 [ipgui::add_group $IPINST -parent $dac02_panel -name DacMixerSettings02 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings02

  set DAC_Mixer_Type02 [ipgui::add_param $IPINST -parent $DacMixerSettings02 -name DAC_Mixer_Type02 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type02

  set DAC_Mixer_Mode02 [ipgui::add_param $IPINST -parent $DacMixerSettings02 -name DAC_Mixer_Mode02 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode02

  set DAC_NCO_Freq02 [ipgui::add_param $IPINST -parent $DacMixerSettings02 -name DAC_NCO_Freq02 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq02 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq02

  set DAC_NCO_Phase02 [ipgui::add_param $IPINST -parent $DacMixerSettings02 -name DAC_NCO_Phase02 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase02 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase02

  set DAC_Coarse_Mixer_Freq02 [ipgui::add_param $IPINST -parent $DacMixerSettings02 -name DAC_Coarse_Mixer_Freq02 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq02

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings02 -name dac02_freqText -tclproc coarseFreqText02
  }

  ipgui::add_row $IPINST -parent $dac02_panel

  set DacAnalogSettings02 [ipgui::add_group $IPINST -parent $dac02_panel -name DacAnalogSettings02 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings02

  set DAC_Nyquist02 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings02 -name DAC_Nyquist02]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist02

  set DAC_Decoder_Mode02 [ipgui::add_param $IPINST -parent $DacAnalogSettings02 -name DAC_Decoder_Mode02 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode02

  # ****************************************************

  # ************** Slice 3 Tab *************************
  if {$sliceNum == 4} {
    set DAC_Slice03_Enable [ipgui::add_param $IPINST -parent $dac03_panel -name DAC_Slice03_Enable]
  }
  set DAC_Neg_Quadrature03 [ipgui::add_param $IPINST -parent $dac03_panel -name DAC_Neg_Quadrature03]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature03
  ipgui::add_row $IPINST -parent $dac03_panel
  set DAC_Invsinc_Ctrl03 [ipgui::add_param $IPINST -parent $dac03_panel -name DAC_Invsinc_Ctrl03]

  ipgui::add_row $IPINST -parent $dac03_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_03 [ ipgui::add_param  $IPINST -parent $dac03_panel  -name DAC_RESERVED_1_03]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_03
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS03 [ ipgui::add_param  $IPINST -parent $dac03_panel  -name DAC_TDD_RTS03 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS03
  }
  
  ipgui::add_row $IPINST -parent $dac03_panel

  set DacDataSettings03 [ipgui::add_group $IPINST -parent $dac03_panel -name DacDataSettings03 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings03

  set DAC_Data_Type03 [ipgui::add_param $IPINST -parent $DacDataSettings03 -name DAC_Data_Type03 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type03
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type03

  set DAC_Interpolation_Mode03 [ipgui::add_param $IPINST -parent $DacDataSettings03 -name DAC_Interpolation_Mode03 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode03
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings03 -name dac03_interp -tclproc update_dac03_interpolation_rate
  }

  set DAC_Data_Width03 [ ipgui::add_param  $IPINST -parent $DacDataSettings03  -name DAC_Data_Width03 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width03
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings03 -name dac03_aclk -tclproc update_dac03_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode03 [ ipgui::add_param  $IPINST -parent $DacDataSettings03  -name DAC_Mode03 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode03
  }

  ipgui::add_row $IPINST -parent $dac03_panel

  set DacMixerSettings03 [ipgui::add_group $IPINST -parent $dac03_panel -name DacMixerSettings03 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings03

  set DAC_Mixer_Type03 [ipgui::add_param $IPINST -parent $DacMixerSettings03 -name DAC_Mixer_Type03 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type03

  set DAC_Mixer_Mode03 [ipgui::add_param $IPINST -parent $DacMixerSettings03 -name DAC_Mixer_Mode03 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode03

  set DAC_NCO_Freq03 [ipgui::add_param $IPINST -parent $DacMixerSettings03 -name DAC_NCO_Freq03 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq03 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq03

  set DAC_NCO_Phase03 [ipgui::add_param $IPINST -parent $DacMixerSettings03 -name DAC_NCO_Phase03 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase03 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase03

  set DAC_Coarse_Mixer_Freq03 [ipgui::add_param $IPINST -parent $DacMixerSettings03 -name DAC_Coarse_Mixer_Freq03 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq03

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings03 -name dac03_freqText -tclproc coarseFreqText03
  }

  ipgui::add_row $IPINST -parent $dac03_panel

  set DacAnalogSettings03 [ipgui::add_group $IPINST -parent $dac03_panel -name DacAnalogSettings03 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings03

  set DAC_Nyquist03 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings03 -name DAC_Nyquist03]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist03

  set DAC_Decoder_Mode03 [ipgui::add_param $IPINST -parent $DacAnalogSettings03 -name DAC_Decoder_Mode03 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode03

  # ****************************************************

  # --------------------------------------------------------------------------------
  # -------------------------------- Tile 5 ----------------------------------------
  # --------------------------------------------------------------------------------
  set sliceNum [get_totalSlices 1 1 $device 0]
  
  if {$deviceType == 0 || $deviceType == 1} {
    set DAC1_Multi_Sync [ipgui::add_group $IPINST -parent $dac1_tab -name DAC1_Multi_Sync -layout vertical]
    set_property display_name "Multi Tile Sync" $DAC1_Multi_Sync
    set DAC1_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $DAC1_Multi_Sync -name DAC1_Multi_Tile_Sync]
    set_property tooltip "This option will enable Multi Tile Sync for DAC Tile $dac1" $DAC1_Multi_Tile_Sync
    
    # Creating Multi Band Group
    set DAC1_Band_Group [ipgui::add_group $IPINST -parent $dac1_tab -name DAC1_Band_Group]
    set_property display_name "Converter Band Mode" $DAC1_Band_Group
    set DAC1_Band [ipgui::add_param $IPINST -parent $DAC1_Band_Group -name DAC1_Band -widget comboBox]
  } else {  
    set dac1_top_panel [ipgui::add_panel $IPINST -parent $dac1_tab -name dac1_top_panel -layout horizontal]
    set_property display_name "" $dac1_top_panel
    
    set dac1_mts_panel [ipgui::add_panel $IPINST -parent $dac1_top_panel -name dac1_mts_panel -layout vertical]
    set_property display_name "" $dac1_mts_panel
    # Creating Multi Tile Sync Group
    set DAC1_Multi_Sync [ipgui::add_group $IPINST -parent $dac1_mts_panel -name DAC1_Multi_Sync -layout vertical]
    set_property display_name "Multi Tile Sync" $DAC1_Multi_Sync
    set DAC1_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $DAC1_Multi_Sync -name DAC1_Multi_Tile_Sync]
    set_property tooltip "This option will enable Multi Tile Sync for DAC Tile $dac1" $DAC1_Multi_Tile_Sync
    
    # Creating Multi Band Group
    set DAC1_Band_Group [ipgui::add_group $IPINST -parent $dac1_mts_panel -name DAC1_Band_Group]
    set_property display_name "Converter Band Mode" $DAC1_Band_Group
    set DAC1_Band [ipgui::add_param $IPINST -parent $DAC1_Band_Group -name DAC1_Band -widget comboBox]
    
    # Creating VOP Group
    set dac1_vop_panel [ipgui::add_panel $IPINST -parent $dac1_top_panel -name dac1_vop_panel -layout vertical]
    set_property display_name "" $dac1_vop_panel
    
    # Creating Link Coupling Group
    set DAC1_Coupling_Group [ipgui::add_group $IPINST -parent $dac1_vop_panel -name DAC1_Coupling_Group]
    set_property display_name "Coupling Mode" $DAC1_Coupling_Group
    set DAC1_Link_Coupling [ipgui::add_param $IPINST -widget comboBox -parent $DAC1_Coupling_Group -name DAC1_Link_Coupling]
    set_property tooltip "This option will set the coupling mode for DAC Tile $dac1" $DAC1_Link_Coupling
    
    set DAC1_VOP_Group [ipgui::add_group $IPINST -parent $dac1_vop_panel -name DAC1_VOP_Group]
    set_property display_name "Variable Output Current" $DAC1_VOP_Group
    set DAC1_VOP [ipgui::add_param $IPINST -parent $DAC1_VOP_Group -name DAC1_VOP]
    set_property tooltip "This option will set the Variable Output Current for DAC Tile $dac1 if DAC VOP Mode is enabled" $DAC1_VOP
  }

  ipgui::add_row $IPINST -parent $dac1_tab

  # Create a Group for the nested ADC tabs
  set DAC1Config [ipgui::add_group $IPINST -parent $dac1_tab -name DAC1Config -layout vertical]
  set_property display_name "Converter Configuration" $DAC1Config

  # Create the tabs for each slice within the Tile
  if {$sliceNum == 4 || $sliceNum == 0} {
    set slice50_tab [ipgui::add_page $IPINST -parent $DAC1Config -layout horizontal -name slice50_tab]
    set_property display_name "DAC Pair 0,1" $slice50_tab
    set slice52_tab [ipgui::add_page $IPINST -parent $DAC1Config -layout horizontal -name slice52_tab]
    set_property display_name "DAC Pair 2,3" $slice52_tab

    set dac10_panel [ipgui::add_group $IPINST -parent $slice50_tab -name dac10_panel -layout horizontal]
    set_property display_name "DAC 0" $dac10_panel
    set dac11_panel [ipgui::add_group $IPINST -parent $slice50_tab -name dac11_panel -layout horizontal]
    set_property display_name "DAC 1" $dac11_panel

    set dac12_panel [ipgui::add_group $IPINST -parent $slice52_tab -name dac12_panel -layout horizontal]
    set_property display_name "DAC 2" $dac12_panel
    set dac13_panel [ipgui::add_group $IPINST -parent $slice52_tab -name dac13_panel -layout horizontal]
    set_property display_name "DAC 3" $dac13_panel
  } elseif {$sliceNum == 2} {
    set slice50_tab [ipgui::add_page $IPINST -parent $DAC1Config -layout vertical -name slice50_tab]
    set_property display_name "DAC 0" $slice50_tab
    set slice52_tab [ipgui::add_page $IPINST -parent $DAC1Config -layout vertical -name slice52_tab]
    set_property display_name "DAC 1" $slice52_tab
  } else {
    set slice50_tab [ipgui::add_page $IPINST -parent $DAC1Config -layout vertical -name slice50_tab]
    set_property display_name "DUC Pair 0,1" $slice50_tab
    set slice52_tab [ipgui::add_page $IPINST -parent $DAC1Config -layout vertical -name slice52_tab]
    set_property display_name "DUC Pair 2,3" $slice52_tab
  }

  set dummyPanel10 [ipgui::add_panel $IPINST -parent $slice50_tab -name dummyPanel10 -layout horizontal]
  set blank10 [ipgui::add_static_text  $IPINST -name blank10 -parent $dummyPanel10 -text " "]
  set dummyPanel11 [ipgui::add_panel $IPINST -parent $slice52_tab -name dummyPanel11 -layout horizontal]
  set blank11 [ipgui::add_static_text  $IPINST -name blank11 -parent $dummyPanel11 -text " "]

  # ************** Slice 0 Tab *************************
  if {$sliceNum == 2 || $sliceNum == 1} {
    set DAC_Slice10_Enable [ipgui::add_param $IPINST -parent $slice50_tab -name DAC_Slice10_Enable -layout vertical]
    set dac10_sub_panel [ipgui::add_group $IPINST -parent $slice50_tab -name "DUC Configuration" -layout horizontal]
    
    set dac10_panel [ipgui::add_group $IPINST -parent $dac10_sub_panel -name dac10_panel -layout horizontal]
    set_property display_name "DUC 0" $dac10_panel
    set dac11_panel [ipgui::add_group $IPINST -parent $dac10_sub_panel -name dac11_panel -layout horizontal]
    set_property display_name "DUC 1" $dac11_panel    
  } else {
    set DAC_Slice10_Enable [ipgui::add_param $IPINST -parent $dac10_panel -name DAC_Slice10_Enable]
  }
  
  
  set DAC_Neg_Quadrature10 [ipgui::add_param $IPINST -parent $dac10_panel -name DAC_Neg_Quadrature10]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature10
  ipgui::add_row $IPINST -parent $dac10_panel
  set DAC_Invsinc_Ctrl10 [ipgui::add_param $IPINST -parent $dac10_panel -name DAC_Invsinc_Ctrl10]

  ipgui::add_row $IPINST -parent $dac10_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_10 [ ipgui::add_param  $IPINST -parent $dac10_panel  -name DAC_RESERVED_1_10]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_10
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS10 [ ipgui::add_param  $IPINST -parent $dac10_panel  -name DAC_TDD_RTS10 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS10
  }
  
  ipgui::add_row $IPINST -parent $dac10_panel

  set DacDataSettings10 [ipgui::add_group $IPINST -parent $dac10_panel -name DacDataSettings10 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings10

  set DAC_Data_Type10 [ipgui::add_param $IPINST -parent $DacDataSettings10 -name DAC_Data_Type10 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type10
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type10

  set DAC_Interpolation_Mode10 [ipgui::add_param $IPINST -parent $DacDataSettings10 -name DAC_Interpolation_Mode10 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode10
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings10 -name dac10_interp -tclproc update_dac10_interpolation_rate
  }

  set DAC_Data_Width10 [ ipgui::add_param  $IPINST -parent $DacDataSettings10  -name DAC_Data_Width10 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width10
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings10 -name dac10_aclk -tclproc update_dac10_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode10 [ ipgui::add_param  $IPINST -parent $DacDataSettings10  -name DAC_Mode10 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode10
  }

  ipgui::add_row $IPINST -parent $dac10_panel

  set DacMixerSettings10 [ipgui::add_group $IPINST -parent $dac10_panel -name DacMixerSettings10 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings10

  set DAC_Mixer_Type10 [ipgui::add_param $IPINST -parent $DacMixerSettings10 -name DAC_Mixer_Type10 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type10

  set DAC_Mixer_Mode10 [ipgui::add_param $IPINST -parent $DacMixerSettings10 -name DAC_Mixer_Mode10 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode10

  set DAC_NCO_Freq10 [ipgui::add_param $IPINST -parent $DacMixerSettings10 -name DAC_NCO_Freq10 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq10 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq10

  set DAC_NCO_Phase10 [ipgui::add_param $IPINST -parent $DacMixerSettings10 -name DAC_NCO_Phase10 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase10 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase10

  set DAC_Coarse_Mixer_Freq10 [ipgui::add_param $IPINST -parent $DacMixerSettings10 -name DAC_Coarse_Mixer_Freq10 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq10

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings10 -name dac10_freqText -tclproc coarseFreqText10
  }

  ipgui::add_row $IPINST -parent $dac10_panel

  set DacAnalogSettings10 [ipgui::add_group $IPINST -parent $dac10_panel -name DacAnalogSettings10 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings10

  set DAC_Nyquist10 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings10 -name DAC_Nyquist10]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist10

  set DAC_Decoder_Mode10 [ipgui::add_param $IPINST -parent $DacAnalogSettings10 -name DAC_Decoder_Mode10 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode10

  # ****************************************************

  # ************** Slice 1 Tab *************************
  if {$sliceNum == 4} {
    set DAC_Slice11_Enable [ipgui::add_param $IPINST -parent $dac11_panel -name DAC_Slice11_Enable]
  }
  set DAC_Neg_Quadrature11 [ipgui::add_param $IPINST -parent $dac11_panel -name DAC_Neg_Quadrature11]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature11
  ipgui::add_row $IPINST -parent $dac11_panel
  set DAC_Invsinc_Ctrl11 [ipgui::add_param $IPINST -parent $dac11_panel -name DAC_Invsinc_Ctrl11]

  ipgui::add_row $IPINST -parent $dac11_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_11 [ ipgui::add_param  $IPINST -parent $dac11_panel  -name DAC_RESERVED_1_11]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_11
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS11 [ ipgui::add_param  $IPINST -parent $dac11_panel  -name DAC_TDD_RTS11 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS11
  }
  
  ipgui::add_row $IPINST -parent $dac11_panel

  set DacDataSettings11 [ipgui::add_group $IPINST -parent $dac11_panel -name DacDataSettings11 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings11

  set DAC_Data_Type11 [ipgui::add_param $IPINST -parent $DacDataSettings11 -name DAC_Data_Type11 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type11
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type11

  set DAC_Interpolation_Mode11 [ipgui::add_param $IPINST -parent $DacDataSettings11 -name DAC_Interpolation_Mode11 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode11
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings11 -name dac11_interp -tclproc update_dac11_interpolation_rate
  }

  set DAC_Data_Width11 [ ipgui::add_param  $IPINST -parent $DacDataSettings11  -name DAC_Data_Width11 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width11
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings11 -name dac11_aclk -tclproc update_dac11_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode11 [ ipgui::add_param  $IPINST -parent $DacDataSettings11  -name DAC_Mode11 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode11
    }

  ipgui::add_row $IPINST -parent $dac11_panel

  set DacMixerSettings11 [ipgui::add_group $IPINST -parent $dac11_panel -name DacMixerSettings11 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings11

  set DAC_Mixer_Type11 [ipgui::add_param $IPINST -parent $DacMixerSettings11 -name DAC_Mixer_Type11 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type11

  set DAC_Mixer_Mode11 [ipgui::add_param $IPINST -parent $DacMixerSettings11 -name DAC_Mixer_Mode11 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode11

  set DAC_NCO_Freq11 [ipgui::add_param $IPINST -parent $DacMixerSettings11 -name DAC_NCO_Freq11 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq11 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq11

  set DAC_NCO_Phase11 [ipgui::add_param $IPINST -parent $DacMixerSettings11 -name DAC_NCO_Phase11 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase11 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase11

  set DAC_Coarse_Mixer_Freq11 [ipgui::add_param $IPINST -parent $DacMixerSettings11 -name DAC_Coarse_Mixer_Freq11 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq11

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings11 -name dac11_freqText -tclproc coarseFreqText11
  }

  ipgui::add_row $IPINST -parent $dac11_panel

  set DacAnalogSettings11 [ipgui::add_group $IPINST -parent $dac11_panel -name DacAnalogSettings11 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings11

  set DAC_Nyquist11 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings11 -name DAC_Nyquist11]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist11

  set DAC_Decoder_Mode11 [ipgui::add_param $IPINST -parent $DacAnalogSettings11 -name DAC_Decoder_Mode11 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode11

  # ****************************************************

  # ************** Slice 2 Tab *************************
  if {$sliceNum == 4} {
    set DAC_Slice12_Enable [ipgui::add_param $IPINST -parent $dac12_panel -name DAC_Slice12_Enable]
  } elseif {$sliceNum == 2} {
    set DAC_Slice12_Enable [ipgui::add_param $IPINST -parent $slice52_tab -name DAC_Slice12_Enable -layout vertical]
  }
  
  if {$sliceNum == 2 || $sliceNum == 1} {
    set dac12_sub_panel [ipgui::add_group $IPINST -parent $slice52_tab -name "DUC Configuration" -layout horizontal]
    
    set dac12_panel [ipgui::add_group $IPINST -parent $dac12_sub_panel -name dac12_panel -layout horizontal]
    set_property display_name "DUC 2" $dac12_panel
    set dac13_panel [ipgui::add_group $IPINST -parent $dac12_sub_panel -name dac13_panel -layout horizontal]
    set_property display_name "DUC 3" $dac13_panel
    
  } 
  
  set DAC_Neg_Quadrature12 [ipgui::add_param $IPINST -parent $dac12_panel -name DAC_Neg_Quadrature12]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature12
  ipgui::add_row $IPINST -parent $dac12_panel
  set DAC_Invsinc_Ctrl12 [ipgui::add_param $IPINST -parent $dac12_panel -name DAC_Invsinc_Ctrl12]

  ipgui::add_row $IPINST -parent $dac12_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_12 [ ipgui::add_param  $IPINST -parent $dac12_panel  -name DAC_RESERVED_1_12]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_12
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS12 [ ipgui::add_param  $IPINST -parent $dac12_panel  -name DAC_TDD_RTS12 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS12
  }
  
  ipgui::add_row $IPINST -parent $dac12_panel

  set DacDataSettings12 [ipgui::add_group $IPINST -parent $dac12_panel -name DacDataSettings12 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings12

  set DAC_Data_Type12 [ipgui::add_param $IPINST -parent $DacDataSettings12 -name DAC_Data_Type12 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type12
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type12

  set DAC_Interpolation_Mode12 [ipgui::add_param $IPINST -parent $DacDataSettings12 -name DAC_Interpolation_Mode12 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode12
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings12 -name dac12_interp -tclproc update_dac12_interpolation_rate
  }

  set DAC_Data_Width12 [ ipgui::add_param  $IPINST -parent $DacDataSettings12  -name DAC_Data_Width12 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width12
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings12 -name dac12_aclk -tclproc update_dac12_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode12 [ ipgui::add_param  $IPINST -parent $DacDataSettings12  -name DAC_Mode12 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode12
  }

  ipgui::add_row $IPINST -parent $dac12_panel

  set DacMixerSettings12 [ipgui::add_group $IPINST -parent $dac12_panel -name DacMixerSettings12 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings12

  set DAC_Mixer_Type12 [ipgui::add_param $IPINST -parent $DacMixerSettings12 -name DAC_Mixer_Type12 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type12

  set DAC_Mixer_Mode12 [ipgui::add_param $IPINST -parent $DacMixerSettings12 -name DAC_Mixer_Mode12 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode12

  set DAC_NCO_Freq12 [ipgui::add_param $IPINST -parent $DacMixerSettings12 -name DAC_NCO_Freq12 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq12 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq12

  set DAC_NCO_Phase12 [ipgui::add_param $IPINST -parent $DacMixerSettings12 -name DAC_NCO_Phase12 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase12 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase12

  set DAC_Coarse_Mixer_Freq12 [ipgui::add_param $IPINST -parent $DacMixerSettings12 -name DAC_Coarse_Mixer_Freq12 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq12

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings12 -name dac12_freqText -tclproc coarseFreqText12
  }

  ipgui::add_row $IPINST -parent $dac12_panel

  set DacAnalogSettings12 [ipgui::add_group $IPINST -parent $dac12_panel -name DacAnalogSettings12 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings12

  set DAC_Nyquist12 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings12 -name DAC_Nyquist12]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist12

  set DAC_Decoder_Mode12 [ipgui::add_param $IPINST -parent $DacAnalogSettings12 -name DAC_Decoder_Mode12 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode12

  # ****************************************************

  # ************** Slice 3 Tab *************************
  if {$sliceNum == 4} {
    set DAC_Slice13_Enable [ipgui::add_param $IPINST -parent $dac13_panel -name DAC_Slice13_Enable]
  }
  set DAC_Neg_Quadrature13 [ipgui::add_param $IPINST -parent $dac13_panel -name DAC_Neg_Quadrature13]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature13
  ipgui::add_row $IPINST -parent $dac13_panel
  set DAC_Invsinc_Ctrl13 [ipgui::add_param $IPINST -parent $dac13_panel -name DAC_Invsinc_Ctrl13]

  ipgui::add_row $IPINST -parent $dac13_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_13 [ ipgui::add_param  $IPINST -parent $dac13_panel  -name DAC_RESERVED_1_13]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_13
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS13 [ ipgui::add_param  $IPINST -parent $dac13_panel  -name DAC_TDD_RTS13 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS13
  }
  
  ipgui::add_row $IPINST -parent $dac13_panel

  set DacDataSettings13 [ipgui::add_group $IPINST -parent $dac13_panel -name DacDataSettings13 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings13

  set DAC_Data_Type13 [ipgui::add_param $IPINST -parent $DacDataSettings13 -name DAC_Data_Type13 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type13
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type13

  set DAC_Interpolation_Mode13 [ipgui::add_param $IPINST -parent $DacDataSettings13 -name DAC_Interpolation_Mode13 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode13
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings13 -name dac13_interp -tclproc update_dac13_interpolation_rate
  }

  set DAC_Data_Width13 [ ipgui::add_param  $IPINST -parent $DacDataSettings13  -name DAC_Data_Width13 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width13
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings13 -name dac13_aclk -tclproc update_dac13_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode13 [ ipgui::add_param  $IPINST -parent $DacDataSettings13  -name DAC_Mode13 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode13
  }

  ipgui::add_row $IPINST -parent $dac13_panel

  set DacMixerSettings13 [ipgui::add_group $IPINST -parent $dac13_panel -name DacMixerSettings13 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings13

  set DAC_Mixer_Type13 [ipgui::add_param $IPINST -parent $DacMixerSettings13 -name DAC_Mixer_Type13 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type13

  set DAC_Mixer_Mode13 [ipgui::add_param $IPINST -parent $DacMixerSettings13 -name DAC_Mixer_Mode13 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode13

  set DAC_NCO_Freq13 [ipgui::add_param $IPINST -parent $DacMixerSettings13 -name DAC_NCO_Freq13 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq13 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq13

  set DAC_NCO_Phase13 [ipgui::add_param $IPINST -parent $DacMixerSettings13 -name DAC_NCO_Phase13 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase13 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase13

  set DAC_Coarse_Mixer_Freq13 [ipgui::add_param $IPINST -parent $DacMixerSettings13 -name DAC_Coarse_Mixer_Freq13 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq13

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings13 -name dac13_freqText -tclproc coarseFreqText13
  }

  ipgui::add_row $IPINST -parent $dac13_panel

  set DacAnalogSettings13 [ipgui::add_group $IPINST -parent $dac13_panel -name DacAnalogSettings13 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings13

  set DAC_Nyquist13 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings13 -name DAC_Nyquist13]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist13

  set DAC_Decoder_Mode13 [ipgui::add_param $IPINST -parent $DacAnalogSettings13 -name DAC_Decoder_Mode13 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode13

  # ****************************************************

  # --------------------------------------------------------------------------------
  # -------------------------------- Tile 6 ----------------------------------------
  # --------------------------------------------------------------------------------
  set sliceNum [get_totalSlices 2 1 $device 0]
  
  if {$deviceType == 0 || $deviceType == 1} {
    # Creating Multi Tile Sync Group
    set DAC2_Multi_Sync [ipgui::add_group $IPINST -parent $dac2_tab -name DAC2_Multi_Sync -layout vertical]
    set_property display_name "Multi Tile Sync" $DAC2_Multi_Sync
    set DAC2_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $DAC2_Multi_Sync -name DAC2_Multi_Tile_Sync]
    set_property tooltip "This option will enable Multi Tile Sync for DAC Tile $dac2" $DAC2_Multi_Tile_Sync
    
    # Creating Multi Band Group
    set DAC2_Band_Group [ipgui::add_group $IPINST -parent $dac2_tab -name DAC2_Band_Group]
    set_property display_name "Converter Band Mode" $DAC2_Band_Group
    set DAC2_Band [ipgui::add_param $IPINST -parent $DAC2_Band_Group -name DAC2_Band -widget comboBox]
  } else { 
    set dac2_top_panel [ipgui::add_panel $IPINST -parent $dac2_tab -name dac2_top_panel -layout horizontal]
    set_property display_name "" $dac2_top_panel
    
    set dac2_mts_panel [ipgui::add_panel $IPINST -parent $dac2_top_panel -name dac2_mts_panel -layout vertical]
    set_property display_name "" $dac2_mts_panel
    # Creating Multi Tile Sync Group
    set DAC2_Multi_Sync [ipgui::add_group $IPINST -parent $dac2_mts_panel -name DAC2_Multi_Sync -layout vertical]
    set_property display_name "Multi Tile Sync" $DAC2_Multi_Sync
    set DAC2_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $DAC2_Multi_Sync -name DAC2_Multi_Tile_Sync]
    set_property tooltip "This option will enable Multi Tile Sync for DAC Tile $dac2" $DAC2_Multi_Tile_Sync
    
    # Creating Multi Band Group
    set DAC2_Band_Group [ipgui::add_group $IPINST -parent $dac2_mts_panel -name DAC2_Band_Group]
    set_property display_name "Converter Band Mode" $DAC2_Band_Group
    set DAC2_Band [ipgui::add_param $IPINST -parent $DAC2_Band_Group -name DAC2_Band -widget comboBox]
    
    # Creating VOP Group
    set dac2_vop_panel [ipgui::add_panel $IPINST -parent $dac2_top_panel -name dac2_vop_panel -layout vertical]
    set_property display_name "" $dac2_vop_panel
    
    # Creating Link Coupling Group
    set DAC2_Coupling_Group [ipgui::add_group $IPINST -parent $dac2_vop_panel -name DAC2_Coupling_Group]
    set_property display_name "Coupling Mode" $DAC2_Coupling_Group
    set DAC2_Link_Coupling [ipgui::add_param $IPINST -widget comboBox -parent $DAC2_Coupling_Group -name DAC2_Link_Coupling]
    set_property tooltip "This option will set the coupling mode for DAC Tile $dac2" $DAC2_Link_Coupling
    
    set DAC2_VOP_Group [ipgui::add_group $IPINST -parent $dac2_vop_panel -name DAC2_VOP_Group]
    set_property display_name "Variable Output Current" $DAC2_VOP_Group
    set DAC2_VOP [ipgui::add_param $IPINST -parent $DAC2_VOP_Group -name DAC2_VOP]
    set_property tooltip "This option will set the Variable Output Current for DAC Tile $dac2 if DAC VOP Mode is enabled" $DAC2_VOP
  }

  ipgui::add_row $IPINST -parent $dac2_tab

  # Create a Group for the nested ADC tabs
  set DAC2Config [ipgui::add_group $IPINST -parent $dac2_tab -name DAC2Config -layout vertical]
  set_property display_name "Converter Configuration" $DAC2Config

  # Create the tabs for each slice within the Tile
  if {$sliceNum == 4 || $sliceNum == 0} {
    set slice60_tab [ipgui::add_page $IPINST -parent $DAC2Config -layout horizontal -name slice60_tab]
    set_property display_name "DAC Pair 0,1" $slice60_tab
    set slice62_tab [ipgui::add_page $IPINST -parent $DAC2Config -layout horizontal -name slice62_tab]
    set_property display_name "DAC Pair 2,3" $slice62_tab

    set dac20_panel [ipgui::add_group $IPINST -parent $slice60_tab -name dac20_panel -layout horizontal]
    set_property display_name "DAC 0" $dac20_panel
    set dac21_panel [ipgui::add_group $IPINST -parent $slice60_tab -name dac21_panel -layout horizontal]
    set_property display_name "DAC 1" $dac21_panel

    set dac22_panel [ipgui::add_group $IPINST -parent $slice62_tab -name dac22_panel -layout horizontal]
    set_property display_name "DAC 2" $dac22_panel
    set dac23_panel [ipgui::add_group $IPINST -parent $slice62_tab -name dac23_panel -layout horizontal]
    set_property display_name "DAC 3" $dac23_panel
  } elseif {$sliceNum == 2} {
    set slice60_tab [ipgui::add_page $IPINST -parent $DAC2Config -layout vertical -name slice60_tab]
    set_property display_name "DAC 0" $slice60_tab
    set slice62_tab [ipgui::add_page $IPINST -parent $DAC2Config -layout vertical -name slice62_tab]
    set_property display_name "DAC 1" $slice62_tab
  } else {
    set slice60_tab [ipgui::add_page $IPINST -parent $DAC2Config -layout vertical -name slice60_tab]
    set_property display_name "DUC Pair 0,1" $slice60_tab
    set slice62_tab [ipgui::add_page $IPINST -parent $DAC2Config -layout vertical -name slice62_tab]
    set_property display_name "DUC Pair 2,3" $slice62_tab
  }

  set dummyPanel12 [ipgui::add_panel $IPINST -parent $slice60_tab -name dummyPanel12 -layout horizontal]
  set blank12 [ipgui::add_static_text  $IPINST -name blank12 -parent $dummyPanel12 -text " "]
  set dummyPanel13 [ipgui::add_panel $IPINST -parent $slice62_tab -name dummyPanel13 -layout horizontal]
  set blank13 [ipgui::add_static_text  $IPINST -name blank13 -parent $dummyPanel13 -text " "]

  # ************** Slice 0 Tab *************************
  if {$sliceNum == 2 || $sliceNum == 1} {
    set DAC_Slice20_Enable [ipgui::add_param $IPINST -parent $slice60_tab -name DAC_Slice20_Enable -layout vertical]
    set dac20_sub_panel [ipgui::add_group $IPINST -parent $slice60_tab -name "DUC Configuration" -layout horizontal]
    
    set dac20_panel [ipgui::add_group $IPINST -parent $dac20_sub_panel -name dac20_panel -layout horizontal]
    set_property display_name "DUC 0" $dac20_panel
    set dac21_panel [ipgui::add_group $IPINST -parent $dac20_sub_panel -name dac21_panel -layout horizontal]
    set_property display_name "DUC 1" $dac21_panel    
  } else {
    set DAC_Slice20_Enable [ipgui::add_param $IPINST -parent $dac20_panel -name DAC_Slice20_Enable]
  } 
  
  set DAC_Neg_Quadrature20 [ipgui::add_param $IPINST -parent $dac20_panel -name DAC_Neg_Quadrature20]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature20
  ipgui::add_row $IPINST -parent $dac20_panel
  set DAC_Invsinc_Ctrl20 [ipgui::add_param $IPINST -parent $dac20_panel -name DAC_Invsinc_Ctrl20]

  ipgui::add_row $IPINST -parent $dac20_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_20 [ ipgui::add_param  $IPINST -parent $dac20_panel  -name DAC_RESERVED_1_20]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_20
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS20 [ ipgui::add_param  $IPINST -parent $dac20_panel  -name DAC_TDD_RTS20 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS20
  }
  
  ipgui::add_row $IPINST -parent $dac20_panel

  set DacDataSettings20 [ipgui::add_group $IPINST -parent $dac20_panel -name DacDataSettings20 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings20

  set DAC_Data_Type20 [ipgui::add_param $IPINST -parent $DacDataSettings20 -name DAC_Data_Type20 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type20
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type20

  set DAC_Interpolation_Mode20 [ipgui::add_param $IPINST -parent $DacDataSettings20 -name DAC_Interpolation_Mode20 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode20
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings20 -name dac20_interp -tclproc update_dac20_interpolation_rate
  }

  set DAC_Data_Width20 [ ipgui::add_param  $IPINST -parent $DacDataSettings20  -name DAC_Data_Width20 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width20
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings20 -name dac20_aclk -tclproc update_dac20_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode20 [ ipgui::add_param  $IPINST -parent $DacDataSettings20  -name DAC_Mode20 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode20
  }

  ipgui::add_row $IPINST -parent $dac20_panel

  set DacMixerSettings20 [ipgui::add_group $IPINST -parent $dac20_panel -name DacMixerSettings20 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings20

  set DAC_Mixer_Type20 [ipgui::add_param $IPINST -parent $DacMixerSettings20 -name DAC_Mixer_Type20 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type20

  set DAC_Mixer_Mode20 [ipgui::add_param $IPINST -parent $DacMixerSettings20 -name DAC_Mixer_Mode20 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode20

  set DAC_NCO_Freq20 [ipgui::add_param $IPINST -parent $DacMixerSettings20 -name DAC_NCO_Freq20 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq20 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq20

  set DAC_NCO_Phase20 [ipgui::add_param $IPINST -parent $DacMixerSettings20 -name DAC_NCO_Phase20 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase20 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase20

  set DAC_Coarse_Mixer_Freq20 [ipgui::add_param $IPINST -parent $DacMixerSettings20 -name DAC_Coarse_Mixer_Freq20 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq20

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings20 -name dac20_freqText -tclproc coarseFreqText20
  }

  ipgui::add_row $IPINST -parent $dac20_panel

  set DacAnalogSettings20 [ipgui::add_group $IPINST -parent $dac20_panel -name DacAnalogSettings20 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings20

  set DAC_Nyquist20 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings20 -name DAC_Nyquist20]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist20

  set DAC_Decoder_Mode20 [ipgui::add_param $IPINST -parent $DacAnalogSettings20 -name DAC_Decoder_Mode20 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode20

  # ****************************************************

  # ************** Slice 1 Tab *************************
  if {$sliceNum == 4} {
    set DAC_Slice21_Enable [ipgui::add_param $IPINST -parent $dac21_panel -name DAC_Slice21_Enable]
  }
  set DAC_Neg_Quadrature21 [ipgui::add_param $IPINST -parent $dac21_panel -name DAC_Neg_Quadrature21]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature21
  ipgui::add_row $IPINST -parent $dac21_panel
  set DAC_Invsinc_Ctrl21 [ipgui::add_param $IPINST -parent $dac21_panel -name DAC_Invsinc_Ctrl21]

  ipgui::add_row $IPINST -parent $dac21_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_21 [ ipgui::add_param  $IPINST -parent $dac21_panel  -name DAC_RESERVED_1_21]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_21
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS21 [ ipgui::add_param  $IPINST -parent $dac21_panel  -name DAC_TDD_RTS21 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS21
  }
  
  ipgui::add_row $IPINST -parent $dac21_panel

  set DacDataSettings21 [ipgui::add_group $IPINST -parent $dac21_panel -name DacDataSettings21 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings21

  set DAC_Data_Type21 [ipgui::add_param $IPINST -parent $DacDataSettings21 -name DAC_Data_Type21 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type21
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type21

  set DAC_Interpolation_Mode21 [ipgui::add_param $IPINST -parent $DacDataSettings21 -name DAC_Interpolation_Mode21 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode21
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings21 -name dac21_interp -tclproc update_dac21_interpolation_rate
  }

  set DAC_Data_Width21 [ ipgui::add_param  $IPINST -parent $DacDataSettings21  -name DAC_Data_Width21 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width21
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings21 -name dac21_aclk -tclproc update_dac21_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode21 [ ipgui::add_param  $IPINST -parent $DacDataSettings21  -name DAC_Mode21 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode21
  }

  ipgui::add_row $IPINST -parent $dac21_panel

  set DacMixerSettings21 [ipgui::add_group $IPINST -parent $dac21_panel -name DacMixerSettings21 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings21

  set DAC_Mixer_Type21 [ipgui::add_param $IPINST -parent $DacMixerSettings21 -name DAC_Mixer_Type21 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type21

  set DAC_Mixer_Mode21 [ipgui::add_param $IPINST -parent $DacMixerSettings21 -name DAC_Mixer_Mode21 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode21

  set DAC_NCO_Freq21 [ipgui::add_param $IPINST -parent $DacMixerSettings21 -name DAC_NCO_Freq21 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq21 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq21

  set DAC_NCO_Phase21 [ipgui::add_param $IPINST -parent $DacMixerSettings21 -name DAC_NCO_Phase21 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase21 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase21

  set DAC_Coarse_Mixer_Freq21 [ipgui::add_param $IPINST -parent $DacMixerSettings21 -name DAC_Coarse_Mixer_Freq21 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq21

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings21 -name dac21_freqText -tclproc coarseFreqText21
  }

  ipgui::add_row $IPINST -parent $dac21_panel

  set DacAnalogSettings21 [ipgui::add_group $IPINST -parent $dac21_panel -name DacAnalogSettings21 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings21

  set DAC_Nyquist21 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings21 -name DAC_Nyquist21]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist21

  set DAC_Decoder_Mode21 [ipgui::add_param $IPINST -parent $DacAnalogSettings21 -name DAC_Decoder_Mode21 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode21

  # ****************************************************

  # ************** Slice 2 Tab *************************
  if {$sliceNum == 4} {
    set DAC_Slice22_Enable [ipgui::add_param $IPINST -parent $dac22_panel -name DAC_Slice22_Enable]
  } elseif {$sliceNum == 2} {
    set DAC_Slice22_Enable [ipgui::add_param $IPINST -parent $slice62_tab -name DAC_Slice22_Enable -layout vertical]
  }
  
  if {$sliceNum == 2 || $sliceNum == 1} {
    set dac22_sub_panel [ipgui::add_group $IPINST -parent $slice62_tab -name "DUC Configuration" -layout horizontal]
    
    set dac22_panel [ipgui::add_group $IPINST -parent $dac22_sub_panel -name dac22_panel -layout horizontal]
    set_property display_name "DUC 2" $dac22_panel
    set dac23_panel [ipgui::add_group $IPINST -parent $dac22_sub_panel -name dac23_panel -layout horizontal]
    set_property display_name "DUC 3" $dac23_panel
    
  }
  set DAC_Neg_Quadrature22 [ipgui::add_param $IPINST -parent $dac22_panel -name DAC_Neg_Quadrature22]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature22
  ipgui::add_row $IPINST -parent $dac22_panel
  set DAC_Invsinc_Ctrl22 [ipgui::add_param $IPINST -parent $dac22_panel -name DAC_Invsinc_Ctrl22]

  ipgui::add_row $IPINST -parent $dac22_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_22 [ ipgui::add_param  $IPINST -parent $dac22_panel  -name DAC_RESERVED_1_22]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_22
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS22 [ ipgui::add_param  $IPINST -parent $dac22_panel  -name DAC_TDD_RTS22 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS22
  }
  
  ipgui::add_row $IPINST -parent $dac22_panel

  set DacDataSettings22 [ipgui::add_group $IPINST -parent $dac22_panel -name DacDataSettings22 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings22

  set DAC_Data_Type22 [ipgui::add_param $IPINST -parent $DacDataSettings22 -name DAC_Data_Type22 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type22
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type22

  set DAC_Interpolation_Mode22 [ipgui::add_param $IPINST -parent $DacDataSettings22 -name DAC_Interpolation_Mode22 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode22
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings22 -name dac22_interp -tclproc update_dac22_interpolation_rate
  }

  set DAC_Data_Width22 [ ipgui::add_param  $IPINST -parent $DacDataSettings22  -name DAC_Data_Width22 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width22
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings22 -name dac22_aclk -tclproc update_dac22_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode22 [ ipgui::add_param  $IPINST -parent $DacDataSettings22  -name DAC_Mode22 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode22
  }

  ipgui::add_row $IPINST -parent $dac22_panel

  set DacMixerSettings22 [ipgui::add_group $IPINST -parent $dac22_panel -name DacMixerSettings22 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings22

  set DAC_Mixer_Type22 [ipgui::add_param $IPINST -parent $DacMixerSettings22 -name DAC_Mixer_Type22 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type22

  set DAC_Mixer_Mode22 [ipgui::add_param $IPINST -parent $DacMixerSettings22 -name DAC_Mixer_Mode22 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode22

  set DAC_NCO_Freq22 [ipgui::add_param $IPINST -parent $DacMixerSettings22 -name DAC_NCO_Freq22 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq22 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq22

  set DAC_NCO_Phase22 [ipgui::add_param $IPINST -parent $DacMixerSettings22 -name DAC_NCO_Phase22 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase22 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase22

  set DAC_Coarse_Mixer_Freq22 [ipgui::add_param $IPINST -parent $DacMixerSettings22 -name DAC_Coarse_Mixer_Freq22 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq22

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings22 -name dac22_freqText -tclproc coarseFreqText22
  }

  ipgui::add_row $IPINST -parent $dac22_panel

  set DacAnalogSettings22 [ipgui::add_group $IPINST -parent $dac22_panel -name DacAnalogSettings22 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings22

  set DAC_Nyquist22 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings22 -name DAC_Nyquist22]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist22

  set DAC_Decoder_Mode22 [ipgui::add_param $IPINST -parent $DacAnalogSettings22 -name DAC_Decoder_Mode22 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode22


  # ****************************************************

  # ************** Slice 3 Tab *************************
  if {$sliceNum == 4} {
    set DAC_Slice23_Enable [ipgui::add_param $IPINST -parent $dac23_panel -name DAC_Slice23_Enable]
  }
  set DAC_Neg_Quadrature23 [ipgui::add_param $IPINST -parent $dac23_panel -name DAC_Neg_Quadrature23]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature23
  ipgui::add_row $IPINST -parent $dac23_panel
  set DAC_Invsinc_Ctrl23 [ipgui::add_param $IPINST -parent $dac23_panel -name DAC_Invsinc_Ctrl23]

  ipgui::add_row $IPINST -parent $dac23_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_23 [ ipgui::add_param  $IPINST -parent $dac23_panel  -name DAC_RESERVED_1_23]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_23
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS23 [ ipgui::add_param  $IPINST -parent $dac23_panel  -name DAC_TDD_RTS23 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS23
  }
  
  ipgui::add_row $IPINST -parent $dac23_panel

  set DacDataSettings23 [ipgui::add_group $IPINST -parent $dac23_panel -name DacDataSettings23 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings23

  set DAC_Data_Type23 [ipgui::add_param $IPINST -parent $DacDataSettings23 -name DAC_Data_Type23 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type23
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type23

  set DAC_Interpolation_Mode23 [ipgui::add_param $IPINST -parent $DacDataSettings23 -name DAC_Interpolation_Mode23 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode23
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings23 -name dac23_interp -tclproc update_dac23_interpolation_rate
  }

  set DAC_Data_Width23 [ ipgui::add_param  $IPINST -parent $DacDataSettings23  -name DAC_Data_Width23 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width23
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings23 -name dac23_aclk -tclproc update_dac23_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode23 [ ipgui::add_param  $IPINST -parent $DacDataSettings23  -name DAC_Mode23 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode23
  }

  ipgui::add_row $IPINST -parent $dac23_panel

  set DacMixerSettings23 [ipgui::add_group $IPINST -parent $dac23_panel -name DacMixerSettings23 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings23

  set DAC_Mixer_Type23 [ipgui::add_param $IPINST -parent $DacMixerSettings23 -name DAC_Mixer_Type23 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type23

  set DAC_Mixer_Mode23 [ipgui::add_param $IPINST -parent $DacMixerSettings23 -name DAC_Mixer_Mode23 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode23

  set DAC_NCO_Freq23 [ipgui::add_param $IPINST -parent $DacMixerSettings23 -name DAC_NCO_Freq23 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq23 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq23

  set DAC_NCO_Phase23 [ipgui::add_param $IPINST -parent $DacMixerSettings23 -name DAC_NCO_Phase23 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase23 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase23

  set DAC_Coarse_Mixer_Freq23 [ipgui::add_param $IPINST -parent $DacMixerSettings23 -name DAC_Coarse_Mixer_Freq23 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq23

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings23 -name dac23_freqText -tclproc coarseFreqText23
  }

  ipgui::add_row $IPINST -parent $dac23_panel

  set DacAnalogSettings23 [ipgui::add_group $IPINST -parent $dac23_panel -name DacAnalogSettings23 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings23

  set DAC_Nyquist23 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings23 -name DAC_Nyquist23]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist23

  set DAC_Decoder_Mode23 [ipgui::add_param $IPINST -parent $DacAnalogSettings23 -name DAC_Decoder_Mode23 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode23

  # ****************************************************

  # --------------------------------------------------------------------------------
  # -------------------------------- Tile 7 ----------------------------------------
  # --------------------------------------------------------------------------------
  set sliceNum [get_totalSlices 3 1 $device 0]
  
  if {$deviceType == 0 || $deviceType == 1} {
    set DAC3_Multi_Sync [ipgui::add_group $IPINST -parent $dac3_tab -name DAC3_Multi_Sync -layout vertical]
    set_property display_name "Multi Tile Sync" $DAC3_Multi_Sync
    set DAC3_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $DAC3_Multi_Sync -name DAC3_Multi_Tile_Sync]
    set_property tooltip "This option will enable Multi Tile Sync for DAC Tile $dac3" $DAC3_Multi_Tile_Sync
    
    # Creating Multi Band Group
    set DAC3_Band_Group [ipgui::add_group $IPINST -parent $dac3_tab -name DAC3_Band_Group]
    set_property display_name "Converter Band Mode" $DAC3_Band_Group
    set DAC3_Band [ipgui::add_param $IPINST -parent $DAC3_Band_Group -name DAC3_Band -widget comboBox]
  } else {  
    set dac3_top_panel [ipgui::add_panel $IPINST -parent $dac3_tab -name dac3_top_panel -layout horizontal]
    set_property display_name "" $dac3_top_panel
    
    set dac3_mts_panel [ipgui::add_panel $IPINST -parent $dac3_top_panel -name dac3_mts_panel -layout vertical]
    set_property display_name "" $dac3_mts_panel  
    # Creating Multi Tile Sync Group
    set DAC3_Multi_Sync [ipgui::add_group $IPINST -parent $dac3_mts_panel -name DAC3_Multi_Sync -layout vertical]
    set_property display_name "Multi Tile Sync" $DAC3_Multi_Sync
    set DAC3_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $DAC3_Multi_Sync -name DAC3_Multi_Tile_Sync]
    set_property tooltip "This option will enable Multi Tile Sync for DAC Tile $dac3" $DAC3_Multi_Tile_Sync
    
    # Creating Multi Band Group
    set DAC3_Band_Group [ipgui::add_group $IPINST -parent $dac3_mts_panel -name DAC3_Band_Group]
    set_property display_name "Converter Band Mode" $DAC3_Band_Group
    set DAC3_Band [ipgui::add_param $IPINST -parent $DAC3_Band_Group -name DAC3_Band -widget comboBox]
    
    # Creating VOP Group
    set dac3_vop_panel [ipgui::add_panel $IPINST -parent $dac3_top_panel -name dac3_vop_panel -layout vertical]
    set_property display_name "" $dac3_vop_panel
    
    # Creating Link Coupling Group
    set DAC3_Coupling_Group [ipgui::add_group $IPINST -parent $dac3_vop_panel -name DAC3_Coupling_Group]
    set_property display_name "Coupling Mode" $DAC3_Coupling_Group
    set DAC3_Link_Coupling [ipgui::add_param $IPINST -widget comboBox -parent $DAC3_Coupling_Group -name DAC3_Link_Coupling]
    set_property tooltip "This option will set the coupling mode for DAC Tile $dac3" $DAC3_Link_Coupling
    
    set DAC3_VOP_Group [ipgui::add_group $IPINST -parent $dac3_vop_panel -name DAC3_VOP_Group]
    set_property display_name "Variable Output Current" $DAC3_VOP_Group
    set DAC3_VOP [ipgui::add_param $IPINST -parent $DAC3_VOP_Group -name DAC3_VOP]
    set_property tooltip "This option will set the Variable Output Current for DAC Tile $dac3 if DAC VOP Mode is enabled" $DAC3_VOP   
  }

  ipgui::add_row $IPINST -parent $dac3_tab

  # Create a Group for the nested ADC tabs
  set DAC3Config [ipgui::add_group $IPINST -parent $dac3_tab -name DAC3Config -layout vertical]
  set_property display_name "Converter Configuration" $DAC3Config

  # Create the tabs for each slice within the Tile
  if {$sliceNum == 4 || $sliceNum == 0} {
    set slice70_tab [ipgui::add_page $IPINST -parent $DAC3Config -layout horizontal -name slice70_tab]
    set_property display_name "DAC Pair 0,1" $slice70_tab
    set slice72_tab [ipgui::add_page $IPINST -parent $DAC3Config -layout horizontal -name slice72_tab]
    set_property display_name "DAC Pair 2,3" $slice72_tab

    set dac30_panel [ipgui::add_group $IPINST -parent $slice70_tab -name dac30_panel -layout horizontal]
    set_property display_name "DAC 0" $dac30_panel
    set dac31_panel [ipgui::add_group $IPINST -parent $slice70_tab -name dac31_panel -layout horizontal]
    set_property display_name "DAC 1" $dac31_panel

    set dac32_panel [ipgui::add_group $IPINST -parent $slice72_tab -name dac32_panel -layout horizontal]
    set_property display_name "DAC 2" $dac32_panel
    set dac33_panel [ipgui::add_group $IPINST -parent $slice72_tab -name dac33_panel -layout horizontal]
    set_property display_name "DAC 3" $dac33_panel
  } elseif {$sliceNum == 2} {
    set slice70_tab [ipgui::add_page $IPINST -parent $DAC3Config -layout vertical -name slice70_tab]
    set_property display_name "DAC 0" $slice70_tab
    set slice72_tab [ipgui::add_page $IPINST -parent $DAC3Config -layout vertical -name slice72_tab]
    set_property display_name "DAC 1" $slice72_tab
  } else {
    set slice70_tab [ipgui::add_page $IPINST -parent $DAC3Config -layout vertical -name slice70_tab]
    set_property display_name "DUC Pair 0,1" $slice70_tab
    set slice72_tab [ipgui::add_page $IPINST -parent $DAC3Config -layout vertical -name slice72_tab]
    set_property display_name "DUC Pair 2,3" $slice72_tab
  }

  set dummyPanel14 [ipgui::add_panel $IPINST -parent $slice70_tab -name dummyPanel14 -layout horizontal]
  set blank14 [ipgui::add_static_text  $IPINST -name blank14 -parent $dummyPanel14 -text " "]
  set dummyPanel15 [ipgui::add_panel $IPINST -parent $slice72_tab -name dummyPanel15 -layout horizontal]
  set blank15 [ipgui::add_static_text  $IPINST -name blank15 -parent $dummyPanel15 -text " "]

  # ************** Slice 0 Tab *************************
  if {$sliceNum == 2 || $sliceNum == 1} {
    set DAC_Slice30_Enable [ipgui::add_param $IPINST -parent $slice70_tab -name DAC_Slice30_Enable -layout vertical]
    set dac30_sub_panel [ipgui::add_group $IPINST -parent $slice70_tab -name "DUC Configuration" -layout horizontal]
    
    set dac30_panel [ipgui::add_group $IPINST -parent $dac30_sub_panel -name dac30_panel -layout horizontal]
    set_property display_name "DUC 0" $dac30_panel
    set dac31_panel [ipgui::add_group $IPINST -parent $dac30_sub_panel -name dac31_panel -layout horizontal]
    set_property display_name "DUC 1" $dac31_panel    
  } else {
    set DAC_Slice30_Enable [ipgui::add_param $IPINST -parent $dac30_panel -name DAC_Slice30_Enable]
  }
  
  set DAC_Neg_Quadrature30 [ipgui::add_param $IPINST -parent $dac30_panel -name DAC_Neg_Quadrature30]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature30
  ipgui::add_row $IPINST -parent $dac30_panel
  set DAC_Invsinc_Ctrl30 [ipgui::add_param $IPINST -parent $dac30_panel -name DAC_Invsinc_Ctrl30]

  ipgui::add_row $IPINST -parent $dac30_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_30 [ ipgui::add_param  $IPINST -parent $dac30_panel  -name DAC_RESERVED_1_30]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_30
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS30 [ ipgui::add_param  $IPINST -parent $dac30_panel  -name DAC_TDD_RTS30 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS30
  }
  
  ipgui::add_row $IPINST -parent $dac30_panel

  set DacDataSettings30 [ipgui::add_group $IPINST -parent $dac30_panel -name DacDataSettings30 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings30

  set DAC_Data_Type30 [ipgui::add_param $IPINST -parent $DacDataSettings30 -name DAC_Data_Type30 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type30
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type30

  set DAC_Interpolation_Mode30 [ipgui::add_param $IPINST -parent $DacDataSettings30 -name DAC_Interpolation_Mode30 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode30
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings30 -name dac30_interp -tclproc update_dac30_interpolation_rate
  }

  set DAC_Data_Width30 [ ipgui::add_param  $IPINST -parent $DacDataSettings30  -name DAC_Data_Width30 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width30
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings30 -name dac30_aclk -tclproc update_dac30_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode30 [ ipgui::add_param  $IPINST -parent $DacDataSettings30  -name DAC_Mode30 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode30
  }

  ipgui::add_row $IPINST -parent $dac30_panel

  set DacMixerSettings30 [ipgui::add_group $IPINST -parent $dac30_panel -name DacMixerSettings30 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings30

  set DAC_Mixer_Type30 [ipgui::add_param $IPINST -parent $DacMixerSettings30 -name DAC_Mixer_Type30 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type30

  set DAC_Mixer_Mode30 [ipgui::add_param $IPINST -parent $DacMixerSettings30 -name DAC_Mixer_Mode30 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode30

  set DAC_NCO_Freq30 [ipgui::add_param $IPINST -parent $DacMixerSettings30 -name DAC_NCO_Freq30 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq30 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq30

  set DAC_NCO_Phase30 [ipgui::add_param $IPINST -parent $DacMixerSettings30 -name DAC_NCO_Phase30 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase30 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase30

  set DAC_Coarse_Mixer_Freq30 [ipgui::add_param $IPINST -parent $DacMixerSettings30 -name DAC_Coarse_Mixer_Freq30 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq30

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings30 -name dac30_freqText -tclproc coarseFreqText30
  }

  ipgui::add_row $IPINST -parent $dac30_panel

  set DacAnalogSettings30 [ipgui::add_group $IPINST -parent $dac30_panel -name DacAnalogSettings30 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings30

  set DAC_Nyquist30 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings30 -name DAC_Nyquist30]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist30

  set DAC_Decoder_Mode30 [ipgui::add_param $IPINST -parent $DacAnalogSettings30 -name DAC_Decoder_Mode30 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode30


  # ****************************************************

  # ************** Slice 1 Tab *************************
  if {$sliceNum == 4} {
    set DAC_Slice31_Enable [ipgui::add_param $IPINST -parent $dac31_panel -name DAC_Slice31_Enable]
  }
  set DAC_Neg_Quadrature31 [ipgui::add_param $IPINST -parent $dac31_panel -name DAC_Neg_Quadrature31]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature31
  ipgui::add_row $IPINST -parent $dac31_panel
  set DAC_Invsinc_Ctrl31 [ipgui::add_param $IPINST -parent $dac31_panel -name DAC_Invsinc_Ctrl31]

  ipgui::add_row $IPINST -parent $dac31_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_31 [ ipgui::add_param  $IPINST -parent $dac31_panel  -name DAC_RESERVED_1_31]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_31
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS31 [ ipgui::add_param  $IPINST -parent $dac31_panel  -name DAC_TDD_RTS31 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS31
  }
  
  ipgui::add_row $IPINST -parent $dac31_panel

  set DacDataSettings31 [ipgui::add_group $IPINST -parent $dac31_panel -name DacDataSettings31 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings31

  set DAC_Data_Type31 [ipgui::add_param $IPINST -parent $DacDataSettings31 -name DAC_Data_Type31 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type31
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type31

  set DAC_Interpolation_Mode31 [ipgui::add_param $IPINST -parent $DacDataSettings31 -name DAC_Interpolation_Mode31 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode31
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings31 -name dac31_interp -tclproc update_dac31_interpolation_rate
  }

  set DAC_Data_Width31 [ ipgui::add_param  $IPINST -parent $DacDataSettings31  -name DAC_Data_Width31 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width31
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings31 -name dac31_aclk -tclproc update_dac31_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode31 [ ipgui::add_param  $IPINST -parent $DacDataSettings31  -name DAC_Mode31 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode31
  }

  ipgui::add_row $IPINST -parent $dac31_panel

  set DacMixerSettings31 [ipgui::add_group $IPINST -parent $dac31_panel -name DacMixerSettings31 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings31

  set DAC_Mixer_Type31 [ipgui::add_param $IPINST -parent $DacMixerSettings31 -name DAC_Mixer_Type31 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type31

  set DAC_Mixer_Mode31 [ipgui::add_param $IPINST -parent $DacMixerSettings31 -name DAC_Mixer_Mode31 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode31

  set DAC_NCO_Freq31 [ipgui::add_param $IPINST -parent $DacMixerSettings31 -name DAC_NCO_Freq31 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq31 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq31

  set DAC_NCO_Phase31 [ipgui::add_param $IPINST -parent $DacMixerSettings31 -name DAC_NCO_Phase31 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase31 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase31

  set DAC_Coarse_Mixer_Freq31 [ipgui::add_param $IPINST -parent $DacMixerSettings31 -name DAC_Coarse_Mixer_Freq31 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq31

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings31 -name dac31_freqText -tclproc coarseFreqText31
  }

  ipgui::add_row $IPINST -parent $dac31_panel

  set DacAnalogSettings31 [ipgui::add_group $IPINST -parent $dac31_panel -name DacAnalogSettings31 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings31

  set DAC_Nyquist31 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings31 -name DAC_Nyquist31]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist31

  set DAC_Decoder_Mode31 [ipgui::add_param $IPINST -parent $DacAnalogSettings31 -name DAC_Decoder_Mode31 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode31


  # ****************************************************

  # ************** Slice 2 Tab *************************
  if {$sliceNum == 4} {
    set DAC_Slice32_Enable [ipgui::add_param $IPINST -parent $dac32_panel -name DAC_Slice32_Enable]
  } elseif {$sliceNum == 2} {
    set DAC_Slice32_Enable [ipgui::add_param $IPINST -parent $slice72_tab -name DAC_Slice32_Enable -layout vertical]
  }
  
  if {$sliceNum == 2 || $sliceNum == 1} {
    set dac32_sub_panel [ipgui::add_group $IPINST -parent $slice72_tab -name "DUC Configuration" -layout horizontal]
    
    set dac32_panel [ipgui::add_group $IPINST -parent $dac32_sub_panel -name dac32_panel -layout horizontal]
    set_property display_name "DUC 2" $dac32_panel
    set dac33_panel [ipgui::add_group $IPINST -parent $dac32_sub_panel -name dac33_panel -layout horizontal]
    set_property display_name "DUC 3" $dac33_panel
    
  }
  
  set DAC_Neg_Quadrature32 [ipgui::add_param $IPINST -parent $dac32_panel -name DAC_Neg_Quadrature32]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature32
  ipgui::add_row $IPINST -parent $dac32_panel
  set DAC_Invsinc_Ctrl32 [ipgui::add_param $IPINST -parent $dac32_panel -name DAC_Invsinc_Ctrl32]

  ipgui::add_row $IPINST -parent $dac32_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_32 [ ipgui::add_param  $IPINST -parent $dac32_panel  -name DAC_RESERVED_1_32]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_32
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS32 [ ipgui::add_param  $IPINST -parent $dac32_panel  -name DAC_TDD_RTS32 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS32
  }
  
  ipgui::add_row $IPINST -parent $dac32_panel

  set DacDataSettings32 [ipgui::add_group $IPINST -parent $dac32_panel -name DacDataSettings32 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings32

  set DAC_Data_Type32 [ipgui::add_param $IPINST -parent $DacDataSettings32 -name DAC_Data_Type32 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type32
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type32

  set DAC_Interpolation_Mode32 [ipgui::add_param $IPINST -parent $DacDataSettings32 -name DAC_Interpolation_Mode32 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode32
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings32 -name dac32_interp -tclproc update_dac32_interpolation_rate
  }

  set DAC_Data_Width32 [ ipgui::add_param  $IPINST -parent $DacDataSettings32  -name DAC_Data_Width32 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width32
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings32 -name dac32_aclk -tclproc update_dac32_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode32 [ ipgui::add_param  $IPINST -parent $DacDataSettings32  -name DAC_Mode32 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode32
  }

  ipgui::add_row $IPINST -parent $dac32_panel

  set DacMixerSettings32 [ipgui::add_group $IPINST -parent $dac32_panel -name DacMixerSettings32 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings32

  set DAC_Mixer_Type32 [ipgui::add_param $IPINST -parent $DacMixerSettings32 -name DAC_Mixer_Type32 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type32

  set DAC_Mixer_Mode32 [ipgui::add_param $IPINST -parent $DacMixerSettings32 -name DAC_Mixer_Mode32 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode32

  set DAC_NCO_Freq32 [ipgui::add_param $IPINST -parent $DacMixerSettings32 -name DAC_NCO_Freq32 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq32 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq32

  set DAC_NCO_Phase32 [ipgui::add_param $IPINST -parent $DacMixerSettings32 -name DAC_NCO_Phase32 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase32 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase32

  set DAC_Coarse_Mixer_Freq32 [ipgui::add_param $IPINST -parent $DacMixerSettings32 -name DAC_Coarse_Mixer_Freq32 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq32

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings32 -name dac32_freqText -tclproc coarseFreqText32
  }

  ipgui::add_row $IPINST -parent $dac32_panel

  set DacAnalogSettings32 [ipgui::add_group $IPINST -parent $dac32_panel -name DacAnalogSettings32 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings32

  set DAC_Nyquist32 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings32 -name DAC_Nyquist32]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist32

  set DAC_Decoder_Mode32 [ipgui::add_param $IPINST -parent $DacAnalogSettings32 -name DAC_Decoder_Mode32 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode32


  # ****************************************************

  # ************** Slice 3 Tab *************************
  if {$sliceNum == 4} {
    set DAC_Slice33_Enable [ipgui::add_param $IPINST -parent $dac33_panel -name DAC_Slice33_Enable]
  }
  set DAC_Neg_Quadrature33 [ipgui::add_param $IPINST -parent $dac33_panel -name DAC_Neg_Quadrature33]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $DAC_Neg_Quadrature33
  ipgui::add_row $IPINST -parent $dac33_panel
  set DAC_Invsinc_Ctrl33 [ipgui::add_param $IPINST -parent $dac33_panel -name DAC_Invsinc_Ctrl33]

  ipgui::add_row $IPINST -parent $dac33_panel
  
  #DAC Low Latency and TDD Real Time Signals
  if {$deviceType == 3} {
    set DAC_RESERVED_1_33 [ ipgui::add_param  $IPINST -parent $dac33_panel  -name DAC_RESERVED_1_33]
    set_property tooltip "Enable Low Latency Mode" $DAC_RESERVED_1_33
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_TDD_RTS33 [ ipgui::add_param  $IPINST -parent $dac33_panel  -name DAC_TDD_RTS33 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $DAC_TDD_RTS33
  }
  
  ipgui::add_row $IPINST -parent $dac33_panel

  set DacDataSettings33 [ipgui::add_group $IPINST -parent $dac33_panel -name DacDataSettings33 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $DacDataSettings33

  set DAC_Data_Type33 [ipgui::add_param $IPINST -parent $DacDataSettings33 -name DAC_Data_Type33 -widget comboBox]
  set_property display_name "Analog Output Data" $DAC_Data_Type33
  set_property tooltip "Select between Real and I/Q Data Streams" $DAC_Data_Type33

  set DAC_Interpolation_Mode33 [ipgui::add_param $IPINST -parent $DacDataSettings33 -name DAC_Interpolation_Mode33 -widget comboBox]
  set_property tooltip "Interpolation factor" $DAC_Interpolation_Mode33
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacDataSettings33 -name dac33_interp -tclproc update_dac33_interpolation_rate
  }

  set DAC_Data_Width33 [ ipgui::add_param  $IPINST -parent $DacDataSettings33  -name DAC_Data_Width33 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $DAC_Data_Width33
  ipgui::add_dynamic_text $IPINST -parent $DacDataSettings33 -name dac33_aclk -tclproc update_dac33_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_Mode33 [ ipgui::add_param  $IPINST -parent $DacDataSettings33  -name DAC_Mode33 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $DAC_Mode33
  }

  ipgui::add_row $IPINST -parent $dac33_panel

  set DacMixerSettings33 [ipgui::add_group $IPINST -parent $dac33_panel -name DacMixerSettings33 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $DacMixerSettings33

  set DAC_Mixer_Type33 [ipgui::add_param $IPINST -parent $DacMixerSettings33 -name DAC_Mixer_Type33 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $DAC_Mixer_Type33

  set DAC_Mixer_Mode33 [ipgui::add_param $IPINST -parent $DacMixerSettings33 -name DAC_Mixer_Mode33 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $DAC_Mixer_Mode33

  set DAC_NCO_Freq33 [ipgui::add_param $IPINST -parent $DacMixerSettings33 -name DAC_NCO_Freq33 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Freq33 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $DAC_NCO_Freq33

  set DAC_NCO_Phase33 [ipgui::add_param $IPINST -parent $DacMixerSettings33 -name DAC_NCO_Phase33 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec DAC_NCO_Phase33 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $DAC_NCO_Phase33

  set DAC_Coarse_Mixer_Freq33 [ipgui::add_param $IPINST -parent $DacMixerSettings33 -name DAC_Coarse_Mixer_Freq33 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $DAC_Coarse_Mixer_Freq33

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $DacMixerSettings33 -name dac33_freqText -tclproc coarseFreqText33
  }

  ipgui::add_row $IPINST -parent $dac33_panel

  set DacAnalogSettings33 [ipgui::add_group $IPINST -parent $dac33_panel -name DacAnalogSettings33 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $DacAnalogSettings33

  set DAC_Nyquist33 [ipgui::add_param $IPINST -widget comboBox -parent $DacAnalogSettings33 -name DAC_Nyquist33]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $DAC_Nyquist33

  set DAC_Decoder_Mode33 [ipgui::add_param $IPINST -parent $DacAnalogSettings33 -name DAC_Decoder_Mode33 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $DAC_Decoder_Mode33

  # ****************************************************


  # --------------------------------------------------------------------------------
  # ---------------------------- ADC Master Tile -----------------------------------
  # --------------------------------------------------------------------------------
  set sliceNum [get_totalSlices 0 0 $device 0]

  # Creating a Group for the PLL/Clock settings
  set mADC_PLLConfig [ipgui::add_group $IPINST -parent $SimpleADC_panel -name mADC_PLLConfig -layout horizontal]
  set_property display_name "PLL and Clocking Configuration" $mADC_PLLConfig
  set mADC_PLL_Enable [ipgui::add_param $IPINST -parent $mADC_PLLConfig -name mADC_PLL_Enable]
  set_property tooltip "To enable configuration at least one converter on the tile must be enabled" $mADC_PLL_Enable

  ipgui::add_row $IPINST -parent $mADC_PLLConfig

  set mADC_PLL_left [ipgui::add_panel $IPINST -parent $mADC_PLLConfig -name mADC_PLL_left -layout vertical]
  set mADC_Sampling_Rate [ ipgui::add_param  $IPINST  -parent $mADC_PLL_left  -name mADC_Sampling_Rate]
  set_property display_name "Sampling Rate (GSPS)" $mADC_Sampling_Rate
  set_property show_range true [ipgui::get_guiparamspec mADC_Sampling_Rate -of $IPINST]

  # Add Fabric Clock to GUI
  set mADC_Outclk_Freq [ ipgui::add_param  $IPINST -parent $mADC_PLL_left  -name mADC_Outclk_Freq -widget comboBox]
  set_property display_name "Clock Out (MHz)" $mADC_Outclk_Freq
  set_property tooltip "Optional output clock from ADC 0 that can be used to drive axis clock." $mADC_Outclk_Freq
  # Add AXI4-Stream Clock Frequency
  set mADC_Fabric_Freq [ ipgui::add_param  $IPINST  -parent $mADC_PLL_left  -name mADC_Fabric_Freq  -layout horizontal]
  set_property display_name "AXI4-Stream Clock (MHz)" $mADC_Fabric_Freq
  set_property tooltip "Required clock frequency to drive axis data" $mADC_Fabric_Freq

  set mADC_PLL_right [ipgui::add_panel $IPINST -parent $mADC_PLLConfig -name mADC_PLL_right -layout vertical]

  # Add PLL Refclk Divider
  set mADC_Refclk_Div [ ipgui::add_param  $IPINST  -parent $mADC_PLL_right -name mADC_Refclk_Div -widget comboBox]
  set_property tooltip "Internal PLL reference clock divider value. This option should not be changed unless instructed to. Modifying this value may impact PLL performance" $mADC_Refclk_Div
  set_property visible false [ ipgui::get_guiparamspec mADC_Refclk_Div -of $IPINST ]

  # Temp Solution to until REFCLK div simulations are working.
  ipgui::add_dynamic_text $IPINST -parent $mADC_PLL_right -name mpllRefClkDiv  -tclproc mpllRefClkDiv

  # Add REFCLK to GUI
  set mADC_Refclk_Freq [ ipgui::add_param  $IPINST  -parent $mADC_PLL_right  -name mADC_Refclk_Freq -widget comboBox]
  set_property display_name "Reference Clock (MHz)" $mADC_Refclk_Freq
  set_property tooltip "Select Tile input clock frequency. This clock is used to drive the converters directly or via the PLL depending on the configuration. Available rates are determined based on the target sampling rate" $mADC_Refclk_Freq

  ipgui::add_dynamic_text $IPINST -parent $mADC_PLL_right -name mpllRefClk  -tclproc mpllRefClk
  ipgui::add_dynamic_text $IPINST -parent $mADC_PLL_right -name mrefclk_warning  -tclproc mrefclk_warning

  # In the Master tab I need to create a horizontal group to display these 2 option correctly because there is no adc Tab that is horizontal now
  set mADC_CmnConfig [ipgui::add_panel $IPINST -parent $SimpleADC_panel -name mADC_CmnConfig -layout horizontal]
  # Creating Multi Tile Sync Group
  set mADC_Multi_Sync [ipgui::add_group $IPINST -parent $mADC_CmnConfig -name mADC_Multi_Sync -layout vertical]
  set_property display_name "Multi Tile Sync" $mADC_Multi_Sync
  set mADC_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $mADC_Multi_Sync -name mADC_Multi_Tile_Sync]
  set_property tooltip "This option will enable Multi Tile Sync for ADC Tiles" $mADC_Multi_Tile_Sync

  # Creating Multi Band Group
  set mADC_Band_Group [ipgui::add_group $IPINST -parent $mADC_CmnConfig -name mADC_Band_Group]
  set_property display_name "Converter Band Mode" $mADC_Band_Group
  set mADC_Band [ipgui::add_param $IPINST -parent $mADC_Band_Group -name mADC_Band -widget comboBox]

  # Creating Link Coupling Group
  set mADC_Coupling [ipgui::add_group $IPINST -parent $mADC_CmnConfig -name mADC_Coupling -layout vertical]
  set_property display_name "Link Coupling" $mADC_Coupling
  set mADC_Link_Coupling [ipgui::add_param $IPINST -widget comboBox -parent $mADC_Coupling -name mADC_Link_Coupling]
  # -------------------- End of Tile Panel --------------------

  # Create a Group for the nested ADC tabs
  set mADCConfig [ipgui::add_group $IPINST -parent $SimpleADC_panel -name mADCConfig -layout vertical]
  set_property display_name "Converter Configuration" $mADCConfig
  
  if {$sliceNum == 1} {
    set mADC_Slice00_Enable [ipgui::add_param $IPINST -parent $mADCConfig -name mADC_Slice00_Enable]
  }

  if {$sliceNum == 1 || $sliceNum == 2} {
    # A page is not requires in the 4G configuration. Simply create a panel
    set slice0_tab [ipgui::add_panel $IPINST -parent $mADCConfig -layout horizontal -name slice0_tab]
    set_property display_name "ADC Pair 0,1" $slice0_tab
  } else {
    # Create the tabs for each slice within the Tile
    set slice0_tab [ipgui::add_page $IPINST -parent $mADCConfig -layout horizontal -name slice0_tab]
    set_property display_name "ADC Pair 0,1" $slice0_tab
  }

  if {$sliceNum == 1} {
    set adc0_panel [ipgui::add_group $IPINST -parent $slice0_tab -name adc0_panel -layout horizontal]
    set_property display_name "DDC 0" $adc0_panel
    set adc1_panel [ipgui::add_group $IPINST -parent $slice0_tab -name adc1_panel -layout horizontal]
    set_property display_name "DDC 1" $adc1_panel
  } else {
    set adc0_panel [ipgui::add_group $IPINST -parent $slice0_tab -name adc0_panel -layout horizontal]
    set_property display_name "ADC 0" $adc0_panel
    set adc1_panel [ipgui::add_group $IPINST -parent $slice0_tab -name adc1_panel -layout horizontal]
    set_property display_name "ADC 1" $adc1_panel
  }

  if {$sliceNum == 4} {
    # Create the tab for each slice within the Tile
    set slice2_tab [ipgui::add_page $IPINST -parent $mADCConfig -layout horizontal -name slice2_tab]
    set_property display_name "ADC Pair 2,3" $slice2_tab

    set adc2_panel [ipgui::add_group $IPINST -parent $slice2_tab -name adc2_panel -layout horizontal]
    set_property display_name "ADC 2" $adc2_panel
    set adc3_panel [ipgui::add_group $IPINST -parent $slice2_tab -name adc3_panel -layout horizontal]
    set_property display_name "ADC 3" $adc3_panel

    set dummyPanel17 [ipgui::add_panel $IPINST -parent $slice2_tab -name dummyPanel17 -layout horizontal]
    set blank17 [ipgui::add_static_text  $IPINST -name blank17 -parent $dummyPanel17 -text " "]
  }

  set dummyPanel16 [ipgui::add_panel $IPINST -parent $slice0_tab -name dummyPanel16 -layout horizontal]
  set blank16 [ipgui::add_static_text  $IPINST -name blank16 -parent $dummyPanel16 -text " "]


  # ************** Slice 0 Tab *************************
  if {$sliceNum != 1} {
    set mADC_Slice00_Enable [ipgui::add_param $IPINST -parent $adc0_panel -name mADC_Slice00_Enable]
  }
  set mADC_Neg_Quadrature00 [ipgui::add_param $IPINST -parent $adc0_panel -name mADC_Neg_Quadrature00]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $mADC_Neg_Quadrature00

  ipgui::add_row $IPINST -parent $adc0_panel

  set mADC_Dither00 [ipgui::add_param $IPINST -parent $adc0_panel -name mADC_Dither00]
  if {$deviceType == 0 || $deviceType == 1} {
    set mADC_Bypass_BG_Cal00 [ipgui::add_param $IPINST -parent $adc0_panel -name mADC_Bypass_BG_Cal00]
  } else {
    set mADC_OBS00 [ipgui::add_param $IPINST -parent $adc0_panel -name mADC_OBS00]
    set_property tooltip "Enable the ADC observation channel for this channel" $mADC_OBS00
  }

  ipgui::add_row $IPINST -parent $adc0_panel
  
  #ADC Low Latency Enable and TDD Real Time Signals
  if {$deviceType == 3} {
    set mADC_RESERVED_1_00 [ipgui::add_param $IPINST -parent $adc0_panel -name mADC_RESERVED_1_00]
    set_property tooltip "Enable low latency mode with option 2" $mADC_RESERVED_1_00
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set mADC_TDD_RTS00 [ipgui::add_param $IPINST -parent $adc0_panel -name mADC_TDD_RTS00 -widget comboBox]
    set_property tooltip "Enable the ADC TDD real time signals for this channel" $mADC_TDD_RTS00
  }
  
  ipgui::add_row $IPINST -parent $adc0_panel

  set mDataSettings00 [ipgui::add_group $IPINST -parent $adc0_panel -name mDataSettings00 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $mDataSettings00

  set mADC_Data_Type00 [ipgui::add_param $IPINST -parent $mDataSettings00 -name mADC_Data_Type00 -widget comboBox]
  set_property display_name "Digital Output Data" $mADC_Data_Type00
  set_property tooltip "Defines the digital output data type from the ADC converter" $mADC_Data_Type00

  set mADC_Decimation_Mode00 [ipgui::add_param $IPINST -parent $mDataSettings00 -name mADC_Decimation_Mode00 -widget comboBox]
  set_property tooltip "Decimation factor" $mADC_Decimation_Mode00

  set mADC_Data_Width00 [ ipgui::add_param  $IPINST -parent $mDataSettings00  -name mADC_Data_Width00 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $mADC_Data_Width00
  ipgui::add_dynamic_text $IPINST -parent $mDataSettings00 -name madc00_aclk  -tclproc update_madc00_aclk

  ipgui::add_row $IPINST -parent $adc0_panel

  set mMixerSettings00 [ipgui::add_group $IPINST -parent $adc0_panel -name mMixerSettings00 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $mMixerSettings00

  set mADC_Mixer_Type00 [ipgui::add_param $IPINST -parent $mMixerSettings00 -name mADC_Mixer_Type00 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $mADC_Mixer_Type00

  set mADC_Mixer_Mode00 [ipgui::add_param $IPINST -parent $mMixerSettings00 -name mADC_Mixer_Mode00 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $mADC_Mixer_Mode00

  set mADC_NCO_Freq00 [ipgui::add_param $IPINST -parent $mMixerSettings00 -name mADC_NCO_Freq00 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec mADC_NCO_Freq00 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $mADC_NCO_Freq00

  set mADC_NCO_Phase00 [ipgui::add_param $IPINST -parent $mMixerSettings00 -name mADC_NCO_Phase00 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec mADC_NCO_Phase00 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $mADC_NCO_Phase00

  set mADC_Coarse_Mixer_Freq00 [ipgui::add_param $IPINST -parent $mMixerSettings00 -name mADC_Coarse_Mixer_Freq00 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $mADC_Coarse_Mixer_Freq00

  ipgui::add_row $IPINST -parent $adc0_panel

  set mAnalogSettings00 [ipgui::add_group $IPINST -parent $adc0_panel -name mAnalogSettings00 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $mAnalogSettings00

  set mADC_Nyquist00 [ipgui::add_param $IPINST -widget comboBox -parent $mAnalogSettings00 -name mADC_Nyquist00]
  set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $mADC_Nyquist00

  set mADC_CalOpt_Mode00 [ipgui::add_param $IPINST -parent $mAnalogSettings00 -name mADC_CalOpt_Mode00 -widget comboBox]
  if {$deviceType != 0 && $deviceType != 1} {
    set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $mADC_CalOpt_Mode00
  } else {
    set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $mADC_CalOpt_Mode00
  }

  # ****************************************************

  if {$sliceNum == 1 || $sliceNum == 2} {
    # ************** Slice 2 Tab *************************
    if {$sliceNum == 2} {
      set mADC_Slice02_Enable [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_Slice02_Enable]
    }
    set mADC_Neg_Quadrature02 [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_Neg_Quadrature02]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $mADC_Neg_Quadrature02

    ipgui::add_row $IPINST -parent $adc1_panel

    set mADC_Dither02 [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_Dither02]
    if {$deviceType == 0 || $deviceType == 1} {
      set mADC_Bypass_BG_Cal02 [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_Bypass_BG_Cal02]
    } else {
      set mADC_OBS02 [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_OBS02]
      set_property tooltip "Enable the ADC observation channel for this channel" $mADC_OBS02
    }

    ipgui::add_row $IPINST -parent $adc1_panel
    
    #ADC Low Latency Enable and TDD Real Time Signals
     if {$deviceType == 3} {
       set mADC_RESERVED_1_02 [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_RESERVED_1_02]
       set_property tooltip "Enable low latency mode with option 2" $mADC_RESERVED_1_02
     }
    
     if {$deviceType != 0 && $deviceType != 1} {
       set mADC_TDD_RTS02 [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_TDD_RTS02 -widget comboBox]
       set_property tooltip "Enable the ADC TDD real time signals for this channel" $mADC_TDD_RTS02
     }
  
    ipgui::add_row $IPINST -parent $adc1_panel

    set mDataSettings02 [ipgui::add_group $IPINST -parent $adc1_panel -name mDataSettings02 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $mDataSettings02

    set mADC_Data_Type02 [ipgui::add_param $IPINST -parent $mDataSettings02 -name mADC_Data_Type02 -widget comboBox]
    set_property display_name "Digital Output Data" $mADC_Data_Type02
    set_property tooltip "Defines the digital output data type from the ADC converter" $mADC_Data_Type02

    set mADC_Decimation_Mode02 [ipgui::add_param $IPINST -parent $mDataSettings02 -name mADC_Decimation_Mode02 -widget comboBox]
    set_property tooltip "Decimation factor" $mADC_Decimation_Mode02

    set mADC_Data_Width02 [ ipgui::add_param  $IPINST -parent $mDataSettings02  -name mADC_Data_Width02 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $mADC_Data_Width02
    ipgui::add_dynamic_text $IPINST -parent $mDataSettings02 -name madc02_aclk  -tclproc update_madc02_aclk

    ipgui::add_row $IPINST -parent $adc1_panel

    set mMixerSettings02 [ipgui::add_group $IPINST -parent $adc1_panel -name mMixerSettings02 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $mMixerSettings02

    set mADC_Mixer_Type02 [ipgui::add_param $IPINST -parent $mMixerSettings02 -name mADC_Mixer_Type02 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $mADC_Mixer_Type02

    set mADC_Mixer_Mode02 [ipgui::add_param $IPINST -parent $mMixerSettings02 -name mADC_Mixer_Mode02 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $mADC_Mixer_Mode02

    set mADC_NCO_Freq02 [ipgui::add_param $IPINST -parent $mMixerSettings02 -name mADC_NCO_Freq02 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec mADC_NCO_Freq02 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $mADC_NCO_Freq02

    set mADC_NCO_Phase02 [ipgui::add_param $IPINST -parent $mMixerSettings02 -name mADC_NCO_Phase02 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec mADC_NCO_Phase02 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $mADC_NCO_Phase02

    set mADC_Coarse_Mixer_Freq02 [ipgui::add_param $IPINST -parent $mMixerSettings02 -name mADC_Coarse_Mixer_Freq02 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $mADC_Coarse_Mixer_Freq02

    ipgui::add_row $IPINST -parent $adc1_panel

    set mAnalogSettings02 [ipgui::add_group $IPINST -parent $adc1_panel -name mAnalogSettings02 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $mAnalogSettings02

    set mADC_Nyquist02 [ipgui::add_param $IPINST -widget comboBox -parent $mAnalogSettings02 -name mADC_Nyquist02]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $mADC_Nyquist02

    set mADC_CalOpt_Mode02 [ipgui::add_param $IPINST -parent $mAnalogSettings02 -name mADC_CalOpt_Mode02 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $mADC_CalOpt_Mode02
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $mADC_CalOpt_Mode02
    }

    # ****************************************************
  } elseif {$sliceNum == 4} {
    # ************** Slice 1 Tab *************************
    set mADC_Slice01_Enable [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_Slice01_Enable]
    set mADC_Neg_Quadrature01 [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_Neg_Quadrature01]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $mADC_Neg_Quadrature01

    ipgui::add_row $IPINST -parent $adc1_panel

    set mADC_Dither01 [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_Dither01]
    if {$deviceType == 0 || $deviceType == 1} {
      set mADC_Bypass_BG_Cal01 [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_Bypass_BG_Cal01]
    } else {
      set mADC_OBS01 [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_OBS01]
      set_property tooltip "Enable the ADC observation channel for this channel" $mADC_OBS01
    }

    ipgui::add_row $IPINST -parent $adc1_panel
    
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
      set mADC_RESERVED_1_01 [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_RESERVED_1_01]
      set_property tooltip "Enable low latency mode with option 2" $mADC_RESERVED_1_01
    }
   
    if {$deviceType != 0 && $deviceType != 1} {
      set mADC_TDD_RTS01 [ipgui::add_param $IPINST -parent $adc1_panel -name mADC_TDD_RTS01 -widget comboBox]
      set_property tooltip "Enable the ADC TDD real time signals for this channel" $mADC_TDD_RTS01
    }
  
    ipgui::add_row $IPINST -parent $adc1_panel

    set mDataSettings01 [ipgui::add_group $IPINST -parent $adc1_panel -name mDataSettings01 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $mDataSettings01

    set mADC_Data_Type01 [ipgui::add_param $IPINST -parent $mDataSettings01 -name mADC_Data_Type01 -widget comboBox]
    set_property display_name "Digital Output Data" $mADC_Data_Type01
    set_property tooltip "Defines the digital output data type from the ADC converter" $mADC_Data_Type01

    set mADC_Decimation_Mode01 [ipgui::add_param $IPINST -parent $mDataSettings01 -name mADC_Decimation_Mode01 -widget comboBox]
    set_property tooltip "Decimation factor" $mADC_Decimation_Mode01

    set mADC_Data_Width01 [ ipgui::add_param  $IPINST -parent $mDataSettings01  -name mADC_Data_Width01 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $mADC_Data_Width01
    ipgui::add_dynamic_text $IPINST -parent $mDataSettings01 -name madc01_aclk  -tclproc update_madc01_aclk

    ipgui::add_row $IPINST -parent $adc1_panel

    set mMixerSettings01 [ipgui::add_group $IPINST -parent $adc1_panel -name mMixerSettings01 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $mMixerSettings01

    set mADC_Mixer_Type01 [ipgui::add_param $IPINST -parent $mMixerSettings01 -name mADC_Mixer_Type01 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $mADC_Mixer_Type01

    set MixerSettings [ipgui::add_group $IPINST -parent $mMixerSettings01 -name MixerSettings -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $MixerSettings

    set mADC_Mixer_Mode01 [ipgui::add_param $IPINST -parent $mMixerSettings01 -name mADC_Mixer_Mode01 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $mADC_Mixer_Mode01

    set mADC_NCO_Freq01 [ipgui::add_param $IPINST -parent $mMixerSettings01 -name mADC_NCO_Freq01 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec mADC_NCO_Freq01 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $mADC_NCO_Freq01

    set mADC_NCO_Phase01 [ipgui::add_param $IPINST -parent $mMixerSettings01 -name mADC_NCO_Phase01 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec mADC_NCO_Phase01 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $mADC_NCO_Phase01

    set mADC_Coarse_Mixer_Freq01 [ipgui::add_param $IPINST -parent $mMixerSettings01 -name mADC_Coarse_Mixer_Freq01 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $mADC_Coarse_Mixer_Freq01

    ipgui::add_row $IPINST -parent $adc1_panel

    set mAnalogSettings01 [ipgui::add_group $IPINST -parent $adc1_panel -name mAnalogSettings01 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $mAnalogSettings01

    set mADC_Nyquist01 [ipgui::add_param $IPINST -widget comboBox -parent $mAnalogSettings01 -name mADC_Nyquist01]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $mADC_Nyquist01

    set mADC_CalOpt_Mode01 [ipgui::add_param $IPINST -parent $mAnalogSettings01 -name mADC_CalOpt_Mode01 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $mADC_CalOpt_Mode01
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $mADC_CalOpt_Mode01
    }

    # ****************************************************

    # ************** Slice 2 Tab *************************
    set mADC_Slice02_Enable [ipgui::add_param $IPINST -parent $adc2_panel -name mADC_Slice02_Enable]
    set mADC_Neg_Quadrature02 [ipgui::add_param $IPINST -parent $adc2_panel -name mADC_Neg_Quadrature02]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $mADC_Neg_Quadrature02

    ipgui::add_row $IPINST -parent $adc2_panel

    set mADC_Dither02 [ipgui::add_param $IPINST -parent $adc2_panel -name mADC_Dither02]
    if {$deviceType == 0 || $deviceType == 1} {
      set mADC_Bypass_BG_Cal02 [ipgui::add_param $IPINST -parent $adc2_panel -name mADC_Bypass_BG_Cal02]
    } else {
      set mADC_OBS02 [ipgui::add_param $IPINST -parent $adc2_panel -name mADC_OBS02]
      set_property tooltip "Enable the ADC observation channel for this channel" $mADC_OBS02
    }

    ipgui::add_row $IPINST -parent $adc2_panel
    
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
      set mADC_RESERVED_1_02 [ipgui::add_param $IPINST -parent $adc2_panel -name mADC_RESERVED_1_02]
      set_property tooltip "Enable low latency mode with option 2" $mADC_RESERVED_1_02
    }
   
    if {$deviceType != 0 && $deviceType != 1} {
      set mADC_TDD_RTS02 [ipgui::add_param $IPINST -parent $adc2_panel -name mADC_TDD_RTS02 -widget comboBox]
      set_property tooltip "Enable the ADC TDD real time signals for this channel" $mADC_TDD_RTS02
    }
  
    ipgui::add_row $IPINST -parent $adc2_panel

    set mDataSettings02 [ipgui::add_group $IPINST -parent $adc2_panel -name mDataSettings02 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $mDataSettings02

    set mADC_Data_Type02 [ipgui::add_param $IPINST -parent $mDataSettings02 -name mADC_Data_Type02 -widget comboBox]
    set_property display_name "Digital Output Data" $mADC_Data_Type02
    set_property tooltip "Defines the digital output data type from the ADC converter" $mADC_Data_Type02

    set mADC_Decimation_Mode02 [ipgui::add_param $IPINST -parent $mDataSettings02 -name mADC_Decimation_Mode02 -widget comboBox]
    set_property tooltip "Decimation factor" $mADC_Decimation_Mode02

    set mADC_Data_Width02 [ ipgui::add_param  $IPINST -parent $mDataSettings02  -name mADC_Data_Width02 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $mADC_Data_Width02
    ipgui::add_dynamic_text $IPINST -parent $mDataSettings02 -name adc02_aclk  -tclproc update_adc02_aclk

    ipgui::add_row $IPINST -parent $adc2_panel

    set mMixerSettings02 [ipgui::add_group $IPINST -parent $adc2_panel -name mMixerSettings02 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $mMixerSettings02

    set mADC_Mixer_Type02 [ipgui::add_param $IPINST -parent $mMixerSettings02 -name mADC_Mixer_Type02 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $mADC_Mixer_Type02

    set mADC_Mixer_Mode02 [ipgui::add_param $IPINST -parent $mMixerSettings02 -name mADC_Mixer_Mode02 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $mADC_Mixer_Mode02

    set mADC_NCO_Freq02 [ipgui::add_param $IPINST -parent $mMixerSettings02 -name mADC_NCO_Freq02 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec mADC_NCO_Freq02 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $mADC_NCO_Freq02

    set mADC_NCO_Phase02 [ipgui::add_param $IPINST -parent $mMixerSettings02 -name mADC_NCO_Phase02 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec mADC_NCO_Phase02 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $mADC_NCO_Phase02

    set mADC_Coarse_Mixer_Freq02 [ipgui::add_param $IPINST -parent $mMixerSettings02 -name mADC_Coarse_Mixer_Freq02 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $mADC_Coarse_Mixer_Freq02

    ipgui::add_row $IPINST -parent $adc2_panel

    set mAnalogSettings02 [ipgui::add_group $IPINST -parent $adc2_panel -name mAnalogSettings02 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $mAnalogSettings02

    set mADC_Nyquist02 [ipgui::add_param $IPINST -widget comboBox -parent $mAnalogSettings02 -name mADC_Nyquist02]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $mADC_Nyquist02

    set mADC_CalOpt_Mode02 [ipgui::add_param $IPINST -parent $mAnalogSettings02 -name mADC_CalOpt_Mode02 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $mADC_CalOpt_Mode02
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $mADC_CalOpt_Mode02
    }

    # ****************************************************

    # ************** Slice 3 Tab *************************
    set mADC_Slice03_Enable [ipgui::add_param $IPINST -parent $adc3_panel -name mADC_Slice03_Enable]
    set mADC_Neg_Quadrature03 [ipgui::add_param $IPINST -parent $adc3_panel -name mADC_Neg_Quadrature03]
    set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $mADC_Neg_Quadrature03

    ipgui::add_row $IPINST -parent $adc3_panel

    set mADC_Dither03 [ipgui::add_param $IPINST -parent $adc3_panel -name mADC_Dither03]
    if {$deviceType == 0 || $deviceType == 1} {
      set mADC_Bypass_BG_Cal03 [ipgui::add_param $IPINST -parent $adc3_panel -name mADC_Bypass_BG_Cal03]
    } else {
      set mADC_OBS03 [ipgui::add_param $IPINST -parent $adc3_panel -name mADC_OBS03]
      set_property tooltip "Enable the ADC observation channel for this channel" $mADC_OBS03
    }

    ipgui::add_row $IPINST -parent $adc3_panel
    
    #ADC Low Latency Enable and TDD Real Time Signals
    if {$deviceType == 3} {
      set mADC_RESERVED_1_03 [ipgui::add_param $IPINST -parent $adc3_panel -name mADC_RESERVED_1_03]
      set_property tooltip "Enable low latency mode with option 2" $mADC_RESERVED_1_03
    }
   
    if {$deviceType != 0 && $deviceType != 1} {
      set mADC_TDD_RTS03 [ipgui::add_param $IPINST -parent $adc3_panel -name mADC_TDD_RTS03 -widget comboBox]
      set_property tooltip "Enable the ADC TDD real time signals for this channel" $mADC_TDD_RTS03
    }
  
    ipgui::add_row $IPINST -parent $adc3_panel

    set mDataSettings03 [ipgui::add_group $IPINST -parent $adc3_panel -name mDataSettings03 -layout vertical -collapsed false]
    set_property display_name "Data Settings" $mDataSettings03

    set mADC_Data_Type03 [ipgui::add_param $IPINST -parent $mDataSettings03 -name mADC_Data_Type03 -widget comboBox]
    set_property display_name "Digital Output Data" $mADC_Data_Type03
    set_property tooltip "Defines the digital output data type from the ADC converter" $mADC_Data_Type03

    set mADC_Decimation_Mode03 [ipgui::add_param $IPINST -parent $mDataSettings03 -name mADC_Decimation_Mode03 -widget comboBox]
    set_property tooltip "Decimation factor" $mADC_Decimation_Mode03

    set mADC_Data_Width03 [ ipgui::add_param  $IPINST -parent $mDataSettings03  -name mADC_Data_Width03 -widget comboBox]
    set_property display_name "Samples per AXI4-Stream Cycle" $mADC_Data_Width03
    ipgui::add_dynamic_text $IPINST -parent $mDataSettings03 -name madc03_aclk  -tclproc update_madc03_aclk

    ipgui::add_row $IPINST -parent $adc3_panel

    set mMixerSettings03 [ipgui::add_group $IPINST -parent $adc3_panel -name mMixerSettings03 -layout vertical -collapsed false]
    set_property display_name "Mixer Settings" $mMixerSettings03

    set mADC_Mixer_Type03 [ipgui::add_param $IPINST -parent $mMixerSettings03 -name mADC_Mixer_Type03 -widget comboBox]
    set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Digital Output Data selection." $mADC_Mixer_Type03

    set mADC_Mixer_Mode03 [ipgui::add_param $IPINST -parent $mMixerSettings03 -name mADC_Mixer_Mode03 -widget comboBox]
    set_property tooltip "Controls the mixer in the digital down-converter. Defines data type of input and output data to mixer." $mADC_Mixer_Mode03

    set mADC_NCO_Freq03 [ipgui::add_param $IPINST -parent $mMixerSettings03 -name mADC_NCO_Freq03 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec mADC_NCO_Freq03 -of $IPINST]
    set_property tooltip "Select frequency for the NCO Fine Mixer" $mADC_NCO_Freq03

    set mADC_NCO_Phase03 [ipgui::add_param $IPINST -parent $mMixerSettings03 -name mADC_NCO_Phase03 -layout horizontal]
    set_property show_range false [ipgui::get_guiparamspec mADC_NCO_Phase03 -of $IPINST]
    set_property tooltip "Select phase for the NCO Fine Mixer" $mADC_NCO_Phase03

    set mADC_Coarse_Mixer_Freq03 [ipgui::add_param $IPINST -parent $mMixerSettings03 -name mADC_Coarse_Mixer_Freq03 -widget comboBox]
    set_property tooltip "Select Coarse Mixer frequency mode" $mADC_Coarse_Mixer_Freq03

    ipgui::add_row $IPINST -parent $adc3_panel

    set mAnalogSettings03 [ipgui::add_group $IPINST -parent $adc3_panel -name mAnalogSettings03 -layout vertical -collapsed false]
    set_property display_name "Analog Settings" $mAnalogSettings03

    set mADC_Nyquist03 [ipgui::add_param $IPINST -widget comboBox -parent $mAnalogSettings03 -name mADC_Nyquist03]
    set_property tooltip "1st Nyquist zone is defined as a signal between 0 and Fs/2. 2nd Nyquist zone is defined as a signal between Fs/2 and Fs" $mADC_Nyquist03

    set mADC_CalOpt_Mode03 [ipgui::add_param $IPINST -parent $mAnalogSettings03 -name mADC_CalOpt_Mode03 -widget comboBox]
    if {$deviceType != 0 && $deviceType != 1} {
      set_property tooltip "Autocal mode is suitable for all input frequencies, Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%, Mode 2 is optimal for input frequencies outwith this range." $mADC_CalOpt_Mode03
    } else {
      set_property tooltip "Mode 1 is optimal for input frequencies Fsamp/2(Nyquist) +/-10%. Otherwise, use Mode 2." $mADC_CalOpt_Mode03
    }
    # ****************************************************
  }

  # --------------------------------------------------------------------------------
  # ------------------------------- Master DAC ---------------------------------------
  # ----------------------------------------------------------------------------------

  set sliceNum [get_totalSlices 0 1 $device 0]
  # Create a Group for the PLL setting
  set mDAC_PLLConfig [ipgui::add_group $IPINST -parent $SimpleDAC_panel -name mDAC_PLLConfig -layout horizontal]
  set_property display_name "PLL and Clocking Configuration" $mDAC_PLLConfig
  set mDAC_PLL_Enable [ipgui::add_param $IPINST -parent $mDAC_PLLConfig -name mDAC_PLL_Enable]
  set_property tooltip "To enable configuration at least one converter on the tile must be enabled" $mDAC_PLL_Enable

  ipgui::add_row $IPINST -parent $mDAC_PLLConfig
  set mDAC_PLL_left [ipgui::add_panel $IPINST -parent $mDAC_PLLConfig -name mDAC_PLL_left -layout vertical]

  set mDAC_Sampling_Rate [ ipgui::add_param  $IPINST  -parent $mDAC_PLL_left  -name mDAC_Sampling_Rate]
  set_property display_name "Sampling Rate (GSPS)" $mDAC_Sampling_Rate

  # Add Fabric Clock to GUI
  set mDAC_Outclk_Freq [ ipgui::add_param  $IPINST -parent $mDAC_PLL_left  -name mDAC_Outclk_Freq -widget comboBox]
  set_property display_name "Clock Out (MHz)" $mDAC_Outclk_Freq
  set_property tooltip "Optional output clock from DAC 0 that can be used to drive axis clock." $mDAC_Outclk_Freq
  # Add AXI4-Stream Clock Frequency
  set mDAC_Fabric_Freq [ ipgui::add_param  $IPINST  -parent $mDAC_PLL_left  -name mDAC_Fabric_Freq  -layout horizontal]
  set_property display_name "AXI4-Stream Clock (MHz)" $mDAC_Fabric_Freq
  set_property tooltip "Required clock frequency to drive axis data" $mDAC_Fabric_Freq

  set mDAC_PLL_right [ipgui::add_panel $IPINST -parent $mDAC_PLLConfig -name mDAC_PLL_right -layout vertical]

  # Add PLL Refclk Divider
  set mDAC_Refclk_Div [ ipgui::add_param  $IPINST  -parent $mDAC_PLL_right -name mDAC_Refclk_Div -widget comboBox]
  set_property tooltip "Internal PLL reference clock divider value. This option should not be changed unless instructed to. Modifying this value may impact PLL performance" $mDAC_Refclk_Div
  set_property visible false [ ipgui::get_guiparamspec mDAC_Refclk_Div -of $IPINST ]

  # Temp Solution to until REFCLK div simulations are working.
  ipgui::add_dynamic_text $IPINST -parent $mDAC_PLL_right -name mdacpllRefClkDiv  -tclproc mdacpllRefClkDiv

  # Add REFCLK to GUI
  set mDAC_Refclk_Freq [ ipgui::add_param  $IPINST  -parent $mDAC_PLL_right  -name mDAC_Refclk_Freq  -widget comboBox]
  set_property display_name "Reference Clock (MHz)" $mDAC_Refclk_Freq
  set_property tooltip "Select Tile input clock frequency. This clock is used to drive the converters directly or via the PLL depending on the configuration. Available rates are determined based on the target sampling rate" $mDAC_Refclk_Freq

  ipgui::add_dynamic_text $IPINST -parent $mDAC_PLL_right -name mdacpllRefClk  -tclproc mdacpllRefClk
  ipgui::add_dynamic_text $IPINST -parent $mDAC_PLL_right -name mdacrefclk_warning  -tclproc mdacrefclk_warning

  # I need a panel so I can place MTS and MB side by side
  set mDAC_TileConfig [ipgui::add_panel $IPINST -parent $SimpleDAC_panel -name mDAC_TileConfig -layout horizontal]

  # Creating Multi Tile Sync Group
  set mDAC_Multi_Sync [ipgui::add_group $IPINST -parent $mDAC_TileConfig -name mDAC_Multi_Sync -layout vertical]
  set_property display_name "Multi Tile Sync" $mDAC_Multi_Sync
  set mDAC_Multi_Tile_Sync [ipgui::add_param $IPINST -parent $mDAC_Multi_Sync -name mDAC_Multi_Tile_Sync]
  set_property tooltip "This option will enable Multi Tile Sync for DAC Tiles" $mDAC_Multi_Tile_Sync

  # Creating Multi Band Group
  set mDAC_Band_Group [ipgui::add_group $IPINST -parent $mDAC_TileConfig -name mDAC_Band_Group]
  set_property display_name "Converter Band Mode" $mDAC_Band_Group
  set mDAC_Band [ipgui::add_param $IPINST -parent $mDAC_Band_Group -name mDAC_Band -widget comboBox]

  if {$deviceType != 0 && $deviceType != 1} {
    set mDAC_VOP_Group [ipgui::add_group $IPINST -parent $mDAC_TileConfig -name mDAC_VOP_Group]
    set_property display_name "Variable Output Current" $mDAC_VOP_Group
    set mDAC_VOP [ipgui::add_param $IPINST -parent $mDAC_VOP_Group -name mDAC_VOP]
    set_property tooltip "This option will set the Variable Output Current for DAC Tiles if DAC VOP Mode is enabled" $mDAC_VOP
    
    # Creating Link Coupling Group
    set mDAC_Coupling_Group [ipgui::add_group $IPINST -parent $mDAC_TileConfig -name mDAC_Coupling_Group]
    set_property display_name "Coupling Mode" $mDAC_Coupling_Group
    set mDAC_Link_Coupling [ipgui::add_param $IPINST -widget comboBox -parent $mDAC_Coupling_Group -name mDAC_Link_Coupling]
    set_property tooltip "This option will set the coupling mode for DAC Tiles" $mDAC_Link_Coupling
  }

  # -------------------- End of Tile Panel --------------------

  # Create a Group for the nested DAC tabs
  set mDACConfig [ipgui::add_group $IPINST -parent $SimpleDAC_panel -name mDACConfig -layout vertical]
  set_property display_name "Converter Configuration" $mDACConfig

  # Create the tabs for each slice within the Tile
  if {$sliceNum == 4} {
    set dacSlice0_tab [ipgui::add_page $IPINST -parent $mDACConfig -layout horizontal -name dacSlice0_tab]
    set_property display_name "DAC Pair 0,1" $dacSlice0_tab
    set dacSlice2_tab [ipgui::add_page $IPINST -parent $mDACConfig -layout horizontal -name dacSlice2_tab]
    set_property display_name "DAC Pair 2,3" $dacSlice2_tab

    set dac0_panel [ipgui::add_group $IPINST -parent $dacSlice0_tab -name dac0_panel -layout horizontal]
    set_property display_name "DAC 0" $dac0_panel
    set dac1_panel [ipgui::add_group $IPINST -parent $dacSlice0_tab -name dac1_panel -layout horizontal]
    set_property display_name "DAC 1" $dac1_panel

    set dac2_panel [ipgui::add_group $IPINST -parent $dacSlice2_tab -name dac2_panel -layout horizontal]
    set_property display_name "DAC 2" $dac2_panel
    set dac3_panel [ipgui::add_group $IPINST -parent $dacSlice2_tab -name dac3_panel -layout horizontal]
    set_property display_name "DAC 3" $dac3_panel
  } elseif {$sliceNum == 2} {
    set dacSlice0_tab [ipgui::add_page $IPINST -parent $mDACConfig -layout vertical -name dacSlice0_tab]
    set_property display_name "DAC 0" $dacSlice0_tab
    set dacSlice2_tab [ipgui::add_page $IPINST -parent $mDACConfig -layout vertical -name dacSlice2_tab]
    set_property display_name "DAC 1" $dacSlice2_tab
  } else {
    set dacSlice0_tab [ipgui::add_page $IPINST -parent $mDACConfig -layout vertical -name dacSlice0_tab]
    set_property display_name "DUC Pair 0,1" $dacSlice0_tab
    set dacSlice2_tab [ipgui::add_page $IPINST -parent $mDACConfig -layout vertical -name dacSlice2_tab]
    set_property display_name "DUC Pair 2,3" $dacSlice2_tab
  }

  set dummyPanel18 [ipgui::add_panel $IPINST -parent $dacSlice0_tab -name dummyPanel18 -layout horizontal]
  set blank18 [ipgui::add_static_text  $IPINST -name blank18 -parent $dummyPanel18 -text " "]
  set dummyPanel19 [ipgui::add_panel $IPINST -parent $dacSlice2_tab -name dummyPanel19 -layout horizontal]
  set blank19 [ipgui::add_static_text  $IPINST -name blank19 -parent $dummyPanel19 -text " "]

  # ************** Slice 0 Tab *************************
  if {$sliceNum == 2 || $sliceNum == 1} {
    set mDAC_Slice00_Enable [ipgui::add_param $IPINST -parent $dacSlice0_tab -name mDAC_Slice00_Enable -layout vertical]
    set mdac0_sub_panel [ipgui::add_group $IPINST -parent $dacSlice0_tab -name "DUC Configuration" -layout horizontal]

    set dac0_panel [ipgui::add_group $IPINST -parent $mdac0_sub_panel -name dac0_panel -layout horizontal]
    set_property display_name "DUC 0" $dac0_panel
    set dac1_panel [ipgui::add_group $IPINST -parent $mdac0_sub_panel -name dac1_panel -layout horizontal]
    set_property display_name "DUC 1" $dac1_panel
  } else {
    set mDAC_Slice00_Enable [ipgui::add_param $IPINST -parent $dac0_panel -name mDAC_Slice00_Enable]
  }
  
  
  set mDAC_Neg_Quadrature00 [ipgui::add_param $IPINST -parent $dac0_panel -name mDAC_Neg_Quadrature00]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $mDAC_Neg_Quadrature00
  ipgui::add_row $IPINST -parent $dac0_panel
  set mDAC_Invsinc_Ctrl00 [ipgui::add_param $IPINST -parent $dac0_panel -name mDAC_Invsinc_Ctrl00]

  ipgui::add_row $IPINST -parent $dac0_panel
  
  if {$deviceType == 3} {
    set mDAC_RESERVED_1_00 [ ipgui::add_param  $IPINST -parent $dac0_panel  -name mDAC_RESERVED_1_00]
    set_property tooltip "Enable Low Latency Mode" $mDAC_RESERVED_1_00
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set mDAC_TDD_RTS00 [ ipgui::add_param  $IPINST -parent $dac0_panel  -name mDAC_TDD_RTS00 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $mDAC_TDD_RTS00
  }
  
  ipgui::add_row $IPINST -parent $dac0_panel

  set mDacDataSettings00 [ipgui::add_group $IPINST -parent $dac0_panel -name mDacDataSettings00 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $mDacDataSettings00

  set mDAC_Data_Type00 [ipgui::add_param $IPINST -parent $mDacDataSettings00 -name mDAC_Data_Type00 -widget comboBox]
  set_property display_name "Analog Output Data" $mDAC_Data_Type00
  set_property tooltip "Select between Real and I/Q Data Streams" $mDAC_Data_Type00

  set mDAC_Interpolation_Mode00 [ipgui::add_param $IPINST -parent $mDacDataSettings00 -name mDAC_Interpolation_Mode00 -widget comboBox]
  set_property tooltip "Interpolation factor" $mDAC_Interpolation_Mode00
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $mDacDataSettings00 -name mdac00_interp -tclproc update_mdac00_interpolation_rate
  }

  set mDAC_Data_Width00 [ ipgui::add_param  $IPINST -parent $mDacDataSettings00  -name mDAC_Data_Width00 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $mDAC_Data_Width00
  ipgui::add_dynamic_text $IPINST -parent $mDacDataSettings00 -name mdac00_aclk -tclproc update_mdac00_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set mDAC_Mode00 [ ipgui::add_param  $IPINST -parent $mDacDataSettings00  -name mDAC_Mode00 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $mDAC_Mode00
  }

  ipgui::add_row $IPINST -parent $dac0_panel

  set mDacMixerSettings00 [ipgui::add_group $IPINST -parent $dac0_panel -name mDacMixerSettings00 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $mDacMixerSettings00

  set mDAC_Mixer_Type00 [ipgui::add_param $IPINST -parent $mDacMixerSettings00 -name mDAC_Mixer_Type00 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $mDAC_Mixer_Type00

  set mDAC_Mixer_Mode00 [ipgui::add_param $IPINST -parent $mDacMixerSettings00 -name mDAC_Mixer_Mode00 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $mDAC_Mixer_Mode00

  set mDAC_NCO_Freq00 [ipgui::add_param $IPINST -parent $mDacMixerSettings00 -name mDAC_NCO_Freq00 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec mDAC_NCO_Freq00 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $mDAC_NCO_Freq00

  set mDAC_NCO_Phase00 [ipgui::add_param $IPINST -parent $mDacMixerSettings00 -name mDAC_NCO_Phase00 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec mDAC_NCO_Phase00 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $mDAC_NCO_Phase00

  set mDAC_Coarse_Mixer_Freq00 [ipgui::add_param $IPINST -parent $mDacMixerSettings00 -name mDAC_Coarse_Mixer_Freq00 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $mDAC_Coarse_Mixer_Freq00

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $mDacMixerSettings00 -name mdac00_freqText -tclproc mcoarseFreqText00
  }

  ipgui::add_row $IPINST -parent $dac0_panel

  set mDacAnalogSettings00 [ipgui::add_group $IPINST -parent $dac0_panel -name mDacAnalogSettings00 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $mDacAnalogSettings00

  set mDAC_Nyquist00 [ipgui::add_param $IPINST -widget comboBox -parent $mDacAnalogSettings00 -name mDAC_Nyquist00]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $mDAC_Nyquist00

  set mDAC_Decoder_Mode00 [ipgui::add_param $IPINST -parent $mDacAnalogSettings00 -name mDAC_Decoder_Mode00 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $mDAC_Decoder_Mode00

  # ****************************************************

  # ************** Slice 1 Tab *************************
  if {$sliceNum == 4} {
    set mDAC_Slice01_Enable [ipgui::add_param $IPINST -parent $dac1_panel -name mDAC_Slice01_Enable]
  }
  set mDAC_Neg_Quadrature01 [ipgui::add_param $IPINST -parent $dac1_panel -name mDAC_Neg_Quadrature01]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $mDAC_Neg_Quadrature01
  ipgui::add_row $IPINST -parent $dac1_panel
  set mDAC_Invsinc_Ctrl01 [ipgui::add_param $IPINST -parent $dac1_panel -name mDAC_Invsinc_Ctrl01]

  ipgui::add_row $IPINST -parent $dac1_panel
  
  if {$deviceType == 3} {
    set mDAC_RESERVED_1_01 [ ipgui::add_param  $IPINST -parent $dac1_panel  -name mDAC_RESERVED_1_01]
    set_property tooltip "Enable Low Latency Mode" $mDAC_RESERVED_1_01
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set mDAC_TDD_RTS01 [ ipgui::add_param  $IPINST -parent $dac1_panel  -name mDAC_TDD_RTS01 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $mDAC_TDD_RTS01
  }
  
  ipgui::add_row $IPINST -parent $dac1_panel

  set mDacDataSettings01 [ipgui::add_group $IPINST -parent $dac1_panel -name mDacDataSettings01 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $mDacDataSettings01

  set mDAC_Data_Type01 [ipgui::add_param $IPINST -parent $mDacDataSettings01 -name mDAC_Data_Type01 -widget comboBox]
  set_property display_name "Analog Output Data" $mDAC_Data_Type01
  set_property tooltip "Select between Real and I/Q Data Streams" $mDAC_Data_Type01

  set mDAC_Interpolation_Mode01 [ipgui::add_param $IPINST -parent $mDacDataSettings01 -name mDAC_Interpolation_Mode01 -widget comboBox]
  set_property tooltip "Interpolation factor" $mDAC_Interpolation_Mode01
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $mDacDataSettings01 -name mdac01_interp -tclproc update_mdac01_interpolation_rate
  }

  set mDAC_Data_Width01 [ ipgui::add_param  $IPINST -parent $mDacDataSettings01  -name mDAC_Data_Width01 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $mDAC_Data_Width01
  ipgui::add_dynamic_text $IPINST -parent $mDacDataSettings01 -name mdac01_aclk -tclproc update_mdac01_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set mDAC_Mode01 [ ipgui::add_param  $IPINST -parent $mDacDataSettings01  -name mDAC_Mode01 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $mDAC_Mode01
  }

  ipgui::add_row $IPINST -parent $dac1_panel

  set mDacMixerSettings01 [ipgui::add_group $IPINST -parent $dac1_panel -name mDacMixerSettings01 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $mDacMixerSettings01

  set mDAC_Mixer_Type01 [ipgui::add_param $IPINST -parent $mDacMixerSettings01 -name mDAC_Mixer_Type01 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $mDAC_Mixer_Type01

  set mDAC_Mixer_Mode01 [ipgui::add_param $IPINST -parent $mDacMixerSettings01 -name mDAC_Mixer_Mode01 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $mDAC_Mixer_Mode01

  set mDAC_NCO_Freq01 [ipgui::add_param $IPINST -parent $mDacMixerSettings01 -name mDAC_NCO_Freq01 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec mDAC_NCO_Freq01 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $mDAC_NCO_Freq01

  set mDAC_NCO_Phase01 [ipgui::add_param $IPINST -parent $mDacMixerSettings01 -name mDAC_NCO_Phase01 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec mDAC_NCO_Phase01 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $mDAC_NCO_Phase01

  set mDAC_Coarse_Mixer_Freq01 [ipgui::add_param $IPINST -parent $mDacMixerSettings01 -name mDAC_Coarse_Mixer_Freq01 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $mDAC_Coarse_Mixer_Freq01

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $mDacMixerSettings01 -name mdac01_freqText -tclproc mcoarseFreqText01
  }

  ipgui::add_row $IPINST -parent $dac1_panel

  set mDacAnalogSettings01 [ipgui::add_group $IPINST -parent $dac1_panel -name mDacAnalogSettings01 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $mDacAnalogSettings01

  set mDAC_Nyquist01 [ipgui::add_param $IPINST -widget comboBox -parent $mDacAnalogSettings01 -name mDAC_Nyquist01]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $mDAC_Nyquist01

  set mDAC_Decoder_Mode01 [ipgui::add_param $IPINST -parent $mDacAnalogSettings01 -name mDAC_Decoder_Mode01 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $mDAC_Decoder_Mode01

  # ****************************************************

  # ************** Slice 2 Tab *************************
  if {$sliceNum == 4} {
    set mDAC_Slice02_Enable [ipgui::add_param $IPINST -parent $dac2_panel -name mDAC_Slice02_Enable]
  } elseif {$sliceNum == 2} {
    set mDAC_Slice02_Enable [ipgui::add_param $IPINST -parent $dacSlice2_tab -name mDAC_Slice02_Enable -layout vertical]
  }
  
  if {$sliceNum == 2 || $sliceNum == 1} {
    set mdac2_sub_panel [ipgui::add_group $IPINST -parent $dacSlice2_tab -name "DUC Configuration" -layout horizontal]
    
    set dac2_panel [ipgui::add_group $IPINST -parent $mdac2_sub_panel -name dac2_panel -layout horizontal]
    set_property display_name "DUC 2" $dac2_panel
    set dac3_panel [ipgui::add_group $IPINST -parent $mdac2_sub_panel -name dac3_panel -layout horizontal]
    set_property display_name "DUC 3" $dac3_panel
    
  }  
  
  set mDAC_Neg_Quadrature02 [ipgui::add_param $IPINST -parent $dac2_panel -name mDAC_Neg_Quadrature02]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $mDAC_Neg_Quadrature02
  ipgui::add_row $IPINST -parent $dac2_panel
  set mDAC_Invsinc_Ctrl02 [ipgui::add_param $IPINST -parent $dac2_panel -name mDAC_Invsinc_Ctrl02]

  ipgui::add_row $IPINST -parent $dac2_panel
  
  if {$deviceType == 3} {
    set mDAC_RESERVED_1_02 [ ipgui::add_param  $IPINST -parent $dac2_panel  -name mDAC_RESERVED_1_02]
    set_property tooltip "Enable Low Latency Mode" $mDAC_RESERVED_1_02
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set mDAC_TDD_RTS02 [ ipgui::add_param  $IPINST -parent $dac2_panel  -name mDAC_TDD_RTS02 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $mDAC_TDD_RTS02
  }
  
  ipgui::add_row $IPINST -parent $dac2_panel

  set mDacDataSettings02 [ipgui::add_group $IPINST -parent $dac2_panel -name mDacDataSettings02 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $mDacDataSettings02

  set mDAC_Data_Type02 [ipgui::add_param $IPINST -parent $mDacDataSettings02 -name mDAC_Data_Type02 -widget comboBox]
  set_property display_name "Analog Output Data" $mDAC_Data_Type02
  set_property tooltip "Select between Real and I/Q Data Streams" $mDAC_Data_Type02

  set mDAC_Interpolation_Mode02 [ipgui::add_param $IPINST -parent $mDacDataSettings02 -name mDAC_Interpolation_Mode02 -widget comboBox]
  set_property tooltip "Interpolation factor" $mDAC_Interpolation_Mode02
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $mDacDataSettings02 -name mdac02_interp -tclproc update_mdac02_interpolation_rate
  }

  set mDAC_Data_Width02 [ ipgui::add_param  $IPINST -parent $mDacDataSettings02  -name mDAC_Data_Width02 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $mDAC_Data_Width02
  ipgui::add_dynamic_text $IPINST -parent $mDacDataSettings02 -name mdac02_aclk -tclproc update_mdac02_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set mDAC_Mode02 [ ipgui::add_param  $IPINST -parent $mDacDataSettings02  -name mDAC_Mode02 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $mDAC_Mode02
  }

  ipgui::add_row $IPINST -parent $dac2_panel

  set mDacMixerSettings02 [ipgui::add_group $IPINST -parent $dac2_panel -name mDacMixerSettings02 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $mDacMixerSettings02

  set mDAC_Mixer_Type02 [ipgui::add_param $IPINST -parent $mDacMixerSettings02 -name mDAC_Mixer_Type02 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $mDAC_Mixer_Type02

  set mDAC_Mixer_Mode02 [ipgui::add_param $IPINST -parent $mDacMixerSettings02 -name mDAC_Mixer_Mode02 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $mDAC_Mixer_Mode02

  set mDAC_NCO_Freq02 [ipgui::add_param $IPINST -parent $mDacMixerSettings02 -name mDAC_NCO_Freq02 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec mDAC_NCO_Freq02 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $mDAC_NCO_Freq02

  set mDAC_NCO_Phase02 [ipgui::add_param $IPINST -parent $mDacMixerSettings02 -name mDAC_NCO_Phase02 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec mDAC_NCO_Phase02 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $mDAC_NCO_Phase02

  set mDAC_Coarse_Mixer_Freq02 [ipgui::add_param $IPINST -parent $mDacMixerSettings02 -name mDAC_Coarse_Mixer_Freq02 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $mDAC_Coarse_Mixer_Freq02

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $mDacMixerSettings02 -name mdac02_freqText -tclproc mcoarseFreqText02
  }

  ipgui::add_row $IPINST -parent $dac2_panel

  set mDacAnalogSettings02 [ipgui::add_group $IPINST -parent $dac2_panel -name mDacAnalogSettings02 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $mDacAnalogSettings02

  set mDAC_Nyquist02 [ipgui::add_param $IPINST -widget comboBox -parent $mDacAnalogSettings02 -name mDAC_Nyquist02]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $mDAC_Nyquist02

  set mDAC_Decoder_Mode02 [ipgui::add_param $IPINST -parent $mDacAnalogSettings02 -name mDAC_Decoder_Mode02 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $mDAC_Decoder_Mode02

  # ****************************************************

  # ************** Slice 3 Tab *************************
  if {$sliceNum == 4} {
    set mDAC_Slice03_Enable [ipgui::add_param $IPINST -parent $dac3_panel -name mDAC_Slice03_Enable]
  }
  set mDAC_Neg_Quadrature03 [ipgui::add_param $IPINST -parent $dac3_panel -name mDAC_Neg_Quadrature03]
  set_property tooltip "The Q output of the complex mixer is set to -Q when enabled" $mDAC_Neg_Quadrature03
  ipgui::add_row $IPINST -parent $dac3_panel
  set mDAC_Invsinc_Ctrl03 [ipgui::add_param $IPINST -parent $dac3_panel -name mDAC_Invsinc_Ctrl03]

  ipgui::add_row $IPINST -parent $dac3_panel
  
  if {$deviceType == 3} {
    set mDAC_RESERVED_1_03 [ ipgui::add_param  $IPINST -parent $dac3_panel  -name mDAC_RESERVED_1_03]
    set_property tooltip "Enable Low Latency Mode" $mDAC_RESERVED_1_03
  }

  if {$deviceType != 0 && $deviceType != 1} {
    set mDAC_TDD_RTS03 [ ipgui::add_param  $IPINST -parent $dac3_panel  -name mDAC_TDD_RTS03 -widget comboBox]
    set_property tooltip "Enable the DAC TDD real-time signals for this channel" $mDAC_TDD_RTS03
  }
  
  ipgui::add_row $IPINST -parent $dac3_panel

  set mDacDataSettings03 [ipgui::add_group $IPINST -parent $dac3_panel -name mDacDataSettings03 -layout vertical -collapsed false]
  set_property display_name "Data Settings" $mDacDataSettings03

  set mDAC_Data_Type03 [ipgui::add_param $IPINST -parent $mDacDataSettings03 -name mDAC_Data_Type03 -widget comboBox]
  set_property display_name "Analog Output Data" $mDAC_Data_Type03
  set_property tooltip "Select between Real and I/Q Data Streams" $mDAC_Data_Type03

  set mDAC_Interpolation_Mode03 [ipgui::add_param $IPINST -parent $mDacDataSettings03 -name mDAC_Interpolation_Mode03 -widget comboBox]
  set_property tooltip "Interpolation factor" $mDAC_Interpolation_Mode03
  if {$deviceType != 0 && $deviceType != 1} {
    ipgui::add_dynamic_text $IPINST -parent $mDacDataSettings03 -name mdac03_interp -tclproc update_mdac03_interpolation_rate
  }

  set mDAC_Data_Width03 [ ipgui::add_param  $IPINST -parent $mDacDataSettings03  -name mDAC_Data_Width03 -widget comboBox]
  set_property display_name "Samples per AXI4-Stream Cycle" $mDAC_Data_Width03
  ipgui::add_dynamic_text $IPINST -parent $mDacDataSettings03 -name mdac03_aclk -tclproc update_mdac03_aclk

  if {$deviceType != 0 && $deviceType != 1} {
    set mDAC_Mode03 [ ipgui::add_param  $IPINST -parent $mDacDataSettings03  -name mDAC_Mode03 -widget comboBox]
    set_property tooltip "Select datapath mode depending on required Fmax rate and datapath power requirements. Mode 1: Full Bandwidth, Mode 2: 1/2 Bandwidth with Image Reject Filter (Low Pass) Mode 3: 1/2 Bandwidth with Image Reject Filter (High Pass) and Mode 4: Bypass DUC" $mDAC_Mode03
  }

  ipgui::add_row $IPINST -parent $dac3_panel

  set mDacMixerSettings03 [ipgui::add_group $IPINST -parent $dac3_panel -name mDacMixerSettings03 -layout vertical -collapsed false]
  set_property display_name "Mixer Settings" $mDacMixerSettings03

  set mDAC_Mixer_Type03 [ipgui::add_param $IPINST -parent $mDacMixerSettings03 -name mDAC_Mixer_Type03 -widget comboBox]
  set_property tooltip "Select the Mixer that will be used by the converter. Available options depend on Analog Output Data selection." $mDAC_Mixer_Type03

  set mDAC_Mixer_Mode03 [ipgui::add_param $IPINST -parent $mDacMixerSettings03 -name mDAC_Mixer_Mode03 -widget comboBox]
  set_property tooltip "Controls the mixer in the digital up-converter. Defines data type of input and output data to mixer." $mDAC_Mixer_Mode03

  set mDAC_NCO_Freq03 [ipgui::add_param $IPINST -parent $mDacMixerSettings03 -name mDAC_NCO_Freq03 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec mDAC_NCO_Freq03 -of $IPINST]
  set_property tooltip "Select frequency for the NCO Fine Mixer" $mDAC_NCO_Freq03

  set mDAC_NCO_Phase03 [ipgui::add_param $IPINST -parent $mDacMixerSettings03 -name mDAC_NCO_Phase03 -layout horizontal]
  set_property show_range false [ipgui::get_guiparamspec mDAC_NCO_Phase03 -of $IPINST]
  set_property tooltip "Select phase for the NCO Fine Mixer" $mDAC_NCO_Phase03

  set mDAC_Coarse_Mixer_Freq03 [ipgui::add_param $IPINST -parent $mDacMixerSettings03 -name mDAC_Coarse_Mixer_Freq03 -widget comboBox]
  set_property tooltip "Select Coarse Mixer frequency mode" $mDAC_Coarse_Mixer_Freq03

  if {$deviceType > 1} {
    ipgui::add_dynamic_text $IPINST -parent $mDacMixerSettings03 -name mdac03_freqText -tclproc mcoarseFreqText03
  }

  ipgui::add_row $IPINST -parent $dac3_panel

  set mDacAnalogSettings03 [ipgui::add_group $IPINST -parent $dac3_panel -name mDacAnalogSettings03 -layout vertical -collapsed false]
  set_property display_name "Analog Settings" $mDacAnalogSettings03

  set mDAC_Nyquist03 [ipgui::add_param $IPINST -widget comboBox -parent $mDacAnalogSettings03 -name mDAC_Nyquist03]
  set_property tooltip "Select between 1st and 2nd Nyquist Zone operation" $mDAC_Nyquist03

  set mDAC_Decoder_Mode03 [ipgui::add_param $IPINST -parent $mDacAnalogSettings03 -name mDAC_Decoder_Mode03 -widget comboBox]
  set_property tooltip "Select Decoder mode for DAC slice" $mDAC_Decoder_Mode03

  ########################################################################################################
  ############################### Start of Clocking Tab ##################################################
  ########################################################################################################
    # Create a Group for the AXI4_lite Management Interface
  set AXI4LiteConfig [ipgui::add_group $IPINST -parent $page4 -name AXI4LiteConfig -layout vertical]
  set_property display_name "AXI4-Lite Interface Configuration" $AXI4LiteConfig
  # Add Axiclk to GUI
  set Axiclk_Freq [ ipgui::add_param  $IPINST  -parent $AXI4LiteConfig  -name Axiclk_Freq]
  set_property display_name "AXI4-Lite Clock (MHz)" $Axiclk_Freq
  set_property show_range false [ipgui::get_guiparamspec Axiclk_Freq -of $IPINST]

  set clockingPanel [ipgui::add_group $IPINST -parent $page4 -name clockingPanel -layout vertical]
  set_property display_name "Tile Clocking Settings" $clockingPanel
  set totalRows [expr ($num_of_dac+$num_of_adc+2)]
  #  set totalRows [expr ($num_of_dac+4+2)]
  if {$deviceType == 0 || $deviceType == 1} {
    set clockingTable [ipgui::add_table $IPINST -parent $clockingPanel -name "clockingTable" -rows "${totalRows}" -columns "9"]
  } else {
    set clockingTable [ipgui::add_table $IPINST -parent $clockingPanel -name "clockingTable" -rows "${totalRows}" -columns "19"]
  }
  set_property show_grid true $clockingTable

  # ------------- Row 0 ------------------- #
  set r 0
  set tileCell [ipgui::add_static_text  $IPINST -name tileCell -parent  $clockingTable -text "<b>Tile</b>"]
  set_property cell_location "$r,0" $tileCell
  set sampFreqCell [ipgui::add_static_text  $IPINST -name sampFreqCell -parent $clockingTable -text "<b>Sampling Rate\n(GSPS)</b>"]
  set_property cell_location "$r,1" $sampFreqCell
  set maxsampFreqCell [ipgui::add_static_text  $IPINST -name maxsampFreqCell -parent $clockingTable -text "<b>Max Fs\n(GSPS)</b>"]
  set_property cell_location "$r,2" $maxsampFreqCell
  set pllCell [ipgui::add_static_text $IPINST -name pllCell -parent $clockingTable -text "<b>PLL</b>"]
  set_property cell_location "$r,3" $pllCell
  set refClkCell [ipgui::add_static_text $IPINST -name refClkCell -parent $clockingTable -text "<b>Reference\nClock (MHz)</b>"]
  set_property cell_location "$r,4" $refClkCell
  set pllRefClkCell [ipgui::add_static_text $IPINST -name pllRefClkCell -parent $clockingTable -text "<b>PLL Ref\nClock (MHz)</b>"]
  set_property cell_location "$r,5" $pllRefClkCell
  set refDivCell [ipgui::add_static_text $IPINST -name refDivCell -parent $clockingTable -text "<b>Ref Clock\nDivider</b>"]
  set_property cell_location "$r,6" $refDivCell
  set fabricClkCell [ipgui::add_static_text $IPINST -name fabricClkCell -parent $clockingTable -text "<b>Fabric Clock\n(MHz)</b>"]
  set_property cell_location "$r,7" $fabricClkCell
  set clkOutCell [ipgui::add_static_text $IPINST -name clkOutCell -parent $clockingTable -text "<b>Clock Out\n(MHz)</b>"]
  set_property cell_location "$r,8" $clkOutCell
  if {$deviceType > 1} {
    # Table for simple mode clocking #
    set sampFreqCellSimple [ipgui::add_static_text  $IPINST -name sampFreqCell -parent $clockingTable -text "<b>Sampling Rate\n(GSPS)</b>"]
    set_property cell_location "$r,9" $sampFreqCellSimple
    set maxsampFreqCellSimple [ipgui::add_static_text  $IPINST -name maxsampFreqCell -parent $clockingTable -text "<b>Max Fs\n(GSPS)</b>"]
    set_property cell_location "$r,10" $maxsampFreqCellSimple
    set pllCellSimple [ipgui::add_static_text $IPINST -name pllCell -parent $clockingTable -text "<b>PLL</b>"]
    set_property cell_location "$r,11" $pllCellSimple
    set refClkCellSimple [ipgui::add_static_text $IPINST -name refClkCell -parent $clockingTable -text "<b>Reference\nClock (MHz)</b>"]
    set_property cell_location "$r,12" $refClkCellSimple
    set pllRefClkCellSimple [ipgui::add_static_text $IPINST -name pllRefClkCell -parent $clockingTable -text "<b>PLL Ref\nClock (MHz)</b>"]
    set_property cell_location "$r,13" $pllRefClkCellSimple
    set refDivCellSimple [ipgui::add_static_text $IPINST -name refDivCell -parent $clockingTable -text "<b>Ref Clock\nDivider</b>"]
    set_property cell_location "$r,14" $refDivCellSimple
    set fabricClkCellSimple [ipgui::add_static_text $IPINST -name fabricClkCell -parent $clockingTable -text "<b>Fabric Clock\n(MHz)</b>"]
    set_property cell_location "$r,15" $fabricClkCellSimple
    set clkOutCellSimple [ipgui::add_static_text $IPINST -name clkOutCell -parent $clockingTable -text "<b>Clock Out\n(MHz)</b>"]
    set_property cell_location "$r,16" $clkOutCellSimple
  }
  if {$deviceType > 1} {
    set clkSourceCell [ipgui::add_static_text $IPINST -name clkSourceCell -parent $clockingTable -text "<b>Clock\nSource</b>"]
    set_property cell_location "$r,17" $clkSourceCell
    set clkDistCell [ipgui::add_static_text $IPINST -name clkDistCell -parent $clockingTable -text "<b>Distribute\nClock</b>"]
    set_property cell_location "$r,18" $clkDistCell
  }
  incr r

  # ------------- Row 1 ------------------- #
  set ADC224Cell [ipgui::add_static_text  $IPINST -name ADC224Cell -parent  $clockingTable -text "<b>ADC $adc0</b>"]
  set_property cell_location "$r,0" $ADC224Cell
  set ADC0_Sampling_Rate [ ipgui::add_param  $IPINST  -parent $clockingTable  -name ADC0_Sampling_Rate]
  set_property show_range false [ipgui::get_guiparamspec ADC0_Sampling_Rate -of $IPINST]
  set_property cell_location "$r,1" $ADC0_Sampling_Rate
  set ADC0_FsMax_Text [ipgui::add_dynamic_text $IPINST -name ADC0_FsMax_Text -parent $clockingTable -tclproc Label_ADC0_Fs_Max_SetText]
  set_property cell_location "$r,2" $ADC0_FsMax_Text
  set ADC0_PLL_Enable [ipgui::add_param $IPINST -parent $clockingTable -name ADC0_PLL_Enable]
  set_property tooltip "To enable configuration at least one converter on the tile must be enabled" $ADC0_PLL_Enable
  set_property cell_location "$r,3" $ADC0_PLL_Enable
  set ADC0_Refclk_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name ADC0_Refclk_Freq -widget comboBox]
  set_property tooltip "Select Tile input clock frequency. This clock is used to drive the converters directly or via the PLL depending on the configuration. Available rates are determined based on the target sampling rate" $ADC0_Refclk_Freq
  set_property cell_location "$r,4" $ADC0_Refclk_Freq
  set ADC0_Pll_Refclk [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name ADC0_Pll_Refclk  -tclproc pllRefClk0]
  set_property cell_location "$r,5" $ADC0_Pll_Refclk
  set ADC0_Refclk_Div [ ipgui::add_param  $IPINST  -parent $clockingTable -name ADC0_Refclk_Div -widget comboBox]
  set_property tooltip "Internal PLL reference clock divider value. This option should not be changed unless instructed to. Modifying this value may impact PLL performance" $ADC0_Refclk_Div  
  set_property visible true [ ipgui::get_guiparamspec ADC0_Refclk_Div -of $IPINST ]
  set_property cell_location "$r,6" $ADC0_Refclk_Div
  set ADC0_Fabric_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name ADC0_Fabric_Freq]
  set_property tooltip "Required clock frequency to drive axis data" $ADC0_Fabric_Freq
  set_property cell_location "$r,7" $ADC0_Fabric_Freq
  set ADC0_Outclk_Freq [ ipgui::add_param  $IPINST -parent $clockingTable  -name ADC0_Outclk_Freq -widget comboBox]
  set_property tooltip "Optional output clock from ADC 0 that can be used to drive axis clock." $ADC0_Outclk_Freq
  set_property cell_location "$r,8" $ADC0_Outclk_Freq
  if {$deviceType > 1} {
    # ------------- Row 1 for simple mode clocking ------------------- #
    set ADC0_Sampling_RateSimple [ipgui::add_dynamic_text $IPINST -name ADC0_Sampling_RateSimple -parent $clockingTable -tclproc Label_ADC0_Sampling_Rate]
    set_property cell_location "$r,9" $ADC0_Sampling_RateSimple
    set ADC0_FsMax_TextSimple [ipgui::add_dynamic_text $IPINST -name ADC0_FsMax_TextSimple -parent $clockingTable -tclproc Label_ADC0_Fs_Max_SetText]
    set_property cell_location "$r,10" $ADC0_FsMax_TextSimple
    set ADC0_PLL_EnableSimple [ipgui::add_dynamic_text $IPINST -name ADC0_PLL_EnableSimple -parent $clockingTable -tclproc Label_ADC0_PLL_SetText]
    set_property cell_location "$r,11" $ADC0_PLL_EnableSimple
    set ADC0_Refclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name ADC0_Refclk_FreqSimple -parent $clockingTable -tclproc Label_ADC0_Refclk_Freq]
    set_property cell_location "$r,12" $ADC0_Refclk_FreqSimple
    set ADC0_Pll_RefclkSimple [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name ADC0_Pll_RefclkSimple  -tclproc pllRefClk0]
    set_property cell_location "$r,13" $ADC0_Pll_RefclkSimple
    set ADC0_Refclk_DivSimple [ipgui::add_dynamic_text $IPINST -name ADC0_Refclk_DivSimple -parent $clockingTable -tclproc Label_ADC0_Refclk_Div]
    set_property cell_location "$r,14" $ADC0_Refclk_DivSimple
    set ADC0_Fabric_FreqSimple [ipgui::add_dynamic_text $IPINST -name ADC0_Fabric_FreqSimple -parent $clockingTable -tclproc Label_ADC0_Fabric_Freq]    
    set_property cell_location "$r,15" $ADC0_Fabric_FreqSimple
    set ADC0_Outclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name ADC0_Outclk_FreqSimple -parent $clockingTable -tclproc Label_ADC0_Outclk_Freq]
    set_property cell_location "$r,16" $ADC0_Outclk_FreqSimple
  }
  if {$deviceType > 1} {
    set ADC0_Clock_Source [ipgui::add_param $IPINST -parent $clockingTable -name ADC0_Clock_Source -widget comboBox]
    set_property cell_location "$r,17" $ADC0_Clock_Source
    set_property tooltip "ADC0 Clock Source." $ADC0_Clock_Source
    set ADC0_Clock_Dist [ipgui::add_param $IPINST -parent $clockingTable -name ADC0_Clock_Dist -widget comboBox]
    set_property cell_location "$r,18" $ADC0_Clock_Dist
  }
  
  incr r

  # ------------- Row 2 ------------------- #
  set ADC225Cell [ipgui::add_static_text  $IPINST -name ADC225Cell -parent  $clockingTable -text "<b>ADC $adc1</b>"]
  set_property cell_location "$r,0" $ADC225Cell
  set ADC1_Sampling_Rate [ ipgui::add_param  $IPINST  -parent $clockingTable  -name ADC1_Sampling_Rate]
  set_property show_range false [ipgui::get_guiparamspec ADC1_Sampling_Rate -of $IPINST]
  set_property cell_location "$r,1" $ADC1_Sampling_Rate
  set ADC1_FsMax_Text [ipgui::add_dynamic_text $IPINST -name ADC1_FsMax_Text -parent $clockingTable -tclproc Label_ADC1_Fs_Max_SetText]
  set_property cell_location "$r,2" $ADC1_FsMax_Text
  set ADC1_PLL_Enable [ipgui::add_param $IPINST -parent $clockingTable -name ADC1_PLL_Enable]
  set_property tooltip "To enable configuration at least one converter on the tile must be enabled" $ADC1_PLL_Enable
  set_property cell_location "$r,3" $ADC1_PLL_Enable
  set ADC1_Refclk_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name ADC1_Refclk_Freq -widget comboBox]
  set_property tooltip "Select Tile input clock frequency. This clock is used to drive the converters directly or via the PLL depending on the configuration. Available rates are determined based on the target sampling rate" $ADC1_Refclk_Freq
  set_property cell_location "$r,4" $ADC1_Refclk_Freq
  set ADC1_Pll_Refclk [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name ADC1_Pll_Refclk  -tclproc pllRefClk1]
  set_property cell_location "$r,5" $ADC1_Pll_Refclk
  set ADC1_Refclk_Div [ ipgui::add_param  $IPINST  -parent $clockingTable -name ADC1_Refclk_Div -widget comboBox]
  set_property tooltip "Internal PLL reference clock divider value. This option should not be changed unless instructed to. Modifying this value may impact PLL performance" $ADC1_Refclk_Div
  set_property visible true [ ipgui::get_guiparamspec ADC1_Refclk_Div -of $IPINST ]
  set_property cell_location "$r,6" $ADC1_Refclk_Div
  set ADC1_Fabric_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name ADC1_Fabric_Freq]
  set_property tooltip "Required clock frequency to drive axis data" $ADC1_Fabric_Freq
  set_property cell_location "$r,7" $ADC1_Fabric_Freq
  set ADC1_Outclk_Freq [ ipgui::add_param  $IPINST -parent $clockingTable  -name ADC1_Outclk_Freq -widget comboBox]
  set_property tooltip "Optional output clock from ADC 1 that can be used to drive axis clock." $ADC1_Outclk_Freq
  set_property cell_location "$r,8" $ADC1_Outclk_Freq
  if {$deviceType > 1} {
    # ------------- Row 2 for simple mode clocking ------------------- #
    set ADC1_Sampling_RateSimple [ipgui::add_dynamic_text $IPINST -name ADC1_Sampling_RateSimple -parent $clockingTable -tclproc Label_ADC1_Sampling_Rate]
    set_property cell_location "$r,9" $ADC1_Sampling_RateSimple
    set ADC1_FsMax_TextSimple [ipgui::add_dynamic_text $IPINST -name ADC1_FsMax_TextSimple -parent $clockingTable -tclproc Label_ADC1_Fs_Max_SetText]
    set_property cell_location "$r,10" $ADC1_FsMax_TextSimple
    set ADC1_PLL_EnableSimple [ipgui::add_dynamic_text $IPINST -name ADC1_PLL_EnableSimple -parent $clockingTable -tclproc Label_ADC1_PLL_SetText]
    set_property cell_location "$r,11" $ADC1_PLL_EnableSimple
    set ADC1_Refclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name ADC1_Refclk_FreqSimple -parent $clockingTable -tclproc Label_ADC1_Refclk_Freq]
    set_property cell_location "$r,12" $ADC1_Refclk_FreqSimple
    set ADC1_Pll_RefclkSimple [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name ADC1_Pll_RefclkSimple  -tclproc pllRefClk1]
    set_property cell_location "$r,13" $ADC1_Pll_RefclkSimple
    set ADC1_Refclk_DivSimple [ipgui::add_dynamic_text $IPINST -name ADC1_Refclk_DivSimple -parent $clockingTable -tclproc Label_ADC1_Refclk_Div]
    set_property cell_location "$r,14" $ADC1_Refclk_DivSimple
    set ADC1_Fabric_FreqSimple [ipgui::add_dynamic_text $IPINST -name ADC1_Fabric_FreqSimple -parent $clockingTable -tclproc Label_ADC1_Fabric_Freq]    
    set_property cell_location "$r,15" $ADC1_Fabric_FreqSimple
    set ADC1_Outclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name ADC1_Outclk_FreqSimple -parent $clockingTable -tclproc Label_ADC1_Outclk_Freq]
    set_property cell_location "$r,16" $ADC1_Outclk_FreqSimple
  }
  if {$deviceType > 1} {
    set ADC1_Clock_Source [ipgui::add_param $IPINST -parent $clockingTable -name ADC1_Clock_Source -widget comboBox]
    set_property cell_location "$r,17" $ADC1_Clock_Source
    set_property tooltip "ADC1 Clock Source." $ADC1_Clock_Source
    set ADC1_Clock_Dist [ipgui::add_param $IPINST -parent $clockingTable -name ADC1_Clock_Dist -widget comboBox]
    set_property cell_location "$r,18" $ADC1_Clock_Dist
  }
  incr r

  if {$num_of_adc > 2} {
    # ------------- Row 3 -------------------
    set ADC226Cell [ipgui::add_static_text  $IPINST -name ADC226Cell -parent  $clockingTable -text "<b>ADC $adc2</b>"]
    set_property cell_location "$r,0" $ADC226Cell
    set ADC2_Sampling_Rate [ ipgui::add_param  $IPINST  -parent $clockingTable  -name ADC2_Sampling_Rate]
    set_property show_range false [ipgui::get_guiparamspec ADC2_Sampling_Rate -of $IPINST]
    set_property cell_location "$r,1" $ADC2_Sampling_Rate
    set ADC2_FsMax_Text [ipgui::add_dynamic_text $IPINST -name ADC2_FsMax_Text -parent $clockingTable -tclproc Label_ADC2_Fs_Max_SetText]
    set_property cell_location "$r,2" $ADC2_FsMax_Text
    set ADC2_PLL_Enable [ipgui::add_param $IPINST -parent $clockingTable -name ADC2_PLL_Enable]
    set_property tooltip "To enable configuration at least one converter on the tile must be enabled" $ADC2_PLL_Enable
    set_property cell_location "$r,3" $ADC2_PLL_Enable
    set ADC2_Refclk_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name ADC2_Refclk_Freq -widget comboBox]
    set_property tooltip "Select Tile input clock frequency. This clock is used to drive the converters directly or via the PLL depending on the configuration. Available rates are determined based on the target sampling rate" $ADC2_Refclk_Freq
    set_property cell_location "$r,4" $ADC2_Refclk_Freq
    set ADC2_Pll_Refclk [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name ADC2_Pll_Refclk  -tclproc pllRefClk2]
    set_property cell_location "$r,5" $ADC2_Pll_Refclk
    set ADC2_Refclk_Div [ ipgui::add_param  $IPINST  -parent $clockingTable -name ADC2_Refclk_Div -widget comboBox]
    set_property tooltip "Internal PLL reference clock divider value. This option should not be changed unless instructed to. Modifying this value may impact PLL performance" $ADC2_Refclk_Div
    set_property visible true [ ipgui::get_guiparamspec ADC2_Refclk_Div -of $IPINST ]
    set_property cell_location "$r,6" $ADC2_Refclk_Div
    set ADC2_Fabric_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name ADC2_Fabric_Freq]
    set_property tooltip "Required clock frequency to drive axis data" $ADC2_Fabric_Freq
    set_property cell_location "$r,7" $ADC2_Fabric_Freq
    set ADC2_Outclk_Freq [ ipgui::add_param  $IPINST -parent $clockingTable  -name ADC2_Outclk_Freq -widget comboBox]
    set_property tooltip "Optional output clock from ADC 2 that can be used to drive axis clock." $ADC2_Outclk_Freq
    set_property cell_location "$r,8" $ADC2_Outclk_Freq
    if {$deviceType > 1} {
      # ------------- Row 3 for simple mode clocking ------------------- #
      set ADC2_Sampling_RateSimple [ipgui::add_dynamic_text $IPINST -name ADC2_Sampling_RateSimple -parent $clockingTable -tclproc Label_ADC2_Sampling_Rate]
      set_property cell_location "$r,9" $ADC2_Sampling_RateSimple
      set ADC2_FsMax_TextSimple [ipgui::add_dynamic_text $IPINST -name ADC2_FsMax_TextSimple -parent $clockingTable -tclproc Label_ADC2_Fs_Max_SetText]
      set_property cell_location "$r,10" $ADC2_FsMax_TextSimple
      set ADC2_PLL_EnableSimple [ipgui::add_dynamic_text $IPINST -name ADC2_PLL_EnableSimple -parent $clockingTable -tclproc Label_ADC2_PLL_SetText]
      set_property cell_location "$r,11" $ADC2_PLL_EnableSimple
      set ADC2_Refclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name ADC2_Refclk_FreqSimple -parent $clockingTable -tclproc Label_ADC2_Refclk_Freq]
      set_property cell_location "$r,12" $ADC2_Refclk_FreqSimple
      set ADC2_Pll_RefclkSimple [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name ADC2_Pll_RefclkSimple  -tclproc pllRefClk2]
      set_property cell_location "$r,13" $ADC2_Pll_RefclkSimple
      set ADC2_Refclk_DivSimple [ipgui::add_dynamic_text $IPINST -name ADC2_Refclk_DivSimple -parent $clockingTable -tclproc Label_ADC2_Refclk_Div]
      set_property cell_location "$r,14" $ADC2_Refclk_DivSimple
      set ADC2_Fabric_FreqSimple [ipgui::add_dynamic_text $IPINST -name ADC2_Fabric_FreqSimple -parent $clockingTable -tclproc Label_ADC2_Fabric_Freq]    
      set_property cell_location "$r,15" $ADC2_Fabric_FreqSimple
      set ADC2_Outclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name ADC2_Outclk_FreqSimple -parent $clockingTable -tclproc Label_ADC2_Outclk_Freq]
      set_property cell_location "$r,16" $ADC2_Outclk_FreqSimple
    }
    if {$deviceType > 1} {
      set ADC2_Clock_Source [ipgui::add_param $IPINST -parent $clockingTable -name ADC2_Clock_Source -widget comboBox]
      set_property cell_location "$r,17" $ADC2_Clock_Source
      set_property tooltip "ADC2 Clock Source." $ADC2_Clock_Source
      set ADC2_Clock_Dist [ipgui::add_param $IPINST -parent $clockingTable -name ADC2_Clock_Dist -widget comboBox]
      set_property cell_location "$r,18" $ADC2_Clock_Dist
    }
    incr r
  }
  if {$num_of_adc > 3} {
    # ------------- Row 4 -------------------
    set ADC227Cell [ipgui::add_static_text  $IPINST -name ADC227Cell -parent  $clockingTable -text "<b>ADC $adc3</b>"]
    set_property cell_location "$r,0" $ADC227Cell
    set ADC3_Sampling_Rate [ ipgui::add_param  $IPINST  -parent $clockingTable  -name ADC3_Sampling_Rate]
    set_property show_range false [ipgui::get_guiparamspec ADC3_Sampling_Rate -of $IPINST]
    set_property cell_location "$r,1" $ADC3_Sampling_Rate
    set ADC3_FsMax_Text [ipgui::add_dynamic_text $IPINST -name ADC3_FsMax_Text -parent $clockingTable -tclproc Label_ADC3_Fs_Max_SetText]
    set_property cell_location "$r,2" $ADC3_FsMax_Text
    set ADC3_PLL_Enable [ipgui::add_param $IPINST -parent $clockingTable -name ADC3_PLL_Enable]
    set_property tooltip "To enable configuration at least one converter on the tile must be enabled" $ADC3_PLL_Enable
    set_property cell_location "$r,3" $ADC3_PLL_Enable
    set ADC3_Refclk_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name ADC3_Refclk_Freq -widget comboBox]
    set_property tooltip "Select Tile input clock frequency. This clock is used to drive the converters directly or via the PLL depending on the configuration. Available rates are determined based on the target sampling rate" $ADC3_Refclk_Freq
    set_property cell_location "$r,4" $ADC3_Refclk_Freq
    set ADC3_Pll_Refclk [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name ADC3_Pll_Refclk  -tclproc pllRefClk3]
    set_property cell_location "$r,5" $ADC3_Pll_Refclk
    set ADC3_Refclk_Div [ ipgui::add_param  $IPINST  -parent $clockingTable -name ADC3_Refclk_Div -widget comboBox]
    set_property tooltip "Internal PLL reference clock divider value. This option should not be changed unless instructed to. Modifying this value may impact PLL performance" $ADC3_Refclk_Div
    set_property visible true [ ipgui::get_guiparamspec ADC3_Refclk_Div -of $IPINST ]
    set_property cell_location "$r,6" $ADC3_Refclk_Div
    set ADC3_Fabric_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name ADC3_Fabric_Freq]
    set_property tooltip "Required clock frequency to drive axis data" $ADC3_Fabric_Freq
    set_property cell_location "$r,7" $ADC3_Fabric_Freq
    set ADC3_Outclk_Freq [ ipgui::add_param  $IPINST -parent $clockingTable  -name ADC3_Outclk_Freq -widget comboBox]
    set_property tooltip "Optional output clock from ADC 3 that can be used to drive axis clock." $ADC3_Outclk_Freq
    set_property cell_location "$r,8" $ADC3_Outclk_Freq
    if {$deviceType > 1} {
      # ------------- Row 1 for simple mode clocking ------------------- #
      set ADC3_Sampling_RateSimple [ipgui::add_dynamic_text $IPINST -name ADC3_Sampling_RateSimple -parent $clockingTable -tclproc Label_ADC3_Sampling_Rate]
      set_property cell_location "$r,9" $ADC3_Sampling_RateSimple
      set ADC3_FsMax_TextSimple [ipgui::add_dynamic_text $IPINST -name ADC3_FsMax_TextSimple -parent $clockingTable -tclproc Label_ADC3_Fs_Max_SetText]
      set_property cell_location "$r,10" $ADC3_FsMax_TextSimple
      set ADC3_PLL_EnableSimple [ipgui::add_dynamic_text $IPINST -name ADC3_PLL_EnableSimple -parent $clockingTable -tclproc Label_ADC3_PLL_SetText]
      set_property cell_location "$r,11" $ADC3_PLL_EnableSimple
      set ADC3_Refclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name ADC3_Refclk_FreqSimple -parent $clockingTable -tclproc Label_ADC3_Refclk_Freq]
      set_property cell_location "$r,12" $ADC3_Refclk_FreqSimple
      set ADC3_Pll_RefclkSimple [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name ADC3_Pll_RefclkSimple  -tclproc pllRefClk3]
      set_property cell_location "$r,13" $ADC3_Pll_RefclkSimple
      set ADC3_Refclk_DivSimple [ipgui::add_dynamic_text $IPINST -name ADC3_Refclk_DivSimple -parent $clockingTable -tclproc Label_ADC3_Refclk_Div]
      set_property cell_location "$r,14" $ADC3_Refclk_DivSimple
      set ADC3_Fabric_FreqSimple [ipgui::add_dynamic_text $IPINST -name ADC3_Fabric_FreqSimple -parent $clockingTable -tclproc Label_ADC3_Fabric_Freq]    
      set_property cell_location "$r,15" $ADC3_Fabric_FreqSimple
      set ADC3_Outclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name ADC3_Outclk_FreqSimple -parent $clockingTable -tclproc Label_ADC3_Outclk_Freq]
      set_property cell_location "$r,16" $ADC3_Outclk_FreqSimple
    }
    if {$deviceType > 1} {
      set ADC3_Clock_Source [ipgui::add_param $IPINST -parent $clockingTable -name ADC3_Clock_Source -widget comboBox]
      set_property cell_location "$r,17" $ADC3_Clock_Source
      set_property tooltip "ADC3 Clock Source." $ADC3_Clock_Source
      set ADC3_Clock_Dist [ipgui::add_param $IPINST -parent $clockingTable -name ADC3_Clock_Dist -widget comboBox]
      set_property cell_location "$r,18" $ADC3_Clock_Dist
    }
    incr r
  }
  incr r

  # ------------- Row 6 -------------------
  set DAC228Cell [ipgui::add_dynamic_text $IPINST -name DAC228Cell -parent $clockingTable -tclproc Label_DAC0_Tile_SetText]
  set_property cell_location "$r,0" $DAC228Cell
  set DAC0_Sampling_Rate [ ipgui::add_param  $IPINST  -parent $clockingTable  -name DAC0_Sampling_Rate]
  set_property show_range false [ipgui::get_guiparamspec DAC0_Sampling_Rate -of $IPINST]
  set_property cell_location "$r,1" $DAC0_Sampling_Rate
  set DAC0_FsMax_Text [ipgui::add_dynamic_text $IPINST -name DAC0_FsMax_Text -parent $clockingTable -tclproc Label_DAC0_Fs_Max_SetText]
  set_property cell_location "$r,2" $DAC0_FsMax_Text
  set DAC0_PLL_Enable [ipgui::add_param $IPINST -parent $clockingTable -name DAC0_PLL_Enable]
  set_property tooltip "To enable configuration at least one converter on the tile must be enabled" $DAC0_PLL_Enable
  set_property cell_location "$r,3" $DAC0_PLL_Enable
  set DAC0_Refclk_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name DAC0_Refclk_Freq  -widget comboBox]
  set_property tooltip "Select Tile input clock frequency. This clock is used to drive the converters directly or via the PLL depending on the configuration. Available rates are determined based on the target sampling rate" $DAC0_Refclk_Freq
  set_property cell_location "$r,4" $DAC0_Refclk_Freq
  set DAC0_Pll_Refclk [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name DAC0_Pll_Refclk  -tclproc dacpllRefClk0]
  set_property cell_location "$r,5" $DAC0_Pll_Refclk
  set DAC0_Refclk_Div [ ipgui::add_param  $IPINST  -parent $clockingTable -name DAC0_Refclk_Div -widget comboBox]
  set_property tooltip "Internal PLL reference clock divider value. This option should not be changed unless instructed to. Modifying this value may impact PLL performance" $DAC0_Refclk_Div
  set_property cell_location "$r,6" $DAC0_Refclk_Div
  set DAC0_Fabric_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name DAC0_Fabric_Freq]
  set_property tooltip "Required clock frequency to drive axis data" $DAC0_Fabric_Freq
  set_property cell_location "$r,7" $DAC0_Fabric_Freq
  set DAC0_Outclk_Freq [ ipgui::add_param  $IPINST -parent $clockingTable  -name DAC0_Outclk_Freq -widget comboBox]
  set_property tooltip "Optional output clock from DAC 0 that can be used to drive axis clock." $DAC0_Outclk_Freq
  set_property cell_location "$r,8" $DAC0_Outclk_Freq
  if {$deviceType > 1} {
    # ------------- Row 6 for simple mode clocking ------------------- #
    set DAC0_Sampling_RateSimple [ipgui::add_dynamic_text $IPINST -name DAC0_Sampling_RateSimple -parent $clockingTable -tclproc Label_DAC0_Sampling_Rate]
    set_property cell_location "$r,9" $DAC0_Sampling_RateSimple
    set DAC0_FsMax_TextSimple [ipgui::add_dynamic_text $IPINST -name DAC0_FsMax_TextSimple -parent $clockingTable -tclproc Label_DAC0_Fs_Max_SetText]
    set_property cell_location "$r,10" $DAC0_FsMax_TextSimple
    set DAC0_PLL_EnableSimple [ipgui::add_dynamic_text $IPINST -name DAC0_PLL_EnableSimple -parent $clockingTable -tclproc Label_DAC0_PLL_SetText]
    set_property cell_location "$r,11" $DAC0_PLL_EnableSimple
    set DAC0_Refclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name DAC0_Refclk_FreqSimple -parent $clockingTable -tclproc Label_DAC0_Refclk_Freq]
    set_property cell_location "$r,12" $DAC0_Refclk_FreqSimple
    set DAC0_Pll_RefclkSimple [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name DAC0_Pll_RefclkSimple  -tclproc dacpllRefClk0]
    set_property cell_location "$r,13" $DAC0_Pll_RefclkSimple
    set DAC0_Refclk_DivSimple [ipgui::add_dynamic_text $IPINST -name DAC0_Refclk_DivSimple -parent $clockingTable -tclproc Label_DAC0_Refclk_Div]
    set_property cell_location "$r,14" $DAC0_Refclk_DivSimple
    set DAC0_Fabric_FreqSimple [ipgui::add_dynamic_text $IPINST -name DAC0_Fabric_FreqSimple -parent $clockingTable -tclproc Label_DAC0_Fabric_Freq]    
    set_property cell_location "$r,15" $DAC0_Fabric_FreqSimple
    set DAC0_Outclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name DAC0_Outclk_FreqSimple -parent $clockingTable -tclproc Label_DAC0_Outclk_Freq]
    set_property cell_location "$r,16" $DAC0_Outclk_FreqSimple
  }
  if {$deviceType > 1} {
    set DAC0_Clock_Source [ipgui::add_param $IPINST -parent $clockingTable -name DAC0_Clock_Source -widget comboBox]
    set_property cell_location "$r,17" $DAC0_Clock_Source
    set_property tooltip "DAC0 Clock Source." $DAC0_Clock_Source
    set DAC0_Clock_Dist [ipgui::add_param $IPINST -parent $clockingTable -name DAC0_Clock_Dist -widget comboBox]
    set_property cell_location "$r,18" $DAC0_Clock_Dist
  }
  incr r

  # ------------- Row 7 -------------------
  set DAC229Cell [ipgui::add_dynamic_text $IPINST -name DAC229Cell -parent $clockingTable -tclproc Label_DAC1_Tile_SetText]
  set_property cell_location "$r,0" $DAC229Cell
  set DAC1_Sampling_Rate [ ipgui::add_param  $IPINST  -parent $clockingTable  -name DAC1_Sampling_Rate]
  set_property show_range false [ipgui::get_guiparamspec DAC1_Sampling_Rate -of $IPINST]
  set_property cell_location "$r,1" $DAC1_Sampling_Rate
  set DAC1_FsMax_Text [ipgui::add_dynamic_text $IPINST -name DAC1_FsMax_Text -parent $clockingTable -tclproc Label_DAC1_Fs_Max_SetText]
  set_property cell_location "$r,2" $DAC1_FsMax_Text
  set DAC1_PLL_Enable [ipgui::add_param $IPINST -parent $clockingTable -name DAC1_PLL_Enable]
  set_property tooltip "To enable configuration at least one converter on the tile must be enabled" $DAC1_PLL_Enable
  set_property cell_location "$r,3" $DAC1_PLL_Enable
  set DAC1_Refclk_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name DAC1_Refclk_Freq  -widget comboBox]
  set_property tooltip "Select Tile input clock frequency. This clock is used to drive the converters directly or via the PLL depending on the configuration. Available rates are determined based on the target sampling rate" $DAC1_Refclk_Freq
  set_property cell_location "$r,4" $DAC1_Refclk_Freq
  set DAC1_Pll_Refclk [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name DAC1_Pll_Refclk  -tclproc dacpllRefClk1]
  set_property cell_location "$r,5" $DAC1_Pll_Refclk
  set DAC1_Refclk_Div [ ipgui::add_param  $IPINST  -parent $clockingTable -name DAC1_Refclk_Div -widget comboBox]
  set_property tooltip "Internal PLL reference clock divider value. This option should not be changed unless instructed to. Modifying this value may impact PLL performance" $DAC1_Refclk_Div
  set_property cell_location "$r,6" $DAC1_Refclk_Div
  set DAC1_Fabric_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name DAC1_Fabric_Freq]
  set_property tooltip "Required clock frequency to drive axis data" $DAC1_Fabric_Freq
  set_property cell_location "$r,7" $DAC1_Fabric_Freq
  set DAC1_Outclk_Freq [ ipgui::add_param  $IPINST -parent $clockingTable  -name DAC1_Outclk_Freq -widget comboBox]
  set_property tooltip "Optional output clock from DAC 1 that can be used to drive axis clock." $DAC1_Outclk_Freq
  set_property cell_location "$r,8" $DAC1_Outclk_Freq
  if {$deviceType > 1} {
    # ------------- Row 7 for simple mode clocking ------------------- #
    set DAC1_Sampling_RateSimple [ipgui::add_dynamic_text $IPINST -name DAC1_Sampling_RateSimple -parent $clockingTable -tclproc Label_DAC1_Sampling_Rate]
    set_property cell_location "$r,9" $DAC1_Sampling_RateSimple
    set DAC1_FsMax_TextSimple [ipgui::add_dynamic_text $IPINST -name DAC1_FsMax_TextSimple -parent $clockingTable -tclproc Label_DAC1_Fs_Max_SetText]
    set_property cell_location "$r,10" $DAC1_FsMax_TextSimple
    set DAC1_PLL_EnableSimple [ipgui::add_dynamic_text $IPINST -name DAC1_PLL_EnableSimple -parent $clockingTable -tclproc Label_DAC1_PLL_SetText]
    set_property cell_location "$r,11" $DAC1_PLL_EnableSimple
    set DAC1_Refclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name DAC1_Refclk_FreqSimple -parent $clockingTable -tclproc Label_DAC1_Refclk_Freq]
    set_property cell_location "$r,12" $DAC1_Refclk_FreqSimple
    set DAC1_Pll_RefclkSimple [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name DAC1_Pll_RefclkSimple  -tclproc dacpllRefClk1]
    set_property cell_location "$r,13" $DAC1_Pll_RefclkSimple
    set DAC1_Refclk_DivSimple [ipgui::add_dynamic_text $IPINST -name DAC1_Refclk_DivSimple -parent $clockingTable -tclproc Label_DAC1_Refclk_Div]
    set_property cell_location "$r,14" $DAC1_Refclk_DivSimple
    set DAC1_Fabric_FreqSimple [ipgui::add_dynamic_text $IPINST -name DAC1_Fabric_FreqSimple -parent $clockingTable -tclproc Label_DAC1_Fabric_Freq]    
    set_property cell_location "$r,15" $DAC1_Fabric_FreqSimple
    set DAC1_Outclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name DAC1_Outclk_FreqSimple -parent $clockingTable -tclproc Label_DAC1_Outclk_Freq]
    set_property cell_location "$r,16" $DAC1_Outclk_FreqSimple
  }
  if {$deviceType > 1} {
    set DAC1_Clock_Source [ipgui::add_param $IPINST -parent $clockingTable -name DAC1_Clock_Source -widget comboBox]
    set_property cell_location "$r,17" $DAC1_Clock_Source
    set_property tooltip "DAC1 Clock Source." $DAC1_Clock_Source
    set DAC1_Clock_Dist [ipgui::add_param $IPINST -parent $clockingTable -name DAC1_Clock_Dist -widget comboBox]
    set_property cell_location "$r,18" $DAC1_Clock_Dist
  }

  if {$num_of_dac == 4} {
    incr r
    # ------------- Row 8 -------------------
    set DAC230Cell [ipgui::add_dynamic_text $IPINST -name DAC230Cell -parent $clockingTable -tclproc Label_DAC2_Tile_SetText]
    set_property cell_location "$r,0" $DAC230Cell
    set DAC2_Sampling_Rate [ ipgui::add_param  $IPINST  -parent $clockingTable  -name DAC2_Sampling_Rate]
    set_property show_range false [ipgui::get_guiparamspec DAC2_Sampling_Rate -of $IPINST]
    set_property cell_location "$r,1" $DAC2_Sampling_Rate
    set DAC2_FsMax_Text [ipgui::add_dynamic_text $IPINST -name DAC2_FsMax_Text -parent $clockingTable -tclproc Label_DAC2_Fs_Max_SetText]
    set_property cell_location "$r,2" $DAC2_FsMax_Text
    set DAC2_PLL_Enable [ipgui::add_param $IPINST -parent $clockingTable -name DAC2_PLL_Enable]
    set_property tooltip "To enable configuration at least one converter on the tile must be enabled" $DAC2_PLL_Enable
    set_property cell_location "$r,3" $DAC2_PLL_Enable
    set DAC2_Refclk_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name DAC2_Refclk_Freq  -widget comboBox]
    set_property tooltip "Select Tile input clock frequency. This clock is used to drive the converters directly or via the PLL depending on the configuration. Available rates are determined based on the target sampling rate" $DAC2_Refclk_Freq
    set_property cell_location "$r,4" $DAC2_Refclk_Freq
    set DAC2_Pll_Refclk [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name DAC2_Pll_Refclk  -tclproc dacpllRefClk2]
    set_property cell_location "$r,5" $DAC2_Pll_Refclk
    set DAC2_Refclk_Div [ ipgui::add_param  $IPINST  -parent $clockingTable -name DAC2_Refclk_Div -widget comboBox]
    set_property tooltip "Internal PLL reference clock divider value. This option should not be changed unless instructed to. Modifying this value may impact PLL performance" $DAC2_Refclk_Div
    set_property cell_location "$r,6" $DAC2_Refclk_Div
    set DAC2_Fabric_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name DAC2_Fabric_Freq]
    set_property tooltip "Required clock frequency to drive axis data" $DAC2_Fabric_Freq
    set_property cell_location "$r,7" $DAC2_Fabric_Freq
    set DAC2_Outclk_Freq [ ipgui::add_param  $IPINST -parent $clockingTable  -name DAC2_Outclk_Freq -widget comboBox]
    set_property tooltip "Optional output clock from DAC 2 that can be used to drive axis clock." $DAC2_Outclk_Freq
    set_property cell_location "$r,8" $DAC2_Outclk_Freq
    if {$deviceType > 1} {
      # ------------- Row 8 for simple mode clocking ------------------- #
      set DAC2_Sampling_RateSimple [ipgui::add_dynamic_text $IPINST -name DAC2_Sampling_RateSimple -parent $clockingTable -tclproc Label_DAC2_Sampling_Rate]
      set_property cell_location "$r,9" $DAC2_Sampling_RateSimple
      set DAC2_FsMax_TextSimple [ipgui::add_dynamic_text $IPINST -name DAC2_FsMax_TextSimple -parent $clockingTable -tclproc Label_DAC2_Fs_Max_SetText]
      set_property cell_location "$r,10" $DAC2_FsMax_TextSimple
      set DAC2_PLL_EnableSimple [ipgui::add_dynamic_text $IPINST -name DAC2_PLL_EnableSimple -parent $clockingTable -tclproc Label_DAC2_PLL_SetText]
      set_property cell_location "$r,11" $DAC2_PLL_EnableSimple
      set DAC2_Refclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name DAC2_Refclk_FreqSimple -parent $clockingTable -tclproc Label_DAC2_Refclk_Freq]
      set_property cell_location "$r,12" $DAC2_Refclk_FreqSimple
      set DAC2_Pll_RefclkSimple [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name DAC2_Pll_RefclkSimple  -tclproc dacpllRefClk2]
      set_property cell_location "$r,13" $DAC2_Pll_RefclkSimple
      set DAC2_Refclk_DivSimple [ipgui::add_dynamic_text $IPINST -name DAC2_Refclk_DivSimple -parent $clockingTable -tclproc Label_DAC2_Refclk_Div]
      set_property cell_location "$r,14" $DAC2_Refclk_DivSimple
      set DAC2_Fabric_FreqSimple [ipgui::add_dynamic_text $IPINST -name DAC2_Fabric_FreqSimple -parent $clockingTable -tclproc Label_DAC2_Fabric_Freq]    
      set_property cell_location "$r,15" $DAC2_Fabric_FreqSimple
      set DAC2_Outclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name DAC2_Outclk_FreqSimple -parent $clockingTable -tclproc Label_DAC2_Outclk_Freq]
      set_property cell_location "$r,16" $DAC2_Outclk_FreqSimple
    }
    if {$deviceType > 1} {
      set DAC2_Clock_Source [ipgui::add_param $IPINST -parent $clockingTable -name DAC2_Clock_Source -widget comboBox]
      set_property cell_location "$r,17" $DAC2_Clock_Source
      set_property tooltip "DAC2 Clock Source." $DAC2_Clock_Source
      set DAC2_Clock_Dist [ipgui::add_param $IPINST -parent $clockingTable -name DAC2_Clock_Dist -widget comboBox]
      set_property cell_location "$r,18" $DAC2_Clock_Dist
    }
    incr r

    # ------------- Row 9 -------------------
    set DAC231Cell [ipgui::add_dynamic_text $IPINST -name DAC231Cell -parent $clockingTable -tclproc Label_DAC3_Tile_SetText]
    set_property cell_location "$r,0" $DAC231Cell
    set DAC3_Sampling_Rate [ ipgui::add_param  $IPINST  -parent $clockingTable  -name DAC3_Sampling_Rate]
    set_property show_range false [ipgui::get_guiparamspec DAC3_Sampling_Rate -of $IPINST]
    set_property cell_location "$r,1" $DAC3_Sampling_Rate
    set DAC3_FsMax_Text [ipgui::add_dynamic_text $IPINST -name DAC3_FsMax_Text -parent $clockingTable -tclproc Label_DAC3_Fs_Max_SetText]
    set_property cell_location "$r,2" $DAC3_FsMax_Text
    set DAC3_PLL_Enable [ipgui::add_param $IPINST -parent $clockingTable -name DAC3_PLL_Enable]
    set_property tooltip "To enable configuration at least one converter on the tile must be enabled" $DAC3_PLL_Enable
    set_property cell_location "$r,3" $DAC3_PLL_Enable
    set DAC3_Refclk_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name DAC3_Refclk_Freq  -widget comboBox]
    set_property tooltip "Select Tile input clock frequency. This clock is used to drive the converters directly or via the PLL depending on the configuration. Available rates are determined based on the target sampling rate" $DAC3_Refclk_Freq
    set_property cell_location "$r,4" $DAC3_Refclk_Freq
    set DAC3_Pll_Refclk [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name DAC3_Pll_Refclk  -tclproc dacpllRefClk3]
    set_property cell_location "$r,5" $DAC3_Pll_Refclk
    set DAC3_Refclk_Div [ ipgui::add_param  $IPINST  -parent $clockingTable -name DAC3_Refclk_Div -widget comboBox]
    set_property tooltip "Internal PLL reference clock divider value. This option should not be changed unless instructed to. Modifying this value may impact PLL performance" $DAC3_Refclk_Div
    set_property cell_location "$r,6" $DAC3_Refclk_Div
    set DAC3_Fabric_Freq [ ipgui::add_param  $IPINST  -parent $clockingTable  -name DAC3_Fabric_Freq]
    set_property tooltip "Required clock frequency to drive axis data" $DAC3_Fabric_Freq
    set_property cell_location "$r,7" $DAC3_Fabric_Freq
    set DAC3_Outclk_Freq [ ipgui::add_param  $IPINST -parent $clockingTable  -name DAC3_Outclk_Freq -widget comboBox]
    set_property tooltip "Optional output clock from DAC 3 that can be used to drive axis clock." $DAC3_Outclk_Freq
    set_property cell_location "$r,8" $DAC3_Outclk_Freq
    if {$deviceType > 1} {
      # ------------- Row 9 for simple mode clocking ------------------- #
      set DAC3_Sampling_RateSimple [ipgui::add_dynamic_text $IPINST -name DAC3_Sampling_RateSimple -parent $clockingTable -tclproc Label_DAC3_Sampling_Rate]
      set_property cell_location "$r,9" $DAC3_Sampling_RateSimple
      set DAC3_FsMax_TextSimple [ipgui::add_dynamic_text $IPINST -name DAC3_FsMax_TextSimple -parent $clockingTable -tclproc Label_DAC3_Fs_Max_SetText]
      set_property cell_location "$r,10" $DAC3_FsMax_TextSimple
      set DAC3_PLL_EnableSimple [ipgui::add_dynamic_text $IPINST -name DAC3_PLL_EnableSimple -parent $clockingTable -tclproc Label_DAC3_PLL_SetText]
      set_property cell_location "$r,11" $DAC3_PLL_EnableSimple
      set DAC3_Refclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name DAC3_Refclk_FreqSimple -parent $clockingTable -tclproc Label_DAC3_Refclk_Freq]
      set_property cell_location "$r,12" $DAC3_Refclk_FreqSimple
      set DAC3_Pll_RefclkSimple [ipgui::add_dynamic_text $IPINST -parent $clockingTable -name DAC3_Pll_RefclkSimple  -tclproc dacpllRefClk3]
      set_property cell_location "$r,13" $DAC3_Pll_RefclkSimple
      set DAC3_Refclk_DivSimple [ipgui::add_dynamic_text $IPINST -name DAC3_Refclk_DivSimple -parent $clockingTable -tclproc Label_DAC3_Refclk_Div]
      set_property cell_location "$r,14" $DAC3_Refclk_DivSimple
      set DAC3_Fabric_FreqSimple [ipgui::add_dynamic_text $IPINST -name DAC3_Fabric_FreqSimple -parent $clockingTable -tclproc Label_DAC3_Fabric_Freq]    
      set_property cell_location "$r,15" $DAC3_Fabric_FreqSimple
      set DAC3_Outclk_FreqSimple [ipgui::add_dynamic_text $IPINST -name DAC3_Outclk_FreqSimple -parent $clockingTable -tclproc Label_DAC3_Outclk_Freq]
      set_property cell_location "$r,16" $DAC3_Outclk_FreqSimple
    }
    if {$deviceType > 1} {
      set DAC3_Clock_Source [ipgui::add_param $IPINST -parent $clockingTable -name DAC3_Clock_Source -widget comboBox]
      set_property cell_location "$r,17" $DAC3_Clock_Source
      set_property tooltip "DAC3 Clock Source." $DAC3_Clock_Source
      set DAC3_Clock_Dist [ipgui::add_param $IPINST -parent $clockingTable -name DAC3_Clock_Dist -widget comboBox]
      set_property cell_location "$r,18" $DAC3_Clock_Dist
    }
  }
  
  set_property hidden_columns "9,10,11,12,13,14,15,16" [ ipgui::get_tablespec clockingTable -of $IPINST ]

  set additionalInfo [ipgui::add_panel $IPINST -parent $page4 -name additionalInfo -layout vertical]
  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name refclk0_warning  -tclproc refclk0_warning
  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name refclk1_warning  -tclproc refclk1_warning
  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name refclk2_warning  -tclproc refclk2_warning
  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name refclk3_warning  -tclproc refclk3_warning

  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name dacclksrc1_warning  -tclproc dacclksrc1_warning
  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name dacrefclk0_warning  -tclproc dacrefclk0_warning
  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name dacrefclk1_warning  -tclproc dacrefclk1_warning
  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name dacrefclk2_warning  -tclproc dacrefclk2_warning
  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name dacrefclk3_warning  -tclproc dacrefclk3_warning
  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name dacsamplerate0_warning  -tclproc dacsamplerate0_warning
  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name dacsamplerate1_warning  -tclproc dacsamplerate1_warning
  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name dacsamplerate2_warning  -tclproc dacsamplerate2_warning
  ipgui::add_dynamic_text $IPINST -parent $additionalInfo -name dacsamplerate3_warning  -tclproc dacsamplerate3_warning

  ########################################################################################################
  ############################### Start of Advanced Tab ##################################################
  ########################################################################################################
  set Advanced [ipgui::add_panel $IPINST -parent $page2 -name Advanced -layout vertical]

  set DetectionPanel [ipgui::add_panel $IPINST -parent $Advanced -name DetectionPanel -layout horizontal]
  set RF_Analyzer [ipgui::add_param $IPINST -parent $DetectionPanel -name RF_Analyzer -widget comboBox]
  set_property tooltip "Option Enables RF Analyzer" $RF_Analyzer
  set_property visible true [ ipgui::get_guiparamspec RF_Analyzer -of $IPINST ]

  set PL_Clock_Freq [ipgui::add_param $IPINST -parent $DetectionPanel -name PL_Clock_Freq]
  set_property tooltip "Input clock frequency to drive AXIS Clocks when Multi Tile Sync is enabled. Frequency must be a multiple of of all AXIS clock frequencies to enable the RF-Analyzer" $PL_Clock_Freq

  ipgui::add_row $IPINST -parent $DetectionPanel

  set Analog_Detection [ipgui::add_param $IPINST -parent $DetectionPanel -name Analog_Detection -widget comboBox]
  set_property tooltip "It is recommend that this option remain enabled unless otherwise instructed" $Analog_Detection
  set_property visible false [ ipgui::get_guiparamspec Analog_Detection -of $IPINST ]

  # Start ADC Advanced Group
  set adcAdv [ipgui::add_group $IPINST -parent $Advanced -name adcAdv -layout horizontal]
  set_property display_name "ADC" $adcAdv
  set leftAdvPanel [ipgui::add_panel $IPINST -parent $adcAdv -name leftAdvPanel]
  set rightAdvPanel [ipgui::add_panel $IPINST -parent $adcAdv -name rightAdvPanel]

  set ADC_Debug [ipgui::add_param $IPINST -parent $leftAdvPanel -name ADC_Debug]
  set_property visible false [ ipgui::get_guiparamspec ADC_Debug -of $IPINST ]
  set ADC_RTS [ipgui::add_param $IPINST -parent $leftAdvPanel -name ADC_RTS]
  set_property tooltip "Enable control of the fabric event input of the ADC" $ADC_RTS

  set ADC_NCO_RTS [ipgui::add_param $IPINST -parent $leftAdvPanel -name ADC_NCO_RTS]
  set ADC_CAL_RTS [ipgui::add_param $IPINST -parent $leftAdvPanel -name ADC_CAL_RTS]
#set_property visible false [ ipgui::get_guiparamspec ADC_CAL_RTS -of $IPINST ]
  if {$deviceType != 0 && $deviceType != 1} {
    set ADC_DSA_RTS [ipgui::add_param $IPINST -parent $leftAdvPanel -name ADC_DSA_RTS]
  }
  if {$deviceType < 2} {
    set ADC_MTS_Variable_Fabric_Width [ipgui::add_param $IPINST -parent $leftAdvPanel -name ADC_MTS_Variable_Fabric_Width]
    set_property tooltip "Select if using multi-tile sync and it is intended to vary the fabric width via the API" $ADC_MTS_Variable_Fabric_Width
  }

  set Calibration_Freeze [ipgui::add_param $IPINST -parent $rightAdvPanel -name Calibration_Freeze]
  set_property tooltip "Enable user control of calibration. Allows the user to disable the background calibration." $Calibration_Freeze
#set_property visible false [ ipgui::get_guiparamspec Calibration_Freeze -of $IPINST ]

  set Auto_Calibration_Freeze [ipgui::add_param $IPINST -parent $rightAdvPanel -name Auto_Calibration_Freeze]
  set_property tooltip "Enabling will auto-freeze calibration when signal is over_range, but interrupt handing must be used in the application to clear the interrupt and allow calibration to resume." $Auto_Calibration_Freeze

  set Buildin_Calibration_Freeze [ipgui::add_param $IPINST -parent $rightAdvPanel -name Buildin_Calibration_Freeze]
  set_property tooltip "Enabling build-in auto-freeze calibration" $Buildin_Calibration_Freeze

  set Buildin_Calibration_db [ipgui::add_param $IPINST -parent $rightAdvPanel -name Buildin_Calibration_db]
  set_property tooltip "Signal threshold of built-in auto-freeze calibration" $Buildin_Calibration_db

  set Buildin_Calibration_Duration [ipgui::add_param $IPINST -parent $rightAdvPanel -name Buildin_Calibration_Duration]
  set_property tooltip "time threshold of built-in auto-freeze calibration" $Buildin_Calibration_Duration

  set Cal_time_Panel [ipgui::add_panel $IPINST -parent $rightAdvPanel -name Cal_time_Panel]
  set Calibration_Time [ipgui::add_param $IPINST -parent $Cal_time_Panel -name Calibration_Time]
  set_property visible false [ ipgui::get_guiparamspec Calibration_Time -of $IPINST ]
  set_property show_range false [ipgui::get_guiparamspec Calibration_Time -of $IPINST]
  set_property tooltip "Calibration Startup Time. This is for debug purposes only and should not be modified." $Calibration_Time

  # Start DAC Advanced Group
  set dacAdv [ipgui::add_group $IPINST -parent $Advanced -name dacAdv -layout horizontal]
  set_property display_name "DAC" $dacAdv
  set dacLeftAdvPanel [ipgui::add_panel $IPINST -parent $dacAdv -name dacLeftAdvPanel]
  set dacRightAdvPanel [ipgui::add_panel $IPINST -parent $dacAdv -name dacRightAdvPanel]

  set DAC_Debug [ipgui::add_param $IPINST -parent $dacLeftAdvPanel -name DAC_Debug]
  set_property visible false [ ipgui::get_guiparamspec DAC_Debug -of $IPINST ]
  set DAC_RTS [ipgui::add_param $IPINST -parent $dacLeftAdvPanel -name DAC_RTS]
  set_property tooltip "Enable control of the fabric event and fast shutdown inputs of the DAC" $DAC_RTS

  set DAC_NCO_RTS [ipgui::add_param $IPINST -parent $dacLeftAdvPanel -name DAC_NCO_RTS]
  if {$deviceType != 0 && $deviceType != 1} {
    set DAC_VOP_RTS [ipgui::add_param $IPINST -parent $dacLeftAdvPanel -name DAC_VOP_RTS]
  } 
  if {$deviceType < 2} {
    set DAC_MTS_Variable_Fabric_Width [ipgui::add_param $IPINST -parent $dacLeftAdvPanel -name DAC_MTS_Variable_Fabric_Width]
    set_property tooltip "Select if using multi-tile sync and it is intended to vary the fabric width via the API" $DAC_MTS_Variable_Fabric_Width
  }

  set CurrentPanel [ipgui::add_panel $IPINST -parent $dacRightAdvPanel -name CurrentPanel]
  set DAC_Output_Current [ipgui::add_param $IPINST -parent $CurrentPanel -name DAC_Output_Current -widget comboBox]
  set_property tooltip "Select required output current. 20mA mode - DAC_AVTT of 2.5V is required. 32mA mode - DAC_AVTT of 3.0V is required" $DAC_Output_Current
  
  if {$deviceType != 0 && $deviceType != 1} {
	  set DAC_VOP_Mode [ipgui::add_param $IPINST -parent $CurrentPanel -name DAC_VOP_Mode -widget comboBox]
	  set_property tooltip "Select required output power mode. OFF for Caher compatability mode. ON to enable Variable Output Power" $DAC_VOP_Mode
  }

  set Example_Design [ipgui::add_group $IPINST -parent $Advanced -name Example_Design -layout vertical]
  set_property display_name "Example Design" $Example_Design
  set Production_Multi_SLR  [ipgui::add_param $IPINST -parent $Example_Design -name Production_Multi_SLR]
  if {![regexp -nocase {VU9P} ${PROJECT_PARAM.DEVICE}]} {
	#for xcvu\d+p and other RFFPGAs
  	set_property visible false [ ipgui::get_groupspec Example_Design -of $IPINST ]
  	set_property visible false [ ipgui::get_guiparamspec Production_Multi_SLR  -of $IPINST ]
  } 

  ########################################################################################################
  ############################### Start of Summary Tab ###################################################
  ########################################################################################################

  set summaryPanel [ipgui::add_group $IPINST -parent $page4 -name summaryPanel -layout vertical]
  set_property display_name "PLL Summary Settings" $summaryPanel
  set totalRows [expr ($num_of_dac+$num_of_adc+2)]
  set pllTable [ipgui::add_table $IPINST -parent $summaryPanel -name "pllTable" -rows "${totalRows}" -columns "5"]
  set_property show_grid true $pllTable

  # ------------- Row 0 -------------------
  set r 0
  set tileLabel [ipgui::add_static_text  $IPINST -name tileLabel -parent  $pllTable -text "<b>Tile</b>"]
  set_property cell_location "$r,0" $tileLabel
  set vcoFreqLabel [ipgui::add_static_text $IPINST -name vcoFreqLabel -parent $pllTable -text "<b>Vco (MHz)</b>"]
  set_property cell_location "$r,1" $vcoFreqLabel
  set FbDivLabel [ipgui::add_static_text $IPINST -name FbDivLabel -parent $pllTable -text "<b>Fb Div</b>"]
  set_property cell_location "$r,2" $FbDivLabel
  set dividerLabel [ipgui::add_static_text $IPINST -name dividerLabel -parent $pllTable -text "<b>M</b>"]
  set_property cell_location "$r,3" $dividerLabel
  set rLabel [ipgui::add_static_text $IPINST -name rLabel -parent $pllTable -text "<b>R</b>"]
  set_property cell_location "$r,4" $rLabel
  incr r

  # ------------- Row 1 -------------------
  set ADC224Label [ipgui::add_static_text  $IPINST -name ADC224Label -parent  $pllTable -text "<b>ADC $adc0</b>"]
  set_property cell_location "$r,0" $ADC224Label
  set Label_ADC0_Vco_Freq [ipgui::add_dynamic_text $IPINST -name Label_ADC0_Vco_Freq -parent $pllTable -tclproc Label_ADC0_Vco_SetText]
  set_property cell_location "$r,1" $Label_ADC0_Vco_Freq
  set Label_ADC0_FbDiv [ipgui::add_dynamic_text $IPINST -name Label_ADC0_FbDiv -parent $pllTable -tclproc Label_ADC0_FbDiv_SetText]
  set_property cell_location "$r,2" $Label_ADC0_FbDiv
  set Label_ADC0_OutDiv [ipgui::add_dynamic_text $IPINST -name Label_ADC0_OutDiv -parent $pllTable -tclproc Label_ADC0_OutDiv_SetText]
  set_property cell_location "$r,3" $Label_ADC0_OutDiv
  set Label_ADC0_RefDiv [ipgui::add_dynamic_text $IPINST -name Label_ADC0_RefDiv -parent $pllTable -tclproc Label_ADC0_RefDiv_SetText]
  set_property cell_location "$r,4" $Label_ADC0_RefDiv
  incr r

  # ------------- Row 2 -------------------
  set ADC225Label [ipgui::add_static_text  $IPINST -name ADC225Label -parent  $pllTable -text "<b>ADC $adc1</b>"]
  set_property cell_location "$r,0" $ADC225Label
  set Label_ADC1_Vco_Freq [ipgui::add_dynamic_text $IPINST -name Label_ADC1_Vco_Freq -parent $pllTable -tclproc Label_ADC1_Vco_SetText]
  set_property cell_location "$r,1" $Label_ADC1_Vco_Freq
  set Label_ADC1_FbDiv [ipgui::add_dynamic_text $IPINST -name Label_ADC1_FbDiv -parent $pllTable -tclproc Label_ADC1_FbDiv_SetText]
  set_property cell_location "$r,2" $Label_ADC1_FbDiv
  set Label_ADC1_OutDiv [ipgui::add_dynamic_text $IPINST -name Label_ADC1_OutDiv -parent $pllTable -tclproc Label_ADC1_OutDiv_SetText]
  set_property cell_location "$r,3" $Label_ADC1_OutDiv
  set Label_ADC1_RefDiv [ipgui::add_dynamic_text $IPINST -name Label_ADC1_RefDiv -parent $pllTable -tclproc Label_ADC1_RefDiv_SetText]
  set_property cell_location "$r,4" $Label_ADC1_RefDiv
  incr r

  if {$num_of_adc > 2} {
    # ------------- Row 3 -------------------
    set ADC226Label [ipgui::add_static_text  $IPINST -name ADC226Label -parent  $pllTable -text "<b>ADC $adc2</b>"]
    set_property cell_location "$r,0" $ADC226Label
    set Label_ADC2_Vco_Freq [ipgui::add_dynamic_text $IPINST -name Label_ADC2_Vco_Freq -parent $pllTable -tclproc Label_ADC2_Vco_SetText]
    set_property cell_location "$r,1" $Label_ADC2_Vco_Freq
    set Label_ADC2_FbDiv [ipgui::add_dynamic_text $IPINST -name Label_ADC2_FbDiv -parent $pllTable -tclproc Label_ADC2_FbDiv_SetText]
    set_property cell_location "$r,2" $Label_ADC2_FbDiv
    set Label_ADC2_OutDiv [ipgui::add_dynamic_text $IPINST -name Label_ADC2_OutDiv -parent $pllTable -tclproc Label_ADC2_OutDiv_SetText]
    set_property cell_location "$r,3" $Label_ADC2_OutDiv
    set Label_ADC2_RefDiv [ipgui::add_dynamic_text $IPINST -name Label_ADC2_RefDiv -parent $pllTable -tclproc Label_ADC2_RefDiv_SetText]
    set_property cell_location "$r,4" $Label_ADC2_RefDiv
    incr r
  }
  if {$num_of_adc > 3} {
    # ------------- Row 4 -------------------
    set ADC227Label [ipgui::add_static_text  $IPINST -name ADC227Label -parent  $pllTable -text "<b>ADC $adc3</b>"]
    set_property cell_location "$r,0" $ADC227Label
    set Label_ADC3_Vco_Freq [ipgui::add_dynamic_text $IPINST -name Label_ADC3_Vco_Freq -parent $pllTable -tclproc Label_ADC3_Vco_SetText]
    set_property cell_location "$r,1" $Label_ADC3_Vco_Freq
    set Label_ADC3_FbDiv [ipgui::add_dynamic_text $IPINST -name Label_ADC3_FbDiv -parent $pllTable -tclproc Label_ADC3_FbDiv_SetText]
    set_property cell_location "$r,2" $Label_ADC3_FbDiv
    set Label_ADC3_OutDiv [ipgui::add_dynamic_text $IPINST -name Label_ADC3_OutDiv -parent $pllTable -tclproc Label_ADC3_OutDiv_SetText]
    set_property cell_location "$r,3" $Label_ADC3_OutDiv
    set Label_ADC3_RefDiv [ipgui::add_dynamic_text $IPINST -name Label_ADC3_RefDiv -parent $pllTable -tclproc Label_ADC3_RefDiv_SetText]
    set_property cell_location "$r,4" $Label_ADC3_RefDiv
    incr r
  }
  incr r

  # ------------- Row 6 -------------------
  
  set DAC228Label [ipgui::add_dynamic_text $IPINST -name DAC228Label -parent $pllTable -tclproc Label_DAC0_Tile_SetText]
  set_property cell_location "$r,0" $DAC228Label
  set Label_DAC0_Vco_Freq [ipgui::add_dynamic_text $IPINST -name Label_DAC0_Vco_Freq -parent $pllTable -tclproc Label_DAC0_Vco_SetText]
  set_property cell_location "$r,1" $Label_DAC0_Vco_Freq
  set Label_DAC0_FbDiv [ipgui::add_dynamic_text $IPINST -name Label_DAC0_FbDiv -parent $pllTable -tclproc Label_DAC0_FbDiv_SetText]
  set_property cell_location "$r,2" $Label_DAC0_FbDiv
  set Label_DAC0_OutDiv [ipgui::add_dynamic_text $IPINST -name Label_DAC0_OutDiv -parent $pllTable -tclproc Label_DAC0_OutDiv_SetText]
  set_property cell_location "$r,3" $Label_DAC0_OutDiv
  set Label_DAC0_RefDiv [ipgui::add_dynamic_text $IPINST -name Label_DAC0_RefDiv -parent $pllTable -tclproc Label_DAC0_RefDiv_SetText]
  set_property cell_location "$r,4" $Label_DAC0_RefDiv
  incr r

  # ------------- Row 7 -------------------
  set DAC229Label [ipgui::add_dynamic_text $IPINST -name DAC229Label -parent $pllTable -tclproc Label_DAC1_Tile_SetText]
  set_property cell_location "$r,0" $DAC229Label
  set Label_DAC1_Vco_Freq [ipgui::add_dynamic_text $IPINST -name Label_DAC1_Vco_Freq -parent $pllTable -tclproc Label_DAC1_Vco_SetText]
  set_property cell_location "$r,1" $Label_DAC1_Vco_Freq
  set Label_DAC1_FbDiv [ipgui::add_dynamic_text $IPINST -name Label_DAC1_FbDiv -parent $pllTable -tclproc Label_DAC1_FbDiv_SetText]
  set_property cell_location "$r,2" $Label_DAC1_FbDiv
  set Label_DAC1_OutDiv [ipgui::add_dynamic_text $IPINST -name Label_DAC1_OutDiv -parent $pllTable -tclproc Label_DAC1_OutDiv_SetText]
  set_property cell_location "$r,3" $Label_DAC1_OutDiv
  set Label_DAC1_RefDiv [ipgui::add_dynamic_text $IPINST -name Label_DAC1_RefDiv -parent $pllTable -tclproc Label_DAC1_RefDiv_SetText]
  set_property cell_location "$r,4" $Label_DAC1_RefDiv
  incr r

  if {$num_of_dac == 4} {
    # ------------- Row 8 -------------------
    set DAC230Label [ipgui::add_dynamic_text $IPINST -name DAC230Label -parent $pllTable -tclproc Label_DAC2_Tile_SetText]
    set_property cell_location "$r,0" $DAC230Label
    set Label_DAC2_Vco_Freq [ipgui::add_dynamic_text $IPINST -name Label_DAC2_Vco_Freq -parent $pllTable -tclproc Label_DAC2_Vco_SetText]
    set_property cell_location "$r,1" $Label_DAC2_Vco_Freq
    set Label_DAC2_FbDiv [ipgui::add_dynamic_text $IPINST -name Label_DAC2_FbDiv -parent $pllTable -tclproc Label_DAC2_FbDiv_SetText]
    set_property cell_location "$r,2" $Label_DAC2_FbDiv
    set Label_DAC2_OutDiv [ipgui::add_dynamic_text $IPINST -name Label_DAC2_OutDiv -parent $pllTable -tclproc Label_DAC2_OutDiv_SetText]
    set_property cell_location "$r,3" $Label_DAC2_OutDiv
    set Label_DAC2_RefDiv [ipgui::add_dynamic_text $IPINST -name Label_DAC2_RefDiv -parent $pllTable -tclproc Label_DAC2_RefDiv_SetText]
    set_property cell_location "$r,4" $Label_DAC2_RefDiv
    incr r

    # ------------- Row 9 -------------------
    set DAC231Label [ipgui::add_dynamic_text $IPINST -name DAC231Label -parent $pllTable -tclproc Label_DAC3_Tile_SetText]
    set_property cell_location "$r,0" $DAC231Label
    set Label_DAC3_Vco_Freq [ipgui::add_dynamic_text $IPINST -name Label_DAC3_Vco_Freq -parent $pllTable -tclproc Label_DAC3_Vco_SetText]
    set_property cell_location "$r,1" $Label_DAC3_Vco_Freq
    set Label_DAC3_FbDiv [ipgui::add_dynamic_text $IPINST -name Label_DAC3_FbDiv -parent $pllTable -tclproc Label_DAC3_FbDiv_SetText]
    set_property cell_location "$r,2" $Label_DAC3_FbDiv
    set Label_DAC3_OutDiv [ipgui::add_dynamic_text $IPINST -name Label_DAC3_OutDiv -parent $pllTable -tclproc Label_DAC3_OutDiv_SetText]
    set_property cell_location "$r,3" $Label_DAC3_OutDiv
    set Label_DAC3_RefDiv [ipgui::add_dynamic_text $IPINST -name Label_DAC3_RefDiv -parent $pllTable -tclproc Label_DAC3_RefDiv_SetText]
    set_property cell_location "$r,4" $Label_DAC3_RefDiv
  }

  # ****************************************************

  #if {[regexp -nocase -- {z.+43dr.*} $device] != 1} {
    set left_page [ipgui::add_page $IPINST -left -name "ADC Physical Resources" -layout vertical]
    set param [ipgui::add_custom_widget $IPINST -name "ADC_INFO1" -class_name "ADC Data Converter" -parent $left_page]

    set left_page [ipgui::add_page $IPINST -left -name "DAC Physical Resources" -layout vertical]
    set param [ipgui::add_custom_widget $IPINST -name "DAC_INFO1" -class_name "DAC Data Converter" -parent $left_page]
    
	set vvd_version [string range [version -short] 0 5]
	if {$vvd_version != 2019.1} {
      set left_page [ipgui::add_page $IPINST -left -name "Clocking Resources" -layout vertical]
      set param [ipgui::add_custom_widget $IPINST -name "CLOCKING_INFO1" -class_name "RF Data Converter Clocking" -parent $left_page]
	}
  #}
}

proc init_meta_params {IPINST} {
  ipgui::add_meta_param -ipinst $IPINST -name ADC_Num -type string

  ipgui::add_meta_param -ipinst $IPINST -name ADC_Tile_Num -type string
  ipgui::add_meta_param -ipinst $IPINST -name DAC_Tile_Num -type string
  ipgui::add_meta_param -ipinst $IPINST -name ADC_Tile_Start_Num -type string
  ipgui::add_meta_param -ipinst $IPINST -name DAC_Tile_Start_Num -type string

  ipgui::add_meta_param -ipinst $IPINST -name clkDist -type list
  ipgui::add_meta_param -ipinst $IPINST -name dac0_mode -type list
  ipgui::add_meta_param -ipinst $IPINST -name dac1_mode -type list
  ipgui::add_meta_param -ipinst $IPINST -name dac2_mode -type list
  ipgui::add_meta_param -ipinst $IPINST -name dac3_mode -type list
}

proc update_ADC_Num {PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}
  set is4G [get_is_4G $device]

  if {$is4G == 1} {
    return 2;
  } else {
    return 4;
  }
}

proc update_DAC_Num {PROJECT_PARAM.DEVICE} {
  return 4;
}

proc update_ADC_Tile_Num {IPINST PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}
  set num_of_adc [get_adc_tiles $device]
  return $num_of_adc;
}

proc update_DAC_Tile_Num {IPINST PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}
  set num_of_dac [get_dac_tiles $device]
  return $num_of_dac;
}

proc update_ADC_Tile_Start_Num {IPINST PROJECT_PARAM.DEVICE} {
  if {[regexp -nocase {VU4P.*} ${PROJECT_PARAM.DEVICE}]} {
    return 123;
  } elseif {[regexp -nocase {xcvu\d+p.*} ${PROJECT_PARAM.DEVICE}]} {
    return 124;
  } elseif {[regexp -nocase {xczu67dr_jfmzq52dr.*} ${PROJECT_PARAM.DEVICE}]} {
    return 226;
  } else {
    return 224;
  }
}

proc update_DAC_Tile_Start_Num {IPINST PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}
  set dac_start [get_dac_start $device]
  if {[regexp -nocase {VU4P.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 123
  } elseif {[regexp -nocase {xcvu\d+p.*} ${PROJECT_PARAM.DEVICE}]} {
    set adc_start 124
  } elseif {[regexp -nocase {xczu67dr_jfmzq52dr.*} ${PROJECT_PARAM.DEVICE}]} {
    return 226;
  } else {
    set adc_start 224
  }
  if {[regexp -nocase {xcvu2p_jfm9rf[12]+p.*} ${PROJECT_PARAM.DEVICE}]} {
    return 127;
  } else {
    return [expr {$adc_start + $dac_start}];
  }
}


proc update_gui_for_PARAM_VALUE.Converter_Setup {IPINST PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE} {
  set setup_type [get_property value ${PARAM_VALUE.Converter_Setup}]
  set ipType     [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set device ${PROJECT_PARAM.DEVICE}
  set num_of_dac [get_dac_tiles $device]
  set num_of_adc [get_adc_tiles $device]

  if {$setup_type == 0} {
    set_property visible true [ ipgui::get_panelspec SimplePanel -of $IPINST ]
    set_property visible false [ ipgui::get_panelspec ADC_panel -of $IPINST ]
    set_property visible false [ ipgui::get_panelspec DAC_panel -of $IPINST ]
    set_property visible true [ ipgui::get_panelspec SimpleADC_panel -of $IPINST ]
    set_property visible true [ ipgui::get_panelspec SimpleDAC_panel -of $IPINST ]
    if {$ipType < 2} {
      set_property visible false [ ipgui::get_pagespec page4 -of $IPINST ]
    } else {
      # For Fast user will set-up clocking for each Tile due to distribution
      set_property visible true [ ipgui::get_pagespec page4 -of $IPINST ]
      #set_property visible false [ ipgui::get_groupspec  mADC_PLLConfig -of $IPINST ]
      #set_property visible false [ ipgui::get_groupspec  mDAC_PLLConfig -of $IPINST ]
      set_property hidden_columns "1,2,3,4,5,6,7,8" [ ipgui::get_tablespec clockingTable -of $IPINST ]
    }
    if {$num_of_dac == 2} {
      set_property visible false [ ipgui::get_guiparamspec DAC230_En -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec DAC231_En -of $IPINST ]
    } elseif {$num_of_dac == 1} {
      #for xcvu\d+p and other RFFPGAs
      set_property visible false [ ipgui::get_guiparamspec DAC229_En -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec DAC230_En -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec DAC231_En -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec DAC230_En -of $IPINST ]
      set_property visible true [ ipgui::get_guiparamspec DAC231_En -of $IPINST ]
    }
    if {$num_of_adc == 2} {
      set_property visible false [ ipgui::get_guiparamspec ADC226_En -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec ADC227_En -of $IPINST ]
    } elseif {$num_of_adc == 3} {
      set_property visible true  [ ipgui::get_guiparamspec ADC226_En -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec ADC227_En -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC226_En -of $IPINST ]
      set_property visible true [ ipgui::get_guiparamspec ADC227_En -of $IPINST ]
    }
  } else {
    set_property visible false [ ipgui::get_panelspec  SimplePanel -of $IPINST ]
    set_property visible true [ ipgui::get_panelspec  ADC_panel -of $IPINST ]
    set_property visible true [ ipgui::get_panelspec  DAC_panel -of $IPINST ]
    set_property visible false [ ipgui::get_panelspec SimpleADC_panel -of $IPINST ]
    set_property visible false [ ipgui::get_panelspec SimpleDAC_panel -of $IPINST ]
    set_property visible true [ ipgui::get_pagespec page4 -of $IPINST ]
    if {$ipType > 1} {
      set_property hidden_columns "9,10,11,12,13,14,15,16" [ ipgui::get_tablespec clockingTable -of $IPINST ]
    }
  }
}

proc update_gui_for_PARAM_VALUE.ADDACONFIG {IPINST PARAM_VALUE.ADDACONFIG PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}
  set ADDACONFIG [get_property value ${PARAM_VALUE.ADDACONFIG}]
  if {[regexp -nocase {VU4P.*} $device] == 1 } {
  } elseif {[regexp -nocase -- {xcvu[39]+p.*} $device] == 1 } {
  	if {$ADDACONFIG == 1} {
    	set_property visible false [ ipgui::get_groupspec adc01_panel -of $IPINST ]
    	set_property visible false [ ipgui::get_groupspec adc03_panel -of $IPINST ]
    	set_property visible false [ ipgui::get_groupspec adc11_panel -of $IPINST ]
    	set_property visible false [ ipgui::get_groupspec adc13_panel -of $IPINST ]
  	} elseif {$ADDACONFIG == 0} {
    	set_property visible true [ ipgui::get_groupspec adc01_panel -of $IPINST ]
    	set_property visible true [ ipgui::get_groupspec adc03_panel -of $IPINST ]
    	set_property visible true [ ipgui::get_groupspec adc11_panel -of $IPINST ]
    	set_property visible true [ ipgui::get_groupspec adc13_panel -of $IPINST ]
  	}
  } else {
  }
}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type00 {IPINST PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase00 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq00 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase00 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq00 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq00 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq00 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode00 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode00 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type01 {IPINST PARAM_VALUE.ADC_Mixer_Type01 PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set sliceSum   [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum < 4} {
    set is4G 1
  } else {
    set is4G 0
  }
  if {$is4G == 0} {
    if {$mixer_type != 2} {
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase01 -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq01 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase01 -of $IPINST ]
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq01 -of $IPINST ]
    }

    if {$mixer_type != 1} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq01 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq01 -of $IPINST ]
    }

    if {$mixer_type == 3} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode01 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode01 -of $IPINST ]
    }
  }

}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type02 {IPINST PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase02 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq02 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase02 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq02 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq02 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq02 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode02 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode02 -of $IPINST ]
}

}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type03 {IPINST PARAM_VALUE.ADC_Mixer_Type03 PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set sliceSum   [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum < 4} {
    set is4G 1
  } else {
    set is4G 0
  }
  if {$is4G == 0} {
    if {$mixer_type != 2} {
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase03 -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq03 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase03 -of $IPINST ]
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq03 -of $IPINST ]
    }

    if {$mixer_type != 1} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq03 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq03 -of $IPINST ]
    }

    if {$mixer_type == 3} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode03 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode03 -of $IPINST ]
    }
  }
}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type10 {IPINST PARAM_VALUE.ADC_Mixer_Type10 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type10}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase10 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq10 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase10 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq10 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq10 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq10 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode10 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode10 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type11 {IPINST PARAM_VALUE.ADC_Mixer_Type11 PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC1_Slices} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type11}]
  set sliceSum   [get_property value ${MODELPARAM_VALUE.C_ADC1_Slices}]

  if {$sliceSum < 4} {
    set is4G 1
  } else {
    set is4G 0
  }
  if {$is4G == 0} {
    if {$mixer_type != 2} {
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase11 -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq11 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase11 -of $IPINST ]
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq11 -of $IPINST ]
    }

    if {$mixer_type != 1} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq11 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq11 -of $IPINST ]
    }

    if {$mixer_type == 3} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode11 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode11 -of $IPINST ]
    }
  }
}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type12 {IPINST PARAM_VALUE.ADC_Mixer_Type12 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type12}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase12 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq12 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase12 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq12 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq12 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq12 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode12 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode12 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type13 {IPINST PARAM_VALUE.ADC_Mixer_Type13 PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC1_Slices} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type13}]
  set sliceSum   [get_property value ${MODELPARAM_VALUE.C_ADC1_Slices}]

  if {$sliceSum < 4} {
    set is4G 1
  } else {
    set is4G 0
  }
  if {$is4G == 0} {
    if {$mixer_type != 2} {
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase13 -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq13 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase13 -of $IPINST ]
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq13 -of $IPINST ]
    }

    if {$mixer_type != 1} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq13 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq13 -of $IPINST ]
    }

    if {$mixer_type == 3} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode13 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode13 -of $IPINST ]
    }
  }
}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type20 {IPINST PARAM_VALUE.ADC_Mixer_Type20 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type20}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase20 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq20 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase20 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq20 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq20 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq20 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode20 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode20 -of $IPINST ]
  }

}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type21 {IPINST PARAM_VALUE.ADC_Mixer_Type21 PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC2_Slices} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type21}]
  set sliceSum   [get_property value ${MODELPARAM_VALUE.C_ADC2_Slices}]

  if {$sliceSum < 4} {
    set is4G 1
  } else {
    set is4G 0
  }
  if {$is4G == 0} {
    if {$mixer_type != 2} {
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase21 -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq21 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase21 -of $IPINST ]
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq21 -of $IPINST ]
    }

    if {$mixer_type != 1} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq21 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq21 -of $IPINST ]
    }

    if {$mixer_type == 3} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode21 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode21 -of $IPINST ]
    }
  }

}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type22 {IPINST PARAM_VALUE.ADC_Mixer_Type22 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type22}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase22 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq22 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase22 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq22 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq22 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq22 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode22 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode22 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type23 {IPINST PARAM_VALUE.ADC_Mixer_Type23 PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC2_Slices} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type23}]
  set sliceSum      [get_property value ${MODELPARAM_VALUE.C_ADC2_Slices}]

  if {$sliceSum < 4} {
    set is4G 1
  } else {
    set is4G 0
  }
  if {$is4G == 0} {
    if {$mixer_type != 2} {
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase23 -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq23 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase23 -of $IPINST ]
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq23 -of $IPINST ]
    }

    if {$mixer_type != 1} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq23 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq23 -of $IPINST ]
    }

    if {$mixer_type == 3} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode23 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode23 -of $IPINST ]
    }
  }

}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type30 {IPINST PARAM_VALUE.ADC_Mixer_Type30 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type30}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase30 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq30 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase30 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq30 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq30 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq30 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode30 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode30 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type31 {IPINST PARAM_VALUE.ADC_Mixer_Type31 PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC3_Slices} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type31}]
  set sliceSum   [get_property value ${MODELPARAM_VALUE.C_ADC3_Slices}]

  if {$sliceSum < 4} {
    set is4G 1
  } else {
    set is4G 0
  }
  if {$is4G == 0} {
    if {$mixer_type != 2} {
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase31 -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq31 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase31 -of $IPINST ]
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq31 -of $IPINST ]
    }

    if {$mixer_type != 1} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq31 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq31 -of $IPINST ]
    }

    if {$mixer_type == 3} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode31 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode31 -of $IPINST ]
    }
  }

}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type32 {IPINST PARAM_VALUE.ADC_Mixer_Type32 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type32}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase32 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq32 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase32 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq32 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq32 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq32 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode32 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode32 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.ADC_Mixer_Type33 {IPINST PARAM_VALUE.ADC_Mixer_Type33 PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC3_Slices} {
  set mixer_type [get_property value ${PARAM_VALUE.ADC_Mixer_Type33}]
  set sliceSum   [get_property value ${MODELPARAM_VALUE.C_ADC3_Slices}]

  if {$sliceSum < 4} {
    set is4G 1
  } else {
    set is4G 0
  }
  if {$is4G == 0} {
    if {$mixer_type != 2} {
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Phase33 -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec ADC_NCO_Freq33 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Phase33 -of $IPINST ]
      set_property visible true [ ipgui::get_guiparamspec ADC_NCO_Freq33 -of $IPINST ]
    }

    if {$mixer_type != 1} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq33 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Coarse_Mixer_Freq33 -of $IPINST ]
    }

    if {$mixer_type == 3} {
      set_property visible false [ ipgui::get_guiparamspec ADC_Mixer_Mode33 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec ADC_Mixer_Mode33 -of $IPINST ]
    }
  }
}

proc update_gui_for_PARAM_VALUE.mADC_Mixer_Type00 {IPINST PARAM_VALUE.mADC_Mixer_Type00 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.mADC_Mixer_Type00}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec mADC_NCO_Phase00 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec mADC_NCO_Freq00 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mADC_NCO_Phase00 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec mADC_NCO_Freq00 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec mADC_Coarse_Mixer_Freq00 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mADC_Coarse_Mixer_Freq00 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec mADC_Mixer_Mode00 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mADC_Mixer_Mode00 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.mADC_Mixer_Type01 {IPINST PARAM_VALUE.mADC_Mixer_Type01 PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer_type [get_property value ${PARAM_VALUE.mADC_Mixer_Type01}]
  set sliceSum   [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum < 4} {
    set is4G 1
  } else {
    set is4G 0
  }
  if {$is4G == 0} {
    if {$mixer_type != 2} {
      set_property visible false [ ipgui::get_guiparamspec mADC_NCO_Phase01 -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec mADC_NCO_Freq01 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec mADC_NCO_Phase01 -of $IPINST ]
      set_property visible true [ ipgui::get_guiparamspec mADC_NCO_Freq01 -of $IPINST ]
    }

    if {$mixer_type != 1} {
      set_property visible false [ ipgui::get_guiparamspec mADC_Coarse_Mixer_Freq01 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec mADC_Coarse_Mixer_Freq01 -of $IPINST ]
    }

    if {$mixer_type == 3} {
      set_property visible false [ ipgui::get_guiparamspec mADC_Mixer_Mode01 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec mADC_Mixer_Mode01 -of $IPINST ]
    }
  }
}

proc update_gui_for_PARAM_VALUE.mADC_Mixer_Type02 {IPINST PARAM_VALUE.mADC_Mixer_Type02 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.mADC_Mixer_Type02}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec mADC_NCO_Phase02 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec mADC_NCO_Freq02 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mADC_NCO_Phase02 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec mADC_NCO_Freq02 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec mADC_Coarse_Mixer_Freq02 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mADC_Coarse_Mixer_Freq02 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec mADC_Mixer_Mode02 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mADC_Mixer_Mode02 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.mADC_Mixer_Type03 {IPINST PARAM_VALUE.mADC_Mixer_Type03 PROJECT_PARAM.DEVICE PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_ADC0_Slices} {
  set mixer_type [get_property value ${PARAM_VALUE.mADC_Mixer_Type03}]
  set sliceSum   [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]

  if {$sliceSum < 4} {
    set is4G 1
  } else {
    set is4G 0
  }
  if {$is4G == 0} {
    if {$mixer_type != 2} {
      set_property visible false [ ipgui::get_guiparamspec mADC_NCO_Phase03 -of $IPINST ]
      set_property visible false [ ipgui::get_guiparamspec mADC_NCO_Freq03 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec mADC_NCO_Phase03 -of $IPINST ]
      set_property visible true [ ipgui::get_guiparamspec mADC_NCO_Freq03 -of $IPINST ]
    }

    if {$mixer_type != 1} {
      set_property visible false [ ipgui::get_guiparamspec mADC_Coarse_Mixer_Freq03 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec mADC_Coarse_Mixer_Freq03 -of $IPINST ]
    }

    if {$mixer_type == 3} {
      set_property visible false [ ipgui::get_guiparamspec mADC_Mixer_Mode03 -of $IPINST ]
    } else {
      set_property visible true [ ipgui::get_guiparamspec mADC_Mixer_Mode03 -of $IPINST ]
    }
  }

}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type00 {IPINST PARAM_VALUE.DAC_Mixer_Type00 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type00}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase00 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq00 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase00 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq00 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq00 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq00 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode00 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode00 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type01 {IPINST PARAM_VALUE.DAC_Mixer_Type01 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type01}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase01 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq01 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase01 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq01 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq01 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq01 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode01 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode01 -of $IPINST ]
}
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type02 {IPINST PARAM_VALUE.DAC_Mixer_Type02 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type02}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase02 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq02 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase02 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq02 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq02 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq02 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode02 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode02 -of $IPINST ]
}
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type03 {IPINST PARAM_VALUE.DAC_Mixer_Type03 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type03}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase03 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq03 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase03 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq03 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq03 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq03 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode03 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode03 -of $IPINST ]
}
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type10 {IPINST PARAM_VALUE.DAC_Mixer_Type10 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type10}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase10 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq10 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase10 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq10 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq10 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq10 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode10 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode10 -of $IPINST ]
}

}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type11 {IPINST PARAM_VALUE.DAC_Mixer_Type11 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type11}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase11 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq11 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase11 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq11 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq11 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq11 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode11 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode11 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type12 {IPINST PARAM_VALUE.DAC_Mixer_Type12 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type12}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase12 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq12 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase12 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq12 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq12 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq12 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode12 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode12 -of $IPINST ]
}
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type13 {IPINST PARAM_VALUE.DAC_Mixer_Type13 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type13}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase13 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq13 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase13 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq13 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq13 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq13 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode13 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode13 -of $IPINST ]
}
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type20 {IPINST PARAM_VALUE.DAC_Mixer_Type20 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type20}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase20 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq20 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase20 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq20 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq20 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq20 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode20 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode20 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type21 {IPINST PARAM_VALUE.DAC_Mixer_Type21 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type21}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase21 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq21 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase21 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq21 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq21 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq21 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode21 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode21 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type22 {IPINST PARAM_VALUE.DAC_Mixer_Type22 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type22}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase22 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq22 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase22 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq22 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq22 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq22 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode22 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode22 -of $IPINST ]
}
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type23 {IPINST PARAM_VALUE.DAC_Mixer_Type23 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type23}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase23 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq23 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase23 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq23 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq23 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq23 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode23 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode23 -of $IPINST ]
}
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type30 {IPINST PARAM_VALUE.DAC_Mixer_Type30 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type30}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase30 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq30 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase30 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq30 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq30 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq30 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode30 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode30 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type31 {IPINST PARAM_VALUE.DAC_Mixer_Type31 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type31}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase31 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq31 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase31 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq31 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq31 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq31 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode31 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode31 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type32 {IPINST PARAM_VALUE.DAC_Mixer_Type32 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type32}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase32 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq32 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase32 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq32 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq32 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq32 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode32 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode32 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.DAC_Mixer_Type33 {IPINST PARAM_VALUE.DAC_Mixer_Type33 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.DAC_Mixer_Type33}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Phase33 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec DAC_NCO_Freq33 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Phase33 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec DAC_NCO_Freq33 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq33 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Coarse_Mixer_Freq33 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec DAC_Mixer_Mode33 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec DAC_Mixer_Mode33 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.mDAC_Mixer_Type00 {IPINST PARAM_VALUE.mDAC_Mixer_Type00 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.mDAC_Mixer_Type00}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec mDAC_NCO_Phase00 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec mDAC_NCO_Freq00 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mDAC_NCO_Phase00 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec mDAC_NCO_Freq00 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec mDAC_Coarse_Mixer_Freq00 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mDAC_Coarse_Mixer_Freq00 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec mDAC_Mixer_Mode00 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mDAC_Mixer_Mode00 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.mDAC_Mixer_Type01 {IPINST PARAM_VALUE.mDAC_Mixer_Type01 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.mDAC_Mixer_Type01}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec mDAC_NCO_Phase01 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec mDAC_NCO_Freq01 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mDAC_NCO_Phase01 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec mDAC_NCO_Freq01 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec mDAC_Coarse_Mixer_Freq01 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mDAC_Coarse_Mixer_Freq01 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec mDAC_Mixer_Mode01 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mDAC_Mixer_Mode01 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.mDAC_Mixer_Type02 {IPINST PARAM_VALUE.mDAC_Mixer_Type02 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.mDAC_Mixer_Type02}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec mDAC_NCO_Phase02 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec mDAC_NCO_Freq02 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mDAC_NCO_Phase02 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec mDAC_NCO_Freq02 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec mDAC_Coarse_Mixer_Freq02 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mDAC_Coarse_Mixer_Freq02 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec mDAC_Mixer_Mode02 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mDAC_Mixer_Mode02 -of $IPINST ]
  }
}

proc update_gui_for_PARAM_VALUE.mDAC_Mixer_Type03 {IPINST PARAM_VALUE.mDAC_Mixer_Type03 PARAM_VALUE.Converter_Setup} {
  set mixer_type [get_property value ${PARAM_VALUE.mDAC_Mixer_Type03}]

  if {$mixer_type != 2} {
    set_property visible false [ ipgui::get_guiparamspec mDAC_NCO_Phase03 -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec mDAC_NCO_Freq03 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mDAC_NCO_Phase03 -of $IPINST ]
    set_property visible true [ ipgui::get_guiparamspec mDAC_NCO_Freq03 -of $IPINST ]
  }

  if {$mixer_type != 1} {
    set_property visible false [ ipgui::get_guiparamspec mDAC_Coarse_Mixer_Freq03 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mDAC_Coarse_Mixer_Freq03 -of $IPINST ]
  }

  if {$mixer_type == 3} {
    set_property visible false [ ipgui::get_guiparamspec mDAC_Mixer_Mode03 -of $IPINST ]
  } else {
    set_property visible true [ ipgui::get_guiparamspec mDAC_Mixer_Mode03 -of $IPINST ]
  }
}

proc update_PARAM_VALUE.Axiclk_Freq {PARAM_VALUE.RF_Analyzer PARAM_VALUE.Axiclk_Freq} {
  set rf_analyzer_en [get_property value ${PARAM_VALUE.RF_Analyzer}]

  if {$rf_analyzer_en == 1} {
    set_property value 50.0 ${PARAM_VALUE.Axiclk_Freq}
  }
}

proc update_MODELPARAM_VALUE.C_Axiclk_Freq {PARAM_VALUE.Axiclk_Freq MODELPARAM_VALUE.C_Axiclk_Freq} {
  set val [get_property value ${PARAM_VALUE.Axiclk_Freq}]
  set_property value $val ${MODELPARAM_VALUE.C_Axiclk_Freq}
}

proc update_PARAM_VALUE.Sysref_Source {PARAM_VALUE.Sysref_Source} {
  set sysref_source [get_property value ${PARAM_VALUE.Sysref_Source}]

  set_property enabled false ${PARAM_VALUE.Sysref_Source}
  set_property range 1 ${PARAM_VALUE.Sysref_Source}
}

proc update_MODELPARAM_VALUE.C_Sysref_Source {PARAM_VALUE.Sysref_Source MODELPARAM_VALUE.C_Sysref_Source} {
  set sysref_source [get_property value ${PARAM_VALUE.Sysref_Source}]
  set_property value $sysref_source ${MODELPARAM_VALUE.C_Sysref_Source}
}

update_group {PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC1_Enable PARAM_VALUE.DAC2_Enable PARAM_VALUE.DAC3_Enable} {PARAM_VALUE.DAC_Debug PARAM_VALUE.DAC_RTS} {
  set dac0_Enable [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set dac1_Enable [get_property value ${PARAM_VALUE.DAC1_Enable}]
  set dac2_Enable [get_property value ${PARAM_VALUE.DAC2_Enable}]
  set dac3_Enable [get_property value ${PARAM_VALUE.DAC3_Enable}]

  if {($dac0_Enable || $dac1_Enable || $dac2_Enable || $dac3_Enable)} {
    set_property enabled true ${PARAM_VALUE.DAC_Debug}
    set_property enabled true ${PARAM_VALUE.DAC_RTS}
  } else {
    set_property enabled false ${PARAM_VALUE.DAC_Debug}
    set_property enabled false ${PARAM_VALUE.DAC_RTS}
  }
}
# proc update_PARAM_VALUE.DAC_Debug {PARAM_VALUE.DAC_Debug PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC1_Enable PARAM_VALUE.DAC2_Enable PARAM_VALUE.DAC3_Enable PROJECT_PARAM.DEVICE} {
#   set dac0_Enable [get_property value ${PARAM_VALUE.DAC0_Enable}]
#   set dac1_Enable [get_property value ${PARAM_VALUE.DAC1_Enable}]
#   set dac2_Enable [get_property value ${PARAM_VALUE.DAC2_Enable}]
#   set dac3_Enable [get_property value ${PARAM_VALUE.DAC3_Enable}]

#   if {($dac0_Enable || $dac1_Enable || $dac2_Enable || $dac3_Enable)} {
#     set_property enabled true ${PARAM_VALUE.DAC_Debug}
#   } else {
#     set_property enabled false ${PARAM_VALUE.DAC_Debug}
#   }
# }

proc update_MODELPARAM_VALUE.C_DAC_Debug {PARAM_VALUE.DAC_Debug MODELPARAM_VALUE.C_DAC_Debug} {
  set val [get_property value ${PARAM_VALUE.DAC_Debug}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Debug}
}

proc update_PARAM_VALUE.DAC_Output_Current {PARAM_VALUE.DAC_Output_Current PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC1_Enable PARAM_VALUE.DAC2_Enable PARAM_VALUE.DAC3_Enable PROJECT_PARAM.DEVICE PARAM_VALUE.DAC_VOP_Mode MODELPARAM_VALUE.C_IP_Type} {
  set dac0_Enable [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set dac1_Enable [get_property value ${PARAM_VALUE.DAC1_Enable}]
  set dac2_Enable [get_property value ${PARAM_VALUE.DAC2_Enable}]
  set dac3_Enable [get_property value ${PARAM_VALUE.DAC3_Enable}]
  set VOP_Mode 	  [get_property value ${PARAM_VALUE.DAC_VOP_Mode}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]

  if {$ipType != 0 && $ipType != 1} {
  	if {($dac0_Enable || $dac1_Enable || $dac2_Enable || $dac3_Enable) && $VOP_Mode == 0} {
    		set_property enabled true ${PARAM_VALUE.DAC_Output_Current}
  	} else {
    		set_property enabled false ${PARAM_VALUE.DAC_Output_Current}
  	}
  } else {
	if {$dac0_Enable || $dac1_Enable || $dac2_Enable || $dac3_Enable} {
		set_property enabled true ${PARAM_VALUE.DAC_Output_Current}
	} else {
		set_property enabled false ${PARAM_VALUE.DAC_Output_Current}
	}
  }
}

proc update_MODELPARAM_VALUE.C_DAC_Output_Current {MODELPARAM_VALUE.C_DAC_Output_Current PARAM_VALUE.DAC_Output_Current} {
  set val [get_property value ${PARAM_VALUE.DAC_Output_Current}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_Output_Current}
}

# proc update_PARAM_VALUE.DAC_RTS {PARAM_VALUE.DAC_RTS PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC1_Enable PARAM_VALUE.DAC2_Enable PARAM_VALUE.DAC3_Enable PROJECT_PARAM.DEVICE} {
#   set dac0_Enable [get_property value ${PARAM_VALUE.DAC0_Enable}]
#   set dac1_Enable [get_property value ${PARAM_VALUE.DAC1_Enable}]
#   set dac2_Enable [get_property value ${PARAM_VALUE.DAC2_Enable}]
#   set dac3_Enable [get_property value ${PARAM_VALUE.DAC3_Enable}]

#   if {$dac0_Enable || $dac1_Enable || $dac2_Enable || $dac3_Enable} {
#     set_property enabled true ${PARAM_VALUE.DAC_RTS}
#   } else {
#     set_property enabled false ${PARAM_VALUE.DAC_RTS}
#   }
# }

proc update_MODELPARAM_VALUE.C_DAC_RTS {PARAM_VALUE.DAC_RTS MODELPARAM_VALUE.C_DAC_RTS} {
  set val [get_property value ${PARAM_VALUE.DAC_RTS}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_RTS}
}

proc update_PARAM_VALUE.DAC_VOP_RTS {PARAM_VALUE.DAC_VOP_RTS PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC1_Enable PARAM_VALUE.DAC2_Enable PARAM_VALUE.DAC3_Enable PARAM_VALUE.DAC_VOP_Mode MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.RESERVED_3 PROJECT_PARAM.DEVICE} {
  set dac0_Enable [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set dac1_Enable [get_property value ${PARAM_VALUE.DAC1_Enable}]
  set dac2_Enable [get_property value ${PARAM_VALUE.DAC2_Enable}]
  set dac3_Enable [get_property value ${PARAM_VALUE.DAC3_Enable}]
  set VOP_Mode 	  [get_property value ${PARAM_VALUE.DAC_VOP_Mode}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables [get_property value ${PARAM_VALUE.RESERVED_3}]
  set val [get_vnc_en_dac_vop $ipType $vnc_enables]

  if {($dac0_Enable || $dac1_Enable || $dac2_Enable || $dac3_Enable) && $VOP_Mode == 1 && $val == 1} {
    set_property enabled true ${PARAM_VALUE.DAC_VOP_RTS}
  } else {
    set_property enabled false ${PARAM_VALUE.DAC_VOP_RTS}
  }
}

proc update_MODELPARAM_VALUE.C_DAC_VOP_RTS {PARAM_VALUE.DAC_VOP_RTS MODELPARAM_VALUE.C_DAC_VOP_RTS} {
  set val [get_property value ${PARAM_VALUE.DAC_VOP_RTS}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_VOP_RTS}
}

proc update_PARAM_VALUE.DAC_MTS_Variable_Fabric_Width {PARAM_VALUE.DAC_MTS_Variable_Fabric_Width PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC1_Enable PARAM_VALUE.DAC2_Enable PARAM_VALUE.DAC3_Enable MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.DAC0_Multi_Tile_Sync PROJECT_PARAM.DEVICE} {
  set dac0_Enable [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set dac1_Enable [get_property value ${PARAM_VALUE.DAC1_Enable}]
  set dac2_Enable [get_property value ${PARAM_VALUE.DAC2_Enable}]
  set dac3_Enable [get_property value ${PARAM_VALUE.DAC3_Enable}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set dacMts      [get_property value ${PARAM_VALUE.DAC0_Multi_Tile_Sync}]

  if {($dac0_Enable || $dac1_Enable || $dac2_Enable || $dac3_Enable) && $ipType < 2 && $dacMts} {
    set_property enabled true ${PARAM_VALUE.DAC_MTS_Variable_Fabric_Width}
  } else {
    set_property enabled false ${PARAM_VALUE.DAC_MTS_Variable_Fabric_Width}
  }
}

proc update_MODELPARAM_VALUE.C_DAC_MTS_Variable_Fabric_Width {PARAM_VALUE.DAC_MTS_Variable_Fabric_Width MODELPARAM_VALUE.C_DAC_MTS_Variable_Fabric_Width} {
  set val [get_property value ${PARAM_VALUE.DAC_MTS_Variable_Fabric_Width}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_MTS_Variable_Fabric_Width}
}

proc update_PARAM_VALUE.ADC_DSA_RTS {PARAM_VALUE.ADC_DSA_RTS PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC3_Enable MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.RESERVED_3 PROJECT_PARAM.DEVICE} {
  set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set adc1_Enable [get_property value ${PARAM_VALUE.ADC1_Enable}]
  set adc2_Enable [get_property value ${PARAM_VALUE.ADC2_Enable}]
  set adc3_Enable [get_property value ${PARAM_VALUE.ADC3_Enable}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables [get_property value ${PARAM_VALUE.RESERVED_3}]
  set val [get_vnc_en_adc_dsa $ipType $vnc_enables]

  if {($adc0_Enable || $adc1_Enable || $adc2_Enable || $adc3_Enable) && $val == 1} {
    set_property enabled true ${PARAM_VALUE.ADC_DSA_RTS}
  } else {
    set_property enabled false ${PARAM_VALUE.ADC_DSA_RTS}
  }
}

proc update_MODELPARAM_VALUE.C_ADC_DSA_RTS {PARAM_VALUE.ADC_DSA_RTS MODELPARAM_VALUE.C_ADC_DSA_RTS} {
  set val [get_property value ${PARAM_VALUE.ADC_DSA_RTS}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_DSA_RTS}
}

proc update_PARAM_VALUE.ADC_MTS_Variable_Fabric_Width {PARAM_VALUE.ADC_MTS_Variable_Fabric_Width PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC3_Enable MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.ADC0_Multi_Tile_Sync PROJECT_PARAM.DEVICE} {
  set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set adc1_Enable [get_property value ${PARAM_VALUE.ADC1_Enable}]
  set adc2_Enable [get_property value ${PARAM_VALUE.ADC2_Enable}]
  set adc3_Enable [get_property value ${PARAM_VALUE.ADC3_Enable}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set adcMts      [get_property value ${PARAM_VALUE.ADC0_Multi_Tile_Sync}]

  if {($adc0_Enable || $adc1_Enable || $adc2_Enable || $adc3_Enable) && $ipType < 2 && $adcMts} {
    set_property enabled true ${PARAM_VALUE.ADC_MTS_Variable_Fabric_Width}
  } else {
    set_property enabled false ${PARAM_VALUE.ADC_MTS_Variable_Fabric_Width}
  }
}

proc update_MODELPARAM_VALUE.C_ADC_MTS_Variable_Fabric_Width {PARAM_VALUE.ADC_MTS_Variable_Fabric_Width MODELPARAM_VALUE.C_ADC_MTS_Variable_Fabric_Width} {
  set val [get_property value ${PARAM_VALUE.ADC_MTS_Variable_Fabric_Width}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_MTS_Variable_Fabric_Width}
}

proc update_PARAM_VALUE.DAC_NCO_RTS {PARAM_VALUE.DAC_NCO_RTS PARAM_VALUE.DAC_Mixer_Type00 PARAM_VALUE.DAC_Mixer_Type01 PARAM_VALUE.DAC_Mixer_Type02 PARAM_VALUE.DAC_Mixer_Type03
                                     PARAM_VALUE.DAC_Mixer_Type10 PARAM_VALUE.DAC_Mixer_Type11 PARAM_VALUE.DAC_Mixer_Type12 PARAM_VALUE.DAC_Mixer_Type13
                                     PARAM_VALUE.DAC_Mixer_Type20 PARAM_VALUE.DAC_Mixer_Type21 PARAM_VALUE.DAC_Mixer_Type22 PARAM_VALUE.DAC_Mixer_Type23
                                     PARAM_VALUE.DAC_Mixer_Type30 PARAM_VALUE.DAC_Mixer_Type31 PARAM_VALUE.DAC_Mixer_Type32 PARAM_VALUE.DAC_Mixer_Type33} {
  set dacMixerType00 [get_property value ${PARAM_VALUE.DAC_Mixer_Type00}]
  set dacMixerType01 [get_property value ${PARAM_VALUE.DAC_Mixer_Type01}]
  set dacMixerType02 [get_property value ${PARAM_VALUE.DAC_Mixer_Type02}]
  set dacMixerType03 [get_property value ${PARAM_VALUE.DAC_Mixer_Type03}]
  set dacMixerType10 [get_property value ${PARAM_VALUE.DAC_Mixer_Type10}]
  set dacMixerType11 [get_property value ${PARAM_VALUE.DAC_Mixer_Type11}]
  set dacMixerType12 [get_property value ${PARAM_VALUE.DAC_Mixer_Type12}]
  set dacMixerType13 [get_property value ${PARAM_VALUE.DAC_Mixer_Type13}]
  set dacMixerType20 [get_property value ${PARAM_VALUE.DAC_Mixer_Type20}]
  set dacMixerType21 [get_property value ${PARAM_VALUE.DAC_Mixer_Type21}]
  set dacMixerType22 [get_property value ${PARAM_VALUE.DAC_Mixer_Type22}]
  set dacMixerType23 [get_property value ${PARAM_VALUE.DAC_Mixer_Type23}]
  set dacMixerType30 [get_property value ${PARAM_VALUE.DAC_Mixer_Type30}]
  set dacMixerType31 [get_property value ${PARAM_VALUE.DAC_Mixer_Type31}]
  set dacMixerType32 [get_property value ${PARAM_VALUE.DAC_Mixer_Type32}]
  set dacMixerType33 [get_property value ${PARAM_VALUE.DAC_Mixer_Type33}]

  if {$dacMixerType00 == 2 || $dacMixerType01 == 2 || $dacMixerType02 == 2 || $dacMixerType03 == 2 || \
      $dacMixerType10 == 2 || $dacMixerType11 == 2 || $dacMixerType12 == 2 || $dacMixerType13 == 2 || \
      $dacMixerType20 == 2 || $dacMixerType21 == 2 || $dacMixerType22 == 2 || $dacMixerType23 == 2 || \
      $dacMixerType30 == 2 || $dacMixerType31 == 2 || $dacMixerType32 == 2 || $dacMixerType33 == 2} {
    set_property enabled true ${PARAM_VALUE.DAC_NCO_RTS}
  } else {
    set_property enabled false ${PARAM_VALUE.DAC_NCO_RTS}
  }
}

proc update_MODELPARAM_VALUE.C_DAC_NCO_RTS {PARAM_VALUE.DAC_NCO_RTS MODELPARAM_VALUE.C_DAC_NCO_RTS} {
  set val [get_property value ${PARAM_VALUE.DAC_NCO_RTS}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_NCO_RTS}
}

update_group {PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC3_Enable PROJECT_PARAM.DEVICE} {PARAM_VALUE.ADC_Debug PARAM_VALUE.ADC_RTS PARAM_VALUE.ADC_CAL_RTS PARAM_VALUE.Calibration_Freeze} {
  set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set adc1_Enable [get_property value ${PARAM_VALUE.ADC1_Enable}]
  set adc2_Enable [get_property value ${PARAM_VALUE.ADC2_Enable}]
  set adc3_Enable [get_property value ${PARAM_VALUE.ADC3_Enable}]

  if {($adc0_Enable || $adc1_Enable || $adc2_Enable || $adc3_Enable)} {
    set_property enabled true ${PARAM_VALUE.ADC_Debug}
    set_property enabled true ${PARAM_VALUE.ADC_RTS}
    set_property enabled true ${PARAM_VALUE.ADC_CAL_RTS}
    set_property enabled true ${PARAM_VALUE.Calibration_Freeze}
  } else {
    set_property enabled false ${PARAM_VALUE.ADC_Debug}
    set_property enabled false ${PARAM_VALUE.ADC_RTS}
    set_property enabled false ${PARAM_VALUE.ADC_CAL_RTS}
    set_property enabled false ${PARAM_VALUE.Calibration_Freeze}
  }
}

# proc update_PARAM_VALUE.ADC_Debug {PARAM_VALUE.ADC_Debug PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC3_Enable PROJECT_PARAM.DEVICE} {
#   set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
#   set adc1_Enable [get_property value ${PARAM_VALUE.ADC1_Enable}]
#   set adc2_Enable [get_property value ${PARAM_VALUE.ADC2_Enable}]
#   set adc3_Enable [get_property value ${PARAM_VALUE.ADC3_Enable}]

#   if {($adc0_Enable || $adc1_Enable || $adc2_Enable || $adc3_Enable)} {
#     set_property enabled true ${PARAM_VALUE.ADC_Debug}
#   } else {
#     set_property enabled false ${PARAM_VALUE.ADC_Debug}
#   }
# }

proc update_MODELPARAM_VALUE.C_ADC_Debug {PARAM_VALUE.ADC_Debug MODELPARAM_VALUE.C_ADC_Debug} {
  set val [get_property value ${PARAM_VALUE.ADC_Debug}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_Debug}
}

# proc update_PARAM_VALUE.ADC_RTS {PARAM_VALUE.ADC_RTS PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC3_Enable PROJECT_PARAM.DEVICE} {
#   set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
#   set adc1_Enable [get_property value ${PARAM_VALUE.ADC1_Enable}]
#   set adc2_Enable [get_property value ${PARAM_VALUE.ADC2_Enable}]
#   set adc3_Enable [get_property value ${PARAM_VALUE.ADC3_Enable}]

#   if {$adc0_Enable || $adc1_Enable || $adc2_Enable || $adc3_Enable} {
#     set_property enabled true ${PARAM_VALUE.ADC_RTS}
#   } else {
#     set_property enabled false ${PARAM_VALUE.ADC_RTS}
#   }
# }

proc update_MODELPARAM_VALUE.C_ADC_RTS {PARAM_VALUE.ADC_RTS MODELPARAM_VALUE.C_ADC_RTS} {
  set val [get_property value ${PARAM_VALUE.ADC_RTS}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_RTS}
}

proc update_PARAM_VALUE.ADC_NCO_RTS {PARAM_VALUE.ADC_NCO_RTS PARAM_VALUE.ADC_Mixer_Type00 PARAM_VALUE.ADC_Mixer_Type01 PARAM_VALUE.ADC_Mixer_Type02 PARAM_VALUE.ADC_Mixer_Type03
                                     PARAM_VALUE.ADC_Mixer_Type10 PARAM_VALUE.ADC_Mixer_Type11 PARAM_VALUE.ADC_Mixer_Type12 PARAM_VALUE.ADC_Mixer_Type13
                                     PARAM_VALUE.ADC_Mixer_Type20 PARAM_VALUE.ADC_Mixer_Type21 PARAM_VALUE.ADC_Mixer_Type22 PARAM_VALUE.ADC_Mixer_Type23
                                     PARAM_VALUE.ADC_Mixer_Type30 PARAM_VALUE.ADC_Mixer_Type31 PARAM_VALUE.ADC_Mixer_Type32 PARAM_VALUE.ADC_Mixer_Type33} {
  set adcMixerType00 [get_property value ${PARAM_VALUE.ADC_Mixer_Type00}]
  set adcMixerType01 [get_property value ${PARAM_VALUE.ADC_Mixer_Type01}]
  set adcMixerType02 [get_property value ${PARAM_VALUE.ADC_Mixer_Type02}]
  set adcMixerType03 [get_property value ${PARAM_VALUE.ADC_Mixer_Type03}]
  set adcMixerType10 [get_property value ${PARAM_VALUE.ADC_Mixer_Type10}]
  set adcMixerType11 [get_property value ${PARAM_VALUE.ADC_Mixer_Type11}]
  set adcMixerType12 [get_property value ${PARAM_VALUE.ADC_Mixer_Type12}]
  set adcMixerType13 [get_property value ${PARAM_VALUE.ADC_Mixer_Type13}]
  set adcMixerType20 [get_property value ${PARAM_VALUE.ADC_Mixer_Type20}]
  set adcMixerType21 [get_property value ${PARAM_VALUE.ADC_Mixer_Type21}]
  set adcMixerType22 [get_property value ${PARAM_VALUE.ADC_Mixer_Type22}]
  set adcMixerType23 [get_property value ${PARAM_VALUE.ADC_Mixer_Type23}]
  set adcMixerType30 [get_property value ${PARAM_VALUE.ADC_Mixer_Type30}]
  set adcMixerType31 [get_property value ${PARAM_VALUE.ADC_Mixer_Type31}]
  set adcMixerType32 [get_property value ${PARAM_VALUE.ADC_Mixer_Type32}]
  set adcMixerType33 [get_property value ${PARAM_VALUE.ADC_Mixer_Type33}]

  if {$adcMixerType00 == 2 || $adcMixerType01 == 2 || $adcMixerType02 == 2 || $adcMixerType03 == 2 || \
      $adcMixerType10 == 2 || $adcMixerType11 == 2 || $adcMixerType12 == 2 || $adcMixerType13 == 2 || \
      $adcMixerType20 == 2 || $adcMixerType21 == 2 || $adcMixerType22 == 2 || $adcMixerType23 == 2 || \
      $adcMixerType30 == 2 || $adcMixerType31 == 2 || $adcMixerType32 == 2 || $adcMixerType33 == 2} {
    set_property enabled true ${PARAM_VALUE.ADC_NCO_RTS}
  } else {
    set_property enabled false ${PARAM_VALUE.ADC_NCO_RTS}
  }
}

proc update_MODELPARAM_VALUE.C_ADC_NCO_RTS {PARAM_VALUE.ADC_NCO_RTS MODELPARAM_VALUE.C_ADC_NCO_RTS} {
  set val [get_property value ${PARAM_VALUE.ADC_NCO_RTS}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_NCO_RTS}
}

proc update_MODELPARAM_VALUE.C_ADC_CAL_RTS {PARAM_VALUE.ADC_CAL_RTS MODELPARAM_VALUE.C_ADC_CAL_RTS} {
  set val [get_property value ${PARAM_VALUE.ADC_CAL_RTS}]
  set_property value $val ${MODELPARAM_VALUE.C_ADC_CAL_RTS}
}

proc update_MODELPARAM_VALUE.C_TESTMODE {PARAM_VALUE.TESTMODE MODELPARAM_VALUE.C_TESTMODE} {
  set val [get_property value ${PARAM_VALUE.TESTMODE}]
  set_property value $val ${MODELPARAM_VALUE.C_TESTMODE}
}

# proc update_PARAM_VALUE.Calibration_Freeze {PARAM_VALUE.Calibration_Freeze PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC3_Enable PROJECT_PARAM.DEVICE} {
#   set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
#   set adc1_Enable [get_property value ${PARAM_VALUE.ADC1_Enable}]
#   set adc2_Enable [get_property value ${PARAM_VALUE.ADC2_Enable}]
#   set adc3_Enable [get_property value ${PARAM_VALUE.ADC3_Enable}]

#   if {$adc0_Enable || $adc1_Enable || $adc2_Enable || $adc3_Enable} {
#     set_property enabled true ${PARAM_VALUE.Calibration_Freeze}
#   } else {
#     set_property enabled false ${PARAM_VALUE.Calibration_Freeze}
#   }
# }

proc update_MODELPARAM_VALUE.C_Calibration_Freeze {PARAM_VALUE.Calibration_Freeze MODELPARAM_VALUE.C_Calibration_Freeze} {
  set val [get_property value ${PARAM_VALUE.Calibration_Freeze}]
  set_property value $val ${MODELPARAM_VALUE.C_Calibration_Freeze}
}

proc update_PARAM_VALUE.Auto_Calibration_Freeze {PARAM_VALUE.Auto_Calibration_Freeze PARAM_VALUE.Calibration_Freeze PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC3_Enable PROJECT_PARAM.DEVICE} {
  set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set adc1_Enable [get_property value ${PARAM_VALUE.ADC1_Enable}]
  set adc2_Enable [get_property value ${PARAM_VALUE.ADC2_Enable}]
  set adc3_Enable [get_property value ${PARAM_VALUE.ADC3_Enable}]
  set cal_freeze [get_property value ${PARAM_VALUE.Calibration_Freeze}]

  if {($adc0_Enable || $adc1_Enable || $adc2_Enable || $adc3_Enable) && $cal_freeze} {
    set_property enabled true ${PARAM_VALUE.Auto_Calibration_Freeze}
  } else {
    set_property enabled false ${PARAM_VALUE.Auto_Calibration_Freeze}
  }
}

proc update_MODELPARAM_VALUE.C_Auto_Calibration_Freeze {PARAM_VALUE.Auto_Calibration_Freeze MODELPARAM_VALUE.C_Auto_Calibration_Freeze} {
  set val [get_property value ${PARAM_VALUE.Auto_Calibration_Freeze}]
  set_property value $val ${MODELPARAM_VALUE.C_Auto_Calibration_Freeze}
}

proc update_PARAM_VALUE.Buildin_Calibration_Freeze {PARAM_VALUE.Buildin_Calibration_Freeze PARAM_VALUE.Calibration_Freeze PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC3_Enable PROJECT_PARAM.DEVICE} {
  set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set adc1_Enable [get_property value ${PARAM_VALUE.ADC1_Enable}]
  set adc2_Enable [get_property value ${PARAM_VALUE.ADC2_Enable}]
  set adc3_Enable [get_property value ${PARAM_VALUE.ADC3_Enable}]
  set cal_freeze [get_property value ${PARAM_VALUE.Calibration_Freeze}]

  if {($adc0_Enable || $adc1_Enable || $adc2_Enable || $adc3_Enable) && $cal_freeze} {
    set_property enabled true ${PARAM_VALUE.Buildin_Calibration_Freeze}
  } else {
    set_property enabled false ${PARAM_VALUE.Buildin_Calibration_Freeze}
  }
}

proc update_gui_for_PARAM_VALUE.Buildin_Calibration_Freeze {IPINST PARAM_VALUE.Buildin_Calibration_Freeze} {
  set buildin_cal_freeze [get_property value ${PARAM_VALUE.Buildin_Calibration_Freeze}]
  if {$buildin_cal_freeze} {
    set_property visible true  [ ipgui::get_guiparamspec Buildin_Calibration_db -of $IPINST ]
    set_property visible true  [ ipgui::get_guiparamspec Buildin_Calibration_Duration -of $IPINST ]
  } else {
    set_property visible false [ ipgui::get_guiparamspec Buildin_Calibration_db -of $IPINST ]
    set_property visible false [ ipgui::get_guiparamspec Buildin_Calibration_Duration -of $IPINST ]
  }
}

proc update_MODELPARAM_VALUE.C_Buildin_Calibration_Freeze {PARAM_VALUE.Buildin_Calibration_Freeze MODELPARAM_VALUE.C_Buildin_Calibration_Freeze} {
  set val [get_property value ${PARAM_VALUE.Buildin_Calibration_Freeze}]
  set_property value $val ${MODELPARAM_VALUE.C_Buildin_Calibration_Freeze}
}

proc update_PARAM_VALUE.Buildin_Calibration_db {PARAM_VALUE.Buildin_Calibration_db PARAM_VALUE.Buildin_Calibration_Freeze} {
  set buildin_cal_freeze [get_property value ${PARAM_VALUE.Buildin_Calibration_Freeze}]

  if {$buildin_cal_freeze} {
    set_property enabled true ${PARAM_VALUE.Buildin_Calibration_db}
  } else {
    set_property enabled false ${PARAM_VALUE.Buildin_Calibration_db}
  }
}

proc update_MODELPARAM_VALUE.C_Buildin_Calibration_db {PARAM_VALUE.Buildin_Calibration_db MODELPARAM_VALUE.C_Buildin_Calibration_db} {
  set val [get_property value ${PARAM_VALUE.Buildin_Calibration_db}]
  set_property value $val ${MODELPARAM_VALUE.C_Buildin_Calibration_db}
}

proc update_PARAM_VALUE.Buildin_Calibration_Duration {PARAM_VALUE.Buildin_Calibration_Duration PARAM_VALUE.Buildin_Calibration_Freeze} {
  set buildin_cal_freeze [get_property value ${PARAM_VALUE.Buildin_Calibration_Freeze}]

  if {$buildin_cal_freeze} {
    set_property enabled true ${PARAM_VALUE.Buildin_Calibration_Duration}
  } else {
    set_property enabled false ${PARAM_VALUE.Buildin_Calibration_Duration}
  }
}

proc update_MODELPARAM_VALUE.C_Buildin_Calibration_Duration {PARAM_VALUE.Buildin_Calibration_Duration MODELPARAM_VALUE.C_Buildin_Calibration_Duration} {
  set val [get_property value ${PARAM_VALUE.Buildin_Calibration_Duration}]
  set_property value $val ${MODELPARAM_VALUE.C_Buildin_Calibration_Duration}
}

proc update_PARAM_VALUE.Calibration_Time {PARAM_VALUE.Calibration_Time PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC3_Enable PROJECT_PARAM.DEVICE} {
  set adc0_Enable [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set adc1_Enable [get_property value ${PARAM_VALUE.ADC1_Enable}]
  set adc2_Enable [get_property value ${PARAM_VALUE.ADC2_Enable}]
  set adc3_Enable [get_property value ${PARAM_VALUE.ADC3_Enable}]

  if {$adc0_Enable || $adc1_Enable || $adc2_Enable || $adc3_Enable} {
    set_property enabled true ${PARAM_VALUE.Calibration_Time}
  } else {
    set_property enabled false ${PARAM_VALUE.Calibration_Time}
  }
}

proc update_MODELPARAM_VALUE.C_Calibration_Time {PARAM_VALUE.Calibration_Time MODELPARAM_VALUE.C_Calibration_Time} {
  set val [get_property value ${PARAM_VALUE.Calibration_Time}]
  set_property value $val ${MODELPARAM_VALUE.C_Calibration_Time}
}

proc update_MODELPARAM_VALUE.C_Analog_Detection {PARAM_VALUE.Analog_Detection MODELPARAM_VALUE.C_Analog_Detection} {
  set val [get_property value ${PARAM_VALUE.Analog_Detection}]
  set_property value $val ${MODELPARAM_VALUE.C_Analog_Detection}
}

proc update_PARAM_VALUE.Converter_Setup {PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE} {
  set device  ${PROJECT_PARAM.DEVICE}

  if {[regexp -nocase -- {z.+37dr.*} $device] == 1 || [regexp -nocase -- {z.+46dr.*} $device] == 1 || [regexp -nocase -- {z.+67dr.*} $device] == 1 || [regexp -nocase -- {z.+57dr.*} $device] == 1 || [regexp -nocase -- {z.+42dr.*} $device] == 1 || [regexp -nocase -- {z.+65dr.*} $device] == 1 || [regexp -nocase -- {z.+55dr.*} $device] == 1 || [regexp -nocase -- {vu\d+p.*} $device] == 1} {
    set_property enabled false ${PARAM_VALUE.Converter_Setup}
  } else {
    set_property enabled true ${PARAM_VALUE.Converter_Setup}
  }
}

proc update_PARAM_VALUE.ADDACONFIG {PARAM_VALUE.ADDACONFIG PROJECT_PARAM.DEVICE} {
  set device  ${PROJECT_PARAM.DEVICE}

  if {[string toupper ${PROJECT_PARAM.DEVICE}] == "XCVU3P"} {
    set_property enabled true ${PARAM_VALUE.ADDACONFIG}
  } elseif {[string toupper ${PROJECT_PARAM.DEVICE}] == "XCVU3P_JFM9RFVU3P"} {
    set_property value "0" ${PARAM_VALUE.ADDACONFIG}
    set_property enabled false ${PARAM_VALUE.ADDACONFIG}
  } elseif {[string toupper ${PROJECT_PARAM.DEVICE}] == "XCVU3P_JFM9RFVU3P5G"} {
    set_property value "1" ${PARAM_VALUE.ADDACONFIG}
    set_property enabled false ${PARAM_VALUE.ADDACONFIG}
  } else {
    set_property enabled false ${PARAM_VALUE.ADDACONFIG}
  }
}

proc update_MODELPARAM_VALUE.C_Converter_Setup {PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_Converter_Setup} {
  set val [get_property value ${PARAM_VALUE.Converter_Setup}]
  set_property value $val ${MODELPARAM_VALUE.C_Converter_Setup}
}

proc update_MODELPARAM_VALUE.C_AMS_Factory_Var {PARAM_VALUE.AMS_Factory_Var MODELPARAM_VALUE.C_AMS_Factory_Var} {
  set localVar [get_property value ${PARAM_VALUE.AMS_Factory_Var}]
  set_property value $localVar ${MODELPARAM_VALUE.C_AMS_Factory_Var}
}

proc update_MODELPARAM_VALUE.C_High_Speed_ADC {MODELPARAM_VALUE.C_High_Speed_ADC PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}
  set is4G [get_is_4G $device]

  set_property value $is4G ${MODELPARAM_VALUE.C_High_Speed_ADC}
}

proc update_MODELPARAM_VALUE.production_simulation {PARAM_VALUE.production_simulation MODELPARAM_VALUE.production_simulation} {
	set val [get_property value ${PARAM_VALUE.production_simulation}]
	set_property value $val ${MODELPARAM_VALUE.production_simulation}
}

proc update_MODELPARAM_VALUE.disable_bg_cal_en {PARAM_VALUE.disable_bg_cal_en MODELPARAM_VALUE.disable_bg_cal_en} {
	set val [get_property value ${PARAM_VALUE.disable_bg_cal_en}]
	set_property value $val ${MODELPARAM_VALUE.disable_bg_cal_en}
}

proc update_MODELPARAM_VALUE.C_Clock_Forwarding {PARAM_VALUE.Clock_Forwarding MODELPARAM_VALUE.C_Clock_Forwarding} {
	set val [get_property value ${PARAM_VALUE.Clock_Forwarding}]
	set_property value $val ${MODELPARAM_VALUE.C_Clock_Forwarding}
}

proc update_MODELPARAM_VALUE.C_VNC_Include_OIS_Change {PARAM_VALUE.VNC_Include_OIS_Change MODELPARAM_VALUE.C_VNC_Include_OIS_Change PROJECT_PARAM.DEVICE} {
	set device ${PROJECT_PARAM.DEVICE}
    set deviceType [get_deviceType $device]
    if {$deviceType > 1} {
	  set val [get_property value ${PARAM_VALUE.VNC_Include_OIS_Change}]
	  set_property value $val ${MODELPARAM_VALUE.C_VNC_Include_OIS_Change}
	} else {
      set_property value false ${MODELPARAM_VALUE.C_VNC_Include_OIS_Change}
    }
}

proc update_MODELPARAM_VALUE.C_VNC_Include_Fs2_Change {PARAM_VALUE.VNC_Include_Fs2_Change MODELPARAM_VALUE.C_VNC_Include_Fs2_Change PROJECT_PARAM.DEVICE} {
	set device ${PROJECT_PARAM.DEVICE}
    set deviceType [get_deviceType $device]
    if {$deviceType > 1} {
	  set val [get_property value ${PARAM_VALUE.VNC_Include_Fs2_Change}]
	  set_property value $val ${MODELPARAM_VALUE.C_VNC_Include_Fs2_Change}
	} else {
      set_property value false ${MODELPARAM_VALUE.C_VNC_Include_Fs2_Change}
    }
}

proc update_MODELPARAM_VALUE.C_VNC_Testing {PARAM_VALUE.VNC_Testing MODELPARAM_VALUE.C_VNC_Testing} {
	set val [get_property value ${PARAM_VALUE.VNC_Testing}]
	set_property value $val ${MODELPARAM_VALUE.C_VNC_Testing}
}

proc update_MODELPARAM_VALUE.C_RF_Analyzer {PARAM_VALUE.RF_Analyzer MODELPARAM_VALUE.C_RF_Analyzer} {
	set val [get_property value ${PARAM_VALUE.RF_Analyzer}]
	set_property value $val ${MODELPARAM_VALUE.C_RF_Analyzer}
}

proc update_PARAM_VALUE.use_bram {PARAM_VALUE.use_bram PARAM_VALUE.RF_Analyzer} {
  set rf_analyzer_en [get_property value ${PARAM_VALUE.RF_Analyzer}]

  if {$rf_analyzer_en == 1} {
    set_property value 1 ${PARAM_VALUE.use_bram}
  }
}

proc update_MODELPARAM_VALUE.use_bram {PARAM_VALUE.use_bram MODELPARAM_VALUE.use_bram} {
	set val [get_property value ${PARAM_VALUE.use_bram}]
	set_property value $val ${MODELPARAM_VALUE.use_bram}
}

proc update_MODELPARAM_VALUE.tb_dac_fft {PARAM_VALUE.tb_dac_fft MODELPARAM_VALUE.tb_dac_fft} {
	set val [get_property value ${PARAM_VALUE.tb_dac_fft}]
	set_property value $val ${MODELPARAM_VALUE.tb_dac_fft}
}

proc update_MODELPARAM_VALUE.tb_adc_fft {PARAM_VALUE.tb_adc_fft MODELPARAM_VALUE.tb_adc_fft} {
	set val [get_property value ${PARAM_VALUE.tb_adc_fft}]
	set_property value $val ${MODELPARAM_VALUE.tb_adc_fft}
}

proc update_MODELPARAM_VALUE.C_Silicon_Revision {MODELPARAM_VALUE.C_Silicon_Revision PROJECT_PARAM.DEVICE} {
# Procedure called to set VHDL generic/Verilog parameter value(s) based on TCL parameter value
  set revision [string toupper [::ipxit::get_project_property SILICON_REVISION]]

  if {$revision == "ES1"} {
    set val 0
  } else {
  	set val 1
  }
  set_property value $val ${MODELPARAM_VALUE.C_Silicon_Revision}
}

proc update_MODELPARAM_VALUE.C_IP_Type {MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE} {
  set device ${PROJECT_PARAM.DEVICE}

  set deviceType [get_deviceType $device]
  set_property value $deviceType ${MODELPARAM_VALUE.C_IP_Type}
}

proc update_MODELPARAM_VALUE.C_Converter_Setup {PARAM_VALUE.Converter_Setup MODELPARAM_VALUE.C_Converter_Setup} {
  set val [get_property value ${PARAM_VALUE.Converter_Setup}]
  set_property value $val ${MODELPARAM_VALUE.C_Converter_Setup}
}

proc setupText {PARAM_VALUE.Converter_Setup PROJECT_PARAM.DEVICE} {
  set setup [get_property value ${PARAM_VALUE.Converter_Setup}]

  if {$setup == 1} {
    return "Changing Converter Setup to Simple will cause current Advanced IP configuration to be lost."
  } else {
    return ""
  }
}

proc update_PARAM_VALUE.PL_Clock_Freq {PARAM_VALUE.PL_Clock_Freq PARAM_VALUE.RF_Analyzer PARAM_VALUE.ADC0_Multi_Tile_Sync PARAM_VALUE.DAC0_Multi_Tile_Sync PARAM_VALUE.ADC0_Fabric_Freq PARAM_VALUE.DAC0_Fabric_Freq} {
  set rf_analyzer_en  [get_property value ${PARAM_VALUE.RF_Analyzer}]
  set adcFabclk       [get_property value ${PARAM_VALUE.ADC0_Fabric_Freq}]
  set adcMts          [get_property value ${PARAM_VALUE.ADC0_Multi_Tile_Sync}]
  set dacFabclk       [get_property value ${PARAM_VALUE.DAC0_Fabric_Freq}]
  set dacMts          [get_property value ${PARAM_VALUE.DAC0_Multi_Tile_Sync}]

  # We only need to check MTS for tile 0 since this one is required to enable in the other tiles

  if {$rf_analyzer_en == 1 && ($adcMts || $dacMts)} {
    set_property enabled true ${PARAM_VALUE.PL_Clock_Freq}
  } else {
    set_property enabled false ${PARAM_VALUE.PL_Clock_Freq}
  }
}

proc update_MODELPARAM_VALUE.C_PL_Clock_Freq {PARAM_VALUE.PL_Clock_Freq MODELPARAM_VALUE.C_PL_Clock_Freq} {
  set val [get_property value ${PARAM_VALUE.PL_Clock_Freq}]
  set_property value $val ${MODELPARAM_VALUE.C_PL_Clock_Freq}
}

proc validate_PARAM_VALUE.PL_Clock_Freq {PARAM_VALUE.PL_Clock_Freq PARAM_VALUE.RF_Analyzer PARAM_VALUE.ADC0_Multi_Tile_Sync PARAM_VALUE.DAC0_Multi_Tile_Sync PARAM_VALUE.ADC0_Fabric_Freq PARAM_VALUE.DAC0_Fabric_Freq} {
  set rf_analyzer_en  [get_property value ${PARAM_VALUE.RF_Analyzer}]
  set plFreq          [get_property value ${PARAM_VALUE.PL_Clock_Freq}]
  set adcFabclk       [get_property value ${PARAM_VALUE.ADC0_Fabric_Freq}]
  set adcMts          [get_property value ${PARAM_VALUE.ADC0_Multi_Tile_Sync}]
  set dacFabclk       [get_property value ${PARAM_VALUE.DAC0_Fabric_Freq}]
  set dacMts          [get_property value ${PARAM_VALUE.DAC0_Multi_Tile_Sync}]

  if {$rf_analyzer_en == 1} {
    if {$adcMts && $dacMts} {
      if {![are_multiple $adcFabclk $plFreq] || ![are_multiple $dacFabclk $plFreq]} {
        set_property errmsg "Invalid configuration. PL Clock Frequency must be a an integer multiple of both ADC and DAC Fabric Clocks." ${PARAM_VALUE.PL_Clock_Freq}
      }
    } elseif {$adcMts} {
      if {![are_multiple $adcFabclk $plFreq]} {
        set_property errmsg "Invalid configuration. PL Clock Frequency must be a an integer multiple of ADC Fabric Clock." ${PARAM_VALUE.PL_Clock_Freq}
      }
    } elseif {$dacMts} {
      if {![are_multiple $dacFabclk $plFreq]} {
        set_property errmsg "Invalid configuration. PL Clock Frequency must be a an integer multiple of DAC Fabric Clock." ${PARAM_VALUE.PL_Clock_Freq}
      }
    }
  }
  return true
}

proc update_MODELPARAM_VALUE.C_RESERVED_3 {PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_RESERVED_3} {
	set val [get_property value ${PARAM_VALUE.RESERVED_3}]
	set_property value $val ${MODELPARAM_VALUE.C_RESERVED_3}
}

proc update_PARAM_VALUE.DAC_VOP_Mode {PARAM_VALUE.DAC_VOP_Mode PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC1_Enable PARAM_VALUE.DAC2_Enable PARAM_VALUE.DAC3_Enable PARAM_VALUE.RESERVED_3 MODELPARAM_VALUE.C_IP_Type PROJECT_PARAM.DEVICE} {
  set dac0_Enable [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set dac1_Enable [get_property value ${PARAM_VALUE.DAC1_Enable}]
  set dac2_Enable [get_property value ${PARAM_VALUE.DAC2_Enable}]
  set dac3_Enable [get_property value ${PARAM_VALUE.DAC3_Enable}]
  set vnc_enables [get_property value ${PARAM_VALUE.RESERVED_3}]
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  
  set vop_enabled [get_vnc_en_dac_vop $ipType $vnc_enables]

  if {($dac0_Enable || $dac1_Enable || $dac2_Enable || $dac3_Enable) && $vop_enabled} {
    set_property enabled true ${PARAM_VALUE.DAC_VOP_Mode}
  } else {
    set_property enabled false ${PARAM_VALUE.DAC_VOP_Mode}
  }
}

proc update_MODELPARAM_VALUE.C_DAC_VOP_Mode {MODELPARAM_VALUE.C_DAC_VOP_Mode PARAM_VALUE.DAC_VOP_Mode} {
  set val [get_property value ${PARAM_VALUE.DAC_VOP_Mode}]
  set_property value $val ${MODELPARAM_VALUE.C_DAC_VOP_Mode}
}

proc update_MODELPARAM_VALUE.C_RESERVED_2 {MODELPARAM_VALUE.C_RESERVED_2 MODELPARAM_VALUE.C_IP_Type PARAM_VALUE.RESERVED_3} {
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables [get_property value ${PARAM_VALUE.RESERVED_3}]

  if {$ipType == 3} {
    set val 1
  } else {
    set val [get_vnc_en_full_clocking $ipType $vnc_enables]
  }
  set_property value $val ${MODELPARAM_VALUE.C_RESERVED_2}
}

# Maxwell clock sources - unused for now. May be removed.
proc update_MODELPARAM_VALUE.C_ADC0_Clock_Source_MX {PARAM_VALUE.ADC0_Clock_Source_MX MODELPARAM_VALUE.C_ADC0_Clock_Source_MX} {
	set val [get_property value ${PARAM_VALUE.ADC0_Clock_Source_MX}]
	set_property value $val ${MODELPARAM_VALUE.C_ADC0_Clock_Source_MX}
}
proc update_MODELPARAM_VALUE.C_ADC1_Clock_Source_MX {PARAM_VALUE.ADC1_Clock_Source_MX MODELPARAM_VALUE.C_ADC1_Clock_Source_MX} {
	set val [get_property value ${PARAM_VALUE.ADC1_Clock_Source_MX}]
	set_property value $val ${MODELPARAM_VALUE.C_ADC1_Clock_Source_MX}
}
proc update_MODELPARAM_VALUE.C_ADC2_Clock_Source_MX {PARAM_VALUE.ADC2_Clock_Source_MX MODELPARAM_VALUE.C_ADC2_Clock_Source_MX} {
	set val [get_property value ${PARAM_VALUE.ADC2_Clock_Source_MX}]
	set_property value $val ${MODELPARAM_VALUE.C_ADC2_Clock_Source_MX}
}
proc update_MODELPARAM_VALUE.C_ADC3_Clock_Source_MX {PARAM_VALUE.ADC3_Clock_Source_MX MODELPARAM_VALUE.C_ADC3_Clock_Source_MX} {
	set val [get_property value ${PARAM_VALUE.ADC3_Clock_Source_MX}]
	set_property value $val ${MODELPARAM_VALUE.C_ADC3_Clock_Source_MX}
}
proc update_MODELPARAM_VALUE.C_DAC0_Clock_Source_MX {PARAM_VALUE.DAC0_Clock_Source_MX MODELPARAM_VALUE.C_DAC0_Clock_Source_MX} {
	set val [get_property value ${PARAM_VALUE.DAC0_Clock_Source_MX}]
	set_property value $val ${MODELPARAM_VALUE.C_DAC0_Clock_Source_MX}
}
proc update_MODELPARAM_VALUE.C_DAC1_Clock_Source_MX {PARAM_VALUE.DAC1_Clock_Source_MX MODELPARAM_VALUE.C_DAC1_Clock_Source_MX} {
	set val [get_property value ${PARAM_VALUE.DAC1_Clock_Source_MX}]
	set_property value $val ${MODELPARAM_VALUE.C_DAC1_Clock_Source_MX}
}
proc update_MODELPARAM_VALUE.C_DAC2_Clock_Source_MX {PARAM_VALUE.DAC2_Clock_Source_MX MODELPARAM_VALUE.C_DAC2_Clock_Source_MX} {
	set val [get_property value ${PARAM_VALUE.DAC2_Clock_Source_MX}]
	set_property value $val ${MODELPARAM_VALUE.C_DAC2_Clock_Source_MX}
}
proc update_MODELPARAM_VALUE.C_DAC3_Clock_Source_MX {PARAM_VALUE.DAC3_Clock_Source_MX MODELPARAM_VALUE.C_DAC3_Clock_Source_MX} {
	set val [get_property value ${PARAM_VALUE.DAC3_Clock_Source_MX}]
	set_property value $val ${MODELPARAM_VALUE.C_DAC3_Clock_Source_MX}
}

# --------------------- Update PARAM for Tile clock sources --------------------------------------------------------------
update_group {PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC1_PLL_Enable PARAM_VALUE.ADC1_Refclk_Freq PARAM_VALUE.ADC1_Sampling_Rate PARAM_VALUE.ADC1_Clock_Dist PARAM_VALUE.ADC0_Clock_Dist PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC0_Refclk_Freq PARAM_VALUE.ADC2_Clock_Dist PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC2_Sampling_Rate PARAM_VALUE.ADC2_PLL_Enable PARAM_VALUE.ADC2_Refclk_Freq PARAM_VALUE.ADC3_Clock_Dist PARAM_VALUE.ADC3_Enable PARAM_VALUE.ADC3_Sampling_Rate PARAM_VALUE.ADC3_PLL_Enable PARAM_VALUE.ADC3_Refclk_Freq PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC0_Refclk_Freq PARAM_VALUE.DAC1_Clock_Dist PARAM_VALUE.DAC1_Enable PARAM_VALUE.DAC1_Sampling_Rate PARAM_VALUE.DAC1_PLL_Enable PARAM_VALUE.DAC1_Refclk_Freq PARAM_VALUE.DAC2_Clock_Dist PARAM_VALUE.DAC2_Enable PARAM_VALUE.DAC2_Sampling_Rate PARAM_VALUE.DAC2_PLL_Enable PARAM_VALUE.DAC2_Refclk_Freq PARAM_VALUE.DAC3_Clock_Dist PARAM_VALUE.DAC3_Enable PARAM_VALUE.DAC3_Sampling_Rate PARAM_VALUE.DAC3_PLL_Enable PARAM_VALUE.DAC3_Refclk_Freq MODELPARAM_VALUE.C_IP_Type MODELPARAM_VALUE.C_RESERVED_3 MODELPARAM_VALUE.C_ADC0_Slices MODELPARAM_VALUE.C_ADC1_Slices MODELPARAM_VALUE.C_ADC2_Slices MODELPARAM_VALUE.C_ADC3_Slices PROJECT_PARAM.DEVICE} {PARAM_VALUE.ADC0_Clock_Source PARAM_VALUE.ADC1_Clock_Source PARAM_VALUE.ADC2_Clock_Source PARAM_VALUE.ADC3_Clock_Source PARAM_VALUE.DAC0_Clock_Source PARAM_VALUE.DAC1_Clock_Source PARAM_VALUE.DAC2_Clock_Source PARAM_VALUE.DAC3_Clock_Source} {
  set device ${PROJECT_PARAM.DEVICE}
  
  set num_of_adc [get_adc_tiles $device]
  set num_of_dac [get_dac_tiles $device]

  set source0     [get_property value ${PARAM_VALUE.ADC0_Clock_Source}]
  set source1     [get_property value ${PARAM_VALUE.ADC1_Clock_Source}]
  set source2     [get_property value ${PARAM_VALUE.ADC2_Clock_Source}]
  set source3     [get_property value ${PARAM_VALUE.ADC3_Clock_Source}]
  set source4     [get_property value ${PARAM_VALUE.DAC0_Clock_Source}]
  set source5     [get_property value ${PARAM_VALUE.DAC1_Clock_Source}]
  set source6     [get_property value ${PARAM_VALUE.DAC2_Clock_Source}]
  set source7     [get_property value ${PARAM_VALUE.DAC3_Clock_Source}]
  
  set tileOn0     [get_property value ${PARAM_VALUE.ADC0_Enable}]  
  set refclk0     [get_property value ${PARAM_VALUE.ADC0_Refclk_Freq}]
  set sampRate0   [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set pll0        [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]
  set dist0       [get_property value ${PARAM_VALUE.ADC0_Clock_Dist}]
  set slices0     [get_property value ${MODELPARAM_VALUE.C_ADC0_Slices}]
  set clkBond0    [get_clockBond 0 $device]

  set tileOn1     [get_property value ${PARAM_VALUE.ADC1_Enable}]  
  set refclk1     [get_property value ${PARAM_VALUE.ADC1_Refclk_Freq}]
  set sampRate1   [get_property value ${PARAM_VALUE.ADC1_Sampling_Rate}]
  set pll1        [get_property value ${PARAM_VALUE.ADC1_PLL_Enable}]
  set dist1       [get_property value ${PARAM_VALUE.ADC1_Clock_Dist}]
  set slices1     [get_property value ${MODELPARAM_VALUE.C_ADC1_Slices}]
  set clkBond1    [get_clockBond 1 $device]

  set tileOn2     [get_property value ${PARAM_VALUE.ADC2_Enable}]  
  set refclk2     [get_property value ${PARAM_VALUE.ADC2_Refclk_Freq}]
  set sampRate2   [get_property value ${PARAM_VALUE.ADC2_Sampling_Rate}]
  set pll2        [get_property value ${PARAM_VALUE.ADC2_PLL_Enable}]
  set dist2       [get_property value ${PARAM_VALUE.ADC2_Clock_Dist}]
  set slices2     [get_property value ${MODELPARAM_VALUE.C_ADC2_Slices}]
  set clkBond2    [get_clockBond 2 $device]

  set tileOn3     [get_property value ${PARAM_VALUE.ADC3_Enable}]  
  set refclk3     [get_property value ${PARAM_VALUE.ADC3_Refclk_Freq}]
  set sampRate3   [get_property value ${PARAM_VALUE.ADC3_Sampling_Rate}]
  set pll3        [get_property value ${PARAM_VALUE.ADC3_PLL_Enable}]
  set dist3       [get_property value ${PARAM_VALUE.ADC3_Clock_Dist}]
  set slices3     [get_property value ${MODELPARAM_VALUE.C_ADC3_Slices}]
  set clkBond3    [get_clockBond 3 $device]

  set tileOn4     [get_property value ${PARAM_VALUE.DAC0_Enable}]  
  set refclk4     [get_property value ${PARAM_VALUE.DAC0_Refclk_Freq}]
  set sampRate4   [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set pll4        [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]
  set dist4       [get_property value ${PARAM_VALUE.DAC0_Clock_Dist}]
  set clkBond4    [get_clockBond 4 $device]

  set tileOn5     [get_property value ${PARAM_VALUE.DAC1_Enable}]  
  set refclk5     [get_property value ${PARAM_VALUE.DAC1_Refclk_Freq}]
  set sampRate5   [get_property value ${PARAM_VALUE.DAC1_Sampling_Rate}]
  set pll5        [get_property value ${PARAM_VALUE.DAC1_PLL_Enable}]
  set dist5       [get_property value ${PARAM_VALUE.DAC1_Clock_Dist}]
  set clkBond5    [get_clockBond 5 $device]

  set tileOn6     [get_property value ${PARAM_VALUE.DAC2_Enable}]  
  set refclk6     [get_property value ${PARAM_VALUE.DAC2_Refclk_Freq}]
  set sampRate6   [get_property value ${PARAM_VALUE.DAC2_Sampling_Rate}]
  set pll6        [get_property value ${PARAM_VALUE.DAC2_PLL_Enable}]
  set dist6       [get_property value ${PARAM_VALUE.DAC2_Clock_Dist}]
  set clkBond6    [get_clockBond 6 $device]

  set tileOn7     [get_property value ${PARAM_VALUE.DAC3_Enable}]  
  set refclk7     [get_property value ${PARAM_VALUE.DAC3_Refclk_Freq}]
  set sampRate7   [get_property value ${PARAM_VALUE.DAC3_Sampling_Rate}]
  set pll7        [get_property value ${PARAM_VALUE.DAC3_PLL_Enable}]
  set dist7       [get_property value ${PARAM_VALUE.DAC3_Clock_Dist}]
  set clkBond7    [get_clockBond 7 $device]  
  set ipType      [get_property value ${MODELPARAM_VALUE.C_IP_Type}]
  set vnc_enables [get_property value ${MODELPARAM_VALUE.C_RESERVED_3}]
  set clock_route_en [get_vnc_en_full_clocking $ipType $vnc_enables]

  set clkDist    [get_metaparam_value "clkDist"]

  # ---------------- ADC 0 -----------------------
  set clkSrc0 [get_clkSource 0 $tileOn0 $refclk0 $dist0 $sampRate0 $pll0 $clkDist $clkBond0 $clock_route_en $num_of_adc $num_of_dac $slices0 $slices3]
  if {$tileOn0} {
    if {[lsearch -exact [lindex $clkSrc0 1] $source0] >= 0} {
      set_property range_value "$source0, [lindex $clkSrc0 1]" ${PARAM_VALUE.ADC0_Clock_Source}
    } else {
      set_property range [lindex $clkSrc0 1] ${PARAM_VALUE.ADC0_Clock_Source}
    }
  } else {
    set_property range_value "0, [lindex $clkSrc0 1]" ${PARAM_VALUE.ADC0_Clock_Source}
  }
  set_property enabled [lindex $clkSrc0 0] ${PARAM_VALUE.ADC0_Clock_Source}

  # ---------------- ADC 1 -----------------------
  set clkSrc1 [get_clkSource 1 $tileOn1 $refclk1 $dist1 $sampRate1 $pll1 $clkDist $clkBond1 $clock_route_en $num_of_adc $num_of_dac $slices1 $slices3]
  if {$tileOn1} {
    if {[lsearch -exact [lindex $clkSrc1 1] $source1] >= 0} {
      set_property range_value "$source1, [lindex $clkSrc1 1]" ${PARAM_VALUE.ADC1_Clock_Source}
    } else {
       set_property range [lindex $clkSrc1 1] ${PARAM_VALUE.ADC1_Clock_Source}
    }
  } else {
    set_property range_value "1, [lindex $clkSrc1 1]" ${PARAM_VALUE.ADC1_Clock_Source}
  }
  set_property enabled [lindex $clkSrc1 0] ${PARAM_VALUE.ADC1_Clock_Source}

  if {$num_of_adc > 2} {
    set clkSrc2 [get_clkSource 2 $tileOn2 $refclk2 $dist2 $sampRate2 $pll2 $clkDist $clkBond2 $clock_route_en $num_of_adc $num_of_dac $slices2 $slices3]
    # ---------------- ADC 2 -----------------------
    if {$tileOn2} {
      if {[lsearch -exact [lindex $clkSrc2 1] $source2] >= 0} {
        set_property range_value "$source2, [lindex $clkSrc2 1]" ${PARAM_VALUE.ADC2_Clock_Source}
      } else {
         set_property range [lindex $clkSrc2 1] ${PARAM_VALUE.ADC2_Clock_Source}
      }
    } else {
      set_property range_value "2, [lindex $clkSrc2 1]" ${PARAM_VALUE.ADC2_Clock_Source}
    }
    set_property enabled [lindex $clkSrc2 0] ${PARAM_VALUE.ADC2_Clock_Source}
  }

  if {$num_of_adc > 3} {
    # ---------------- ADC 3 -----------------------
    set clkSrc3 [get_clkSource 3 $tileOn3 $refclk3 $dist3 $sampRate3 $pll3 $clkDist $clkBond3 $clock_route_en $num_of_adc $num_of_dac $slices3 $slices3]
    if {$tileOn3} {
      if {[lsearch -exact [lindex $clkSrc3 1] $source3] >= 0} {
        set_property range_value "$source3, [lindex $clkSrc3 1]" ${PARAM_VALUE.ADC3_Clock_Source}
      } else {
         set_property range [lindex $clkSrc3 1] ${PARAM_VALUE.ADC3_Clock_Source}
      }
    } else {
      set_property range_value "3, [lindex $clkSrc3 1]" ${PARAM_VALUE.ADC3_Clock_Source}
    }
    set_property enabled [lindex $clkSrc3 0] ${PARAM_VALUE.ADC3_Clock_Source}
  }

  # ---------------- DAC 0 -----------------------
  set clkSrc4 [get_clkSource $num_of_adc $tileOn4 $refclk4 $dist4 $sampRate4 $pll4 $clkDist $clkBond4 $clock_route_en $num_of_adc $num_of_dac 4 4]
  if {$tileOn4} {
    if {[lsearch -exact [lindex $clkSrc4 1] $source4] >= 0} {
      set_property range_value "$source4, [lindex $clkSrc4 1]" ${PARAM_VALUE.DAC0_Clock_Source}
    } else {
      set_property range [lindex $clkSrc4 1] ${PARAM_VALUE.DAC0_Clock_Source}
    }
  } else {
    set_property range_value "$num_of_adc, [lindex $clkSrc4 1]" ${PARAM_VALUE.DAC0_Clock_Source}
  }
  set_property enabled [lindex $clkSrc4 0] ${PARAM_VALUE.DAC0_Clock_Source}

  # ---------------- DAC 1 -----------------------
  set clkSrc5 [get_clkSource [expr {$num_of_adc + 1}] $tileOn5 $refclk5 $dist5 $sampRate5 $pll5 $clkDist $clkBond5 $clock_route_en $num_of_adc $num_of_dac 4 4]
  if {$tileOn5} {
    if {[lsearch -exact [lindex $clkSrc5 1] $source5] >= 0} {
      set_property range_value "$source5, [lindex $clkSrc5 1]" ${PARAM_VALUE.DAC1_Clock_Source}
    } else {
      set_property range [lindex $clkSrc5 1] ${PARAM_VALUE.DAC1_Clock_Source}
    }
  } else {
    set_property range_value "[expr {$num_of_adc + 1}], [lindex $clkSrc5 1]" ${PARAM_VALUE.DAC1_Clock_Source}
  }
  set_property enabled [lindex $clkSrc5 0] ${PARAM_VALUE.DAC1_Clock_Source}

  if {$num_of_dac == 4} {
    # ---------------- DAC 2 -----------------------
    set clkSrc6 [get_clkSource [expr {$num_of_adc + 2}] $tileOn6 $refclk6 $dist6 $sampRate6 $pll6 $clkDist $clkBond6 $clock_route_en $num_of_adc $num_of_dac 4 4]
    if {$tileOn6} {
      if {[lsearch -exact [lindex $clkSrc6 1] $source6] >= 0} {
        set_property range_value "$source6, [lindex $clkSrc6 1]" ${PARAM_VALUE.DAC2_Clock_Source}
      } else {
        set_property range [lindex $clkSrc6 1] ${PARAM_VALUE.DAC2_Clock_Source}
      }
    } else {
      set_property range_value "[expr {$num_of_adc + 2}], [lindex $clkSrc6 1]" ${PARAM_VALUE.DAC2_Clock_Source}
    }
    set_property enabled [lindex $clkSrc6 0] ${PARAM_VALUE.DAC2_Clock_Source}
    
    # ---------------- DAC 3 -----------------------
    set clkSrc7 [get_clkSource [expr {$num_of_adc + 3}] $tileOn7 $refclk7 $dist7 $sampRate7 $pll7 $clkDist $clkBond7 $clock_route_en $num_of_adc $num_of_dac 4 4]
    if {$tileOn7} {
      if {[lsearch -exact [lindex $clkSrc7 1] $source7] >= 0} {
        set_property range_value "$source7, [lindex $clkSrc7 1]" ${PARAM_VALUE.DAC3_Clock_Source}
      } else {
        set_property range [lindex $clkSrc7 1] ${PARAM_VALUE.DAC3_Clock_Source}
      }
    } else {
      set_property range_value "[expr {$num_of_adc + 3}], [lindex $clkSrc7 1]" ${PARAM_VALUE.DAC3_Clock_Source}
    }
    set_property enabled [lindex $clkSrc7 0] ${PARAM_VALUE.DAC3_Clock_Source}
  }

}

validate_group {PARAM_VALUE.ADC0_Clock_Source PARAM_VALUE.ADC1_Clock_Source PARAM_VALUE.ADC2_Clock_Source PARAM_VALUE.ADC3_Clock_Source PARAM_VALUE.DAC0_Clock_Source PARAM_VALUE.DAC1_Clock_Source PARAM_VALUE.DAC2_Clock_Source PARAM_VALUE.DAC3_Clock_Source PARAM_VALUE.ADC0_Clock_Dist PARAM_VALUE.ADC1_Clock_Dist PARAM_VALUE.ADC2_Clock_Dist PARAM_VALUE.ADC3_Clock_Dist PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC1_Clock_Dist PARAM_VALUE.DAC2_Clock_Dist PARAM_VALUE.DAC3_Clock_Dist PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC1_Sampling_Rate PARAM_VALUE.ADC2_Sampling_Rate PARAM_VALUE.ADC3_Sampling_Rate PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC1_Sampling_Rate PARAM_VALUE.DAC2_Sampling_Rate PARAM_VALUE.DAC3_Sampling_Rate PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC3_Enable PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC1_Enable PARAM_VALUE.DAC2_Enable PARAM_VALUE.DAC3_Enable} {PARAM_VALUE.ADC0_Clock_Source PARAM_VALUE.ADC1_Clock_Source PARAM_VALUE.ADC2_Clock_Source PARAM_VALUE.ADC3_Clock_Source PARAM_VALUE.DAC0_Clock_Source PARAM_VALUE.DAC1_Clock_Source PARAM_VALUE.DAC2_Clock_Source PARAM_VALUE.DAC3_Clock_Source PROJECT_PARAM.DEVICE} {

  set device ${PROJECT_PARAM.DEVICE}
  set num_of_adc [get_adc_tiles $device]
  set num_of_dac [get_dac_tiles $device]
  
  set adcClkSrc0     [get_property value ${PARAM_VALUE.ADC0_Clock_Source}]
  set adcClkSrc1     [get_property value ${PARAM_VALUE.ADC1_Clock_Source}]
  set adcClkSrc2     [get_property value ${PARAM_VALUE.ADC2_Clock_Source}]
  set adcClkSrc3     [get_property value ${PARAM_VALUE.ADC3_Clock_Source}]
  set dacClkSrc0     [get_property value ${PARAM_VALUE.DAC0_Clock_Source}]
  set dacClkSrc1     [get_property value ${PARAM_VALUE.DAC1_Clock_Source}]
  set dacClkSrc2     [get_property value ${PARAM_VALUE.DAC2_Clock_Source}]
  set dacClkSrc3     [get_property value ${PARAM_VALUE.DAC3_Clock_Source}]
  set adc0_on        [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set adc1_on        [get_property value ${PARAM_VALUE.ADC1_Enable}]
  set adc2_on        [get_property value ${PARAM_VALUE.ADC2_Enable}]
  set adc3_on        [get_property value ${PARAM_VALUE.ADC3_Enable}]
  set dac0_on        [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set dac1_on        [get_property value ${PARAM_VALUE.DAC1_Enable}]
  set dac2_on        [get_property value ${PARAM_VALUE.DAC2_Enable}]
  set dac3_on        [get_property value ${PARAM_VALUE.DAC3_Enable}]
  set clkDist        [get_metaparam_value "clkDist"]
  set adcClkBond0    [get_clockBond 0 $device]
  set adcClkBond1    [get_clockBond 1 $device]
  set adcClkBond2    [get_clockBond 2 $device]
  set adcClkBond3    [get_clockBond 3 $device]
  set dacClkBond0    [get_clockBond 4 $device]
  set dacClkBond1    [get_clockBond 5 $device]
  set dacClkBond2    [get_clockBond 6 $device]
  set dacClkBond3    [get_clockBond 7 $device]

  set result0 [validate_clkSrc 0 $adcClkSrc0 $clkDist $adcClkBond0 $adc0_on]
  set result1 [validate_clkSrc 1 $adcClkSrc1 $clkDist $adcClkBond1 $adc1_on]
  if {$num_of_adc > 2} {
    set result2 [validate_clkSrc 2 $adcClkSrc2 $clkDist $adcClkBond2 $adc2_on]
  } else {
    set result2 0
  }
  if {$num_of_adc > 3} {
    set result3 [validate_clkSrc 3 $adcClkSrc3 $clkDist $adcClkBond3 $adc3_on]
  } else {
    set result3 0
  }

  set result4 [validate_clkSrc $num_of_adc $dacClkSrc0 $clkDist $dacClkBond0 $dac0_on]
  set result5 [validate_clkSrc [expr {$num_of_adc + 1}] $dacClkSrc1 $clkDist $dacClkBond1 $dac1_on]
  if {$num_of_dac == 4} {
    set result6 [validate_clkSrc [expr {$num_of_adc + 2}] $dacClkSrc2 $clkDist $dacClkBond2 $dac2_on]
    set result7 [validate_clkSrc [expr {$num_of_adc + 3}] $dacClkSrc3 $clkDist $dacClkBond3 $dac3_on]
  } else {
    set result6 0
    set result7 0
  }

  if {$result0 == 1} {
    set_property errmsg "Invalid configuration. Neighbouring Tile is not using the same Clock Source. Tile hopping is not allowed." ${PARAM_VALUE.ADC0_Clock_Source}
  } elseif {$result0 == 2} {
    set_property errmsg "Invalid configuration. Selected Tile is not distributing a clock." ${PARAM_VALUE.ADC0_Clock_Source}
  } elseif {$result0 == 3} {
    set_property errmsg "Invalid configuration. Tile does not have a clock." ${PARAM_VALUE.ADC0_Clock_Source}
  }
  
  if {$result1 == 1} {
    set_property errmsg "Invalid configuration. Neighbouring Tile is not using the same Clock Source. Tile hopping is not allowed." ${PARAM_VALUE.ADC1_Clock_Source}
  } elseif {$result1 == 2} {
    set_property errmsg "Invalid configuration. Selected Tile is not distributing a clock." ${PARAM_VALUE.ADC1_Clock_Source}
  } elseif {$result1 == 3} {
    set_property errmsg "Invalid configuration. Tile does not have a clock." ${PARAM_VALUE.ADC1_Clock_Source}
  }
  
  if {$result2 == 1} {
    set_property errmsg "Invalid configuration. Neighbouring Tile is not using the same Clock Source. Tile hopping is not allowed." ${PARAM_VALUE.ADC2_Clock_Source}
  } elseif {$result2 == 2} {
    set_property errmsg "Invalid configuration. Selected Tile is not distributing a clock." ${PARAM_VALUE.ADC2_Clock_Source}
  } elseif {$result2 == 3} {
    set_property errmsg "Invalid configuration. Tile does not have a clock." ${PARAM_VALUE.ADC2_Clock_Source}
  }
  
  if {$result3 == 1} {
    set_property errmsg "Invalid configuration. Neighbouring Tile is not using the same Clock Source. Tile hopping is not allowed." ${PARAM_VALUE.ADC3_Clock_Source}
  } elseif {$result3 == 2} {
    set_property errmsg "Invalid configuration. Selected Tile is not distributing a clock." ${PARAM_VALUE.ADC3_Clock_Source}
  } elseif {$result3 == 3} {
    set_property errmsg "Invalid configuration. Tile does not have a clock." ${PARAM_VALUE.ADC3_Clock_Source}
  }
  
  if {$result4 == 1} {
    set_property errmsg "Invalid configuration. Neighbouring Tile is not using the same Clock Source. Tile hopping is not allowed." ${PARAM_VALUE.DAC0_Clock_Source}
  } elseif {$result4 == 2} {
    set_property errmsg "Invalid configuration. Selected Tile is not distributing a clock." ${PARAM_VALUE.DAC0_Clock_Source}
  } elseif {$result4 == 3} {
    set_property errmsg "Invalid configuration. Tile does not have a clock." ${PARAM_VALUE.DAC0_Clock_Source}
  }
  
  if {$result5 == 1} {
    set_property errmsg "Invalid configuration. Neighbouring Tile is not using the same Clock Source. Tile hopping is not allowed." ${PARAM_VALUE.DAC1_Clock_Source}
  } elseif {$result5 == 2} {
    set_property errmsg "Invalid configuration. Selected Tile is not distributing a clock." ${PARAM_VALUE.DAC1_Clock_Source}
  } elseif {$result5 == 3} {
    set_property errmsg "Invalid configuration. Tile does not have a clock." ${PARAM_VALUE.DAC1_Clock_Source}
  }
  
  if {$result6 == 1} {
    set_property errmsg "Invalid configuration. Neighbouring Tile is not using the same Clock Source. Tile hopping is not allowed." ${PARAM_VALUE.DAC2_Clock_Source}
  } elseif {$result6 == 2} {
    set_property errmsg "Invalid configuration. Selected Tile is not distributing a clock." ${PARAM_VALUE.DAC2_Clock_Source}
  } elseif {$result6 == 3} {
    set_property errmsg "Invalid configuration. Tile does not have a clock." ${PARAM_VALUE.DAC2_Clock_Source}
  }
  
  if {$result7 == 1} {
    set_property errmsg "Invalid configuration. Neighbouring Tile is not using the same Clock Source. Tile hopping is not allowed." ${PARAM_VALUE.DAC3_Clock_Source}
  } elseif {$result7 == 2} {
    set_property errmsg "Invalid configuration. Selected Tile is not distributing a clock." ${PARAM_VALUE.DAC3_Clock_Source}
  } elseif {$result7 == 3} {
    set_property errmsg "Invalid configuration. Tile does not have a clock." ${PARAM_VALUE.DAC3_Clock_Source}
  }

  return true
}

proc update_clkDist  {IPINST PARAM_VALUE.ADC0_Clock_Source PARAM_VALUE.ADC1_Clock_Source PARAM_VALUE.ADC2_Clock_Source PARAM_VALUE.ADC3_Clock_Source PARAM_VALUE.DAC0_Clock_Source PARAM_VALUE.DAC1_Clock_Source PARAM_VALUE.DAC2_Clock_Source PARAM_VALUE.DAC3_Clock_Source
	                  PARAM_VALUE.ADC0_Refclk_Freq PARAM_VALUE.ADC1_Refclk_Freq PARAM_VALUE.ADC2_Refclk_Freq PARAM_VALUE.ADC3_Refclk_Freq PARAM_VALUE.DAC0_Refclk_Freq PARAM_VALUE.DAC1_Refclk_Freq PARAM_VALUE.DAC2_Refclk_Freq PARAM_VALUE.DAC3_Refclk_Freq
                      PARAM_VALUE.ADC0_PLL_Enable PARAM_VALUE.ADC1_PLL_Enable PARAM_VALUE.ADC2_PLL_Enable PARAM_VALUE.ADC3_PLL_Enable PARAM_VALUE.DAC0_PLL_Enable PARAM_VALUE.DAC1_PLL_Enable PARAM_VALUE.DAC2_PLL_Enable PARAM_VALUE.DAC3_PLL_Enable
                      PARAM_VALUE.ADC0_Enable PARAM_VALUE.ADC1_Enable PARAM_VALUE.ADC2_Enable PARAM_VALUE.ADC3_Enable PARAM_VALUE.DAC0_Enable PARAM_VALUE.DAC1_Enable PARAM_VALUE.DAC2_Enable PARAM_VALUE.DAC3_Enable
                      PARAM_VALUE.ADC0_Sampling_Rate PARAM_VALUE.ADC1_Sampling_Rate PARAM_VALUE.ADC2_Sampling_Rate PARAM_VALUE.ADC3_Sampling_Rate PARAM_VALUE.DAC0_Sampling_Rate PARAM_VALUE.DAC1_Sampling_Rate PARAM_VALUE.DAC2_Sampling_Rate PARAM_VALUE.DAC3_Sampling_Rate
                      PARAM_VALUE.ADC0_Clock_Dist PARAM_VALUE.ADC1_Clock_Dist PARAM_VALUE.ADC2_Clock_Dist PARAM_VALUE.ADC3_Clock_Dist PARAM_VALUE.DAC0_Clock_Dist PARAM_VALUE.DAC1_Clock_Dist PARAM_VALUE.DAC2_Clock_Dist PARAM_VALUE.DAC3_Clock_Dist PROJECT_PARAM.DEVICE} {

  set device ${PROJECT_PARAM.DEVICE}
  set num_of_adc [get_adc_tiles $device]
  set num_of_dac [get_dac_tiles $device]

  set adc0_src     [get_property value ${PARAM_VALUE.ADC0_Clock_Source}]
  set adc1_src     [get_property value ${PARAM_VALUE.ADC1_Clock_Source}]
  set adc2_src     [get_property value ${PARAM_VALUE.ADC2_Clock_Source}]
  set adc3_src     [get_property value ${PARAM_VALUE.ADC3_Clock_Source}]
  set dac0_src     [get_property value ${PARAM_VALUE.DAC0_Clock_Source}]
  set dac1_src     [get_property value ${PARAM_VALUE.DAC1_Clock_Source}]
  set dac2_src     [get_property value ${PARAM_VALUE.DAC2_Clock_Source}]
  set dac3_src     [get_property value ${PARAM_VALUE.DAC3_Clock_Source}]
  
  set adc0_on      [get_property value ${PARAM_VALUE.ADC0_Enable}]
  set adc0_rate    [get_property value ${PARAM_VALUE.ADC0_Sampling_Rate}]
  set adc0_refclk  [get_property value ${PARAM_VALUE.ADC0_Refclk_Freq}]
  set adc0_pll     [get_property value ${PARAM_VALUE.ADC0_PLL_Enable}]  
  set adc0_dist    [get_property value ${PARAM_VALUE.ADC0_Clock_Dist}]
  set adc1_on      [get_property value ${PARAM_VALUE.ADC1_Enable}]
  set adc1_rate    [get_property value ${PARAM_VALUE.ADC1_Sampling_Rate}]
  set adc1_refclk  [get_property value ${PARAM_VALUE.ADC1_Refclk_Freq}]
  set adc1_pll     [get_property value ${PARAM_VALUE.ADC1_PLL_Enable}]  
  set adc1_dist    [get_property value ${PARAM_VALUE.ADC1_Clock_Dist}]
  set adc2_on      [get_property value ${PARAM_VALUE.ADC2_Enable}]
  set adc2_rate    [get_property value ${PARAM_VALUE.ADC2_Sampling_Rate}]
  set adc2_refclk  [get_property value ${PARAM_VALUE.ADC2_Refclk_Freq}]
  set adc2_pll     [get_property value ${PARAM_VALUE.ADC2_PLL_Enable}]  
  set adc2_dist    [get_property value ${PARAM_VALUE.ADC2_Clock_Dist}]
  set adc3_on      [get_property value ${PARAM_VALUE.ADC3_Enable}]
  set adc3_rate    [get_property value ${PARAM_VALUE.ADC3_Sampling_Rate}]
  set adc3_refclk  [get_property value ${PARAM_VALUE.ADC3_Refclk_Freq}]
  set adc3_pll     [get_property value ${PARAM_VALUE.ADC3_PLL_Enable}]  
  set adc3_dist    [get_property value ${PARAM_VALUE.ADC3_Clock_Dist}]
  set dac0_on      [get_property value ${PARAM_VALUE.DAC0_Enable}]
  set dac0_rate    [get_property value ${PARAM_VALUE.DAC0_Sampling_Rate}]
  set dac0_refclk  [get_property value ${PARAM_VALUE.DAC0_Refclk_Freq}]
  set dac0_pll     [get_property value ${PARAM_VALUE.DAC0_PLL_Enable}]  
  set dac0_dist    [get_property value ${PARAM_VALUE.DAC0_Clock_Dist}]
  set dac1_on      [get_property value ${PARAM_VALUE.DAC1_Enable}]
  set dac1_rate    [get_property value ${PARAM_VALUE.DAC1_Sampling_Rate}]
  set dac1_refclk  [get_property value ${PARAM_VALUE.DAC1_Refclk_Freq}]
  set dac1_pll     [get_property value ${PARAM_VALUE.DAC1_PLL_Enable}]  
  set dac1_dist    [get_property value ${PARAM_VALUE.DAC1_Clock_Dist}]
  set dac2_on      [get_property value ${PARAM_VALUE.DAC2_Enable}]
  set dac2_rate    [get_property value ${PARAM_VALUE.DAC2_Sampling_Rate}]
  set dac2_refclk  [get_property value ${PARAM_VALUE.DAC2_Refclk_Freq}]
  set dac2_pll     [get_property value ${PARAM_VALUE.DAC2_PLL_Enable}]  
  set dac2_dist    [get_property value ${PARAM_VALUE.DAC2_Clock_Dist}]
  set dac3_on      [get_property value ${PARAM_VALUE.DAC3_Enable}]
  set dac3_rate    [get_property value ${PARAM_VALUE.DAC3_Sampling_Rate}]
  set dac3_refclk  [get_property value ${PARAM_VALUE.DAC3_Refclk_Freq}]
  set dac3_pll     [get_property value ${PARAM_VALUE.DAC3_PLL_Enable}]  
  set dac3_dist    [get_property value ${PARAM_VALUE.DAC3_Clock_Dist}]

  dict set clkDistDict converter 0 settings [dict create en $adc0_on sampRate $adc0_rate refclk $adc0_refclk pll $adc0_pll src $adc0_src dist $adc0_dist]
  dict set clkDistDict converter 1 settings [dict create en $adc1_on sampRate $adc1_rate refclk $adc1_refclk pll $adc1_pll src $adc1_src dist $adc1_dist]
  if {$num_of_adc > 2} {
    dict set clkDistDict converter 2 settings [dict create en $adc2_on sampRate $adc2_rate refclk $adc2_refclk pll $adc2_pll src $adc2_src dist $adc2_dist]
  }
  if {$num_of_adc > 3} {
    dict set clkDistDict converter 3 settings [dict create en $adc3_on sampRate $adc3_rate refclk $adc3_refclk pll $adc3_pll src $adc3_src dist $adc3_dist]
  }
  dict set clkDistDict converter $num_of_adc settings [dict create en $dac0_on sampRate $dac0_rate refclk $dac0_refclk pll $dac0_pll src $dac0_src dist $dac0_dist]
  dict set clkDistDict converter [expr {$num_of_adc + 1}] settings [dict create en $dac1_on sampRate $dac1_rate refclk $dac1_refclk pll $dac1_pll src $dac1_src dist $dac1_dist]
  if {$num_of_dac == 4} {
    dict set clkDistDict converter [expr {$num_of_adc + 2}] settings [dict create en $dac2_on sampRate $dac2_rate refclk $dac2_refclk pll $dac2_pll src $dac2_src dist $dac2_dist]
    dict set clkDistDict converter [expr {$num_of_adc + 3}] settings [dict create en $dac3_on sampRate $dac3_rate refclk $dac3_refclk pll $dac3_pll src $dac3_src dist $dac3_dist]
  }

  # send_dbg_msg 1 "The returned dict is: $clkDistDict"
  return [set clkDist $clkDistDict]
}

proc update_dac0_mode  {IPINST PARAM_VALUE.DAC_Slice00_Enable PARAM_VALUE.DAC_Slice01_Enable PARAM_VALUE.DAC_Slice02_Enable PARAM_VALUE.DAC_Slice03_Enable PARAM_VALUE.DAC_Mode00 PARAM_VALUE.DAC_Mode01 PARAM_VALUE.DAC_Mode02 PARAM_VALUE.DAC_Mode03 PROJECT_PARAM.DEVICE} {
  set dac0_on      [get_property value ${PARAM_VALUE.DAC_Slice00_Enable}]
  set dac1_on      [get_property value ${PARAM_VALUE.DAC_Slice01_Enable}]
  set dac2_on      [get_property value ${PARAM_VALUE.DAC_Slice02_Enable}]
  set dac3_on      [get_property value ${PARAM_VALUE.DAC_Slice03_Enable}]
  set dac0_mode    [get_property value ${PARAM_VALUE.DAC_Mode00}]
  set dac1_mode    [get_property value ${PARAM_VALUE.DAC_Mode01}]
  set dac2_mode    [get_property value ${PARAM_VALUE.DAC_Mode02}]
  set dac3_mode    [get_property value ${PARAM_VALUE.DAC_Mode03}]


  dict set dataPathMode converter 0 settings [dict create en $dac0_on mode $dac0_mode]
  dict set dataPathMode converter 1 settings [dict create en $dac1_on mode $dac1_mode]
  dict set dataPathMode converter 2 settings [dict create en $dac2_on mode $dac2_mode]
  dict set dataPathMode converter 3 settings [dict create en $dac3_on mode $dac3_mode]

  return [set dac0_mode $dataPathMode]
}

proc update_dac1_mode  {IPINST PARAM_VALUE.DAC_Slice10_Enable PARAM_VALUE.DAC_Slice11_Enable PARAM_VALUE.DAC_Slice12_Enable PARAM_VALUE.DAC_Slice13_Enable PARAM_VALUE.DAC_Mode10 PARAM_VALUE.DAC_Mode11 PARAM_VALUE.DAC_Mode12 PARAM_VALUE.DAC_Mode13 PROJECT_PARAM.DEVICE} {
  set dac0_on      [get_property value ${PARAM_VALUE.DAC_Slice10_Enable}]
  set dac1_on      [get_property value ${PARAM_VALUE.DAC_Slice11_Enable}]
  set dac2_on      [get_property value ${PARAM_VALUE.DAC_Slice12_Enable}]
  set dac3_on      [get_property value ${PARAM_VALUE.DAC_Slice13_Enable}]
  set dac0_mode    [get_property value ${PARAM_VALUE.DAC_Mode10}]
  set dac1_mode    [get_property value ${PARAM_VALUE.DAC_Mode11}]
  set dac2_mode    [get_property value ${PARAM_VALUE.DAC_Mode12}]
  set dac3_mode    [get_property value ${PARAM_VALUE.DAC_Mode13}]


  dict set dataPathMode converter 0 settings [dict create en $dac0_on mode $dac0_mode]
  dict set dataPathMode converter 1 settings [dict create en $dac1_on mode $dac1_mode]
  dict set dataPathMode converter 2 settings [dict create en $dac2_on mode $dac2_mode]
  dict set dataPathMode converter 3 settings [dict create en $dac3_on mode $dac3_mode]

  return [set dac1_mode $dataPathMode]
}

proc update_dac2_mode  {IPINST PARAM_VALUE.DAC_Slice20_Enable PARAM_VALUE.DAC_Slice21_Enable PARAM_VALUE.DAC_Slice22_Enable PARAM_VALUE.DAC_Slice23_Enable PARAM_VALUE.DAC_Mode20 PARAM_VALUE.DAC_Mode21 PARAM_VALUE.DAC_Mode22 PARAM_VALUE.DAC_Mode23 PROJECT_PARAM.DEVICE} {
  set dac0_on      [get_property value ${PARAM_VALUE.DAC_Slice20_Enable}]
  set dac1_on      [get_property value ${PARAM_VALUE.DAC_Slice21_Enable}]
  set dac2_on      [get_property value ${PARAM_VALUE.DAC_Slice22_Enable}]
  set dac3_on      [get_property value ${PARAM_VALUE.DAC_Slice23_Enable}]
  set dac0_mode    [get_property value ${PARAM_VALUE.DAC_Mode20}]
  set dac1_mode    [get_property value ${PARAM_VALUE.DAC_Mode21}]
  set dac2_mode    [get_property value ${PARAM_VALUE.DAC_Mode22}]
  set dac3_mode    [get_property value ${PARAM_VALUE.DAC_Mode23}]


  dict set dataPathMode converter 0 settings [dict create en $dac0_on mode $dac0_mode]
  dict set dataPathMode converter 1 settings [dict create en $dac1_on mode $dac1_mode]
  dict set dataPathMode converter 2 settings [dict create en $dac2_on mode $dac2_mode]
  dict set dataPathMode converter 3 settings [dict create en $dac3_on mode $dac3_mode]

  return [set dac2_mode $dataPathMode]
}

proc update_dac3_mode  {IPINST PARAM_VALUE.DAC_Slice30_Enable PARAM_VALUE.DAC_Slice31_Enable PARAM_VALUE.DAC_Slice32_Enable PARAM_VALUE.DAC_Slice33_Enable PARAM_VALUE.DAC_Mode30 PARAM_VALUE.DAC_Mode31 PARAM_VALUE.DAC_Mode32 PARAM_VALUE.DAC_Mode33 PROJECT_PARAM.DEVICE} {
  set dac0_on      [get_property value ${PARAM_VALUE.DAC_Slice30_Enable}]
  set dac1_on      [get_property value ${PARAM_VALUE.DAC_Slice31_Enable}]
  set dac2_on      [get_property value ${PARAM_VALUE.DAC_Slice32_Enable}]
  set dac3_on      [get_property value ${PARAM_VALUE.DAC_Slice33_Enable}]
  set dac0_mode    [get_property value ${PARAM_VALUE.DAC_Mode30}]
  set dac1_mode    [get_property value ${PARAM_VALUE.DAC_Mode31}]
  set dac2_mode    [get_property value ${PARAM_VALUE.DAC_Mode32}]
  set dac3_mode    [get_property value ${PARAM_VALUE.DAC_Mode33}]


  dict set dataPathMode converter 0 settings [dict create en $dac0_on mode $dac0_mode]
  dict set dataPathMode converter 1 settings [dict create en $dac1_on mode $dac1_mode]
  dict set dataPathMode converter 2 settings [dict create en $dac2_on mode $dac2_mode]
  dict set dataPathMode converter 3 settings [dict create en $dac3_on mode $dac3_mode]

  return [set dac3_mode $dataPathMode]
}

proc panel_name {PARAM_VALUE.ADDACONFIG} {
	set ADDAConfig [get_property value ${PARAM_VALUE.ADDACONFIG}]
	if {$ADDAConfig == 1} {
		set str "<font color=black><b> ADC 1 </b></font>"
		return $str
	} else {
		set str "<font color=black><b> ADC 2 </b></font>"
		return $str
	}
}
