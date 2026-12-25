*==========================================================
* PROJECT: INFLATION AND ECONOMIC GROWTH
*          IN DEVELOPING ECONOMIES
*
* AUTHOR: Eugene Kwesi Awuah
*
* DO-FILE: 05_results_export.do
*
* PURPOSE: Export regression tables and econometric figures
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

global models "$tables/Stored_Models"

global controls investment trade government pop_growth

* 2. Load final estimation dataset

use "$clean/WDI_final_estimation.dta", clear

* 3. Verify panel structure

isid country_id year

xtset country_id year

* 4. Verify baseline estimation sample

count if main_estimation_sample == 1

assert r(N) == 2639

* 5. Identify saved estimation files

local files : dir "$models" files "*.ster"

local nmodels : word count `files'

display "Number of saved models: `nmodels'"

assert `nmodels' == 51

* 6. Restore all saved regression models

foreach file of local files {

    local model = upper(subinstr("`file'", ".ster", "", .))

    quietly estimates use "$models/`file'"

    estimates store `model'
}

* 7. Verify restored models

estimates dir

* 8. Verify baseline model

estimates restore M5

estimates replay M5

* 9. Check availability of table export package

capture which esttab

if _rc {
    display "esttab is not installed"
}
else {
    display "esttab is installed"
}

* 10. Confirm initialization

display "RESULTS EXPORT INITIALIZATION COMPLETED"
*==========================================================
* SECTION 2: BASELINE REGRESSION RESULTS
*==========================================================

* 11. Define model-specific fixed-effects indicators

forvalues j = 1/5 {

    estimates restore M`j'

    if `j' <= 2 {
        estadd local country_fe "No", replace
    }
    else {
        estadd local country_fe "Yes", replace
    }

    if `j' <= 3 {
        estadd local year_fe "No", replace
    }
    else {
        estadd local year_fe "Yes", replace
    }

    estadd local clustered_se "Yes", replace

    estimates store M`j'
}

* 12. Define baseline regression table options

local baselineopts ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    order(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    b(6) se(6) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    mtitles("Pooled OLS" "Pooled OLS" ///
    "Country FE" "Two-way FE" "Quadratic FE") ///
    coeflabels( ///
        inflation "Inflation" ///
        c.inflation#c.inflation "Inflation squared" ///
        investment "Investment" ///
        trade "Trade openness" ///
        government "Government consumption" ///
        pop_growth "Population growth") ///
    stats(country_fe year_fe clustered_se ///
        N N_clust r2, ///
        fmt(0 0 0 0 0 4) ///
        labels("Country fixed effects" ///
        "Year fixed effects" ///
        "Country-clustered SE" ///
        "Observations" ///
        "Economies" ///
        "R-squared (within for FE)"))

esttab M1 M2 M3 M4 M5, ///
    `baselineopts' ///
    title("Table 4. Baseline Regression Results") ///
    compress

* 13. Export Table 4 to Word-compatible RTF

esttab M1 M2 M3 M4 M5 ///
    using "$tables/Table_4_Baseline_Regression.rtf", ///
    replace rtf ///
    `baselineopts' ///
    title("Table 4. Baseline Regression Results") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Sample period: 2000-2024." ///
    "Country-clustered standard errors in parentheses." ///
    "Year coefficients and constants are omitted." ///
    "All models use the same estimation sample." ///
    "R-squared refers to ordinary R-squared for pooled OLS and within R-squared for fixed-effects models.")

* 14. Export Table 4 to CSV

esttab M1 M2 M3 M4 M5 ///
    using "$tables/Table_4_Baseline_Regression.csv", ///
    replace csv plain ///
    `baselineopts'

* 15. Verify exported files

dir "$tables/Table_4*"

* 16. Restore baseline quadratic model

estimates restore M5

* 17. Confirm completion

display "TABLE 4 EXPORT COMPLETED"
*==========================================================
* SECTION 3: SENSITIVITY TO EXTREME INFLATION
*==========================================================

* 18. Add model-specific fixed-effects indicators

foreach model in M4 M5 R200 R100 R50 RW ///
    L200 L100 L50 LW {

    estimates restore `model'

    estadd local country_fe "Yes", replace
    estadd local year_fe "Yes", replace
    estadd local clustered_se "Yes", replace

    estimates store `model'
}

* 19. Define common table options

local tableopts ///
    b(6) se(6) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    mtitles("Baseline" "Inflation <= 200%" ///
    "Inflation <= 100%" "Inflation <= 50%" ///
    "Winsorized") ///
    stats(country_fe year_fe clustered_se ///
    N N_clust r2_w, ///
    fmt(0 0 0 0 0 4) ///
    labels("Country fixed effects" ///
    "Year fixed effects" ///
    "Country-clustered SE" ///
    "Observations" ///
    "Economies" ///
    "Within R-squared"))

* 20. Display quadratic sensitivity results

esttab M5 R200 R100 R50 RW, ///
    keep(inflation c.inflation#c.inflation ///
    inflation_w c.inflation_w#c.inflation_w ///
    investment trade government pop_growth) ///
    `tableopts' ///
    title("Table 5A. Quadratic Sensitivity Results") ///
    compress

* 21. Export quadratic sensitivity results to RTF

esttab M5 R200 R100 R50 RW ///
    using "$tables/Table_5A_Quadratic_Sensitivity.rtf", ///
    replace rtf ///
    rename(inflation_w inflation ///
    c.inflation_w#c.inflation_w ///
    c.inflation#c.inflation) ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    order(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    coeflabels( ///
    inflation "Inflation" ///
    c.inflation#c.inflation "Inflation squared" ///
    investment "Investment" ///
    trade "Trade openness" ///
    government "Government consumption" ///
    pop_growth "Population growth") ///
    `tableopts' ///
    title("Table 5A. Quadratic Sensitivity Results") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Sample period: 2000-2024." ///
    "Country-clustered standard errors in parentheses." ///
    "Winsorization is applied at the 1st and 99th percentiles." ///
    "Inflation cutoffs apply to annual CPI inflation." ///
    "All models include country and year fixed effects.")

* 22. Export quadratic sensitivity results to CSV

esttab M5 R200 R100 R50 RW ///
    using "$tables/Table_5A_Quadratic_Sensitivity.csv", ///
    replace csv ///
    rename(inflation_w inflation ///
    c.inflation_w#c.inflation_w ///
    c.inflation#c.inflation) ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    `tableopts'

* 23. Display linear sensitivity results

esttab M4 L200 L100 L50 LW, ///
    keep(inflation inflation_w ///
    investment trade government pop_growth) ///
    `tableopts' ///
    title("Table 5B. Linear Sensitivity Results") ///
    compress

* 24. Export linear sensitivity results to RTF

esttab M4 L200 L100 L50 LW ///
    using "$tables/Table_5B_Linear_Sensitivity.rtf", ///
    replace rtf ///
    rename(inflation_w inflation) ///
    keep(inflation investment trade ///
    government pop_growth) ///
    order(inflation investment trade ///
    government pop_growth) ///
    coeflabels( ///
    inflation "Inflation" ///
    investment "Investment" ///
    trade "Trade openness" ///
    government "Government consumption" ///
    pop_growth "Population growth") ///
    `tableopts' ///
    title("Table 5B. Linear Sensitivity Results") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Sample period: 2000-2024." ///
    "Country-clustered standard errors in parentheses." ///
    "Winsorization is applied at the 1st and 99th percentiles." ///
    "Inflation cutoffs apply to annual CPI inflation." ///
    "All models include country and year fixed effects.")

* 25. Export linear sensitivity results to CSV

esttab M4 L200 L100 L50 LW ///
    using "$tables/Table_5B_Linear_Sensitivity.csv", ///
    replace csv ///
    rename(inflation_w inflation) ///
    keep(inflation investment trade ///
    government pop_growth) ///
    `tableopts'

* 26. Verify exported files

dir "$tables/Table_5*"

* 27. Restore baseline quadratic model

estimates restore M5

* 28. Confirm completion

display "TABLE 5 EXPORT COMPLETED"
*==========================================================
* SECTION 4: ALTERNATIVE FUNCTIONAL FORMS
*==========================================================

* 29. Add fixed-effects indicators

foreach model in M4 M5 IHS IHS_Q {

    estimates restore `model'

    estadd local country_fe "Yes", replace
    estadd local year_fe "Yes", replace
    estadd local clustered_se "Yes", replace

    estimates store `model'
}

* 30. Define common table options

local ihsopts ///
    b(6) se(6) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    mtitles("Linear" "Quadratic" ///
    "IHS linear" "IHS quadratic") ///
    keep(inflation c.inflation#c.inflation ///
    ihs_inflation c.ihs_inflation#c.ihs_inflation ///
    investment trade government pop_growth) ///
    order(inflation c.inflation#c.inflation ///
    ihs_inflation c.ihs_inflation#c.ihs_inflation ///
    investment trade government pop_growth) ///
    coeflabels( ///
    inflation "Inflation" ///
    c.inflation#c.inflation "Inflation squared" ///
    ihs_inflation "IHS inflation" ///
    c.ihs_inflation#c.ihs_inflation ///
    "IHS inflation squared" ///
    investment "Investment" ///
    trade "Trade openness" ///
    government "Government consumption" ///
    pop_growth "Population growth") ///
    stats(country_fe year_fe clustered_se ///
    N N_clust r2_w, ///
    fmt(0 0 0 0 0 4) ///
    labels("Country fixed effects" ///
    "Year fixed effects" ///
    "Country-clustered SE" ///
    "Observations" ///
    "Economies" ///
    "Within R-squared"))

* 31. Display alternative functional form results

esttab M4 M5 IHS IHS_Q, ///
    `ihsopts' ///
    title("Table 6. Alternative Functional Forms") ///
    compress

