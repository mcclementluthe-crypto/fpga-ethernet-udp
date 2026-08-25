###############################################################################
# create a variable namespace. When this file is sourced the set below stores
# the path to this script. This can be used to locate all associated scripts.
###############################################################################
namespace eval ::xtsa::gbl {}
set ::xtsa::gbl::dir [file dirname [file normalize [info script]]]

###############################################################################
# API namespace
# Created to break reduce the number of common calls
###############################################################################
namespace eval ::xtsa::api {
  package require yaml

  proc returnDirectoryOfSourceFile { } {
    return ${::xtsa::gbl::dir}
  }

  proc returnDatetime_humanReadable {  } {
    return [ clock format [clock seconds] -format {%Y/%m/%d %H:%M:%S} ]
  }
}

###############################################################################
# Separate namespace for all sub calls. Basically this means that the namespace
# auto-complete is not as cluttered.
# Add all general purpose stuff in here
###############################################################################
namespace eval ::xtsa::bin {

  proc ifDirNotExistsCreate { dirPath } {
    if { ! [file exists $dirPath] } {
      file mkdir $dirPath
    }
  }

  proc slurpFileRetString { fileName } {
    return [ readAndProcessFile $fileName  "doNothing" "" ]
  }

  ##-------------------------------------------------------------------------
  ## Pass a file in, read it line by line and then apply the passed proc to
  ## this line. Optional arguments can also be passed.
  ## for a working example us the following, loading the script first.
  ##-------------------------------------------------------------------------
  proc readAndProcessFile { fileNameIn procToCallOnlineOfData optionalArgs} {
    set returnString ""
    if { [ file exists  $fileNameIn ] } {
      # puts "Slurping $fileNameIn for processing with proc: $procToCallOnlineOfData $optionalArgs"
      #  Slurp up the data file
      set fp [open $fileNameIn r]
      set file_data [read $fp]
      close $fp

      #  Process data file
      set data [split $file_data "\n"]
      foreach line $data {
        # do some line processing here
        append returnString [ $procToCallOnlineOfData $line $optionalArgs ]
      }
    } else {
      puts "Cannot open filename $fileNameIn, assuming we didn't need to."
    }
    return $returnString
  }

  ##-------------------------------------------------------------------------
  ## Basic example to indicate proc is being called on the incoming line data
  ## returns modified string.
  ##-------------------------------------------------------------------------
  proc doNothing { line optionalArgs } {
    return "$line\n";
  }

  ##-------------------------------------------------------------------------
  ## Basic example to search in file for key value pair
  ##-------------------------------------------------------------------------
  proc searchForKeyVal { line optionalArgs } {
    append optionalArgs {\s+(.+)}
    #    puts "--processed--  $line searching for $optionalArgs\n"
    if { [regexp ${optionalArgs} $line matchingLine matchingValue] } {
      #      puts "--got--  $line searching for $optionalArgs\n"
      return $matchingValue
    } else {
      return ""
    }
  }

  ##-------------------------------------------------------------------------
  ## Does what it says on the tin.
  ##-------------------------------------------------------------------------
  proc writeStringToFile { filename returnString } {

    # open the filename for writing
    set fileId [open $filename "w"]
    # send the data to the file -
    #  failure to add '-nonewline' will result in an extra newline
    # at the end of the file
    puts -nonewline $fileId $returnString
    # close the file, ensuring the data is written out before you continue
    #  with processing.
    close $fileId

  }

}

#################################################################################
## Procs to add and remove AMS raw SVP files
#################################################################################
proc hide_rfams_add_file_if_exists { add local_file } {
   if { [file exists $local_file] } {
      if { $add } {
         puts "Adding $local_file"
         add_files $local_file
      } else {
         puts "Removing $local_file"
         remove_files $local_file
      }
   }
}

proc hide_rfams_does_file_exist { local_file } {
   if { [file exists $local_file] } {
      return "\"$local_file\" \\\n"
   } else {
      return ""
   }
}

## Add the AMS files if required
proc hide_rfams_fileset {add} {
   foreach lPath [ split $::env(RDI_DATADIR) {:} ] {

      hide_rfams_add_file_if_exists $add ${lPath}/secureip/hsdac/hsdac_001.svp
      hide_rfams_add_file_if_exists $add ${lPath}/secureip/hsdac/hsdac_002.svp
      hide_rfams_add_file_if_exists $add ${lPath}/secureip/hsadc/hsadc_001.svp
      hide_rfams_add_file_if_exists $add ${lPath}/secureip/hsadc/hsadc_002.svp

   }

   set_property top demo_tb            [get_filesets sim_1]
   set_property top_lib xil_defaultlib [get_filesets sim_1]
}

## Add the AMS files if required
proc rfams_add_to_fileset {} {
      hide_rfams_fileset 1
}

proc rfams_remove_from_fileset {} {
      # hide_rfams_fileset 0
   foreach svpFile [get_files -regexp -filter {NAME =~ {.+\.svp$}}] {
      puts $svpFile
      remove_files $svpFile
   }
}

#################################################################################
## Setup defines for differnt simulators
#################################################################################

#################################################################################
## Set Clibs for Questa and enable RFAMS models
#################################################################################
proc rfams_final_ip_sim_setup {} {
   puts "Setting Questa as the default simulator"
   set_property target_simulator Questa [current_project]

}

#################################################################################
## Set Clibs for Questa and enable RFAMS models
#################################################################################
proc rfams_setup_sim_for_questa {} {
   puts "Setting Questa as the default simulator"
   set_property target_simulator Questa [current_project]
   
   puts "Adding model `defines"

   lappend defines_list USE_QUESTA
   lappend defines_list USE_WRAPPER_FOR_SIM

   lappend defines_list XIL_HSDAC_REAL_PORT
   lappend defines_list XIL_HSDAC_HSDAC_RNM_PORT
   lappend defines_list XIL_HSDAC_HSADC_RNM_PORT

   lappend defines_list XIL_HSADC_REAL_PORT
   lappend defines_list XIL_HSADC_HSADC_RNM_PORT
   lappend defines_list XIL_HSADC_HSDAC_RNM_PORT

   set_property verilog_define $defines_list [get_filesets sim_1]
   set_property sim.use_ip_compiled_libs 0 [current_project]
}

#################################################################################
## For XSim there is no compiles model and the RTL will not compile. 
#################################################################################
proc rfams_setup_sim_for_xsim {} {
   puts "Setting XSim as the default simulator"
   set_property target_simulator xsim [current_project]
   
   puts "Adding model `defines"

   lappend defines_list USE_WRAPPER_FOR_SIM

   lappend defines_list XIL_HSDAC_REAL_PORT
   lappend defines_list XIL_HSDAC_HSDAC_RNM_PORT
   lappend defines_list XIL_HSDAC_HSADC_RNM_PORT

   lappend defines_list XIL_HSADC_REAL_PORT
   lappend defines_list XIL_HSADC_HSADC_RNM_PORT
   lappend defines_list XIL_HSADC_HSDAC_RNM_PORT

   set_property verilog_define $defines_list [get_filesets sim_1]
 #   set_property verilog_define {XIL_HSDAC_REAL_PORT XIL_HSDAC_HSDAC_RNM_PORT XIL_HSDAC_HSADC_RNM_PORT} [get_filesets sim_1]

}

#################################################################################
## For Ius there is no compiles model and the RTL will not compile. 
#################################################################################
proc rfams_setup_sim_for_ius {} {
   puts "Setting XSim as the default simulator"
   set_property target_simulator IES [current_project]

   puts "Adding model `defines"

   lappend defines_list USE_QUESTA
   lappend defines_list USE_WRAPPER_FOR_SIM

   lappend defines_list XIL_HSDAC_REAL_PORT
   lappend defines_list XIL_HSDAC_HSDAC_RNM_PORT
   lappend defines_list XIL_HSDAC_HSADC_RNM_PORT

   lappend defines_list XIL_HSADC_REAL_PORT
   lappend defines_list XIL_HSADC_HSADC_RNM_PORT
   lappend defines_list XIL_HSADC_HSDAC_RNM_PORT

   set_property verilog_define $defines_list [get_filesets sim_1]
 #   set_property verilog_define {XIL_HSDAC_REAL_PORT XIL_HSDAC_HSDAC_RNM_PORT XIL_HSDAC_HSADC_RNM_PORT} [get_filesets sim_1]

}

###################################################################################
## Workaroud to generate compile script for svp compile 
#################################################################################
proc test_gd_ports {} {
   set p_connections 16
   set p_connection_width 14
   for {set i 0} {$i<[expr $p_connections>>1]} {incr i} {
      puts "[ expr ($p_connection_width*(($i<<1)+1))-1]:[expr ($p_connection_width*($i<<1))]"
      puts "[ expr ($p_connection_width*(($i<<1)+2))-1]:[expr ($p_connection_width*(($i<<1)+1))]"
   }
}

## Add the AMS files if required
proc hide_rfams_find_svp {} {
   set retStr ""
   foreach lPath [ split $::env(RDI_DATADIR) {:} ] {

      append retStr [hide_rfams_does_file_exist "${lPath}/secureip/hsdac/hsdac_001.svp"] 
      append retStr [hide_rfams_does_file_exist "${lPath}/secureip/hsdac/hsdac_002.svp"]
      append retStr [hide_rfams_does_file_exist "${lPath}/secureip/hsadc/hsadc_001.svp"]
      append retStr [hide_rfams_does_file_exist "${lPath}/secureip/hsadc/hsadc_002.svp"]

   }
   return $retStr
}

## Best I can offer at the momemt
proc rfams_svp_workaround {} {

   foreach iptype [get_ips] { 
      set ipDef [get_property IPDEF [get_ips $iptype]]
      puts "IPDEF =  $ipDef"

      if { [regexp {usp_rf_data_converter} $ipDef]} {

         puts "IP is RFAMS, manual override of sim script"

         #set simDir [get_property DIRECTORY [get_projects]]/[get_projects].sim/sim_1/behav

         #set compileFile "${simDir}/demo_tb_compile.do"

         #puts $compileFile

         set fileStr [hide_rfams_find_svp]

         puts $fileStr

         #set comContent [::xtsa::bin::slurpFileRetString $compileFile ]
         set comContent ""
         append comContent "vlog -64 -incr -work xil_defaultlib  \\\n"
         append comContent "+define+USE_QUESTA= \\\n"
         append comContent "+define+XIL_HSDAC_REAL_PORT= \\\n"
         append comContent "+define+XIL_HSDAC_HSDAC_RNM_PORT= \\\n"
         append comContent "+define+XIL_HSDAC_HSADC_RNM_PORT= \\\n"
         append comContent "+define+XIL_HSADC_REAL_PORT= \\\n"
         append comContent "+define+XIL_HSADC_HSADC_RNM_PORT= \\\n"
         append comContent "+define+XIL_HSADC_HSDAC_RNM_PORT=  \\\n"
         append comContent $fileStr
         append comContent "\n"
         append comContent "\n"

         puts $comContent

         foreach simDir [get_property DIRECTORY [get_projects]] {
            set compileFile "${simDir}/demo_tb_compile.do.lib.do"
            puts "Writing SVP compile command to $compileFile"
            ::xtsa::bin::writeStringToFile ${compileFile} $comContent
         }
      }
   }
}

## Best I can offer at the momemt
proc rfams_svp_workaround_ius {} {

   set comContent "#!/bin/bash -f
ncvlog -64bit -logfile ncvlog.log -update -SV \\
-define \"XIL_HSDAC_REAL_PORT=\" \\
-define \"XIL_HSDAC_HSDAC_RNM_PORT=\" \\
-define \"XIL_HSDAC_HSADC_RNM_PORT=\" \\
-define \"XIL_HSADC_REAL_PORT=\" \\
-define \"XIL_HSADC_HSADC_RNM_PORT=\" \\
-define \"XIL_HSADC_HSDAC_RNM_PORT=\" \\
-work xil_defaultlib
"
   foreach simDir [get_property DIRECTORY [get_projects]] {
      set compileFile "${simDir}/demo_tb_compile.nc.lib.scr"
      puts "Writing SVP compile command to $compileFile"
      ::xtsa::bin::writeStringToFile ${compileFile} $comContent
   }

}

proc rfams_parts {} {
  foreach pName [get_parts -regexp -filter { NAME =~ {x.+zu(?:21|23|25|27|28|29|39)dr.+} }] {
    incr count; 
    puts "RFAMS part [format %3d $count] = $pName" 
  }
}

proc rfams_dumpProps { partRe propRe } {
   foreach mPart [get_parts -regexp $partRe ] {
      foreach pProp [list_property [get_parts $mPart]] {
         if { [regexp $propRe $pProp] } {
            puts "[format %-30s $pProp]: [get_property $pProp [get_parts $mPart]]"
         }
      }
   }
}

proc rfams_listRfsocParts { partRe } {
   foreach mPart [get_parts -regexp $partRe ] {
      if { [get_property FAMILY [get_parts $mPart]] == "zynquplusRFSOCes1" } {
         puts "        PART: [get_property NAME [get_parts $mPart]]"
      }
   }
}

proc clog2 { val } {
 for {set log_val 0} {$val >0} {incr log_val} {
   set val [expr {$val >> 1}]
 }
 return $log_val
}

# Workaround for CR-1036458
proc create_hier_cell_microblaze_0_local_memory { parentCell nameHier } {

  variable script_folder

  if { $parentCell eq "" || $nameHier eq "" } {
     catch {common::send_msg_id "BD_TCL-102" "ERROR" "create_hier_cell_microblaze_0_local_memory() - Empty argument(s)!"}
     return
  }

  # Get object for parentCell
  set parentObj [get_bd_cells $parentCell]
  if { $parentObj == "" } {
     catch {common::send_msg_id "BD_TCL-100" "ERROR" "Unable to find parent cell <$parentCell>!"}
     return
  }

  # Make sure parentObj is hier blk
  set parentType [get_property TYPE $parentObj]
  if { $parentType ne "hier" } {
     catch {common::send_msg_id "BD_TCL-101" "ERROR" "Parent <$parentObj> has TYPE = <$parentType>. Expected to be <hier>."}
     return
  }

  # Save current instance; Restore later
  set oldCurInst [current_bd_instance .]

  # Set parent object as current
  current_bd_instance $parentObj

  # Create cell and set as current instance
  set hier_obj [create_bd_cell -type hier $nameHier]
  current_bd_instance $hier_obj

  # Create interface pins
  create_bd_intf_pin -mode MirroredMaster -vlnv xilinx.com:interface:lmb_rtl:1.0 DLMB

  create_bd_intf_pin -mode MirroredMaster -vlnv xilinx.com:interface:lmb_rtl:1.0 ILMB


  # Create pins
  create_bd_pin -dir I -type rst SYS_Rst
  create_bd_pin -dir I -type clk s_axi_aclk

  # Create instance: dlmb_bram_if_cntlr, and set properties
  set dlmb_bram_if_cntlr [ create_bd_cell -type ip -vlnv xilinx.com:ip:lmb_bram_if_cntlr:4.0 dlmb_bram_if_cntlr ]
  set_property -dict [ list \
   CONFIG.C_ECC {0} \
 ] $dlmb_bram_if_cntlr

  # Create instance: dlmb_v10, and set properties
  set dlmb_v10 [ create_bd_cell -type ip -vlnv xilinx.com:ip:lmb_v10:3.0 dlmb_v10 ]

  # Create instance: ilmb_bram_if_cntlr, and set properties
  set ilmb_bram_if_cntlr [ create_bd_cell -type ip -vlnv xilinx.com:ip:lmb_bram_if_cntlr:4.0 ilmb_bram_if_cntlr ]
  set_property -dict [ list \
   CONFIG.C_ECC {0} \
 ] $ilmb_bram_if_cntlr

  # Create instance: ilmb_v10, and set properties
  set ilmb_v10 [ create_bd_cell -type ip -vlnv xilinx.com:ip:lmb_v10:3.0 ilmb_v10 ]

  # Create instance: lmb_bram, and set properties
  set lmb_bram [ create_bd_cell -type ip -vlnv xilinx.com:ip:blk_mem_gen:8.4 lmb_bram ]
  set_property -dict [ list \
   CONFIG.Memory_Type {True_Dual_Port_RAM} \
   CONFIG.use_bram_block {BRAM_Controller} \
 ] $lmb_bram

  # Create interface connections
  connect_bd_intf_net -intf_net microblaze_0_dlmb [get_bd_intf_pins DLMB] [get_bd_intf_pins dlmb_v10/LMB_M]
  connect_bd_intf_net -intf_net microblaze_0_dlmb_bus [get_bd_intf_pins dlmb_bram_if_cntlr/SLMB] [get_bd_intf_pins dlmb_v10/LMB_Sl_0]
  connect_bd_intf_net -intf_net microblaze_0_dlmb_cntlr [get_bd_intf_pins dlmb_bram_if_cntlr/BRAM_PORT] [get_bd_intf_pins lmb_bram/BRAM_PORTA]
  connect_bd_intf_net -intf_net microblaze_0_ilmb [get_bd_intf_pins ILMB] [get_bd_intf_pins ilmb_v10/LMB_M]
  connect_bd_intf_net -intf_net microblaze_0_ilmb_bus [get_bd_intf_pins ilmb_bram_if_cntlr/SLMB] [get_bd_intf_pins ilmb_v10/LMB_Sl_0]
  connect_bd_intf_net -intf_net microblaze_0_ilmb_cntlr [get_bd_intf_pins ilmb_bram_if_cntlr/BRAM_PORT] [get_bd_intf_pins lmb_bram/BRAM_PORTB]

  # Create port connections
  connect_bd_net -net SYS_Rst_1 [get_bd_pins SYS_Rst] [get_bd_pins dlmb_bram_if_cntlr/LMB_Rst] [get_bd_pins dlmb_v10/SYS_Rst] [get_bd_pins ilmb_bram_if_cntlr/LMB_Rst] [get_bd_pins ilmb_v10/SYS_Rst]
  connect_bd_net [get_bd_pins s_axi_aclk] [get_bd_pins dlmb_bram_if_cntlr/LMB_Clk] [get_bd_pins dlmb_v10/LMB_Clk] [get_bd_pins ilmb_bram_if_cntlr/LMB_Clk] [get_bd_pins ilmb_v10/LMB_Clk]

  # Restore current instance
  current_bd_instance $oldCurInst
}

