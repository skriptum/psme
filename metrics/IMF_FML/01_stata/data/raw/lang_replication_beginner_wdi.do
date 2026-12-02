*====================================================================
* Replication of Lang (2021): IMF programs, instrument and first stage
* VERSION WITH WORLD BANK DATA (WDI) instead of Penn World Table
* Beginner version. Run it block by block (select lines, Ctrl+D).
*
* Idea in one sentence:
*   Countries that were often in IMF programs in the past are more
*   likely to be in a program now. This link gets WEAKER when the IMF
*   has a lot of liquid money. We use this to create an instrument.
*
* Instrument = IMF probability  x  log IMF liquidity
*====================================================================

clear all
set more off

* --- 0. Folder with the two IMF Excel files --------------------------
cd "C:/Users/YOURNAME/Documents/imf_project"

* --- Install the package that downloads WDI data (only once) --------
* ssc install wbopendata, replace

* --- Settings you can change ----------------------------------------
global lastyear 2022          // last year used
global outcome  gini          // outcome = Gini coefficient (WDI, 0-100)


*====================================================================
* STEP 1: IMF liquidity (one number per year)
*====================================================================
* Row 1 of the Excel sheet is the header, so we start reading at A2.
* Column A = Year, column H = Liquidity ratio (%)
import excel "IMFMonitor_Liquidity.xlsx", sheet("Data") cellrange(A2) clear

keep A H
rename A year
rename H liqratio
destring year liqratio, replace force
drop if missing(year)

* Natural log, like in the paper
gen liq = ln(liqratio)
label variable liq "log IMF liquidity ratio"

* Picture of liquidity over time (like Figure 2 in the paper)
twoway line liq year if year >= 1973, ///
    title("IMF liquidity (log ratio)") xtitle("Year") ytitle("log liquidity")
graph export "fig_liquidity.png", replace

keep year liq
save liquidity.dta, replace


*====================================================================
* STEP 2: IMF programs (country-year)
*====================================================================
import excel "IMFMonitor_Programs_Panel.xlsx", sheet("Data") firstrow clear

rename country_code iso

* IMFm = number of months in the year with a program.
* The paper counts a country as "in a program" if it was in one
* for at least 5 months of the year.
gen prog = (IMFm >= 5)
label variable prog "In IMF program (5+ months), 0/1"

* Same thing but only non-concessional programs (SBA, EFF)
gen prog_nc = (nonIMFm >= 5)

keep iso country_name year prog prog_nc
save programs.dta, replace


*====================================================================
* STEP 3: World Bank data (WDI) with wbopendata
*====================================================================
* The command downloads the indicators directly from the internet.
*   "long"  = one row per country and year (what we need)
*   "clear" = remove the data currently in memory
*
* Indicators:
*   NY.GDP.PCAP.KD     GDP per capita (constant US$)
*   NY.GDP.PCAP.KD.ZG  GDP per capita growth (%)
*   NE.TRD.GNFS.ZS     Trade (exports + imports) % of GDP
*   NE.GDI.TOTL.ZS     Investment (gross capital formation) % of GDP
*   BN.CAB.XOKA.GD.ZS  Current account balance % of GDP
*   SP.DYN.LE00.IN     Life expectancy at birth
*   SE.SEC.ENRR        Secondary school enrollment, gross (%)
*   SI.POV.GINI        Gini index (0-100)  <- our outcome
wbopendata, indicator(NY.GDP.PCAP.KD; NY.GDP.PCAP.KD.ZG; NE.TRD.GNFS.ZS; ///
    NE.GDI.TOTL.ZS; BN.CAB.XOKA.GD.ZS; SP.DYN.LE00.IN; SE.SEC.ENRR; ///
    SI.POV.GINI) long clear

* Look at the variable names that were created. They are written in
* small letters with "_" instead of "." (e.g. ny_gdp_pcap_kd)
describe

* Make sure year is a number
capture destring year, replace

* Give the variables short, easy names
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
gen lgdp2 = lgdp^2          // its square (Kuznets curve)

keep iso year lgdp lgdp2 growth trade inv cab lifeexp school gini
save wdi_small.dta, replace


*====================================================================
* STEP 4: Put the datasets together
*====================================================================
use programs.dta, clear

* (a) add the WDI variables. keep(master match) = keep every row of the
*     programs file, even if WDI has no data for that country-year
merge 1:1 iso year using wdi_small.dta, keep(master match) nogenerate

* (b) add liquidity: every country gets the same value in a given year
merge m:1 year using liquidity.dta, keep(master match) nogenerate

* (c) we only use 1973 onwards (like the paper)
keep if year >= 1973

* (d) tell Stata it is a panel. iso is text, so make a numeric id first
encode iso, gen(cid)
xtset cid year


*====================================================================
* STEP 5: BUILD THE INSTRUMENT
*====================================================================
* IMF probability = share of years since 1973 the country was in a program
*   Example: in program in 2 of the first 4 years  ->  0.5
*
* sum(prog) is a running total of program years.
* _n counts the years since 1973 for each country.
bysort cid (year): gen cumprog = sum(prog)
bysort cid (year): gen nyears  = _n

gen prob = cumprog / nyears
label variable prob "IMF probability (share of years in program since 1973)"

* Version that does NOT include the current year (robustness check)
gen prob_lag = (cumprog - prog) / (nyears - 1)

* Same for non-concessional programs
bysort cid (year): gen cumprog_nc = sum(prog_nc)
gen prob_nc = cumprog_nc / nyears

* THE INSTRUMENT: probability x liquidity
gen iv = prob * liq
label variable iv "Instrument: IMF probability x log liquidity"