* 32. Export Table 6 to RTF

esttab M4 M5 IHS IHS_Q ///
    using "$tables/Table_6_Alternative_Functional_Forms.rtf", ///
    replace rtf ///
    `ihsopts' ///
    title("Table 6. Alternative Functional Forms") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Sample period: 2000-2024." ///
    "Country-clustered standard errors in parentheses." ///
    "IHS denotes the inverse hyperbolic sine transformation." ///
    "All models use the same estimation sample." ///
    "Coefficients on transformed inflation are not directly comparable to coefficients on untransformed inflation.")

* 33. Export Table 6 to CSV

esttab M4 M5 IHS IHS_Q ///
    using "$tables/Table_6_Alternative_Functional_Forms.csv", ///
    replace csv ///
    `ihsopts'

* 34. Verify exported files

dir "$tables/Table_6*"

* 35. Restore baseline quadratic model

estimates restore M5

* 36. Confirm completion

display "TABLE 6 EXPORT COMPLETED"
*==========================================================
* SECTION 5: ALTERNATIVE MEASURES OF INFLATION AND GROWTH
*==========================================================

* 37. Add fixed-effects indicators

foreach model in M4 M5 CPI_COMMON DEFLATOR_L ///
    DEFLATOR_Q PC_COMMON GDP_L GDP_Q {

    estimates restore `model'

    estadd local country_fe "Yes", replace
    estadd local year_fe "Yes", replace
    estadd local clustered_se "Yes", replace

    estimates store `model'
}

* 38. Define common table options

local measureopts ///
    b(6) se(6) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    stats(country_fe year_fe clustered_se ///
    N N_clust r2_w, ///
    fmt(0 0 0 0 0 4) ///
    labels("Country fixed effects" ///
    "Year fixed effects" ///
    "Country-clustered SE" ///
    "Observations" ///
    "Economies" ///
    "Within R-squared"))

* 39. Define Table 7A options

local inflationopts ///
    keep(inflation c.inflation#c.inflation ///
    inflation_deflator ///
    c.inflation_deflator#c.inflation_deflator ///
    investment trade government pop_growth) ///
    order(inflation c.inflation#c.inflation ///
    inflation_deflator ///
    c.inflation_deflator#c.inflation_deflator ///
    investment trade government pop_growth) ///
    mtitles("CPI linear" "CPI quadratic" ///
    "Deflator linear" "Deflator quadratic") ///
    coeflabels( ///
    inflation "CPI inflation" ///
    c.inflation#c.inflation "CPI inflation squared" ///
    inflation_deflator "GDP deflator inflation" ///
    c.inflation_deflator#c.inflation_deflator ///
    "GDP deflator inflation squared" ///
    investment "Investment" ///
    trade "Trade openness" ///
    government "Government consumption" ///
    pop_growth "Population growth")

* 40. Display alternative inflation results

esttab M4 CPI_COMMON DEFLATOR_L DEFLATOR_Q, ///
    `measureopts' ///
    `inflationopts' ///
    title("Table 7A. Alternative Measures of Inflation") ///
    compress

* 41. Export Table 7A to RTF

esttab M4 CPI_COMMON DEFLATOR_L DEFLATOR_Q ///
    using "$tables/Table_7A_Alternative_Inflation.rtf", ///
    replace rtf ///
    `measureopts' ///
    `inflationopts' ///
    title("Table 7A. Alternative Measures of Inflation") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Sample period: 2000-2024." ///
    "Country-clustered standard errors in parentheses." ///
    "Inflation is measured using annual CPI inflation or GDP deflator inflation." ///
    "All specifications use the same estimation sample." ///
    "All models include country and year fixed effects.")

* 42. Export Table 7A to CSV

esttab M4 CPI_COMMON DEFLATOR_L DEFLATOR_Q ///
    using "$tables/Table_7A_Alternative_Inflation.csv", ///
    replace csv ///
    `measureopts' ///
    `inflationopts'

* 43. Define Table 7B options

local growthopts ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    order(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    mtitles("Per capita linear" "Per capita quadratic" ///
    "GDP linear" "GDP quadratic") ///
    coeflabels( ///
    inflation "Inflation" ///
    c.inflation#c.inflation "Inflation squared" ///
    investment "Investment" ///
    trade "Trade openness" ///
    government "Government consumption" ///
    pop_growth "Population growth")

* 44. Display alternative growth results

esttab M4 PC_COMMON GDP_L GDP_Q, ///
    `measureopts' ///
    `growthopts' ///
    title("Table 7B. Alternative Measures of Economic Growth") ///
    compress

* 45. Export Table 7B to RTF

esttab M4 PC_COMMON GDP_L GDP_Q ///
    using "$tables/Table_7B_Alternative_Growth.rtf", ///
    replace rtf ///
    `measureopts' ///
    `growthopts' ///
    title("Table 7B. Alternative Measures of Economic Growth") ///
    addnotes( ///
    "Columns 1 and 2 use real GDP per capita growth (%)." ///
    "Columns 3 and 4 use real GDP growth (%)." ///
    "Sample period: 2000-2024." ///
    "Country-clustered standard errors in parentheses." ///
    "All specifications use the same estimation sample." ///
    "All models include country and year fixed effects.")

* 46. Export Table 7B to CSV

esttab M4 PC_COMMON GDP_L GDP_Q ///
    using "$tables/Table_7B_Alternative_Growth.csv", ///
    replace csv ///
    `measureopts' ///
    `growthopts'

* 47. Verify exported files

dir "$tables/Table_7*"

* 48. Restore baseline quadratic model

estimates restore M5

* 49. Confirm completion

display "TABLE 7 EXPORT COMPLETED"
*==========================================================
* SECTION 6: CONTEMPORANEOUS AND LAGGED INFLATION
*==========================================================

* 50. Add fixed-effects indicators

foreach model in CURRENT_COMMON LAG_L LAG_Q CURRENT_LAG {

    estimates restore `model'

    estadd local country_fe "Yes", replace
    estadd local year_fe "Yes", replace
    estadd local clustered_se "Yes", replace

    estimates store `model'
}

* 51. Define common table options

local lagopts ///
    b(6) se(6) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    mtitles("Current quadratic" ///
    "Lagged linear" ///
    "Lagged quadratic" ///
    "Current and lagged") ///
    keep(inflation c.inflation#c.inflation ///
    inflation_lag ///
    c.inflation_lag#c.inflation_lag ///
    investment trade government pop_growth) ///
    order(inflation c.inflation#c.inflation ///
    inflation_lag ///
    c.inflation_lag#c.inflation_lag ///
    investment trade government pop_growth) ///
    coeflabels( ///
    inflation "Current inflation" ///
    c.inflation#c.inflation ///
    "Current inflation squared" ///
    inflation_lag "Lagged inflation" ///
    c.inflation_lag#c.inflation_lag ///
    "Lagged inflation squared" ///
    investment "Investment" ///
    trade "Trade openness" ///
    government "Government consumption" ///
    pop_growth "Population growth") ///
    stats(country_fe year_fe clustered_se ///
    N N_clust r2_w, ///
    fmt(0 0 0 0 0 4) ///
    labels("Country fixed effects" ///
    "Year fixed effects" ///
    "Country-clustered SE" ///
    "Observations" ///
    "Economies" ///
    "Within R-squared"))

* 52. Display contemporaneous and lagged results

esttab CURRENT_COMMON LAG_L LAG_Q CURRENT_LAG, ///
    `lagopts' ///
    title("Table 8. Contemporaneous and Lagged Inflation") ///
    compress

* 53. Export Table 8 to RTF

esttab CURRENT_COMMON LAG_L LAG_Q CURRENT_LAG ///
    using "$tables/Table_8_Contemporaneous_Lagged_Inflation.rtf", ///
    replace rtf ///
    `lagopts' ///
    title("Table 8. Contemporaneous and Lagged Inflation") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Country-clustered standard errors in parentheses." ///
    "Lagged inflation refers to inflation in the previous calendar year." ///
    "All specifications use the same restricted estimation sample." ///
    "All models include country and year fixed effects." ///
    "Lagged observations require consecutive years in the developing-economy panel.")

