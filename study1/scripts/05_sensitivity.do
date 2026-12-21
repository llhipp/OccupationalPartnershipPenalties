/*
Dating Study 1 (Microcensus)
Sensitivity 
*/
********************************************************************************

*----------------------- 1. Ever partnered (relationship_all)----------------------------
use "../data/derived/micro_comb_all.dta", clear 
* use DV: relationship_all: Widowed and divorced = 1 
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
*** 1. pooled, including couples with same occupation
logit relationship_all ib4.iv i.female i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus ///
	[pw=weight]

est store m1
 
*** 2. pooled, excluding couples with same occupation
logit relationship_all ib4.iv i.female i.agegr2 i.edugr2 i.east i.townsize i.year  i.bcohort i.empstatus ///
	[pw=weight] if same_kldb == 0

est store m2

*** 3. gender separated, including couples with same occupation
forvalues num = 0/1 {
	logit relationship_all ib4.iv##i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus [pw=weight] ///
		if female == `num'
		
est store m3`num' // gender interaction
	}	


*** 4. cohort
logit relationship_all ib4.iv##i.bcohort i.female i.agegr2 i.edugr2 i.east i.townsize i.year i.empstatus ///
	[pw=weight]

est store cohort	

*** 5. gender separated, by age including couples with same occupation

forvalues num = 0/1 {

	logit relationship_all ib4.iv##i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus [pw=weight] ///
		if female == `num', or
	  
	est store f2`num'
}

*** 6. gender separated, by age
forvalues num = 0/1 {

	logit relationship_all ib4.iv##i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus [pw=weight] ///
		if female == `num'
	
	est store age`num'
}

*** 7. gender separated, by educ
forvalues num = 0/1 {

	logit relationship_all ib4.iv##i.edugr2 i.agegr2 i.east i.townsize i.year i.bcohort i.empstatus [pw=weight] ///
		if female == `num'
	
	est store educ`num'
}

*** SAME SEX COUPLES (excluding widowed and divorced)
use "../data/derived/micro_inclsamesex.dta", clear 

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

logit relationship_excl ib4.iv i.female i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus ///
	[pw=weight]

est store f1samsex

**************
** REGTABLE A1.3 **
************** 									
* Code above has to be run in order to get the estimates
lab def iv 1 "< 25" 2 "25-49" 3 "50-74" 4 "> 75", replace
lab val iv iv

lab def year 2012 "2012" 2013 "2013" 2014 "2014" 2015 "2015" ///
			 2016 "2016" 2017 "2017" 2018 "2018"
lab val year year

