use "../data/data_dating_norms.dta", clear

set scheme s1mono

grstyle init
grstyle set plain
grstyle color background white

******************************************************************************
* Save margins
******************************************************************************

* Init
matrix drop _all


* pooled sample
logit vn_atyp, or
estpost margins
test _cons= 0.5
local p = `r(p)'
			
matrix margins_pooled = e(b)[1,1], e(N), ., ., ., `p', 0

* by sex and age
foreach sex of numlist 0/1 {
	foreach r_age_gr of numlist 0/1 {

		disp in red "age_gr == `r_age_gr' & vn_female == `sex'"
		logit vn_atyp c.r_age i.r_highedu i.r_east c.genderindex2 ///
			if vn_female == `sex' & r_age_gr == `r_age_gr' , or

		estpost margins 
							
		test _cons = 0.5
		local p = `r(p)'
    
		matrix margins_age`sex'`r_age_gr' = e(b)[1,1], e(N), `sex', `r_age_gr', ., `p', 1
	}
}

* by sex and edu
foreach sex of numlist 0/1 {
	foreach edu of numlist 0/1 {
		disp in red " r_highedu = `edu' & vn_female = `sex'"
		quietly: logit vn_atyp c.r_age i.r_east c.genderindex2 ///
			if vn_female == `sex' & r_highedu == `edu', or

		estpost margins 

		test _cons = 0.5
		local p = `r(p)'
			
		matrix margins_edu`sex'`edu' = e(b)[1,1], e(N), `sex', ., `edu', `p', 2
	}
}

// Create matrix from results
matrix margins = margins_age00 \ margins_age01 \ margins_age10 \ margins_age11 ///
				\ margins_edu00 \ margins_edu01 \ margins_edu10 \ margins_edu11	

matrix margins = margins_pooled \ margins
******************************************************************************
* Create new vars from margins
******************************************************************************
preserve
clear

// Create variables from matrix (each col - > var)
svmat double margins

rename margins1 atyp
gen typ = 1-atyp
rename margins2 obs
rename margins3 female
rename margins4 agegr
rename margins5 edugr
rename margins6 plevel
rename margins7 model

sort model female	
				
* Add variables required for figures
*low and high to percent
replace atyp = atyp * 100
replace typ = typ * 100

*Add diff and perc. change
gen diff = string(abs(atyp - typ), "%9.2f") + "pp"
gen plusminus = "+" if (atyp - typ) >= 0
replace plusminus = "-" if (atyp - typ) < 0

gen pchange = string((abs((atyp - typ) / typ) * 100), "%9.2f") + "%"

gen txt1 = plusminus + diff + " (" + plusminus + pchange + ")"

*Add Ns
// format obs %5.0fc
// gen txt2 = "N=" + string(obs)

* Text
// gen txt = txt1 + " " + txt2

* bold text if significant value
// replace txt = "{bf:" + txt + "}" if plevel < .05 // half p-value b/c we have directed hypothese

*color 
gen color = "black"
replace color = "pink" if (plevel / 2) < .05

*location of text
gen loc = (((typ-atyp)/2)+atyp) 

*label sex
lab def female 0 "Men" 1 "Women", replace
lab val female female 

*label agegr
lab def agegr 0 "28-46 yrs"  1 "47-65 yrs", replace
lab val agegr agegr 

*label edugr
lab def edugr 0 "w/o college" 1 "w/ college" , replace
lab val edugr edugr 

*tag short arrows
gen short = 1 if abs(atyp-typ) < 1

replace agegr = 2 if mi(agegr)
lab def agegr 0 "28-46 yrs" 1 "47-65 yrs" 2 "Pooled sample", replace
lab val agegr agegr

* Create Appendix Table
decode female, gen(female2)
decode agegr, gen(agegr2)
decode edugr, gen(edugr2)
gen atyp2 = round(atyp,0.1)
tostring atyp2, generate(atyp3) force format(%2.1f) // Format variable for output
label variable atyp3 "2nd order preference for date in gender-atypical occupation"
label variable female2 "Gender"
label variable agegr2 "Age"
label variable edugr2 "Education"
label variable obs "N"
label variable plevel "p-value (two-sided test)"
gen p2 = plevel/2 
label variable p2 "p-value (one-sided test)"

asdoc list atyp3 female2 agegr2 edugr2 obs p2, save(../output/A3_2.doc) label fhc(\b) replace title(Study 3) 
******************************************************************************
* Figure 4
******************************************************************************

cap drop x
gen x = .
replace x = 0 if model == 0 // overall
replace x = 1 if  model == 1 & agegr == 0 // 28-46 years
replace x = 2 if  model == 1 & agegr == 1 // 47-65 years 
replace x = 4 if  model == 2 & edugr == 0 // Non-tertiary edu
replace x = 5 if  model == 2 & edugr == 1 // Tertiary edu

lab def x ///
	0 "Overall" ///
	1 "28-46 Years" ///
	2 "47-65 Years" ///
	4 "non-tertiary" ///
	5 "tertiary" ///
	, replace