* 54. Export Table 8 to CSV

esttab CURRENT_COMMON LAG_L LAG_Q CURRENT_LAG ///
    using "$tables/Table_8_Contemporaneous_Lagged_Inflation.csv", ///
    replace csv ///
    `lagopts'

* 55. Verify combined inflation coefficient

estimates restore CURRENT_LAG

lincom inflation + inflation_lag

* 56. Verify exported files

dir "$tables/Table_8*"

* 57. Restore baseline quadratic model

estimates restore M5

* 58. Confirm completion

display "TABLE 8 EXPORT COMPLETED"
*==========================================================
* SECTION 7: INCOME-GROUP HETEROGENEITY
*==========================================================

* 59. Add fixed-effects indicators

foreach model in IG_L1 IG_L2 IG_L3 ///
    IG_Q1 IG_Q2 IG_Q3 ///
    IG_INTERACTION_L IG_INTERACTION_Q {

    estimates restore `model'

    estadd local country_fe "Yes", replace
    estadd local year_fe "Yes", replace
    estadd local clustered_se "Yes", replace

    estimates store `model'
}

* 60. Define common table options

local groupopts ///
    b(6) se(6) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    mtitles("Low income" ///
    "Lower-middle income" ///
    "Upper-middle income") ///
    stats(country_fe year_fe clustered_se ///
    N N_clust r2_w, ///
    fmt(0 0 0 0 0 4) ///
    labels("Country fixed effects" ///
    "Year fixed effects" ///
    "Country-clustered SE" ///
    "Observations" ///
    "Economies" ///
    "Within R-squared"))

* 61. Define linear specification options

local grouplin ///
    keep(inflation investment trade ///
    government pop_growth) ///
    order(inflation investment trade ///
    government pop_growth) ///
    coeflabels( ///
    inflation "Inflation" ///
    investment "Investment" ///
    trade "Trade openness" ///
    government "Government consumption" ///
    pop_growth "Population growth")

* 62. Display linear income-group results

esttab IG_L1 IG_L2 IG_L3, ///
    `groupopts' ///
    `grouplin' ///
    title("Table 9A. Linear Income-Group Regressions") ///
    compress

* 63. Export Table 9A to RTF

esttab IG_L1 IG_L2 IG_L3 ///
    using "$tables/Table_9A_Income_Group_Linear.rtf", ///
    replace rtf ///
    `groupopts' ///
    `grouplin' ///
    title("Table 9A. Linear Income-Group Regressions") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Sample period: 2000-2024." ///
    "Country-clustered standard errors in parentheses." ///
    "Income groups follow historical World Bank classifications." ///
    "Economies may appear in multiple groups over time." ///
    "All models include country and year fixed effects.")

* 64. Export Table 9A to CSV

esttab IG_L1 IG_L2 IG_L3 ///
    using "$tables/Table_9A_Income_Group_Linear.csv", ///
    replace csv ///
    `groupopts' ///
    `grouplin'

* 65. Define quadratic specification options

local groupquad ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    order(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    coeflabels( ///
    inflation "Inflation" ///
    c.inflation#c.inflation "Inflation squared" ///
    investment "Investment" ///
    trade "Trade openness" ///
    government "Government consumption" ///
    pop_growth "Population growth")

* 66. Display quadratic income-group results

esttab IG_Q1 IG_Q2 IG_Q3, ///
    `groupopts' ///
    `groupquad' ///
    title("Table 9B. Quadratic Income-Group Regressions") ///
    compress

* 67. Export Table 9B to RTF

esttab IG_Q1 IG_Q2 IG_Q3 ///
    using "$tables/Table_9B_Income_Group_Quadratic.rtf", ///
    replace rtf ///
    `groupopts' ///
    `groupquad' ///
    title("Table 9B. Quadratic Income-Group Regressions") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Sample period: 2000-2024." ///
    "Country-clustered standard errors in parentheses." ///
    "Income groups follow historical World Bank classifications." ///
    "Economies may appear in multiple groups over time." ///
    "All models include country and year fixed effects.")

* 68. Export Table 9B to CSV

esttab IG_Q1 IG_Q2 IG_Q3 ///
    using "$tables/Table_9B_Income_Group_Quadratic.csv", ///
    replace csv ///
    `groupopts' ///
    `groupquad'

* 69. Verify linear heterogeneity test

estimates restore IG_INTERACTION_L

testparm i.income_group#c.inflation

estadd scalar heterogeneity_p = r(p), replace

estimates store IG_INTERACTION_L

* 70. Verify quadratic heterogeneity test

estimates restore IG_INTERACTION_Q

testparm i.income_group#c.inflation ///
    i.income_group#c.inflation#c.inflation

estadd scalar heterogeneity_p = r(p), replace

estimates store IG_INTERACTION_Q

* 71. Define pooled interaction table options

local interactionopts ///
    b(6) se(6) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    mtitles("Linear interaction" ///
    "Quadratic interaction") ///
    drop(*.year _cons) ///
    nobaselevels noomitted ///
    stats(country_fe year_fe clustered_se ///
    N N_clust r2_w heterogeneity_p, ///
    fmt(0 0 0 0 0 4 4) ///
    labels("Country fixed effects" ///
    "Year fixed effects" ///
    "Country-clustered SE" ///
    "Observations" ///
    "Economies" ///
    "Within R-squared" ///
    "Heterogeneity test p-value"))

* 72. Display pooled interaction results

esttab IG_INTERACTION_L IG_INTERACTION_Q, ///
    `interactionopts' ///
    title("Table 9C. Pooled Income-Group Interactions")

* 73. Export Table 9C to RTF

esttab IG_INTERACTION_L IG_INTERACTION_Q ///
    using "$tables/Table_9C_Income_Group_Interactions.rtf", ///
    replace rtf ///
    `interactionopts' ///
    title("Table 9C. Pooled Income-Group Interactions") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Sample period: 2000-2024." ///
    "Country-clustered standard errors in parentheses." ///
    "Low-income economies constitute the reference group." ///
    "The linear test evaluates equality of inflation slopes." ///
    "The quadratic test jointly evaluates equality of linear and quadratic inflation coefficients." ///
    "All models include country and year fixed effects.")

* 74. Export Table 9C to CSV

esttab IG_INTERACTION_L IG_INTERACTION_Q ///
    using "$tables/Table_9C_Income_Group_Interactions.csv", ///
    replace csv ///
    `interactionopts'

* 75. Verify exported files

dir "$tables/Table_9*"

* 76. Restore baseline quadratic model

estimates restore M5

* 77. Confirm completion

display "TABLE 9 EXPORT COMPLETED"
*==========================================================
* SECTION 8: DRISCOLL-KRAAY ROBUST STANDARD ERRORS
*==========================================================

* 78. Add model-specific indicators

foreach model in M4 M5 DK_L2 DK_Q1 DK_Q2 DK_Q3 {

    estimates restore `model'

    estadd local country_fe "Yes", replace
    estadd local year_fe "Yes", replace
    estadd scalar economies = 133, replace

    if inlist("`model'", "M4", "M5") {

        estadd local se_type "Country-clustered", replace
        estadd local dk_lag "N/A", replace
    }
    else {

        estadd local se_type "Driscoll-Kraay", replace

        if "`model'" == "DK_Q1" {
            estadd local dk_lag "1", replace
        }
        else if "`model'" == "DK_Q3" {
            estadd local dk_lag "3", replace
        }
        else {
            estadd local dk_lag "2", replace
        }
    }

    estimates store `model'
}

* 79. Define common table options

local dkopts ///
    b(6) se(6) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    rename(inflation_sq c.inflation#c.inflation) ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    order(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    mtitles("Clustered linear" ///
    "DK linear (2)" ///
    "Clustered quadratic" ///
    "DK quadratic (1)" ///
    "DK quadratic (2)" ///
    "DK quadratic (3)") ///
    coeflabels( ///
    inflation "Inflation" ///
    c.inflation#c.inflation "Inflation squared" ///
    investment "Investment" ///
    trade "Trade openness" ///
    government "Government consumption" ///
    pop_growth "Population growth") ///
    stats(country_fe year_fe se_type dk_lag ///
    N economies r2_w, ///
    fmt(0 0 0 0 0 0 4) ///
    labels("Country fixed effects" ///
    "Year fixed effects" ///
    "Standard error estimator" ///
    "Driscoll-Kraay lag length" ///
    "Observations" ///
    "Economies" ///
    "Within R-squared"))

* 80. Display Driscoll-Kraay robustness results

esttab M4 DK_L2 M5 DK_Q1 DK_Q2 DK_Q3, ///
    `dkopts' ///
    title("Table 10. Driscoll-Kraay Robustness") ///
    compress

