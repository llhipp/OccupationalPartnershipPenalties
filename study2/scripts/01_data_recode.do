use "../data/app_data.dta", clear

* create yes/no-label
label define yes_no_lb	0 "no"	1 "yes"

*** create dummies for INDEPENDENT variables

*	1) dummy for GENDER-TYPICALITY

gen gendertyp = ///
	(gender == "f" & occupation == "Grundschullehrerin") | ///
	(gender == "m" & occupation == "Ingenieur")	

label define gendertyp 0 "gender-a-typical" 1 "gender-typical"
label values gendertyp gendertyp
lab var gendertyp "Gender-typical occupation"


*	2) dummy for FEMALE profiles (takes on 1 for Profile 1 - 4) 
gen female = gender == "f"
label values female yes_no_lb
label var female "Female profile"

*	3) dummy for ATTRACTIVENESS (takes on 1 if very attractive)
gen attr = attr_level == "1"
label define attr_lb 1 "very attractive" 0 "less attractive"
label values attr attr_lb	
label var attr "Attractiveness"

*** create dummies for DEPENDENT variables

*	dummy for received MATCH and MESSAGE 
*	(takes on 1 if match res. message was received within 5 days after like was sent out)

gen match   = (match_date   - date) <= 5 & !mi(match_date)
gen message = (message_date - date) <= 5 & !mi(message_date)

label values match message yes_no_lb
label var match "Match"
label var message "Message received"

*	dummy for OUTCOME
*	(takes on 1 if match for men and message for women = 1) 
gen outcome = ((match == 1 & gender == "m") | (message == 1 & gender == "f")) 
label var outcome "Outcome DV"

*	create local for number of likes sent out	
local gl_like_all = _N

*	create data collection oder of cities
sort date
gen city_order = sum(location != location[_n-1]) 
label var city_order "City order"

* Transparency split: preregistration uploaded 11 June 2021.
gen post_prereg = date >= td(11jun2021)
label define post_prereg 0 "Before preregistration" 1 "After preregistration", replace
label values post_prereg post_prereg
lab var post_prereg "Time of data collection"

* Overall effect
gen prof_cat = 1 if profile == 1 | profile == 2
replace prof_cat = 2 if profile == 3 | profile == 4
replace prof_cat = 3 if profile == 5 | profile == 6
replace prof_cat = 4 if profile == 7 | profile == 8

lab var prof_cat "Profile categories"

* Additional coviariates
encode weekday, gen(weekday_num)
encode location, gen(location_num)

save "../data/data_recoded.dta", replace

exit
