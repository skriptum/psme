* ==================
* MERGIGN AND SUMMARY STATS
* ==================

*STANDARD PREAMBLE*

clear mata 
capture log close
clear

*MARTENs path (ADJUST)
cd "~/Documents/psme/metrics/IMF_FML/01_stata"

* Global Variables for STATA 
global dirraw "./data/raw"
global dirdata  "./data/processed"
global dirlog "./data/log"
global dirtab "./tables"
global dirfig "./figures"

* Set Up Logging
log using "$dirlog/03_models", replace tex  

global firstyear 1973
global lastyear 2024     


*--------------------------------------------------
* Merge Datasets
* because this language cant have more than one dataset ://

// Program participation
use "$dirdata/01b_programs.dta", clear

// Controls
merge 1:1 iso year using "$dirdata/01c_wdi_small.dta", keep(master match) nogenerate

// IMF Liquidity
merge m:1 year using "$dirdata/01a_liquidity.dta", keep(master match) nogenerate

// Democracy
merge 1:1 iso year using "$dirdata/01d_vdem.dta", keep(master match)

// Income shares
merge 1:1 iso year using "$dirdata/01d_wid.dta", keep(master match) nogenerate

keep if year >= $firstyear
keep if year <= $lastyear
encode iso, gen(cid)

*-----------------------------------------------------
* Summary Stats TODO @ RAIN

// Simple version
tabstat prog prog_nc prob prob_nc liq lgdp lifeexp school ///
        trade growth inv cab democ /// 
		sh_t10 sh_t1, ///
        statistics(n mean sd min max) columns(statistics) format(%9.3f)
// Optimally, the final version has a column where we can add sources / refs


*---------------------------------------------------
* Save

save "$dirdata/02_combined.dta", replace