* 81. Export Table 10 to RTF

esttab M4 DK_L2 M5 DK_Q1 DK_Q2 DK_Q3 ///
    using "$tables/Table_10_Driscoll_Kraay.rtf", ///
    replace rtf ///
    `dkopts' ///
    title("Table 10. Driscoll-Kraay Robustness") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Sample period: 2000-2024." ///
    "Standard errors are reported in parentheses." ///
    "DK denotes Driscoll-Kraay standard errors." ///
    "All models include country and year fixed effects." ///
    "All specifications use the same estimation sample." ///
    "Driscoll-Kraay inference is supplementary given the limited time dimension.")

* 82. Export Table 10 to CSV

esttab M4 DK_L2 M5 DK_Q1 DK_Q2 DK_Q3 ///
    using "$tables/Table_10_Driscoll_Kraay.csv", ///
    replace csv ///
    `dkopts'

* 83. Verify quadratic coefficient significance

foreach model in DK_Q1 DK_Q2 DK_Q3 {

    estimates restore `model'

    display "Quadratic coefficient test: `model'"

    test inflation_sq
}

* 84. Verify joint significance

estimates restore DK_Q2

test inflation inflation_sq

* 85. Verify turning point

nlcom (turning_point: ///
    -_b[inflation]/(2*_b[inflation_sq]))

* 86. Verify exported files

dir "$tables/Table_10*"

* 87. Restore baseline quadratic model

estimates restore M5

* 88. Confirm completion

display "TABLE 10 EXPORT COMPLETED"

display "ALL MAIN REGRESSION TABLES COMPLETED"
*==========================================================
* SECTION 9: COUNTRY-EXCLUSION ROBUSTNESS
*==========================================================

* 89. Add fixed-effects indicators

foreach model in M5 EX_AGO EX_ARG EX_BLR ///
    EX_COD EX_LBN EX_SDN EX_ZWE EX_ALL {

    estimates restore `model'

    estadd local country_fe "Yes", replace
    estadd local year_fe "Yes", replace
    estadd local clustered_se "Yes", replace

    estimates store `model'
}

* 90. Define common appendix table options

local exclusionopts ///
    b(6) se(6) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    order(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    coeflabels( ///
    inflation "Inflation" ///
    c.inflation#c.inflation "Inflation squared" ///
    investment "Investment" ///
    trade "Trade openness" ///
    government "Government consumption" ///
    pop_growth "Population growth") ///
    stats(country_fe year_fe clustered_se ///
    N N_clust r2_w, ///
    fmt(0 0 0 0 0 4) ///
    labels("Country fixed effects" ///
    "Year fixed effects" ///
    "Country-clustered SE" ///
    "Observations" ///
    "Economies" ///
    "Within R-squared"))

* 91. Display individual country-exclusion results

esttab M5 EX_AGO EX_ARG EX_BLR EX_COD ///
    EX_LBN EX_SDN EX_ZWE, ///
    `exclusionopts' ///
    mtitles("Baseline" "Angola" "Argentina" ///
    "Belarus" "DR Congo" "Lebanon" ///
    "Sudan" "Zimbabwe") ///
    title("Table A1A. Individual Country Exclusions") ///
    compress

* 92. Export individual exclusions to RTF

esttab M5 EX_AGO EX_ARG EX_BLR EX_COD ///
    EX_LBN EX_SDN EX_ZWE ///
    using "$tables/Table_A1A_Individual_Country_Exclusions.rtf", ///
    replace rtf ///
    `exclusionopts' ///
    mtitles("Baseline" "Angola" "Argentina" ///
    "Belarus" "DR Congo" "Lebanon" ///
    "Sudan" "Zimbabwe") ///
    title("Table A1A. Individual Country Exclusions") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Sample period: 2000-2024." ///
    "Country-clustered standard errors in parentheses." ///
    "Each exclusion removes all observations for the named economy." ///
    "Excluded economies recorded inflation above 100% in the baseline estimation sample." ///
    "All models include country and year fixed effects.")

* 93. Export individual exclusions to CSV

esttab M5 EX_AGO EX_ARG EX_BLR EX_COD ///
    EX_LBN EX_SDN EX_ZWE ///
    using "$tables/Table_A1A_Individual_Country_Exclusions.csv", ///
    replace csv ///
    `exclusionopts' ///
    mtitles("Baseline" "Angola" "Argentina" ///
    "Belarus" "DR Congo" "Lebanon" ///
    "Sudan" "Zimbabwe")

* 94. Display simultaneous country-exclusion results

esttab M5 EX_ALL, ///
    `exclusionopts' ///
    mtitles("Baseline" "Exclude all seven") ///
    title("Table A1B. Simultaneous Country Exclusions")

* 95. Export simultaneous exclusions to RTF

esttab M5 EX_ALL ///
    using "$tables/Table_A1B_Simultaneous_Country_Exclusions.rtf", ///
    replace rtf ///
    `exclusionopts' ///
    mtitles("Baseline" "Exclude all seven") ///
    title("Table A1B. Simultaneous Country Exclusions") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Sample period: 2000-2024." ///
    "Country-clustered standard errors in parentheses." ///
    "Column 2 excludes Angola, Argentina, Belarus, DR Congo, Lebanon, Sudan, and Zimbabwe." ///
    "All observations for these seven economies are excluded." ///
    "All models include country and year fixed effects.")

* 96. Export simultaneous exclusions to CSV

esttab M5 EX_ALL ///
    using "$tables/Table_A1B_Simultaneous_Country_Exclusions.csv", ///
    replace csv ///
    `exclusionopts' ///
    mtitles("Baseline" "Exclude all seven")

* 97. Verify simultaneous exclusion results

estimates restore EX_ALL

test c.inflation#c.inflation

* 98. Verify exported files

dir "$tables/Table_A1*"

* 99. Restore baseline quadratic model

estimates restore M5

* 100. Confirm completion

display "APPENDIX TABLE A1 EXPORT COMPLETED"
*==========================================================
* SECTION 10: SENSITIVITY TO GLOBAL CRISIS PERIODS
*==========================================================

* 101. Add fixed-effects indicators

foreach model in M5 NO_GFC NO_COVID PRE_COVID {

    estimates restore `model'

    estadd local country_fe "Yes", replace
    estadd local year_fe "Yes", replace
    estadd local clustered_se "Yes", replace

    estimates store `model'
}

* 102. Define common table options

local crisisopts ///
    b(6) se(6) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    order(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    mtitles("Baseline" "Exclude GFC" ///
    "Exclude COVID" "Pre-COVID") ///
    coeflabels( ///
    inflation "Inflation" ///
    c.inflation#c.inflation "Inflation squared" ///
    investment "Investment" ///
    trade "Trade openness" ///
    government "Government consumption" ///
    pop_growth "Population growth") ///
    stats(country_fe year_fe clustered_se ///
    N N_clust r2_w, ///
    fmt(0 0 0 0 0 4) ///
    labels("Country fixed effects" ///
    "Year fixed effects" ///
    "Country-clustered SE" ///
    "Observations" ///
    "Economies" ///
    "Within R-squared"))

* 103. Display crisis-period sensitivity results

esttab M5 NO_GFC NO_COVID PRE_COVID, ///
    `crisisopts' ///
    title("Table A2. Sensitivity to Global Crisis Periods") ///
    compress

* 104. Export Appendix Table A2 to RTF

esttab M5 NO_GFC NO_COVID PRE_COVID ///
    using "$tables/Table_A2_Crisis_Period_Sensitivity.rtf", ///
    replace rtf ///
    `crisisopts' ///
    title("Table A2. Sensitivity to Global Crisis Periods") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Country-clustered standard errors in parentheses." ///
    "The baseline sample covers 2000-2024." ///
    "The GFC specification excludes 2008-2009." ///
    "The COVID specification excludes 2020-2021." ///
    "The pre-COVID specification covers 2000-2019." ///
    "All models include country and year fixed effects.")

* 105. Export Appendix Table A2 to CSV

esttab M5 NO_GFC NO_COVID PRE_COVID ///
    using "$tables/Table_A2_Crisis_Period_Sensitivity.csv", ///
    replace csv ///
    `crisisopts'

* 106. Verify quadratic coefficient significance

foreach model in M5 NO_GFC NO_COVID PRE_COVID {

    estimates restore `model'

    display "Quadratic coefficient test: `model'"

    test c.inflation#c.inflation
}

* 107. Verify exported files

