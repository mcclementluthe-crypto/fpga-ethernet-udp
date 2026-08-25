set ::env(JFM_PATH_9Series) [file join [pwd] "../.."]
set run_tcl_path [file join $::env(JFM_PATH_9Series) "ip_patch" "run.tcl"]
source $run_tcl_path
set prj_path [get_prj_path]
open_project $prj_path
close_project
implementation_place_post_patch 