proc build_ipi_demo_design_9p {} {

   set ipName [get_ips]
   create_bd_design rfdc_ex
   update_compile_order -fileset sources_1
   
   set SLR_No 3
   set axi_freq_mhz [get_property CONFIG.Axiclk_Freq $ipName]
   set axi_freq [expr $axi_freq_mhz * 1000000]
   set axi_freq_round [expr round($axi_freq)]
   set rf_analyzer [get_property CONFIG.RF_Analyzer $ipName]
   set use_bram [get_property CONFIG.use_bram $ipName]
   
   # Create I/O ports
   set s_axi [ create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:aximm_rtl:1.0 s_axi ]
   set_property -dict [ list \
     CONFIG.ADDR_WIDTH {32} \
     CONFIG.ARUSER_WIDTH {0} \
     CONFIG.AWUSER_WIDTH {0} \
     CONFIG.BUSER_WIDTH {0} \
     CONFIG.DATA_WIDTH {32} \
     CONFIG.FREQ_HZ $axi_freq \
     CONFIG.HAS_BRESP {1} \
     CONFIG.HAS_BURST {1} \
     CONFIG.HAS_CACHE {1} \
     CONFIG.HAS_LOCK {1} \
     CONFIG.HAS_PROT {1} \
     CONFIG.HAS_QOS {1} \
     CONFIG.HAS_REGION {0} \
     CONFIG.HAS_RRESP {1} \
     CONFIG.HAS_WSTRB {1} \
     CONFIG.ID_WIDTH {0} \
     CONFIG.MAX_BURST_LENGTH {1} \
     CONFIG.NUM_READ_OUTSTANDING {2} \
     CONFIG.NUM_READ_THREADS {1} \
     CONFIG.NUM_WRITE_OUTSTANDING {2} \
     CONFIG.NUM_WRITE_THREADS {1} \
     CONFIG.PROTOCOL {AXI4LITE} \
     CONFIG.READ_WRITE_MODE {READ_WRITE} \
     CONFIG.RUSER_BITS_PER_BYTE {0} \
     CONFIG.RUSER_WIDTH {0} \
     CONFIG.SUPPORTS_NARROW_BURST {0} \
     CONFIG.WUSER_BITS_PER_BYTE {0} \
     CONFIG.WUSER_WIDTH {0} \
   ] $s_axi
    
   set s_axi_aclk [ create_bd_port -dir I -type clk s_axi_aclk ]
   set_property -dict [ list \
     CONFIG.FREQ_HZ $axi_freq_round \
   ] $s_axi_aclk
   
   set s_axi_aresetn [ create_bd_port -dir I -type rst s_axi_aresetn ]
   set_property -dict [ list \
     CONFIG.POLARITY {ACTIVE_LOW} \
   ] $s_axi_aresetn
   
   for {set rf_cnt 0} {$rf_cnt < $SLR_No} {incr rf_cnt} {
     set params_string ""
     set ex_des_${rf_cnt} [create_bd_cell -type ip -vlnv xilinx.com:ip:usp_rf_data_converter:2.6 ${ipName}_${rf_cnt}]
     set param_list [list_property $ipName]
     foreach prop [list_property [get_bd_cells ${ipName}_${rf_cnt}]] {
       foreach param $param_list {
         if {$param == $prop} {
           if {$param != "CLASS" && $param != "CONFIG.Component_Name"} {
             set sub_str [string range $param 0 5]
             if {$sub_str == "CONFIG"} {
               set val [get_property $param $ipName]
			   if {$param == "CONFIG.SLRSELECT"} {
				   set val "SLR${rf_cnt}"
			   }
               set params_string "$params_string $param $val"
             }
           }
         }
       }
     }
     puts $params_string
     set_property -dict "$params_string" [set ex_des_${rf_cnt}]
   }
   
   set part [get_property PART [current_project]]
   #set device [string range $part 0 7]
   #set package_type [string range $part 9 11]
   set part_info [split $part -]
   set device [lindex $part_info 0]
   set package_type [lindex $part_info 1]
   #if {[regexp -nocase -- {xcvu\d+p.*} $device] == 1} {
   #  set device [string range $part 0 5]
   #  set package_type [string range $part 7 9]
   #}
   
   # Check the device type for the RFSoC generation
   set generation 0
   if {([regexp -nocase -- {z.+2[0-9]dr.*} $device] == 1 || [regexp -nocase -- {vu\d+p.*} $device] == 1 || [regexp -nocase -- {ku11p.*} $device] == 1 || [regexp -nocase -- {xczu67dr_jfmzq\d+dr.*} $device] == 1) && [regexp -nocase -- {z.+42dr.*} $device] == 0} {
     set generation 1
   } elseif {[regexp -nocase -- {z.+39dr.*} $device] == 1} {
     set generation 2
   } else {
     set generation 3
   }
   
   # Is the device an engineering sample?
   if {[string first "es1" $part] == -1} {
     set silicon_revision 1
   } else {
     set silicon_revision 0
   }
   
   for {set rf_cnt 0} {$rf_cnt < $SLR_No} {incr rf_cnt} {
   # Set the number of slices in each tile depending on the device
   if {[regexp -nocase -- {xcvu2p_jfm9rf2p.*} $device] == 1 || [regexp -nocase -- {xcku11p.*} $device] == 1} {
     set adc_tile_list "2 2 0 0"
     set dac_tile_list "4 0 0 0"
   } elseif {[regexp -nocase -- {xcvu2p_jfm9rf1p.*} $device] == 1} {
     set adc_tile_list "2 2 0 0"
     set dac_tile_list "4 0 0 0"
   } elseif {[regexp -nocase -- {xcvu3p_jfm9rfvu4p.*} $device] == 1} {
     set adc_tile_list "2 2 2 2"
     set dac_tile_list "4 4 0 0"
   } elseif {[regexp -nocase -- {xcvu[39]+p.*} $device] == 1} {
     set ADDAConfig [get_property CONFIG.ADDACONFIG [set ex_des_${rf_cnt}]]
     if {$ADDAConfig == 0} {
       set adc_tile_list "4 4 2 0"
     } elseif {$ADDAConfig == 1} {
       set adc_tile_list "2 2 2 0"
     }
     set dac_tile_list "4 4 0 0"
   } elseif {[regexp -nocase -- {xczu67dr_jfmzq68dr.*} $device] == 1} {
     set adc_tile_list "2 2 2 2"
     set dac_tile_list "4 4 0 0"
   } elseif {[regexp -nocase -- {xczu67dr_jfmzq52dr.*} $device] == 1} {
     set adc_tile_list "2 2 0 0"
     set dac_tile_list "4 0 0 0"
   } elseif {[regexp -nocase -- {z.+29dr.*} $device] == 1 || [regexp -nocase -- {z.+39dr.*} $device] == 1 || [regexp -nocase -- {z.+59dr.*} $device] == 1} {
     set adc_tile_list "4 4 4 4"
     set dac_tile_list "4 4 4 4"
   } elseif {[regexp -nocase -- {z.+2[0-9]dr.*} $device] == 1} {
     set adc_tile_list "2 2 2 2"
     set dac_tile_list "4 4 0 0"
   } elseif {[regexp -nocase -- {z.+31dr.*} $device] == 1 || [regexp -nocase -- {z.+45dr.*} $device] == 1} {
     set adc_tile_list "2 2 0 0"
     set dac_tile_list "2 2 0 0"
   } elseif {[regexp -nocase -- {z.+33dr.*} $device] == 1 || [regexp -nocase -- {z.+47dr.*} $device] == 1} {
     set adc_tile_list "2 2 2 2"
     set dac_tile_list "2 2 2 2"
   } elseif {[regexp -nocase -- {z.+35dr.*} $device] == 1 || [regexp -nocase -- {z.+48dr.*} $device] == 1 || [regexp -nocase -- {z.+58dr.*} $device] == 1} {
     set adc_tile_list "2 2 2 2"
     set dac_tile_list "2 2 2 2"
   } elseif {[regexp -nocase -- {z.+37dr.*} $device] == 1 || [regexp -nocase -- {z.+46dr.*} $device] == 1} {
     set adc_tile_list "4 4 2 2"
     set dac_tile_list "4 4 2 2"
   } elseif {[regexp -nocase -- {z.+43dr.*} $device] == 1} {
     set adc_tile_list "2 2 2 2"
     set dac_tile_list "1 1 1 1"
   } elseif {[regexp -nocase -- {z.+67dr.*} $device] == 1 || [regexp -nocase -- {z.+42dr.*} $device] == 1 || [regexp -nocase -- {z.+57dr.*} $device] == 1} {
     set adc_tile_list "4 4 2 0"
     set dac_tile_list "4 4 0 0"
   } elseif {[regexp -nocase -- {z.+65dr.*} $device] == 1 || [regexp -nocase -- {z.+55dr.*} $device] == 1} {
     set adc_tile_list "2 2 2 0"
     set dac_tile_list "4 2 0 0"
   } else {
     set adc_tile_list "4 4 4 4"
     set dac_tile_list "4 4 4 4"
   }
   
   # Set up TDD parameters
   if {$generation == 3} {
     set adc_tdd_mode 0
     set adc_tdd_obs_mode 0
     set dac_tdd_mode 0
     if {[get_property CONFIG.ADC_TDD_RTS00 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.ADC_TDD_RTS01 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.ADC_TDD_RTS02 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.ADC_TDD_RTS03 [set ex_des_${rf_cnt}]] > 0 ||
         [get_property CONFIG.ADC_TDD_RTS10 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.ADC_TDD_RTS11 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.ADC_TDD_RTS12 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.ADC_TDD_RTS13 [set ex_des_${rf_cnt}]] > 0 ||
         [get_property CONFIG.ADC_TDD_RTS20 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.ADC_TDD_RTS21 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.ADC_TDD_RTS22 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.ADC_TDD_RTS23 [set ex_des_${rf_cnt}]] > 0 ||
         [get_property CONFIG.ADC_TDD_RTS30 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.ADC_TDD_RTS31 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.ADC_TDD_RTS32 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.ADC_TDD_RTS33 [set ex_des_${rf_cnt}]] > 0} {
       set adc_tdd_mode 1
     }
     if {[get_property CONFIG.ADC_TDD_RTS00 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS01 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS02 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS03 [set ex_des_${rf_cnt}]] == 2 ||
         [get_property CONFIG.ADC_TDD_RTS10 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS11 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS12 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS13 [set ex_des_${rf_cnt}]] == 2 ||
         [get_property CONFIG.ADC_TDD_RTS20 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS21 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS22 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS23 [set ex_des_${rf_cnt}]] == 2 ||
         [get_property CONFIG.ADC_TDD_RTS30 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS31 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS32 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS33 [set ex_des_${rf_cnt}]] == 2 ||
         [get_property CONFIG.ADC_OBS00 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS01 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS02 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS03 [set ex_des_${rf_cnt}]] ||
         [get_property CONFIG.ADC_OBS10 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS11 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS12 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS13 [set ex_des_${rf_cnt}]] ||
         [get_property CONFIG.ADC_OBS20 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS21 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS22 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS23 [set ex_des_${rf_cnt}]] ||
         [get_property CONFIG.ADC_OBS30 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS31 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS32 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS33 [set ex_des_${rf_cnt}]]} {
       set adc_tdd_obs_mode 1
     }
     if {[get_property CONFIG.DAC_TDD_RTS00 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.DAC_TDD_RTS01 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.DAC_TDD_RTS02 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.DAC_TDD_RTS03 [set ex_des_${rf_cnt}]] > 0 ||
         [get_property CONFIG.DAC_TDD_RTS10 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.DAC_TDD_RTS11 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.DAC_TDD_RTS12 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.DAC_TDD_RTS13 [set ex_des_${rf_cnt}]] > 0 ||
         [get_property CONFIG.DAC_TDD_RTS20 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.DAC_TDD_RTS21 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.DAC_TDD_RTS22 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.DAC_TDD_RTS23 [set ex_des_${rf_cnt}]] > 0 ||
         [get_property CONFIG.DAC_TDD_RTS30 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.DAC_TDD_RTS31 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.DAC_TDD_RTS32 [set ex_des_${rf_cnt}]] > 0 || [get_property CONFIG.DAC_TDD_RTS33 [set ex_des_${rf_cnt}]] > 0} {
       set dac_tdd_mode 1
     }
   } else {
     set adc_tdd_mode 0
     set adc_tdd_obs_mode 0
     set dac_tdd_mode 0
   }
   
   # Connect AXI-Lite clock to the DUT
   connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins ${ipName}_${rf_cnt}/s_axi_aclk]
   
   # Connect up the DUT reset
   connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins ${ipName}_${rf_cnt}/s_axi_aresetn]
   
   # Make the SYSREF external if required
   if {[get_property CONFIG.Sysref_Source [set ex_des_${rf_cnt}]] == 1} {
     # set sysref_in [ create_bd_intf_port -mode Slave -vlnv xilinx.com:display_usp_rf_data_converter:diff_pins_rtl:1.0 sysref_in ]
     # connect_bd_intf_net [get_bd_intf_ports sysref_in] [get_bd_intf_pins ${ipName}_${rf_cnt}/sysref_in]
   }

   if {$rf_analyzer == 0} {
     # Make the interrupt pin external
     set irq [ create_bd_port -dir O irq_${rf_cnt} ]
     connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/irq] [get_bd_ports irq_${rf_cnt}]
   }
   
   # Get the ports on the IP
   set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ${ipName}_${rf_cnt}]]
   set pin_list [get_bd_pins -of_objects  [get_bd_cells ${ipName}_${rf_cnt}]]
   set len [string length ${ipName}_${rf_cnt}]
   
   # For each converter create the input reference clock
   foreach interface $if_list {
     # Remove the name of the IP from the interface list
     set sub_str [string range $interface [expr $len+7] [expr $len+9]]
     if {$sub_str == "clk"} {
       # Create the reference clock input port
       set sub_str [string range $interface [expr $len+2] [expr $len+9]]
       set i [string index $interface [expr $len+5]]
       create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:diff_clock_rtl:1.0 ${sub_str}_${rf_cnt}
       # Set the frequency
       if {[string range $interface [expr $len+2] [expr $len+4]] == "adc"} {
         set freq_mhz [get_property CONFIG.ADC${i}_Refclk_Freq [set ex_des_${rf_cnt}]]
       } else {
         set freq_mhz [get_property CONFIG.DAC${i}_Refclk_Freq [set ex_des_${rf_cnt}]]
       }
       set freq [expr round($freq_mhz * 1000000)]
       set_property -dict [ list \
         CONFIG.FREQ_HZ $freq \
       ] [get_bd_intf_ports ${sub_str}_${rf_cnt}]
       # Connect up the DUT
       connect_bd_intf_net [get_bd_intf_ports ${sub_str}_${rf_cnt}] [get_bd_intf_pins ${interface}]
     }
   }
   
   set has_adc 0
   set has_dac 0
   set trigger_const_0 0
   
   # For each converter make the analog data I/O external
   foreach pin $pin_list {
     set sub_str [string range $pin [expr $len+2] [expr $len+8]]
     if {$sub_str == "clk_adc"} {
       set has_adc 1
     }
     if {$sub_str == "clk_dac"} {
       set has_dac 1
     }
   }
   foreach interface $if_list {
     set sub_str [string range $interface [expr $len+2] [expr $len+4]]
     if {$sub_str == "vin"} {
       set has_adc 1
       make_bd_intf_pins_external  [get_bd_intf_pins ${interface}]
	   # set sub_str [string range $interface [expr $len+2] [string length $interface]] 
       # set_property name $sub_str [get_bd_intf_ports "$sub_str\_0"]
     }
     if {$sub_str == "vou"} {
       set has_dac 1
       make_bd_intf_pins_external  [get_bd_intf_pins ${interface}]
	   # set sub_str [string range $interface [expr $len+2] [string length $interface]] 
	   # set_property name $sub_str [get_bd_intf_ports "$sub_str\_0"]
     }
   }
   
   # For each converter make the fast calibration I/O external
   foreach interface $if_list {
     set sub_str [string range $interface [expr $len+6] [expr $len+9]]
     if {$sub_str == "_cal"} {
       make_bd_intf_pins_external  [get_bd_intf_pins ${interface}]
	   # set sub_str [string range $interface [expr $len+2] [string length $interface]] 
       # set_property name $sub_str [get_bd_intf_ports "$sub_str\_0"]
     }
   }

   # For each converter make the output clock external
   if {$rf_analyzer == 0} {
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+4]]
       if {$sub_str == "clk"} {
         make_bd_pins_external [get_bd_pins ${pin}]
		 set sub_str [string range $pin [expr $len+2] [string length $pin]] 
		 # set_property name ${sub_str}_${rf_cnt} [get_bd_ports "$sub_str\_0"]
       }
     }
   }

   # If multi-tile sync is enabled make the user sysref inputs external
   foreach pin $pin_list {
     set sub_str [string range $pin [expr $len+2] [expr $len+12]]
     if {$sub_str == "user_sysref"} {
       make_bd_pins_external [get_bd_pins ${pin}]
	   set sub_str [string range $pin [expr $len+2] [string length $pin]] 
	   # set_property name ${sub_str}_${rf_cnt} [get_bd_ports "$sub_str\_0"]
     }
   }
   
   set slow_part  0  
   # On the -2LV speedgrade the BRAM can only be clocked up to 516MHz
   # We need to set the example design to use div 2 clocking in this case.
   # Discover the speedgrade here.
   if {([regexp -nocase -- {die} $package_type] == 1)} {
     set speedgrade [string range $part 13 15]
     if {([regexp -nocase -- {2LV} $speedgrade] == 1) || ([regexp -nocase -- {1LV} $speedgrade] == 1)} {
       set slow_part 1
     }
   } else {
     set package_type [lindex $part_info 1]
     set speedgrade [lindex $part_info 2]
     #if {[regexp -nocase -- {xcvu\d+p.*} $device] == 1} {
     #  set package_type [string range $part 7 14]
     #  set speedgrade [string range $part 16 18]
     #}
     if {([regexp -nocase -- {2LV} $speedgrade] == 1) || ([regexp -nocase -- {1LV} $speedgrade] == 1)} {
       set slow_part 1
     }
   }
   
   if {$has_adc == 1} {
   
     ## Connect up the AXI streaming clocks
     if {$rf_analyzer == 0} {
       set len [string length ${ipName}_${rf_cnt}]
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+5] [expr $len+13]]
         if {$sub_str == "axis_aclk" && [string index $pin [expr $len+2]] == "m"} {
           set adc_no [string index $pin [expr $len+3]]
           if {[get_property CONFIG.ADC${adc_no}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
             # Only ADC clock 0 is present in multi-tile sync mode
             if {$adc_no == 0} {
               # Create the fabric clock input port and set the frequency
               set freq_mhz [get_property CONFIG.ADC${adc_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
               set freq [expr round($freq_mhz * 1000000)]
               create_bd_port -dir I -type clk adc${adc_no}_axis_aclk_${rf_cnt}
               set_property -dict [ list \
                 CONFIG.FREQ_HZ $freq \
               ] [get_bd_ports adc${adc_no}_axis_aclk_${rf_cnt}]
               # Connect up the DUT
               connect_bd_net [get_bd_ports adc${adc_no}_axis_aclk_${rf_cnt}] [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_aclk]
               if {$generation == 3} {
                 if {($adc_no == 0 && ([get_property CONFIG.ADC_TDD_RTS00 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS01 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS02 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS03 [set ex_des_${rf_cnt}]] == 2)) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_TDD_RTS10 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS11 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS12 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS13 [set ex_des_${rf_cnt}]] == 2)) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_TDD_RTS20 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS21 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS22 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS23 [set ex_des_${rf_cnt}]] == 2)) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_TDD_RTS30 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS31 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS32 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS33 [set ex_des_${rf_cnt}]] == 2)) ||
                 ($adc_no == 0 && ([get_property CONFIG.ADC_OBS00 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS01 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS02 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS03 [set ex_des_${rf_cnt}]])) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_OBS10 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS11 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS12 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS13 [set ex_des_${rf_cnt}]])) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_OBS20 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS21 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS22 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS23 [set ex_des_${rf_cnt}]])) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_OBS30 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS31 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS32 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS33 [set ex_des_${rf_cnt}]]))} {
                   connect_bd_net [get_bd_ports adc${adc_no}_axis_aclk_${rf_cnt}] [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_obs_aclk]
                 }
               }
             } else {
               connect_bd_net [get_bd_ports adc0_axis_aclk_${rf_cnt}] [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_aclk]
               if {$generation == 3} {
                 if {($adc_no == 0 && ([get_property CONFIG.ADC_TDD_RTS00 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS01 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS02 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS03 [set ex_des_${rf_cnt}]] == 2)) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_TDD_RTS10 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS11 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS12 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS13 [set ex_des_${rf_cnt}]] == 2)) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_TDD_RTS20 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS21 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS22 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS23 [set ex_des_${rf_cnt}]] == 2)) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_TDD_RTS30 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS31 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS32 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS33 [set ex_des_${rf_cnt}]] == 2)) ||
                 ($adc_no == 0 && ([get_property CONFIG.ADC_OBS00 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS01 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS02 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS03 [set ex_des_${rf_cnt}]])) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_OBS10 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS11 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS12 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS13 [set ex_des_${rf_cnt}]])) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_OBS20 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS21 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS22 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS23 [set ex_des_${rf_cnt}]])) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_OBS30 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS31 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS32 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS33 [set ex_des_${rf_cnt}]]))} {
                   connect_bd_net [get_bd_ports adc0_axis_aclk_${rf_cnt}] [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_obs_aclk]
                 }
               }
             }
           } else {
             # Create the fabric clock input port and set the frequency
             set freq_mhz [get_property CONFIG.ADC${adc_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
             set freq [expr round($freq_mhz * 1000000)]
             create_bd_port -dir I -type clk adc${adc_no}_axis_aclk_${rf_cnt}
             set_property -dict [ list \
               CONFIG.FREQ_HZ $freq \
             ] [get_bd_ports adc${adc_no}_axis_aclk_${rf_cnt}]
             # Connect up the DUT
             connect_bd_net [get_bd_ports adc${adc_no}_axis_aclk_${rf_cnt}] [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_aclk]
             if {$generation == 3} {
               if {($adc_no == 0 && ([get_property CONFIG.ADC_TDD_RTS00 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS01 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS02 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS03 [set ex_des_${rf_cnt}]] == 2)) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_TDD_RTS10 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS11 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS12 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS13 [set ex_des_${rf_cnt}]] == 2)) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_TDD_RTS20 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS21 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS22 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS23 [set ex_des_${rf_cnt}]] == 2)) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_TDD_RTS30 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS31 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS32 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS33 [set ex_des_${rf_cnt}]] == 2)) ||
                 ($adc_no == 0 && ([get_property CONFIG.ADC_OBS00 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS01 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS02 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS03 [set ex_des_${rf_cnt}]])) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_OBS10 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS11 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS12 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS13 [set ex_des_${rf_cnt}]])) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_OBS20 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS21 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS22 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS23 [set ex_des_${rf_cnt}]])) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_OBS30 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS31 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS32 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS33 [set ex_des_${rf_cnt}]]))} {
                 connect_bd_net [get_bd_ports adc${adc_no}_axis_aclk_${rf_cnt}] [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_obs_aclk]
               	 }
             }
           }
         }
       }
       
       # Connect up the AXI streaming reset
       set len [string length ${ipName}_${rf_cnt}]
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+5] [expr $len+16]]
         if {$sub_str == "axis_aresetn" && [string index $pin [expr $len+2]] == "m"} {
           set adc_no [string index $pin [expr $len+3]]
           if {[get_property CONFIG.ADC${adc_no}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
             if {$adc_no == 0} {
               make_bd_pins_external  [get_bd_pins ${pin}]
			   set_property name adc${adc_no}_axis_aresetn_${rf_cnt} [get_bd_ports m${adc_no}_axis_aresetn_0]
             } else {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_ports adc0_axis_aresetn_${rf_cnt}]
             }
           } else {
             make_bd_pins_external  [get_bd_pins ${pin}]
			 set_property name adc${adc_no}_axis_aresetn_${rf_cnt} [get_bd_ports m${adc_no}_axis_aresetn_0]
           }
         }
         
         set sub_str [string range $pin [expr $len+5] [expr $len+20]]
         if {$sub_str == "axis_obs_aresetn" && [string index $pin [expr $len+2]] == "m"} {
           set adc_no [string index $pin [expr $len+3]]
           if {[get_property CONFIG.ADC${adc_no}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_ports adc0_axis_aresetn_${rf_cnt}]
           } else {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_ports adc${adc_no}_axis_aresetn_${rf_cnt}]
           }
         }        
       }
     }

     # Instantiate ADC sink
     if {$rf_analyzer == 0 && $use_bram == 0} {
       create_bd_cell -type module -reference ${ipName}_exdes_rfadc_data_sink_wrapper adc_sink_i_${rf_cnt}
       # Make the error and done flags external
       make_bd_pins_external  [get_bd_pins adc_sink_i_${rf_cnt}/error_flag]
	   # set_property name error_flag_${rf_cnt} [get_bd_ports error_flag_0]
       make_bd_pins_external  [get_bd_pins adc_sink_i_${rf_cnt}/done_flag]
	   # set_property name done_flag_${rf_cnt} [get_bd_ports done_flag_0]
     } else {
       create_bd_cell -type module -reference ${ipName}_exdes_rfadc_data_bram_capture adc_sink_i_${rf_cnt}
     }

     # Connect up the ADC Sink
     set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells adc_sink_i_${rf_cnt}]]
     set len [string length "adc_sink_i_${rf_cnt}"]
     set no_of_adc_channels 0
     foreach interface $if_list {
       if {[string index $interface [expr $len+2]] == "s" && [string length $interface] == [expr $len+5]} {
         set i [string index $interface [expr $len+3]]
         set j [string index $interface [expr $len+4]]
         if {([get_property CONFIG.Calibration_Freeze [set ex_des_${rf_cnt}]] && $generation != 3) || [get_property CONFIG.ADC_Debug [set ex_des_${rf_cnt}]]} {
           # For debug and cal freeze the tvalid output needs to be monitored.
           # Connect the signals individually to allow this.
           connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${i}${j}_tdata] [get_bd_pins ${ipName}_${rf_cnt}/m${i}${j}_axis_tdata]
           connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${i}${j}_tvalid] [get_bd_pins ${ipName}_${rf_cnt}/m${i}${j}_axis_tvalid]
         } else {
           connect_bd_intf_net [get_bd_intf_pins $interface] [get_bd_intf_pins ${ipName}_${rf_cnt}/m${i}${j}_axis]
         }
         set no_of_adc_channels [expr {$no_of_adc_channels + 1}]
       }
       if {$rf_analyzer == 1} {
         if {[string index $interface [expr $len+2]] == "m" && [string length $interface] == [expr $len+5]} {
           set i [string index $interface [expr $len+3]]
           set j [string index $interface [expr $len+4]]
           make_bd_intf_pins_external [get_bd_intf_pins $interface]
         }
       }
     }     

     # Check if we have to use the divided down by 2 clock in the data capture block.
     set use_div2_0 0
     set use_div2_1 0
     set use_div2_2 0
     set use_div2_3 0
     
     set pin_list [get_bd_pins -of_objects [get_bd_cells adc_sink_i_${rf_cnt}]]
     set len [string length "adc_sink_i_${rf_cnt}"]
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+5] [expr $len+14]]
       if {$sub_str == "axis_clock"} {
         set adc_no [string index $pin [expr $len+3]]
         set use_div2_${adc_no} 0
         if {[get_property CONFIG.ADC${adc_no}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
           set use_div2_${adc_no} 1
         }
       }
     }

     if {$rf_analyzer == 1 || $use_bram == 1} {
       if {$rf_analyzer == 1} {
         set mem_size 262144
       } else {
         set mem_size 131072
       }
       set axi_addr_top [expr {[clog2 [expr {($mem_size/32)-1}]] + [clog2 $no_of_adc_channels] + 1}]
       set_property -dict [list CONFIG.mem_size $mem_size CONFIG.axi_addr_top $axi_addr_top CONFIG.use_div2_clk_0 $use_div2_0 CONFIG.use_div2_clk_1 $use_div2_1 CONFIG.use_div2_clk_2 $use_div2_2 CONFIG.use_div2_clk_3 $use_div2_3] [get_bd_cells adc_sink_i_${rf_cnt}]
     }
     
     ## Connect up the AXI stream clocks
     set pin_list [get_bd_pins -of_objects [get_bd_cells adc_sink_i_${rf_cnt}]]
     set len [string length "adc_sink_i_${rf_cnt}"]
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+5] [expr $len+14]]
       if {$sub_str == "axis_clock"} {
         set adc_no [string index $pin [expr $len+3]]
         if {[get_property CONFIG.ADC${adc_no}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
           # Only ADC clock 0 is present in multi-tile sync mode
           if {$adc_no == 0} {
             if {$rf_analyzer == 0} {
               set freq [get_property CONFIG.ADC0_Fabric_Freq [set ex_des_${rf_cnt}]]
               set freq [expr $freq * 1000000]
               #set freq [expr round($freq)]
               puts "Setting ADC0 sink clock to $freq"
               #set_property -dict [list CONFIG.FREQ_HZ $freq CONFIG.CLK_DOMAIN rfdc_ex_adc0_axis_aclk ] [get_bd_pins adc_sink_i_${rf_cnt}/s0_axis_clock]
               if {[get_property CONFIG.ADC${adc_no}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
                 if {$generation == 3} {
                   set freq_mhz [get_property CONFIG.ADC${adc_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
                   set freq [expr round($freq_mhz * 500000)]
                   create_bd_port -dir I -type clk adc${adc_no}_div2_axis_aclk_${rf_cnt}
                   set_property -dict [ list \
                     CONFIG.FREQ_HZ $freq \
                   ] [get_bd_ports adc${adc_no}_div2_axis_aclk_${rf_cnt}]
                 } else {
                   create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_adc${adc_no}_${rf_cnt}
                   set axis_clk_freq [get_property CONFIG.ADC${adc_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
                   set fab_freq_rounded [format %.3f $axis_clk_freq]
                   set fab_freq_rounded_div2 [expr {$fab_freq_rounded / 2.0}]
                   set_property -dict [list CONFIG.CLKOUT2_USED {true} CONFIG.RESET_TYPE {ACTIVE_LOW} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.PRIM_SOURCE {No_buffer} CONFIG.PRIM_IN_FREQ $fab_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_adc0_${rf_cnt}]
                   connect_bd_net [get_bd_ports adc${adc_no}_axis_aclk_${rf_cnt}] [get_bd_pins clk_wiz_adc0_${rf_cnt}/clk_in1]
				   #duandian here
                   disconnect_bd_net /adc0_axis_aclk_${rf_cnt} [get_bd_pins ${ipName}_${rf_cnt}/m0_axis_aclk]
#delete this
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/m0_axis_aclk] [get_bd_pins clk_wiz_adc0_${rf_cnt}/clk_out1]
                   #connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/m0_axis_aclk] [get_bd_pins clk_wiz_adc0/clk_in1]
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/m0_axis_aresetn] [get_bd_pins clk_wiz_adc0_${rf_cnt}/resetn]
                   disconnect_bd_net /m0_axis_aresetn_${rf_cnt} [get_bd_pins ${ipName}_${rf_cnt}/m0_axis_aresetn]
                   connect_bd_net [get_bd_pins clk_wiz_adc0_${rf_cnt}/locked] [get_bd_pins ${ipName}_${rf_cnt}/m0_axis_aresetn]
                 }
               }
             }
           }
           if {([get_property CONFIG.ADC${adc_no}_Fabric_Freq [set ex_des_${rf_cnt}]] <= 516 || $slow_part == 0) || $rf_analyzer == 1} {
             connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_axis_clock] [get_bd_pins ${ipName}_${rf_cnt}/m0_axis_aclk]
             if {$rf_analyzer == 0} {
               connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_div2_axis_clock] [get_bd_pins ${ipName}_${rf_cnt}/m0_axis_aclk]
             }
           } else {
             if {$generation == 3} {
               connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_axis_clock] [get_bd_ports adc0_axis_aclk_${rf_cnt}]
               connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_div2_axis_clock] [get_bd_ports adc0_div2_axis_aclk_${rf_cnt}]
             } else {
               connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_axis_clock] [get_bd_pins clk_wiz_adc0_${rf_cnt}/clk_out1]
               connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_div2_axis_clock] [get_bd_pins clk_wiz_adc0_${rf_cnt}/clk_out2]
             }
           }
           if {$rf_analyzer == 1} {
             if {[get_property CONFIG.ADC_TDD_RTS${adc_no}0 [set ex_des_${rf_cnt}]] == 0 && [get_property CONFIG.ADC_TDD_RTS${adc_no}1 [set ex_des_${rf_cnt}]] == 0 && [get_property CONFIG.ADC_TDD_RTS${adc_no}2 [set ex_des_${rf_cnt}]] == 0 && [get_property CONFIG.ADC_TDD_RTS${adc_no}3 [set ex_des_${rf_cnt}]] == 0} {
               make_bd_pins_external  [get_bd_pins adc_sink_i_${rf_cnt}/hw_trigger_$adc_no]
               make_bd_pins_external  [get_bd_pins adc_sink_i_${rf_cnt}/hw_trigger_en_$adc_no]
			   set_property name adc${adc_no}_hw_trigger_${rf_cnt} [get_bd_ports hw_trigger_${adc_no}_0]
               set_property name adc${adc_no}_hw_trigger_en_${rf_cnt} [get_bd_ports hw_trigger_en_${adc_no}_0]
             }
           }
         } else {
           if {$rf_analyzer == 0} {
             set freq [get_property CONFIG.ADC${adc_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
             set freq [expr $freq * 1000000]
             #set freq [expr round($freq)]
             #set_property -dict [list CONFIG.FREQ_HZ $freq CONFIG.CLK_DOMAIN rfdc_ex_adc${adc_no}_axis_aclk ] [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_axis_clock]
             if {[get_property CONFIG.ADC${adc_no}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
               if {$generation == 3} {
                 set freq_mhz [get_property CONFIG.ADC${adc_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
                 set freq [expr round($freq_mhz * 500000)]
                 create_bd_port -dir I -type clk adc${adc_no}_div2_axis_aclk_${rf_cnt}
                 set_property -dict [ list \
                   CONFIG.FREQ_HZ $freq \
                 ] [get_bd_ports adc${adc_no}_div2_axis_aclk_${rf_cnt}]
               } else {
                 create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_adc${adc_no}_${rf_cnt}
                 set axis_clk_freq [get_property CONFIG.ADC${adc_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
                 set fab_freq_rounded [format %.3f $axis_clk_freq]
                 set fab_freq_rounded_div2 [expr {$fab_freq_rounded / 2.0}]
                 set_property -dict [list CONFIG.CLKOUT2_USED {true} CONFIG.RESET_TYPE {ACTIVE_LOW} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.PRIM_SOURCE {No_buffer} CONFIG.PRIM_IN_FREQ $fab_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_adc${adc_no}_${rf_cnt}]
                 connect_bd_net [get_bd_ports adc${adc_no}_axis_aclk_${rf_cnt}] [get_bd_pins clk_wiz_adc${adc_no}_${rf_cnt}/clk_in1]
                 disconnect_bd_net /adc${adc_no}_axis_aclk_${rf_cnt} [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_aclk]
                 connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_aclk] [get_bd_pins clk_wiz_adc${adc_no}_${rf_cnt}/clk_out1]
                 #connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_aclk] [get_bd_pins clk_wiz_adc${adc_no}/clk_in1]
                 connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_aresetn] [get_bd_pins clk_wiz_adc${adc_no}_${rf_cnt}/resetn]
                 disconnect_bd_net /m${adc_no}_axis_aresetn_${rf_cnt} [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_aresetn]
                 connect_bd_net [get_bd_pins clk_wiz_adc${adc_no}_${rf_cnt}/locked] [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_aresetn]
               }
             }
           }
           if {([get_property CONFIG.ADC${adc_no}_Fabric_Freq [set ex_des_${rf_cnt}]] <= 516 || $slow_part == 0) || $rf_analyzer == 1} {
             connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_axis_clock] [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_aclk]
             if {$rf_analyzer == 0} {
               connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_div2_axis_clock] [get_bd_pins ${ipName}_${rf_cnt}/m${adc_no}_axis_aclk]
             }
           } else {
             if {$generation == 3} {
               connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_axis_clock] [get_bd_ports adc${adc_no}_axis_aclk_${rf_cnt}]
               connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_div2_axis_clock] [get_bd_ports adc${adc_no}_div2_axis_aclk_${rf_cnt}]
             } else {
               connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_axis_clock] [get_bd_pins clk_wiz_adc${adc_no}_${rf_cnt}/clk_out1]
               connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s${adc_no}_div2_axis_clock] [get_bd_pins clk_wiz_adc${adc_no}_${rf_cnt}/clk_out2]
             }             
           }
           if {$rf_analyzer == 1} {
             if {[get_property CONFIG.ADC_TDD_RTS${adc_no}0 [set ex_des_${rf_cnt}]] == 0 && [get_property CONFIG.ADC_TDD_RTS${adc_no}1 [set ex_des_${rf_cnt}]] == 0 && [get_property CONFIG.ADC_TDD_RTS${adc_no}2 [set ex_des_${rf_cnt}]] == 0 && [get_property CONFIG.ADC_TDD_RTS${adc_no}3 [set ex_des_${rf_cnt}]] == 0} {
               make_bd_pins_external  [get_bd_pins adc_sink_i_${rf_cnt}/hw_trigger_$adc_no]
               make_bd_pins_external  [get_bd_pins adc_sink_i_${rf_cnt}/hw_trigger_en_$adc_no]
			   set_property name adc${adc_no}_hw_trigger_${rf_cnt} [get_bd_ports hw_trigger_${adc_no}_0]
               set_property name adc${adc_no}_hw_trigger_en_${rf_cnt} [get_bd_ports hw_trigger_en_${adc_no}_0]
             }
           }
         }
       }
     }
   }
   
   # Get the ports on the IP
   set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ${ipName}_${rf_cnt}]]
   set pin_list [get_bd_pins -of_objects  [get_bd_cells ${ipName}_${rf_cnt}]]
   set len [string length ${ipName}_${rf_cnt}]
   
   if {$has_dac == 1} {
   	   
     ## Connect up the AXI streaming clocks
     if {$rf_analyzer == 0} {
       set len [string length ${ipName}_${rf_cnt}]
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+5] [expr $len+13]]
         if {$sub_str == "axis_aclk" && [string index $pin [expr $len+2]] == "s"} {
           set dac_no [string index $pin [expr $len+3]]
           if {[get_property CONFIG.DAC${dac_no}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
             # Only DAC clock 0 is present in multi-tile sync mode
             if {$dac_no == 0} {
               # Create the fabric clock input port and set the frequency
               set freq_mhz [get_property CONFIG.DAC${dac_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
               set freq [expr round($freq_mhz * 1000000)]
               create_bd_port -dir I -type clk dac${dac_no}_axis_aclk_${rf_cnt}
               set_property -dict [ list \
                 CONFIG.FREQ_HZ $freq \
               ] [get_bd_ports dac${dac_no}_axis_aclk_${rf_cnt}]
               # Connect up the DUT
               connect_bd_net [get_bd_ports dac${dac_no}_axis_aclk_${rf_cnt}] [get_bd_pins ${ipName}_${rf_cnt}/s${dac_no}_axis_aclk]
             } else {
               connect_bd_net [get_bd_ports dac0_axis_aclk_${rf_cnt}] [get_bd_pins ${ipName}_${rf_cnt}/s${dac_no}_axis_aclk]
             }
           } else {
             # Create the fabric clock input port and set the frequency
             set freq_mhz [get_property CONFIG.DAC${dac_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
             set freq [expr round($freq_mhz * 1000000)]
             create_bd_port -dir I -type clk dac${dac_no}_axis_aclk_${rf_cnt}
             set_property -dict [ list \
               CONFIG.FREQ_HZ $freq \
             ] [get_bd_ports dac${dac_no}_axis_aclk_${rf_cnt}]
             # Connect up the DUT
             connect_bd_net [get_bd_ports dac${dac_no}_axis_aclk_${rf_cnt}] [get_bd_pins ${ipName}_${rf_cnt}/s${dac_no}_axis_aclk]
           }
         }
       }
       
       # Connect up the AXI streaming reset
       set len [string length ${ipName}_${rf_cnt}]
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+5] [expr $len+16]]
         if {$sub_str == "axis_aresetn" && [string index $pin [expr $len+2]] == "s"} {
           set dac_no [string index $pin [expr $len+3]]
           if {[get_property CONFIG.DAC${dac_no}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
             if {$dac_no == 0} {
               make_bd_pins_external  [get_bd_pins ${pin}]
			   set_property name dac${dac_no}_axis_aresetn_${rf_cnt} [get_bd_ports s${dac_no}_axis_aresetn_0]
             } else {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_ports dac0_axis_aresetn_${rf_cnt}]
             }
           } else {
             make_bd_pins_external  [get_bd_pins ${pin}]
			 set_property name dac${dac_no}_axis_aresetn_${rf_cnt} [get_bd_ports s${dac_no}_axis_aresetn_0]
           }
         }
       }
     }
     
     # Instantiate the DAC source
     if {$rf_analyzer == 0 && $use_bram == 0} {
       create_bd_cell -type module -reference ${ipName}_exdes_rfdac_data_source dac_source_i_${rf_cnt}
     } else {
       create_bd_cell -type module -reference ${ipName}_exdes_rfdac_data_bram_stim dac_source_i_${rf_cnt}
     }

     # Connect up the DAC source
     set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells dac_source_i_${rf_cnt}]]
     set len [string length "dac_source_i_${rf_cnt}"]
     set no_of_dac_channels 0
     foreach interface $if_list {
       if {[string index $interface [expr $len+2]] == "m" && [string length $interface] == [expr $len+5]} {
         set i [string index $interface [expr $len+3]]
         set j [string index $interface [expr $len+4]]
         connect_bd_intf_net [get_bd_intf_pins $interface] [get_bd_intf_pins ${ipName}_${rf_cnt}/s${i}${j}_axis]
         set no_of_dac_channels [expr {$no_of_dac_channels + 1}]
       }
       if {$rf_analyzer == 1} {
         if {[string index $interface [expr $len+2]] == "s" && [string length $interface] == [expr $len+5]} {
           set i [string index $interface [expr $len+3]]
           set j [string index $interface [expr $len+4]]
           make_bd_intf_pins_external [get_bd_intf_pins $interface]
           make_bd_pins_external [get_bd_pins dac_source_i_${rf_cnt}/user_select_${i}${j}]
         }
       }
     }

     # Check if we have to use the divided down by 2 clock in the data stimulus block
     set dac_use_div2_0 0
     set dac_use_div2_1 0
     set dac_use_div2_2 0
     set dac_use_div2_3 0
     
     set pin_list [get_bd_pins -of_objects [get_bd_cells dac_source_i_${rf_cnt}]]
     set len [string length "dac_source_i_${rf_cnt}"]
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+5] [expr $len+14]]
       if {$sub_str == "axis_clock"} {
         set dac_no [string index $pin [expr $len+3]]
         set dac_use_div2_${dac_no} 0
         if {[get_property CONFIG.DAC${dac_no}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
           set dac_use_div2_${dac_no} 1
         }
       }
     }
     
     if {$rf_analyzer == 1 || $use_bram == 1} {    
       if {$rf_analyzer == 1} {
         set mem_size 262144
       } else {
         set mem_size 131072
       }
       set axi_addr_top [expr {[clog2 [expr {($mem_size/32)-1}]] + [clog2 $no_of_dac_channels] + 1}]
       set_property -dict [list CONFIG.mem_size $mem_size CONFIG.axi_addr_top $axi_addr_top CONFIG.use_div2_clk_0 $dac_use_div2_0 CONFIG.use_div2_clk_1 $dac_use_div2_1 CONFIG.use_div2_clk_2 $dac_use_div2_2 CONFIG.use_div2_clk_3 $dac_use_div2_3] [get_bd_cells dac_source_i_${rf_cnt}]
     }
     
     ## Connect up the AXI stream clocks
     set pin_list [get_bd_pins -of_objects [get_bd_cells dac_source_i_${rf_cnt}]]
     set len [string length "dac_source_i_${rf_cnt}"]
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+5] [expr $len+14]]
       if {$sub_str == "axis_clock"} {
         set dac_no [string index $pin [expr $len+3]]
         if {[get_property CONFIG.DAC${dac_no}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
           # Only DAC clock 0 is present in multi-tile sync mode
           if {$dac_no == 0} {
             if {$rf_analyzer == 0} {
               set freq [get_property CONFIG.DAC0_Fabric_Freq [set ex_des_${rf_cnt}]]
               set freq [expr $freq * 1000000]
               #set freq [expr round($freq)]
               #set_property -dict [list CONFIG.FREQ_HZ $freq CONFIG.CLK_DOMAIN rfdc_ex_dac0_axis_aclk ] [get_bd_pins dac_source_i_${rf_cnt}/m0_axis_clock]
               if {[get_property CONFIG.DAC${dac_no}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
                 if {$generation == 3} {
                   set freq_mhz [get_property CONFIG.DAC${dac_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
                   set freq [expr round($freq_mhz * 500000)]
                   create_bd_port -dir I -type clk dac${dac_no}_div2_axis_aclk_${rf_cnt}
                   set_property -dict [ list \
                     CONFIG.FREQ_HZ $freq \
                   ] [get_bd_ports dac${dac_no}_div2_axis_aclk_${rf_cnt}]
                 } else {
                   create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_dac${dac_no}_${rf_cnt}
                   set axis_clk_freq [get_property CONFIG.DAC${dac_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
                   set fab_freq_rounded [format %.3f $axis_clk_freq]
                   set fab_freq_rounded_div2 [expr {$fab_freq_rounded / 2.0}]
                   set_property -dict [list CONFIG.CLKOUT2_USED {true} CONFIG.RESET_TYPE {ACTIVE_LOW} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.PRIM_SOURCE {No_buffer} CONFIG.PRIM_IN_FREQ $fab_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_dac0_${rf_cnt}]
                   connect_bd_net [get_bd_ports dac${dac_no}_axis_aclk_${rf_cnt}] [get_bd_pins clk_wiz_dac0_${rf_cnt}/clk_in1]
                   disconnect_bd_net /dac0_axis_aclk_${rf_cnt} [get_bd_pins ${ipName}_${rf_cnt}/s0_axis_aclk]
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/s0_axis_aclk] [get_bd_pins clk_wiz_dac0_${rf_cnt}/clk_out1]
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/s0_axis_aresetn] [get_bd_pins clk_wiz_dac0_${rf_cnt}/resetn]
                   disconnect_bd_net /s0_axis_aresetn_${rf_cnt} [get_bd_pins ${ipName}_${rf_cnt}/s0_axis_aresetn]
                   connect_bd_net [get_bd_pins clk_wiz_dac0_${rf_cnt}/locked] [get_bd_pins ${ipName}_${rf_cnt}/s0_axis_aresetn]
                 }
               }
             }
           }
           if {([get_property CONFIG.DAC${dac_no}_Fabric_Freq [set ex_des_${rf_cnt}]] <= 516 || $slow_part == 0) || $rf_analyzer == 1} {
             connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_axis_clock] [get_bd_pins ${ipName}_${rf_cnt}/s0_axis_aclk]
             if {$rf_analyzer == 0} {
               connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_div2_axis_clock] [get_bd_pins ${ipName}_${rf_cnt}/s0_axis_aclk]
             }
           } else {
             if {$generation == 3} {
               connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_axis_clock] [get_bd_ports dac0_axis_aclk_${rf_cnt}]
               connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_div2_axis_clock] [get_bd_ports dac0_div2_axis_aclk_${rf_cnt}]
             } else {
               connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_axis_clock] [get_bd_pins clk_wiz_dac0_${rf_cnt}/clk_out1]
               connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_div2_axis_clock] [get_bd_pins clk_wiz_dac0_${rf_cnt}/clk_out2]
             }
           }
           if {$rf_analyzer == 1} {
             make_bd_pins_external  [get_bd_pins dac_source_i_${rf_cnt}/hw_trigger_$dac_no]
             make_bd_pins_external  [get_bd_pins dac_source_i_${rf_cnt}/hw_trigger_en_$dac_no]
			 set_property name dac${dac_no}_hw_trigger_${rf_cnt} [get_bd_ports hw_trigger_${dac_no}_0]
			 set_property name dac${dac_no}_hw_trigger_en_${rf_cnt} [get_bd_ports hw_trigger_en_${dac_no}_0]
           }
         } else {
           if {$rf_analyzer == 0} {
             set freq [get_property CONFIG.DAC${dac_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
             set freq [expr $freq * 1000000]
             #set freq [expr round($freq)]
             puts "Setting DAC${dac_no} source clock to $freq"
             #set_property -dict [list CONFIG.FREQ_HZ $freq CONFIG.CLK_DOMAIN rfdc_ex_dac${dac_no}_axis_aclk ] [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_axis_clock]
             if {[get_property CONFIG.DAC${dac_no}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
                 if {$generation == 3} {
                   set freq_mhz [get_property CONFIG.DAC${dac_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
                   set freq [expr round($freq_mhz * 500000)]
                   create_bd_port -dir I -type clk dac${dac_no}_div2_axis_aclk_${rf_cnt}
                   set_property -dict [ list \
                     CONFIG.FREQ_HZ $freq \
                   ] [get_bd_ports dac${dac_no}_div2_axis_aclk_${rf_cnt}]
                 } else {
                   create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_dac${dac_no}_${rf_cnt}
                   set axis_clk_freq [get_property CONFIG.DAC${dac_no}_Fabric_Freq [set ex_des_${rf_cnt}]]
                   set fab_freq_rounded [format %.3f $axis_clk_freq]
                   set fab_freq_rounded_div2 [expr {$fab_freq_rounded / 2.0}]
                   set_property -dict [list CONFIG.CLKOUT2_USED {true} CONFIG.RESET_TYPE {ACTIVE_LOW} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.PRIM_SOURCE {No_buffer} CONFIG.PRIM_IN_FREQ $fab_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_dac${dac_no}_${rf_cnt}]
                   connect_bd_net [get_bd_ports dac${dac_no}_axis_aclk_${rf_cnt}] [get_bd_pins clk_wiz_dac${dac_no}_${rf_cnt}/clk_in1]
                   disconnect_bd_net /dac${dac_no}_axis_aclk_${rf_cnt} [get_bd_pins ${ipName}_${rf_cnt}/s${dac_no}_axis_aclk]
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/s${dac_no}_axis_aclk] [get_bd_pins clk_wiz_dac${dac_no}_${rf_cnt}/clk_out1]
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/s${dac_no}_axis_aresetn] [get_bd_pins clk_wiz_dac${dac_no}_${rf_cnt}/resetn]
                   disconnect_bd_net /s${dac_no}_axis_aresetn_${rf_cnt} [get_bd_pins ${ipName}_${rf_cnt}/s${dac_no}_axis_aresetn]
                   connect_bd_net [get_bd_pins clk_wiz_dac${dac_no}_${rf_cnt}/locked] [get_bd_pins ${ipName}_${rf_cnt}/s${dac_no}_axis_aresetn]
                 }
             }
           }
           if {([get_property CONFIG.DAC${dac_no}_Fabric_Freq [set ex_des_${rf_cnt}]] <= 516 || $slow_part == 0) || $rf_analyzer == 1} {
             connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_axis_clock] [get_bd_pins ${ipName}_${rf_cnt}/s${dac_no}_axis_aclk]
             if {$rf_analyzer == 0} {
               connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_div2_axis_clock] [get_bd_pins ${ipName}_${rf_cnt}/s${dac_no}_axis_aclk]
             }
           } else {
             if {$generation == 3} {
               connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_axis_clock] [get_bd_ports dac${dac_no}_axis_aclk_${rf_cnt}]
               connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_div2_axis_clock] [get_bd_ports dac${dac_no}_div2_axis_aclk_${rf_cnt}]
             } else {
               connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_axis_clock] [get_bd_pins clk_wiz_dac${dac_no}_${rf_cnt}/clk_out1]
               connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/m${dac_no}_div2_axis_clock] [get_bd_pins clk_wiz_dac${dac_no}_${rf_cnt}/clk_out2]
             }
           }
           if {$rf_analyzer == 1} {
             make_bd_pins_external  [get_bd_pins dac_source_i_${rf_cnt}/hw_trigger_$dac_no]
             make_bd_pins_external  [get_bd_pins dac_source_i_${rf_cnt}/hw_trigger_en_$dac_no]
			 set_property name dac${dac_no}_hw_trigger_${rf_cnt} [get_bd_ports hw_trigger_${dac_no}_0]
             set_property name dac${dac_no}_hw_trigger_en_${rf_cnt} [get_bd_ports hw_trigger_en_${dac_no}_0]
           }
         }
       }
     }
   }
   }
   
   # Instantiate an AXI interconnect component to route the AXI register
   # access to the DUT, the ADC sink and the DAC source
   create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect:1.0 smartconnect_0
   set_property -dict [list CONFIG.NUM_MI $SLR_No CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_0]
   connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins smartconnect_0/aclk]
   connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins smartconnect_0/aresetn]
   if {$rf_analyzer == 0} {
     connect_bd_intf_net [get_bd_intf_ports s_axi] -boundary_type upper [get_bd_intf_pins smartconnect_0/S00_AXI]
   }

   for {set rf_cnt 0} {$rf_cnt < $SLR_No} {incr rf_cnt} {
   create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect:1.0 smartconnect_[expr ${rf_cnt} + 1]
   if {$has_adc == 1 && $has_dac == 1} {
     if {$rf_analyzer == 1 && ($adc_tdd_mode == 1 || $dac_tdd_mode == 1)} {
       set_property -dict [list CONFIG.NUM_MI {4} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_[expr ${rf_cnt} + 1]]
     } else {
       set_property -dict [list CONFIG.NUM_MI {3} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_[expr ${rf_cnt} + 1]]
     }
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/M00_AXI] [get_bd_intf_pins ${ipName}_${rf_cnt}/s_axi]
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/M01_AXI] [get_bd_intf_pins dac_source_i_${rf_cnt}/s_axi]
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/M02_AXI] [get_bd_intf_pins adc_sink_i_${rf_cnt}/s_axi]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins smartconnect_[expr ${rf_cnt} + 1]/aclk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins smartconnect_[expr ${rf_cnt} + 1]/aresetn]
   } elseif {$has_adc == 1 && $has_dac == 0} {
     if {$rf_analyzer == 1 && ($adc_tdd_mode == 1 || $dac_tdd_mode == 1)} {
       set_property -dict [list CONFIG.NUM_MI {3} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_[expr ${rf_cnt} + 1]]
     } else {
       set_property -dict [list CONFIG.NUM_MI {2} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_[expr ${rf_cnt} + 1]]
     }
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/M00_AXI] [get_bd_intf_pins ${ipName}_${rf_cnt}/s_axi]
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/M01_AXI] [get_bd_intf_pins adc_sink_i_${rf_cnt}/s_axi]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins smartconnect_[expr ${rf_cnt} + 1]/aclk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins smartconnect_[expr ${rf_cnt} + 1]/aresetn]
   } elseif {$has_adc == 0 && $has_dac == 1} {
     if {$rf_analyzer == 1 && ($adc_tdd_mode == 1 || $dac_tdd_mode == 1)} {
       set_property -dict [list CONFIG.NUM_MI {3} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_[expr ${rf_cnt} + 1]]
     } else {
       set_property -dict [list CONFIG.NUM_MI {2} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_[expr ${rf_cnt} + 1]]
     }
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/M00_AXI] [get_bd_intf_pins ${ipName}_${rf_cnt}/s_axi]
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/M01_AXI] [get_bd_intf_pins dac_source_i_${rf_cnt}/s_axi]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins smartconnect_[expr ${rf_cnt} + 1]/aclk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins smartconnect_[expr ${rf_cnt} + 1]/aresetn]
   } else {
     if {$rf_analyzer == 1 && ($adc_tdd_mode == 1 || $dac_tdd_mode == 1)} {
       set_property -dict [list CONFIG.NUM_MI {2} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_[expr ${rf_cnt} + 1]]
     } else {
       set_property -dict [list CONFIG.NUM_MI {1} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_[expr ${rf_cnt} + 1]]
     }
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/M00_AXI] [get_bd_intf_pins ${ipName}_${rf_cnt}/s_axi]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins smartconnect_[expr ${rf_cnt} + 1]/aclk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins smartconnect_[expr ${rf_cnt} + 1]/aresetn]
   }
   if {$rf_analyzer == 0} {
     connect_bd_intf_net [get_bd_intf_ports s_axi] -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/S00_AXI]
   }
   }

   for {set rf_cnt 0} {$rf_cnt < $SLR_No} {incr rf_cnt} {
   if {$has_adc == 1} {
     set freq [get_property CONFIG.Axiclk_Freq [set ex_des_${rf_cnt}]]
     set freq [expr $freq * 1000000]
     set freq [expr round($freq)]
     puts "Setting ADC sink AXI clock to $freq"
     #set_property -dict [list CONFIG.FREQ_HZ ${freq}.0 CONFIG.CLK_DOMAIN rfdc_ex_s_axi_aclk ] [get_bd_pins adc_sink_i_${rf_cnt}/s_axi_aclk]
     connect_bd_net [get_bd_pins adc_sink_i_${rf_cnt}/s_axi_aclk] [get_bd_ports s_axi_aclk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins adc_sink_i_${rf_cnt}/s_axi_aresetn]
   }
   if {$has_dac == 1} {
     set freq [get_property CONFIG.Axiclk_Freq [set ex_des_${rf_cnt}]]
     set freq [expr $freq * 1000000]
     set freq [expr round($freq)]
     puts "Setting DAC source AXI clock to $freq"
     #set_property -dict [list CONFIG.FREQ_HZ ${freq}.0 CONFIG.CLK_DOMAIN rfdc_ex_s_axi_aclk ] [get_bd_pins dac_source_i_${rf_cnt}/s_axi_aclk]
     connect_bd_net [get_bd_pins dac_source_i_${rf_cnt}/s_axi_aclk] [get_bd_ports s_axi_aclk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins dac_source_i_${rf_cnt}/s_axi_aresetn]
   }
   
   set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ${ipName}_${rf_cnt}]]
   set pin_list [get_bd_pins -of_objects  [get_bd_cells ${ipName}_${rf_cnt}]]
   set len [string length ${ipName}_${rf_cnt}]
   
   # Connect up the signal detect block if required
   if {[get_property CONFIG.Calibration_Freeze [set ex_des_${rf_cnt}]]} {
     
     # Instantiate a signal detect block for each AXI-S interface
     set no_of_components 0
     if {$generation != 3} {
       foreach interface $if_list {
         set sub_str [string range $interface [expr $len+6] [expr $len+9]]
         if {[string index $interface [expr $len+2]] == "m" && $sub_str == "axis"} {
           set i [string index $interface [expr $len+3]]
           set j [string index $interface [expr $len+4]]
           create_bd_cell -type module -reference ${ipName}_exdes_signal_lost_fsm signal_lost_fsm_adc${i}${j}_${rf_cnt}
           set input_width [expr ([get_property CONFIG.ADC_Data_Width${i}${j} [set ex_des_${rf_cnt}]]*16)]
           set_property -dict [list CONFIG.INPUT_WIDTH $input_width] [get_bd_cells signal_lost_fsm_adc${i}${j}_${rf_cnt}]
           connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}_${rf_cnt}/adc_axis_tdata] [get_bd_pins ${ipName}_${rf_cnt}/m${i}${j}_axis_tdata]
           connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}_${rf_cnt}/adc_axis_tvalid] [get_bd_pins ${ipName}_${rf_cnt}/m${i}${j}_axis_tvalid]
           if {[get_property CONFIG.ADC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
             connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}_${rf_cnt}/adc_axis_aclk] [get_bd_pins ${ipName}_${rf_cnt}/m0_axis_aclk]
             connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}_${rf_cnt}/adc_axis_aresetn] [get_bd_pins ${ipName}_${rf_cnt}/m0_axis_aresetn]
           } else {
             connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}_${rf_cnt}/adc_axis_aclk] [get_bd_pins ${ipName}_${rf_cnt}/m${i}_axis_aclk]
             connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}_${rf_cnt}/adc_axis_aresetn] [get_bd_pins ${ipName}_${rf_cnt}/m${i}_axis_aresetn]
           }
           connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}_${rf_cnt}/axi_clk] [get_bd_ports s_axi_aclk]
           if {$no_of_components == 0} {
             group_bd_cells signal_detect_${rf_cnt} [get_bd_cells signal_lost_fsm_adc${i}${j}_${rf_cnt}]
           } else {
             move_bd_cells signal_detect_${rf_cnt} [get_bd_cells signal_lost_fsm_adc${i}${j}_${rf_cnt}]
           }
           set no_of_components [expr {$no_of_components + 1}]
         }
       }
     
       # The connections to the calibration freeze input of the
       # IP depends on the device and the mixer_type
       foreach pin $pin_list {
         set i [string index $pin [expr $len+5]]
         if {([regexp -- {[0-9]} $i] == 1)} {
           if {[lindex $adc_tile_list $i] == 4} {
             set sub_str [string range $pin [expr $len+8] [expr $len+21]]
             if {$sub_str == "int_cal_freeze"} {
               set j [string index $pin [expr $len+6]]
               set mixer_config [get_property CONFIG.ADC_Mixer_Mode${i}${j} [set ex_des_${rf_cnt}]]
               if {$mixer_config != 1} {
                 connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/adc${i}${j}_int_cal_freeze] [get_bd_pins signal_detect_${rf_cnt}/signal_lost_fsm_adc${i}${j}_${rf_cnt}/signal_lost]
               } else {
                 if {$j < 2} {
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/adc${i}${j}_int_cal_freeze] [get_bd_pins signal_detect_${rf_cnt}/signal_lost_fsm_adc${i}0_${rf_cnt}/signal_lost]
                 } else {
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/adc${i}${j}_int_cal_freeze] [get_bd_pins signal_detect_${rf_cnt}/signal_lost_fsm_adc${i}2_${rf_cnt}/signal_lost]
                 }
               }
             }
           } else {
             set sub_str [string range $pin [expr $len+10] [expr $len+23]]
             if {$sub_str == "int_cal_freeze"} {
               set j [string range $pin [expr $len+7] [expr $len+8]]
               if {$j == "01"} {
                 set mixer_config [get_property CONFIG.ADC_Mixer_Mode${i}0 [set ex_des_${rf_cnt}]]
                 if {$mixer_config == 0} {
                   # Real to IQ
                   create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}
                   set_property -dict [list CONFIG.C_SIZE {1} CONFIG.C_OPERATION {or} CONFIG.LOGO_FILE {data/sym_orgate.png}] [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}]
                   connect_bd_net [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}/Op1] [get_bd_pins signal_detect_${rf_cnt}/signal_lost_fsm_adc${i}0_${rf_cnt}/signal_lost]
                   connect_bd_net [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}/Op2] [get_bd_pins signal_detect_${rf_cnt}/signal_lost_fsm_adc${i}1_${rf_cnt}/signal_lost]
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/adc${i}_${j}_int_cal_freeze] [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}/Res]
                   move_bd_cells signal_detect_${rf_cnt} [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}]
                   set no_of_components [expr {$no_of_components + 1}]
                 } else {
                   # IQ to IQ or Real to real
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/adc${i}_${j}_int_cal_freeze] [get_bd_pins signal_detect_${rf_cnt}/signal_lost_fsm_adc${i}0_${rf_cnt}/signal_lost]
                 }
               } else {
                 set mixer_config [get_property CONFIG.ADC_Mixer_Mode${i}2 [set ex_des_${rf_cnt}]]
                 if {$mixer_config == 0} {
                   # Real to IQ
                   create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}
                   set_property -dict [list CONFIG.C_SIZE {1} CONFIG.C_OPERATION {or} CONFIG.LOGO_FILE {data/sym_orgate.png}] [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}]
                   connect_bd_net [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}/Op1] [get_bd_pins signal_detect_${rf_cnt}/signal_lost_fsm_adc${i}2_${rf_cnt}/signal_lost]
                   connect_bd_net [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}/Op2] [get_bd_pins signal_detect_${rf_cnt}/signal_lost_fsm_adc${i}3_${rf_cnt}/signal_lost]
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/adc${i}_${j}_int_cal_freeze] [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}/Res]
                   move_bd_cells signal_detect_${rf_cnt} [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}]
                   set no_of_components [expr {$no_of_components + 1}]
                 } elseif {$mixer_config == 1} {
                   # IQ to IQ
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/adc${i}_${j}_int_cal_freeze] [get_bd_pins signal_detect_${rf_cnt}/signal_lost_fsm_adc${i}1_${rf_cnt}/signal_lost]
                 } else {
                   # Real to real
                   connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/adc${i}_${j}_int_cal_freeze] [get_bd_pins signal_detect_${rf_cnt}/signal_lost_fsm_adc${i}2_${rf_cnt}/signal_lost]
                 }
               }
             }
           }
         }
       }
     } else {
       # The connections to the calibration freeze input of the
       # IP depends on the device and the mixer_type
       # Just connect up to the signal detect output via an inverter 
       # on the gen 3 devices.
       foreach pin $pin_list {
         set i [string index $pin [expr $len+5]]
         if {([regexp -- {[0-9]} $i] == 1)} {
           if {[lindex $adc_tile_list $i] == 4} {
             set sub_str [string range $pin [expr $len+8] [expr $len+21]]
             if {$sub_str == "int_cal_freeze"} {
               set j [string index $pin [expr $len+6]]
               create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}
               set_property -dict [list CONFIG.C_SIZE {1} CONFIG.C_OPERATION {not} CONFIG.LOGO_FILE {data/sym_notgate.png}] [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}]
               connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/adc${i}${j}_int_cal_freeze] [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}/Res]
               connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/adc${i}${j}_sig_detect] [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}/Op1]
               if {$no_of_components == 0} {
                 group_bd_cells signal_detect_${rf_cnt} [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}]
               } else {
                 move_bd_cells signal_detect_${rf_cnt} [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}]
               }
               set no_of_components [expr {$no_of_components + 1}]
             }
           } else {
             set sub_str [string range $pin [expr $len+10] [expr $len+23]]
             if {$sub_str == "int_cal_freeze"} {
               set j [string range $pin [expr $len+7] [expr $len+8]]
               create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}
               set_property -dict [list CONFIG.C_SIZE {1} CONFIG.C_OPERATION {not} CONFIG.LOGO_FILE {data/sym_notgate.png}] [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}]
               connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/adc${i}_${j}_int_cal_freeze] [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}/Res]
               connect_bd_net [get_bd_pins ${ipName}_${rf_cnt}/adc${i}_${j}_sig_detect] [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}/Op1]
               if {$no_of_components == 0} {
                 group_bd_cells signal_detect_${rf_cnt} [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}]
               } else {
                 move_bd_cells signal_detect_${rf_cnt} [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}_${rf_cnt}]
               }
               set no_of_components [expr {$no_of_components + 1}]
             }
           }
         }
       }
     }
   }

   if {[get_property CONFIG.DAC_NCO_RTS [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_NCO_RTS [set ex_des_${rf_cnt}]]} {
     
     create_bd_cell -type module -reference ${ipName}_exdes_nco_ctrl_wrapper nco_ctrl_i_${rf_cnt}
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins nco_ctrl_i_${rf_cnt}/clk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins nco_ctrl_i_${rf_cnt}/reset]

     foreach interface $if_list {
       for {set i 0} {$i < 4} {incr i} {
         if {$interface == "/${ipName}_${rf_cnt}/dac${i}_nco"} {
           connect_bd_intf_net [get_bd_intf_pins nco_ctrl_i_${rf_cnt}/dac${i}_nco] [get_bd_intf_pins ${ipName}_${rf_cnt}/dac${i}_nco]
         }
         if {$interface == "/${ipName}_${rf_cnt}/adc${i}_nco"} {
           connect_bd_intf_net [get_bd_intf_pins nco_ctrl_i_${rf_cnt}/adc${i}_nco] [get_bd_intf_pins ${ipName}_${rf_cnt}/adc${i}_nco]
         }         
       }
     }
     create_bd_port -dir I start_update_${rf_cnt}
     connect_bd_net [get_bd_ports start_update_${rf_cnt}] [get_bd_pins nco_ctrl_i_${rf_cnt}/start_update]
   }
   
   if {[get_property CONFIG.DAC_VOP_RTS [set ex_des_${rf_cnt}]]} {
     
     create_bd_cell -type module -reference ${ipName}_exdes_vop_ctrl_wrapper vop_ctrl_i_${rf_cnt}
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins vop_ctrl_i_${rf_cnt}/clk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins vop_ctrl_i_${rf_cnt}/reset]

     foreach interface $if_list {
       for {set i 0} {$i < 4} {incr i} {
         if {$interface == "/${ipName}_${rf_cnt}/dac${i}_vop_rts"} {
           connect_bd_intf_net [get_bd_intf_pins vop_ctrl_i_${rf_cnt}/dac${i}_vop] [get_bd_intf_pins ${ipName}_${rf_cnt}/dac${i}_vop_rts]
         }         
       }
     }
     create_bd_port -dir I vop_start_update_${rf_cnt}
     connect_bd_net [get_bd_ports vop_start_update_${rf_cnt}] [get_bd_pins vop_ctrl_i_${rf_cnt}/start_update]
   } 

   set no_of_1bit_consts 0
   set no_of_2bit_consts 0
   set no_of_3bit_consts 0
   set no_of_15bit_consts 0
   set no_of_consts 0
   set no_of_48bit_consts 0
   set no_of_18bit_consts 0
   set no_of_6bit_consts 0
   set no_of_5bit_consts 0
   set no_of_10bit_consts 0
   # Generate a block of constants to tie pins off to if:
   # Debug ports are enabled
   # Real time signal ports are enabled.
   
   if {[get_property CONFIG.ADC_Debug [set ex_des_${rf_cnt}]] || [get_property CONFIG.DAC_Debug [set ex_des_${rf_cnt}]] ||
       [get_property CONFIG.ADC_RTS [set ex_des_${rf_cnt}]] || [get_property CONFIG.DAC_RTS [set ex_des_${rf_cnt}]] || 
       [get_property CONFIG.DAC_NCO_RTS [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_NCO_RTS [set ex_des_${rf_cnt}]] ||
       [get_property CONFIG.DAC_VOP_RTS [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_DSA_RTS [set ex_des_${rf_cnt}]] } {
     
     # Connect up the debug ports if necessary
     if {[get_property CONFIG.ADC_Debug [set ex_des_${rf_cnt}]]} {
       for {set i 0} {$i < 4} {incr i} {
         if {[get_property CONFIG.ADC${i}_Enable [set ex_des_${rf_cnt}]]} {
           # Tie debug inputs low
           if {$no_of_15bit_consts == 0} {
             create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_15_${rf_cnt}
             set_property -dict [list CONFIG.CONST_WIDTH {15} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_15_${rf_cnt}]
             if {$no_of_consts == 0} {
               group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_15_${rf_cnt}]
             } else {
               move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_15_${rf_cnt}]
             }
             set no_of_15bit_consts [expr {$no_of_15bit_consts + 1}]
             set no_of_consts [expr {$no_of_consts + 1}]
           }
           connect_bd_net [get_bd_pins constants_${rf_cnt}/xlconstant_15_${rf_cnt}/dout] [get_bd_pins ${ipName}_${rf_cnt}/adc${i}_cmn_control]
         }
       }
     }
     
     if {[get_property CONFIG.DAC_Debug [set ex_des_${rf_cnt}]]} {
       for {set i 0} {$i < 4} {incr i} {
         if {[get_property CONFIG.DAC${i}_Enable [set ex_des_${rf_cnt}]]} {
           # Tie the debug inputs low
           if {$no_of_15bit_consts == 0} {
             create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_15_${rf_cnt}
             set_property -dict [list CONFIG.CONST_WIDTH {15} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_15_${rf_cnt}]
             if {$no_of_consts == 0} {
               group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_15_${rf_cnt}]
             } else {
               move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_15_${rf_cnt}]
             }
             set no_of_15bit_consts [expr {$no_of_15bit_consts + 1}]
             set no_of_consts [expr {$no_of_consts + 1}]
           }
           connect_bd_net [get_bd_pins constants_${rf_cnt}/xlconstant_15_${rf_cnt}/dout] [get_bd_pins ${ipName}_${rf_cnt}/dac${i}_cmn_control]
         }
       }
     }
     
     # Connect up the real time signal ports if necessary
     if {[get_property CONFIG.ADC_RTS [set ex_des_${rf_cnt}]]} {

       if {$no_of_1bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0_${rf_cnt}
         set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0_${rf_cnt}]
         if {$no_of_consts == 0} {
           group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
         } else {
           move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
         }
         set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       }
       
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+8] [expr $len+15]]
         if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "pl_event"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
         }
         if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "ysref_ga"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
         }
         if {$generation == 3} {
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "clear_ov"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
           }
           set sub_str [string range $pin [expr $len+10] [expr $len+17]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "clear_ov"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
           }
         }
         set sub_str [string range $pin [expr $len+8] [expr $len+15]]
         if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "clear_or"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
         }
         set sub_str [string range $pin [expr $len+10] [expr $len+17]]
         if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "clear_or"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
         }
       }
     }
          
     if {[get_property CONFIG.ADC_DSA_RTS [set ex_des_${rf_cnt}]]} {

       if {$no_of_1bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0_${rf_cnt}
         set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0_${rf_cnt}]
         if {$no_of_consts == 0} {
           group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
         } else {
           move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
         }
         set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       }
       
       if {$generation == 3} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_5_${rf_cnt}
         if {$silicon_revision == 0} {
           set_property -dict [list CONFIG.CONST_WIDTH {5} CONFIG.CONST_VAL {22}] [get_bd_cells xlconstant_5_${rf_cnt}]
         } else {
           set_property -dict [list CONFIG.CONST_WIDTH {5} CONFIG.CONST_VAL {27}] [get_bd_cells xlconstant_5_${rf_cnt}]
         }
         if {$no_of_consts == 0} {
           group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_5_${rf_cnt}]
         } else {
           move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_5_${rf_cnt}]
         }
         set no_of_5bit_consts [expr {$no_of_5bit_consts + 1}]
         foreach pin $pin_list {
           set sub_str [string range $pin [expr $len+8] [expr $len+15]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "dsa_code"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_5_${rf_cnt}/dout]
           }
           set sub_str [string range $pin [expr $len+7] [expr $len+16]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "dsa_update"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
           }
           set sub_str [string range $pin [expr $len+10] [expr $len+17]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "dsa_code"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_5_${rf_cnt}/dout]
           }
         }
       }
     }
     
     if {[get_property CONFIG.DAC_RTS [set ex_des_${rf_cnt}]]} {
     	 
       if {$no_of_3bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_3_${rf_cnt}
         set_property -dict [list CONFIG.CONST_WIDTH {3} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_3_${rf_cnt}]
         if {$no_of_consts == 0} {
           group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_3_${rf_cnt}]
         } else {
           move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_3_${rf_cnt}]
         }
         set no_of_3bit_consts [expr {$no_of_3bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       }
       
       if {$no_of_1bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0_${rf_cnt}
         set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0_${rf_cnt}]
         if {$no_of_consts == 0} {
           group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
         } else {
           move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
         }
         set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       }
       
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+8] [expr $len+15]]
         if {[string range $pin [expr $len+2] [expr $len+4]] == "dac" && $sub_str == "pl_event"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
         }
         if {[string range $pin [expr $len+2] [expr $len+4]] == "dac" && $sub_str == "ysref_ga"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
         }
       }
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+8] [expr $len+20]]
         if {[string range $pin [expr $len+2] [expr $len+4]] == "dac" && $sub_str == "fast_shutdown"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_3_${rf_cnt}/dout]
         }
       }
     }
     
     if {[get_property CONFIG.DAC_VOP_RTS [set ex_des_${rf_cnt}]]} {
       set vop_pin_list [get_bd_pins -of_objects  [get_bd_cells vop_ctrl_i_${rf_cnt}]]
       if {$generation == 3} {
         if {$no_of_10bit_consts == 0} {
           create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_10_${rf_cnt}
           set_property -dict [list CONFIG.CONST_WIDTH {10} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_10_${rf_cnt}]
           if {$no_of_consts == 0} {
             group_bd_cells constants [get_bd_cells xlconstant_10_${rf_cnt}]
           } else {
             move_bd_cells constants [get_bd_cells xlconstant_10_${rf_cnt}]
           }
           set no_of_10bit_consts [expr {$no_of_10bit_consts + 1}]
           set no_of_consts [expr {$no_of_consts + 1}]
         }
       
         foreach pin $vop_pin_list {
           for {set i 0} {$i < 4} {incr i} {
             for {set j 0} {$j < 4} {incr j} {
               if {$pin == "/vop_ctrl_i_${rf_cnt}/usr_dac${i}${j}_vop_code"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_10_${rf_cnt}/dout]
               }
             }
           }
         }
       }
     }

     if {[get_property CONFIG.DAC_NCO_RTS [set ex_des_${rf_cnt}]]} {
       set nco_pin_list [get_bd_pins -of_objects  [get_bd_cells nco_ctrl_i_${rf_cnt}]]

       if {$no_of_48bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_48_${rf_cnt}
         set_property -dict [list CONFIG.CONST_WIDTH {48} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_48_${rf_cnt}]
         if {$no_of_consts == 0} {
           group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_48_${rf_cnt}]
         } else {
           move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_48_${rf_cnt}]
         }
         set no_of_48bit_consts [expr {$no_of_48bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]         
       }
       if {$no_of_18bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_18_${rf_cnt}
         set_property -dict [list CONFIG.CONST_WIDTH {18} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_18_${rf_cnt}]
         if {$no_of_consts == 0} {
           group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_18_${rf_cnt}]
         } else {
           move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_18_${rf_cnt}]
         }
         set no_of_18bit_consts [expr {$no_of_18bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]         
       }
       if {$no_of_1bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0_${rf_cnt}
         set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0_${rf_cnt}]
         if {$no_of_consts == 0} {
           group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
         } else {
           move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
         }
         set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       } 
       if {$no_of_6bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_6_${rf_cnt}
         set_property -dict [list CONFIG.CONST_WIDTH {6} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_6_${rf_cnt}]
         if {$no_of_consts == 0} {
           group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_6_${rf_cnt}]
         } else {
           move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_6_${rf_cnt}]
         }
         set no_of_6bit_consts [expr {$no_of_6bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       }                 

       foreach pin $nco_pin_list {
         for {set i 0} {$i < 4} {incr i} {
           for {set j 0} {$j < 4} {incr j} {
             if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_dac${i}${j}_nco_freq"} {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_48_${rf_cnt}/dout]
             }
             if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_dac${i}${j}_nco_phase"} {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_18_${rf_cnt}/dout]
             }
             if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_dac${i}${j}_nco_phase_rst"} {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
             }
             if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_dac${i}${j}_nco_update_en"} {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_6_${rf_cnt}/dout]
             }                                           
           }
           if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_dac${i}_sysref_int_reenable"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
           }
           if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_dac${i}_sysref_int_gating"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
           }             
         }
       }
     }

     if {[get_property CONFIG.ADC_NCO_RTS [set ex_des_${rf_cnt}]]} {
       set nco_pin_list [get_bd_pins -of_objects  [get_bd_cells nco_ctrl_i_${rf_cnt}]]

       if {$no_of_48bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_48_${rf_cnt}
         set_property -dict [list CONFIG.CONST_WIDTH {48} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_48_${rf_cnt}]
         if {$no_of_consts == 0} {
           group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_48_${rf_cnt}]
         } else {
           move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_48_${rf_cnt}]
         }
         set no_of_48bit_consts [expr {$no_of_48bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]         
       }
       if {$no_of_18bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_18_${rf_cnt}
         set_property -dict [list CONFIG.CONST_WIDTH {18} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_18_${rf_cnt}]
         if {$no_of_consts == 0} {
           group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_18_${rf_cnt}]
         } else {
           move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_18_${rf_cnt}]
         }
         set no_of_18bit_consts [expr {$no_of_18bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]         
       }
       if {$no_of_1bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0_${rf_cnt}
         set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0_${rf_cnt}]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_0_${rf_cnt}]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_0_${rf_cnt}]
         }
         set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       } 
       if {$no_of_6bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_6_${rf_cnt}
         set_property -dict [list CONFIG.CONST_WIDTH {6} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_6_${rf_cnt}]
         if {$no_of_consts == 0} {
           group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_6_${rf_cnt}]
         } else {
           move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_6_${rf_cnt}]
         }
         set no_of_6bit_consts [expr {$no_of_6bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       }                 

       foreach pin $nco_pin_list {
         for {set i 0} {$i < 4} {incr i} {
           if {[lindex $adc_tile_list $i] == 4} {
             for {set j 0} {$j < 4} {incr j} {
               if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_adc${i}${j}_nco_freq"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_48_${rf_cnt}/dout]
               }
               if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_adc${i}${j}_nco_phase"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_18_${rf_cnt}/dout]
               }
               if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_adc${i}${j}_nco_phase_rst"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
               }
               if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_adc${i}${j}_nco_update_en"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_6_${rf_cnt}/dout]
               }                                       
             }
           } else {
             for {set j 0} {$j < 4} {incr j 2} {
               set jPlus [expr {$j+1}]
               if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_adc${i}_${j}${jPlus}_nco_freq"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_48_${rf_cnt}/dout]
               }
               if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_adc${i}_${j}${jPlus}_nco_phase"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_18_${rf_cnt}/dout]
               }
               if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_adc${i}_${j}${jPlus}_nco_phase_rst"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
               }
               if {$pin == "/nco_ctrl_i_${rf_cnt}/usr_adc${i}_${j}${jPlus}_nco_update_en"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_6_${rf_cnt}/dout]
               }                                       
             }
           } 
         }
       }       
     }     

   }
   
   if {$rf_analyzer == 1} {
     # Connect up the TDD module
     if {$generation == 3} {  
       if {$adc_tdd_mode == 1 || $dac_tdd_mode == 1} {
         create_bd_cell -type module -reference ${ipName}_exdes_tddrtsctrl tdd_module_i_${rf_cnt}
         connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins tdd_module_i_${rf_cnt}/s_axi_aclk]
         connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins tdd_module_i_${rf_cnt}/s_axi_aresetn]
         
         if {$has_adc == 1 && $has_dac == 1} {
           connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/M03_AXI] [get_bd_intf_pins tdd_module_i_${rf_cnt}/s_axi]
         } elseif {$has_adc == 1 && $has_dac == 0} {
           connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/M02_AXI] [get_bd_intf_pins tdd_module_i_${rf_cnt}/s_axi]
         } elseif {$has_adc == 0 && $has_dac == 1} {
           connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/M01_AXI] [get_bd_intf_pins tdd_module_i_${rf_cnt}/s_axi]
         } else {
           connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_[expr ${rf_cnt} + 1]/M00_AXI] [get_bd_intf_pins tdd_module_i_${rf_cnt}/s_axi]
         }   
   
         set tdd_pin_list [get_bd_pins -of_objects  [get_bd_cells tdd_module_i_${rf_cnt}]]
         
         foreach pin $tdd_pin_list {
           for {set i 0} {$i < 4} {incr i} {
             if {$pin == "/tdd_module_i_${rf_cnt}/dac${i}_clk"} {
               if {[get_property CONFIG.DAC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins ${ipName}_${rf_cnt}/s0_axis_aclk]
               } else {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins ${ipName}_${rf_cnt}/s${i}_axis_aclk]
               }
             }
             if {$pin == "/tdd_module_i_${rf_cnt}/adc${i}_clk"} {
               if {[get_property CONFIG.ADC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins ${ipName}_${rf_cnt}/m0_axis_aclk]
               } else {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins ${ipName}_${rf_cnt}/m${i}_axis_aclk]
               }
             }
             if {$pin == "/tdd_module_i_${rf_cnt}/hw_trigger_en_${i}"} {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_pins adc_sink_i_${rf_cnt}/hw_trigger_en_${i}]
             }
             if {$pin == "/tdd_module_i_${rf_cnt}/trigger_${i}"} {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_pins adc_sink_i_${rf_cnt}/hw_trigger_${i}]
             }
             for {set j 0} {$j < 4} {incr j} {
               if {$pin == "/tdd_module_i_${rf_cnt}/dac${i}${j}_tdd_mode"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins ${ipName}_${rf_cnt}/dac${i}${j}_tdd_mode]
               }
               if {$pin == "/tdd_module_i_${rf_cnt}/adc${i}${j}_tdd_mode"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins ${ipName}_${rf_cnt}/adc${i}${j}_tdd_mode]
               }                                    
             }
           }
         }
       }
       
       if {$adc_tdd_obs_mode == 1} {
         if {$no_of_1bit_consts == 0} {
           create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0_${rf_cnt}
           set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0_${rf_cnt}]
           if {$no_of_consts == 0} {
             group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
           } else {
             move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
           }
           set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
           set no_of_consts [expr {$no_of_consts + 1}]
         }
         foreach pin $pin_list {
           set sub_str [string range $pin [expr $len+8] [expr $len+14]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "tdd_obs"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
           }
         }
       }
     }
   } else {
     # Tie the TDD mode pins low
     if {$generation == 3} {       
       if {$adc_tdd_mode == 1} {
         if {$no_of_1bit_consts == 0} {
           create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0_${rf_cnt}
           set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0_${rf_cnt}]
           if {$no_of_consts == 0} {
             group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
           } else {
             move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
           }
           set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
           set no_of_consts [expr {$no_of_consts + 1}]
         }
         foreach pin $pin_list {
           set sub_str [string range $pin [expr $len+8] [expr $len+15]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "tdd_mode"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
           }
         }
       }
       
       if {$adc_tdd_obs_mode == 1} {
         if {$no_of_1bit_consts == 0} {
           create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0_${rf_cnt}
           set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0_${rf_cnt}]
           if {$no_of_consts == 0} {
             group_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
           } else {
             move_bd_cells constants_${rf_cnt} [get_bd_cells xlconstant_0_${rf_cnt}]
           }
           set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
           set no_of_consts [expr {$no_of_consts + 1}]
         }
         foreach pin $pin_list {
           set sub_str [string range $pin [expr $len+8] [expr $len+14]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "tdd_obs"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
           }
         }
       }
       
       if {$dac_tdd_mode == 1} {
         if {$no_of_1bit_consts == 0} {
           create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0_${rf_cnt}
           set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0_${rf_cnt}]
           if {$no_of_consts == 0} {
             group_bd_cells constants [get_bd_cells xlconstant_0_${rf_cnt}]
           } else {
             move_bd_cells constants [get_bd_cells xlconstant_0_${rf_cnt}]
           }
           set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
           set no_of_consts [expr {$no_of_consts + 1}]
         }
         foreach pin $pin_list {
           set sub_str [string range $pin [expr $len+8] [expr $len+15]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "dac" && $sub_str == "tdd_mode"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants_${rf_cnt}/xlconstant_0_${rf_cnt}/dout]
           }
         }
       }
     }
   }
   }
   
   if {$rf_analyzer == 1} {
  
     group_bd_cells ex_design [get_bd_cells smartconnect_0]
     for {set rf_cnt 0} {$rf_cnt < $SLR_No} {incr rf_cnt} {
     move_bd_cells ex_design [get_bd_cells smartconnect_[expr ${rf_cnt} + 1]]
     if {$has_adc == 1} {
       move_bd_cells ex_design [get_bd_cells adc_sink_i_${rf_cnt}]
     }
     if {$has_dac == 1} {
       move_bd_cells ex_design [get_bd_cells dac_source_i_${rf_cnt}]
     }
     if {$adc_tdd_mode == 1 || $dac_tdd_mode == 1} {
       move_bd_cells ex_design [get_bd_cells tdd_module_i_${rf_cnt}]
     }
     move_bd_cells ex_design [get_bd_cells ${ipName}_${rf_cnt}]
     if {$no_of_1bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants_${rf_cnt}]
     } elseif {$no_of_3bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants_${rf_cnt}]
     } elseif {$no_of_15bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants_${rf_cnt}]
     } elseif {$no_of_6bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants_${rf_cnt}]
     } elseif {$no_of_48bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants_${rf_cnt}]
     } elseif {$no_of_2bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants_${rf_cnt}]
     } elseif {$no_of_10bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants_${rf_cnt}]
     }
     if {[get_property CONFIG.Calibration_Freeze [set ex_des_${rf_cnt}]]} {
       move_bd_cells ex_design [get_bd_cells signal_detect_${rf_cnt}]
     }
     if {[get_property CONFIG.DAC_NCO_RTS [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_NCO_RTS [set ex_des_${rf_cnt}]]} {
       move_bd_cells ex_design [get_bd_cells nco_ctrl_i_${rf_cnt}]
     }
     if {[get_property CONFIG.DAC_VOP_RTS [set ex_des_${rf_cnt}]]} {
       move_bd_cells ex_design [get_bd_cells vop_ctrl_i_${rf_cnt}]
     }
     if {$trigger_const_0 > 0} {
       move_bd_cells ex_design [get_bd_cells xlconstant_trigger_0_${rf_cnt}]
     }
	 }
   
     set pvr0 0
     set pvr1 0
     set board [get_property BOARD_PART [get_project]]
     if {$board != {}} {
       regexp ([0-9]{3,10}) $board board
       if {$board == 111} {set pvr1 1}
       if {$board == 1275} {set pvr1 2}
     }

     set part [get_parts -of_objects [get_project]]
     set family [get_property family [get_parts $part]]
     if {[regexp "zynquplus.*" $family] == 1} {
		if {[regexp (.+)-(.+)-(.+)-(.+) $part -> size package speed temp] == 1 && [regexp -nocase -- {xczu67dr_jfmzq\d+dr.*} $device] == 1} {
    	  set pvr0 0
     	  set pvr1 1
     	  switch $size {
     	     xczu67dr_jfmzq68dr  {set pvr0 05}
	     	 xczu67dr_jfmzq52dr	 {set pvr0 02}
     	     default 			 {set pvr0 00}
     	  }
		} elseif {[regexp .+([0-9]{2}).+-.+([0-9]{4})-(.+)-(.+) $part -> size package speed temp] == 1} {
     	  set pvr0 0
     	  switch $size {
     	    25 {if {$package == 1156} {set pvr0 01} else {set pvr0 02}}
     	    27 {if {$package == 1156} {set pvr0 03} else {set pvr0 04}}
     	    28 {if {$package == 1156} {set pvr0 05} else {set pvr0 04}}
     	    29 {set pvr0 07}
     	    39 {set pvr0 08}
     	    43 {if {$temp == "es1"} {set pvr0 10} else {set pvr0 20}}
     	    46 {if {$temp == "es1"} {set pvr0 11} else {set pvr0 21}}
     	    47 {if {$temp == "es1"} {if {$package == 1156} {set pvr0 12} else {set pvr0 13}} else {if {$package == 1156} {set pvr0 22} else {set pvr0 23}}}
     	    48 {if {$temp == "es1"} {if {$package == 1156} {set pvr0 14} else {set pvr0 15}} else {if {$package == 1156} {set pvr0 24} else {set pvr0 25}}}
     	    49 {if {$temp == "es1"} {set pvr0 16} else {set pvr0 26}}
     	    58 {if {$temp == "es1"} {if {$package == 1156} {set pvr0 17} else {set pvr0 18}} else {if {$package == 1156} {set pvr0 27} else {set pvr0 28}}}
     	    59 {if {$temp == "es1"} {set pvr0 19} else {set pvr0 29}}
     	    42 {set pvr0 30}
     	    65 {set pvr0 31}
     	    67 {set pvr0 32}
     	    55 {set pvr0 33}
     	    57 {set pvr0 34}
     	    default {set pvr0 00}
     	  }
     	} elseif {[regexp .+([0-9]{2}).+-die-(.+)-(.+) $part -> size package speed temp] == 1} {
     	  set pvr0 0
     	  switch $size {
     	    25 {if {$package == 1156} {set pvr0 01} else {set pvr0 02}}
     	    27 {if {$package == 1156} {set pvr0 03} else {set pvr0 04}}
     	    28 {if {$package == 1156} {set pvr0 05} else {set pvr0 04}}
     	    29 {set pvr0 07}
     	    39 {set pvr0 08}
     	    43 {if {$temp == "es1"} {set pvr0 10} else {set pvr0 20}}
     	    46 {if {$temp == "es1"} {set pvr0 11} else {set pvr0 21}}
     	    47 {if {$temp == "es1"} {if {$package == 1156} {set pvr0 12} else {set pvr0 13}} else {if {$package == 1156} {set pvr0 22} else {set pvr0 23}}}
     	    48 {if {$temp == "es1"} {if {$package == 1156} {set pvr0 14} else {set pvr0 15}} else {if {$package == 1156} {set pvr0 24} else {set pvr0 25}}}
     	    49 {if {$temp == "es1"} {set pvr0 16} else {set pvr0 26}}
     	    58 {if {$temp == "es1"} {if {$package == 1156} {set pvr0 17} else {set pvr0 18}} else {if {$package == 1156} {set pvr0 27} else {set pvr0 28}}}
     	    59 {if {$temp == "es1"} {set pvr0 19} else {set pvr0 29}}
     	    42 {set pvr0 30}
     	    65 {set pvr0 31}
     	    67 {set pvr0 32}
     	    55 {set pvr0 33}
     	    57 {set pvr0 34}
     	    default {set pvr0 00}
     	  }
     	}
     } else {
        #for vu\d+p and other RFFPGAs
     	if {[regexp (.+)-(.+)-(.+)-(.+) $part -> size package speed temp] == 1} {
    	  set pvr0 0
     	  set pvr1 1
     	  switch $size {
     	     xcvu3p 			 {if {$ADDAConfig == 1} {set pvr0 06} elseif {$ADDAConfig == 0} {set pvr0 07}}
     	     xcvu3p_jfm9rfvu3p 	 {set pvr0 07}
     	     xcvu3p_jfm9rfvu3p5g {set pvr0 06}
     	     xcvu3p_jfm9rfvu4p   {set pvr0 05}
     	     xcvu9p 			 {set pvr0 06}
     	     xcvu3p_jfm9rfvu9p   {set pvr0 06}
	     	 xcvu2p_jfm9rf2p 	 {set pvr0 02}
	     	 xcku11p 			 {set pvr0 02}
	     	 xcvu2p_jfm9rf1p5g 	 {set pvr0 02}
	     	 xcvu2p_jfm9rf1p 	 {set pvr0 02}
     	     default 			 {set pvr0 00}
     	  }
	    }
     }
     
     # Add the RF analyzer processor and JTAG to AXI cores
     startgroup
     # Workaround for CR-1036458
     #create_bd_cell -type ip -vlnv xilinx.com:ip:microblaze:11.0 microblaze_0
     # End
     create_bd_cell -type ip -vlnv xilinx.com:ip:jtag_axi:1.2 jtag_axi_0
     endgroup
     

     # Workaround for CR-1036458
     set microblaze_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:microblaze:11.0 microblaze_0 ]
     #set_property -dict [list CONFIG.C_USE_STACK_PROTECTION {1} CONFIG.C_PVR {1} CONFIG.C_PVR_USER1 0x$pvr1$pvr0] [get_bd_cells microblaze_0]
     set_property -dict [ list \
       CONFIG.C_DEBUG_ENABLED {1} \
       CONFIG.C_D_AXI {1} \
       CONFIG.C_D_LMB {1} \
       CONFIG.C_I_LMB {1} \
       CONFIG.C_PVR {2} \
       CONFIG.C_PVR_USER1 0x$pvr1 \
       CONFIG.C_PVR_USER2 0x$pvr0 \
       CONFIG.C_USE_STACK_PROTECTION {1} \
     ] $microblaze_0
     #apply_bd_automation -rule xilinx.com:bd_rule:microblaze -config { axi_intc {0} axi_periph {Enabled} cache {None} clk {/s_axi_aclk ($axi_freq_mhz MHz)} debug_module {Debug Only} ecc {None} local_mem {128KB} preset {None}}  [get_bd_cells microblaze_0]
     
     # Create instance: mdm_1, and set properties
     set mdm_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:mdm:3.2 mdm_1 ]
     set_property -dict [ list \
       CONFIG.C_ADDR_SIZE {32} \
       CONFIG.C_DBG_REG_ACCESS {1} \
       CONFIG.C_M_AXI_ADDR_WIDTH {32} \
       CONFIG.C_S_AXI_ADDR_WIDTH {5} \
       CONFIG.C_USE_UART {1} \
     ] $mdm_1
 
     # Create instance: microblaze_0_local_memory
     create_hier_cell_microblaze_0_local_memory [current_bd_instance .] microblaze_0_local_memory
     
     # Create instance: rst_s_axi_aclk_${axi_freq_round}M, and set properties
     set axi_freq_round [expr int($axi_freq / 1000000)]
     set rst_s_axi_aclk_${axi_freq_round}M [ create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 rst_s_axi_aclk_${axi_freq_round}M ]
     
     # Create interface connections
     connect_bd_intf_net -intf_net microblaze_0_debug [get_bd_intf_pins mdm_1/MBDEBUG_0] [get_bd_intf_pins microblaze_0/DEBUG]
     connect_bd_intf_net -intf_net microblaze_0_dlmb_1 [get_bd_intf_pins microblaze_0/DLMB] [get_bd_intf_pins microblaze_0_local_memory/DLMB]
     connect_bd_intf_net -intf_net microblaze_0_ilmb_1 [get_bd_intf_pins microblaze_0/ILMB] [get_bd_intf_pins microblaze_0_local_memory/ILMB]
     
     # Create port connections
     connect_bd_net -net mdm_1_debug_sys_rst [get_bd_pins mdm_1/Debug_SYS_Rst] [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/mb_debug_sys_rst]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins ex_design/s_axi_aclk] [get_bd_pins microblaze_0/Clk] [get_bd_pins microblaze_0_local_memory/s_axi_aclk] [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/slowest_sync_clk]
     connect_bd_net -net rst_s_axi_aclk_${axi_freq_round}M_bus_struct_reset [get_bd_pins microblaze_0_local_memory/SYS_Rst] [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/bus_struct_reset]
     connect_bd_net -net rst_s_axi_aclk_${axi_freq_round}M_interconnect_aresetn [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/interconnect_aresetn]
     connect_bd_net -net rst_s_axi_aclk_${axi_freq_round}M_mb_reset [get_bd_pins microblaze_0/Reset] [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/mb_reset]
     
     #set_property range 512K [get_bd_addr_segs {microblaze_0/Instruction/SEG_ilmb_bram_if_cntlr_Mem}]
     #set_property range 512K [get_bd_addr_segs {microblaze_0/Data/SEG_dlmb_bram_if_cntlr_Mem}]
     
     # End of workaround

     delete_bd_objs [get_bd_nets s_axi_aresetn_1]
     set axi_freq_round [expr int($axi_freq / 1000000)]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/ext_reset_in]
     connect_bd_net [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/peripheral_aresetn] [get_bd_pins jtag_axi_0/aresetn]
     connect_bd_net [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/peripheral_aresetn] [get_bd_pins ex_design/s_axi_aresetn]
     
     for {set rf_cnt 0} {$rf_cnt < $SLR_No} {incr rf_cnt} {
     set no_of_mmcms 0
     set dac_mmcm_no 0
     set adc_mmcm_no 0
     set dac_mmcm_no_1 0
     set adc_mmcm_no_1 0
     # For the DACs, instantiate the MMCMs and connect up the AXI-S interfaces
     set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ex_design/${ipName}_${rf_cnt}]]
     set pin_list [get_bd_pins -of_objects  [get_bd_cells ex_design/${ipName}_${rf_cnt}]]
     set len [string length ex_design/${ipName}_${rf_cnt}]

     if {[get_property CONFIG.DAC0_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
       create_bd_port -dir I pl_clk_dac_${rf_cnt}
     }
     if {[get_property CONFIG.ADC0_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
       create_bd_port -dir I pl_clk_adc_${rf_cnt}
     }
     
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_dac"} {
         set i [string index $pin [expr $len+9]]
         if {$i == 0 || ![get_property CONFIG.DAC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
           set no_of_mmcms [expr {$no_of_mmcms + 1}]
           startgroup
           create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_dac${dac_mmcm_no}_${rf_cnt}
           endgroup
           set out_clk_freq [get_property CONFIG.DAC${i}_Outclk_Freq [set ex_des_${rf_cnt}]]
           set pl_clk_freq [get_property CONFIG.PL_Clock_Freq [set ex_des_${rf_cnt}]]
           set axis_clk_freq [get_property CONFIG.DAC${i}_Fabric_Freq [set ex_des_${rf_cnt}]]
           set out_freq_rounded [format %.3f $out_clk_freq]
           set pl_freq_rounded [format %.3f $pl_clk_freq]
           set fab_freq_rounded [format %.3f $axis_clk_freq]
           set fab_freq_rounded_div2 [expr {$fab_freq_rounded / 2.0}]
           if {[get_property CONFIG.DAC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
             if {[get_property CONFIG.DAC${i}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
               set_property -dict [list CONFIG.PRIM_SOURCE {No_buffer} CONFIG.CLKOUT2_USED {true} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $pl_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_dac${dac_mmcm_no}_${rf_cnt}]
             } else {
               set_property -dict [list CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.PRIM_SOURCE {No_buffer} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $pl_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded] [get_bd_cells clk_wiz_dac${dac_mmcm_no}_${rf_cnt}]
             }
             connect_bd_net [get_bd_ports pl_clk_dac_${rf_cnt}] [get_bd_pins clk_wiz_dac${dac_mmcm_no}_${rf_cnt}/clk_in1]
           } else {
             if {[get_property CONFIG.DAC${i}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
               set_property -dict [list CONFIG.PRIM_SOURCE {No_buffer} CONFIG.CLKOUT2_USED {true} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $out_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_dac${dac_mmcm_no}_${rf_cnt}]
             } else {
               set_property -dict [list CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.PRIM_SOURCE {No_buffer} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $out_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded] [get_bd_cells clk_wiz_dac${dac_mmcm_no}_${rf_cnt}]
             }
             connect_bd_net [get_bd_pins ex_design/${ipName}_${rf_cnt}/clk_dac${i}] [get_bd_pins clk_wiz_dac${dac_mmcm_no}_${rf_cnt}/clk_in1]
           }
           connect_bd_net [get_bd_pins clk_wiz_dac${dac_mmcm_no}_${rf_cnt}/clk_out1] [get_bd_pins ex_design/${ipName}_${rf_cnt}/s${i}_axis_aclk]
           create_bd_port -dir O -type clk s${i}_axis_aclk_${rf_cnt}
           connect_bd_net [get_bd_ports s${i}_axis_aclk_${rf_cnt}] [get_bd_pins clk_wiz_dac${dac_mmcm_no}_${rf_cnt}/clk_out1]
           connect_bd_net [get_bd_pins ex_design/${ipName}_${rf_cnt}/s${i}_axis_aresetn] [get_bd_pins clk_wiz_dac${dac_mmcm_no}_${rf_cnt}/locked]
           set dac_mmcm_no [expr {$dac_mmcm_no + 1}]
         }
       }
     }
     
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_dac"} {
         set i [string index $pin [expr $len+9]]
         if {[get_property CONFIG.DAC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
           if {[get_property CONFIG.DAC${i}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
             connect_bd_net [get_bd_pins clk_wiz_dac0_${rf_cnt}/clk_out2] [get_bd_pins ex_design/dac_source_i_${rf_cnt}/m${i}_div2_axis_clock]
           } else {
             connect_bd_net [get_bd_pins clk_wiz_dac0_${rf_cnt}/clk_out1] [get_bd_pins ex_design/dac_source_i_${rf_cnt}/m${i}_div2_axis_clock]
           }
           if {$i == 0} {
             set dac_mmcm_no_1 [expr {$dac_mmcm_no_1 + 1}]
           }
         } else {
           if {[get_property CONFIG.DAC${i}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
             connect_bd_net [get_bd_pins clk_wiz_dac${dac_mmcm_no_1}_${rf_cnt}/clk_out2] [get_bd_pins ex_design/dac_source_i_${rf_cnt}/m${i}_div2_axis_clock]
           } else {
             connect_bd_net [get_bd_pins clk_wiz_dac${dac_mmcm_no_1}_${rf_cnt}/clk_out1] [get_bd_pins ex_design/dac_source_i_${rf_cnt}/m${i}_div2_axis_clock]
           }
           set dac_mmcm_no_1 [expr {$dac_mmcm_no_1 + 1}]
         }
       }
     }
     
     # Connect up the DAC AXIS ports when multi-tile sync is enabled
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+5] [expr $len+13]]
       if {$sub_str == "axis_aclk" && [string index $pin [expr $len+2]] == "s"} {
         set dac_no [string index $pin [expr $len+3]]
         if {[get_property CONFIG.DAC${dac_no}_Multi_Tile_Sync [set ex_des_${rf_cnt}]] && $dac_no != 0} {
           # Only DAC clock 0 is present in multi-tile sync mode
             connect_bd_net [get_bd_pins ex_design/${ipName}_${rf_cnt}/s0_axis_aclk] [get_bd_pins ex_design/${ipName}_${rf_cnt}/s${dac_no}_axis_aclk]
             connect_bd_net [get_bd_pins ex_design/${ipName}_${rf_cnt}/s${dac_no}_axis_aresetn] [get_bd_pins clk_wiz_dac0_${rf_cnt}/locked]
         }
       }
     }
     
     # For the ADCs, instantiate the MMCMs and connect up the AXI-S interfaces
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_adc"} {
         set i [string index $pin [expr $len+9]]
         if {$i == 0 || ![get_property CONFIG.ADC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
           set no_of_mmcms [expr {$no_of_mmcms + 1}]
           startgroup
           create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_adc${adc_mmcm_no}_${rf_cnt}
           endgroup
           set out_clk_freq [get_property CONFIG.ADC${i}_Outclk_Freq [set ex_des_${rf_cnt}]]
           set pl_clk_freq [get_property CONFIG.PL_Clock_Freq [set ex_des_${rf_cnt}]]
           set axis_clk_freq [get_property CONFIG.ADC${i}_Fabric_Freq [set ex_des_${rf_cnt}]]
           set out_freq_rounded [format %.3f $out_clk_freq]
           set pl_freq_rounded [format %.3f $pl_clk_freq]
           set fab_freq_rounded [format %.3f $axis_clk_freq]
           set fab_freq_rounded_div2 [expr {$fab_freq_rounded / 2.0}]
           if {[get_property CONFIG.ADC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
             if {[get_property CONFIG.ADC${i}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
               set_property -dict [list CONFIG.PRIM_SOURCE {No_buffer} CONFIG.CLKOUT2_USED {true} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $pl_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_adc${adc_mmcm_no}_${rf_cnt}]
             } else {
               set_property -dict [list CONFIG.PRIM_SOURCE {No_buffer} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $pl_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded] [get_bd_cells clk_wiz_adc${adc_mmcm_no}_${rf_cnt}]
            }
             connect_bd_net [get_bd_ports pl_clk_adc_${rf_cnt}] [get_bd_pins clk_wiz_adc${adc_mmcm_no}_${rf_cnt}/clk_in1]
           } else {
             if {[get_property CONFIG.ADC${i}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
               set_property -dict [list CONFIG.PRIM_SOURCE {No_buffer} CONFIG.CLKOUT2_USED {true} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $out_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_adc${adc_mmcm_no}_${rf_cnt}]
             } else {
               set_property -dict [list CONFIG.PRIM_SOURCE {No_buffer} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $out_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded] [get_bd_cells clk_wiz_adc${adc_mmcm_no}_${rf_cnt}]
             }
             connect_bd_net [get_bd_pins ex_design/${ipName}_${rf_cnt}/clk_adc${i}] [get_bd_pins clk_wiz_adc${adc_mmcm_no}_${rf_cnt}/clk_in1]
           }
           connect_bd_net [get_bd_pins clk_wiz_adc${adc_mmcm_no}_${rf_cnt}/clk_out1] [get_bd_pins ex_design/${ipName}_${rf_cnt}/m${i}_axis_aclk]
           if {$generation == 3} {
             if {($i == 0 && ([get_property CONFIG.ADC_TDD_RTS00 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS01 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS02 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS03 [set ex_des_${rf_cnt}]] == 2)) ||
             	 ($i == 1 && ([get_property CONFIG.ADC_TDD_RTS10 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS11 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS12 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS13 [set ex_des_${rf_cnt}]] == 2)) ||
             	 ($i == 2 && ([get_property CONFIG.ADC_TDD_RTS20 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS21 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS22 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS23 [set ex_des_${rf_cnt}]] == 2)) ||
                 ($i == 3 && ([get_property CONFIG.ADC_TDD_RTS30 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS31 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS32 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS33 [set ex_des_${rf_cnt}]] == 2)) ||
                 ($i == 0 && ([get_property CONFIG.ADC_OBS00 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS01 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS02 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS03 [set ex_des_${rf_cnt}]])) ||
             	 ($i == 1 && ([get_property CONFIG.ADC_OBS10 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS11 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS12 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS13 [set ex_des_${rf_cnt}]])) ||
             	 ($i == 2 && ([get_property CONFIG.ADC_OBS20 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS21 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS22 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS23 [set ex_des_${rf_cnt}]])) ||
                 ($i == 3 && ([get_property CONFIG.ADC_OBS30 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS31 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS32 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS33 [set ex_des_${rf_cnt}]]))} {
               connect_bd_net [get_bd_pins clk_wiz_adc${adc_mmcm_no}_${rf_cnt}/clk_out1] [get_bd_pins ex_design/${ipName}_${rf_cnt}/m${i}_axis_obs_aclk]
             }
           }
           connect_bd_net [get_bd_pins ex_design/${ipName}_${rf_cnt}/m${i}_axis_aresetn] [get_bd_pins clk_wiz_adc${adc_mmcm_no}_${rf_cnt}/locked]
           create_bd_port -dir O -type clk m${i}_axis_aclk_${rf_cnt}
           connect_bd_net [get_bd_ports m${i}_axis_aclk_${rf_cnt}] [get_bd_pins clk_wiz_adc${adc_mmcm_no}_${rf_cnt}/clk_out1]
           set adc_mmcm_no [expr {$adc_mmcm_no + 1}]
         }
       }
     }
     
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_adc"} {
         set i [string index $pin [expr $len+9]]
         if {[get_property CONFIG.ADC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
           if {[get_property CONFIG.ADC${i}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
             connect_bd_net [get_bd_pins clk_wiz_adc0_${rf_cnt}/clk_out2] [get_bd_pins ex_design/adc_sink_i_${rf_cnt}/s${i}_div2_axis_clock]
           } else {
             connect_bd_net [get_bd_pins clk_wiz_adc0_${rf_cnt}/clk_out1] [get_bd_pins ex_design/adc_sink_i_${rf_cnt}/s${i}_div2_axis_clock]
           }
           if {$i == 0} {
             set adc_mmcm_no_1 [expr {$adc_mmcm_no_1 + 1}]
           }
         } else {
           if {[get_property CONFIG.ADC${i}_Fabric_Freq [set ex_des_${rf_cnt}]] > 516 && $slow_part == 1} {
             connect_bd_net [get_bd_pins clk_wiz_adc${adc_mmcm_no_1}_${rf_cnt}/clk_out2] [get_bd_pins ex_design/adc_sink_i_${rf_cnt}/s${i}_div2_axis_clock]
           } else {
             connect_bd_net [get_bd_pins clk_wiz_adc${adc_mmcm_no_1}_${rf_cnt}/clk_out1] [get_bd_pins ex_design/adc_sink_i_${rf_cnt}/s${i}_div2_axis_clock]
           }
           set adc_mmcm_no_1 [expr {$adc_mmcm_no_1 + 1}]
         }
       }
     }
     
     # Connect up the ADC AXIS ports when multi-tile sync is enabled
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+5] [expr $len+13]]
       if {$sub_str == "axis_aclk" && [string index $pin [expr $len+2]] == "m"} {
         set adc_no [string index $pin [expr $len+3]]
         if {[get_property CONFIG.ADC${adc_no}_Multi_Tile_Sync [set ex_des_${rf_cnt}]] && $adc_no != 0} {
           # Only ADC clock 0 is present in multi-tile sync mode
             connect_bd_net [get_bd_pins ex_design/${ipName}_${rf_cnt}/m0_axis_aclk] [get_bd_pins ex_design/${ipName}_${rf_cnt}/m${adc_no}_axis_aclk]
             if {$generation == 3} {
               if {($adc_no == 0 && ([get_property CONFIG.ADC_TDD_RTS00 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS01 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS02 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS03 [set ex_des_${rf_cnt}]] == 2)) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_TDD_RTS10 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS11 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS12 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS13 [set ex_des_${rf_cnt}]] == 2)) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_TDD_RTS20 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS21 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS22 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS23 [set ex_des_${rf_cnt}]] == 2)) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_TDD_RTS30 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS31 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS32 [set ex_des_${rf_cnt}]] == 2 || [get_property CONFIG.ADC_TDD_RTS33 [set ex_des_${rf_cnt}]] == 2)) ||
                 ($adc_no == 0 && ([get_property CONFIG.ADC_OBS00 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS01 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS02 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS03 [set ex_des_${rf_cnt}]])) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_OBS10 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS11 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS12 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS13 [set ex_des_${rf_cnt}]])) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_OBS20 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS21 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS22 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS23 [set ex_des_${rf_cnt}]])) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_OBS30 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS31 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS32 [set ex_des_${rf_cnt}]] || [get_property CONFIG.ADC_OBS33 [set ex_des_${rf_cnt}]]))} {
                 connect_bd_net [get_bd_pins ex_design/${ipName}_${rf_cnt}/m0_axis_aclk] [get_bd_pins ex_design/${ipName}_${rf_cnt}/m${adc_no}_axis_obs_aclk]
               }
             }
             connect_bd_net [get_bd_pins ex_design/${ipName}_${rf_cnt}/m${adc_no}_axis_aresetn] [get_bd_pins clk_wiz_adc0_${rf_cnt}/locked]
         }
       }
     }
	 }
     
     # Connect the RF analyzer components up via the smartconnect
     set no_of_existing_master 0
     if {$has_adc == 1 && $has_dac == 1} {
       set no_of_existing_master 3
       set sc_connect_no 3
     } elseif {$has_adc == 1 && $has_dac == 0} {
       set no_of_existing_master 2
       set sc_connect_no 2
     } elseif {$has_adc == 0 && $has_dac == 1} {
       set no_of_existing_master 2
       set sc_connect_no 2
     } else {
       set no_of_existing_master 1
       set sc_connect_no 1
     }
     if {$adc_tdd_mode == 1 || $dac_tdd_mode == 1} {
       set no_of_existing_master [expr {$no_of_existing_master + 1}]
       set sc_connect_no [expr {$sc_connect_no + 1}]
     }
	 set sc_connect_no_mark $sc_connect_no
   
     reset_run impl_1 -prev_step
     set no_of_masters [expr {$no_of_existing_master+$no_of_mmcms}]
	 set_property -dict [list CONFIG.NUM_SI 2 CONFIG.NUM_MI [expr $SLR_No + 1]] [get_bd_cells ex_design/smartconnect_0]
     for {set rf_cnt 0} {$rf_cnt < $SLR_No} {incr rf_cnt} {
     set_property -dict [list CONFIG.NUM_SI 1 CONFIG.NUM_MI $no_of_masters] [get_bd_cells ex_design/smartconnect_[expr ${rf_cnt} + 1]]
     #set sc_connect_no 0
	 set sc_connect_no $sc_connect_no_mark
     set mmcm_no 0
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_dac"} {
         set i [string index $pin [expr $len+9]]
         if {$i == 0 || ![get_property CONFIG.DAC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
           if {$sc_connect_no < 10} {
             connect_bd_intf_net -boundary_type upper [get_bd_intf_pins clk_wiz_dac${mmcm_no}_${rf_cnt}/s_axi_lite] [get_bd_intf_pins ex_design/smartconnect_[expr ${rf_cnt} + 1]/M0${sc_connect_no}_AXI]
           } else {
             connect_bd_intf_net -boundary_type upper [get_bd_intf_pins clk_wiz_dac${mmcm_no}_${rf_cnt}/s_axi_lite] [get_bd_intf_pins ex_design/smartconnect_[expr ${rf_cnt} + 1]/M${sc_connect_no}_AXI]
           }
           connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins clk_wiz_dac${mmcm_no}_${rf_cnt}/s_axi_aclk]
           connect_bd_net [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/interconnect_aresetn] [get_bd_pins clk_wiz_dac${mmcm_no}_${rf_cnt}/s_axi_aresetn]
           set sc_connect_no [expr {$sc_connect_no + 1}]
           set mmcm_no [expr {$mmcm_no + 1}]
         }
       }
     }
     set mmcm_no 0
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_adc"} {
         set i [string index $pin [expr $len+9]]
         if {$i == 0 || ![get_property CONFIG.ADC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
           if {$sc_connect_no < 10} {
             connect_bd_intf_net -boundary_type upper [get_bd_intf_pins clk_wiz_adc${mmcm_no}_${rf_cnt}/s_axi_lite] [get_bd_intf_pins ex_design/smartconnect_[expr ${rf_cnt} + 1]/M0${sc_connect_no}_AXI]
           } else {
             connect_bd_intf_net -boundary_type upper [get_bd_intf_pins clk_wiz_adc${mmcm_no}_${rf_cnt}/s_axi_lite] [get_bd_intf_pins ex_design/smartconnect_[expr ${rf_cnt} + 1]/M${sc_connect_no}_AXI]
           }
           connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins clk_wiz_adc${mmcm_no}_${rf_cnt}/s_axi_aclk]
           connect_bd_net [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/interconnect_aresetn] [get_bd_pins clk_wiz_adc${mmcm_no}_${rf_cnt}/s_axi_aresetn]
           set sc_connect_no [expr {$sc_connect_no + 1}]
           set mmcm_no [expr {$mmcm_no + 1}]
         }
       }
     }
     connect_bd_intf_net [get_bd_intf_pins ex_design/smartconnect_0/M0${rf_cnt}_AXI] -boundary_type upper [get_bd_intf_pins ex_design/smartconnect_[expr ${rf_cnt} + 1]/S00_AXI]
	 }
     connect_bd_intf_net [get_bd_intf_pins jtag_axi_0/M_AXI] -boundary_type upper [get_bd_intf_pins ex_design/smartconnect_0/S00_AXI]
     connect_bd_intf_net [get_bd_intf_pins microblaze_0/M_AXI_DP] -boundary_type upper [get_bd_intf_pins ex_design/smartconnect_0/S01_AXI]
     delete_bd_objs [get_bd_intf_ports s_axi]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins jtag_axi_0/aclk]
     startgroup
     set_property -dict [list CONFIG.C_S_AXI_ADDR_WIDTH {5} CONFIG.C_USE_UART {1} CONFIG.C_DBG_REG_ACCESS {1}] [get_bd_cells mdm_1]
     endgroup
	 # if {$sc_connect_no < 10} {
     #   connect_bd_intf_net [get_bd_intf_pins mdm_1/S_AXI] [get_bd_intf_pins ex_design/smartconnect_0/M0${sc_connect_no}_AXI]
     # } else {
     #   connect_bd_intf_net [get_bd_intf_pins mdm_1/S_AXI] [get_bd_intf_pins ex_design/smartconnect_0/M${sc_connect_no}_AXI]
     # }
     connect_bd_intf_net [get_bd_intf_pins mdm_1/S_AXI] [get_bd_intf_pins ex_design/smartconnect_0/M0${SLR_No}_AXI]
     connect_bd_net [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/peripheral_aresetn] [get_bd_pins mdm_1/S_AXI_ARESETN]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins mdm_1/S_AXI_ACLK]
     
     set first_mmcm 1
     for {set rf_cnt 0} {$rf_cnt < $SLR_No} {incr rf_cnt} {
     if {$dac_mmcm_no != 0} {
       for {set i 0} {$i < $dac_mmcm_no} {incr i} {
         if {$first_mmcm == 1} {
           group_bd_cells clocking_block [get_bd_cells clk_wiz_dac${i}_${rf_cnt}]
           set first_mmcm 0
         } else {
           move_bd_cells clocking_block [get_bd_cells clk_wiz_dac${i}_${rf_cnt}]
         }
       }
     }
     if {$adc_mmcm_no != 0} {
       for {set i 0} {$i < $adc_mmcm_no} {incr i} {
         if {$first_mmcm == 1} {
           group_bd_cells clocking_block [get_bd_cells clk_wiz_adc${i}_${rf_cnt}]
           set first_mmcm 0
         } else {
           move_bd_cells clocking_block [get_bd_cells clk_wiz_adc${i}_${rf_cnt}]
         }
       }
     }
     
#     if {$has_dac == 1} {
#       set old_i 4
#       set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ex_design/dac_source_i_${rf_cnt}]]
#       set len [string length "ex_design/dac_source_i_${rf_cnt}"]
#       set if_string ""
#       foreach interface $if_list {
#         if {[string index $interface [expr $len+2]] == "s" && [string length $interface] == [expr $len+5]} {
#           set i [string index $interface [expr $len+3]]
#           set j [string index $interface [expr $len+4]]
#           if {$i != $old_i && $old_i != 4 && ![get_property CONFIG.DAC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
#             if {[get_property CONFIG.DAC${old_i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
#               set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports s0_axis_aclk_${rf_cnt}]
#             } else {
#               set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports s${old_i}_axis_aclk_${rf_cnt}]
#             }
#             set if_string ""
#           }
#           if {$if_string != ""} {
#             set if_string ${if_string}:s${i}${j}_${rf_cnt}
#           } else {
#             set if_string s${i}${j}_${rf_cnt}
#           }
#           set old_i $i;
#         }
#       }
#       if {[get_property CONFIG.DAC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
#         set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports s0_axis_aclk_${rf_cnt}]
#       } else {
#         set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports s${i}_axis_aclk_${rf_cnt}]
#       }
#     }
     
     if {$has_dac == 1} {
       array set clock_busifs {}
       set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ex_design/dac_source_i_${rf_cnt}]]
       set len [string length "ex_design/dac_source_i_${rf_cnt}"]
       foreach interface $if_list {
         if {[string index $interface [expr $len+2]] == "s" && [string length $interface] == [expr $len+5]} {
           set i [string index $interface [expr $len+3]]
           set j [string index $interface [expr $len+4]]
		   if {[get_property CONFIG.DAC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
			 set clock_port "s0_axis_aclk_${rf_cnt}"
           } else {
             set clock_port "s${i}_axis_aclk_${rf_cnt}"
           }
           if {[info exists clock_busifs($clock_port)]} {
             lappend clock_busifs($clock_port) "s${i}${j}_${rf_cnt}"
           } else {
             set clock_busifs($clock_port) [list "s${i}${j}_${rf_cnt}"]
           }
         }
       }
       foreach clock_port [array names clock_busifs] {
         set if_string [join $clock_busifs($clock_port) ":"]
         set_property CONFIG.ASSOCIATED_BUSIF $if_string [get_bd_ports $clock_port]
       }
     }

