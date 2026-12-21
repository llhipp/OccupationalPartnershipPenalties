/*
Dating Study 1 (Microcensus)
Create gender ratio variables

*/

********************************************************************************
*** compute ratio of gender for occupations
********************************************************************************
use "../data/derived/mikro_comb_prelim.dta", clear
rename EF114 kldb  
replace kldb = EF94 if mi(kldb)

// without age groups
bysort kldb: egen sum_kldb = total(weight)
bysort kldb female: egen sum_kldb_sex = total(weight)

gen ratio_kldb = round((sum_kldb_sex / sum_kldb) * 100, 1) ///
    if !mi(kldb)

// with cohort groups
bysort kldb cohort:		egen sum_kldb_cohort = total(weight)
bysort kldb female cohort: 	egen sum_kldb_sex_cohort = total(weight) 
gen ratio_kldb_cohort = round((sum_kldb_sex_cohort / sum_kldb_cohort) * 100, 1) if !mi(kldb)

// percentil of gender ratio
gen ratio_kldb_gr = recode(ratio_kldb, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100)
gen ratio_kldb_cohort_gr = recode(ratio_kldb_cohort, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100)

// categorial: gender untypical occupation (for each age group)
gen gutyp_kldb     = 2 if !mi(ratio_kldb)
replace gutyp_kldb = 1 if ratio_kldb <= 25
replace gutyp_kldb = 3 if inrange(ratio_kldb, 75, 100)

gen gutyp_kldb_cohort     = 2 if !mi(ratio_kldb_cohort)
replace gutyp_kldb_cohort = 1 if ratio_kldb_cohort <= 25
replace gutyp_kldb_cohort = 3 if inrange(ratio_kldb_cohort, 75, 100)

capture: lab var gutyp_kldb "gender typicality of occupation (3 levels)"
capture: lab var gutyp_kldb_cohort "gender typicality of occupation (3 levels, by cohort)"
lab def gutyp_lab	2 "gender-balanced occupation (>25- <75%)" ///
						1 "gender-atypical occupation (<=25%)" ///
						3 "gender-typical (>=75%)", replace
lab val gutyp_kldb gutyp_kldb_cohort gutyp_lab

gen gtyp_kldb = 1 if inrange(ratio_kldb, 0, 25)
replace gtyp_kldb = 2 if inrange(ratio_kldb, 26, 49)
replace gtyp_kldb = 3 if inrange(ratio_kldb, 50, 74)
replace gtyp_kldb = 4 if inrange(ratio_kldb, 75, 100)

gen gtyp_kldb_cohort = 1 if inrange(ratio_kldb_cohort, 0, 25)
replace gtyp_kldb_cohort = 2 if inrange(ratio_kldb_cohort, 26, 49)
replace gtyp_kldb_cohort = 3 if inrange(ratio_kldb_cohort, 50, 74)
replace gtyp_kldb_cohort = 4 if inrange(ratio_kldb_cohort, 75, 100)
	
cap lab var gtyp_kldb "gender typicality of occupation (4 levels)"
cap lab var gtyp_kldb_cohort "Gender typicality of occupation (4 levels, by cohort)"
lab def gtyp_lab 1"<= 25" ///
					 2"25-49" ///
					 3"50-74" ///
					 4">= 75", replace                       
lab val gtyp_kldb gtyp_kldb_cohort gtyp_lab
		
// DV for partners with same occupation
bysort year EF1 EF3 EF4 EF27 (EF710): ///
	gen same_kldb = kldb[1] == kldb[2] & !mi(kldb) & inlist(EF710,1,2)

drop sum_*

* Keep/drop 
keep if inlist(EF710, 1, 2)	// only keep reference person and spouse/partner
drop if EF56 == 9 // Refused answer on Partner in HH var	

// save dataset 
*** drop same-sex couples
save "../data/derived/micro_inclsamesex.dta", replace

drop if same_sex == 1

// save dataset 
save "../data/derived/micro_comb_all.dta", replace