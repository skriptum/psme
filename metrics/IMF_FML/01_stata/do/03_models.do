* ==================
* MODELS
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
* REad in the data

use "$dirdata/02_combined.dta", clear

// Settings
global outcome sh_t10
global controls lgdp lgdp2 school lifeexp trade growth inv cab

// Same samples for both
drop if missing(lgdp, school, lifeexp, trade, growth, inv, cab)

xtset cid year


*-----------------------------
* Instrument

// Instrument
gen iv = prob * liq
label variable iv "Instrument"

// Instrument with NC programs 
gen iv_nc  = prob_nc  * liq


*-----------------------------------------
* First Stage

// Basic Instrument
quietly xtreg prog iv prob i.year,fe vce(cluster cid) // signifinact!
test iv
display "first-stage F = " r(F)
estadd scalar fstat = r(F)
estadd local ctrl   "No"
estadd local nc     "No"
estadd local period "$firstyear-$lastyear"
estimates store fs1


// Instrument with controls
quietly xtreg prog iv prob $controls i.year, fe vce(cluster cid)
test iv
display "first-stage F = " r(F)
estadd scalar fstat = r(F)
estadd local ctrl   "Yes"
estadd local nc     "No"
estadd local period "$firstyear-$lastyear"
estimates store fs2

// Instrument with only NC 
quietly xtreg prog_nc iv_nc prob_nc $controls i.year, fe vce(cluster cid)
test iv_nc
display "first-stage F = " r(F)
estadd scalar fstat = r(F)
estadd local ctrl   "Yes"
estadd local nc     "Yes"
estadd local period "$firstyear-$lastyear"
estimates store fs3

// comp table
label variable iv   "IMF probability x IMF liquidity"
label variable liq  "IMF liquidity"
label variable prob "IMF probability"

// esttab = fancy table we had in class 
esttab fs1 fs2 fs3, /// 
	/// using "$dirtab/table1.tex", replace /// comment out for console output
    title("First stage: dependent variable = IMF program (0/1)") ///
    mtitles("No controls" "With controls" "only NC") ///
	rename(iv_nc iv prob_nc prob) /// otherwise the coeff of the NCs dont show up
    keep(iv prob) label ///
    b(3) se(3) star(* 0.10 ** 0.05 *** 0.01) ///
    scalars("N Observations" "N_g Countries" ///
            "fstat First-stage F (instrument)" ///
            /// "r2_w R-squared (within)" "r2_o R-squared (overall)" ///
            "ctrl Controls" "period Years") ///
    addnotes("Linear probability model (fixed effects, 'xtreg, fe')." ///
             "Standard errors clustered by country in parentheses." ///
			 ) ///
	/// booktabs /// comment out for console output
	nonotes

*---------------------------------------
* Second Stage

gen y_next = F.$outcome
label variable y_next "Outcome in t+1"

// OLS
quietly xtreg y_next prog prob $controls i.year, fe vce(cluster cid)
estadd local method "OLS"
estadd local ctrl   "Yes"
estadd local nc     "No"
estimates store ols

// 2SLS withput controls
quietly xtivreg y_next prob i.year (prog = iv), fe vce(cluster cid)
estadd local method "2SLS"
estadd local ctrl   "No"
estadd local nc     "No"
estimates store iv

// 2SLS with controls
quietly xtivreg y_next prob $controls i.year (prog = iv), fe vce(cluster cid)
estadd local method "2SLS"
estadd local ctrl   "Yes"
estadd local nc     "No"
estimates store iv_controls


// 2SLS with NC
quietly xtivreg y_next prob_nc $controls i.year (prog_nc = iv_nc), fe vce(cluster cid)
estadd local method "2SLS"
estadd local ctrl   "No"
estadd local nc     "Yes"
estimates store iv_nc

esttab ols iv iv_controls iv_nc, ///
	title("Second Stage: dependent variable $outcome") ///
	mtitles("OLS" "2SLS" "2SLS" "2SLS only NC") ///
	rename(prog_nc prog prob_nc prob) ///
	keep(prog prob $controls) label /// remove the annoying years
	se(3) star(* 0.10 ** 0.05 *** 0.01) ///
	scalars("N Observations" "N_g Countries" ///
            ///"r2_w R-squared (within)" "r2_o R-squared (overall)" ///
            "method Estimator" "ctrl Controls" ) ///
	addnotes("Standard errors clustered by country in parentheses.") 



*----------------------------
* Discussion Part (DEMOC, other deciles etc)

quietly xtivreg y_next prob $controls i.year (prog = iv) if democ == 1, fe vce(cluster cid)
estimates store dem

quietly xtivreg y_next prob $controls i.year (prog = iv) if democ == 0, fe vce(cluster cid)
estimates store nondem

quietly xtivreg F.sh_m40 prob $controls i.year (prog = iv), fe vce(cluster cid)
estimates store m40

quietly xtivreg F.sh_b50 prob $controls i.year (prog = iv), fe vce(cluster cid)
estimates store b50

esttab dem nondem m40 b50, ///
	mtitles("Democracies" "Non-Democracies" "Middle 40%" "Bottom 50%") ///
	keep(prog prob) label ///
	addnotes("Standard errors clustered by country in parentheses. All regressions include the controls") 