esttab m1 m31 m30 f1samsex  ///
	using "../output/a1_3.rtf" ///
	, replace label modelwidth(8) varwidth(22) eqlabel(none) ///
	nogaps compress onecell nonumber nodepvar b(2) ci(2) nobaselevels ///
	title("Sensitivity Analysis: Ever partnered (Widowed and divorced = 1)") ///
	interaction(" x ") ///
	order(*.iv *.female *.agegr2 *.bcohort *.iv#*.agegr2) ///
	mtitle("\b All (incl. widowed & divorced)" "\b Women (incl. widowed & divorced) " "\b Men (incl. widowed & divorced)" "\b All (incl. same-sex couples)") ///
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
	substitute("\deflang1033\plain\fs24" ) // change to landscape 
	
*--------------------- 2. Categorical, multinomial -----------------------------
use "../data/derived/micro_comb_all.dta", clear 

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

gen categorical = 0 if EF33 == -5 
replace categorical = 1 if inrange(EF33, 1,2) | inlist(EF49, 2, 5) 
replace categorical = 2 if inlist(EF49, 3,6 ) // widowed
replace categorical = 3 if inlist(EF49, 4, 7) // divorced

lab var categorical "Rel. status (categorical)"
lab def categorical 0 "No partner in same HH" ///
					1 "Partnered" ///
					2 "Widowed" ///
					3 "Divorced" , replace
lab val categorical categorical 

*** 1. pooled, including couples with same occupation
mlogit categorical ib4.iv i.female i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus ///
	[pw=weight], baseoutcome(0)

est store m1pooledincsame
 
**************
** REGTABLE A1.4 **
************** 		
lab def year 2012 "2012" 2013 "2013" 2014 "2014" 2015 "2015" ///
			 2016 "2016" 2017 "2017" 2018 "2018"
lab val year year
						
esttab m1pooledincsame ///
	using "../output/a1_4.rtf" ///
	, replace label modelwidth(8) varwidth(20) ///
	nogaps onecell nonumber nodepvar b(2) ci(2) nobaselevels ///
	noomitted unstack collab(none) mlabels(none)  nonote ///
	title ("Multinomial logistic regression (base outcome: No partner in same household)") ///
	eqlabels("Partnered" "Widowed" "Divorced" ) /// 
	order(*.iv *.female *.bcohort *.agegr2  *.edugr2 *) ///
	refcat(1.iv "{\b % same gender in occupation} \n (ref. gender typical >75)" ///
			1.female "{\b Gender} (ref. men)" ///
			2.agegr2 "{\b Age} (ref. 28-46)" ///
			2.edugr2 "{\b Education} (ref. non-tertiary)" ///
			2.east "{\b Place of residence} (ref. West Germany)" ///
			2.townsize "{\b Town size} (ref. < 20,000 inhabitants)" ///
			2020.year "{\b Year} (ref. 2019)" ///
			1.bcohort "{\b Birth cohort} (ref. 1975 or earlier)" ///
			2.empstatus "{\b Employment status} (ref. employed)" ///
			, nolabel) /// 
			addnote("N = 756,970" "95% confidence intervals in brackets" "\i * p < 0.05, ** p < 0.01, *** p < 0.001") ///
	substitute("\deflang1033\plain\fs24" "\deflang1033\plain\fs24 \landscape \paperw15840\paperh12240\margl720\margr720\margt720\margb720") // change to landscape 
	
**************
** REGTABLE A1.5 **
************** 		
use "../data/derived/micro_comb_all.dta", clear 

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

lab def year 2012 "2012" 2013 "2013" 2014 "2014" 2015 "2015" ///
			 2016 "2016" 2017 "2017" 2018 "2018"
lab val year year

gen bcohort_sens = 0 
replace bcohort_sens = 1 if ybirth > 1966
lab var bcohort_sens "Birth cohort"
lab def bcohort_sens 0 "Born 1966 or earlier" 1 "Born after 1966", replace
lab val bcohort_sens bcohort_sens

*** 1. pooled, including couples with same occupation
* excluding widowed and divorced
logit relationship_excl ib4.iv##bcohort i.female i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort i.empstatus ///
	[pw=weight]

est store bcohort1 
	
logit relationship_excl ib4.iv##i.bcohort_sens i.female i.agegr2 i.edugr2 i.east i.townsize i.year i.bcohort_sens i.empstatus ///
	[pw=weight]

est store bcohort2 	
	
esttab bcohort1 bcohort2 ///
	using "../output/a1_5.rtf" ///
	, replace label modelwidth(15) varwidth(26) eqlabel(none) ///
	nogaps compress onecell nonumber nodepvar b(2) ci(2) nobaselevels ///
	title("Sensitivity Analysis: Alternative coding of birth cohorts") ///
	interaction(" x ") ///
	order(*.iv *.female *.agegr2 *.bcohort *bcohort_sens *) ///
	mtitle("\b Original Coding" "\b Alternative coding") ///
	refcat(1.iv "{\b % same gender in occupation} \n (ref. gender typical >75)" ///
			1.female "{\b Gender} (ref. men)" ///
			1.iv#1.female "\b % same x Gender" ///
			1.bcohort "{\b Birth cohort} (ref. 1975 or earlier)" ///
			1.bcohort_sens "{\b Birth cohort} (ref. 1965 or earlier)" ///
			2.agegr2 "{\b Age} (ref. 28-46)" ///
			1.iv#2.agegr2 "\b % same x Age" ///
			2.edugr2 "{\b Education} (ref. non-tertiary)" ///
			1.iv#2.edugr2 "\b % same x Education" ///
			2.east "{\b Place of residence} (ref. West Germany)" ///
			2.townsize "{\b Town size} (ref. < 20,000 inhabitants)" ///
			2020.year "{\b Year} (ref. 2019)" ///
			2.empstatus "{\b Employment status} (ref. employed)" ///
			, nolabel) ///
	substitute("\deflang1033\plain\fs24" "\deflang1033\plain\fs24 \landscape \paperw15840\paperh12240\margl720\margr720\margt720\margb720") // change to landscape 

// *-------------------------------------------------------------------------------	