dir "$tables/Table_A2*"

* 108. Restore baseline quadratic model

estimates restore M5

* 109. Confirm completion

display "APPENDIX TABLE A2 EXPORT COMPLETED"
*==========================================================
* SECTION 11: SENSITIVITY TO ORIGINAL DATA VALUES
*==========================================================

* 110. Add model-specific indicators

foreach model in M4 ORIGINAL_L M5 ORIGINAL_Q {

    estimates restore `model'

    estadd local country_fe "Yes", replace
    estadd local year_fe "Yes", replace
    estadd local clustered_se "Yes", replace

    if inlist("`model'", "M4", "M5") {
        estadd local data_adjustment "Yes", replace
    }
    else {
        estadd local data_adjustment "No", replace
    }

    estimates store `model'
}

* 111. Define common table options

local originalopts ///
    b(6) se(6) ///
    star(* 0.10 ** 0.05 *** 0.01) ///
    rename(investment_original investment ///
    trade_original trade ///
    government_original government) ///
    keep(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    order(inflation c.inflation#c.inflation ///
    investment trade government pop_growth) ///
    mtitles("Adjusted linear" ///
    "Original linear" ///
    "Adjusted quadratic" ///
    "Original quadratic") ///
    coeflabels( ///
    inflation "Inflation" ///
    c.inflation#c.inflation "Inflation squared" ///
    investment "Investment" ///
    trade "Trade openness" ///
    government "Government consumption" ///
    pop_growth "Population growth") ///
    stats(country_fe year_fe clustered_se ///
    data_adjustment N N_clust r2_w, ///
    fmt(0 0 0 0 0 0 4) ///
    labels("Country fixed effects" ///
    "Year fixed effects" ///
    "Country-clustered SE" ///
    "Data quality adjustment" ///
    "Observations" ///
    "Economies" ///
    "Within R-squared"))

* 112. Display original-data sensitivity results

esttab M4 ORIGINAL_L M5 ORIGINAL_Q, ///
    `originalopts' ///
    title("Table A3. Sensitivity to Original Data Values") ///
    compress

* 113. Export Appendix Table A3 to RTF

esttab M4 ORIGINAL_L M5 ORIGINAL_Q ///
    using "$tables/Table_A3_Original_Data_Sensitivity.rtf", ///
    replace rtf ///
    `originalopts' ///
    title("Table A3. Sensitivity to Original Data Values") ///
    addnotes( ///
    "Dependent variable: Real GDP per capita growth (%)." ///
    "Sample period: 2000-2024." ///
    "Country-clustered standard errors in parentheses." ///
    "Adjusted models treat suspicious simultaneous zero control values as missing." ///
    "Original models retain the values reported in the source dataset." ///
    "The adjustment affects three otherwise complete country-year observations." ///
    "All models include country and year fixed effects.")

* 114. Export Appendix Table A3 to CSV

esttab M4 ORIGINAL_L M5 ORIGINAL_Q ///
    using "$tables/Table_A3_Original_Data_Sensitivity.csv", ///
    replace csv ///
    `originalopts'

* 115. Verify sample sizes

foreach model in M4 ORIGINAL_L M5 ORIGINAL_Q {

    estimates restore `model'

    display "Model: `model'"
    display "Observations: " e(N)
    display "Economies: " e(N_clust)
}

* 116. Verify original quadratic coefficient

estimates restore ORIGINAL_Q

test c.inflation#c.inflation

* 117. Verify exported files

dir "$tables/Table_A3*"

* 118. Restore baseline quadratic model

estimates restore M5

* 119. Confirm completion

display "APPENDIX TABLE A3 EXPORT COMPLETED"
*==========================================================
* SECTION 12: TURNING-POINT ESTIMATES
*==========================================================

* 120. Initialize turning-point results file

tempname tphandle
tempfile tpresults

postfile `tphandle' ///
    str25 model ///
    str40 specification ///
    double turning_point ///
    double standard_error ///
    double ci_lower ///
    double ci_upper ///
    double inflation_min ///
    double inflation_max ///
    double inflation_p1 ///
    double inflation_p99 ///
    double quadratic_p ///
    str15 shape ///
    byte within_range ///
    byte within_central_range ///
    long observations ///
    long below_turning ///
    long above_turning ///
    using "`tpresults'", replace

* 121. Extract turning-point estimates