#     if {$has_adc == 1} {
#       set old_i 4
#       set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ex_design/adc_sink_i_${rf_cnt}]]
#       set len [string length "ex_design/adc_sink_i_${rf_cnt}"]
#       set if_string ""
#       foreach interface $if_list {
#         if {[string index $interface [expr $len+2]] == "m" && [string length $interface] == [expr $len+5]} {
#           set i [string index $interface [expr $len+3]]
#           set j [string index $interface [expr $len+4]]
#           if {$i != $old_i && $old_i != 4 && ![get_property CONFIG.ADC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
#             if {[get_property CONFIG.ADC${old_i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
#               set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports m0_axis_aclk_${rf_cnt}]
#             } else {
#               set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports m${old_i}_axis_aclk_${rf_cnt}]
#             }
#             set if_string ""
#           }
#           if {$if_string != ""} {
#             set if_string ${if_string}:m${i}${j}_${rf_cnt}
#           } else {
#             set if_string m${i}${j}_${rf_cnt}
#           }
#           set old_i $i;
#         }
#       }
#       if {[get_property CONFIG.ADC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
#         set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports m0_axis_aclk_${rf_cnt}]
#       } else {
#         set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports m${i}_axis_aclk_${rf_cnt}]
#       }
#     }

     if {$has_adc == 1} {
	   array set clock_busifs {}
       set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ex_design/adc_sink_i_${rf_cnt}]]
       set len [string length "ex_design/adc_sink_i_${rf_cnt}"]

       foreach interface $if_list {
         if {[string index $interface [expr $len+2]] == "m" && [string length $interface] == [expr $len+5]} {
           set i [string index $interface [expr $len+3]]
           set j [string index $interface [expr $len+4]]
		   if {[get_property CONFIG.ADC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
             set clock_port "m0_axis_aclk_${rf_cnt}"
           } else {
             set clock_port "m${i}_axis_aclk_${rf_cnt}"
           }
		   if {[info exists clock_busifs($clock_port)]} {
             lappend clock_busifs($clock_port) "m${i}${j}_${rf_cnt}"
           } else {
             set clock_busifs($clock_port) [list "m${i}${j}_${rf_cnt}"]
           }
         }
       }
       foreach clock_port [array names clock_busifs] {
		 set if_string [join $clock_busifs($clock_port) ":"]
    	 set_property CONFIG.ASSOCIATED_BUSIF $if_string [get_bd_ports $clock_port]
       }
     }
   }
   }
     
   regenerate_bd_layout    
   update_compile_order -fileset sources_1
   if {$rf_analyzer == 0} {
     
     for {set rf_cnt 0} {$rf_cnt < $SLR_No} {incr rf_cnt} {
     if {$has_adc == 1} {
       assign_bd_address -offset [format "0x%08X" [expr {0x44B00000 +0x01000000*${rf_cnt}}]] -range 0x80000 [get_bd_addr_segs "adc_sink_i_${rf_cnt}/s_axi/reg0"]
     }
     if {$has_dac == 1} {
       assign_bd_address -offset [format "0x%08X" [expr {0x44B00000 +0x01000000*${rf_cnt}}]] -range 0x80000 [get_bd_addr_segs "dac_source_i_${rf_cnt}/s_axi/reg0"]
     }
     
     assign_bd_address -offset [format "0x%08X" [expr {0x44A00000 +0x01000000*${rf_cnt}}]] -range 0x40000 [get_bd_addr_segs ${ipName}_${rf_cnt}/s_axi/Reg]
	 }

   } else {
   	   
   	# Set RF analyzer component addresses to fixed locations
   	# Workaround for CR-1036458
   	create_bd_addr_seg -range 0x00080000 -offset 0x00000000 [get_bd_addr_spaces microblaze_0/Data] [get_bd_addr_segs microblaze_0_local_memory/dlmb_bram_if_cntlr/SLMB/Mem] SEG_dlmb_bram_if_cntlr_Mem
    create_bd_addr_seg -range 0x00080000 -offset 0x00000000 [get_bd_addr_spaces microblaze_0/Instruction] [get_bd_addr_segs microblaze_0_local_memory/ilmb_bram_if_cntlr/SLMB/Mem] SEG_ilmb_bram_if_cntlr_Mem
    # End
    
     for {set rf_cnt 0} {$rf_cnt < $SLR_No} {incr rf_cnt} {
     if {$has_adc == 1} {
       assign_bd_address -offset [format "0x%08X" [expr {0xE0000000 +0x01000000*${rf_cnt}}]] -range 0x100000 [get_bd_addr_segs "ex_design/adc_sink_i_${rf_cnt}/s_axi/reg0"]
     }
     if {$has_dac == 1} {
       assign_bd_address -offset [format "0x%08X" [expr {0xC0000000 +0x01000000*${rf_cnt}}]] -range 0x100000 [get_bd_addr_segs "ex_design/dac_source_i_${rf_cnt}/s_axi/reg0"]
     }
     
     assign_bd_address -offset [format "0x%08X" [expr {0x44B00000 +0x01000000*${rf_cnt}}]] -range 0x40000 [get_bd_addr_segs ex_design/${ipName}_${rf_cnt}/s_axi/Reg]
     
     set mmcm_no 0
     set len [string length ex_design/${ipName}_${rf_cnt}]
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_dac"} {
         set i [string index $pin [expr $len+9]]
         if {$i == 0 || ![get_property CONFIG.DAC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
           set mmcm_addr [expr {1153433600 + ($i * 65536)}]
           assign_bd_address -offset [format "0x%08X" [expr {$mmcm_addr +0x01000000*${rf_cnt}}]] -range 0x10000 [get_bd_addr_segs clocking_block/clk_wiz_dac${mmcm_no}_${rf_cnt}/s_axi_lite/Reg]
           set mmcm_no [expr {$mmcm_no + 1}]
         }
       }
     }
     set mmcm_no 0
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_adc"} {
         set i [string index $pin [expr $len+9]]
         if {$i == 0 || ![get_property CONFIG.ADC${i}_Multi_Tile_Sync [set ex_des_${rf_cnt}]]} {
           set mmcm_addr [expr {1153695744 + ($i * 65536)}]
           assign_bd_address -offset [format "0x%08X" [expr {$mmcm_addr +0x01000000*${rf_cnt}}]] -range 0x10000 [get_bd_addr_segs clocking_block/clk_wiz_adc${mmcm_no}_${rf_cnt}/s_axi_lite/Reg]
           set mmcm_no [expr {$mmcm_no + 1}]
         }
       }
     }
     
     if {$adc_tdd_mode == 1 || $dac_tdd_mode == 1} {
       assign_bd_address -offset [format "0x%08X" [expr {0x44D00000 +0x01000000*${rf_cnt}}]] -range 0x10000 [get_bd_addr_segs {ex_design/tdd_module_i_${rf_cnt}/s_axi/reg0 }]
     }
	 }
     
     assign_bd_address -offset 0x41400000 -range 0x1000 [get_bd_addr_segs {mdm_1/S_AXI/Reg }]
     
     file mkdir ./imports/data
     file copy -force [glob ./${ipName}_ex.*/sources_1/ip/${ipName}/data/startup.elf] ./imports/data/startup.elf
     
     add_files -fileset sim_1 -norecurse ./imports/data/startup.elf
     add_files -fileset sources_1 -norecurse ./imports/data/startup.elf
     set_property SCOPED_TO_REF rfdc_ex [get_files ./imports/data/startup.elf]
     set_property SCOPED_TO_CELLS { microblaze_0 } [get_files ./imports/data/startup.elf]
   }

   # Remove the auto copied version of the original IP generated
   export_ip_user_files -of_objects  [get_files [glob ./${ipName}_ex.*/sources_1/ip/${ipName}/${ipName}.xci]] -no_script -reset -force -quiet
   remove_files  [glob ./${ipName}_ex.*/sources_1/ip/${ipName}/${ipName}.xci]
   file delete -force [glob ./${ipName}_ex.*/sources_1/ip/${ipName}]
   
   set_property top ${ipName}_example_design [current_fileset]
   set_property top demo_tb [get_filesets sim_1]
   set_property sim.use_ip_compiled_libs 0 [current_project]

   write_bd_tcl ./rf_bd.tcl
}

