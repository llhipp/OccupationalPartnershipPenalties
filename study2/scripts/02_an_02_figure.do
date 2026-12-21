 use "../data/data_recoded.dta", clear

set scheme s1mono

grstyle init
grstyle set plain
grstyle color background white


*** Create new vars from margins´
clear

// Create variables from matrix (each col - > var)
svmat double margins

rename margins1 low
rename margins2 high
rename margins3 obs
rename margins4 female
rename margins5 attr
rename margins6 plevel
rename margins7 p2


* Add variables required for figures
*low and high to percent
replace low = low * 100
replace high = high * 100

*Add diff and perc. change
gen diff = string(abs(low - high), "%9.2f") + "pp"
gen plusminus = "+" if (low - high) >= 0
replace plusminus = "-" if (low - high) < 0

gen pchange = string((abs((low - high) / high) * 100), "%9.2f") + "%"

gen txt1 = plusminus + diff + " (" + plusminus + pchange + ")"

*Add Ns
// format obs %5.0fc
// gen txt2 = "N=" + string(obs)

* On one line
// gen txt = txt1 + " " + txt2

*color 
gen color = "black"
replace color = "pink" if (plevel / 2) < .05 // one-sided t-tests as we have directed hypotheses


*location of text
gen loc = (((high-low)/2)+low) 

*recode attractiveness
replace attr = attr + 1
replace attr = 3 if mi(attr)
lab def attr 1 "Moderately attractive" 2 "Highly attractive" 3 "Pooled ", replace
lab val attr attr 

* label sex
replace female = female + 1
replace female = 3 if mi(female)
lab def female 1 "Male" 2 "Female" 3 "Pooled", replace
lab val female female 

* Create Appendix Table A2.1
decode female, gen(female2)
gen attr2 = attr 
lab def attr2 1 "Moderate" 2 "High" 3 "Pooled", replace
lab val attr2 attr2
decode attr2, gen(attr3)
gen low2 = round(low,0.1)
tostring low2, generate(low3) force format(%2.1f) // Format variable for output
gen high2 = round(high,0.1)
tostring high2, generate(high3) force format(%2.1f) // Format variable for output
label variable low3 "Gender-atypical occupation"
label variable high3 "Gender-typical occupation"
label variable female2 "Gender"
label variable attr3 "Physical Attractiveness"
label variable obs "N"
label variable plevel "p-value (two-sided test)"
label variable p2 "p-value (one-sided test)"

asdoc list low3 high3 female2 attr3 obs p2, save(../output/A2_1.doc) label fhc(\b) replace title(Study 2)

* Create overall graph 
gen y = 1
lab def y 1 "         Pooled sample" , replace
lab val y y 

	twoway ///
		(pcarrow high y low y if female ==3 & color=="pink", ///
			horizontal color(pink) msize(large) barbsize(large) ///
			mlwidth(thin) lwidth(thin)) ///
		(pcarrow high y low y if female==3 & color=="black", ///
			horizontal color(black) msize(large) barbsize(large) ///
			mlwidth(thin) lwidth(thin) lpattern(dot)) ///
		(scatter y high if female==3 & color=="pink", ///
			msym(|) mcolor(pink) msize(large)) ///
		(scatter y high if female==3 & color=="black", ///
			msym(|) mcolor(black) msize(large)) ///
		(scatter y loc if female==3, ///
			msym(none) mlab(txt1) mlabgap(1.6) mlabpos(12) mlabsize(vsmall)) ///
		, legend(off) ///
		xlab(0(2)20, grid ) ///
		xsca(range(0(2)20)) ///
		ylab(1, labcolor(black) noticks valuelabels angle(0)) ///
		ysca(range(1) reverse) ///
		xtitle("") ytitle("") ///
		title("Overall", size(medium)) ///
		name(fig3, replace) ysize(1) xsize(2)
		
*** Figure
foreach female of numlist 1 2 {

	if `female' == 1 {
		local xscale = "range(0(2)20)"
		local xlab = "0(2)20"
		local xtitle = "Percent positive responses"
	}
	if `female' == 2 {
		local xscale = "range(0(2)50)"
		local xlab = "0(5)50"
		local xtitle = ""
	}
	
	disp in red "`xscale'"
	local title : label female `female'

	
	twoway ///
		(pcarrow high attr low attr if female==`female' & color=="pink", ///
			horizontal color(pink) msize(large) barbsize(large) ///
			mlwidth(thin) lwidth(thin)) ///
		(pcarrow high attr low attr if female==`female' & color=="black", ///
			horizontal color(black) msize(large) barbsize(large) ///
			mlwidth(thin) lwidth(thin) lpattern(shortdash_dot)) ///
		(scatter attr high if female==`female' & color=="pink", ///
			msym(|) mcolor(pink) msize(large)) ///
		(scatter attr high if female==`female' & color=="black", ///
			msym(|) mcolor(black) msize(large)) ///
		(scatter attr loc if female==`female', ///
			msym(none) mlab(txt1) mlabgap(1.6) mlabpos(12) mlabsize(vsmall)) ///
		, legend(off) ///
		xlab(`xlab', grid ) ///
		xsca(`xscale') ///
		ylab(1 2, labcolor(black) noticks valuelabels angle(0)) ///
		ysca(range(.5 2.5) reverse) ///
		xtitle(`xtitle') ytitle("") ///
		title("`title'", size(medium)) ///
		name(fig`female', replace)
}


*graph combine fig3 fig2 fig1, col(1) scale(*1.2) imargin(-2 0 0 3) ysize(70) xsize(100)
graph combine fig2 fig1, col(1) scale(*1.2) imargin(-2 0 0 3) ysize(70) xsize(100)

graph export "../output/dating_fig2.pdf", replace 
graph export "../output/dating_fig2.svg", replace 


exit