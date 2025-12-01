clear all
set more off

cd "/Users/lizbethmartinez/Desktop/Replication Archive/data/"

use longrun_20002017acs_cleaned.dta, clear

* variables needed for Table 3 and 4
keep cpi_incwage cpi_incwage_no0 ln_cpi_income poverty100 employed hrs_worked ///
     M12_exp_rate bpl birthyr year black female ageblackfemale bpl_black ///
     bpl_female bpl_black_female bplcohort bpl_region9 exposure

* Take a tiny sample: 1% is enough because dataset is now extremely small
set seed 2025
sample 1

* Save lightweight DTA for GitHub
save longrun_acs_demo_minimal.dta, replace

* Export CSV (smaller)
export delimited using "longrun_acs_demo_minimal.csv", replace

display "Minimal dataset created!"
