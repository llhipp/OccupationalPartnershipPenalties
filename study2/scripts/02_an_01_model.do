use "../data/data_recoded.dta", clear

*** run logit model and store coefficients and create/store margins
* additional sensitivity analyses with the following covariates: weekday, location, order

* Init
matrix drop _all

*overall effect
logit outcome ib1.gendertyp i.prof_cat,or  
local pvalue = r(table)[4,1]
local p2 = `pvalue'/2


estpost margins gendertyp
matrix margins_all = e(b)[1,1], e(b)[1,2], e(N), ., ., `pvalue', `p2'
			
// marginsplot

* by sex and attractivness

foreach female of numlist 0/1 {
	foreach attr of numlist 0/1 {
		
		disp in red " female = `female' & attr = `attr'"
		
		 logit outcome ib1.gendertyp if female == `female' & attr == `attr', or
		
		est store logit`female'`attr'
		
		local pvalue = r(table)[4,1]
		local p2 = `pvalue'/2
		
		estpost margins gendertyp
		
		matrix margins`female'`attr' = /// 
			e(b)[1,1], e(b)[1,2], e(N), `female', `attr', `pvalue', `p2'
	}
}

// Create matrix from results
matrix margins = margins_all \ margins00 \ margins01 \ margins10 \ margins11

* models for A2.3 
logit outcome ib1.female ib1.gendertyp i.attr 
est store a2

logit outcome ib1.female ib1.gendertyp i.attr i.female##b1.gendertyp##i.attr
est store a3

logit outcome ib1.female ib1.gendertyp i.attr i.female##b1.gendertyp##i.attr i.weekday_num i.location_num i.order 
est store a4

* Table A2.3	
	esttab a2 a3 a4 ///
	using "../output/a2_2_regtable.rtf" ///
	, b(2) ci(2) replace modelwidth(20) varwidth(40) eqlabel(none) nobaselevels ///
	nogaps compress onecell nonumber nodepvar /// 
	star(+ 0.10 * 0.05 ** 0.01 *** 0.001)  ///
	mtitles("\b Overall effect" "\b Subgroup differences" "\b Covariate adjustment") ///
	order(0.female 0.gendertyp 1.attr ///
		0.female#0.gendertyp 0.female#1.attr ///
		0.gendertyp#1.attr 0.female#0.gendertyp#1.attr ///
		3.weekday_num 4.weekday_num 2.weekday_num) ///
	coeflabels( ///
		0.female "Male (ref. Female)" /// 
		0.gendertyp "Gender-atypical job (ref. typical)" /// 
		1.attr "Very attractive (ref. less)" /// 
		0.female#0.gendertyp "Male x Gender-atypical job" /// 
		0.female#1.attr "Male x Very attractive" ///
		0.gendertyp#1.attr "Gender-atypical job x Very attractive" ///
		0.female#0.gendertyp#1.attr "Male x Gender-atypical job x Very attractive" ///
		3.weekday_num "Tuesday" ///
		4.weekday_num "Wednesday" ///
		2.weekday_num "Thursday" ///
		2.location_num "Bielefeld" ///
		3.location_num "Bremen" ///
		4.location_num "Chemnitz" ///
		5.location_num "Dresden" ///
		6.location_num "Erfurt" ///
		7.location_num "Hannover" ///
		8.location_num "Kiel" ///
		9.location_num "Luebeck" ///
		10.location_num "Mainz" ///
		11.location_num "Muenster" ///
		12.location_num "Nuernberg" ///
		13.location_num "Rostock" ///
		14.location_num "Stuttgart" ///
		2.order "Order" ///
		_cons "Constant" ///
	) /// 
	refcat( ///
		3.weekday_num "Weekday (ref. Monday)" ///
		2.location_num "Location (ref. Augsburg)", ///
		nolabel) ///
	///
    substitute("\deflang1033\plain\fs24" "\deflang1033\plain\fs24 \landscape \paperw15840\paperh12240\margl720\margr720\margt720\margb720") 