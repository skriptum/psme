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
* LIQUIDITY

import excel "$dirraw/IMFMonitor_Liquidity.xlsx", sheet("Data") cellrange(A2) clear


keep A H // A = year, H = Liquidity Ratio in pctrr
rename A year 
rename H liqratio

destring year liqratio, replace force // its strill strings
drop if missing(year) 
drop if year < $firstyear // data becomes reiable from here on

gen liq = ln(liqratio)
label variable liq "log IMF liquidity ratio"

// Plot
twoway line liq year, ///
    title("IMF liquidity (log ratio)") xtitle("Year") ytitle("log liquidity")
graph export "$dirfig/fig_liquidity.png", replace

keep year liq
save "$dirdata/01a_liquidity.dta", replace

*-----------------------------------------
* PROGRAMS

import excel "$dirraw/IMFMonitor_Programs_Panel.xlsx", sheet("Data") firstrow clear

// we need a somewhat consisent country code, otherwise the merge doestn work later
rename country_code iso
drop if year < $firstyear // data becomes reiable from here on

// IMF Porgram Var: was under program at least  5 months
gen prog = (IMFm >= 5)
label variable prog "Dummy: IMF program 5+ months"

// also for SBA EFF (non concessional)
gen prog_nc = (nonIMFm >= 5)
label variable prog_nc "NC Dummy: IMF program 5+ months"

// IMF Prbality: 
bysort iso (year): gen cumprog = sum(prog)
bysort iso (year): gen cumprog_nc = sum(prog_nc)

bysort iso (year): gen nyears  = _n

gen prob = cumprog / nyears
label variable prob "IMF probability (share in => 1973)"

gen prob_nc = cumprog_nc / nyears
label variable prob_nc "NC IMF probability (share in => 1973)"

// Little figure to show number of countries
preserve
    collapse (sum) n_in_program = prog, by(year)
    twoway line n_in_program year, title("Countries in an IMF program") ///
        xtitle("Year") ytitle("Number of countries")
	graph export "$dirfig/number_countries.png", replace
restore

keep iso country_name year prob prob_nc prog prog_nc
save "$dirdata/01b_programs.dta", replace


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
rename countrycode         iso
rename ny_gdp_pcap_kd     gdppc
rename ny_gdp_pcap_kd_zg  growth
rename ne_trd_gnfs_zs     trade
rename ne_gdi_totl_zs     inv
rename bn_cab_xoka_gd_zs  cab
rename sp_dyn_le00_in     lifeexp
rename se_sec_enrr        school
rename si_pov_gini        gini

* and label its
label variable iso      "ISO3 country code"
label variable gdppc    "GDP per capita (constant US$)"
label variable growth   "GDP per capita growth (%)"
label variable trade    "Trade (exports + imports), % of GDP"
label variable inv      "Gross capital formation (investment), % of GDP"
label variable cab      "Current account balance, % of GDP"
label variable lifeexp  "Life expectancy at birth (years)"
label variable school   "Secondary school enrollment, gross (%)"
label variable gini     "Gini index (0-100), WDI"

gen lgdp  = ln(gdppc)       // log GDP per person
label variable lgdp "Log Gdp pc"
gen lgdp2 = lgdp^2          // log gdp^2
label variable lgdp2 "Squared Lgdp"

keep iso year lgdp lgdp2 growth trade inv cab lifeexp school gini
save "$dirdata/01c_wdi_small.dta", replace

*---------------------------------------------------------
* World Inequality database 
* alos install first with ssc install wid

wid, indicators(sptinc gptinc) ///
     perc(p0p50 p50p90 p90p100 p99p100 p0p100) ///
     ages(992) pop(j) clear

keep if inrange(year, $firstyear, $lastyear)

// keep countries only: drop subnational (US-CA) and regional aggregates (XX-MER)
keep if strlen(country) == 2

gen vname = ""
replace vname = "sh_b50"  if variable == "sptinc992j" & percentile == "p0p50"
replace vname = "sh_m40"  if variable == "sptinc992j" & percentile == "p50p90"
replace vname = "sh_t10"  if variable == "sptinc992j" & percentile == "p90p100"
replace vname = "sh_t1"   if variable == "sptinc992j" & percentile == "p99p100"
replace vname = "gini_wid" if variable == "gptinc992j" & percentile == "p0p100"
drop if vname == ""

keep country year vname value
reshape wide value, i(country year) j(vname) string
rename value* *


// ISO2 -> ISO3 so it merges with programs + WDI
kountry country, from(iso2c) to(iso3c)
rename _ISO3C_ iso
drop if missing(iso)          // also removes leftover WID aggregates (QB, XF, WO, ...)
drop country

label variable sh_b50   "Bottom 50% pre-tax income share (%), WID"
label variable sh_m40   "Middle 40% pre-tax income share (%), WID"
label variable sh_t10   "Top 10% pre-tax income share (%), WID"
label variable sh_t1    "Top 1% pre-tax income share (%), WID"
label variable gini_wid "Gini pre-tax income (0-100), WID"

order iso year
isid iso year
save "$dirdata/01d_wid.dta", replace
