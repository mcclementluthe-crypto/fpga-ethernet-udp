set parent [get_property parent.project_path [current_project] -quiet]
set current_prj_path [file dirname $parent]
set ::env(JFM_PATH_9Series) $current_prj_path
set run_tcl_path [file join $::env(JFM_PATH_9Series) "ip_patch" "run.tcl"]
source $run_tcl_path
set prj_path [get_prj_path]
open_project $prj_path
pre_synthesis_patch 
close_project
