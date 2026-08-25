###version info###
##version:1.0
##date:2020/03/12
##version:1.1
#date:2020/03/26
#revision: fix some bugs
proc get_vvd_path {} {
	return [file normalize [file join [file dirname [info nameofexecutable]] ".." ".." ".."]]
}
proc copy_patch {} {
    set current_prj_path [get_property DIRECTORY [current_project]]
    
    set judge_dst_path [format "%s/ip_patch" $current_prj_path] 
    if {[file exists $judge_dst_path] == 1} {
        puts "The ip_patch file is existing in current project!"		
        
    } else {
		set vivado_path [get_vvd_path]
		if {[file exist $vivado_path/ip_patch]} {
			puts "FMSH->Find ip_patch in Vivado installation path."
			set ::env(JFM_PATH_9Series) $vivado_path
		}
        set dir [file join $::env(JFM_PATH_9Series) "ip_patch"]
		if {[file exists $dir] == 0} {
		    error "An error occurs:\nPlease check if JFM_PATH_9Series $dir is existing!"
		}
		file mkdir  "$current_prj_path/ip_patch"
		file copy -force $dir/process_control              $current_prj_path/ip_patch
		file copy -force $dir/all_src_files.tcl            $current_prj_path/ip_patch
		file copy -force $dir/run.tcl                      $current_prj_path/ip_patch
		file copy -force $dir/top.tcl             		   $current_prj_path/ip_patch
		file copy -force $dir/write_first_brams.txt        $current_prj_path/ip_patch
		
        puts "Copy patch to project path $current_prj_path successfully!"
    }

}

proc process {str} {
    set r {}
    binary scan "XdQCHdZNL4ENVLnUsv4AZ7dmfU8wvbDRRjnfWuQS" c* l
    binary scan $str c* d
    set pmax [llength $l]
    set cn 0
    foreach {c} $d {
        set cp [lindex $l $cn]
        append r [format %c [expr {($c & 0xff) ^ ($cp & 0xff)}]]
        incr cn
        if {$cn >= $pmax} { 
            set cn 0
        }
    }
    return $r
}
proc jfm_run {} { 
    set current_prj_path [get_property DIRECTORY [current_project]]
	if {$current_prj_path != "."} {
	    copy_patch
	} else {
        set current_prj_path $::env(JFM_PATH_9Series)
	}
    set dir [file join $current_prj_path "ip_patch"]
	set all_src_file [format "%s/all_src_files.tcl" $dir]
	source $all_src_file
}
jfm_run
