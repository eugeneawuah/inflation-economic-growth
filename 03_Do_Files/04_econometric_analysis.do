*==========================================================
* PROJECT: Inflation and Economic Growth in Developing
*          Economies: A Nonlinear Panel Data Analysis
* AUTHOR:  Eugene Kwesi Awuah
* PURPOSE: Baseline econometric estimation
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
* SECTION 1: LOAD AND VALIDATE ANALYSIS DATASET
*==========================================================

* 2. Load analysis-ready dataset

use "$clean/WDI_analysis_ready.dta", clear

* 3. Verify panel structure

isid country_id year

xtset country_id year

* 4. Verify complete-case sample

count if baseline_sample == 1

assert r(N) == 2639

* 5. Define control variables

global controls investment trade government pop_growth

* 6. Examine estimation sample structure

xtdescribe if baseline_sample == 1

*==========================================================
* SECTION 2: BASELINE ECONOMETRIC ESTIMATION
*==========================================================

* 7. Model 1: Bivariate pooled OLS

reg growth inflation if baseline_sample == 1, ///
    vce(cluster country_id)

estimates store M1

* 8. Model 2: Pooled OLS with controls

reg growth inflation $controls ///
    if baseline_sample == 1, ///
    vce(cluster country_id)

estimates store M2

* 9. Model 3: Country fixed effects

xtreg growth inflation $controls ///
    if baseline_sample == 1, ///
    fe vce(cluster country_id)

estimates store M3

* 10. Model 4: Two-way fixed effects

xtreg growth inflation $controls i.year ///
    if baseline_sample == 1, ///
    fe vce(cluster country_id)

estimates store M4

* 11. Model 5: Nonlinear two-way fixed effects

xtreg growth c.inflation##c.inflation ///
    $controls i.year ///
    if baseline_sample == 1, ///
    fe vce(cluster country_id)

estimates store M5

* 12. Verify estimation sample

gen byte main_estimation_sample = e(sample)

count if main_estimation_sample == 1

tab baseline_sample main_estimation_sample

*==========================================================
* SECTION 3: NONLINEARITY AND TURNING POINT
*==========================================================

* 13. Test statistical significance of squared inflation

test c.inflation#c.inflation

* 14. Test joint significance of inflation terms

test inflation c.inflation#c.inflation

* 15. Calculate estimated inflation turning point

