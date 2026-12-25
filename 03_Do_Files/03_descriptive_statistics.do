*==========================================================
* PROJECT: Inflation and Economic Growth in Developing
*          Economies: A Nonlinear Panel Data Analysis
* AUTHOR:  Eugene Kwesi Awuah
* PURPOSE: Descriptive statistics and exploratory analysis
*==========================================================

version 18.0
clear all
set more off

* 1. Define project directories

* Run from the project root (the folder containing 01_Raw_Data).
global root "`c(pwd)'"

global raw "$root/01_Raw_Data"
global clean "$root/02_Cleaned_Data"
global dofiles "$root/03_Do_Files"
global tables "$root/04_Tables"
global figures "$root/05_Figures"

*==========================================================
* SECTION 1: LOAD AND VALIDATE PANEL DATASET
*==========================================================

* 2. Load developing economies dataset

use "$clean/WDI_developing_economies_panel.dta", clear

* 3. Verify dataset structure

isid country_id year

xtset country_id year

assert _N == 3593

describe

*==========================================================
* SECTION 2: MISSING DATA AND ESTIMATION SAMPLE
*==========================================================

* 4. Examine missing observations

misstable summarize growth inflation investment ///
    trade government pop_growth

* 5. Identify complete-case baseline estimation sample

gen byte baseline_sample = !missing(growth, inflation, ///
    investment, trade, government, pop_growth)

label variable baseline_sample "Complete-case baseline sample"

* 6. Examine estimation sample size

tab baseline_sample

count if baseline_sample == 1

* 7. Count economies in the complete-case sample

egen baseline_tag = tag(country_id) if baseline_sample == 1

count if baseline_tag == 1

drop baseline_tag

* 8. Examine sample representation

tab income_group baseline_sample, row

tab year baseline_sample, row

*==========================================================
* SECTION 3: DESCRIPTIVE STATISTICS
*==========================================================

* 9. Summary statistics for the full sample

tabstat growth inflation investment trade government ///
    pop_growth, statistics(n mean sd min p25 p50 p75 max) ///
    columns(statistics) format(%12.3f)

* 10. Summary statistics for complete-case sample

tabstat growth inflation investment trade government ///
    pop_growth if baseline_sample == 1, ///
    statistics(n mean sd min p25 p50 p75 max) ///
    columns(statistics) format(%12.3f)

* 11. Detailed inflation distribution

summarize inflation, detail

summarize inflation if baseline_sample == 1, detail

* 12. Detailed economic growth distribution

summarize growth, detail

*==========================================================
* SECTION 4: EXTREME OBSERVATIONS AND DATA QUALITY
*==========================================================

* 13. Identify the 20 highest inflation observations

preserve

drop if missing(inflation)

gsort -inflation

list country year inflation growth baseline_sample ///
    in 1/20, noobs clean

restore

* 14. Examine alternative inflation thresholds

foreach cutoff in 20 50 100 200 500 1000 {
    display "Inflation above `cutoff' percent"
    count if inflation > `cutoff' & !missing(inflation)
    count if inflation > `cutoff' & baseline_sample == 1
}

* 15. Identify the lowest inflation observations

preserve

drop if missing(inflation)

sort inflation

list country year inflation growth in 1/10, noobs clean

restore

* 16. Identify extreme positive economic growth

preserve

drop if missing(growth)

gsort -growth

list country year growth inflation in 1/10, noobs clean

restore

* 17. Identify extreme negative economic growth

preserve

drop if missing(growth)

sort growth

list country year growth inflation in 1/10, noobs clean

restore

* 18. Investigate zero values in control variables

foreach var in investment trade government {
    display "Zero observations for `var'"
    count if `var' == 0
    list country year `var' if `var' == 0, noobs clean
}

* 19. Restore original sorting

sort country_id year
*==========================================================
* SECTION 5: DATA QUALITY ADJUSTMENTS
*==========================================================

* 20. Examine suspicious Venezuelan observations

list country year growth inflation investment trade ///
    government baseline_sample if country_code == "VEN", ///
    noobs clean

* 21. Preserve original control variables

clonevar investment_original = investment
clonevar trade_original = trade
clonevar government_original = government

* 22. Identify suspicious simultaneous zero values

gen byte suspicious_zero = ///
    country_code == "VEN" & ///
    inrange(year, 2000, 2011) & ///
    investment == 0 & trade == 0 & government == 0

label variable suspicious_zero ///
    "Suspicious simultaneous zero control values"