gen iv_lag = prob_lag * liq
gen iv_nc  = prob_nc  * liq

* Outcome ONE YEAR LATER (the paper lags the program by 1 year)
gen y_next = F.$outcome
label variable y_next "Outcome in t+1"


*====================================================================
* STEP 6: LOOK AT THE DATA
*====================================================================
summarize prog prob liq iv gini lgdp school lifeexp trade growth inv cab

* IMPORTANT: the WDI Gini exists only in some years per country.
* See how many observations you really have:
count if !missing(gini)
count if !missing(y_next)

* How many countries are in a program each year?
preserve
    collapse (sum) n_in_program = prog, by(year)
    twoway line n_in_program year, title("Countries in an IMF program") ///
        xtitle("Year") ytitle("Number of countries")
    graph export "fig_countries_in_program.png", replace
restore


*====================================================================
* STEP 7: FIRST STAGE   (Table 1, panel B of the paper)
*====================================================================
* Question: does the instrument predict who is in a program?
*   prog = a1*(prob x liq) + a2*prob + controls + country FE + year FE
*
* "xtreg ..., fe"      = country fixed effects
* "i.year"             = year fixed effects
* "vce(cluster cid)"   = standard errors clustered by country
*
* We do NOT use the lagged Gini here: the WDI Gini has so many gaps that
* we would throw away most of the data. The first stage does not need an
* outcome, so we keep every country-year with the needed variables.

global ineq_controls  lgdp lgdp2 school lifeexp trade
global imf_controls   growth inv cab

* Column 1: no controls
gen use1 = !missing(prog, iv, prob) & year <= $lastyear
xtreg prog iv prob i.year if use1, fe vce(cluster cid)
test iv                         // F-test of the instrument
display "Column 1: first-stage F = " r(F)
estimates store fs1

* Column 2: + inequality controls
gen use2 = use1 & !missing($ineq_controls)
xtreg prog iv prob $ineq_controls i.year if use2, fe vce(cluster cid)
test iv
display "Column 2: first-stage F = " r(F)
estimates store fs2

* Column 3: + IMF controls as well
gen use3 = use2 & !missing($imf_controls)
xtreg prog iv prob $ineq_controls $imf_controls i.year if use3, fe vce(cluster cid)
test iv
display "Column 3: first-stage F = " r(F)
estimates store fs3

* Show the three columns side by side
estimates table fs1 fs2 fs3, keep(iv prob) b(%9.3f) se stats(N)

* What to look for:
*  - NEGATIVE iv coefficient = the more liquidity, the weaker the link
*    between past and present IMF participation.
*  - F > 10 = strong instrument.
* (The paper has -0.276, -0.311, -0.367 and F around 28.)


*====================================================================
* STEP 8: WHAT DOES THE FIRST STAGE MEAN? (like Figure 1)
*====================================================================
* The effect of "prob" on being in a program is:  b(prob) + b(iv) * liq
* Compute it for low, medium and high liquidity (log liquidity runs
* from about 3.5 to 7.1).
xtreg prog iv prob $ineq_controls $imf_controls i.year if use3, fe vce(cluster cid)

lincom prob + 3.5*iv      // low liquidity
lincom prob + 5.0*iv      // medium liquidity
lincom prob + 7.0*iv      // high liquidity


*====================================================================
* STEP 9: IS THE INSTRUMENT STILL STRONG AFTER 2008?
*====================================================================
display "---- 1973-1989 ----"
xtreg prog iv prob $ineq_controls $imf_controls i.year ///
    if use3 & year <= 1989, fe vce(cluster cid)
test iv

display "---- 1990-2008 ----"
xtreg prog iv prob $ineq_controls $imf_controls i.year ///
    if use3 & year >= 1990 & year <= 2008, fe vce(cluster cid)
test iv

display "---- 2009-2022 ----"
xtreg prog iv prob $ineq_controls $imf_controls i.year ///
    if use3 & year >= 2009, fe vce(cluster cid)
test iv
* With the Penn World Table sample the instrument became weak
* after 2009 (positive sign). Check if you see the same here.


*====================================================================
* STEP 10: SIMPLE ROBUSTNESS CHECKS
*====================================================================
* (a) probability WITHOUT the current year
xtreg prog iv_lag prob_lag $ineq_controls $imf_controls i.year ///
    if use3 & !missing(iv_lag), fe vce(cluster cid)
test iv_lag

* (b) only non-concessional programs (SBA, EFF)
xtreg prog_nc iv_nc prob_nc $ineq_controls $imf_controls i.year ///
    if use3, fe vce(cluster cid)
test iv_nc


*====================================================================
* STEP 11: SECOND STAGE (2SLS)   (Table 1, panel A of the paper)
*====================================================================
* Effect of a program in year t on the Gini in year t+1.
* In the brackets: (endogenous variable = instrument).
* Only country-years where the Gini of next year exists can be used.
gen use_ss = use3 & !missing(y_next)
count if use_ss                  // how many observations are left?

* OLS for comparison (biased because countries select into programs)
xtreg y_next prog prob $ineq_controls $imf_controls i.year if use_ss, ///
    fe vce(cluster cid)
estimates store ols

* 2SLS
xtivreg y_next prob $ineq_controls $imf_controls i.year ///
    (prog = iv) if use_ss, fe vce(cluster cid) first
estimates store iv2sls

estimates table ols iv2sls, keep(prog prob) b(%9.4f) se stats(N)

* The paper finds a positive effect of about 1.1 to 1.3 Gini points.
* With the sparse WDI Gini the sample is much smaller, so expect larger
* standard errors. If the first-stage F in this sample is below 10,
* do not trust the 2SLS result.