proc build_ipi_demo_design {} {

   set ipName [get_ips]
   create_bd_design rfdc_ex
   update_compile_order -fileset sources_1
   
   set axi_freq_mhz [get_property CONFIG.Axiclk_Freq $ipName]
   set axi_freq [expr $axi_freq_mhz * 1000000]
   set axi_freq_round [expr round($axi_freq)]
   set rf_analyzer [get_property CONFIG.RF_Analyzer $ipName]
   set use_bram [get_property CONFIG.use_bram $ipName]
   
   # Create I/O ports
   set s_axi [ create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:aximm_rtl:1.0 s_axi ]
   set_property -dict [ list \
     CONFIG.ADDR_WIDTH {32} \
     CONFIG.ARUSER_WIDTH {0} \
     CONFIG.AWUSER_WIDTH {0} \
     CONFIG.BUSER_WIDTH {0} \
     CONFIG.DATA_WIDTH {32} \
     CONFIG.FREQ_HZ $axi_freq \
     CONFIG.HAS_BRESP {1} \
     CONFIG.HAS_BURST {1} \
     CONFIG.HAS_CACHE {1} \
     CONFIG.HAS_LOCK {1} \
     CONFIG.HAS_PROT {1} \
     CONFIG.HAS_QOS {1} \
     CONFIG.HAS_REGION {0} \
     CONFIG.HAS_RRESP {1} \
     CONFIG.HAS_WSTRB {1} \
     CONFIG.ID_WIDTH {0} \
     CONFIG.MAX_BURST_LENGTH {1} \
     CONFIG.NUM_READ_OUTSTANDING {2} \
     CONFIG.NUM_READ_THREADS {1} \
     CONFIG.NUM_WRITE_OUTSTANDING {2} \
     CONFIG.NUM_WRITE_THREADS {1} \
     CONFIG.PROTOCOL {AXI4LITE} \
     CONFIG.READ_WRITE_MODE {READ_WRITE} \
     CONFIG.RUSER_BITS_PER_BYTE {0} \
     CONFIG.RUSER_WIDTH {0} \
     CONFIG.SUPPORTS_NARROW_BURST {0} \
     CONFIG.WUSER_BITS_PER_BYTE {0} \
     CONFIG.WUSER_WIDTH {0} \
   ] $s_axi
    
   set s_axi_aclk [ create_bd_port -dir I -type clk s_axi_aclk ]
   set_property -dict [ list \
     CONFIG.FREQ_HZ $axi_freq_round \
   ] $s_axi_aclk
   
   set s_axi_aresetn [ create_bd_port -dir I -type rst s_axi_aresetn ]
   set_property -dict [ list \
     CONFIG.POLARITY {ACTIVE_LOW} \
   ] $s_axi_aresetn
   
   set params_string ""
   set ex_des [create_bd_cell -type ip -vlnv xilinx.com:ip:usp_rf_data_converter:2.6 ${ipName}]
   set param_list [list_property $ipName]
   foreach prop [list_property [get_bd_cells ${ipName}]] {
     foreach param $param_list {
       if {$param == $prop} {
         if {$param != "CLASS" && $param != "CONFIG.Component_Name"} {
           set sub_str [string range $param 0 5]
           if {$sub_str == "CONFIG"} {
             set val [get_property $param $ipName]
             set params_string "$params_string $param $val"
           }
         }
       }
     }
   }
   puts $params_string
   set_property -dict "$params_string" $ex_des
   
   set part [get_property PART [current_project]]
   #set device [string range $part 0 7]
   #set package_type [string range $part 9 11]
   set part_info [split $part -]
   set device [lindex $part_info 0]
   set package_type [lindex $part_info 1]
   #if {[regexp -nocase -- {xcvu\d+p.*} $device] == 1} {
   #  set device [string range $part 0 5]
   #  set package_type [string range $part 7 9]
   #}
   
   # Check the device type for the RFSoC generation
   set generation 0
   if {([regexp -nocase -- {z.+2[0-9]dr.*} $device] == 1 || [regexp -nocase -- {vu\d+p.*} $device] == 1 || [regexp -nocase -- {ku11p.*} $device] == 1 || [regexp -nocase -- {xczu67dr_jfmzq\d+dr.*} $device] == 1) && [regexp -nocase -- {z.+42dr.*} $device] == 0} {
     set generation 1
   } elseif {[regexp -nocase -- {z.+39dr.*} $device] == 1} {
     set generation 2
   } else {
     set generation 3
   }
   
   # Is the device an engineering sample?
   if {[string first "es1" $part] == -1} {
     set silicon_revision 1
   } else {
     set silicon_revision 0
   }
   
   # Set the number of slices in each tile depending on the device
   if {[regexp -nocase -- {xcvu2p_jfm9rf2p.*} $device] == 1 || [regexp -nocase -- {xcku11p.*} $device] == 1} {
     set adc_tile_list "2 2 0 0"
     set dac_tile_list "4 0 0 0"
   } elseif {[regexp -nocase -- {xcvu2p_jfm9rf1p.*} $device] == 1} {
     set adc_tile_list "2 2 0 0"
     set dac_tile_list "4 0 0 0"
   } elseif {[regexp -nocase -- {xcvu3p_jfm9rfvu4p.*} $device] == 1} {
     set adc_tile_list "2 2 2 2"
     set dac_tile_list "4 4 0 0"
   } elseif {[regexp -nocase -- {xcvu[39]+p.*} $device] == 1} {
     set ADDAConfig [get_property CONFIG.ADDACONFIG $ex_des]
     if {$ADDAConfig == 0} {
       set adc_tile_list "4 4 2 0"
     } elseif {$ADDAConfig == 1} {
       set adc_tile_list "2 2 2 0"
     }
     set dac_tile_list "4 4 0 0"
   } elseif {[regexp -nocase -- {xczu67dr_jfmzq68dr.*} $device] == 1} {
     set adc_tile_list "2 2 2 2"
     set dac_tile_list "4 4 0 0"
   } elseif {[regexp -nocase -- {xczu67dr_jfmzq52dr.*} $device] == 1} {
     set adc_tile_list "2 2 0 0"
     set dac_tile_list "4 0 0 0"
   } elseif {[regexp -nocase -- {z.+29dr.*} $device] == 1 || [regexp -nocase -- {z.+39dr.*} $device] == 1 || [regexp -nocase -- {z.+59dr.*} $device] == 1} {
     set adc_tile_list "4 4 4 4"
     set dac_tile_list "4 4 4 4"
   } elseif {[regexp -nocase -- {z.+2[0-9]dr.*} $device] == 1} {
     set adc_tile_list "2 2 2 2"
     set dac_tile_list "4 4 0 0"
   } elseif {[regexp -nocase -- {z.+31dr.*} $device] == 1 || [regexp -nocase -- {z.+45dr.*} $device] == 1} {
     set adc_tile_list "2 2 0 0"
     set dac_tile_list "2 2 0 0"
   } elseif {[regexp -nocase -- {z.+33dr.*} $device] == 1 || [regexp -nocase -- {z.+47dr.*} $device] == 1} {
     set adc_tile_list "2 2 2 2"
     set dac_tile_list "2 2 2 2"
   } elseif {[regexp -nocase -- {z.+35dr.*} $device] == 1 || [regexp -nocase -- {z.+48dr.*} $device] == 1 || [regexp -nocase -- {z.+58dr.*} $device] == 1} {
     set adc_tile_list "2 2 2 2"
     set dac_tile_list "2 2 2 2"
   } elseif {[regexp -nocase -- {z.+37dr.*} $device] == 1 || [regexp -nocase -- {z.+46dr.*} $device] == 1} {
     set adc_tile_list "4 4 2 2"
     set dac_tile_list "4 4 2 2"
   } elseif {[regexp -nocase -- {z.+43dr.*} $device] == 1} {
     set adc_tile_list "2 2 2 2"
     set dac_tile_list "1 1 1 1"
   } elseif {[regexp -nocase -- {z.+67dr.*} $device] == 1 || [regexp -nocase -- {z.+42dr.*} $device] == 1 || [regexp -nocase -- {z.+57dr.*} $device] == 1} {
     set adc_tile_list "4 4 2 0"
     set dac_tile_list "4 4 0 0"
   } elseif {[regexp -nocase -- {z.+65dr.*} $device] == 1 || [regexp -nocase -- {z.+55dr.*} $device] == 1} {
     set adc_tile_list "2 2 2 0"
     set dac_tile_list "4 2 0 0"
   } else {
     set adc_tile_list "4 4 4 4"
     set dac_tile_list "4 4 4 4"
   }
   
   # Set up TDD parameters
   if {$generation == 3} {
     set adc_tdd_mode 0
     set adc_tdd_obs_mode 0
     set dac_tdd_mode 0
     if {[get_property CONFIG.ADC_TDD_RTS00 $ex_des] > 0 || [get_property CONFIG.ADC_TDD_RTS01 $ex_des] > 0 || [get_property CONFIG.ADC_TDD_RTS02 $ex_des] > 0 || [get_property CONFIG.ADC_TDD_RTS03 $ex_des] > 0 ||
         [get_property CONFIG.ADC_TDD_RTS10 $ex_des] > 0 || [get_property CONFIG.ADC_TDD_RTS11 $ex_des] > 0 || [get_property CONFIG.ADC_TDD_RTS12 $ex_des] > 0 || [get_property CONFIG.ADC_TDD_RTS13 $ex_des] > 0 ||
         [get_property CONFIG.ADC_TDD_RTS20 $ex_des] > 0 || [get_property CONFIG.ADC_TDD_RTS21 $ex_des] > 0 || [get_property CONFIG.ADC_TDD_RTS22 $ex_des] > 0 || [get_property CONFIG.ADC_TDD_RTS23 $ex_des] > 0 ||
         [get_property CONFIG.ADC_TDD_RTS30 $ex_des] > 0 || [get_property CONFIG.ADC_TDD_RTS31 $ex_des] > 0 || [get_property CONFIG.ADC_TDD_RTS32 $ex_des] > 0 || [get_property CONFIG.ADC_TDD_RTS33 $ex_des] > 0} {
       set adc_tdd_mode 1
     }
     if {[get_property CONFIG.ADC_TDD_RTS00 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS01 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS02 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS03 $ex_des] == 2 ||
         [get_property CONFIG.ADC_TDD_RTS10 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS11 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS12 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS13 $ex_des] == 2 ||
         [get_property CONFIG.ADC_TDD_RTS20 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS21 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS22 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS23 $ex_des] == 2 ||
         [get_property CONFIG.ADC_TDD_RTS30 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS31 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS32 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS33 $ex_des] == 2 ||
         [get_property CONFIG.ADC_OBS00 $ex_des] || [get_property CONFIG.ADC_OBS01 $ex_des] || [get_property CONFIG.ADC_OBS02 $ex_des] || [get_property CONFIG.ADC_OBS03 $ex_des] ||
         [get_property CONFIG.ADC_OBS10 $ex_des] || [get_property CONFIG.ADC_OBS11 $ex_des] || [get_property CONFIG.ADC_OBS12 $ex_des] || [get_property CONFIG.ADC_OBS13 $ex_des] ||
         [get_property CONFIG.ADC_OBS20 $ex_des] || [get_property CONFIG.ADC_OBS21 $ex_des] || [get_property CONFIG.ADC_OBS22 $ex_des] || [get_property CONFIG.ADC_OBS23 $ex_des] ||
         [get_property CONFIG.ADC_OBS30 $ex_des] || [get_property CONFIG.ADC_OBS31 $ex_des] || [get_property CONFIG.ADC_OBS32 $ex_des] || [get_property CONFIG.ADC_OBS33 $ex_des]} {
       set adc_tdd_obs_mode 1
     }
     if {[get_property CONFIG.DAC_TDD_RTS00 $ex_des] > 0 || [get_property CONFIG.DAC_TDD_RTS01 $ex_des] > 0 || [get_property CONFIG.DAC_TDD_RTS02 $ex_des] > 0 || [get_property CONFIG.DAC_TDD_RTS03 $ex_des] > 0 ||
         [get_property CONFIG.DAC_TDD_RTS10 $ex_des] > 0 || [get_property CONFIG.DAC_TDD_RTS11 $ex_des] > 0 || [get_property CONFIG.DAC_TDD_RTS12 $ex_des] > 0 || [get_property CONFIG.DAC_TDD_RTS13 $ex_des] > 0 ||
         [get_property CONFIG.DAC_TDD_RTS20 $ex_des] > 0 || [get_property CONFIG.DAC_TDD_RTS21 $ex_des] > 0 || [get_property CONFIG.DAC_TDD_RTS22 $ex_des] > 0 || [get_property CONFIG.DAC_TDD_RTS23 $ex_des] > 0 ||
         [get_property CONFIG.DAC_TDD_RTS30 $ex_des] > 0 || [get_property CONFIG.DAC_TDD_RTS31 $ex_des] > 0 || [get_property CONFIG.DAC_TDD_RTS32 $ex_des] > 0 || [get_property CONFIG.DAC_TDD_RTS33 $ex_des] > 0} {
       set dac_tdd_mode 1
     }
   } else {
     set adc_tdd_mode 0
     set adc_tdd_obs_mode 0
     set dac_tdd_mode 0
   }
   
   # Connect AXI-Lite clock to the DUT
   connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins ${ipName}/s_axi_aclk]
   
   # Connect up the DUT reset
   connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins ${ipName}/s_axi_aresetn]
   
   # Make the SYSREF external if required
   if {[get_property CONFIG.Sysref_Source $ex_des] == 1} {
     # set sysref_in [ create_bd_intf_port -mode Slave -vlnv xilinx.com:display_usp_rf_data_converter:diff_pins_rtl:1.0 sysref_in ]
     # connect_bd_intf_net [get_bd_intf_ports sysref_in] [get_bd_intf_pins ${ipName}/sysref_in]
   }

   if {$rf_analyzer == 0} {
     # Make the interrupt pin external
     set irq [ create_bd_port -dir O irq ]
     connect_bd_net [get_bd_pins ${ipName}/irq] [get_bd_ports irq]
   }
   
   # Get the ports on the IP
   set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ${ipName}]]
   set pin_list [get_bd_pins -of_objects  [get_bd_cells ${ipName}]]
   set len [string length ${ipName}]
   
   # For each converter create the input reference clock
   foreach interface $if_list {
     # Remove the name of the IP from the interface list
     set sub_str [string range $interface [expr $len+7] [expr $len+9]]
     if {$sub_str == "clk"} {
       # Create the reference clock input port
       set sub_str [string range $interface [expr $len+2] [expr $len+9]]
       set i [string index $interface [expr $len+5]]
       create_bd_intf_port -mode Slave -vlnv xilinx.com:interface:diff_clock_rtl:1.0 ${sub_str}
       # Set the frequency
       if {[string range $interface [expr $len+2] [expr $len+4]] == "adc"} {
         set freq_mhz [get_property CONFIG.ADC${i}_Refclk_Freq $ex_des]
       } else {
         set freq_mhz [get_property CONFIG.DAC${i}_Refclk_Freq $ex_des]
       }
       set freq [expr round($freq_mhz * 1000000)]
       set_property -dict [ list \
         CONFIG.FREQ_HZ $freq \
       ] [get_bd_intf_ports ${sub_str}]
       # Connect up the DUT
       connect_bd_intf_net [get_bd_intf_ports ${sub_str}] [get_bd_intf_pins ${interface}]
     }
   }
   
   set has_adc 0
   set has_dac 0
   set trigger_const_0 0
   
   # For each converter make the analog data I/O external
   foreach pin $pin_list {
     set sub_str [string range $pin [expr $len+2] [expr $len+8]]
     if {$sub_str == "clk_adc"} {
       set has_adc 1
     }
     if {$sub_str == "clk_dac"} {
       set has_dac 1
     }
   }
   foreach interface $if_list {
     set sub_str [string range $interface [expr $len+2] [expr $len+4]]
     if {$sub_str == "vin"} {
       set has_adc 1
       make_bd_intf_pins_external  [get_bd_intf_pins ${interface}]
       set sub_str [string range $interface [expr $len+2] [string length $interface]] 
       set_property name $sub_str [get_bd_intf_ports "$sub_str\_0"]
     }
     if {$sub_str == "vou"} {
       set has_dac 1
       make_bd_intf_pins_external  [get_bd_intf_pins ${interface}]
       set sub_str [string range $interface [expr $len+2] [string length $interface]] 
       set_property name $sub_str [get_bd_intf_ports "$sub_str\_0"]
     }
   }
   
   # For each converter make the fast calibration I/O external
   foreach interface $if_list {
     set sub_str [string range $interface [expr $len+6] [expr $len+9]]
     if {$sub_str == "_cal"} {
       make_bd_intf_pins_external  [get_bd_intf_pins ${interface}]
       set sub_str [string range $interface [expr $len+2] [string length $interface]] 
       set_property name $sub_str [get_bd_intf_ports "$sub_str\_0"]
     }
   }

   # For each converter make the output clock external
   if {$rf_analyzer == 0} {
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+4]]
       if {$sub_str == "clk"} {
         make_bd_pins_external [get_bd_pins ${pin}]
         set sub_str [string range $pin [expr $len+2] [string length $pin]] 
         set_property name $sub_str [get_bd_ports "$sub_str\_0"]
       }
     }
   }

   # If multi-tile sync is enabled make the user sysref inputs external
   foreach pin $pin_list {
     set sub_str [string range $pin [expr $len+2] [expr $len+12]]
     if {$sub_str == "user_sysref"} {
       make_bd_pins_external [get_bd_pins ${pin}]
       set sub_str [string range $pin [expr $len+2] [string length $pin]] 
       set_property name $sub_str [get_bd_ports "$sub_str\_0"]
     }
   }
   
   set slow_part  0  
   # On the -2LV speedgrade the BRAM can only be clocked up to 516MHz
   # We need to set the example design to use div 2 clocking in this case.
   # Discover the speedgrade here.
   if {([regexp -nocase -- {die} $package_type] == 1)} {
     set speedgrade [string range $part 13 15]
     if {([regexp -nocase -- {2LV} $speedgrade] == 1) || ([regexp -nocase -- {1LV} $speedgrade] == 1)} {
       set slow_part 1
     }
   } else {
     set package_type [lindex $part_info 1]
     set speedgrade [lindex $part_info 2]
     #if {[regexp -nocase -- {xcvu\d+p.*} $device] == 1} {
     #  set package_type [string range $part 7 14]
     #  set speedgrade [string range $part 16 18]
     #}
     if {([regexp -nocase -- {2LV} $speedgrade] == 1) || ([regexp -nocase -- {1LV} $speedgrade] == 1)} {
       set slow_part 1
     }
   }
   
   if {$has_adc == 1} {
   
     ## Connect up the AXI streaming clocks
     if {$rf_analyzer == 0} {
       set len [string length ${ipName}]
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+5] [expr $len+13]]
         if {$sub_str == "axis_aclk" && [string index $pin [expr $len+2]] == "m"} {
           set adc_no [string index $pin [expr $len+3]]
           if {[get_property CONFIG.ADC${adc_no}_Multi_Tile_Sync $ex_des]} {
             # Only ADC clock 0 is present in multi-tile sync mode
             if {$adc_no == 0} {
               # Create the fabric clock input port and set the frequency
               set freq_mhz [get_property CONFIG.ADC${adc_no}_Fabric_Freq $ex_des]
               set freq [expr round($freq_mhz * 1000000)]
               create_bd_port -dir I -type clk adc${adc_no}_axis_aclk
               set_property -dict [ list \
                 CONFIG.FREQ_HZ $freq \
               ] [get_bd_ports adc${adc_no}_axis_aclk]
               # Connect up the DUT
               connect_bd_net [get_bd_ports adc${adc_no}_axis_aclk] [get_bd_pins ${ipName}/m${adc_no}_axis_aclk]
               if {$generation == 3} {
                 if {($adc_no == 0 && ([get_property CONFIG.ADC_TDD_RTS00 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS01 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS02 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS03 $ex_des] == 2)) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_TDD_RTS10 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS11 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS12 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS13 $ex_des] == 2)) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_TDD_RTS20 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS21 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS22 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS23 $ex_des] == 2)) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_TDD_RTS30 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS31 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS32 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS33 $ex_des] == 2)) ||
                 ($adc_no == 0 && ([get_property CONFIG.ADC_OBS00 $ex_des] || [get_property CONFIG.ADC_OBS01 $ex_des] || [get_property CONFIG.ADC_OBS02 $ex_des] || [get_property CONFIG.ADC_OBS03 $ex_des])) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_OBS10 $ex_des] || [get_property CONFIG.ADC_OBS11 $ex_des] || [get_property CONFIG.ADC_OBS12 $ex_des] || [get_property CONFIG.ADC_OBS13 $ex_des])) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_OBS20 $ex_des] || [get_property CONFIG.ADC_OBS21 $ex_des] || [get_property CONFIG.ADC_OBS22 $ex_des] || [get_property CONFIG.ADC_OBS23 $ex_des])) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_OBS30 $ex_des] || [get_property CONFIG.ADC_OBS31 $ex_des] || [get_property CONFIG.ADC_OBS32 $ex_des] || [get_property CONFIG.ADC_OBS33 $ex_des]))} {
                   connect_bd_net [get_bd_ports adc${adc_no}_axis_aclk] [get_bd_pins ${ipName}/m${adc_no}_axis_obs_aclk]
                 }
               }
             } else {
               connect_bd_net [get_bd_ports adc0_axis_aclk] [get_bd_pins ${ipName}/m${adc_no}_axis_aclk]
               if {$generation == 3} {
                 if {($adc_no == 0 && ([get_property CONFIG.ADC_TDD_RTS00 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS01 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS02 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS03 $ex_des] == 2)) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_TDD_RTS10 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS11 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS12 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS13 $ex_des] == 2)) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_TDD_RTS20 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS21 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS22 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS23 $ex_des] == 2)) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_TDD_RTS30 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS31 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS32 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS33 $ex_des] == 2)) ||
                 ($adc_no == 0 && ([get_property CONFIG.ADC_OBS00 $ex_des] || [get_property CONFIG.ADC_OBS01 $ex_des] || [get_property CONFIG.ADC_OBS02 $ex_des] || [get_property CONFIG.ADC_OBS03 $ex_des])) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_OBS10 $ex_des] || [get_property CONFIG.ADC_OBS11 $ex_des] || [get_property CONFIG.ADC_OBS12 $ex_des] || [get_property CONFIG.ADC_OBS13 $ex_des])) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_OBS20 $ex_des] || [get_property CONFIG.ADC_OBS21 $ex_des] || [get_property CONFIG.ADC_OBS22 $ex_des] || [get_property CONFIG.ADC_OBS23 $ex_des])) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_OBS30 $ex_des] || [get_property CONFIG.ADC_OBS31 $ex_des] || [get_property CONFIG.ADC_OBS32 $ex_des] || [get_property CONFIG.ADC_OBS33 $ex_des]))} {
                   connect_bd_net [get_bd_ports adc0_axis_aclk] [get_bd_pins ${ipName}/m${adc_no}_axis_obs_aclk]
                 }
               }
             }
           } else {
             # Create the fabric clock input port and set the frequency
             set freq_mhz [get_property CONFIG.ADC${adc_no}_Fabric_Freq $ex_des]
             set freq [expr round($freq_mhz * 1000000)]
             create_bd_port -dir I -type clk adc${adc_no}_axis_aclk
             set_property -dict [ list \
               CONFIG.FREQ_HZ $freq \
             ] [get_bd_ports adc${adc_no}_axis_aclk]
             # Connect up the DUT
             connect_bd_net [get_bd_ports adc${adc_no}_axis_aclk] [get_bd_pins ${ipName}/m${adc_no}_axis_aclk]
             if {$generation == 3} {
               if {($adc_no == 0 && ([get_property CONFIG.ADC_TDD_RTS00 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS01 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS02 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS03 $ex_des] == 2)) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_TDD_RTS10 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS11 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS12 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS13 $ex_des] == 2)) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_TDD_RTS20 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS21 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS22 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS23 $ex_des] == 2)) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_TDD_RTS30 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS31 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS32 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS33 $ex_des] == 2)) ||
                 ($adc_no == 0 && ([get_property CONFIG.ADC_OBS00 $ex_des] || [get_property CONFIG.ADC_OBS01 $ex_des] || [get_property CONFIG.ADC_OBS02 $ex_des] || [get_property CONFIG.ADC_OBS03 $ex_des])) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_OBS10 $ex_des] || [get_property CONFIG.ADC_OBS11 $ex_des] || [get_property CONFIG.ADC_OBS12 $ex_des] || [get_property CONFIG.ADC_OBS13 $ex_des])) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_OBS20 $ex_des] || [get_property CONFIG.ADC_OBS21 $ex_des] || [get_property CONFIG.ADC_OBS22 $ex_des] || [get_property CONFIG.ADC_OBS23 $ex_des])) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_OBS30 $ex_des] || [get_property CONFIG.ADC_OBS31 $ex_des] || [get_property CONFIG.ADC_OBS32 $ex_des] || [get_property CONFIG.ADC_OBS33 $ex_des]))} {
                 connect_bd_net [get_bd_ports adc${adc_no}_axis_aclk] [get_bd_pins ${ipName}/m${adc_no}_axis_obs_aclk]
               	 }
             }
           }
         }
       }
       
       # Connect up the AXI streaming reset
       set len [string length ${ipName}]
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+5] [expr $len+16]]
         if {$sub_str == "axis_aresetn" && [string index $pin [expr $len+2]] == "m"} {
           set adc_no [string index $pin [expr $len+3]]
           if {[get_property CONFIG.ADC${adc_no}_Multi_Tile_Sync $ex_des]} {
             if {$adc_no == 0} {
               make_bd_pins_external  [get_bd_pins ${pin}]
               set_property name adc${adc_no}_axis_aresetn [get_bd_ports m${adc_no}_axis_aresetn_0]
             } else {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_ports adc0_axis_aresetn]
             }
           } else {
             make_bd_pins_external  [get_bd_pins ${pin}]
             set_property name adc${adc_no}_axis_aresetn [get_bd_ports m${adc_no}_axis_aresetn_0]
           }
         }
         
         set sub_str [string range $pin [expr $len+5] [expr $len+20]]
         if {$sub_str == "axis_obs_aresetn" && [string index $pin [expr $len+2]] == "m"} {
           set adc_no [string index $pin [expr $len+3]]
           if {[get_property CONFIG.ADC${adc_no}_Multi_Tile_Sync $ex_des]} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_ports adc0_axis_aresetn]
           } else {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_ports adc${adc_no}_axis_aresetn]
           }
         }        
       }
     }

     # Instantiate ADC sink
     if {$rf_analyzer == 0 && $use_bram == 0} {
       create_bd_cell -type module -reference ${ipName}_exdes_rfadc_data_sink_wrapper adc_sink_i
       # Make the error and done flags external
       make_bd_pins_external  [get_bd_pins adc_sink_i/error_flag]
       set_property name error_flag [get_bd_ports error_flag_0]
       make_bd_pins_external  [get_bd_pins adc_sink_i/done_flag]
       set_property name done_flag [get_bd_ports done_flag_0]
     } else {
       create_bd_cell -type module -reference ${ipName}_exdes_rfadc_data_bram_capture adc_sink_i
     }

     # Connect up the ADC Sink
     set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells adc_sink_i]]
     set len [string length "adc_sink_i"]
     set no_of_adc_channels 0
     foreach interface $if_list {
       if {[string index $interface [expr $len+2]] == "s" && [string length $interface] == [expr $len+5]} {
         set i [string index $interface [expr $len+3]]
         set j [string index $interface [expr $len+4]]
         if {([get_property CONFIG.Calibration_Freeze $ex_des] && $generation != 3) || [get_property CONFIG.ADC_Debug $ex_des]} {
           # For debug and cal freeze the tvalid output needs to be monitored.
           # Connect the signals individually to allow this.
           connect_bd_net [get_bd_pins adc_sink_i/s${i}${j}_tdata] [get_bd_pins ${ipName}/m${i}${j}_axis_tdata]
           connect_bd_net [get_bd_pins adc_sink_i/s${i}${j}_tvalid] [get_bd_pins ${ipName}/m${i}${j}_axis_tvalid]
         } else {
           connect_bd_intf_net [get_bd_intf_pins $interface] [get_bd_intf_pins ${ipName}/m${i}${j}_axis]
         }
         set no_of_adc_channels [expr {$no_of_adc_channels + 1}]
       }
       if {$rf_analyzer == 1} {
         if {[string index $interface [expr $len+2]] == "m" && [string length $interface] == [expr $len+5]} {
           set i [string index $interface [expr $len+3]]
           set j [string index $interface [expr $len+4]]
           make_bd_intf_pins_external [get_bd_intf_pins $interface]
         }
       }
     }     

     # Check if we have to use the divided down by 2 clock in the data capture block.
     set use_div2_0 0
     set use_div2_1 0
     set use_div2_2 0
     set use_div2_3 0
     
     set pin_list [get_bd_pins -of_objects [get_bd_cells adc_sink_i]]
     set len [string length "adc_sink_i"]
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+5] [expr $len+14]]
       if {$sub_str == "axis_clock"} {
         set adc_no [string index $pin [expr $len+3]]
         set use_div2_${adc_no} 0
         if {[get_property CONFIG.ADC${adc_no}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
           set use_div2_${adc_no} 1
         }
       }
     }

     if {$rf_analyzer == 1 || $use_bram == 1} {
       if {$rf_analyzer == 1} {
         set mem_size 262144
       } else {
         set mem_size 131072
       }
       set axi_addr_top [expr {[clog2 [expr {($mem_size/32)-1}]] + [clog2 $no_of_adc_channels] + 1}]
       set_property -dict [list CONFIG.mem_size $mem_size CONFIG.axi_addr_top $axi_addr_top CONFIG.use_div2_clk_0 $use_div2_0 CONFIG.use_div2_clk_1 $use_div2_1 CONFIG.use_div2_clk_2 $use_div2_2 CONFIG.use_div2_clk_3 $use_div2_3] [get_bd_cells adc_sink_i]
     }
     
     ## Connect up the AXI stream clocks
     set pin_list [get_bd_pins -of_objects [get_bd_cells adc_sink_i]]
     set len [string length "adc_sink_i"]
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+5] [expr $len+14]]
       if {$sub_str == "axis_clock"} {
         set adc_no [string index $pin [expr $len+3]]
         if {[get_property CONFIG.ADC${adc_no}_Multi_Tile_Sync $ex_des]} {
           # Only ADC clock 0 is present in multi-tile sync mode
           if {$adc_no == 0} {
             if {$rf_analyzer == 0} {
               set freq [get_property CONFIG.ADC0_Fabric_Freq $ex_des]
               set freq [expr $freq * 1000000]
               #set freq [expr round($freq)]
               puts "Setting ADC0 sink clock to $freq"
               #set_property -dict [list CONFIG.FREQ_HZ $freq CONFIG.CLK_DOMAIN rfdc_ex_adc0_axis_aclk ] [get_bd_pins adc_sink_i/s0_axis_clock]
               if {[get_property CONFIG.ADC${adc_no}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
                 if {$generation == 3} {
                   set freq_mhz [get_property CONFIG.ADC${adc_no}_Fabric_Freq $ex_des]
                   set freq [expr round($freq_mhz * 500000)]
                   create_bd_port -dir I -type clk adc${adc_no}_div2_axis_aclk
                   set_property -dict [ list \
                     CONFIG.FREQ_HZ $freq \
                   ] [get_bd_ports adc${adc_no}_div2_axis_aclk]
                 } else {
                   create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_adc${adc_no}
                   set axis_clk_freq [get_property CONFIG.ADC${adc_no}_Fabric_Freq $ex_des]
                   set fab_freq_rounded [format %.3f $axis_clk_freq]
                   set fab_freq_rounded_div2 [expr {$fab_freq_rounded / 2.0}]
                   set_property -dict [list CONFIG.CLKOUT2_USED {true} CONFIG.RESET_TYPE {ACTIVE_LOW} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.PRIM_SOURCE {No_buffer} CONFIG.PRIM_IN_FREQ $fab_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_adc0]
                   connect_bd_net [get_bd_ports adc${adc_no}_axis_aclk] [get_bd_pins clk_wiz_adc0/clk_in1]
                   disconnect_bd_net /adc0_axis_aclk_1 [get_bd_pins ${ipName}/m0_axis_aclk]
                   connect_bd_net [get_bd_pins ${ipName}/m0_axis_aclk] [get_bd_pins clk_wiz_adc0/clk_out1]
                   #connect_bd_net [get_bd_pins ${ipName}/m0_axis_aclk] [get_bd_pins clk_wiz_adc0/clk_in1]
                   connect_bd_net [get_bd_pins ${ipName}/m0_axis_aresetn] [get_bd_pins clk_wiz_adc0/resetn]
                   disconnect_bd_net /m0_axis_aresetn_0_1 [get_bd_pins ${ipName}/m0_axis_aresetn]
                   connect_bd_net [get_bd_pins clk_wiz_adc0/locked] [get_bd_pins ${ipName}/m0_axis_aresetn]
                 }
               }
             }
           }
           if {([get_property CONFIG.ADC${adc_no}_Fabric_Freq $ex_des] <= 516 || $slow_part == 0) || $rf_analyzer == 1} {
             connect_bd_net [get_bd_pins adc_sink_i/s${adc_no}_axis_clock] [get_bd_pins ${ipName}/m0_axis_aclk]
             if {$rf_analyzer == 0} {
               connect_bd_net [get_bd_pins adc_sink_i/s${adc_no}_div2_axis_clock] [get_bd_pins ${ipName}/m0_axis_aclk]
             }
           } else {
             if {$generation == 3} {
               connect_bd_net [get_bd_pins adc_sink_i/s${adc_no}_axis_clock] [get_bd_ports adc0_axis_aclk]
               connect_bd_net [get_bd_pins adc_sink_i/s${adc_no}_div2_axis_clock] [get_bd_ports adc0_div2_axis_aclk]
             } else {
               connect_bd_net [get_bd_pins adc_sink_i/s${adc_no}_axis_clock] [get_bd_pins clk_wiz_adc0/clk_out1]
               connect_bd_net [get_bd_pins adc_sink_i/s${adc_no}_div2_axis_clock] [get_bd_pins clk_wiz_adc0/clk_out2]
             }
           }
           if {$rf_analyzer == 1} {
             if {[get_property CONFIG.ADC_TDD_RTS${adc_no}0 $ex_des] == 0 && [get_property CONFIG.ADC_TDD_RTS${adc_no}1 $ex_des] == 0 && [get_property CONFIG.ADC_TDD_RTS${adc_no}2 $ex_des] == 0 && [get_property CONFIG.ADC_TDD_RTS${adc_no}3 $ex_des] == 0} {
               make_bd_pins_external  [get_bd_pins adc_sink_i/hw_trigger_$adc_no]
               make_bd_pins_external  [get_bd_pins adc_sink_i/hw_trigger_en_$adc_no]
               set_property name adc${adc_no}_hw_trigger [get_bd_ports hw_trigger_${adc_no}_0]
               set_property name adc${adc_no}_hw_trigger_en [get_bd_ports hw_trigger_en_${adc_no}_0]
             }
           }
         } else {
           if {$rf_analyzer == 0} {
             set freq [get_property CONFIG.ADC${adc_no}_Fabric_Freq $ex_des]
             set freq [expr $freq * 1000000]
             #set freq [expr round($freq)]
             puts "Setting ADC${adc_no} sink clock to $freq"
             #set_property -dict [list CONFIG.FREQ_HZ $freq CONFIG.CLK_DOMAIN rfdc_ex_adc${adc_no}_axis_aclk ] [get_bd_pins adc_sink_i/s${adc_no}_axis_clock]
             if {[get_property CONFIG.ADC${adc_no}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
               if {$generation == 3} {
                 set freq_mhz [get_property CONFIG.ADC${adc_no}_Fabric_Freq $ex_des]
                 set freq [expr round($freq_mhz * 500000)]
                 create_bd_port -dir I -type clk adc${adc_no}_div2_axis_aclk
                 set_property -dict [ list \
                   CONFIG.FREQ_HZ $freq \
                 ] [get_bd_ports adc${adc_no}_div2_axis_aclk]
               } else {
                 create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_adc${adc_no}
                 set axis_clk_freq [get_property CONFIG.ADC${adc_no}_Fabric_Freq $ex_des]
                 set fab_freq_rounded [format %.3f $axis_clk_freq]
                 set fab_freq_rounded_div2 [expr {$fab_freq_rounded / 2.0}]
                 set_property -dict [list CONFIG.CLKOUT2_USED {true} CONFIG.RESET_TYPE {ACTIVE_LOW} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.PRIM_SOURCE {No_buffer} CONFIG.PRIM_IN_FREQ $fab_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_adc${adc_no}]
                 connect_bd_net [get_bd_ports adc${adc_no}_axis_aclk] [get_bd_pins clk_wiz_adc${adc_no}/clk_in1]
                 disconnect_bd_net /adc${adc_no}_axis_aclk_1 [get_bd_pins ${ipName}/m${adc_no}_axis_aclk]
                 connect_bd_net [get_bd_pins ${ipName}/m${adc_no}_axis_aclk] [get_bd_pins clk_wiz_adc${adc_no}/clk_out1]
                 #connect_bd_net [get_bd_pins ${ipName}/m${adc_no}_axis_aclk] [get_bd_pins clk_wiz_adc${adc_no}/clk_in1]
                 connect_bd_net [get_bd_pins ${ipName}/m${adc_no}_axis_aresetn] [get_bd_pins clk_wiz_adc${adc_no}/resetn]
                 disconnect_bd_net /m${adc_no}_axis_aresetn_0_1 [get_bd_pins ${ipName}/m${adc_no}_axis_aresetn]
                 connect_bd_net [get_bd_pins clk_wiz_adc${adc_no}/locked] [get_bd_pins ${ipName}/m${adc_no}_axis_aresetn]
               }
             }
           }
           if {([get_property CONFIG.ADC${adc_no}_Fabric_Freq $ex_des] <= 516 || $slow_part == 0) || $rf_analyzer == 1} {
             connect_bd_net [get_bd_pins adc_sink_i/s${adc_no}_axis_clock] [get_bd_pins ${ipName}/m${adc_no}_axis_aclk]
             if {$rf_analyzer == 0} {
               connect_bd_net [get_bd_pins adc_sink_i/s${adc_no}_div2_axis_clock] [get_bd_pins ${ipName}/m${adc_no}_axis_aclk]
             }
           } else {
             if {$generation == 3} {
               connect_bd_net [get_bd_pins adc_sink_i/s${adc_no}_axis_clock] [get_bd_ports adc${adc_no}_axis_aclk]
               connect_bd_net [get_bd_pins adc_sink_i/s${adc_no}_div2_axis_clock] [get_bd_ports adc${adc_no}_div2_axis_aclk]
             } else {
               connect_bd_net [get_bd_pins adc_sink_i/s${adc_no}_axis_clock] [get_bd_pins clk_wiz_adc${adc_no}/clk_out1]
               connect_bd_net [get_bd_pins adc_sink_i/s${adc_no}_div2_axis_clock] [get_bd_pins clk_wiz_adc${adc_no}/clk_out2]
             }             
           }
           if {$rf_analyzer == 1} {
             if {[get_property CONFIG.ADC_TDD_RTS${adc_no}0 $ex_des] == 0 && [get_property CONFIG.ADC_TDD_RTS${adc_no}1 $ex_des] == 0 && [get_property CONFIG.ADC_TDD_RTS${adc_no}2 $ex_des] == 0 && [get_property CONFIG.ADC_TDD_RTS${adc_no}3 $ex_des] == 0} {
               make_bd_pins_external  [get_bd_pins adc_sink_i/hw_trigger_$adc_no]
               make_bd_pins_external  [get_bd_pins adc_sink_i/hw_trigger_en_$adc_no]
               set_property name adc${adc_no}_hw_trigger [get_bd_ports hw_trigger_${adc_no}_0]
               set_property name adc${adc_no}_hw_trigger_en [get_bd_ports hw_trigger_en_${adc_no}_0]
             }
           }
         }
       }
     }
   }
   
   # Get the ports on the IP
   set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ${ipName}]]
   set pin_list [get_bd_pins -of_objects  [get_bd_cells ${ipName}]]
   set len [string length ${ipName}]
   
   if {$has_dac == 1} {
   	   
     ## Connect up the AXI streaming clocks
     if {$rf_analyzer == 0} {
       set len [string length ${ipName}]
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+5] [expr $len+13]]
         if {$sub_str == "axis_aclk" && [string index $pin [expr $len+2]] == "s"} {
           set dac_no [string index $pin [expr $len+3]]
           if {[get_property CONFIG.DAC${dac_no}_Multi_Tile_Sync $ex_des]} {
             # Only DAC clock 0 is present in multi-tile sync mode
             if {$dac_no == 0} {
               # Create the fabric clock input port and set the frequency
               set freq_mhz [get_property CONFIG.DAC${dac_no}_Fabric_Freq $ex_des]
               set freq [expr round($freq_mhz * 1000000)]
               create_bd_port -dir I -type clk dac${dac_no}_axis_aclk
               set_property -dict [ list \
                 CONFIG.FREQ_HZ $freq \
               ] [get_bd_ports dac${dac_no}_axis_aclk]
               # Connect up the DUT
               connect_bd_net [get_bd_ports dac${dac_no}_axis_aclk] [get_bd_pins ${ipName}/s${dac_no}_axis_aclk]
             } else {
               connect_bd_net [get_bd_ports dac0_axis_aclk] [get_bd_pins ${ipName}/s${dac_no}_axis_aclk]
             }
           } else {
             # Create the fabric clock input port and set the frequency
             set freq_mhz [get_property CONFIG.DAC${dac_no}_Fabric_Freq $ex_des]
             set freq [expr round($freq_mhz * 1000000)]
             create_bd_port -dir I -type clk dac${dac_no}_axis_aclk
             set_property -dict [ list \
               CONFIG.FREQ_HZ $freq \
             ] [get_bd_ports dac${dac_no}_axis_aclk]
             # Connect up the DUT
             connect_bd_net [get_bd_ports dac${dac_no}_axis_aclk] [get_bd_pins ${ipName}/s${dac_no}_axis_aclk]
           }
         }
       }
       
       # Connect up the AXI streaming reset
       set len [string length ${ipName}]
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+5] [expr $len+16]]
         if {$sub_str == "axis_aresetn" && [string index $pin [expr $len+2]] == "s"} {
           set dac_no [string index $pin [expr $len+3]]
           if {[get_property CONFIG.DAC${dac_no}_Multi_Tile_Sync $ex_des]} {
             if {$dac_no == 0} {
               make_bd_pins_external  [get_bd_pins ${pin}]
               set_property name dac${dac_no}_axis_aresetn [get_bd_ports s${dac_no}_axis_aresetn_0]
             } else {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_ports dac0_axis_aresetn]
             }
           } else {
             make_bd_pins_external  [get_bd_pins ${pin}]
             set_property name dac${dac_no}_axis_aresetn [get_bd_ports s${dac_no}_axis_aresetn_0]
           }
         }
       }
     }
     
     # Instantiate the DAC source
     if {$rf_analyzer == 0 && $use_bram == 0} {
       create_bd_cell -type module -reference ${ipName}_exdes_rfdac_data_source dac_source_i
     } else {
       create_bd_cell -type module -reference ${ipName}_exdes_rfdac_data_bram_stim dac_source_i
     }

     # Connect up the DAC source
     set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells dac_source_i]]
     set len [string length "dac_source_i"]
     set no_of_dac_channels 0
     foreach interface $if_list {
       if {[string index $interface [expr $len+2]] == "m" && [string length $interface] == [expr $len+5]} {
         set i [string index $interface [expr $len+3]]
         set j [string index $interface [expr $len+4]]
         connect_bd_intf_net [get_bd_intf_pins $interface] [get_bd_intf_pins ${ipName}/s${i}${j}_axis]
         set no_of_dac_channels [expr {$no_of_dac_channels + 1}]
       }
       if {$rf_analyzer == 1} {
         if {[string index $interface [expr $len+2]] == "s" && [string length $interface] == [expr $len+5]} {
           set i [string index $interface [expr $len+3]]
           set j [string index $interface [expr $len+4]]
           make_bd_intf_pins_external [get_bd_intf_pins $interface]
           make_bd_pins_external [get_bd_pins dac_source_i/user_select_${i}${j}]
         }
       }
     }

     # Check if we have to use the divided down by 2 clock in the data stimulus block
     set dac_use_div2_0 0
     set dac_use_div2_1 0
     set dac_use_div2_2 0
     set dac_use_div2_3 0
     
     set pin_list [get_bd_pins -of_objects [get_bd_cells dac_source_i]]
     set len [string length "dac_source_i"]
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+5] [expr $len+14]]
       if {$sub_str == "axis_clock"} {
         set dac_no [string index $pin [expr $len+3]]
         set dac_use_div2_${dac_no} 0
         if {[get_property CONFIG.DAC${dac_no}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
           set dac_use_div2_${dac_no} 1
         }
       }
     }
     
     if {$rf_analyzer == 1 || $use_bram == 1} {    
       if {$rf_analyzer == 1} {
         set mem_size 262144
       } else {
         set mem_size 131072
       }
       set axi_addr_top [expr {[clog2 [expr {($mem_size/32)-1}]] + [clog2 $no_of_dac_channels] + 1}]
       set_property -dict [list CONFIG.mem_size $mem_size CONFIG.axi_addr_top $axi_addr_top CONFIG.use_div2_clk_0 $dac_use_div2_0 CONFIG.use_div2_clk_1 $dac_use_div2_1 CONFIG.use_div2_clk_2 $dac_use_div2_2 CONFIG.use_div2_clk_3 $dac_use_div2_3] [get_bd_cells dac_source_i]
     }
     
     ## Connect up the AXI stream clocks
     set pin_list [get_bd_pins -of_objects [get_bd_cells dac_source_i]]
     set len [string length "dac_source_i"]
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+5] [expr $len+14]]
       if {$sub_str == "axis_clock"} {
         set dac_no [string index $pin [expr $len+3]]
         if {[get_property CONFIG.DAC${dac_no}_Multi_Tile_Sync $ex_des]} {
           # Only DAC clock 0 is present in multi-tile sync mode
           if {$dac_no == 0} {
             if {$rf_analyzer == 0} {
               set freq [get_property CONFIG.DAC0_Fabric_Freq $ex_des]
               set freq [expr $freq * 1000000]
               #set freq [expr round($freq)]
               puts "Setting DAC0 source clock to $freq"
               #set_property -dict [list CONFIG.FREQ_HZ $freq CONFIG.CLK_DOMAIN rfdc_ex_dac0_axis_aclk ] [get_bd_pins dac_source_i/m0_axis_clock]
               if {[get_property CONFIG.DAC${dac_no}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
                 if {$generation == 3} {
                   set freq_mhz [get_property CONFIG.DAC${dac_no}_Fabric_Freq $ex_des]
                   set freq [expr round($freq_mhz * 500000)]
                   create_bd_port -dir I -type clk dac${dac_no}_div2_axis_aclk
                   set_property -dict [ list \
                     CONFIG.FREQ_HZ $freq \
                   ] [get_bd_ports dac${dac_no}_div2_axis_aclk]
                 } else {
                   create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_dac${dac_no}
                   set axis_clk_freq [get_property CONFIG.DAC${dac_no}_Fabric_Freq $ex_des]
                   set fab_freq_rounded [format %.3f $axis_clk_freq]
                   set fab_freq_rounded_div2 [expr {$fab_freq_rounded / 2.0}]
                   set_property -dict [list CONFIG.CLKOUT2_USED {true} CONFIG.RESET_TYPE {ACTIVE_LOW} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.PRIM_SOURCE {No_buffer} CONFIG.PRIM_IN_FREQ $fab_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_dac0]
                   connect_bd_net [get_bd_ports dac${dac_no}_axis_aclk] [get_bd_pins clk_wiz_dac0/clk_in1]
                   disconnect_bd_net /dac0_axis_aclk_1 [get_bd_pins ${ipName}/s0_axis_aclk]
                   connect_bd_net [get_bd_pins ${ipName}/s0_axis_aclk] [get_bd_pins clk_wiz_dac0/clk_out1]
                   connect_bd_net [get_bd_pins ${ipName}/s0_axis_aresetn] [get_bd_pins clk_wiz_dac0/resetn]
                   disconnect_bd_net /s0_axis_aresetn_0_1 [get_bd_pins ${ipName}/s0_axis_aresetn]
                   connect_bd_net [get_bd_pins clk_wiz_dac0/locked] [get_bd_pins ${ipName}/s0_axis_aresetn]
                 }
               }
             }
           }
           if {([get_property CONFIG.DAC${dac_no}_Fabric_Freq $ex_des] <= 516 || $slow_part == 0) || $rf_analyzer == 1} {
             connect_bd_net [get_bd_pins dac_source_i/m${dac_no}_axis_clock] [get_bd_pins ${ipName}/s0_axis_aclk]
             if {$rf_analyzer == 0} {
               connect_bd_net [get_bd_pins dac_source_i/m${dac_no}_div2_axis_clock] [get_bd_pins ${ipName}/s0_axis_aclk]
             }
           } else {
             if {$generation == 3} {
               connect_bd_net [get_bd_pins dac_source_i/m${dac_no}_axis_clock] [get_bd_ports dac0_axis_aclk]
               connect_bd_net [get_bd_pins dac_source_i/m${dac_no}_div2_axis_clock] [get_bd_ports dac0_div2_axis_aclk]
             } else {
               connect_bd_net [get_bd_pins dac_source_i/m${dac_no}_axis_clock] [get_bd_pins clk_wiz_dac0/clk_out1]
               connect_bd_net [get_bd_pins dac_source_i/m${dac_no}_div2_axis_clock] [get_bd_pins clk_wiz_dac0/clk_out2]
             }
           }
           if {$rf_analyzer == 1} {
             make_bd_pins_external  [get_bd_pins dac_source_i/hw_trigger_$dac_no]
             make_bd_pins_external  [get_bd_pins dac_source_i/hw_trigger_en_$dac_no]
             set_property name dac${dac_no}_hw_trigger [get_bd_ports hw_trigger_${dac_no}_0]
             set_property name dac${dac_no}_hw_trigger_en [get_bd_ports hw_trigger_en_${dac_no}_0]
           }
         } else {
           if {$rf_analyzer == 0} {
             set freq [get_property CONFIG.DAC${dac_no}_Fabric_Freq $ex_des]
             set freq [expr $freq * 1000000]
             #set freq [expr round($freq)]
             puts "Setting DAC${dac_no} source clock to $freq"
             #set_property -dict [list CONFIG.FREQ_HZ $freq CONFIG.CLK_DOMAIN rfdc_ex_dac${dac_no}_axis_aclk ] [get_bd_pins dac_source_i/m${dac_no}_axis_clock]
             if {[get_property CONFIG.DAC${dac_no}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
                 if {$generation == 3} {
                   set freq_mhz [get_property CONFIG.DAC${dac_no}_Fabric_Freq $ex_des]
                   set freq [expr round($freq_mhz * 500000)]
                   create_bd_port -dir I -type clk dac${dac_no}_div2_axis_aclk
                   set_property -dict [ list \
                     CONFIG.FREQ_HZ $freq \
                   ] [get_bd_ports dac${dac_no}_div2_axis_aclk]
                 } else {
                   create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_dac${dac_no}
                   set axis_clk_freq [get_property CONFIG.DAC${dac_no}_Fabric_Freq $ex_des]
                   set fab_freq_rounded [format %.3f $axis_clk_freq]
                   set fab_freq_rounded_div2 [expr {$fab_freq_rounded / 2.0}]
                   set_property -dict [list CONFIG.CLKOUT2_USED {true} CONFIG.RESET_TYPE {ACTIVE_LOW} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.PRIM_SOURCE {No_buffer} CONFIG.PRIM_IN_FREQ $fab_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_dac${dac_no}]
                   connect_bd_net [get_bd_ports dac${dac_no}_axis_aclk] [get_bd_pins clk_wiz_dac${dac_no}/clk_in1]
                   disconnect_bd_net /dac${dac_no}_axis_aclk_1 [get_bd_pins ${ipName}/s${dac_no}_axis_aclk]
                   connect_bd_net [get_bd_pins ${ipName}/s${dac_no}_axis_aclk] [get_bd_pins clk_wiz_dac${dac_no}/clk_out1]
                   connect_bd_net [get_bd_pins ${ipName}/s${dac_no}_axis_aresetn] [get_bd_pins clk_wiz_dac${dac_no}/resetn]
                   disconnect_bd_net /s${dac_no}_axis_aresetn_0_1 [get_bd_pins ${ipName}/s${dac_no}_axis_aresetn]
                   connect_bd_net [get_bd_pins clk_wiz_dac${dac_no}/locked] [get_bd_pins ${ipName}/s${dac_no}_axis_aresetn]
                 }
             }
           }
           if {([get_property CONFIG.DAC${dac_no}_Fabric_Freq $ex_des] <= 516 || $slow_part == 0) || $rf_analyzer == 1} {
             connect_bd_net [get_bd_pins dac_source_i/m${dac_no}_axis_clock] [get_bd_pins ${ipName}/s${dac_no}_axis_aclk]
             if {$rf_analyzer == 0} {
               connect_bd_net [get_bd_pins dac_source_i/m${dac_no}_div2_axis_clock] [get_bd_pins ${ipName}/s${dac_no}_axis_aclk]
             }
           } else {
             if {$generation == 3} {
               connect_bd_net [get_bd_pins dac_source_i/m${dac_no}_axis_clock] [get_bd_ports dac${dac_no}_axis_aclk]
               connect_bd_net [get_bd_pins dac_source_i/m${dac_no}_div2_axis_clock] [get_bd_ports dac${dac_no}_div2_axis_aclk]
             } else {
               connect_bd_net [get_bd_pins dac_source_i/m${dac_no}_axis_clock] [get_bd_pins clk_wiz_dac${dac_no}/clk_out1]
               connect_bd_net [get_bd_pins dac_source_i/m${dac_no}_div2_axis_clock] [get_bd_pins clk_wiz_dac${dac_no}/clk_out2]
             }
           }
           if {$rf_analyzer == 1} {
             make_bd_pins_external  [get_bd_pins dac_source_i/hw_trigger_$dac_no]
             make_bd_pins_external  [get_bd_pins dac_source_i/hw_trigger_en_$dac_no]
             set_property name dac${dac_no}_hw_trigger [get_bd_ports hw_trigger_${dac_no}_0]
             set_property name dac${dac_no}_hw_trigger_en [get_bd_ports hw_trigger_en_${dac_no}_0]
           }
         }
       }
     }
   }
   
   # Instantiate an AXI interconnect component to route the AXI register
   # access to the DUT, the ADC sink and the DAC source
   create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect:1.0 smartconnect_0
   if {$has_adc == 1 && $has_dac == 1} {
     if {$rf_analyzer == 1 && ($adc_tdd_mode == 1 || $dac_tdd_mode == 1)} {
       set_property -dict [list CONFIG.NUM_MI {4} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_0]
     } else {
       set_property -dict [list CONFIG.NUM_MI {3} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_0]
     }
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_0/M00_AXI] [get_bd_intf_pins ${ipName}/s_axi]
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_0/M01_AXI] [get_bd_intf_pins dac_source_i/s_axi]
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_0/M02_AXI] [get_bd_intf_pins adc_sink_i/s_axi]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins smartconnect_0/aclk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins smartconnect_0/aresetn]
   } elseif {$has_adc == 1 && $has_dac == 0} {
     if {$rf_analyzer == 1 && ($adc_tdd_mode == 1 || $dac_tdd_mode == 1)} {
       set_property -dict [list CONFIG.NUM_MI {3} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_0]
     } else {
       set_property -dict [list CONFIG.NUM_MI {2} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_0]
     }
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_0/M00_AXI] [get_bd_intf_pins ${ipName}/s_axi]
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_0/M01_AXI] [get_bd_intf_pins adc_sink_i/s_axi]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins smartconnect_0/aclk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins smartconnect_0/aresetn]
   } elseif {$has_adc == 0 && $has_dac == 1} {
     if {$rf_analyzer == 1 && ($adc_tdd_mode == 1 || $dac_tdd_mode == 1)} {
       set_property -dict [list CONFIG.NUM_MI {3} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_0]
     } else {
       set_property -dict [list CONFIG.NUM_MI {2} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_0]
     }
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_0/M00_AXI] [get_bd_intf_pins ${ipName}/s_axi]
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_0/M01_AXI] [get_bd_intf_pins dac_source_i/s_axi]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins smartconnect_0/aclk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins smartconnect_0/aresetn]
   } else {
     if {$rf_analyzer == 1 && ($adc_tdd_mode == 1 || $dac_tdd_mode == 1)} {
       set_property -dict [list CONFIG.NUM_MI {2} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_0]
     } else {
       set_property -dict [list CONFIG.NUM_MI {1} CONFIG.NUM_SI {1}] [get_bd_cells smartconnect_0]
     }
     connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_0/M00_AXI] [get_bd_intf_pins ${ipName}/s_axi]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins smartconnect_0/aclk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins smartconnect_0/aresetn]
   }
   if {$rf_analyzer == 0} {
     connect_bd_intf_net [get_bd_intf_ports s_axi] -boundary_type upper [get_bd_intf_pins smartconnect_0/S00_AXI]
   }

   if {$has_adc == 1} {
     set freq [get_property CONFIG.Axiclk_Freq $ex_des]
     set freq [expr $freq * 1000000]
     set freq [expr round($freq)]
     puts "Setting ADC sink AXI clock to $freq"
     #set_property -dict [list CONFIG.FREQ_HZ ${freq}.0 CONFIG.CLK_DOMAIN rfdc_ex_s_axi_aclk ] [get_bd_pins adc_sink_i/s_axi_aclk]
     connect_bd_net [get_bd_pins adc_sink_i/s_axi_aclk] [get_bd_ports s_axi_aclk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins adc_sink_i/s_axi_aresetn]
   }
   if {$has_dac == 1} {
     set freq [get_property CONFIG.Axiclk_Freq $ex_des]
     set freq [expr $freq * 1000000]
     set freq [expr round($freq)]
     puts "Setting DAC source AXI clock to $freq"
     #set_property -dict [list CONFIG.FREQ_HZ ${freq}.0 CONFIG.CLK_DOMAIN rfdc_ex_s_axi_aclk ] [get_bd_pins dac_source_i/s_axi_aclk]
     connect_bd_net [get_bd_pins dac_source_i/s_axi_aclk] [get_bd_ports s_axi_aclk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins dac_source_i/s_axi_aresetn]
   }
   
   set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ${ipName}]]
   set pin_list [get_bd_pins -of_objects  [get_bd_cells ${ipName}]]
   set len [string length ${ipName}]
   
   # Connect up the signal detect block if required
   if {[get_property CONFIG.Calibration_Freeze $ex_des]} {
     
     # Instantiate a signal detect block for each AXI-S interface
     set no_of_components 0
     if {$generation != 3} {
       foreach interface $if_list {
         set sub_str [string range $interface [expr $len+6] [expr $len+9]]
         if {[string index $interface [expr $len+2]] == "m" && $sub_str == "axis"} {
           set i [string index $interface [expr $len+3]]
           set j [string index $interface [expr $len+4]]
           create_bd_cell -type module -reference ${ipName}_exdes_signal_lost_fsm signal_lost_fsm_adc${i}${j}
           set input_width [expr ([get_property CONFIG.ADC_Data_Width${i}${j} $ex_des]*16)]
           set_property -dict [list CONFIG.INPUT_WIDTH $input_width] [get_bd_cells signal_lost_fsm_adc${i}${j}]
           connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}/adc_axis_tdata] [get_bd_pins ${ipName}/m${i}${j}_axis_tdata]
           connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}/adc_axis_tvalid] [get_bd_pins ${ipName}/m${i}${j}_axis_tvalid]
           if {[get_property CONFIG.ADC${i}_Multi_Tile_Sync $ex_des]} {
             connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}/adc_axis_aclk] [get_bd_pins ${ipName}/m0_axis_aclk]
             connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}/adc_axis_aresetn] [get_bd_pins ${ipName}/m0_axis_aresetn]
           } else {
             connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}/adc_axis_aclk] [get_bd_pins ${ipName}/m${i}_axis_aclk]
             connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}/adc_axis_aresetn] [get_bd_pins ${ipName}/m${i}_axis_aresetn]
           }
           connect_bd_net [get_bd_pins signal_lost_fsm_adc${i}${j}/axi_clk] [get_bd_ports s_axi_aclk]
           if {$no_of_components == 0} {
             group_bd_cells signal_detect [get_bd_cells signal_lost_fsm_adc${i}${j}]
           } else {
             move_bd_cells signal_detect [get_bd_cells signal_lost_fsm_adc${i}${j}]
           }
           set no_of_components [expr {$no_of_components + 1}]
         }
       }
     
       # The connections to the calibration freeze input of the
       # IP depends on the device and the mixer_type
       foreach pin $pin_list {
         set i [string index $pin [expr $len+5]]
         if {([regexp -- {[0-9]} $i] == 1)} {
           if {[lindex $adc_tile_list $i] == 4} {
             set sub_str [string range $pin [expr $len+8] [expr $len+21]]
             if {$sub_str == "int_cal_freeze"} {
               set j [string index $pin [expr $len+6]]
               set mixer_config [get_property CONFIG.ADC_Mixer_Mode${i}${j} $ex_des]
               if {$mixer_config != 1} {
                 connect_bd_net [get_bd_pins ${ipName}/adc${i}${j}_int_cal_freeze] [get_bd_pins signal_detect/signal_lost_fsm_adc${i}${j}/signal_lost]
               } else {
                 if {$j < 2} {
                   connect_bd_net [get_bd_pins ${ipName}/adc${i}${j}_int_cal_freeze] [get_bd_pins signal_detect/signal_lost_fsm_adc${i}0/signal_lost]
                 } else {
                   connect_bd_net [get_bd_pins ${ipName}/adc${i}${j}_int_cal_freeze] [get_bd_pins signal_detect/signal_lost_fsm_adc${i}2/signal_lost]
                 }
               }
             }
           } else {
             set sub_str [string range $pin [expr $len+10] [expr $len+23]]
             if {$sub_str == "int_cal_freeze"} {
               set j [string range $pin [expr $len+7] [expr $len+8]]
               if {$j == "01"} {
                 set mixer_config [get_property CONFIG.ADC_Mixer_Mode${i}0 $ex_des]
                 if {$mixer_config == 0} {
                   # Real to IQ
                   create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 util_vector_logic_cal_freeze_${i}_${j}
                   set_property -dict [list CONFIG.C_SIZE {1} CONFIG.C_OPERATION {or} CONFIG.LOGO_FILE {data/sym_orgate.png}] [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}]
                   connect_bd_net [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}/Op1] [get_bd_pins signal_detect/signal_lost_fsm_adc${i}0/signal_lost]
                   connect_bd_net [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}/Op2] [get_bd_pins signal_detect/signal_lost_fsm_adc${i}1/signal_lost]
                   connect_bd_net [get_bd_pins ${ipName}/adc${i}_${j}_int_cal_freeze] [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}/Res]
                   move_bd_cells signal_detect [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}]
                   set no_of_components [expr {$no_of_components + 1}]
                 } else {
                   # IQ to IQ or Real to real
                   connect_bd_net [get_bd_pins ${ipName}/adc${i}_${j}_int_cal_freeze] [get_bd_pins signal_detect/signal_lost_fsm_adc${i}0/signal_lost]
                 }
               } else {
                 set mixer_config [get_property CONFIG.ADC_Mixer_Mode${i}2 $ex_des]
                 if {$mixer_config == 0} {
                   # Real to IQ
                   create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 util_vector_logic_cal_freeze_${i}_${j}
                   set_property -dict [list CONFIG.C_SIZE {1} CONFIG.C_OPERATION {or} CONFIG.LOGO_FILE {data/sym_orgate.png}] [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}]
                   connect_bd_net [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}/Op1] [get_bd_pins signal_detect/signal_lost_fsm_adc${i}2/signal_lost]
                   connect_bd_net [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}/Op2] [get_bd_pins signal_detect/signal_lost_fsm_adc${i}3/signal_lost]
                   connect_bd_net [get_bd_pins ${ipName}/adc${i}_${j}_int_cal_freeze] [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}/Res]
                   move_bd_cells signal_detect [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}]
                   set no_of_components [expr {$no_of_components + 1}]
                 } elseif {$mixer_config == 1} {
                   # IQ to IQ
                   connect_bd_net [get_bd_pins ${ipName}/adc${i}_${j}_int_cal_freeze] [get_bd_pins signal_detect/signal_lost_fsm_adc${i}1/signal_lost]
                 } else {
                   # Real to real
                   connect_bd_net [get_bd_pins ${ipName}/adc${i}_${j}_int_cal_freeze] [get_bd_pins signal_detect/signal_lost_fsm_adc${i}2/signal_lost]
                 }
               }
             }
           }
         }
       }
     } else {
       # The connections to the calibration freeze input of the
       # IP depends on the device and the mixer_type
       # Just connect up to the signal detect output via an inverter 
       # on the gen 3 devices.
       foreach pin $pin_list {
         set i [string index $pin [expr $len+5]]
         if {([regexp -- {[0-9]} $i] == 1)} {
           if {[lindex $adc_tile_list $i] == 4} {
             set sub_str [string range $pin [expr $len+8] [expr $len+21]]
             if {$sub_str == "int_cal_freeze"} {
               set j [string index $pin [expr $len+6]]
               create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 util_vector_logic_cal_freeze_${i}_${j}
               set_property -dict [list CONFIG.C_SIZE {1} CONFIG.C_OPERATION {not} CONFIG.LOGO_FILE {data/sym_notgate.png}] [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}]
               connect_bd_net [get_bd_pins ${ipName}/adc${i}${j}_int_cal_freeze] [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}/Res]
               connect_bd_net [get_bd_pins ${ipName}/adc${i}${j}_sig_detect] [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}/Op1]
               if {$no_of_components == 0} {
                 group_bd_cells signal_detect [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}]
               } else {
                 move_bd_cells signal_detect [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}]
               }
               set no_of_components [expr {$no_of_components + 1}]
             }
           } else {
             set sub_str [string range $pin [expr $len+10] [expr $len+23]]
             if {$sub_str == "int_cal_freeze"} {
               set j [string range $pin [expr $len+7] [expr $len+8]]
               create_bd_cell -type ip -vlnv xilinx.com:ip:util_vector_logic:2.0 util_vector_logic_cal_freeze_${i}_${j}
               set_property -dict [list CONFIG.C_SIZE {1} CONFIG.C_OPERATION {not} CONFIG.LOGO_FILE {data/sym_notgate.png}] [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}]
               connect_bd_net [get_bd_pins ${ipName}/adc${i}_${j}_int_cal_freeze] [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}/Res]
               connect_bd_net [get_bd_pins ${ipName}/adc${i}_${j}_sig_detect] [get_bd_pins util_vector_logic_cal_freeze_${i}_${j}/Op1]
               if {$no_of_components == 0} {
                 group_bd_cells signal_detect [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}]
               } else {
                 move_bd_cells signal_detect [get_bd_cells util_vector_logic_cal_freeze_${i}_${j}]
               }
               set no_of_components [expr {$no_of_components + 1}]
             }
           }
         }
       }
     }
   }

   if {[get_property CONFIG.DAC_NCO_RTS $ex_des] || [get_property CONFIG.ADC_NCO_RTS $ex_des]} {
     
     create_bd_cell -type module -reference ${ipName}_exdes_nco_ctrl_wrapper nco_ctrl_i
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins nco_ctrl_i/clk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins nco_ctrl_i/reset]

     foreach interface $if_list {
       for {set i 0} {$i < 4} {incr i} {
         if {$interface == "/${ipName}/dac${i}_nco"} {
           connect_bd_intf_net [get_bd_intf_pins nco_ctrl_i/dac${i}_nco] [get_bd_intf_pins ${ipName}/dac${i}_nco]
         }
         if {$interface == "/${ipName}/adc${i}_nco"} {
           connect_bd_intf_net [get_bd_intf_pins nco_ctrl_i/adc${i}_nco] [get_bd_intf_pins ${ipName}/adc${i}_nco]
         }         
       }
     }
     create_bd_port -dir I start_update
     connect_bd_net [get_bd_ports start_update] [get_bd_pins nco_ctrl_i/start_update]
   }
   
   if {[get_property CONFIG.DAC_VOP_RTS $ex_des]} {
     
     create_bd_cell -type module -reference ${ipName}_exdes_vop_ctrl_wrapper vop_ctrl_i
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins vop_ctrl_i/clk]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins vop_ctrl_i/reset]

     foreach interface $if_list {
       for {set i 0} {$i < 4} {incr i} {
         if {$interface == "/${ipName}/dac${i}_vop_rts"} {
           connect_bd_intf_net [get_bd_intf_pins vop_ctrl_i/dac${i}_vop] [get_bd_intf_pins ${ipName}/dac${i}_vop_rts]
         }         
       }
     }
     create_bd_port -dir I vop_start_update
     connect_bd_net [get_bd_ports vop_start_update] [get_bd_pins vop_ctrl_i/start_update]
   } 

   set no_of_1bit_consts 0
   set no_of_2bit_consts 0
   set no_of_3bit_consts 0
   set no_of_15bit_consts 0
   set no_of_consts 0
   set no_of_48bit_consts 0
   set no_of_18bit_consts 0
   set no_of_6bit_consts 0
   set no_of_5bit_consts 0
   set no_of_10bit_consts 0
   # Generate a block of constants to tie pins off to if:
   # Debug ports are enabled
   # Real time signal ports are enabled.
   
   if {[get_property CONFIG.ADC_Debug $ex_des] || [get_property CONFIG.DAC_Debug $ex_des] ||
       [get_property CONFIG.ADC_RTS $ex_des] || [get_property CONFIG.DAC_RTS $ex_des] || 
       [get_property CONFIG.DAC_NCO_RTS $ex_des] || [get_property CONFIG.ADC_NCO_RTS $ex_des] ||
       [get_property CONFIG.DAC_VOP_RTS $ex_des] || [get_property CONFIG.ADC_DSA_RTS $ex_des] } {
     
     # Connect up the debug ports if necessary
     if {[get_property CONFIG.ADC_Debug $ex_des]} {
       for {set i 0} {$i < 4} {incr i} {
         if {[get_property CONFIG.ADC${i}_Enable $ex_des]} {
           # Tie debug inputs low
           if {$no_of_15bit_consts == 0} {
             create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_15
             set_property -dict [list CONFIG.CONST_WIDTH {15} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_15]
             if {$no_of_consts == 0} {
               group_bd_cells constants [get_bd_cells xlconstant_15]
             } else {
               move_bd_cells constants [get_bd_cells xlconstant_15]
             }
             set no_of_15bit_consts [expr {$no_of_15bit_consts + 1}]
             set no_of_consts [expr {$no_of_consts + 1}]
           }
           connect_bd_net [get_bd_pins constants/xlconstant_15/dout] [get_bd_pins ${ipName}/adc${i}_cmn_control]
         }
       }
     }
     
     if {[get_property CONFIG.DAC_Debug $ex_des]} {
       for {set i 0} {$i < 4} {incr i} {
         if {[get_property CONFIG.DAC${i}_Enable $ex_des]} {
           # Tie the debug inputs low
           if {$no_of_15bit_consts == 0} {
             create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_15
             set_property -dict [list CONFIG.CONST_WIDTH {15} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_15]
             if {$no_of_consts == 0} {
               group_bd_cells constants [get_bd_cells xlconstant_15]
             } else {
               move_bd_cells constants [get_bd_cells xlconstant_15]
             }
             set no_of_15bit_consts [expr {$no_of_15bit_consts + 1}]
             set no_of_consts [expr {$no_of_consts + 1}]
           }
           connect_bd_net [get_bd_pins constants/xlconstant_15/dout] [get_bd_pins ${ipName}/dac${i}_cmn_control]
         }
       }
     }
     
     # Connect up the real time signal ports if necessary
     if {[get_property CONFIG.ADC_RTS $ex_des]} {

       if {$no_of_1bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0
         set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_0]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_0]
         }
         set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       }
       
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+8] [expr $len+15]]
         if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "pl_event"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
         }
         if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "ysref_ga"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
         }
         if {$generation == 3} {
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "clear_ov"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
           }
           set sub_str [string range $pin [expr $len+10] [expr $len+17]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "clear_ov"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
           }
         }
         set sub_str [string range $pin [expr $len+8] [expr $len+15]]
         if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "clear_or"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
         }
         set sub_str [string range $pin [expr $len+10] [expr $len+17]]
         if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "clear_or"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
         }
       }
     }
          
     if {[get_property CONFIG.ADC_DSA_RTS $ex_des]} {

       if {$no_of_1bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0
         set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_0]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_0]
         }
         set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       }
       
       if {$generation == 3} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_5
         if {$silicon_revision == 0} {
           set_property -dict [list CONFIG.CONST_WIDTH {5} CONFIG.CONST_VAL {22}] [get_bd_cells xlconstant_5]
         } else {
           set_property -dict [list CONFIG.CONST_WIDTH {5} CONFIG.CONST_VAL {27}] [get_bd_cells xlconstant_5]
         }
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_5]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_5]
         }
         set no_of_5bit_consts [expr {$no_of_5bit_consts + 1}]
         foreach pin $pin_list {
           set sub_str [string range $pin [expr $len+8] [expr $len+15]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "dsa_code"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_5/dout]
           }
           set sub_str [string range $pin [expr $len+7] [expr $len+16]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "dsa_update"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
           }
           set sub_str [string range $pin [expr $len+10] [expr $len+17]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "dsa_code"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_5/dout]
           }
         }
       }
     }
     
     if {[get_property CONFIG.DAC_RTS $ex_des]} {
     	 
       if {$no_of_3bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_3
         set_property -dict [list CONFIG.CONST_WIDTH {3} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_3]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_3]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_3]
         }
         set no_of_3bit_consts [expr {$no_of_3bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       }
       
       if {$no_of_1bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0
         set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_0]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_0]
         }
         set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       }
       
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+8] [expr $len+15]]
         if {[string range $pin [expr $len+2] [expr $len+4]] == "dac" && $sub_str == "pl_event"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
         }
         if {[string range $pin [expr $len+2] [expr $len+4]] == "dac" && $sub_str == "ysref_ga"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
         }
       }
       foreach pin $pin_list {
         set sub_str [string range $pin [expr $len+8] [expr $len+20]]
         if {[string range $pin [expr $len+2] [expr $len+4]] == "dac" && $sub_str == "fast_shutdown"} {
           connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_3/dout]
         }
       }
     }
     
     if {[get_property CONFIG.DAC_VOP_RTS $ex_des]} {
       set vop_pin_list [get_bd_pins -of_objects  [get_bd_cells vop_ctrl_i]]
       if {$generation == 3} {
         if {$no_of_10bit_consts == 0} {
           create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_10
           set_property -dict [list CONFIG.CONST_WIDTH {10} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_10]
           if {$no_of_consts == 0} {
             group_bd_cells constants [get_bd_cells xlconstant_10]
           } else {
             move_bd_cells constants [get_bd_cells xlconstant_10]
           }
           set no_of_10bit_consts [expr {$no_of_10bit_consts + 1}]
           set no_of_consts [expr {$no_of_consts + 1}]
         }
       
         foreach pin $vop_pin_list {
           for {set i 0} {$i < 4} {incr i} {
             for {set j 0} {$j < 4} {incr j} {
               if {$pin == "/vop_ctrl_i/usr_dac${i}${j}_vop_code"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_10/dout]
               }
             }
           }
         }
       }
     }

     if {[get_property CONFIG.DAC_NCO_RTS $ex_des]} {
       set nco_pin_list [get_bd_pins -of_objects  [get_bd_cells nco_ctrl_i]]

       if {$no_of_48bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_48
         set_property -dict [list CONFIG.CONST_WIDTH {48} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_48]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_48]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_48]
         }
         set no_of_48bit_consts [expr {$no_of_48bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]         
       }
       if {$no_of_18bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_18
         set_property -dict [list CONFIG.CONST_WIDTH {18} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_18]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_18]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_18]
         }
         set no_of_18bit_consts [expr {$no_of_18bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]         
       }
       if {$no_of_1bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0
         set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_0]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_0]
         }
         set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       } 
       if {$no_of_6bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_6
         set_property -dict [list CONFIG.CONST_WIDTH {6} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_6]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_6]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_6]
         }
         set no_of_6bit_consts [expr {$no_of_6bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       }                 

       foreach pin $nco_pin_list {
         for {set i 0} {$i < 4} {incr i} {
           for {set j 0} {$j < 4} {incr j} {
             if {$pin == "/nco_ctrl_i/usr_dac${i}${j}_nco_freq"} {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_48/dout]
             }
             if {$pin == "/nco_ctrl_i/usr_dac${i}${j}_nco_phase"} {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_18/dout]
             }
             if {$pin == "/nco_ctrl_i/usr_dac${i}${j}_nco_phase_rst"} {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
             }
             if {$pin == "/nco_ctrl_i/usr_dac${i}${j}_nco_update_en"} {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_6/dout]
             }                                           
           }
           if {$pin == "/nco_ctrl_i/usr_dac${i}_sysref_int_reenable"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
           }
           if {$pin == "/nco_ctrl_i/usr_dac${i}_sysref_int_gating"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
           }             
         }
       }
     }

     if {[get_property CONFIG.ADC_NCO_RTS $ex_des]} {
       set nco_pin_list [get_bd_pins -of_objects  [get_bd_cells nco_ctrl_i]]

       if {$no_of_48bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_48
         set_property -dict [list CONFIG.CONST_WIDTH {48} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_48]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_48]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_48]
         }
         set no_of_48bit_consts [expr {$no_of_48bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]         
       }
       if {$no_of_18bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_18
         set_property -dict [list CONFIG.CONST_WIDTH {18} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_18]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_18]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_18]
         }
         set no_of_18bit_consts [expr {$no_of_18bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]         
       }
       if {$no_of_1bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0
         set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_0]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_0]
         }
         set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       } 
       if {$no_of_6bit_consts == 0} {
         create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_6
         set_property -dict [list CONFIG.CONST_WIDTH {6} CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_6]
         if {$no_of_consts == 0} {
           group_bd_cells constants [get_bd_cells xlconstant_6]
         } else {
           move_bd_cells constants [get_bd_cells xlconstant_6]
         }
         set no_of_6bit_consts [expr {$no_of_6bit_consts + 1}]
         set no_of_consts [expr {$no_of_consts + 1}]
       }                 

       foreach pin $nco_pin_list {
         for {set i 0} {$i < 4} {incr i} {
           if {[lindex $adc_tile_list $i] == 4} {
             for {set j 0} {$j < 4} {incr j} {
               if {$pin == "/nco_ctrl_i/usr_adc${i}${j}_nco_freq"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_48/dout]
               }
               if {$pin == "/nco_ctrl_i/usr_adc${i}${j}_nco_phase"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_18/dout]
               }
               if {$pin == "/nco_ctrl_i/usr_adc${i}${j}_nco_phase_rst"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
               }
               if {$pin == "/nco_ctrl_i/usr_adc${i}${j}_nco_update_en"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_6/dout]
               }                                       
             }
           } else {
             for {set j 0} {$j < 4} {incr j 2} {
               set jPlus [expr {$j+1}]
               if {$pin == "/nco_ctrl_i/usr_adc${i}_${j}${jPlus}_nco_freq"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_48/dout]
               }
               if {$pin == "/nco_ctrl_i/usr_adc${i}_${j}${jPlus}_nco_phase"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_18/dout]
               }
               if {$pin == "/nco_ctrl_i/usr_adc${i}_${j}${jPlus}_nco_phase_rst"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
               }
               if {$pin == "/nco_ctrl_i/usr_adc${i}_${j}${jPlus}_nco_update_en"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_6/dout]
               }                                       
             }
           } 
         }
       }       
     }     

   }
   
   if {$rf_analyzer == 1} {
     # Connect up the TDD module
     if {$generation == 3} {  
       if {$adc_tdd_mode == 1 || $dac_tdd_mode == 1} {
         create_bd_cell -type module -reference ${ipName}_exdes_tddrtsctrl tdd_module_i
         connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins tdd_module_i/s_axi_aclk]
         connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins tdd_module_i/s_axi_aresetn]
         
         if {$has_adc == 1 && $has_dac == 1} {
           connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_0/M03_AXI] [get_bd_intf_pins tdd_module_i/s_axi]
         } elseif {$has_adc == 1 && $has_dac == 0} {
           connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_0/M02_AXI] [get_bd_intf_pins tdd_module_i/s_axi]
         } elseif {$has_adc == 0 && $has_dac == 1} {
           connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_0/M02_AXI] [get_bd_intf_pins tdd_module_i/s_axi]
         } else {
           connect_bd_intf_net -boundary_type upper [get_bd_intf_pins smartconnect_0/M01_AXI] [get_bd_intf_pins tdd_module_i/s_axi]
         }   
   
         set tdd_pin_list [get_bd_pins -of_objects  [get_bd_cells tdd_module_i]]
         
         foreach pin $tdd_pin_list {
           for {set i 0} {$i < 4} {incr i} {
             if {$pin == "/tdd_module_i/dac${i}_clk"} {
               if {[get_property CONFIG.DAC${i}_Multi_Tile_Sync $ex_des]} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins ${ipName}/s0_axis_aclk]
               } else {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins ${ipName}/s${i}_axis_aclk]
               }
             }
             if {$pin == "/tdd_module_i/adc${i}_clk"} {
               if {[get_property CONFIG.ADC${i}_Multi_Tile_Sync $ex_des]} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins ${ipName}/m0_axis_aclk]
               } else {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins ${ipName}/m${i}_axis_aclk]
               }
             }
             if {$pin == "/tdd_module_i/hw_trigger_en_${i}"} {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_pins adc_sink_i/hw_trigger_en_${i}]
             }
             if {$pin == "/tdd_module_i/trigger_${i}"} {
               connect_bd_net [get_bd_pins ${pin}] [get_bd_pins adc_sink_i/hw_trigger_${i}]
             }
             for {set j 0} {$j < 4} {incr j} {
               if {$pin == "/tdd_module_i/dac${i}${j}_tdd_mode"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins ${ipName}/dac${i}${j}_tdd_mode]
               }
               if {$pin == "/tdd_module_i/adc${i}${j}_tdd_mode"} {
                 connect_bd_net [get_bd_pins ${pin}] [get_bd_pins ${ipName}/adc${i}${j}_tdd_mode]
               }                                    
             }
           }
         }
       }
       
       if {$adc_tdd_obs_mode == 1} {
         if {$no_of_1bit_consts == 0} {
           create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0
           set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0]
           if {$no_of_consts == 0} {
             group_bd_cells constants [get_bd_cells xlconstant_0]
           } else {
             move_bd_cells constants [get_bd_cells xlconstant_0]
           }
           set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
           set no_of_consts [expr {$no_of_consts + 1}]
         }
         foreach pin $pin_list {
           set sub_str [string range $pin [expr $len+8] [expr $len+14]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "tdd_obs"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
           }
         }
       }
     }
   } else {
     # Tie the TDD mode pins low
     if {$generation == 3} {       
       if {$adc_tdd_mode == 1} {
         if {$no_of_1bit_consts == 0} {
           create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0
           set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0]
           if {$no_of_consts == 0} {
             group_bd_cells constants [get_bd_cells xlconstant_0]
           } else {
             move_bd_cells constants [get_bd_cells xlconstant_0]
           }
           set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
           set no_of_consts [expr {$no_of_consts + 1}]
         }
         foreach pin $pin_list {
           set sub_str [string range $pin [expr $len+8] [expr $len+15]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "tdd_mode"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
           }
         }
       }
       
       if {$adc_tdd_obs_mode == 1} {
         if {$no_of_1bit_consts == 0} {
           create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0
           set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0]
           if {$no_of_consts == 0} {
             group_bd_cells constants [get_bd_cells xlconstant_0]
           } else {
             move_bd_cells constants [get_bd_cells xlconstant_0]
           }
           set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
           set no_of_consts [expr {$no_of_consts + 1}]
         }
         foreach pin $pin_list {
           set sub_str [string range $pin [expr $len+8] [expr $len+14]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "adc" && $sub_str == "tdd_obs"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
           }
         }
       }
       
       if {$dac_tdd_mode == 1} {
         if {$no_of_1bit_consts == 0} {
           create_bd_cell -type ip -vlnv xilinx.com:ip:xlconstant:1.1 xlconstant_0
           set_property -dict [list CONFIG.CONST_VAL {0}] [get_bd_cells xlconstant_0]
           if {$no_of_consts == 0} {
             group_bd_cells constants [get_bd_cells xlconstant_0]
           } else {
             move_bd_cells constants [get_bd_cells xlconstant_0]
           }
           set no_of_1bit_consts [expr {$no_of_1bit_consts + 1}]
           set no_of_consts [expr {$no_of_consts + 1}]
         }
         foreach pin $pin_list {
           set sub_str [string range $pin [expr $len+8] [expr $len+15]]
           if {[string range $pin [expr $len+2] [expr $len+4]] == "dac" && $sub_str == "tdd_mode"} {
             connect_bd_net [get_bd_pins ${pin}] [get_bd_pins constants/xlconstant_0/dout]
           }
         }
       }
     }
   }
   
   if {$rf_analyzer == 1} {
  
     group_bd_cells ex_design [get_bd_cells smartconnect_0]
     if {$has_adc == 1} {
       move_bd_cells ex_design [get_bd_cells adc_sink_i]
     }
     if {$has_dac == 1} {
       move_bd_cells ex_design [get_bd_cells dac_source_i]
     }
     if {$adc_tdd_mode == 1 || $dac_tdd_mode == 1} {
       move_bd_cells ex_design [get_bd_cells tdd_module_i]
     }
     move_bd_cells ex_design [get_bd_cells ${ipName}]
     if {$no_of_1bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants]
     } elseif {$no_of_3bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants]
     } elseif {$no_of_15bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants]
     } elseif {$no_of_6bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants]
     } elseif {$no_of_48bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants]
     } elseif {$no_of_2bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants]
     } elseif {$no_of_10bit_consts > 0} {
       move_bd_cells ex_design [get_bd_cells constants]
     }
     if {[get_property CONFIG.Calibration_Freeze $ex_des]} {
       move_bd_cells ex_design [get_bd_cells signal_detect]
     }
     if {[get_property CONFIG.DAC_NCO_RTS $ex_des] || [get_property CONFIG.ADC_NCO_RTS $ex_des]} {
       move_bd_cells ex_design [get_bd_cells nco_ctrl_i]
     }
     if {[get_property CONFIG.DAC_VOP_RTS $ex_des]} {
       move_bd_cells ex_design [get_bd_cells vop_ctrl_i]
     }
     if {$trigger_const_0 > 0} {
       move_bd_cells ex_design [get_bd_cells xlconstant_trigger_0]
     }
   
     set pvr0 0
     set pvr1 0
     set board [get_property BOARD_PART [get_project]]
     if {$board != {}} {
       regexp ([0-9]{3,10}) $board board
       if {$board == 111} {set pvr1 1}
       if {$board == 1275} {set pvr1 2}
     }

     set part [get_parts -of_objects [get_project]]
     set family [get_property family [get_parts $part]]
     if {[regexp "zynquplus.*" $family] == 1} {
		if {[regexp (.+)-(.+)-(.+)-(.+) $part -> size package speed temp] == 1 && [regexp -nocase -- {xczu67dr_jfmzq\d+dr.*} $device] == 1} {
    	  set pvr0 0
     	  set pvr1 1
     	  switch $size {
     	     xczu67dr_jfmzq68dr  {set pvr0 05}
	     	 xczu67dr_jfmzq52dr	 {set pvr0 02}
     	     default 			 {set pvr0 00}
     	  }
		} elseif {[regexp .+([0-9]{2}).+-.+([0-9]{4})-(.+)-(.+) $part -> size package speed temp] == 1} {
     	  set pvr0 0
     	  switch $size {
     	    25 {if {$package == 1156} {set pvr0 01} else {set pvr0 02}}
     	    27 {if {$package == 1156} {set pvr0 03} else {set pvr0 04}}
     	    28 {if {$package == 1156} {set pvr0 05} else {set pvr0 04}}
     	    29 {set pvr0 07}
     	    39 {set pvr0 08}
     	    43 {if {$temp == "es1"} {set pvr0 10} else {set pvr0 20}}
     	    46 {if {$temp == "es1"} {set pvr0 11} else {set pvr0 21}}
     	    47 {if {$temp == "es1"} {if {$package == 1156} {set pvr0 12} else {set pvr0 13}} else {if {$package == 1156} {set pvr0 22} else {set pvr0 23}}}
     	    48 {if {$temp == "es1"} {if {$package == 1156} {set pvr0 14} else {set pvr0 15}} else {if {$package == 1156} {set pvr0 24} else {set pvr0 25}}}
     	    49 {if {$temp == "es1"} {set pvr0 16} else {set pvr0 26}}
     	    58 {if {$temp == "es1"} {if {$package == 1156} {set pvr0 17} else {set pvr0 18}} else {if {$package == 1156} {set pvr0 27} else {set pvr0 28}}}
     	    59 {if {$temp == "es1"} {set pvr0 19} else {set pvr0 29}}
     	    42 {set pvr0 30}
     	    65 {set pvr0 31}
     	    67 {set pvr0 32}
     	    55 {set pvr0 33}
     	    57 {set pvr0 34}
     	    default {set pvr0 00}
     	  }
     	} elseif {[regexp .+([0-9]{2}).+-die-(.+)-(.+) $part -> size package speed temp] == 1} {
     	  set pvr0 0
     	  switch $size {
     	    25 {if {$package == 1156} {set pvr0 01} else {set pvr0 02}}
     	    27 {if {$package == 1156} {set pvr0 03} else {set pvr0 04}}
     	    28 {if {$package == 1156} {set pvr0 05} else {set pvr0 04}}
     	    29 {set pvr0 07}
     	    39 {set pvr0 08}
     	    43 {if {$temp == "es1"} {set pvr0 10} else {set pvr0 20}}
     	    46 {if {$temp == "es1"} {set pvr0 11} else {set pvr0 21}}
     	    47 {if {$temp == "es1"} {if {$package == 1156} {set pvr0 12} else {set pvr0 13}} else {if {$package == 1156} {set pvr0 22} else {set pvr0 23}}}
     	    48 {if {$temp == "es1"} {if {$package == 1156} {set pvr0 14} else {set pvr0 15}} else {if {$package == 1156} {set pvr0 24} else {set pvr0 25}}}
     	    49 {if {$temp == "es1"} {set pvr0 16} else {set pvr0 26}}
     	    58 {if {$temp == "es1"} {if {$package == 1156} {set pvr0 17} else {set pvr0 18}} else {if {$package == 1156} {set pvr0 27} else {set pvr0 28}}}
     	    59 {if {$temp == "es1"} {set pvr0 19} else {set pvr0 29}}
     	    42 {set pvr0 30}
     	    65 {set pvr0 31}
     	    67 {set pvr0 32}
     	    55 {set pvr0 33}
     	    57 {set pvr0 34}
     	    default {set pvr0 00}
     	  }
     	}
     } else {
        #for vu\d+p and other RFFPGAs
     	if {[regexp (.+)-(.+)-(.+)-(.+) $part -> size package speed temp] == 1} {
    	  set pvr0 0
     	  set pvr1 1
     	  switch $size {
     	     xcvu3p 			 {if {$ADDAConfig == 1} {set pvr0 06} elseif {$ADDAConfig == 0} {set pvr0 07}}
     	     xcvu3p_jfm9rfvu3p 	 {set pvr0 07}
     	     xcvu3p_jfm9rfvu3p5g {set pvr0 06}
     	     xcvu3p_jfm9rfvu4p 	 {set pvr0 05}
     	     xcvu9p 			 {set pvr0 06}
     	     xcvu3p_jfm9rfvu9p   {set pvr0 06}
	     	 xcvu2p_jfm9rf2p 	 {set pvr0 02}
	     	 xcku11p 			 {set pvr0 02}
	     	 xcvu2p_jfm9rf1p5g 	 {set pvr0 02}
	     	 xcvu2p_jfm9rf1p 	 {set pvr0 02}
     	     default 			 {set pvr0 00}
     	  }
	    }
     }
     
     # Add the RF analyzer processor and JTAG to AXI cores
     startgroup
     # Workaround for CR-1036458
     #create_bd_cell -type ip -vlnv xilinx.com:ip:microblaze:11.0 microblaze_0
     # End
     create_bd_cell -type ip -vlnv xilinx.com:ip:jtag_axi:1.2 jtag_axi_0
     endgroup
     

     # Workaround for CR-1036458
     set microblaze_0 [ create_bd_cell -type ip -vlnv xilinx.com:ip:microblaze:11.0 microblaze_0 ]
     #set_property -dict [list CONFIG.C_USE_STACK_PROTECTION {1} CONFIG.C_PVR {1} CONFIG.C_PVR_USER1 0x$pvr1$pvr0] [get_bd_cells microblaze_0]
     set_property -dict [ list \
       CONFIG.C_DEBUG_ENABLED {1} \
       CONFIG.C_D_AXI {1} \
       CONFIG.C_D_LMB {1} \
       CONFIG.C_I_LMB {1} \
       CONFIG.C_PVR {2} \
       CONFIG.C_PVR_USER1 0x$pvr1 \
       CONFIG.C_PVR_USER2 0x$pvr0 \
       CONFIG.C_USE_STACK_PROTECTION {1} \
     ] $microblaze_0
     #apply_bd_automation -rule xilinx.com:bd_rule:microblaze -config { axi_intc {0} axi_periph {Enabled} cache {None} clk {/s_axi_aclk ($axi_freq_mhz MHz)} debug_module {Debug Only} ecc {None} local_mem {128KB} preset {None}}  [get_bd_cells microblaze_0]
     
     # Create instance: mdm_1, and set properties
     set mdm_1 [ create_bd_cell -type ip -vlnv xilinx.com:ip:mdm:3.2 mdm_1 ]
     set_property -dict [ list \
       CONFIG.C_ADDR_SIZE {32} \
       CONFIG.C_DBG_REG_ACCESS {1} \
       CONFIG.C_M_AXI_ADDR_WIDTH {32} \
       CONFIG.C_S_AXI_ADDR_WIDTH {5} \
       CONFIG.C_USE_UART {1} \
     ] $mdm_1
 
     # Create instance: microblaze_0_local_memory
     create_hier_cell_microblaze_0_local_memory [current_bd_instance .] microblaze_0_local_memory
     
     # Create instance: rst_s_axi_aclk_${axi_freq_round}M, and set properties
     set axi_freq_round [expr int($axi_freq / 1000000)]
     set rst_s_axi_aclk_${axi_freq_round}M [ create_bd_cell -type ip -vlnv xilinx.com:ip:proc_sys_reset:5.0 rst_s_axi_aclk_${axi_freq_round}M ]
     
     # Create interface connections
     connect_bd_intf_net -intf_net microblaze_0_debug [get_bd_intf_pins mdm_1/MBDEBUG_0] [get_bd_intf_pins microblaze_0/DEBUG]
     connect_bd_intf_net -intf_net microblaze_0_dlmb_1 [get_bd_intf_pins microblaze_0/DLMB] [get_bd_intf_pins microblaze_0_local_memory/DLMB]
     connect_bd_intf_net -intf_net microblaze_0_ilmb_1 [get_bd_intf_pins microblaze_0/ILMB] [get_bd_intf_pins microblaze_0_local_memory/ILMB]
     
     # Create port connections
     connect_bd_net -net mdm_1_debug_sys_rst [get_bd_pins mdm_1/Debug_SYS_Rst] [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/mb_debug_sys_rst]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins ex_design/s_axi_aclk] [get_bd_pins microblaze_0/Clk] [get_bd_pins microblaze_0_local_memory/s_axi_aclk] [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/slowest_sync_clk]
     connect_bd_net -net rst_s_axi_aclk_${axi_freq_round}M_bus_struct_reset [get_bd_pins microblaze_0_local_memory/SYS_Rst] [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/bus_struct_reset]
     connect_bd_net -net rst_s_axi_aclk_${axi_freq_round}M_interconnect_aresetn [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/interconnect_aresetn]
     connect_bd_net -net rst_s_axi_aclk_${axi_freq_round}M_mb_reset [get_bd_pins microblaze_0/Reset] [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/mb_reset]
     
     #set_property range 512K [get_bd_addr_segs {microblaze_0/Instruction/SEG_ilmb_bram_if_cntlr_Mem}]
     #set_property range 512K [get_bd_addr_segs {microblaze_0/Data/SEG_dlmb_bram_if_cntlr_Mem}]
     
     # End of workaround

     delete_bd_objs [get_bd_nets s_axi_aresetn_1]
     set axi_freq_round [expr int($axi_freq / 1000000)]
     connect_bd_net [get_bd_ports s_axi_aresetn] [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/ext_reset_in]
     connect_bd_net [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/peripheral_aresetn] [get_bd_pins jtag_axi_0/aresetn]
     connect_bd_net [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/peripheral_aresetn] [get_bd_pins ex_design/s_axi_aresetn]
     
     # For the DACs, instantiate the MMCMs and connect up the AXI-S interfaces
     set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ex_design/${ipName}]]
     set pin_list [get_bd_pins -of_objects  [get_bd_cells ex_design/${ipName}]]
     set len [string length ex_design/${ipName}]
     set no_of_mmcms 0
     set dac_mmcm_no 0
     set adc_mmcm_no 0

     if {[get_property CONFIG.DAC0_Multi_Tile_Sync $ex_des]} {
       create_bd_port -dir I pl_clk_dac
     }
     if {[get_property CONFIG.ADC0_Multi_Tile_Sync $ex_des]} {
       create_bd_port -dir I pl_clk_adc
     }
     
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_dac"} {
         set i [string index $pin [expr $len+9]]
         if {$i == 0 || ![get_property CONFIG.DAC${i}_Multi_Tile_Sync $ex_des]} {
           set no_of_mmcms [expr {$no_of_mmcms + 1}]
           startgroup
           create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_dac${dac_mmcm_no}
           endgroup
           set out_clk_freq [get_property CONFIG.DAC${i}_Outclk_Freq $ex_des]
           set pl_clk_freq [get_property CONFIG.PL_Clock_Freq $ex_des]
           set axis_clk_freq [get_property CONFIG.DAC${i}_Fabric_Freq $ex_des]
           set out_freq_rounded [format %.3f $out_clk_freq]
           set pl_freq_rounded [format %.3f $pl_clk_freq]
           set fab_freq_rounded [format %.3f $axis_clk_freq]
           set fab_freq_rounded_div2 [expr {$fab_freq_rounded / 2.0}]
           if {[get_property CONFIG.DAC${i}_Multi_Tile_Sync $ex_des]} {
             if {[get_property CONFIG.DAC${i}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
               set_property -dict [list CONFIG.PRIM_SOURCE {No_buffer} CONFIG.CLKOUT2_USED {true} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $pl_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_dac${dac_mmcm_no}]
             } else {
               set_property -dict [list CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.PRIM_SOURCE {No_buffer} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $pl_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded] [get_bd_cells clk_wiz_dac${dac_mmcm_no}]
             }
             connect_bd_net [get_bd_ports pl_clk_dac] [get_bd_pins clk_wiz_dac${dac_mmcm_no}/clk_in1]
           } else {
             if {[get_property CONFIG.DAC${i}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
               set_property -dict [list CONFIG.PRIM_SOURCE {No_buffer} CONFIG.CLKOUT2_USED {true} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $out_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_dac${dac_mmcm_no}]
             } else {
               set_property -dict [list CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.PRIM_SOURCE {No_buffer} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $out_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded] [get_bd_cells clk_wiz_dac${dac_mmcm_no}]
             }
             connect_bd_net [get_bd_pins ex_design/${ipName}/clk_dac${i}] [get_bd_pins clk_wiz_dac${dac_mmcm_no}/clk_in1]
           }
           connect_bd_net [get_bd_pins clk_wiz_dac${dac_mmcm_no}/clk_out1] [get_bd_pins ex_design/${ipName}/s${i}_axis_aclk]
           create_bd_port -dir O -type clk s${i}_axis_aclk
           connect_bd_net [get_bd_ports s${i}_axis_aclk] [get_bd_pins clk_wiz_dac${dac_mmcm_no}/clk_out1]
           connect_bd_net [get_bd_pins ex_design/${ipName}/s${i}_axis_aresetn] [get_bd_pins clk_wiz_dac${dac_mmcm_no}/locked]
           set dac_mmcm_no [expr {$dac_mmcm_no + 1}]
         }
       }
     }
     
     set dac_mmcm_no_1 0
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_dac"} {
         set i [string index $pin [expr $len+9]]
         if {[get_property CONFIG.DAC${i}_Multi_Tile_Sync $ex_des]} {
           if {[get_property CONFIG.DAC${i}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
             connect_bd_net [get_bd_pins clk_wiz_dac0/clk_out2] [get_bd_pins ex_design/dac_source_i/m${i}_div2_axis_clock]
           } else {
             connect_bd_net [get_bd_pins clk_wiz_dac0/clk_out1] [get_bd_pins ex_design/dac_source_i/m${i}_div2_axis_clock]
           }
           if {$i == 0} {
             set dac_mmcm_no_1 [expr {$dac_mmcm_no_1 + 1}]
           }
         } else {
           if {[get_property CONFIG.DAC${i}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
             connect_bd_net [get_bd_pins clk_wiz_dac${dac_mmcm_no_1}/clk_out2] [get_bd_pins ex_design/dac_source_i/m${i}_div2_axis_clock]
           } else {
             connect_bd_net [get_bd_pins clk_wiz_dac${dac_mmcm_no_1}/clk_out1] [get_bd_pins ex_design/dac_source_i/m${i}_div2_axis_clock]
           }
           set dac_mmcm_no_1 [expr {$dac_mmcm_no_1 + 1}]
         }
       }
     }
     
     # Connect up the DAC AXIS ports when multi-tile sync is enabled
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+5] [expr $len+13]]
       if {$sub_str == "axis_aclk" && [string index $pin [expr $len+2]] == "s"} {
         set dac_no [string index $pin [expr $len+3]]
         if {[get_property CONFIG.DAC${dac_no}_Multi_Tile_Sync $ex_des] && $dac_no != 0} {
           # Only DAC clock 0 is present in multi-tile sync mode
             connect_bd_net [get_bd_pins ex_design/${ipName}/s0_axis_aclk] [get_bd_pins ex_design/${ipName}/s${dac_no}_axis_aclk]
             connect_bd_net [get_bd_pins ex_design/${ipName}/s${dac_no}_axis_aresetn] [get_bd_pins clk_wiz_dac0/locked]
         }
       }
     }
     
     # For the ADCs, instantiate the MMCMs and connect up the AXI-S interfaces
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_adc"} {
         set i [string index $pin [expr $len+9]]
         if {$i == 0 || ![get_property CONFIG.ADC${i}_Multi_Tile_Sync $ex_des]} {
           set no_of_mmcms [expr {$no_of_mmcms + 1}]
           startgroup
           create_bd_cell -type ip -vlnv xilinx.com:ip:clk_wiz:6.0 clk_wiz_adc${adc_mmcm_no}
           endgroup
           set out_clk_freq [get_property CONFIG.ADC${i}_Outclk_Freq $ex_des]
           set pl_clk_freq [get_property CONFIG.PL_Clock_Freq $ex_des]
           set axis_clk_freq [get_property CONFIG.ADC${i}_Fabric_Freq $ex_des]
           set out_freq_rounded [format %.3f $out_clk_freq]
           set pl_freq_rounded [format %.3f $pl_clk_freq]
           set fab_freq_rounded [format %.3f $axis_clk_freq]
           set fab_freq_rounded_div2 [expr {$fab_freq_rounded / 2.0}]
           if {[get_property CONFIG.ADC${i}_Multi_Tile_Sync $ex_des]} {
             if {[get_property CONFIG.ADC${i}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
               set_property -dict [list CONFIG.PRIM_SOURCE {No_buffer} CONFIG.CLKOUT2_USED {true} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $pl_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_adc${adc_mmcm_no}]
             } else {
               set_property -dict [list CONFIG.PRIM_SOURCE {No_buffer} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $pl_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded] [get_bd_cells clk_wiz_adc${adc_mmcm_no}]
            }
             connect_bd_net [get_bd_ports pl_clk_adc] [get_bd_pins clk_wiz_adc${adc_mmcm_no}/clk_in1]
           } else {
             if {[get_property CONFIG.ADC${i}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
               set_property -dict [list CONFIG.PRIM_SOURCE {No_buffer} CONFIG.CLKOUT2_USED {true} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.CLKOUT2_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.CLKOUT1_MATCHED_ROUTING {true} CONFIG.CLKOUT2_MATCHED_ROUTING {true} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $out_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded CONFIG.CLKOUT2_REQUESTED_OUT_FREQ $fab_freq_rounded_div2] [get_bd_cells clk_wiz_adc${adc_mmcm_no}]
             } else {
               set_property -dict [list CONFIG.PRIM_SOURCE {No_buffer} CONFIG.USE_PHASE_ALIGNMENT {true} CONFIG.CLKOUT1_DRIVES {BUFG} CONFIG.FEEDBACK_SOURCE {FDBK_AUTO} CONFIG.USE_DYN_RECONFIG true CONFIG.AXI_DRP false CONFIG.PRIM_IN_FREQ $out_freq_rounded CONFIG.CLKOUT1_REQUESTED_OUT_FREQ $fab_freq_rounded] [get_bd_cells clk_wiz_adc${adc_mmcm_no}]
             }
             connect_bd_net [get_bd_pins ex_design/${ipName}/clk_adc${i}] [get_bd_pins clk_wiz_adc${adc_mmcm_no}/clk_in1]
           }
           connect_bd_net [get_bd_pins clk_wiz_adc${adc_mmcm_no}/clk_out1] [get_bd_pins ex_design/${ipName}/m${i}_axis_aclk]
           if {$generation == 3} {
             if {($i == 0 && ([get_property CONFIG.ADC_TDD_RTS00 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS01 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS02 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS03 $ex_des] == 2)) ||
             	 ($i == 1 && ([get_property CONFIG.ADC_TDD_RTS10 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS11 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS12 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS13 $ex_des] == 2)) ||
             	 ($i == 2 && ([get_property CONFIG.ADC_TDD_RTS20 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS21 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS22 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS23 $ex_des] == 2)) ||
                 ($i == 3 && ([get_property CONFIG.ADC_TDD_RTS30 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS31 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS32 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS33 $ex_des] == 2)) ||
                 ($i == 0 && ([get_property CONFIG.ADC_OBS00 $ex_des] || [get_property CONFIG.ADC_OBS01 $ex_des] || [get_property CONFIG.ADC_OBS02 $ex_des] || [get_property CONFIG.ADC_OBS03 $ex_des])) ||
             	 ($i == 1 && ([get_property CONFIG.ADC_OBS10 $ex_des] || [get_property CONFIG.ADC_OBS11 $ex_des] || [get_property CONFIG.ADC_OBS12 $ex_des] || [get_property CONFIG.ADC_OBS13 $ex_des])) ||
             	 ($i == 2 && ([get_property CONFIG.ADC_OBS20 $ex_des] || [get_property CONFIG.ADC_OBS21 $ex_des] || [get_property CONFIG.ADC_OBS22 $ex_des] || [get_property CONFIG.ADC_OBS23 $ex_des])) ||
                 ($i == 3 && ([get_property CONFIG.ADC_OBS30 $ex_des] || [get_property CONFIG.ADC_OBS31 $ex_des] || [get_property CONFIG.ADC_OBS32 $ex_des] || [get_property CONFIG.ADC_OBS33 $ex_des]))} {
               connect_bd_net [get_bd_pins clk_wiz_adc${adc_mmcm_no}/clk_out1] [get_bd_pins ex_design/${ipName}/m${i}_axis_obs_aclk]
             }
           }
           connect_bd_net [get_bd_pins ex_design/${ipName}/m${i}_axis_aresetn] [get_bd_pins clk_wiz_adc${adc_mmcm_no}/locked]
           create_bd_port -dir O -type clk m${i}_axis_aclk
           connect_bd_net [get_bd_ports m${i}_axis_aclk] [get_bd_pins clk_wiz_adc${adc_mmcm_no}/clk_out1]
           set adc_mmcm_no [expr {$adc_mmcm_no + 1}]
         }
       }
     }
     
     set adc_mmcm_no_1 0
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_adc"} {
         set i [string index $pin [expr $len+9]]
         if {[get_property CONFIG.ADC${i}_Multi_Tile_Sync $ex_des]} {
           if {[get_property CONFIG.ADC${i}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
             connect_bd_net [get_bd_pins clk_wiz_adc0/clk_out2] [get_bd_pins ex_design/adc_sink_i/s${i}_div2_axis_clock]
           } else {
             connect_bd_net [get_bd_pins clk_wiz_adc0/clk_out1] [get_bd_pins ex_design/adc_sink_i/s${i}_div2_axis_clock]
           }
           if {$i == 0} {
             set adc_mmcm_no_1 [expr {$adc_mmcm_no_1 + 1}]
           }
         } else {
           if {[get_property CONFIG.ADC${i}_Fabric_Freq $ex_des] > 516 && $slow_part == 1} {
             connect_bd_net [get_bd_pins clk_wiz_adc${adc_mmcm_no_1}/clk_out2] [get_bd_pins ex_design/adc_sink_i/s${i}_div2_axis_clock]
           } else {
             connect_bd_net [get_bd_pins clk_wiz_adc${adc_mmcm_no_1}/clk_out1] [get_bd_pins ex_design/adc_sink_i/s${i}_div2_axis_clock]
           }
           set adc_mmcm_no_1 [expr {$adc_mmcm_no_1 + 1}]
         }
       }
     }
     
     # Connect up the ADC AXIS ports when multi-tile sync is enabled
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+5] [expr $len+13]]
       if {$sub_str == "axis_aclk" && [string index $pin [expr $len+2]] == "m"} {
         set adc_no [string index $pin [expr $len+3]]
         if {[get_property CONFIG.ADC${adc_no}_Multi_Tile_Sync $ex_des] && $adc_no != 0} {
           # Only ADC clock 0 is present in multi-tile sync mode
             connect_bd_net [get_bd_pins ex_design/${ipName}/m0_axis_aclk] [get_bd_pins ex_design/${ipName}/m${adc_no}_axis_aclk]
             if {$generation == 3} {
               if {($adc_no == 0 && ([get_property CONFIG.ADC_TDD_RTS00 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS01 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS02 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS03 $ex_des] == 2)) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_TDD_RTS10 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS11 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS12 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS13 $ex_des] == 2)) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_TDD_RTS20 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS21 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS22 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS23 $ex_des] == 2)) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_TDD_RTS30 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS31 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS32 $ex_des] == 2 || [get_property CONFIG.ADC_TDD_RTS33 $ex_des] == 2)) ||
                 ($adc_no == 0 && ([get_property CONFIG.ADC_OBS00 $ex_des] || [get_property CONFIG.ADC_OBS01 $ex_des] || [get_property CONFIG.ADC_OBS02 $ex_des] || [get_property CONFIG.ADC_OBS03 $ex_des])) ||
             	 ($adc_no == 1 && ([get_property CONFIG.ADC_OBS10 $ex_des] || [get_property CONFIG.ADC_OBS11 $ex_des] || [get_property CONFIG.ADC_OBS12 $ex_des] || [get_property CONFIG.ADC_OBS13 $ex_des])) ||
             	 ($adc_no == 2 && ([get_property CONFIG.ADC_OBS20 $ex_des] || [get_property CONFIG.ADC_OBS21 $ex_des] || [get_property CONFIG.ADC_OBS22 $ex_des] || [get_property CONFIG.ADC_OBS23 $ex_des])) ||
                 ($adc_no == 3 && ([get_property CONFIG.ADC_OBS30 $ex_des] || [get_property CONFIG.ADC_OBS31 $ex_des] || [get_property CONFIG.ADC_OBS32 $ex_des] || [get_property CONFIG.ADC_OBS33 $ex_des]))} {
                 connect_bd_net [get_bd_pins ex_design/${ipName}/m0_axis_aclk] [get_bd_pins ex_design/${ipName}/m${adc_no}_axis_obs_aclk]
               }
             }
             connect_bd_net [get_bd_pins ex_design/${ipName}/m${adc_no}_axis_aresetn] [get_bd_pins clk_wiz_adc0/locked]
         }
       }
     }
     
     # Connect the RF analyzer components up via the smartconnect
     set no_of_existing_master 0
     if {$has_adc == 1 && $has_dac == 1} {
       set no_of_existing_master 3
       set sc_connect_no 3
     } elseif {$has_adc == 1 && $has_dac == 0} {
       set no_of_existing_master 2
       set sc_connect_no 2
     } elseif {$has_adc == 0 && $has_dac == 1} {
       set no_of_existing_master 2
       set sc_connect_no 2
     } else {
       set no_of_existing_master 1
       set sc_connect_no 1
     }
     if {$adc_tdd_mode == 1 || $dac_tdd_mode == 1} {
       set no_of_existing_master [expr {$no_of_existing_master + 1}]
       set sc_connect_no [expr {$sc_connect_no + 1}]
     }
   
     reset_run impl_1 -prev_step
     set no_of_masters [expr {1+$no_of_existing_master+$no_of_mmcms}]
     set_property -dict [list CONFIG.NUM_SI 2 CONFIG.NUM_MI $no_of_masters] [get_bd_cells ex_design/smartconnect_0]
     #set sc_connect_no 0
     set mmcm_no 0
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_dac"} {
         set i [string index $pin [expr $len+9]]
         if {$i == 0 || ![get_property CONFIG.DAC${i}_Multi_Tile_Sync $ex_des]} {
           if {$sc_connect_no < 10} {
             connect_bd_intf_net -boundary_type upper [get_bd_intf_pins clk_wiz_dac${mmcm_no}/s_axi_lite] [get_bd_intf_pins ex_design/smartconnect_0/M0${sc_connect_no}_AXI]
           } else {
             connect_bd_intf_net -boundary_type upper [get_bd_intf_pins clk_wiz_dac${mmcm_no}/s_axi_lite] [get_bd_intf_pins ex_design/smartconnect_0/M${sc_connect_no}_AXI]
           }
           connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins clk_wiz_dac${mmcm_no}/s_axi_aclk]
           connect_bd_net [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/interconnect_aresetn] [get_bd_pins clk_wiz_dac${mmcm_no}/s_axi_aresetn]
           set sc_connect_no [expr {$sc_connect_no + 1}]
           set mmcm_no [expr {$mmcm_no + 1}]
         }
       }
     }
     set mmcm_no 0
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_adc"} {
         set i [string index $pin [expr $len+9]]
         if {$i == 0 || ![get_property CONFIG.ADC${i}_Multi_Tile_Sync $ex_des]} {
           if {$sc_connect_no < 10} {
             connect_bd_intf_net -boundary_type upper [get_bd_intf_pins clk_wiz_adc${mmcm_no}/s_axi_lite] [get_bd_intf_pins ex_design/smartconnect_0/M0${sc_connect_no}_AXI]
           } else {
             connect_bd_intf_net -boundary_type upper [get_bd_intf_pins clk_wiz_adc${mmcm_no}/s_axi_lite] [get_bd_intf_pins ex_design/smartconnect_0/M${sc_connect_no}_AXI]
           }
           connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins clk_wiz_adc${mmcm_no}/s_axi_aclk]
           connect_bd_net [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/interconnect_aresetn] [get_bd_pins clk_wiz_adc${mmcm_no}/s_axi_aresetn]
           set sc_connect_no [expr {$sc_connect_no + 1}]
           set mmcm_no [expr {$mmcm_no + 1}]
         }
       }
     }
     connect_bd_intf_net [get_bd_intf_pins jtag_axi_0/M_AXI] -boundary_type upper [get_bd_intf_pins ex_design/smartconnect_0/S00_AXI]
     connect_bd_intf_net [get_bd_intf_pins microblaze_0/M_AXI_DP] -boundary_type upper [get_bd_intf_pins ex_design/smartconnect_0/S01_AXI]
     delete_bd_objs [get_bd_intf_ports s_axi]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins jtag_axi_0/aclk]
     startgroup
     set_property -dict [list CONFIG.C_S_AXI_ADDR_WIDTH {5} CONFIG.C_USE_UART {1} CONFIG.C_DBG_REG_ACCESS {1}] [get_bd_cells mdm_1]
     endgroup
     if {$sc_connect_no < 10} {
       connect_bd_intf_net [get_bd_intf_pins mdm_1/S_AXI] [get_bd_intf_pins ex_design/smartconnect_0/M0${sc_connect_no}_AXI]
     } else {
       connect_bd_intf_net [get_bd_intf_pins mdm_1/S_AXI] [get_bd_intf_pins ex_design/smartconnect_0/M${sc_connect_no}_AXI]
     }
     connect_bd_net [get_bd_pins rst_s_axi_aclk_${axi_freq_round}M/peripheral_aresetn] [get_bd_pins mdm_1/S_AXI_ARESETN]
     connect_bd_net [get_bd_ports s_axi_aclk] [get_bd_pins mdm_1/S_AXI_ACLK]
     
     set first_mmcm 1
     if {$dac_mmcm_no != 0} {
       for {set i 0} {$i < $dac_mmcm_no} {incr i} {
         if {$first_mmcm == 1} {
           group_bd_cells clocking_block [get_bd_cells clk_wiz_dac${i}]
           set first_mmcm 0
         } else {
           move_bd_cells clocking_block [get_bd_cells clk_wiz_dac${i}]
         }
       }
     }
     if {$adc_mmcm_no != 0} {
       for {set i 0} {$i < $adc_mmcm_no} {incr i} {
         if {$first_mmcm == 1} {
           group_bd_cells clocking_block [get_bd_cells clk_wiz_adc${i}]
           set first_mmcm 0
         } else {
           move_bd_cells clocking_block [get_bd_cells clk_wiz_adc${i}]
         }
       }
     }
     
