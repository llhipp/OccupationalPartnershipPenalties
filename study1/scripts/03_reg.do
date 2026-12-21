/*
Dating Study 1 (Microcensus)
Regression Analyses

*/
* use relationship_excl as DV here (exclude widowed and divorced)

********************************************************************************
* Load data
use "../data/derived/micro_comb_all.dta", clear 

*select whether you want to run regression analyses below with overall gender 
* (a)typicality of occupation or by cohort-specific gender 
//choose 1 for cohort specific gender typicality 
//choose 0 for overall gender typicality

local cohort = 1

keep if EF44 >= 28 & EF44 <= 65	// drop if outside age range

if `cohort' == 0 {
	gen iv = gtyp_kldb
	global iv = "kldb"

}

if `cohort' == 1 {
	gen iv = gtyp_kldb_cohort
	global iv = "kldb`iv'_cohort"
}

lab var iv "gender typicality of occupation"
lab def iv_lab 1 "   < 25" ///
				 2 "25-49" ///
				 3 "50-74" ///
				 4 "> 75   ", replace                       
lab val iv iv_lab

// Analyses
********************************************************************************
*** 1. pooled, including couples with same occupation -> Graph & Table 
preserve
logit relationship_excl ib4.iv i.female i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus ///
	[pw=weight]

est store m1 // f1pooledincsame
local pvalue = r(table)[4,1] // < 25
local p2 = `pvalue'/2

estpost margins i.iv

matrix margins_1 = e(b)[1, 1], e(b)[1, 4], e(N), 1, . , `pvalue', `p2', . 
********************************************************************************
*** 2. pooled, excluding couples with same occupation -> Graph & Table 
logit relationship_excl ib4.iv i.female i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus ///
	[pw=weight] if same_kldb == 0

