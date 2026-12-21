
use "../data/unfinished.dta", clear // raw data cannot be shared 


*** 1) data clean up

* exclusion of Vermächtnisstudie & 1st round
drop if tech_panel == 1 | tech_panel == 2

* respondents with technical problems on dating-vignettes (= 13% of sample)
drop if d_pref_occ1 == "unterbrochen"

* elimination of respondents younger than 28
drop if r_age < 28

* drop those respondents who failed the manipulation check 
keep if d_pref_manip == 1 | d_norm_manip == 1

*** 2) reshaping of dataset

* by casual/serious
reshape long d_pref_orig_select d_norm_orig_select d_norm@_atyp, ///
  i(id) j(casual)

* by vigperson described
reshape long d_pref_char1@ d_pref_char2@ d_pref_char3@ d_pref_name@ d_pref_occ@ ///
  d_norm_char1@ d_norm_char2@ d_norm_char3@ d_norm_name@ d_norm_occ@, ///
  i(id casual) j(jobnr)


* did randomization of vignette characteristics work?
tab d_norm_char1 d_norm_atyp, row nofreq
tab d_norm_char2 d_norm_atyp, row nofreq
tab d_norm_char3 d_norm_atyp, row nofreq
tab d_norm_name d_norm_atyp, row
// yes


* remove casual observations (keep just serious)
drop if casual == 2

* keep just first observation for same ID (vignetten person 1 & 2 in long format)
duplicates drop id, force



*** 3) keeping necessary variables only

keep id r_sex r_age r_edu1 r_edu2 r_east d_norm_* op_gn_cons tech_date tech_duration


save "../data/preliminary.dta", replace


exit