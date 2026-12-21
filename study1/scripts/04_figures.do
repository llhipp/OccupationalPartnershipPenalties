/*
Dating Study 1 (Microcensus)
Arrow figures & Table A1.1

*/
use "../data/figures.dta", clear 
set scheme s1mono
**************
** Appendix Table A1.1 **
************** 	
preserve

drop if model == 2 | model == 4  // 2, 4 = exl. same sex occ., 6 = education

decode female, gen(female2)
replace female2 = "Full Sample" if model == 1
decode agegr, gen(agegr2)
decode edugr, gen(edugr2)
decode bcohort, gen(bcohort2)
gen atyp2 = round(atyp,0.1)
tostring atyp2, generate(atyp3) force format(%2.1f) // Format variable for output
gen typ2 = round(typ,0.1)
tostring typ2, generate(typ3) force format(%2.1f) // Format variable for output
label variable atyp3 "Gender-atypical occupation"
label variable typ3 "Gender-typical Occupation"
label variable female2 "Gender"
label variable bcohort2 "Birth cohort"
label variable agegr2 "Age"
label variable edugr2 "Education"
label variable obs "N"
label variable plevel "p-value (two-sided test)"
label variable p2 "p-value (one-sided test)"

asdoc list atyp3 typ3 female2 bcohort2 agegr2 edugr2 obs p2, save(../output/A1_1.doc) label fhc(\b) replace title(Study 1) 

restore

* Figure 1 (without tertiary)
// With couples in same occupation
preserve

drop if model == 6 

gen x = 1 if model == 1
replace x = 2 if model == 2
replace x = 4 if model == 3 & sex == 2
replace x = 5 if model == 3 & sex == 1
replace x = 8 if bcohort == 0
replace x = 9 if bcohort == 1
replace x = 12 if agegr == 1 & sex == 2
replace x = 13 if agegr == 2 & sex == 2
replace x = 15 if agegr == 1 & sex == 1
replace x = 16 if agegr == 2 & sex == 1

lab def x ///
	1 "Full sample" ///
	2 "Full sample, exl. same occ." ///
	4 "Women" ///
	5 "Men" ///
	8 "Born 1975 or earlier" ///
	9 "Born after 1975" ///
	12 "28-46 Years" ///
	13 "47-65 Years" ///
	15 "28-46 Years" ///
	16 "47-65 Years" ///
	, replace
lab val x x 
********************************************************************************
* Figure 1 
twoway (pcarrow typ x atyp x if color == "black", ///
				horizontal color(black) msize(large) barbsize(large) ///
				mlwidth(medium) lwidth(medium) lpattern(dot)) ///
		(pcarrow typ x atyp x if color == "pink", ///
				horizontal color(pink) msize(large) barbsize(large) ///
				mlwidth(medium) lwidth(medium)) ///
		(scatter x typ if color == "black", msym(|) mcolor(black) msize(vlarge)) ///
		(scatter x typ if color == "pink", msym(|) mcolor(pink) msize(vlarge)) ///
		(scatter x loc, msym(none) mlab(txt) mlabgap(.8) mlabpos(6) mlabsize(vsmall)) ///
		, legend(off) ///
		ylab(1 2 4 5 8 9 12 13 15 16 , valuelabels angle(0) labsize(small)) ///
		ysca(range(0(1)17) reverse) ///
		ytitle("") ///
		xtitle(" " "percent living with a spouse/partner") ///
		xlab(66(4)88, grid labsize(small)) ///
		xsca(range(66(4)88)) ///
		graphregion(margin(5 0 0 0)) ///
		text(12.5 56 "Women", orient(vertical) size(small)) ///
		text(15.5 56 "Men", orient(vertical)  size(small)) ///
		yline(3 6.5 10.5, lcolor(gs10) lpattern(dash)) ///
		name(f1, replace)
		
graph disp f1, ysize(100) xsize(95) scale(*.8)

graph export "../output/f1_microcensus.svg", replace
graph export "../output/f1_microcensus.pdf", replace	

restore			
********************************************************************************
* Tertiary
preserve 

gen x = 1 if model == 1
replace x = 2 if model == 2
replace x = 4 if model == 3 & sex == 2
replace x = 5 if model == 3 & sex == 1
replace x = 8 if bcohort == 0
replace x = 9 if bcohort == 1
replace x = 12 if agegr == 1 & sex == 2
replace x = 13 if agegr == 2 & sex == 2
replace x = 15 if agegr == 1 & sex == 1
replace x = 16 if agegr == 2 & sex == 1
replace x = 19 if edugr == 1 & sex == 2
replace x = 20 if edugr == 2 & sex == 2
replace x = 22 if edugr == 1 & sex == 1
replace x = 23 if edugr == 2 & sex == 1

lab def x ///
	1 "Full sample" ///
	2 "Full sample, exl. same occ." ///
	4 "Women" ///
	5 "Men" ///
	8 "Born 1975 or earlier" ///
	9 "Born after 1975" ///
	12 "28-46 Years" ///
	13 "47-65 Years" ///
	15 "28-46 Years" ///
	16 "47-65 Years" ///
	19 "Non-tertiary" ///
	20 "Tertiary" ///
	22 "Non-tertiary" ///
	23 "Tertiary" ///
	, replace
lab val x x 
 
twoway ///
    (pcarrow typ x atyp x if color=="pink", ///
        horizontal color(pink) msize(large) barbsize(large) ///
        mlwidth(medium) lwidth(medium)) ///
    (pcarrow typ x atyp x if color=="black", ///
        horizontal color(black) msize(large) barbsize(large) ///
        mlwidth(medium) lwidth(medium) lpattern(dot)) ///
    (scatter x typ if color=="pink", msym(|) mcolor(pink) msize(vlarge)) ///
    (scatter x typ if color=="black", msym(|) mcolor(black) msize(vlarge)) ///
    (scatter x loc, msym(none) mlab(txt) mlabgap(.8) mlabpos(6) mlabsize(vsmall)) ///
    , legend(off) ///
    ylab(1 2 4 5 8 9 12 13 15 16 19 20 22 23, valuelabels angle(0) labsize(small)) ///
    ysca(range(0(1)24) reverse) ///
    ytitle("") ///
    xtitle(" " "percent living with a spouse/partner") ///
    xlab(66(4)88, grid labsize(small)) ///
    xsca(range(66(4)88)) ///
    graphregion(margin(5 0 0 0)) ///
    text(12.5 56 "Women", orient(vertical) size(small)) ///
    text(15.5 56 "Men", orient(vertical) size(small)) ///
    text(19.5 56 "Women", orient(vertical) size(small)) ///
    text(22.5 56 "Men", orient(vertical) size(small)) ///
    yline(3 6.5 10.5 17.5, lcolor(gs10) lpattern(dash)) ///
    name(f1, replace)

graph disp f1, ysize(100) xsize(95) scale(*.8)
	
	
graph export "../output/f1_tertiary.svg", replace
graph export "../output/f1_tertiary.pdf", replace		
restore