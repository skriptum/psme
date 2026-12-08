* ==========================
* CLEANING THE DATA
* ==========================


*STANDARD PREAMBLE*

clear mata 
capture log close
clear

*MARTENs path (ADJUST)
cd "~/Documents/psme/metrics/IMF_FML/01_stata"

* Global Variables for STATA 
global dirraw "./data/raw/"
global dirdata  "./data/processed/"
global dirlog "./data/log"
global dirtab "./tables/"
global dirfig "./figures/"

* Set Up Logging
log using "$dirlog/01_cleaning", replace tex

global firstyear 1973
global lastyear 2024  

*-------------------------------------------
* VDEM. 
* huuuuge file. crashes sometimes (at least on my laptop)
* after first run, dont run this anymore

use "$dirraw/V-Dem-CY-Core-v16.dta", clear  

keep country_text_id year v2x_regime v2x_polyarchy
rename country_text_id iso
keep if year >= $firstyear & year <= $lastyear

// only score 2 or better
// 2+3 = electoral democracy and liberal democracy
// below = autocracys
gen democ = (v2x_regime >= 2) if !missing(v2x_regime)
label variable democ "Dummy: democracy (V-Dem RoW, electoral or liberal)"

keep iso year democ

save "$dirdata/01d_vdem.dta", replace