foreach model in M5 R200 R100 R50 RW IHS_Q {

    estimates restore `model'

    local n = e(N)

    * Reconstruct the original estimation sample

    local sample "main_estimation_sample == 1"

    local x inflation
    local rangevar inflation

    if "`model'" == "M5" {
        local spec "Baseline quadratic"
    }
    else if "`model'" == "R200" {
        local spec "Inflation <= 200%"
        local sample "`sample' & inflation <= 200"
    }
    else if "`model'" == "R100" {
        local spec "Inflation <= 100%"
        local sample "`sample' & inflation <= 100"
    }
    else if "`model'" == "R50" {
        local spec "Inflation <= 50%"
        local sample "`sample' & inflation <= 50"
    }
    else if "`model'" == "RW" {
        local spec "Winsorized inflation"
        local x inflation_w
        local rangevar inflation_w
    }
    else if "`model'" == "IHS_Q" {
        local spec "IHS quadratic"
        local x ihs_inflation
    }

    * Verify reconstructed estimation sample

    quietly count if `sample'

    local actual_n = r(N)

    display "Model: `model'"
    display "Stored observations: `n'"
    display "Reconstructed observations: `actual_n'"

    assert `actual_n' == `n'

    * Identify quadratic coefficient

    local q "c.`x'#c.`x'"

    * Identify curvature on the model's regressor scale.
    * This describes the fitted quadratic, not evidence of a
    * U-shape within the observed inflation range (see Table A5).
    * For IHS_Q, curvature is on the transformed inflation scale.

    local curvature "Convex"

    if _b[`q'] < 0 {
        local curvature "Concave"
    }

    * Test quadratic coefficient

    quietly test `q'

    local qp = r(p)

    * Calculate turning point on inflation scale

    if "`model'" == "IHS_Q" {

        quietly nlcom ///
            (turning_point: ///
            sinh(-_b[`x']/(2*_b[`q'])))
    }
    else {

        quietly nlcom ///
            (turning_point: ///
            -_b[`x']/(2*_b[`q']))
    }

    matrix TP_b = r(b)
    matrix TP_V = r(V)

    local tp = TP_b[1,1]
    local se = sqrt(TP_V[1,1])

    local lb = `tp' - invnormal(0.975)*`se'
    local ub = `tp' + invnormal(0.975)*`se'

    * Identify observed inflation range

    quietly summarize `rangevar' ///
        if `sample', detail

    local xmin = r(min)
    local xmax = r(max)
    local p1 = r(p1)
    local p99 = r(p99)

    * Determine distributional support

    local inside = ///
        inrange(`tp', `xmin', `xmax')

    local central = ///
        inrange(`tp', `p1', `p99')

    * Count observations below turning point

    quietly count if (`sample') & ///
        `rangevar' < `tp'

    local below = r(N)

    * Count observations at or above turning point

    quietly count if (`sample') & ///
        `rangevar' >= `tp' & ///
        !missing(`rangevar')

    local above = r(N)

    * Verify observation counts

    display "Turning point: `tp'"
    display "Below turning point: `below'"
    display "At or above turning point: `above'"

    assert `below' + `above' == `n'

    * Store results

    post `tphandle' ///
        ("`model'") ///
        ("`spec'") ///
        (`tp') ///
        (`se') ///
        (`lb') ///
        (`ub') ///
        (`xmin') ///
        (`xmax') ///
        (`p1') ///
        (`p99') ///
        (`qp') ///
        ("`curvature'") ///
        (`inside') ///
        (`central') ///
        (`n') ///
        (`below') ///
        (`above')
}

   

* 122. Close results file

postclose `tphandle'

* 123. Load turning-point results

preserve

use "`tpresults'", clear

* 124. Calculate percentages on either side

gen double pct_below = ///
    100*below_turning/observations

gen double pct_above = ///
    100*above_turning/observations

* 125. Label variables

label variable model "Stored model"
label variable specification "Model specification"

label variable turning_point ///
    "Estimated turning point (%)"

label variable standard_error ///
    "Delta-method standard error"

label variable ci_lower ///
    "Lower 95% confidence limit"

label variable ci_upper ///
    "Upper 95% confidence limit"

label variable inflation_min ///
    "Minimum observed inflation"

label variable inflation_max ///
    "Maximum observed inflation"

label variable inflation_p1 ///
    "First percentile of inflation"

label variable inflation_p99 ///
    "99th percentile of inflation"

label variable quadratic_p ///
    "Quadratic coefficient p-value"

label variable shape ///
    "Fitted curvature on regressor scale"

label variable within_range ///
    "Turning point within observed range"

label variable within_central_range ///
    "Turning point within p1-p99 range"

label variable observations ///
    "Estimation observations"

label variable below_turning ///
    "Observations below turning point"

label variable above_turning ///
    "Observations at or above turning point"

label variable pct_below ///
    "Percentage below turning point"

label variable pct_above ///
    "Percentage at or above turning point"

* 126. Apply value labels

label define tp_yesno 0 "No" 1 "Yes", replace

label values within_range tp_yesno

label values within_central_range tp_yesno

* 127. Format results

format turning_point standard_error ///
    ci_lower ci_upper ///
    inflation_min inflation_max ///
    inflation_p1 inflation_p99 %12.4f

format quadratic_p %9.4f

format pct_below pct_above %9.2f

* 128. Verify turning-point estimates

list specification turning_point ///
    standard_error ci_lower ci_upper ///
    quadratic_p shape, noobs clean

* 129. Verify observed-range support

list specification inflation_min ///
    inflation_max within_range ///
    within_central_range, noobs clean

* 130. Verify distributional support

list specification observations ///
    below_turning above_turning ///
    pct_below pct_above, noobs clean

* 131. Validate results

assert _N == 6

assert below_turning + above_turning ///
    == observations

assert abs(pct_below + pct_above - 100) ///
    < 0.00001

* 132. Save turning-point results dataset

save "$tables/Table_A4_Turning_Point_Estimates.dta", ///
    replace

* 133. Export turning-point results to Excel

export excel using ///
    "$tables/Table_A4_Turning_Point_Estimates.xlsx", ///
    firstrow(varlabels) replace

* 134. Export turning-point results to CSV

export delimited using ///
    "$tables/Table_A4_Turning_Point_Estimates.csv", ///
    replace

* 135. Restore estimation dataset

restore

* 136. Verify exported files

dir "$tables/Table_A4*"

* 137. Restore baseline quadratic model

estimates restore M5

* 138. Confirm completion

display "APPENDIX TABLE A4 EXPORT COMPLETED"
*==========================================================
* SECTION 13: FORMAL U-SHAPE AND INVERTED U-SHAPE TESTS
*==========================================================

* 139. Initialize shape-test results file

tempname shapehandle
tempfile shaperesults

postfile `shapehandle' ///
    str25 model ///
    str45 specification ///
    double lower_bound ///
    double upper_bound ///
    double slope_lower ///
    double se_lower ///
    double slope_upper ///
    double se_upper ///
    double p_u_shape ///
    double p_inverted_u ///
    double quadratic_p ///
    long observations ///
    long economies ///
    using "`shaperesults'", replace

* 140. Extract formal shape-test results

foreach model in M5 M5_CENTRAL R200 R100 R50 RW IHS_Q {

    local storedmodel "`model'"

    if "`model'" == "M5_CENTRAL" {
        local storedmodel "M5"
    }

    estimates restore `storedmodel'

    local n = e(N)
    local groups = e(N_clust)
    local df = e(df_r)

    local sample "main_estimation_sample == 1"

    local x inflation
    local rangevar inflation

    if "`model'" == "M5" {
        local spec "Baseline: full range"
    }
    else if "`model'" == "M5_CENTRAL" {
        local spec "Baseline: p1-p99 range"
    }
    else if "`model'" == "R200" {
        local spec "Inflation <= 200%"
        local sample "`sample' & inflation <= 200"
    }
    else if "`model'" == "R100" {
        local spec "Inflation <= 100%"
        local sample "`sample' & inflation <= 100"
    }
    else if "`model'" == "R50" {
        local spec "Inflation <= 50%"
        local sample "`sample' & inflation <= 50"
    }
    else if "`model'" == "RW" {
        local spec "Winsorized inflation"
        local x inflation_w
        local rangevar inflation_w
    }
    else if "`model'" == "IHS_Q" {
        local spec "IHS quadratic"
        local x ihs_inflation
    }

    * Verify reconstructed estimation sample

    quietly count if `sample'

    local actual_n = r(N)

    assert `actual_n' == `n'

    * Identify observed inflation bounds

    quietly summarize `rangevar' ///
        if `sample', detail

    local lower = r(min)
    local upper = r(max)

    if "`model'" == "M5_CENTRAL" {
        local lower = r(p1)
        local upper = r(p99)
    }

    * Identify quadratic coefficient

    local q "c.`x'#c.`x'"

    quietly test `q'

    local qp = r(p)

    * Calculate marginal effects at both endpoints
    * For IHS, apply the chain rule

    if "`model'" == "IHS_Q" {

        local zl = asinh(`lower')
        local zu = asinh(`upper')

        local al = 1/sqrt(1+(`lower')^2)
        local bl = 2*`zl'/sqrt(1+(`lower')^2)

        local au = 1/sqrt(1+(`upper')^2)
        local bu = 2*`zu'/sqrt(1+(`upper')^2)
    }
    else {

        local al = 1
        local bl = 2*`lower'

        local au = 1
        local bu = 2*`upper'
    }

    * Lower endpoint marginal effect

    quietly lincom ///
        (`al')*`x' + (`bl')*`q'

    local sl = r(estimate)
    local sel = r(se)

    local tl = `sl'/`sel'

    * Upper endpoint marginal effect

    quietly lincom ///
        (`au')*`x' + (`bu')*`q'

    local su = r(estimate)
    local seu = r(se)

    local tu = `su'/`seu'

    * One-sided p-values for U-shaped relationship
    * Lower slope negative; upper slope positive

    local p_lower_negative = ///
        ttail(`df', -(`tl'))

    local p_upper_positive = ///
        ttail(`df', `tu')

    local pu = max(`p_lower_negative', ///
        `p_upper_positive')

    * One-sided p-values for inverted U-shape
    * Lower slope positive; upper slope negative

    local p_lower_positive = ///
        ttail(`df', `tl')

    local p_upper_negative = ///
        ttail(`df', -(`tu'))

    local pinv = max(`p_lower_positive', ///
        `p_upper_negative')

    * Display verification results

    display "Model: `model'"
    display "Lower inflation bound: `lower'"
    display "Upper inflation bound: `upper'"
    display "Lower endpoint slope: `sl'"
    display "Upper endpoint slope: `su'"
    display "U-shape p-value: `pu'"
    display "Inverted U-shape p-value: `pinv'"

    * Store results

    post `shapehandle' ///
        ("`model'") ///
        ("`spec'") ///
        (`lower') ///
        (`upper') ///
        (`sl') ///
        (`sel') ///
        (`su') ///
        (`seu') ///
        (`pu') ///
        (`pinv') ///
        (`qp') ///
        (`n') ///
        (`groups')
}

* 141. Close results file

postclose `shapehandle'

* 142. Load shape-test results

preserve

use "`shaperesults'", clear

* 143. Identify statistically supported shapes

gen str25 supported_shape = "Neither"

replace supported_shape = "U-shaped" ///
    if p_u_shape < 0.05

replace supported_shape = "Inverted U-shaped" ///
    if p_inverted_u < 0.05

* 144. Label variables

label variable model "Stored model"

label variable specification ///
    "Model specification"

label variable lower_bound ///
    "Lower inflation bound (%)"

label variable upper_bound ///
    "Upper inflation bound (%)"

label variable slope_lower ///
    "Marginal effect at lower bound"

label variable se_lower ///
    "Standard error at lower bound"

label variable slope_upper ///
    "Marginal effect at upper bound"

label variable se_upper ///
    "Standard error at upper bound"

label variable p_u_shape ///
    "One-sided U-shape test p-value"

label variable p_inverted_u ///
    "One-sided inverted U-shape test p-value"

label variable quadratic_p ///
    "Quadratic coefficient p-value"

label variable observations ///
    "Estimation observations"

label variable economies ///
    "Number of economies"

label variable supported_shape ///
    "Shape supported at 5% level"

* 145. Format results

format lower_bound upper_bound %12.4f

format slope_lower se_lower ///
    slope_upper se_upper %12.6f

format p_u_shape p_inverted_u ///
    quadratic_p %10.6f

* 146. Verify endpoint slopes

list specification lower_bound ///
    upper_bound slope_lower slope_upper, ///
    noobs clean

* 147. Verify formal shape tests

list specification p_u_shape ///
    p_inverted_u quadratic_p ///
    supported_shape, noobs clean

* 148. Validate results

assert _N == 7

assert inrange(p_u_shape, 0, 1)

assert inrange(p_inverted_u, 0, 1)

assert lower_bound < upper_bound

assert slope_lower < 0 & slope_upper > 0 ///
    if supported_shape == "U-shaped"

assert slope_lower > 0 & slope_upper < 0 ///
    if supported_shape == "Inverted U-shaped"

* 149. Save results dataset

save "$tables/Table_A5_Formal_Shape_Tests.dta", ///
    replace

* 150. Export results to Excel

export excel using ///
    "$tables/Table_A5_Formal_Shape_Tests.xlsx", ///
    firstrow(varlabels) replace

* 151. Export results to CSV

export delimited using ///
    "$tables/Table_A5_Formal_Shape_Tests.csv", ///
    replace

* 152. Restore estimation dataset

restore

* 153. Verify exported files

dir "$tables/Table_A5*"

* 154. Restore baseline quadratic model

estimates restore M5

* 155. Confirm completion

display "APPENDIX TABLE A5 EXPORT COMPLETED"
*==========================================================
* SECTION 14: MARGINAL EFFECTS OF INFLATION
*==========================================================

* 156. Initialize marginal-effects results file

tempname mehandle
tempfile meresults

postfile `mehandle' ///
    str25 model ///
    str40 specification ///
    double inflation_rate ///
    double marginal_effect ///
    double standard_error ///
    double t_statistic ///
    double p_value ///
    double ci_lower ///
    double ci_upper ///
    double inflation_min ///
    double inflation_max ///
    long observations ///
    long economies ///
    using "`meresults'", replace

* 157. Extract marginal effects

foreach model in M4 M5 R200 R100 R50 RW IHS IHS_Q {

    estimates restore `model'

    local n = e(N)
    local groups = e(N_clust)
    local df = e(df_r)

    local sample "main_estimation_sample == 1"

    local x inflation
    local rangevar inflation
    local quadratic = 1
    local transformed = 0

    * Identify model specifications

    if "`model'" == "M4" {
        local spec "Baseline linear"
        local quadratic = 0
    }
    else if "`model'" == "M5" {
        local spec "Baseline quadratic"
    }
    else if "`model'" == "R200" {
        local spec "Inflation <= 200%"
        local sample "`sample' & inflation <= 200"
    }
    else if "`model'" == "R100" {
        local spec "Inflation <= 100%"
        local sample "`sample' & inflation <= 100"
    }
    else if "`model'" == "R50" {
        local spec "Inflation <= 50%"
        local sample "`sample' & inflation <= 50"
    }
    else if "`model'" == "RW" {
        local spec "Winsorized quadratic"
        local x inflation_w
        local rangevar inflation_w
    }
    else if "`model'" == "IHS" {
        local spec "Linear IHS"
        local x ihs_inflation
        local quadratic = 0
        local transformed = 1
    }
    else if "`model'" == "IHS_Q" {
        local spec "Quadratic IHS"
        local x ihs_inflation
        local transformed = 1
    }

    * Verify reconstructed estimation sample

    quietly count if `sample'

    local actual_n = r(N)

    assert `actual_n' == `n'

    * Identify observed inflation range

    quietly summarize `rangevar' if `sample'

    local xmin = r(min)
    local xmax = r(max)

    local q "c.`x'#c.`x'"

    display "Calculating marginal effects: `model'"

    * Evaluate marginal effects at selected inflation rates

    foreach rate in -10 -5 -2 0 1 2 5 10 15 20 30 40 50 100 {

        * Avoid evaluation outside observed range

        if inrange(`rate', `xmin', `xmax') {

            local a = 1
            local b = 2*(`rate')

            * Apply chain rule for IHS models

            if `transformed' == 1 {

                local z = asinh(`rate')

                local denominator = ///
                    sqrt(1+(`rate')^2)

                local a = 1/`denominator'

                local b = 2*`z'/`denominator'
            }

            * Calculate marginal effect

            if `quadratic' == 1 {

                quietly lincom ///
                    (`a')*`x' + (`b')*`q'
            }
            else {

                quietly lincom (`a')*`x'
            }

            local me = r(estimate)
            local se = r(se)

            local t = `me'/`se'

            local p = 2*ttail(`df', abs(`t'))

            local critical = invttail(`df', 0.025)

            local lb = `me' - `critical'*`se'
            local ub = `me' + `critical'*`se'

            * Store marginal-effects results

            post `mehandle' ///
                ("`model'") ///
                ("`spec'") ///
                (`rate') ///
                (`me') ///
                (`se') ///
                (`t') ///
                (`p') ///
                (`lb') ///
                (`ub') ///
                (`xmin') ///
                (`xmax') ///
                (`n') ///
                (`groups')
        }
    }
}

* 158. Close results file

postclose `mehandle'

* 159. Load marginal-effects results

preserve

use "`meresults'", clear

* 160. Generate significance indicators

gen str3 significance = ""

replace significance = "*" ///
    if p_value < 0.10

replace significance = "**" ///
    if p_value < 0.05

replace significance = "***" ///
    if p_value < 0.01

* 161. Identify statistically significant direction

gen str25 effect_direction = "Insignificant"

replace effect_direction = "Negative" ///
    if marginal_effect < 0 & p_value < 0.05

replace effect_direction = "Positive" ///
    if marginal_effect > 0 & p_value < 0.05

* 162. Label variables

label variable model "Stored model"

label variable specification ///
    "Model specification"

label variable inflation_rate ///
    "Inflation rate (%)"

label variable marginal_effect ///
    "Marginal effect of inflation"

label variable standard_error ///
    "Standard error"

label variable t_statistic ///
    "t-statistic"

label variable p_value ///
    "Two-sided p-value"

label variable ci_lower ///
    "Lower 95% confidence limit"

label variable ci_upper ///
    "Upper 95% confidence limit"

label variable inflation_min ///
    "Minimum observed inflation"

label variable inflation_max ///
    "Maximum observed inflation"

label variable observations ///
    "Estimation observations"

label variable economies ///
    "Number of economies"

label variable significance ///
    "Statistical significance"

label variable effect_direction ///
    "Effect direction at 5% level"

* 163. Format marginal-effects results

format inflation_rate %9.2f

format marginal_effect standard_error ///
    ci_lower ci_upper %12.6f

format t_statistic %10.4f

format p_value %10.6f

format inflation_min inflation_max %12.4f

* 164. Verify baseline quadratic marginal effects

list inflation_rate marginal_effect ///
    standard_error p_value ///
    ci_lower ci_upper ///
    if model == "M5", noobs clean

* 165. Verify marginal effects at 10% inflation

list specification marginal_effect ///
    standard_error p_value significance ///
    if inflation_rate == 10, noobs clean

* 166. Verify marginal effects at 20% inflation

list specification marginal_effect ///
    standard_error p_value significance ///
    if inflation_rate == 20, noobs clean

* 167. Verify marginal effects at 30% inflation

list specification marginal_effect ///
    standard_error p_value significance ///
    if inflation_rate == 30, noobs clean

* 168. Verify IHS quadratic marginal effects

list inflation_rate marginal_effect ///
    standard_error p_value ///
    effect_direction ///
    if model == "IHS_Q", noobs clean

* 169. Validate marginal-effects results

isid model inflation_rate

assert _N == 106

assert inrange(p_value, 0, 1)

assert standard_error > 0 & ///
    !missing(standard_error)

assert ci_lower <= marginal_effect

assert ci_upper >= marginal_effect

assert inrange(inflation_rate, ///
    inflation_min, inflation_max)

tabulate model

tabulate model effect_direction

* 170. Save marginal-effects dataset

save "$tables/Table_A6_Marginal_Effects.dta", ///
    replace

* 171. Export marginal effects to Excel

export excel using ///
    "$tables/Table_A6_Marginal_Effects.xlsx", ///
    firstrow(varlabels) replace

* 172. Export marginal effects to CSV

export delimited using ///
    "$tables/Table_A6_Marginal_Effects.csv", ///
    replace

* 173. Restore estimation dataset

restore

* 174. Verify exported files

dir "$tables/Table_A6*"

* 175. Restore baseline quadratic model

estimates restore M5

* 176. Confirm completion

display "APPENDIX TABLE A6 EXPORT COMPLETED"
*==========================================================
* SECTION 15: ECONOMETRIC DIAGNOSTICS
*==========================================================

* 177. Initialize diagnostic results file

tempname diaghandle
tempfile diagresults

postfile `diaghandle' ///
    str40 diagnostic ///
    str40 specification ///
    double statistic ///
    double df1 ///
    double df2 ///
    double p_value ///
    str60 conclusion ///
    using "`diagresults'", replace

* 178. Calculate pooled VIF diagnostics automatically

* VIF_j = 1/(1-R_j^2), where R_j^2 comes from regressing
* regressor j on all other regressors, including year indicators.
* This matches the pooled diagnostic in 04_econometric_analysis.do;
* country fixed effects are not included in these VIF calculations.

unab yearvars : diag_year_2-diag_year_25

foreach form in original centered {

    if "`form'" == "original" {
        local spec "Original quadratic"
        local first inflation
        local square inflation_sq
    }
    else {
        local spec "Centered quadratic"
        local first inflation_centered
        local square inflation_centered_sq
    }

    local regressors "`first' `square' $controls `yearvars'"
    local nreg : word count `regressors'
    local total = 0

    foreach v of local regressors {

        local others : list regressors - v

        quietly regress `v' `others' ///
            if main_estimation_sample == 1

        assert e(N) == 2639

        local vif = 1/(1-e(r2))
        assert !missing(`vif')
        local total = `total' + `vif'

        if "`v'" == "`first'" {
            local vif_first = `vif'
        }
        if "`v'" == "`square'" {
            local vif_square = `vif'
        }
    }

    local mean_vif = `total'/`nreg'

    post `diaghandle' ///
        ("Mean VIF") ("`spec'") ///
        (`mean_vif') (.) (.) (.) ///
        ("Mean pooled VIF, including year indicators")

    local msg "Below heuristic threshold of 10"
    if `vif_first' >= 10 {
        local msg "At or above heuristic threshold of 10"
    }

    post `diaghandle' ///
        ("Inflation VIF") ("`spec'") ///
        (`vif_first') (.) (.) (.) ///
        ("`msg'")

    local msg "Below heuristic threshold of 10"
    if `vif_square' >= 10 {
        local msg "At or above heuristic threshold of 10"
    }

    post `diaghandle' ///
        ("Inflation squared VIF") ("`spec'") ///
        (`vif_square') (.) (.) (.) ///
        ("`msg'")
}

* 179. Calculate Wooldridge serial-correlation tests

foreach form in linear quadratic {

    if "`form'" == "linear" {
        local spec "Baseline linear"
        local terms inflation
    }
    else {
        local spec "Baseline quadratic"
        local terms inflation inflation_sq
    }

    xtserial growth `terms' $controls `yearvars' ///
        if main_estimation_sample == 1

    local f = r(F)
    local df1 = r(df)
    local df2 = r(df_r)
    local p = r(p)

    assert !missing(`f', `df1', `df2', `p')

    local msg "Fail to reject no first-order serial correlation"
    if `p' < 0.05 {
        local msg "Reject no first-order serial correlation at 5%"
    }

    post `diaghandle' ///
        ("Wooldridge serial correlation") ("`spec'") ///
        (`f') (`df1') (`df2') (`p') ///
        ("`msg'")
}

* 180. Attempt Pesaran CD tests and record actual outcome

* Re-estimate each baseline temporarily to recover e(sample).
* No stored M4 or M5 model is overwritten.

foreach form in linear quadratic {

    if "`form'" == "linear" {
        local spec "Baseline linear"
        local terms inflation
    }
    else {
        local spec "Baseline quadratic"
        local terms c.inflation##c.inflation
    }

    quietly xtreg growth `terms' $controls i.year ///
        if main_estimation_sample == 1, ///
        fe vce(cluster country_id)

    capture noisily xtcsd, pesaran abs
    local cdrc = _rc

    if `cdrc' == 0 {
        local cd = r(pesaran)
        if !missing(`cd') {
            local p = 2*normal(-abs(`cd'))
            local msg "Fail to reject cross-sectional independence"
            if `p' < 0.05 {
                local msg "Reject cross-sectional independence at 5%"
            }

            post `diaghandle' ///
                ("Pesaran cross-sectional dependence") ("`spec'") ///
                (`cd') (.) (.) (`p') ///
                ("`msg'")
        }
        else {
            post `diaghandle' ///
                ("Pesaran cross-sectional dependence") ("`spec'") ///
                (.) (.) (.) (.) ///
                ("Unavailable: CD statistic not returned")
        }
    }
    else {
        post `diaghandle' ///
            ("Pesaran cross-sectional dependence") ("`spec'") ///
            (.) (.) (.) (.) ///
            ("Unavailable: xtcsd error r(`cdrc')")
    }
}

* 181. Extract baseline quadratic coefficient test

estimates restore M5

quietly test c.inflation#c.inflation

local msg "Fail to reject at 5%"
if r(p) < 0.05 {
    local msg "Reject zero quadratic coefficient at 5%"
}

post `diaghandle' ///
    ("Quadratic coefficient test") ///
    ("Country-clustered SE") ///
    (r(F)) (r(df)) (r(df_r)) (r(p)) ///
    ("`msg'")

* 182. Extract Driscoll-Kraay coefficient tests

foreach lag in 1 2 3 {

    estimates restore DK_Q`lag'

    quietly test inflation_sq

    local f = r(F)
    local df1 = r(df)
    local df2 = r(df_r)
    local p = r(p)

    local result "Fail to reject at 5%"

    if `p' < 0.05 {
        local result "Reject zero quadratic coefficient at 5%"
    }

    post `diaghandle' ///
        ("Quadratic coefficient test") ///
        ("Driscoll-Kraay lag `lag'") ///
        (`f') (`df1') (`df2') (`p') ///
        ("`result'")
}

* 183. Extract joint significance tests

estimates restore M5

quietly test inflation c.inflation#c.inflation

local msg "Fail to reject joint null at 5%"
if r(p) < 0.05 {
    local msg "Reject joint null at 5%"
}

post `diaghandle' ///
    ("Joint inflation significance") ///
    ("Country-clustered SE") ///
    (r(F)) (r(df)) (r(df_r)) (r(p)) ///
    ("`msg'")

estimates restore DK_Q2

quietly test inflation inflation_sq

local msg "Fail to reject joint null at 5%"
if r(p) < 0.05 {
    local msg "Reject joint null at 5%"
}

post `diaghandle' ///
    ("Joint inflation significance") ///
    ("Driscoll-Kraay lag 2") ///
    (r(F)) (r(df)) (r(df_r)) (r(p)) ///
    ("`msg'")

* 184. Verify mean-centering equivalence

estimates restore M5

local original_r2 = e(r2_w)
local original_n = e(N)
local original_q = _b[c.inflation#c.inflation]

estimates restore CENTERED_Q

local centered_r2 = e(r2_w)
local centered_n = e(N)

assert abs(`original_r2' - `centered_r2') < 0.000001

assert `original_n' == `centered_n'

post `diaghandle' ///
    ("Mean-centering equivalence") ///
    ("Difference in within R-squared") ///
    (abs(`original_r2'-`centered_r2')) ///
    (.) (.) (.) ///
    ("Equivalent model fit and sample size")

* 185. Close diagnostic results file

postclose `diaghandle'

* 186. Load diagnostic results

preserve

use "`diagresults'", clear

* 187. Identify source of diagnostic results

gen str35 result_source = "Stored model calculations"

replace result_source = "Calculated from analysis data" ///
    if inlist(diagnostic, ///
    "Mean VIF", ///
    "Inflation VIF", ///
    "Inflation squared VIF", ///
    "Wooldridge serial correlation", ///
    "Pesaran cross-sectional dependence")

replace result_source = "Documented execution failure" ///
    if diagnostic == "Pesaran cross-sectional dependence" ///
    & missing(statistic)

* 188. Label variables

label variable diagnostic "Diagnostic test"

label variable specification "Model specification"

label variable statistic "Test statistic or diagnostic value"

label variable df1 "Numerator degrees of freedom"

label variable df2 "Denominator degrees of freedom"

label variable p_value "P-value"

label variable conclusion "Diagnostic interpretation"

label variable result_source "Source of diagnostic result"

* 189. Format diagnostic results

format statistic %12.6f

format df1 df2 %9.0f

format p_value %12.6f

* 190. Verify diagnostic results

list diagnostic specification statistic ///
    p_value, noobs clean

list diagnostic specification conclusion, ///
    noobs clean

* 191. Validate diagnostic results

assert _N == 17

assert inrange(p_value, 0, 1) ///
    if !missing(p_value)

assert missing(statistic) == missing(p_value) ///
    if diagnostic == "Pesaran cross-sectional dependence"

assert statistic < 0.000001 ///
    if diagnostic == "Mean-centering equivalence"

tabulate result_source

* 192. Save diagnostic results dataset

save "$tables/Table_A7_Econometric_Diagnostics.dta", ///
    replace

* 193. Export diagnostic results to Excel

export excel using ///
    "$tables/Table_A7_Econometric_Diagnostics.xlsx", ///
    firstrow(varlabels) replace

* 194. Export diagnostic results to CSV

export delimited using ///
    "$tables/Table_A7_Econometric_Diagnostics.csv", ///
    replace

* 195. Restore estimation dataset

restore

* 196. Verify exported files

dir "$tables/Table_A7*"

* 197. Restore baseline quadratic model

estimates restore M5

* 198. Confirm completion

display "APPENDIX TABLE A7 EXPORT COMPLETED"

display "ALL APPENDIX TABLE EXPORTS COMPLETED"
