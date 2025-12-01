*****************************************************
* TABLE 3 + TABLE 4 DEMO REPLICATION 				*
* Uses 5% sample: longrun_acs_demo.dta              *
*****************************************************

clear all
set more off
set matsize 11000
set emptycells drop

*----------------------------------------------------
* Folder paths (user adjusts root only)
*----------------------------------------------------
global root "/Users/lizbethmartinez/Desktop/Replication Archive"
global data "$root/data"
global logs "$root/logs"
global tables "$root/output"

cd "$logs"
capture log close
log using "table3_4_demo.log", replace

*----------------------------------------------------
* Load the DEMO dataset (small sample)
*----------------------------------------------------
cd "$data"
use "longrun_acs_demo.dta", clear


*****************************************************
* ------------------ SHARED CONTROLS --------------- *
*****************************************************

local controls i.bpl i.birthyr i.ageblackfemale ///
               i.bpl_black i.bpl_female i.bpl_black_female ///
               black female


*****************************************************
* --------------------- TABLE 3 -------------------- *
*****************************************************

cd "$tables"
capture erase Table3_demo.xml

foreach a in cpi_incwage ln_cpi_income employed {

    * Main specification
    reg `a' M12_exp_rate `controls' i.year, robust cluster(bplcohort)
    outreg2 using Table3_demo.xml, append keep(M12_exp_rate) nocons dec(4) ///
        ctitle(`a'_main)

    * Exclude exposure 1–15 people
    reg `a' M12_exp_rate `controls' i.year if (exposure==0 | exposure==16), robust cluster(bplcohort)
    outreg2 using Table3_demo.xml, append keep(M12_exp_rate) nocons dec(4) ///
        ctitle(`a'_excl115)

    * Treatment window 1941–1971
    reg `a' M12_exp_rate `controls' i.year if birthyr < 1972, robust cluster(bplcohort)
    outreg2 using Table3_demo.xml, append keep(M12_exp_rate) nocons dec(4) ///
        ctitle(`a'_1941_1971)
}


*****************************************************
* ----------------- TABLE 4 PREP ------------------- *
*****************************************************

* Create birth-region × birthyear FE
egen breg9_byear = group(bpl_region9 birthyr)

* Create precohort indicator for mean reversion
gen precohort = (exposure == 0)

* Pre-cohort average outcomes & interactions
foreach b in cpi_incwage cpi_incwage_no0 ln_cpi_income poverty100 employed hrs_worked {
    bys bpl exposure: egen m`b' = mean(`b')
    gen pm`b' = m`b' * precohort
}


*****************************************************
* --------------------- TABLE 4 -------------------- *
*****************************************************

cd "$tables"
capture erase Table4_demo.xml

foreach a in cpi_incwage cpi_incwage_no0 ln_cpi_income poverty100 employed hrs_worked {

    * Main spec
    reg `a' M12_exp_rate `controls' i.year, robust cluster(bplcohort)
    outreg2 using Table4_demo.xml, append keep(M12_exp_rate) nocons dec(4) ///
        ctitle(`a'_main)

    * Birth-region-9 × birthyear FE
    reg `a' M12_exp_rate `controls' i.year i.breg9_byear, robust cluster(bplcohort)
    outreg2 using Table4_demo.xml, append keep(M12_exp_rate) nocons dec(4) ///
        ctitle(`a'_reg9_byearFE)

    * Mean reversion (pre-cohort interactions)
    reg `a' M12_exp_rate `controls' i.year pm`a', robust cluster(bplcohort)
    outreg2 using Table4_demo.xml, append keep(M12_exp_rate pm`a') nocons dec(4) ///
        ctitle(`a'_meanrev)
}

log close
display "Table 3 + Table 4 demo replication complete!"
