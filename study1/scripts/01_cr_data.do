/*
Dating Study 1 (Microcensus)
Create dataset: Merge microcensus years

*/
********************************************************************************
clear all

* 2020
tempfile mz2020
use "M:\group\DM_Daten\extern\5571\SUF MZ 2020\Daten\MZ 2020 (SUF).dta", clear
rename *, lower 
save `mz2020'

*---------------------
* Prepare 2021 data (lowercase)
*---------------------
tempfile mz2021
use "M:\group\DM_Daten\extern\5571\SUF MZ 2021\Daten\MZ 2021 (SUF).dta", clear
rename *, lower 
save `mz2021'

* Back to 2022 and append
use "M:\group\DM_Daten\extern\5571\SUF MZ 2022\Daten\MZ 2022 (SUF).dta", clear
gen year = 2022
gen edugr3 = .

append using `mz2020'
replace year = 2020 if mi(year)

append using `mz2021'
replace year = 2021 if mi(year)

clonevar EF1   = land
clonevar EF3   = awbnummerfremd  
clonevar EF4   = hhnummerfremd
clonevar EF27  = tl0001l
clonevar EF29  = tperwerbstyp
clonevar EF33  = tl0001p 
clonevar EF44  = tpalter_1
clonevar EF46  = tpgeschlecht
clonevar EF47  = ab0302p
clonevar EF49  = ab0500p
clonevar EF50  = tl0901p
clonevar EF56  = tl1001p
clonevar EF94  = ej1003p 
clonevar EF114 = eb0203p // KLDB 
clonevar EF517 = tb0003p 
clonevar EF661 = th0602p
clonevar EF563 = gemeindegroessenklasse
replace th0603p = th0601p if year == 2022 
clonevar EF710 = th0603p
clonevar EF951 = hr000qq

keep EF* year edugr3 

* 2019 
append using "M:\group\DM_Daten\extern\5571\SUF MZ 2019\daten\suf2019.dta"
replace year = 2019 if mi(year)

*1 "Primary and Secondary I" 2 "Secondary II+, Non-Tertiary" 3 "Tertiary"
recode EF517 (100 200 244 = 1) (300/454 = 2) (500/800 = 3) (999 = .)
replace edugr3 = EF517 if mi(edugr3)



* keep only variables that are used
keep year EF1 EF3 EF4 EF27 EF29 EF33 EF44 EF46 EF47 EF49 EF50 EF56 EF94 EF114 EF517 EF521 EF541 EF661 EF563 EF710 EF951 edugr3 

********************************************************************************
* negative values to missing
local list "EF1 EF3 EF4 EF27 EF29 EF44 EF46 EF47 EF49 EF50 EF56 EF94 EF114 EF521 EF517 EF541 EF563 EF710 EF951 edugr3"

foreach var of local list {
	replace `var' = . if `var' < 0
}

* missing values to stata missing
replace EF94 = . if EF94 == 9999
replace EF114 = . if EF114 == 9999
replace EF521 = . if EF521 == 9999
replace EF541 = . if EF541 == 9999

*recode  "no partner" in EF33 in 2021
replace EF33 = -5 if EF33 == 0 & year == 2021
replace EF33 = -5 if EF33 == 0 & year == 2022
replace EF33 = . if EF33 == -3

********************************************************************************
*** create and label vars 
********************
// same sex relationship
bysort year EF1 EF3 EF4 EF27 (EF710): ///
		gen same_sex = EF46[1] == EF46[2] & !mi(EF46) & inlist(EF710,1,2)
		
// Exclude widowed and divorced (main analyses)		
gen relationship_excl = 0 if EF33 == -5 
replace relationship_excl = 1 if inrange(EF33, 1, 2) | inlist(EF49, 2, 5)
replace relationship_excl = . if inlist(EF49, 3, 4, 6, 7)

// Widowed and divorced = 1 (sensitivity)
gen relationship_all = 0 if EF33 == -5
replace relationship_all = 1 if inrange(EF33, 1, 2) | inlist(EF49, 2, 3, 4, 5, 6,7 )

// sex
gen female = .
replace female = 0 if EF46 == 1
replace female = 1 if EF46 == 2
lab def female_l 1 "Women" 0 "Men"

lab val female female_l

// age
clonevar age = EF44

//agegr3 - Three age groups
recode age (0/27 = .) ///
		   (28/43 = 1 "28-43") ///
		   (44/59 = 2 "44-59") ///
		   (60/75 = 3 "60-75") ///
		   (76/95 = .) ///
		   , gen(agegr3)

//agegr2 - Two age groups
recode age (0/27 = .) ///
		   (28/46 = 1 "28-46") ///
		   (47/65 = 2 "47-65") ///
		   (66/95 = .) ///
		   , gen(agegr2)

lab var age "Age"
lab var agegr2 "Age"
lab var agegr3 "Age"

//age cohort
egen cohort = cut(EF47), at(1907, 1917, 1927, 1937, 1947, 1957, 1967, 1977, 1987, 1997, 2004)
lab def cohort_l  ///
				 1907 "1907-16" ///
				 1917 "1917-26" ///
				 1927 "1927-36" ///
				 1937 "1937-46" ///
				 1947 "1947-56" ///
				 1957 "1957-66" ///
				 1967 "1967-76" ///
				 1977 "1977-86" ///
				 1987 "1987-96" ///
				 1997 "1997-2003"
lab val cohort cohort_l

gen ybirth = year - age
lab var ybirth "Year of birth"

gen bcohort = (ybirth > 1975) if !missing(ybirth)
lab var bcohort "Birth cohort"
lab def bcohort 0 "Born 1975 or earlier" 1 "Born after 1975", replace
lab val bcohort bcohort

// employment
gen empl = EF29 == 1
lab var empl "Currently working"

* employment status (employed/self employed, unemployed, inactive/in education)
recode EF29 (1 = 1 "Employed") ///
			(2 = 2 "Unemployed") ///
			(3 4 = 3 "Inactive/in education"), ///
			gen(empstatus)
lab var empstatus "Employment status"			

*edugr3 - Three education groups
lab var edugr3 "Education"
lab def edu_lab	1 "Primary and Secondary I" ///
				2 "Secondary II+, Non-Tertiary" ///
				3 "Tertiary", replace

lab val edugr3 edu_lab

*edugr2 - Two education groups
recode edugr3 (1 2 = 1 "Non-Tertiary") ///
			  (3 = 2 "Tertiary") ///
			  , gen(edugr2)

//townsize
recode EF563 (1 2 6= 1) (3 4 7 = 2) (5 8 9 = 3), gen(townsize)
lab var townsize 
lab def townsize_lab 1 "Under 20,000" ///
				   2 "20,000-500,000" ///
				   3 "Over 500,000"
lab val townsize townsize_lab


// east
gen east = 1 if inlist(EF1, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10)
replace east = 2 if inlist(EF1, 12, 13, 14, 15, 16)
replace east = 3 if EF1 == 11

*Place of residence 
lab var east "Place of residence: East-/West-Germany"	
lab def east_lab 1 "West-Germany" ///
				2 "East-Germany"	///
				3 "Berlin"

lab val east east_lab

// weight
rename EF951 weight
lab var weight "Weighting factor quarterly (in 1000)"

* Save 
save "../data/derived/mikro_comb_prelim.dta", replace
