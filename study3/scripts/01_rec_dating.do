* recoding of variables for dating study (based on data by infas)

use "../data/preliminary.dta", clear

*** rename variables
rename d_norm_* vn_*
rename op_gn_cons genderindex2

*** sex of respondents & vignette-persons
gen vn_female = r_sex - 1

lab var vn_female "sex of vignette-person (norm-vig)"

lab define dummy_female_lb 0 "male" 1 "female" 
lab values vn_female dummy_female_lb


*** edu-level-group of respondents & vignette persons
gen r_highedu = 0 if r_edu1 <= 4
replace r_highedu = 1 if inrange(r_edu1, 5, 6) | r_edu2 == 5

lab var r_highedu "respondent's education"

lab define r_highedu_lb 1 "high-edu (>=Fachabitur)" 0 "low-edu (<Fachabitur)"
lab values r_highedu r_highedu_lb


*** Age-Group of respondents (thus also age-group of vignette person)
recode r_age (28/46 = 0) (47/65 = 1) , gen(r_age_gr)

lab var r_age_gr "Age-Group"

lab define r_age_gr_lb 0 "young (28-46y)" 1 "old (47-65y)"
lab values r_age_gr r_age_gr_lb 

* Labels 
lab var vn_char1 "Vig: Character trait 1"
lab var vn_char2 "Vig: Character trait 2"
lab var vn_char3 "Vig: Character trait 3"
lab var vn_name "First name on Vignette"
lab var vn_orig_select "Vig: Name selected" 
lab var vn_atyp "Vig: Atypical or Typical selected" 
lab var vn_occ "Vig: Occupation"

save "../data/data_dating_norms.dta", replace

exit