#     if {$has_dac == 1} {
#       set old_i 4
#       set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ex_design/dac_source_i]]
#       set len [string length "ex_design/dac_source_i"]
#       set if_string ""
#       foreach interface $if_list {
#         if {[string index $interface [expr $len+2]] == "s" && [string length $interface] == [expr $len+5]} {
#           set i [string index $interface [expr $len+3]]
#           set j [string index $interface [expr $len+4]]
#           if {$i != $old_i && $old_i != 4 && ![get_property CONFIG.DAC${i}_Multi_Tile_Sync $ex_des]} {
#             if {[get_property CONFIG.DAC${old_i}_Multi_Tile_Sync $ex_des]} {
#               set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports s0_axis_aclk]
#             } else {
#               set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports s${old_i}_axis_aclk]
#             }
#             set if_string ""
#           }
#           if {$if_string != ""} {
#             set if_string ${if_string}:s${i}${j}_0
#           } else {
#             set if_string s${i}${j}_0
#           }
#           set old_i $i;
#         }
#       }
#       if {[get_property CONFIG.DAC${i}_Multi_Tile_Sync $ex_des]} {
#         set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports s0_axis_aclk]
#       } else {
#         set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports s${i}_axis_aclk]
#       }
#     }
     
	 if {$has_dac == 1} {
	   array set clock_busifs {}
	   set if_list [get_bd_intf_pins -of_objects [get_bd_cells ex_design/dac_source_i]]
	   set len [string length "ex_design/dac_source_i"]
	   foreach interface $if_list {
	     if {[string index $interface [expr $len+2]] == "s" && [string length $interface] == [expr $len+5]} {
	       set i [string index $interface [expr $len+3]]
	       set j [string index $interface [expr $len+4]]
	       if {[get_property CONFIG.DAC${i}_Multi_Tile_Sync $ex_des]} {
	         set clock_port "s0_axis_aclk"
	       } else {
	         set clock_port "s${i}_axis_aclk"
	       }
	       if {[info exists clock_busifs($clock_port)]} {
	         lappend clock_busifs($clock_port) "s${i}${j}_0"
	       } else {
	         set clock_busifs($clock_port) [list "s${i}${j}_0"]
	       }
	     }
	   }
	   foreach clock_port [array names clock_busifs] {
	     set if_string [join $clock_busifs($clock_port) ":"]
	     set_property CONFIG.ASSOCIATED_BUSIF $if_string [get_bd_ports $clock_port]
	   }
	 }