est store m2 // f1pooledexcsame
local pvalue = r(table)[4,1] // ref. < 25
local p2 = `pvalue'/2

estpost margins i.iv

matrix margins_2 = e(b)[1, 1], e(b)[1, 4], e(N), 2, .,  `pvalue', `p2', . 
********************************************************************************
*** 3. By Gender, including couples with same occupation -> Graph 
forvalues num = 0/1 {
	
* Store N and p P- Value
	logit relationship_excl ib4.iv##i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus [pw=weight] ///
		if female == `num'
		
est store m3`num' // gender interaction

	local N`num' = e(N)	
	local pvalue`num' = r(table)[4,1] // <25%
	local p2`num' = `pvalue`num''/2
	
		}	

* Store	Coefficient 
logit relationship_excl ib4.iv##i.female i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus ///
	[pw=weight]

estpost margins female, at(iv=(1 4)) 

matrix margins_3_m = e(b)[1, 1], e(b)[1, 3], `N0', 3, 0 , `pvalue'0, `p2'0, .
matrix margins_3_f = e(b)[1, 2], e(b)[1, 4], `N1', 3, 1,  `pvalue'1, `p2'1, . 
********************************************************************************
* 4. By birth cohort -> Graph 
forvalues num = 0/1 {
	logit relationship_excl ib4.iv##i.female i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus ///
	[pw=weight]  if bcohort == `num' 
	
	local N`num' = e(N)
	local pvalue`num' = r(table)[4,1] // <25%
	local p2`num' = `pvalue`num''/2
	
	}	

logit relationship_excl ib4.iv##i.bcohort i.female i.agegr2 i.edugr2 i.east i.townsize i.year i.empstatus ///
	[pw=weight]

est store cohort	

estpost margins bcohort, at(iv=(1 4)) 

matrix margins_5_old = e(b)[1, 1], e(b)[1, 3], `N0', 9, . , `pvalue'0, `p2'0, 0 
matrix margins_5_young = e(b)[1, 2], e(b)[1, 4], `N1', 9, .,  `pvalue'1, `p2'1, 1 
********************************************************************************
* Append matrices from regressions 
matrix margins = margins_1 \ margins_2 \ /// Pooled
	margins_3_m \ margins_3_f \  /// Gender
	margins_5_old \ margins_5_young /// Birth Cohort 
	
clear
svmat double margins

rename margins1 atyp
rename margins2 typ
rename margins3 obs
rename margins4 model
rename margins5 female
rename margins6 plevel
rename margins7 p2
rename margins8 bcohort 

tempfile f1
save `f1', replace
restore
********************************************************************************
*** 5. By age (gender separated) -> Graph 
preserve
forvalues num = 0/1 {
	
	* Just to store N
	forvalues age = 1/2 {
		logit relationship_excl ib4.iv i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus ///
			[pw=weight] if female == `num' & agegr2 == `age'
					
		local N`num'`age' = e(N) 
		
		local pvalue`num'`age' = r(table)[4,1] // <25%
		local p2`num'`age' = `pvalue`num'`age''/2
	}
	
	logit relationship_excl ib4.iv##i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus [pw=weight] ///
		if female == `num'
	  
	est store age`num'
	estpost margins agegr2, at(iv=(1 4))

	matrix margins_age_young_`num' = e(b)[1, 1], e(b)[1, 3], `N`num'1', 5, `num', 1, ., `pvalue`num'1', `p2`num'1' 
	matrix margins_age_old_`num' = e(b)[1, 2], e(b)[1, 4], `N`num'2', 5, `num', 2, ., `pvalue`num'2', `p2`num'2' 
}

matrix margins_age = margins_age_young_0 \ margins_age_old_0 \ ///
  margins_age_young_1 \ margins_age_old_1

*** create data set from matrix
clear
svmat double margins_age

rename margins_age1 atyp
rename margins_age2 typ
rename margins_age3 obs
rename margins_age4 model
rename margins_age5 female
rename margins_age6 agegr
rename margins_age7 edugr
rename margins_age8 plevel
rename margins_age9 p2

tempfile f2
save `f2'
restore
********************************************************************************
*** 6. By education (gender-separated) -> Graph 
preserve
forvalues num = 0/1 {
	
		* Just to store N
	forvalues edu = 1/2 {
		logit relationship_excl ib4.iv i.agegr2  i.east i.townsize i.year i.bcohort i.empstatus [pw=weight] ///
			if female == `num' & edugr2 == `edu'
		
		local N`num'`edu' = e(N)
		local pvalue`num'`edu' = r(table)[4,1] // <25%
		local p2`num'`edu' = `pvalue`num'`edu''/2
	}
	
  
	logit relationship_excl ib4.iv##i.edugr2 i.agegr2 i.east i.townsize i.year i.bcohort i.empstatus [pw=weight] ///
		if female == `num'
	
	est store edu`num'
	estpost margins edugr2, at(iv=(1 4))
  
	matrix margins_edu_nonter_`num' = e(b)[1, 1], e(b)[1, 3], `N`num'1', 6, `num', ., 1, `pvalue`num'1', `p2`num'1' 
	matrix margins_edu_ter_`num' = e(b)[1, 2], e(b)[1, 4], `N`num'2', 6, `num', ., 2, `pvalue`num'2', `p2`num'2' 
}

matrix margins_edu = margins_edu_nonter_0 \ margins_edu_ter_0 \ ///
  margins_edu_nonter_1 \ margins_edu_ter_1

*** create data set from matrix
clear
svmat double margins_edu

rename margins_edu1 atyp
rename margins_edu2 typ
rename margins_edu3 obs
rename margins_edu4 model
rename margins_edu5 female
rename margins_edu6 agegr
rename margins_edu7 edugr
rename margins_edu8 plevel
rename margins_edu9 p2

tempfile f3
save `f3'
restore

**************************
** REGTABLE A1.2 & A1.3 **
************************** 									

lab def iv 1 "< 25" 2 "25-49" 3 "50-74" 4 "> 75", replace
lab val iv iv

lab def year 2012 "2012" 2013 "2013" 2014 "2014" 2015 "2015" ///
			 2016 "2016" 2017 "2017" 2018 "2018"
lab val year year

// Table A1.2a
esttab  m1 m2 m31 m30 cohort  ///
	using "../output/a1_2a.rtf" ///
, replace label modelwidth(8) varwidth(20) eqlabel(none) ///
	nogaps compress onecell nonumber nodepvar b(2) ci(2) nobaselevels ///
	interaction(" x ") ///
	order(*.iv *.female *.bcohort *.agegr2  *.iv#*.agegr2 *.edugr2 ) /// 	
	mtitle("\b All" "\b w/o same occupation" "\b Women" "\b Men"  "\b Cohort interaction" ///	
	 "\b Women" "\b Men" ) ///
	refcat(1.iv "{\b % same gender in occupation} \n (ref. gender typical >75)" ///
			1.female "{\b Gender} (ref. men)" ///
			1.iv#1.female "\b % same x Gender" ///
			2.agegr2 "{\b Age} (ref. 28-46)" ///
			1.iv#2.agegr2 "\b % same x Age" ///
			2.edugr2 "{\b Education} (ref. non-tertiary)" ///
			1.iv#2.edugr2 "\b % same x Education" ///
			2.east "{\b Place of residence} (ref. West Germany)" ///
			2.townsize "{\b Town size} (ref. < 20,000 inhabitants)" ///
			2020.year "{\b Year} (ref. 2019)" ///
			1.bcohort "{\b Birth cohort} (ref. 1975 or earlier)" ///
			2.empstatus "{\b Employment status} (ref. employed)" ///
			, nolabel) ///
	substitute("\deflang1033\plain\fs24" ) 
	
// Table A1.2b	
esttab age1 age0 edu1 edu0  ///
	using "../output/a1_2b.rtf" ///
, replace label modelwidth(8) varwidth(20) eqlabel(none) ///
	nogaps compress onecell nonumber nodepvar b(2) ci(2) nobaselevels ///
	interaction(" x ") ///
	order(*.iv  *.bcohort *.agegr2 *.iv#*.agegr2 *.edugr2) ///
	mtitle("\b Women (age interaction)" "\b Men (age interaction)" ///
		"\b Women (education interaction)" "\b Men (education interaction)") ///
	refcat(1.iv "{\b % same gender in occupation} \n (ref. gender typical >75)" ///
			2.agegr2 "{\b Age} (ref. 28-46)" ///
			1.iv#2.agegr2 "\b % same x Age" ///
			2.edugr2 "{\b Education} (ref. non-tertiary)" ///
			1.iv#2.edugr2 "\b % same x Education" ///
			2.east "{\b Place of residence} (ref. West Germany)" ///
			2.townsize "{\b Town size} (ref. < 20,000 inhabitants)" ///
			2020.year "{\b Year} (ref. 2019)" ///
			1.bcohort "{\b Birth cohort} (ref. 1975 or earlier)" ///
			2.empstatus "{\b Employment status} (ref. employed)" ///
			, nolabel) ///
	substitute("\deflang1033\plain\fs24" ) 
	
********************************************************************************
* label and save dataset
preserve
* Append all 3 Datasets
use `f1', clear
append using `f2'
append using `f3'

* Add variables required for figures
*atyp and typical to percent
replace atyp = atyp * 100
replace typ = typ * 100

*Add diff and perc. change
gen diff = string(abs(atyp - typ), "%9.2f") + "pp"
gen plusminus = "+" if (atyp - typ) >= 0
replace plusminus = "-" if (atyp - typ) < 0

gen pchange = string((abs((atyp - typ) / typ) * 100), "%9.2f") + "%"  

gen txt = plusminus + diff + " (" + plusminus + pchange + ")"
// replace txt = "{bf:" + txt + "}" if plevel < .05

gen color = "black"
replace color = "pink" if plevel < .05

*location of text
gen loc = (((typ-atyp)/2)+atyp) 

*sex
gen sex = 1 if female == 0
replace sex = 2 if female == 1

*labels 
lab def agegr ///
	1 "28-46 Years" 2 "47-65 Years", replace
lab val agegr agegr
lab def bcohort 0 "Born 1975 or earlier" 1 "Born after 1975"
lab val bcohort bcohort
lab def edugr ///
	1 "Non-tertiary" 2 "Tertiary", replace
lab val edugr edugr
lab def female ///
	0 "Men" 1 "Women", replace
lab val female female
lab def sex ///
	1 "Men" 2 "Women", replace
lab val sex sex
lab def model ///
	1 "Full sample" ///
	2 "Full sample, exl. same occ." ///
	3 "By gender" ///
	5 "By gender and age" ///
	6 "By gender and education" ///
	9 "Birth cohort" ///
	, replace
lab val model model

save "../data/figures.dta", replace 

restore	