tab suspicious_zero

* 23. Record affected complete-case observations

count if suspicious_zero == 1 & baseline_sample == 1

* 24. Treat suspicious values as missing

foreach var in investment trade government {
    replace `var' = . if suspicious_zero == 1
}

* 25. Preserve preliminary sample indicator

rename baseline_sample baseline_sample_original

* 26. Reconstruct complete-case sample

gen byte baseline_sample = !missing(growth, inflation, ///
    investment, trade, government, pop_growth)

label variable baseline_sample ///
    "Complete-case sample after data quality adjustments"

* 27. Compare original and adjusted samples

tab baseline_sample_original baseline_sample

count if baseline_sample == 1

* 28. Count economies in adjusted sample

egen baseline_tag = tag(country_id) if baseline_sample == 1

count if baseline_tag == 1

drop baseline_tag

*==========================================================
* SECTION 6: UPDATED DESCRIPTIVE STATISTICS
*==========================================================

* 29. Examine updated missing values

misstable summarize growth inflation investment ///
    trade government pop_growth

* 30. Updated descriptive statistics

tabstat growth inflation investment trade government ///
    pop_growth if baseline_sample == 1, ///
    statistics(n mean sd min p25 p50 p75 max) ///
    columns(statistics) format(%12.3f)

* 31. Updated inflation distribution

summarize inflation if baseline_sample == 1, detail

* 32. Examine complete-case sample representation

tab income_group baseline_sample, row

* 33. Updated inflation threshold diagnostics

foreach cutoff in 20 50 100 200 500 1000 {
    display "Inflation above `cutoff' percent"
    count if inflation > `cutoff' & baseline_sample == 1
}

* 34. Examine remaining observations for Venezuela

list country year growth inflation investment trade ///
    government baseline_sample if country_code == "VEN", ///
    noobs clean

* 35. Examine correlation matrix

pwcorr growth inflation investment trade government ///
    pop_growth if baseline_sample == 1, sig obs

* 36. Examine within-country and between-country variation

xtsum growth inflation investment trade government ///
    pop_growth if baseline_sample == 1

* 37. Verify panel structure

isid country_id year

xtset country_id year

* 38. Save analysis-ready dataset

sort country_id year

compress

save "$clean/WDI_analysis_ready.dta", replace
*==========================================================
* SECTION 7: EXPORT DESCRIPTIVE STATISTICS TABLES
*==========================================================

* 39. Verify output directories

capture mkdir "$tables"
capture mkdir "$figures"

* 40. Export descriptive statistics

preserve

tempname results

postfile `results' str40 variable ///
    double N mean sd median minimum maximum ///
    using "$tables/Table_1_Descriptive_Statistics.dta", replace

foreach var in growth inflation investment trade ///
    government pop_growth {

    quietly summarize `var' if baseline_sample == 1, detail

    post `results' ("`var'") ///
        (r(N)) (r(mean)) (r(sd)) ///
        (r(p50)) (r(min)) (r(max))
}

postclose `results'

use "$tables/Table_1_Descriptive_Statistics.dta", clear

replace variable = "GDP per capita growth" if variable == "growth"
replace variable = "Inflation" if variable == "inflation"
replace variable = "Investment" if variable == "investment"
replace variable = "Trade openness" if variable == "trade"
replace variable = "Government consumption" if variable == "government"
replace variable = "Population growth" if variable == "pop_growth"

format N %9.0f
format mean-maximum %12.3f

list, noobs clean

export excel using ///
    "$tables/Table_1_Descriptive_Statistics.xlsx", ///
    firstrow(variables) replace

restore

* 41. Export correlation matrix

quietly correlate growth inflation investment trade ///
    government pop_growth if baseline_sample == 1

matrix CORR = r(C)

matrix list CORR

putexcel set "$tables/Table_2_Correlation_Matrix.xlsx", replace

putexcel A1 = matrix(CORR), names

putexcel B2:G7, nformat(number_d3)

* 42. Export within and between variation

preserve

tempname variation

postfile `variation' str40 variable ///
    double overall_sd between_sd within_sd ///
    using "$tables/Table_3_Panel_Variation.dta", replace

foreach var in growth inflation investment trade ///
    government pop_growth {

    quietly xtsum `var' if baseline_sample == 1

    post `variation' ("`var'") ///
        (r(sd)) (r(sd_b)) (r(sd_w))
}

postclose `variation'

use "$tables/Table_3_Panel_Variation.dta", clear

format overall_sd-within_sd %12.3f

list, noobs clean

export excel using "$tables/Table_3_Panel_Variation.xlsx", ///
    firstrow(variables) replace

restore
*==========================================================
* SECTION 8: EXPLORATORY FIGURES
*==========================================================

* 43. Set graph appearance

set scheme s2color

* 44. Figure 1: Inflation distribution

histogram inflation if baseline_sample == 1 ///
    & inflation <= 50, ///
    percent width(2) ///
    fcolor(navy%65) lcolor(white) ///
    xtitle("Annual inflation (%)") ///
    ytitle("Percent of displayed observations") ///
    title("Distribution of inflation") ///
    subtitle("Developing economies, 2000-2024") ///
    note("Display restricted to inflation at or below 50%.") ///
    graphregion(color(white)) ///
    plotregion(color(white))

graph export "$figures/Figure_1_Inflation_Distribution.png", ///
    width(2400) replace

graph save "$figures/Figure_1_Inflation_Distribution.gph", ///
    replace

* 45. Figure 2: Inflation and economic growth

twoway ///
    (scatter growth inflation if baseline_sample == 1 ///
    & inflation <= 50, ///
    mcolor(navy%25) msymbol(O) msize(vsmall)) ///
    (qfitci growth inflation if baseline_sample == 1 ///
    & inflation <= 50, ///
    lcolor(maroon) lwidth(medthick)), ///
    xtitle("Annual inflation (%)") ///
    ytitle("Real GDP per capita growth (%)") ///
    title("Inflation and economic growth") ///
    subtitle("Unconditional quadratic relationship") ///
    legend(off) ///
    note("Inflation <= 50%. Shaded area: conventional 95% CI.") ///
    graphregion(color(white)) ///
    plotregion(color(white))

graph export "$figures/Figure_2_Inflation_Growth.png", ///
    width(2400) replace

graph save "$figures/Figure_2_Inflation_Growth.gph", ///
    replace

* 46. Figure 3: Annual median inflation

preserve

keep if baseline_sample == 1

collapse (median) median_inflation=inflation ///
    median_growth=growth, by(year)

twoway connected median_inflation year, ///
    lcolor(navy) mcolor(navy) ///
    lwidth(medthick) msize(small) ///
    xlabel(2000(4)2024) ///
    xtitle("Year") ///
    ytitle("Median annual inflation (%)") ///
    title("Evolution of median inflation") ///
    subtitle("Developing economies, 2000-2024") ///
    graphregion(color(white)) ///
    plotregion(color(white))

graph export "$figures/Figure_3_Median_Inflation.png", ///
    width(2400) replace

graph save "$figures/Figure_3_Median_Inflation.gph", ///
    replace

* 47. Figure 4: Annual median economic growth

twoway connected median_growth year, ///
    lcolor(navy) mcolor(navy) ///
    lwidth(medthick) msize(small) ///
    xlabel(2000(4)2024) ///
    yline(0, lpattern(dash) lcolor(gs10)) ///
    xtitle("Year") ///
    ytitle("Median GDP per capita growth (%)") ///
    title("Evolution of economic growth") ///
    subtitle("Developing economies, 2000-2024") ///
    graphregion(color(white)) ///
    plotregion(color(white))

graph export "$figures/Figure_4_Median_Growth.png", ///
    width(2400) replace

graph save "$figures/Figure_4_Median_Growth.gph", ///
    replace

restore

* 48. Figure 5: Inflation across income groups

graph box inflation if baseline_sample == 1 ///
    & inflation <= 50, ///
    over(income_group) ///
    box(1, fcolor(navy%40) lcolor(navy)) ///
    ytitle("Annual inflation (%)") ///
    title("Inflation across income groups") ///
    subtitle("Developing economies, 2000-2024") ///
    note("Display restricted to inflation at or below 50%.") ///
    graphregion(color(white))

graph export "$figures/Figure_5_Inflation_Income_Groups.png", ///
    width(2400) replace

graph save "$figures/Figure_5_Inflation_Income_Groups.gph", ///
    replace

*==========================================================
* SECTION 9: VERIFY OUTPUT FILES
*==========================================================

* 49. Verify exported tables and figures

dir "$tables/*"
dir "$figures/*"

* 50. Verify analysis dataset

isid country_id year

count if baseline_sample == 1

display "DESCRIPTIVE ANALYSIS COMPLETED SUCCESSFULLY"

*==========================================================
* END OF DO-FILE
*==========================================================