#     if {$has_adc == 1} {
#       set old_i 4
#       set if_list  [get_bd_intf_pins -of_objects  [get_bd_cells ex_design/adc_sink_i]]
#       set len [string length "ex_design/adc_sink_i"]
#       set if_string ""
#       foreach interface $if_list {
#         if {[string index $interface [expr $len+2]] == "m" && [string length $interface] == [expr $len+5]} {
#           set i [string index $interface [expr $len+3]]
#           set j [string index $interface [expr $len+4]]
#           if {$i != $old_i && $old_i != 4 && ![get_property CONFIG.ADC${i}_Multi_Tile_Sync $ex_des]} {
#             if {[get_property CONFIG.ADC${old_i}_Multi_Tile_Sync $ex_des]} {
#               set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports m0_axis_aclk]
#             } else {
#               set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports m${old_i}_axis_aclk]
#             }
#             set if_string ""
#           }
#           if {$if_string != ""} {
#             set if_string ${if_string}:m${i}${j}_0
#           } else {
#             set if_string m${i}${j}_0
#           }
#           set old_i $i;
#         }
#       }
#       if {[get_property CONFIG.ADC${i}_Multi_Tile_Sync $ex_des]} {
#         set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports m0_axis_aclk]
#       } else {
#         set_property CONFIG.ASSOCIATED_BUSIF ${if_string} [get_bd_ports m${i}_axis_aclk]
#       }
#     }

	 if {$has_adc == 1} {
	   array set clock_busifs {}
	   set if_list [get_bd_intf_pins -of_objects [get_bd_cells ex_design/adc_sink_i]]
	   set len [string length "ex_design/adc_sink_i"]
	     
	   foreach interface $if_list {
	     if {[string index $interface [expr $len+2]] == "m" && [string length $interface] == [expr $len+5]} {
	       set i [string index $interface [expr $len+3]]
	       set j [string index $interface [expr $len+4]]
	       if {[get_property CONFIG.ADC${i}_Multi_Tile_Sync $ex_des]} {
	         set clock_port "m0_axis_aclk"
	       } else {
	         set clock_port "m${i}_axis_aclk"
	       }
	       if {[info exists clock_busifs($clock_port)]} {
	         lappend clock_busifs($clock_port) "m${i}${j}_0"
	       } else {
	         set clock_busifs($clock_port) [list "m${i}${j}_0"]
	       }
	     }
	   }
	   foreach clock_port [array names clock_busifs] {
	     set if_string [join $clock_busifs($clock_port) ":"]
	     set_property CONFIG.ASSOCIATED_BUSIF $if_string [get_bd_ports $clock_port]
	   }
	 }
   }
     
   regenerate_bd_layout    
   update_compile_order -fileset sources_1
   if {$rf_analyzer == 0} {
     
     if {$has_adc == 1} {
       assign_bd_address -offset 0x44C00000 -range 0x80000 [get_bd_addr_segs {adc_sink_i/s_axi/reg0 }]
     }
     if {$has_dac == 1} {
       assign_bd_address -offset 0x44B00000 -range 0x80000 [get_bd_addr_segs {dac_source_i/s_axi/reg0 }]
     }
     
     assign_bd_address -offset 0x44A00000 -range 0x40000 [get_bd_addr_segs ${ipName}/s_axi/Reg]

   } else {
   	   
   	# Set RF analyzer component addresses to fixed locations
   	# Workaround for CR-1036458
   	create_bd_addr_seg -range 0x00080000 -offset 0x00000000 [get_bd_addr_spaces microblaze_0/Data] [get_bd_addr_segs microblaze_0_local_memory/dlmb_bram_if_cntlr/SLMB/Mem] SEG_dlmb_bram_if_cntlr_Mem
    create_bd_addr_seg -range 0x00080000 -offset 0x00000000 [get_bd_addr_spaces microblaze_0/Instruction] [get_bd_addr_segs microblaze_0_local_memory/ilmb_bram_if_cntlr/SLMB/Mem] SEG_ilmb_bram_if_cntlr_Mem
    # End
    
     if {$has_adc == 1} {
       assign_bd_address -offset 0xE0000000 -range 0x100000 [get_bd_addr_segs {ex_design/adc_sink_i/s_axi/reg0 }]
     }
     if {$has_dac == 1} {
       assign_bd_address -offset 0xC0000000 -range 0x100000 [get_bd_addr_segs {ex_design/dac_source_i/s_axi/reg0 }]
     }
     
     assign_bd_address -offset 0x44B00000 -range 0x40000 [get_bd_addr_segs ex_design/${ipName}/s_axi/Reg]
     
     set mmcm_no 0
     set len [string length ex_design/${ipName}]
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_dac"} {
         set i [string index $pin [expr $len+9]]
         if {$i == 0 || ![get_property CONFIG.DAC${i}_Multi_Tile_Sync $ex_des]} {
           set mmcm_addr [expr {1153433600 + ($i * 65536)}]
           assign_bd_address -offset $mmcm_addr -range 0x10000 [get_bd_addr_segs clocking_block/clk_wiz_dac${mmcm_no}/s_axi_lite/Reg]
           set mmcm_no [expr {$mmcm_no + 1}]
         }
       }
     }
     set mmcm_no 0
     foreach pin $pin_list {
       set sub_str [string range $pin [expr $len+2] [expr $len+8]]
       if {$sub_str == "clk_adc"} {
         set i [string index $pin [expr $len+9]]
         if {$i == 0 || ![get_property CONFIG.ADC${i}_Multi_Tile_Sync $ex_des]} {
           set mmcm_addr [expr {1153695744 + ($i * 65536)}]
           assign_bd_address -offset $mmcm_addr -range 0x10000 [get_bd_addr_segs clocking_block/clk_wiz_adc${mmcm_no}/s_axi_lite/Reg]
           set mmcm_no [expr {$mmcm_no + 1}]
         }
       }
     }
     
     if {$adc_tdd_mode == 1 || $dac_tdd_mode == 1} {
       assign_bd_address -offset 0x44D00000 -range 0x10000 [get_bd_addr_segs {ex_design/tdd_module_i/s_axi/reg0 }]
     }
     
     assign_bd_address -offset 0x41400000 -range 0x1000 [get_bd_addr_segs {mdm_1/S_AXI/Reg }]
     
     file mkdir ./imports/data
     file copy -force [glob ./${ipName}_ex.*/sources_1/ip/${ipName}/data/startup.elf] ./imports/data/startup.elf
     
     add_files -fileset sim_1 -norecurse ./imports/data/startup.elf
     add_files -fileset sources_1 -norecurse ./imports/data/startup.elf
     set_property SCOPED_TO_REF rfdc_ex [get_files ./imports/data/startup.elf]
     set_property SCOPED_TO_CELLS { microblaze_0 } [get_files ./imports/data/startup.elf]
   }

   # Remove the auto copied version of the original IP generated
   export_ip_user_files -of_objects  [get_files [glob ./${ipName}_ex.*/sources_1/ip/${ipName}/${ipName}.xci]] -no_script -reset -force -quiet
   remove_files  [glob ./${ipName}_ex.*/sources_1/ip/${ipName}/${ipName}.xci]
   file delete -force [glob ./${ipName}_ex.*/sources_1/ip/${ipName}]
   
   set_property top ${ipName}_example_design [current_fileset]
   set_property top demo_tb [get_filesets sim_1]
   set_property sim.use_ip_compiled_libs 0 [current_project]

   write_bd_tcl ./rf_bd.tcl
}

puts "Running RF AMS example design extension script"
puts "Simulator set to [get_property target_simulator [get_projects]]"

rfams_svp_workaround;       # Write out Questa script
rfams_svp_workaround_ius;   # IUS workaround
#rfams_final_ip_sim_setup;
set prod_sim [get_property CONFIG.Production_Simulation [get_ips]]
set prod_multi_slr [get_property CONFIG.Production_Multi_SLR [get_ips]]
if {$prod_sim == 0} {
  if {$prod_multi_slr == "false"} {
    build_ipi_demo_design;
  } else {
    build_ipi_demo_design_9p;
  }
}

puts "Simulator set to [get_property target_simulator [get_projects]]"
set_property -name {questa.elaborate.vopt.more_options} -value {-inlineFactor=0} -objects [get_filesets sim_1]