lab val x x 

* Reverse Graph order 
gen fem_reverse = 1 if female == 0
replace fem_reverse = 0 if female == 1
lab def fem_reverse 1 "Men" 0 "Women", replace
lab val fem_reverse fem_reverse 
// replace fem_reverse = 3 if model == 0 

replace female = 3 if mi(female)

#delimit ;
twoway 
    (pcarrow typ x atyp x if color =="black" & female==3,
        horizontal color(black) msize(large) barbsize(large)
        mlwidth(thick) lwidth(thin) lpattern(shortdash_dot))
    (pcarrow typ x atyp x if color =="pink" & female==3,
        horizontal color(pink) msize(large) barbsize(large)
        mlwidth(thick) lwidth(thin) lpattern(solid))
    (scatter x typ if female==3 & color =="black", msym(|) mcolor(black) msize(large))
	(scatter x typ if female==3 & color =="pink", msym(|) mcolor(pink) msize(large))
    (scatter x loc if mi(short) & female==3,
        msym(none) mlab(txt1) mlabgap(1) mlabpos(12) mlabsize(small))
    (scatter x loc if short == 1 & female==3,
        msym(none) mlab(txt1) mlabgap(1) mlabpos(12) mlabsize(small))
		, legend(off)
        ylab(0 "       Overall", angle(0) labsize(medium))
        ysca(range(0) reverse)
        ytitle("")
        xtitle("", size(small))
        subtitle(, pos(9) orient(vertical) size(small))
        xlab(40(5)60, grid labsize(small) noticks nolab)
        xsca(range(40(2)60) lstyle(none))
        name(o, replace) fysize(10) 
		
;	

#delimit ;
twoway 
    (pcarrow typ x atyp x if color =="black" & female != 3,
        horizontal color(black) msize(large) barbsize(large)
        mlwidth(thick) lwidth(thin) lpattern(shortdash_dot))
    (pcarrow typ x atyp x if color =="pink" & female != 3,
        horizontal color(pink) msize(large) barbsize(large)
        mlwidth(thick) lwidth(thin) lpattern(solid))
    (scatter x typ if female != 3 & color =="black" , msym(|) mcolor(black) msize(large))
	(scatter x typ if female != 3 & color =="pink", msym(|) mcolor(pink) msize(large))
    (scatter x loc if mi(short) & female != 3,
        msym(none) mlab(txt1) mlabgap(1) mlabpos(12) mlabsize(small))
    (scatter x loc if short == 1 & female != 3,
        msym(none) mlab(txt1) mlabgap(1) mlabpos(12) mlabsize(small)),
        ylab(5 4 2 1 , valuelabels angle(0) labsize(med))
        by(fem_reverse, row(2) legend(off) note("") 
        imargin(b=5) graphregion(margin(0 0 5 0)))
        ysca(range(0(1)6) reverse)
        ytitle("")
        xtitle("percent 2nd order preferences", size(medium))
        subtitle(, pos(9) orient(vertical) size(large))
        text(0.4 36.9 "{bf:  Age}", orient(horizontal) size(medium))
        text(3.4 37.9 "{bf:Education}", orient(horizontal) size(medium))
        xlab(40(5)60, grid labsize(medium))
        xsca(range(40(2)60))
        name(f, replace) 
;

#delimit cr

graph combine o f , col(1) scale(*1.2) imargin(-2 0 0 3) ysize(70) xsize(100) ///
	xcommon name(f4, replace)

// graph disp f4, scale(*1.6) ysize(55) xsize(90)

graph export "../output/f4_norm.svg", replace
graph export "../output/f4_norm.png", replace		
graph export "../output/f4_norm.pdf", replace
restore


******************************************************************************
* Table A3.3
******************************************************************************

logit vn_atyp 
eststo m_all

foreach sex of numlist 0/1 {
	
	disp in red "vn_female == `sex'"

	logit vn_atyp c.r_age i.r_highedu i.r_east c.genderindex2 ///
		if vn_female == `sex' 
	
	eststo m`sex'
}
	
esttab m_all m0 m1  ///
	using "../output/A3.3.rtf", replace ci ///
	label modelwidth(10) eqlabel(none) ///
	nonumber nodepvar nobaselevels ///
	mtitle(" \b Pooled sample" "\b Men" "\b Women") ///
	refcat( ///
		1.iv "\b Gender-Typicality of Occupation" ///
		1.r_highedu "\b R education (ref. low)" ///
		1.r_east "\b R place of upbringing (ref. West Germany)" ///
		, nolabel) ///
	coeflabel( ///
		r_age "R age in yrs."  ///
		0.r_highedu "Low" ///
		1.r_highedu "High" ///
		0.r_east "West Germany" ///
		1.r_east "East Germany" ///
		2.r_east "Outside Germany" ///
		genderindex2 "R gender role attitudes (index)" ///
	)		


exit