inventory
attach 1
set debug true
set loglevel local 2
set loglevel remote 1
filelist PatchSurveyEM122.lst
set basedir /Users/josch/data
grid my_new_grid 320.0 2.5
interval start
commit 1 14
interval stop
set bbox current
interval start
get depth low output_linux_firstpass_depth.txt
get resolution output_linux_firstpass_res.txt
interval stop
