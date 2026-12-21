*******************************************************
* Study 2 sensitivity analysis: before vs after preregistration
*******************************************************
use "../data/data_recoded.dta", clear

*******************************************************
* Estimate profile-specific models and collect results
*******************************************************

tempfile results
tempname handle

postfile `handle' ///
    byte period byte female byte attr ///
    double atypical atyp_lo atyp_hi typical typ_lo typ_hi N b p_two p_one ///
    using `results', replace

foreach period of numlist 0/1 {
    foreach female of numlist 0/1 {
        foreach attr of numlist 0/1 {

            di as text "Period=`period', female=`female', attr=`attr'"

            quietly logit outcome ib1.gendertyp ///
                if post_prereg == `period' & female == `female' & attr == `attr'

            * Coefficient for Atypical (0) relative to Typical (1)
            matrix T = r(table)
            local b     = T[1,1]
            local p_two = T[4,1]

            * One-sided preregistered hypothesis: atypical occupation lowers response.
            local p_one = cond(`b' < 0, `p_two'/2, 1 - `p_two'/2)

            * Predicted positive-response rates and their 95% CIs
            quietly margins gendertyp
            matrix M = r(table)

            * Columns: gendertyp=0 (Atypical), gendertyp=1 (Typical)
            * Rows of r(table): 1=estimate, 5=lower CI, 6=upper CI
            local atypical = M[1,1]
            local atyp_lo  = M[5,1]
            local atyp_hi  = M[6,1]
            local typical  = M[1,2]
            local typ_lo   = M[5,2]
            local typ_hi   = M[6,2]
            local N = e(N)

            post `handle' (`period') (`female') (`attr') ///
                (`atypical') (`atyp_lo') (`atyp_hi') ///
                (`typical') (`typ_lo') (`typ_hi') ///
                (`N') (`b') (`p_two') (`p_one')
        }
    }
}

postclose `handle'
use `results', clear

****************************
* Prepare before/after table
****************************

label define periodlbl 0 "Before" 1 "After", replace
label values period periodlbl
label define sexlbl 0 "Male" 1 "Female", replace
label values female sexlbl
label define attrlbl 0 "Moderate" 1 "High", replace
label values attr attrlbl

* Convert predicted probabilities and confidence limits to percentages
foreach v in atypical atyp_lo atyp_hi typical typ_lo typ_hi {
    replace `v' = `v' * 100
    format `v' %9.1f
}

* Convert displayed estimates to strings to force exactly one decimal place in asdoc
gen atypical_s = strtrim(string(atypical, "%9.1f"))
gen typical_s  = strtrim(string(typical,  "%9.1f"))

* Confidence intervals as table columns, one decimal place
gen atyp_ci95_s = "[" + strtrim(string(atyp_lo, "%9.1f")) + "; " + strtrim(string(atyp_hi, "%9.1f")) + "]"
gen typ_ci95_s  = "[" + strtrim(string(typ_lo,  "%9.1f")) + "; " + strtrim(string(typ_hi,  "%9.1f")) + "]"


decode period, gen(period_s)
decode female, gen(gender_s)
decode attr, gen(attr_s)
gen subgroup_s = gender_s + ", " + attr_s

format p_two p_one %6.3f
format N %9.0fc

label variable subgroup_s  "Subgroup"
label variable period_s    "Data collection relative to preregistration"
label variable atypical_s  "Gender-atypical (%)"
label variable atyp_ci95_s "95% CI"
label variable typical_s   "Gender-typical (%)"
label variable typ_ci95_s  "95% CI"
label variable N           "N"
label variable p_one       "p-value (one-sided)"


sort female attr period

list subgroup_s period_s atypical_s atyp_ci95_s typical_s typ_ci95_s N p_one, ///
    noobs sepby(female attr)

* Single RTF table
asdoc list subgroup_s period_s atypical_s atyp_ci95_s typical_s typ_ci95_s N p_one, ///
    save(../output/A2_1_before_after_prereg.rtf) ///
    label fhc(\b) replace ///
    title(Study 2: Results before and after preregistration)
