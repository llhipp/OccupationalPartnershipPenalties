/*
Dating Study 1 (Microcensus)
Master file 

*/
version 16 

clear all
set more off
est clear
*-- Install packages if needed 

/*
*ssc install iscogen
ssc install grstyle, replace
ssc install palettes, replace
ssc install colrspace, replace
ssc install combomarginsplot, replace
ssc install estout, replace
ssc install asdoc
net install grc1leg,from( http://www.stata.com/users/vwiggins/) */

log using "../output/study1.smcl", replace
*-- Global graph settings 
set scheme s1mono
grstyle init
grstyle set plain
grstyle color background white

 do 01_cr_data.do // Raw datasets not supplied 
 do 02_cr_occtype.do 
do 03_reg.do 
do 04_figure1.do 
do 05_sensitivity.do 
log close