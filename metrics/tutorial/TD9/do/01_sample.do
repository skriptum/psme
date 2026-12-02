*STANDARD PREAMBLE*

clear mata 
capture log close
clear

*MARTENs path
cd "~/Documents/psme/metrics/tutorial/TD9/"

* Global Variables for STATA 
global dirraw "./data/raw"
global dirdata  "./data/processed"
global dirlog "./data/log"
global dirtab "./tables"
global dirfig "./figures"

* Set Up Logging
log using "$dirlog/01_Intro", replace tex

*-------------------------------------------

use "$dirraw/hrs", clear

rename hstatusg healthstatus
rename adl dailyactivities


// List of Vars
global xlist retire age healthstatus hhincome educyear i.married i.hisp

global extralist female white chronic dailyactivities sretire

// Statistics (also for our variable ins we want to look at)
summarize ins $xlist

tabulate ins

*-------------------------------------------
* Models

// LOGIT

logit ins $xlist
* Interpretation of Logit, a bit harder, but direction + significance = easy
eststo blogit

// PROBIT
probit ins $xlist
eststo bprobit

// OLS
reg ins $xlist, robust
eststo bols

// Tabel
esttab blogit bprobit bols

*-----------------------------------------
* Interpreting effects

// 1: Marginal effects (all else held at mean)
// 2: Average ME (averge of individual ME)
// 3: Conditional difference for binary explantory variable 
//    e.g married 0,1, see effect of change

reg ins $xlist
margins, dydx(*) atmeans
margins, dydx(*)
margins i.married

// Logit 
logit ins $xlist
margins, dydx(*) atmeans
margins, dydx(*)
margins i.married

*---------------------------------------
* Fitted probabilities

quietly logit ins $xlist
predict plogit, pr

quietly probit, ins $xlist
predict pprobit, pr

quietly reg ins $xlist
predict pols, xb

summarize ins plogit pprobit pols

