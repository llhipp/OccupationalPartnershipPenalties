/*
Dating Study 3 (Choice experiment)
Master file 

*/
version 17
set more off
clear all

*log using 	"../output/study3.smcl", replace

*do 00_prep_data_dating_norm.do // this file cannot be run because raw data cannot be shared; 

do "01_rec_dating.do" // recoding

do "02_analysis.do" // create graph and table

*log close