nlcom (turning_point: ///
    -_b[inflation]/(2*_b[c.inflation#c.inflation]))

* 16. Examine inflation support

summarize inflation if main_estimation_sample == 1, detail

* 17. Estimate marginal effects at selected inflation rates

margins, dydx(inflation) ///
    at(inflation=(0 2 5 10 15 20 30 50 100))

*==========================================================
* SECTION 4: PRELIMINARY MODEL COMPARISON
*==========================================================

* 18. Compare estimated coefficients

estimates table M1 M2 M3 M4 M5, ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    b(%10.5f) se(%10.5f) ///
    stats(N N_clust r2 r2_w)

* 19. Compare statistical significance

estimates table M1 M2 M3 M4 M5, ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    b(%10.5f) star(.10 .05 .01)

* 20. Restore main model

estimates restore M5

* 21. Save main estimation results

estimates save "$tables/Model_5_Baseline_FE.ster", replace
*==========================================================
* SECTION 5: EMPIRICAL SUPPORT AND SHAPE DIAGNOSTICS
*==========================================================

* 22. Restore unrestricted quadratic model

estimates restore M5

* 23. Calculate turning point using full precision

scalar tp_main = ///
    -_b[inflation]/(2*_b[c.inflation#c.inflation])

display "Baseline turning point: " tp_main

* 24. Examine observations above the turning point

count if inflation > tp_main ///
    & main_estimation_sample == 1

list country year inflation growth ///
    if inflation > tp_main ///
    & main_estimation_sample == 1, noobs clean

* 25. Identify countries with inflation above 100%

list country year inflation growth ///
    if inflation > 100 ///
    & main_estimation_sample == 1, noobs clean

* 26. Obtain observed inflation boundaries

quietly summarize inflation ///
    if main_estimation_sample == 1, detail

local lower = r(min)
local upper = r(max)
local p1 = r(p1)
local p99 = r(p99)

* 27. Estimate slopes at observed boundaries

display "Slope at minimum inflation"

lincom inflation + ///
    (2*`lower')*c.inflation#c.inflation

display "Slope at maximum inflation"

lincom inflation + ///
    (2*`upper')*c.inflation#c.inflation

* 28. Estimate slopes within central inflation range

display "Slope at 1st percentile"

lincom inflation + ///
    (2*`p1')*c.inflation#c.inflation

display "Slope at 99th percentile"

lincom inflation + ///
    (2*`p99')*c.inflation#c.inflation

*==========================================================
* SECTION 6: INFLATION SENSITIVITY ANALYSIS
*==========================================================

* 29. Alternative upper inflation restrictions

foreach cutoff in 200 100 50 {

    display "========================================"
    display "Inflation restriction: <= `cutoff'%"
    display "========================================"

    xtreg growth c.inflation##c.inflation ///
        $controls i.year ///
        if baseline_sample == 1 ///
        & inflation <= `cutoff', ///
        fe vce(cluster country_id)

    estimates store R`cutoff'

    * Test quadratic term

    test c.inflation#c.inflation

    * Test joint significance

    test inflation c.inflation#c.inflation

    * Estimate turning point

    nlcom (turning_point: ///
        -_b[inflation]/(2*_b[c.inflation#c.inflation]))

    * Examine observed inflation range

    quietly summarize inflation if e(sample), detail

    local lo = r(min)
    local hi = r(max)

    display "Minimum inflation: " `lo'
    display "Maximum inflation: " `hi'

    * Evaluate slopes at sample boundaries

    lincom inflation + ///
        (2*`lo')*c.inflation#c.inflation

    lincom inflation + ///
        (2*`hi')*c.inflation#c.inflation

    * Marginal effects at relevant inflation rates

    margins, dydx(inflation) ///
        at(inflation=(0 2 5 10 15 20 30 50))
}

*==========================================================
* SECTION 7: WINSORIZATION SENSITIVITY
*==========================================================

* 30. Calculate winsorization boundaries

quietly summarize inflation ///
    if baseline_sample == 1, detail

scalar winsor_lower = r(p1)
scalar winsor_upper = r(p99)

display "Lower winsorization boundary: " winsor_lower
display "Upper winsorization boundary: " winsor_upper

* 31. Generate winsorized inflation variable

gen double inflation_w = inflation

replace inflation_w = winsor_lower ///
    if inflation < winsor_lower ///
    & baseline_sample == 1

replace inflation_w = winsor_upper ///
    if inflation > winsor_upper ///
    & baseline_sample == 1

label variable inflation_w ///
    "Inflation winsorized at 1st and 99th percentiles"

* 32. Verify winsorized inflation distribution

summarize inflation inflation_w ///
    if baseline_sample == 1, detail

* 33. Estimate winsorized quadratic model

xtreg growth c.inflation_w##c.inflation_w ///
    $controls i.year ///
    if baseline_sample == 1, ///
    fe vce(cluster country_id)

estimates store RW

* 34. Test nonlinearity

test c.inflation_w#c.inflation_w

* 35. Test joint significance

test inflation_w c.inflation_w#c.inflation_w

* 36. Estimate turning point

nlcom (turning_point: ///
    -_b[inflation_w]/ ///
    (2*_b[c.inflation_w#c.inflation_w]))

* 37. Estimate marginal effects

margins, dydx(inflation_w) ///
    at(inflation_w=(0 2 5 10 15 20 30 50))

*==========================================================
* SECTION 8: COMPARE SENSITIVITY RESULTS
*==========================================================

* 38. Compare unrestricted and restricted models

estimates table M5 R200 R100 R50, ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    b(%12.7f) se(%12.7f) ///
    stats(N N_clust r2_w)

* 39. Compare statistical significance

estimates table M5 R200 R100 R50, ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    b(%12.7f) star(.10 .05 .01)

* 40. Display winsorized model

estimates replay RW

* 41. Restore unrestricted baseline model

estimates restore M5

display "INFLATION SENSITIVITY ANALYSIS COMPLETED"
*==========================================================
* SECTION 9: FORMAL U-SHAPE DIAGNOSTICS
*==========================================================

* 42. One-sided boundary-slope tests

foreach model in M5 R200 R100 R50 RW {

    estimates restore `model'

    local x inflation

    if "`model'" == "RW" {
        local x inflation_w
    }

    quietly summarize `x' if e(sample), detail

    local lo = r(min)
    local hi = r(max)

    quietly lincom `x' + ///
        (2*`lo')*c.`x'#c.`x'

    scalar t_lower = r(estimate)/r(se)

    quietly lincom `x' + ///
        (2*`hi')*c.`x'#c.`x'

    scalar t_upper = r(estimate)/r(se)

    scalar p_lower_U = ttail(e(df_r), -t_lower)
    scalar p_upper_U = ttail(e(df_r), t_upper)

    scalar p_U = max(p_lower_U, p_upper_U)

    scalar p_lower_IU = ttail(e(df_r), t_lower)
    scalar p_upper_IU = ttail(e(df_r), -t_upper)

    scalar p_IU = max(p_lower_IU, p_upper_IU)

    display "===================================="
    display "Model: `model'"
    display "Lower boundary: " `lo'
    display "Upper boundary: " `hi'
    display "U-shape test p-value: " p_U
    display "Inverted U-shape test p-value: " p_IU
    display "===================================="
}

*==========================================================
* SECTION 10: LINEAR MODEL SENSITIVITY
*==========================================================

* 43. Linear models under inflation restrictions

foreach cutoff in 200 100 50 {

    xtreg growth inflation $controls i.year ///
        if main_estimation_sample == 1 ///
        & inflation <= `cutoff', ///
        fe vce(cluster country_id)

    estimates store L`cutoff'
}

* 44. Linear winsorized inflation model

xtreg growth inflation_w $controls i.year ///
    if main_estimation_sample == 1, ///
    fe vce(cluster country_id)

estimates store LW

* 45. Compare linear sensitivity models

estimates table M4 L200 L100 L50 LW, ///
    keep(inflation inflation_w ///
    investment trade government pop_growth) ///
    b(%10.5f) se(%10.5f) ///
    stats(N N_clust r2_w)

estimates table M4 L200 L100 L50 LW, ///
    keep(inflation inflation_w ///
    investment trade government pop_growth) ///
    b(%10.5f) star(.10 .05 .01)

*==========================================================
* SECTION 11: INFLUENTIAL COUNTRY ANALYSIS
*==========================================================

* 46. Identify high-inflation economies

levelsof country_code ///
    if main_estimation_sample == 1 ///
    & inflation > 100 ///
    & !missing(inflation), local(highinflation) clean

display "`highinflation'"

* 47. Exclude high-inflation countries individually

foreach c of local highinflation {

    display "===================================="
    display "Excluding country: `c'"
    display "===================================="

    xtreg growth c.inflation##c.inflation ///
        $controls i.year ///
        if main_estimation_sample == 1 ///
        & country_code != "`c'", ///
        fe vce(cluster country_id)

    estimates store EX_`c'

    test c.inflation#c.inflation

    nlcom (turning_point: ///
        -_b[inflation]/ ///
        (2*_b[c.inflation#c.inflation]))
}

* 48. Identify all countries with inflation above 100%

gen byte high_inflation_episode = ///
    inflation > 100 ///
    & main_estimation_sample == 1 ///
    & !missing(inflation)

bysort country_id: egen byte high_inflation_country = ///
    max(high_inflation_episode)

label variable high_inflation_country ///
    "Country with inflation above 100% in main sample"

* 49. Exclude all seven high-inflation economies

xtreg growth c.inflation##c.inflation ///
    $controls i.year ///
    if main_estimation_sample == 1 ///
    & high_inflation_country == 0, ///
    fe vce(cluster country_id)

estimates store EX_ALL

test c.inflation#c.inflation

* 50. Compare country exclusion results

estimates table M5 EX_AGO EX_ARG EX_BLR ///
    EX_COD EX_LBN EX_SDN EX_ZWE EX_ALL, ///
    keep(inflation c.inflation#c.inflation) ///
    b(%12.7f) se(%12.7f) ///
    stats(N N_clust r2_w)

estimates table M5 EX_AGO EX_ARG EX_BLR ///
    EX_COD EX_LBN EX_SDN EX_ZWE EX_ALL, ///
    keep(inflation c.inflation#c.inflation) ///
    b(%12.7f) star(.10 .05 .01)

*==========================================================
* SECTION 12: ALTERNATIVE FUNCTIONAL FORM
*==========================================================

* 51. Inverse hyperbolic sine transformation

gen double ihs_inflation = asinh(inflation)

label variable ihs_inflation ///
    "Inverse hyperbolic sine of inflation"

summarize inflation ihs_inflation ///
    if main_estimation_sample == 1, detail

* 52. Estimate transformed inflation model

xtreg growth ihs_inflation ///
    $controls i.year ///
    if main_estimation_sample == 1, ///
    fe vce(cluster country_id)

estimates store IHS

* 53. Marginal effects on original inflation scale

foreach rate in 0 2 5 10 15 20 30 50 100 {

    local multiplier = 1/sqrt(1 + `rate'^2)

    display "Marginal effect at inflation = `rate'%"

    lincom `multiplier'*ihs_inflation
}
* 54. Quadratic transformed inflation model

xtreg growth c.ihs_inflation##c.ihs_inflation ///
    $controls i.year ///
    if main_estimation_sample == 1, ///
    fe vce(cluster country_id)

estimates store IHS_Q

test c.ihs_inflation#c.ihs_inflation

test ihs_inflation c.ihs_inflation#c.ihs_inflation

* 55. Compare transformed specifications

estimates table IHS IHS_Q, ///
    keep(ihs_inflation ///
    c.ihs_inflation#c.ihs_inflation ///
    investment trade government pop_growth) ///
    b(%10.5f) se(%10.5f) ///
    stats(N N_clust r2_w)

* 56. Restore main model

estimates restore M5

display "ADDITIONAL ROBUSTNESS ANALYSIS COMPLETED"
*==========================================================
* SECTION 13: QUADRATIC IHS MODEL DIAGNOSTICS
*==========================================================

* 57. Restore quadratic IHS model

estimates restore IHS_Q

* 58. Turning point on transformed scale

nlcom (turning_point_ihs: ///
    -_b[ihs_inflation]/ ///
    (2*_b[c.ihs_inflation#c.ihs_inflation]))

* 59. Turning point on original inflation scale

nlcom (turning_point_original: ///
    sinh(-_b[ihs_inflation]/ ///
    (2*_b[c.ihs_inflation#c.ihs_inflation])))

* 60. Marginal effects on original inflation scale

foreach rate in -10 -5 -2 0 1 2 5 10 15 20 30 50 100 {

    local z = asinh(`rate')
    local denominator = sqrt(1 + (`rate')^2)

    local a = 1/`denominator'
    local b = 2*`z'/`denominator'

    display "Marginal effect at inflation = `rate'%"

    lincom (`a')*ihs_inflation + ///
        (`b')*c.ihs_inflation#c.ihs_inflation
}

* 61. Formal inverted U-shape test

quietly summarize ihs_inflation if e(sample), detail

local lo = r(min)
local hi = r(max)

quietly lincom ihs_inflation + ///
    (2*`lo')*c.ihs_inflation#c.ihs_inflation

scalar t_lower_ihs = r(estimate)/r(se)

quietly lincom ihs_inflation + ///
    (2*`hi')*c.ihs_inflation#c.ihs_inflation

scalar t_upper_ihs = r(estimate)/r(se)

scalar p_lower_ihs = ttail(e(df_r), t_lower_ihs)

scalar p_upper_ihs = ttail(e(df_r), -t_upper_ihs)

scalar p_IU_ihs = max(p_lower_ihs, p_upper_ihs)

display "Inverted U-shape test p-value: " p_IU_ihs

* 62. Empirical support around turning point

scalar tp_ihs_original = ///
    sinh(-_b[ihs_inflation]/ ///
    (2*_b[c.ihs_inflation#c.ihs_inflation]))

display "Original-scale turning point: " tp_ihs_original

count if inflation < tp_ihs_original ///
    & main_estimation_sample == 1

count if inflation >= tp_ihs_original ///
    & main_estimation_sample == 1

*==========================================================
* SECTION 14: ALTERNATIVE VARIABLE MEASUREMENTS
*==========================================================

* 63. Examine alternative variables

summarize growth gdp_growth inflation ///
    inflation_deflator if main_estimation_sample == 1

misstable summarize gdp_growth inflation_deflator ///
    if main_estimation_sample == 1

* 64. Common sample for alternative inflation measure

gen byte deflator_sample = ///
    main_estimation_sample == 1 ///
    & !missing(inflation_deflator)

count if deflator_sample == 1

* 65. CPI inflation on common sample

xtreg growth c.inflation##c.inflation ///
    $controls i.year ///
    if deflator_sample == 1, ///
    fe vce(cluster country_id)

estimates store CPI_COMMON

* 66. GDP deflator inflation model

xtreg growth ///
    c.inflation_deflator##c.inflation_deflator ///
    $controls i.year ///
    if deflator_sample == 1, ///
    fe vce(cluster country_id)

estimates store DEFLATOR_Q

test c.inflation_deflator#c.inflation_deflator

* 67. Linear GDP deflator inflation model

xtreg growth inflation_deflator ///
    $controls i.year ///
    if deflator_sample == 1, ///
    fe vce(cluster country_id)

estimates store DEFLATOR_L

* 68. Common sample for alternative growth measure

gen byte gdp_sample = ///
    main_estimation_sample == 1 ///
    & !missing(gdp_growth)

count if gdp_sample == 1

* 69. GDP per capita growth on common sample

xtreg growth c.inflation##c.inflation ///
    $controls i.year ///
    if gdp_sample == 1, ///
    fe vce(cluster country_id)

estimates store PC_COMMON

* 70. Aggregate GDP growth model

xtreg gdp_growth c.inflation##c.inflation ///
    $controls i.year ///
    if gdp_sample == 1, ///
    fe vce(cluster country_id)

estimates store GDP_Q

test c.inflation#c.inflation

* 71. Linear aggregate GDP growth model

xtreg gdp_growth inflation ///
    $controls i.year ///
    if gdp_sample == 1, ///
    fe vce(cluster country_id)

estimates store GDP_L

*==========================================================
* SECTION 15: LAGGED INFLATION
*==========================================================

* 72. Verify panel declaration

xtset country_id year

* 73. Generate one-year lagged inflation

gen double inflation_lag = L.inflation

label variable inflation_lag ///
    "Consumer price inflation, one-year lag"

gen byte lag_sample = ///
    main_estimation_sample == 1 ///
    & !missing(inflation_lag)

count if lag_sample == 1

* 74. Contemporaneous model on common lag sample

xtreg growth c.inflation##c.inflation ///
    $controls i.year ///
    if lag_sample == 1, ///
    fe vce(cluster country_id)

estimates store CURRENT_COMMON

* 75. Linear lagged inflation model

xtreg growth inflation_lag ///
    $controls i.year ///
    if lag_sample == 1, ///
    fe vce(cluster country_id)

estimates store LAG_L

* 76. Quadratic lagged inflation model

xtreg growth c.inflation_lag##c.inflation_lag ///
    $controls i.year ///
    if lag_sample == 1, ///
    fe vce(cluster country_id)

estimates store LAG_Q

test c.inflation_lag#c.inflation_lag

test inflation_lag ///
    c.inflation_lag#c.inflation_lag

* 77. Contemporaneous and lagged inflation

xtreg growth inflation inflation_lag ///
    $controls i.year ///
    if lag_sample == 1, ///
    fe vce(cluster country_id)

estimates store CURRENT_LAG

test inflation inflation_lag

lincom inflation + inflation_lag

*==========================================================
* SECTION 16: SAMPLE-PERIOD SENSITIVITY
*==========================================================

* 78. Exclude COVID-19 pandemic years

xtreg growth c.inflation##c.inflation ///
    $controls i.year ///
    if main_estimation_sample == 1 ///
    & !inrange(year, 2020, 2021), ///
    fe vce(cluster country_id)

estimates store NO_COVID

test c.inflation#c.inflation

* 79. Exclude global financial crisis years

xtreg growth c.inflation##c.inflation ///
    $controls i.year ///
    if main_estimation_sample == 1 ///
    & !inrange(year, 2008, 2009), ///
    fe vce(cluster country_id)

estimates store NO_GFC

test c.inflation#c.inflation

* 80. Pre-pandemic sample

xtreg growth c.inflation##c.inflation ///
    $controls i.year ///
    if main_estimation_sample == 1 ///
    & inrange(year, 2000, 2019), ///
    fe vce(cluster country_id)

estimates store PRE_COVID

test c.inflation#c.inflation

* 81. Compare sample-period specifications

estimates table M5 NO_COVID NO_GFC PRE_COVID, ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    b(%12.7f) se(%12.7f) ///
    stats(N N_clust r2_w)

*==========================================================
* SECTION 17: INCOME-GROUP HETEROGENEITY
*==========================================================

* 82. Examine income-group composition

tab income_group if main_estimation_sample == 1

tabstat inflation growth ///
    if main_estimation_sample == 1, ///
    by(income_group) ///
    statistics(n mean sd min p50 max)

* 83. Separate linear income-group regressions

forvalues group = 1/3 {

    display "Income group: `group'"

    xtreg growth inflation ///
        $controls i.year ///
        if main_estimation_sample == 1 ///
        & income_group == `group', ///
        fe vce(cluster country_id)

    estimates store IG_L`group'
}

* 84. Separate quadratic income-group regressions

forvalues group = 1/3 {

    display "Income group: `group'"

    xtreg growth c.inflation##c.inflation ///
        $controls i.year ///
        if main_estimation_sample == 1 ///
        & income_group == `group', ///
        fe vce(cluster country_id)

    estimates store IG_Q`group'

    test c.inflation#c.inflation
}

* 85. Pooled linear interaction model

xtreg growth c.inflation##ib1.income_group ///
    $controls i.year ///
    if main_estimation_sample == 1, ///
    fe vce(cluster country_id)

estimates store IG_INTERACTION_L

* 86. Formal test of linear slope heterogeneity

testparm i.income_group#c.inflation

* 87. Income-group-specific marginal effects

margins income_group, dydx(inflation)

* 88. Pooled quadratic interaction model

xtreg growth ///
    ib1.income_group##c.inflation##c.inflation ///
    $controls i.year ///
    if main_estimation_sample == 1, ///
    fe vce(cluster country_id)

estimates store IG_INTERACTION_Q

* 89. Formal test of nonlinear heterogeneity

testparm i.income_group#c.inflation ///
    i.income_group#c.inflation#c.inflation

* 90. Marginal effects across income groups

margins income_group, dydx(inflation) ///
    at(inflation=(0 2 5 10 15 20 30))

* 91. Compare separate income-group models

estimates table IG_L1 IG_L2 IG_L3, ///
    keep(inflation investment trade ///
    government pop_growth) ///
    b(%12.7f) se(%12.7f) ///
    stats(N N_clust r2_w)

estimates table IG_Q1 IG_Q2 IG_Q3, ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    b(%12.7f) se(%12.7f) ///
    stats(N N_clust r2_w)

* 92. Restore main specification

estimates restore M5

display "EXTENDED ROBUSTNESS AND HETEROGENEITY COMPLETED"
*==========================================================
* SECTION 18: FINAL DIAGNOSTIC CHECKS
*==========================================================

* 93. Restore baseline model

estimates restore M5

* 94. Generate squared inflation

gen double inflation_sq = inflation^2

* 95. Pooled multicollinearity diagnostic

reg growth inflation inflation_sq ///
    $controls i.year ///
    if main_estimation_sample == 1

estat vif

* 96. Center inflation

quietly summarize inflation ///
    if main_estimation_sample == 1

scalar inflation_mean = r(mean)

gen double inflation_centered = ///
    inflation - inflation_mean

gen double inflation_centered_sq = ///
    inflation_centered^2

* 97. Multicollinearity after centering

reg growth inflation_centered ///
    inflation_centered_sq ///
    $controls i.year ///
    if main_estimation_sample == 1

estat vif

* 98. Centered quadratic fixed-effects model

xtreg growth ///
    c.inflation_centered##c.inflation_centered ///
    $controls i.year ///
    if main_estimation_sample == 1, ///
    fe vce(cluster country_id)

estimates store CENTERED_Q

* 99. Recover original-scale turning point

nlcom (turning_point: ///
    inflation_mean - ///
    _b[inflation_centered]/ ///
    (2*_b[c.inflation_centered#c.inflation_centered]))

* 100. Check availability of diagnostic commands

capture which xtserial
if _rc {
    display "xtserial is not installed"
}

capture which xtcsd
if _rc {
    display "xtcsd is not installed"
}

capture which xtscc
if _rc {
    display "xtscc is not installed"
}

*==========================================================
* SECTION 19: DATA QUALITY SENSITIVITY
*==========================================================

* 101. Retain original reported control values

xtreg growth c.inflation##c.inflation ///
    investment_original trade_original ///
    government_original pop_growth i.year ///
    if baseline_sample_original == 1, ///
    fe vce(cluster country_id)

estimates store ORIGINAL_Q

test c.inflation#c.inflation

* 102. Linear model using original values

xtreg growth inflation ///
    investment_original trade_original ///
    government_original pop_growth i.year ///
    if baseline_sample_original == 1, ///
    fe vce(cluster country_id)

estimates store ORIGINAL_L

* 103. Compare quadratic estimates

estimates table M5 ORIGINAL_Q, ///
    keep(inflation c.inflation#c.inflation) ///
    b(%12.7f) se(%12.7f) ///
    stats(N N_clust r2_w)

* 104. Compare linear estimates

estimates table M4 ORIGINAL_L, ///
    keep(inflation) ///
    b(%12.7f) se(%12.7f) ///
    stats(N N_clust r2_w)

* 105. Restore baseline specification

estimates restore M5

display "FINAL PRELIMINARY DIAGNOSTICS COMPLETED"
*==========================================================
* SECTION 20: FINAL PANEL DIAGNOSTICS AND ROBUST INFERENCE
*==========================================================

* 106. Verify panel structure and estimation sample

xtset country_id year

count if main_estimation_sample == 1

assert r(N) == 2639

* 107. Generate year indicators for diagnostic commands

capture drop diag_year_*

quietly tabulate year, generate(diag_year_)

* 108. Wooldridge test for serial correlation
* Linear specification

xtserial growth inflation $controls ///
    diag_year_2-diag_year_25 ///
    if main_estimation_sample == 1

* 109. Wooldridge test for serial correlation
* Quadratic specification

xtserial growth inflation inflation_sq $controls ///
    diag_year_2-diag_year_25 ///
    if main_estimation_sample == 1

* 110. Pesaran CD test
* Linear fixed-effects specification

estimates restore M4

capture noisily xtcsd, pesaran abs

if _rc {
    display "Pesaran CD test failed due to software error"
}

* 111. Pesaran CD test
* Quadratic fixed-effects specification

estimates restore M5

capture noisily xtcsd, pesaran abs

if _rc {
    display "Pesaran CD test failed due to software error"
}

* 112. Driscoll-Kraay standard errors
* Linear specification, lag length 2

xtscc growth inflation $controls ///
    diag_year_2-diag_year_25 ///
    if main_estimation_sample == 1, fe lag(2)

estimates store DK_L2

* 113. Driscoll-Kraay standard errors
* Quadratic specification, lag length 2

xtscc growth inflation inflation_sq $controls ///
    diag_year_2-diag_year_25 ///
    if main_estimation_sample == 1, fe lag(2)

estimates store DK_Q2

test inflation_sq

test inflation inflation_sq

* 114. Driscoll-Kraay quadratic model
* Alternative lag length 1

xtscc growth inflation inflation_sq $controls ///
    diag_year_2-diag_year_25 ///
    if main_estimation_sample == 1, fe lag(1)

estimates store DK_Q1

* 115. Driscoll-Kraay quadratic model
* Alternative lag length 3

xtscc growth inflation inflation_sq $controls ///
    diag_year_2-diag_year_25 ///
    if main_estimation_sample == 1, fe lag(3)

estimates store DK_Q3

* 116. Compare linear estimates

estimates table M4 DK_L2, ///
    keep(inflation $controls) ///
    b(%12.7f) se(%12.7f) stats(N)

* 117. Compare Driscoll-Kraay quadratic estimates

estimates table DK_Q1 DK_Q2 DK_Q3, ///
    keep(inflation inflation_sq $controls) ///
    b(%12.7f) se(%12.7f) stats(N)

* 118. Recover turning point using
* Driscoll-Kraay standard errors

estimates restore DK_Q2

nlcom (turning_point: ///
    -_b[inflation]/(2*_b[inflation_sq]))

* 119. Display baseline quadratic estimates
* For comparison with Driscoll-Kraay estimates

estimates restore M5

estimates replay M5

* 120. Confirm completion

display "FINAL PANEL DIAGNOSTICS COMPLETED"
*==========================================================
* SECTION 21: SAVE ESTIMATION RESULTS
*==========================================================

* 121. List all stored estimation results

estimates dir

* 122. Create folder for stored models

capture mkdir "$tables/Stored_Models"

* 123. Save all stored regression models

quietly estimates dir

local models `r(names)'

foreach model of local models {

    estimates restore `model'

    estimates save ///
        "$tables/Stored_Models/`model'.ster", replace
}

* 124. Save final estimation dataset

estimates restore M5

sort country_id year

compress

save "$clean/WDI_final_estimation.dta", replace

* 125. Verify saved estimation files

dir "$tables/Stored_Models/*"

* 126. Confirm completion

display "ECONOMETRIC ANALYSIS COMPLETED"
