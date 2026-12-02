* ==================
* Models and Regressions
* ==================

*STANDARD PREAMBLE*

clear mata 
capture log close
clear

*MARTENs path
cd "~/Documents/psme/metrics/IMF_FML/01_stata"

* Global Variables for STATA 
global dirraw "./data/raw"
global dirdata  "./data/processed"
global dirlog "./data/log"
global dirtab "./tables"
global dirfig "./figures"

* Set Up Logging
log using "$dirlog/03_models", replace tex

global outcome  gini          

*-------------------------------------------
* LIQUIDITY

import excel "$dirraw/IMFMonitor_Liquidity.xlsx", sheet("Data") cellrange(A2) clear


keep A H // A = year, H = Liquidity Ratio in pctrr
rename A year 
rename H liqratio

destring year liqratio, replace force // its strill strings
drop if missing(year) 
drop if year < 1973 // data becomes reiable from here on

gen liq = ln(liqratio)
label variable liq "log IMF liquidity ratio"

// Plot
twoway line liq year, ///
    title("IMF liquidity (log ratio)") xtitle("Year") ytitle("log liquidity")
graph export "$dirfig/fig_liquidity.png", replace

keep year liq
save "$dirdata/01_liquidity.dta", replace

*-----------------------------------------
* PROGRAMS

import excel "$dirraw/IMFMonitor_Programs_Panel.xlsx", sheet("Data") firstrow clear

// we need a somewhat consisent country code, otherwise the merge doestn work later
rename country_code iso

// IMF Porgram Var: was under program at least  5 months
gen prog = (IMFm >= 5)
label variable prog "Dummy: IMF program 5+ months"

// also for SBA EFF (non concessional)
gen prog_nc = (nonIMFm >= 5)
label variable prog "NC Dummy: IMF program 5+ months"

// IMF Prbality: 
bysort iso (year): gen cumprog = sum(prog)
bysort iso (year): gen cumprog_nc = sum(prog_nc)

bysort iso (year): gen nyears  = _n

gen prob = cumprog / nyears
label variable prob "IMF probability (share in => 1973)"

gen prob_nc = cumprog_nc / nyears
label variable prob "NC IMF probability (share in => 1973)"

// Little figure to show number of countries
preserve
    collapse (sum) n_in_program = prog, by(year)
    twoway line n_in_program year, title("Countries in an IMF program") ///
        xtitle("Year") ytitle("Number of countries")
	graph export "$dirfig/number_countries.png", replace
restore

keep iso country_name year prob prob_nc prog prog_nc
save "$dirdata/02_programs.dta", replace


*-----------------------------------------------
* WDI Tables
* !!!! install first: ssc install wbopendata

wbopendata, indicator( /// stata needs 3 / to continue command!
	NY.GDP.PCAP.KD;  /// gdp per cap (constant US$)
    NY.GDP.PCAP.KD.ZG; /// grwoth of gdp pc
    NE.TRD.GNFS.ZS; /// trade as % of gdp
    NE.GDI.TOTL.ZS; /// gross domestic investment %share of GDp
    BN.CAB.XOKA.GD.ZS; /// current account balanace
    SP.DYN.LE00.IN; /// life expectancy
    SE.SEC.ENRR; /// school enrollment (secondary) %
    SI.POV.GINI /// GINI (outcome)
	) long clear

capture destring year, replace

* rename the mess 
rename countrycode        iso
rename ny_gdp_pcap_kd     gdppc
rename ny_gdp_pcap_kd_zg  growth
rename ne_trd_gnfs_zs     trade
rename ne_gdi_totl_zs     inv
rename bn_cab_xoka_gd_zs  cab
rename sp_dyn_le00_in     lifeexp
rename se_sec_enrr        school
rename si_pov_gini        gini

gen lgdp  = ln(gdppc)       // log GDP per person
gen lgdp2 = lgdp^2          // log gdp^2

keep iso year lgdp lgdp2 growth trade inv cab lifeexp school gini
save "$dirdata/03_wdi_small.dta", replace

*--------------------------------------------------
* Merge Datasets
* because this language cant have more than one dataset ://

use "$dirdata/02_programs.dta", clear

merge 1:1 iso year using "$dirdata/03_wdi_small.dta", keep(master match) nogenerate

merge m:1 year using "$dirdata/01_liquidity.dta", keep(master match) nogenerate

keep if year >= 1973
encode iso, gen(cid)
xtset cid year



*-----------------------------
* Instrument

// Instrument
gen iv = prob * liq
label variable iv "Instrument: IMF probability x log liquidity"

// Other versions
gen iv_nc  = prob_nc  * liq

* Outcome ONE YEAR LATER (the paper lags the program by 1 year)
gen y_next = F.$outcome // "forward" it
label variable y_next "Outcome in t+1"

*----------------------------------------
* Summary stats TODO

summarize prog prob liq iv gini lgdp school lifeexp trade growth inv cab


*-----------------------------------------
* First Stage

global controls lgdp school lifeexp trade growth inv cab


// Basic Instrument
gen use1 = !missing(prog, iv, prob) & year <= $lastyear
xtreg prog iv prob i.year if use1, fe vce(cluster cid)
test iv                         // F-test of the instrument
display "Column 1: first-stage F = " r(F)
estimates store fs1


// Instrument with controls
gen use2 = use1 & !missing($controls)
xtreg prog iv prob $controls i.year if use2, fe vce(cluster cid)
test iv
display "Column 2: first-stage F = " r(F)
estimates store fs2






