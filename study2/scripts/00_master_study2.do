/*
Dating Study 2 (Dating App)
Master file 

*/

version 17
clear all
set more off


*** data preparation
do "01_data_recode".do

*** run models and store coefficents (for table and margins for figure)
*** Appendix Tables A2.1-2.3
do "02_an_01_model".do

*** Figure 2
do "02_an_02_figure".do


exit