*==========================================================
* PROJECT: INFLATION AND ECONOMIC GROWTH IN DEVELOPING
*          ECONOMIES: A NONLINEAR PANEL DATA ANALYSIS
*
* AUTHOR: Eugene Kwesi Awuah
*
* DO-FILE: 06_econometric_figures.do
*
* PURPOSE: Generate publication-quality econometric figures
*==========================================================

*==========================================================
* SECTION 1: PROJECT INITIALIZATION
*==========================================================

* 1. Clear memory and configure Stata

version 18.0
clear all
set more off

* 2. Define project directories

* Run from the project root (the folder containing 01_Raw_Data).
global root "`c(pwd)'"

global raw "$root/01_Raw_Data"
global clean "$root/02_Cleaned_Data"
global dofiles "$root/03_Do_Files"
global tables "$root/04_Tables"
global figures "$root/05_Figures"
global models "$tables/Stored_Models"

* 3. Verify figures directory

capture mkdir "$figures"

* 4. Set graphical scheme

set scheme s2color

* 5. Load marginal-effects results

use "$tables/Table_A6_Marginal_Effects.dta", clear

* 6. Verify dataset structure

describe

isid model inflation_rate

assert _N == 106

* 7. Verify available model specifications

tabulate model

* 8. Verify marginal-effect confidence intervals

assert ci_lower <= marginal_effect

assert ci_upper >= marginal_effect

* 9. Sort observations

sort model inflation_rate

* 10. Confirm initialization

display "ECONOMETRIC FIGURES INITIALIZATION COMPLETED"
*==========================================================
* SECTION 2: BASELINE MARGINAL EFFECTS
*==========================================================

* 11. Preserve marginal-effects dataset

preserve

* 12. Retain baseline quadratic specification

keep if model == "M5"

* 13. Verify selected observations

assert _N == 14

sort inflation_rate

list inflation_rate marginal_effect ///
    ci_lower ci_upper, noobs clean

* 14. Generate Figure 6

twoway ///
    (rarea ci_upper ci_lower inflation_rate, ///
        sort fcolor(gs13) lcolor(gs10)) ///
    (line marginal_effect inflation_rate, ///
        sort lcolor(navy) lwidth(medthick)), ///
    yline(0, lcolor(gs8) lpattern(dash)) ///
    xlabel(-10 0 20 40 60 80 100, ///
        format(%3.0f) labsize(small)) ///
    ylabel(-0.10(0.02)0, ///
        angle(horizontal) ///
        format(%5.2f) labsize(small)) ///
    xtitle("Inflation rate (%)", size(medsmall)) ///
    ytitle("Marginal effect on GDP per capita growth", ///
        size(medsmall)) ///
    title("Marginal Effects of Inflation", ///
        size(medium) color(black)) ///
    subtitle("Baseline quadratic specification", ///
        size(medsmall) color(gs6)) ///
    legend(order(2 "Marginal effect" ///
        1 "95% confidence interval") ///
        rows(1) position(6) size(small) ///
        region(lcolor(none))) ///
    note("Country and year fixed effects; country-clustered standard errors." ///
        "Confidence intervals are pointwise. Lines connect evaluated inflation rates.", ///
        size(vsmall)) ///
    graphregion(color(white)) ///
    plotregion(color(white)) ///
    xsize(7) ysize(5) ///
    name(Figure6, replace)

* 15. Export high-resolution PNG

graph export ///
    "$figures/Figure_6_Baseline_Marginal_Effects.png", ///
    width(3000) replace

* 16. Save editable Stata graph

graph save ///
    "$figures/Figure_6_Baseline_Marginal_Effects.gph", ///
    replace

* 17. Export vector PDF

graph export ///
    "$figures/Figure_6_Baseline_Marginal_Effects.pdf", ///
    replace

* 18. Restore marginal-effects dataset

restore

* 19. Verify exported figures

dir "$figures/Figure_6*"

* 20. Confirm completion

display "FIGURE 6 EXPORT COMPLETED"
*==========================================================
* SECTION 3: ALTERNATIVE INFLATION CUTOFFS
*==========================================================

* 21. Preserve marginal-effects dataset

preserve

* 22. Retain relevant quadratic specifications

keep if inlist(model, ///
    "M5", "R200", "R100", "R50", "RW")

* 23. Restrict to common evaluation range

keep if inrange(inflation_rate, 0, 40)

* 24. Verify selected observations

assert _N == 45

isid model inflation_rate

bysort model: assert _N == 9

tabulate model

sort model inflation_rate

* 25. Generate Figure 7

twoway ///
    (line marginal_effect inflation_rate ///
        if model == "M5", ///
        sort lcolor(navy) ///
        lwidth(medthick) lpattern(solid)) ///
    (line marginal_effect inflation_rate ///
        if model == "R200", ///
        sort lcolor(maroon) ///
        lwidth(medthick) lpattern(dash)) ///
    (line marginal_effect inflation_rate ///
        if model == "R100", ///
        sort lcolor(forest_green) ///
        lwidth(medthick) lpattern(dot)) ///
    (line marginal_effect inflation_rate ///
        if model == "R50", ///
        sort lcolor(purple) ///
        lwidth(medthick) lpattern(longdash)) ///
    (line marginal_effect inflation_rate ///
        if model == "RW", ///
        sort lcolor(gs6) ///
        lwidth(medthick) lpattern(dash_dot)), ///
    yline(0, lcolor(gs8) lpattern(dash)) ///
    xlabel(0(5)40, labsize(small)) ///
    ylabel(-0.20(0.04)0, ///
        angle(horizontal) ///
        format(%5.2f) labsize(small)) ///
    xtitle("Inflation rate (%)", ///
        size(medsmall)) ///
    ytitle("Marginal effect on GDP per capita growth", ///
        size(medsmall)) ///
    title("Marginal Effects under Alternative Inflation Cutoffs", ///
        size(medium) color(black)) ///
    subtitle("Comparison over a common inflation range", ///
        size(medsmall) color(gs6)) ///
    legend(order(1 "Baseline quadratic" ///
        2 "Inflation <= 200%" ///
        3 "Inflation <= 100%" ///
        4 "Inflation <= 50%" ///
        5 "Winsorized inflation") ///
        cols(2) position(6) size(small) ///
        region(lcolor(none))) ///
    note("All models include country and year fixed effects." ///
        "Point estimates shown; confidence intervals reported in Appendix Table A6." ///
        "Winsorized-model derivatives are with respect to winsorized inflation.", ///
        size(vsmall)) ///
    graphregion(color(white)) ///
    plotregion(color(white)) ///
    xsize(8) ysize(5.5) ///
    name(Figure7, replace)

* 26. Export high-resolution PNG

graph export ///
    "$figures/Figure_7_Alternative_Inflation_Cutoffs.png", ///
    width(3000) replace

* 27. Save editable Stata graph

graph save ///
    "$figures/Figure_7_Alternative_Inflation_Cutoffs.gph", ///
    replace

* 28. Export vector PDF

graph export ///
    "$figures/Figure_7_Alternative_Inflation_Cutoffs.pdf", ///
    replace

* 29. Restore marginal-effects dataset

restore

* 30. Verify exported figures

dir "$figures/Figure_7*"

* 31. Confirm completion

display "FIGURE 7 EXPORT COMPLETED"
*==========================================================
* SECTION 4: ALTERNATIVE FUNCTIONAL FORMS
*==========================================================

* 32. Preserve marginal-effects dataset

preserve

* 33. Retain alternative functional forms

keep if inlist(model, ///
    "M4", "M5", "IHS", "IHS_Q")

* 34. Restrict to common evaluation range

keep if inrange(inflation_rate, -10, 50)

* 35. Verify selected observations

assert _N == 52

isid model inflation_rate

bysort model: assert _N == 13

tabulate model

sort model inflation_rate

* 36. Generate Figure 8

twoway ///
    (line marginal_effect inflation_rate ///
        if model == "M4", ///
        sort lcolor(navy) ///
        lwidth(medthick) lpattern(solid)) ///
    (line marginal_effect inflation_rate ///
        if model == "M5", ///
        sort lcolor(maroon) ///
        lwidth(medthick) lpattern(dash)) ///
    (line marginal_effect inflation_rate ///
        if model == "IHS", ///
        sort lcolor(forest_green) ///
        lwidth(medthick) lpattern(dot)) ///
    (line marginal_effect inflation_rate ///
        if model == "IHS_Q", ///
        sort lcolor(purple) ///
        lwidth(medthick) lpattern(longdash)), ///
    yline(0, lcolor(gs8) lpattern(dash)) ///
    xline(0, lcolor(gs10) lpattern(dot)) ///
    xlabel(-10(10)50, labsize(small)) ///
    ylabel(-0.5(0.1)0.5, ///
        angle(horizontal) ///
        format(%5.2f) labsize(small)) ///
    xtitle("Inflation rate (%)", ///
        size(medsmall)) ///
    ytitle("Marginal effect on GDP per capita growth", ///
        size(medsmall)) ///
    title("Marginal Effects under Alternative Functional Forms", ///
        size(medium) color(black)) ///
    subtitle("Linear, quadratic and IHS specifications", ///
        size(medsmall) color(gs6)) ///
    legend(order(1 "Baseline linear" ///
        2 "Baseline quadratic" ///
        3 "Linear IHS" ///
        4 "Quadratic IHS") ///
        cols(2) position(6) size(small) ///
        region(lcolor(none))) ///
    note("All models include country and year fixed effects." ///
        "IHS derivatives are evaluated on the original inflation scale." ///
        "Point estimates shown; confidence intervals reported in Appendix Table A6." ///
        "Lines connect evaluated inflation rates.", ///
        size(vsmall)) ///
    graphregion(color(white)) ///
    plotregion(color(white)) ///
    xsize(8) ysize(5.5) ///
    name(Figure8, replace)

* 37. Export high-resolution PNG

graph export ///
    "$figures/Figure_8_Alternative_Functional_Forms.png", ///
    width(3000) replace

* 38. Save editable Stata graph

graph save ///
    "$figures/Figure_8_Alternative_Functional_Forms.gph", ///
    replace

* 39. Export vector PDF

graph export ///
    "$figures/Figure_8_Alternative_Functional_Forms.pdf", ///
    replace

* 40. Restore marginal-effects dataset

restore

* 41. Verify exported figures

dir "$figures/Figure_8*"

* 42. Confirm completion

display "FIGURE 8 EXPORT COMPLETED"
*==========================================================
* SECTION 5: LINEAR INFLATION COEFFICIENT ROBUSTNESS
*==========================================================

* 43. Preserve marginal-effects dataset

preserve

* 44. Initialize coefficient results file

tempname coefhandle
tempfile coefresults

postfile `coefhandle' ///
    byte model_order ///
    str15 model ///
    str40 specification ///
    double coefficient ///
    double standard_error ///
    double ci_lower ///
    double ci_upper ///
    double p_value ///
    long observations ///
    long economies ///
    using "`coefresults'", replace

* 45. Retrieve stored coefficient estimates

local position = 0

foreach model in M4 L200 L100 L50 LW {

    local ++position

    quietly estimates use "$models/`model'.ster"

    local x inflation

    if "`model'" == "M4" {
        local spec "Baseline linear"
    }
    else if "`model'" == "L200" {
        local spec "Inflation <= 200%"
    }
    else if "`model'" == "L100" {
        local spec "Inflation <= 100%"
    }
    else if "`model'" == "L50" {
        local spec "Inflation <= 50%"
    }
    else if "`model'" == "LW" {
        local spec "Winsorized inflation"
        local x inflation_w
    }

    local n = e(N)
    local groups = e(N_clust)
    local df = e(df_r)

    local b = _b[`x']
    local se = _se[`x']

    local t = `b'/`se'

    local p = 2*ttail(`df', abs(`t'))

    local critical = invttail(`df', 0.025)

    local lb = `b' - `critical'*`se'
    local ub = `b' + `critical'*`se'

    display "Model: `model'"
    display "Coefficient: `b'"
    display "Standard error: `se'"
    display "P-value: `p'"

    post `coefhandle' ///
        (`position') ///
        ("`model'") ///
        ("`spec'") ///
        (`b') ///
        (`se') ///
        (`lb') ///
        (`ub') ///
        (`p') ///
        (`n') ///
        (`groups')
}

* 46. Close coefficient results file

postclose `coefhandle'

* 47. Load coefficient results

use "`coefresults'", clear

* 48. Format and verify results

format coefficient standard_error ///
    ci_lower ci_upper %12.6f

format p_value %10.6f

sort model_order

list specification coefficient ///
    standard_error ci_lower ci_upper ///
    p_value observations economies, ///
    noobs clean

* 49. Validate coefficient estimates

assert _N == 5

isid model_order

assert coefficient < 0

assert standard_error > 0 & ///
    !missing(standard_error)

assert ci_lower <= coefficient

assert ci_upper >= coefficient

assert ci_upper < 0

assert p_value < 0.05

assert economies == 133

* 50. Apply specification labels

label define coef_labels ///
    1 "Baseline linear" ///
    2 "Inflation <= 200%" ///
    3 "Inflation <= 100%" ///
    4 "Inflation <= 50%" ///
    5 "Winsorized inflation", replace

label values model_order coef_labels

* 51. Generate Figure 9

twoway ///
    (rcap ci_lower ci_upper model_order, ///
        horizontal ///
        lcolor(navy) ///
        lwidth(medium)) ///
    (scatter model_order coefficient, ///
        mcolor(navy) ///
        msymbol(O) ///
        msize(medium)), ///
    xline(0, lcolor(gs8) lpattern(dash)) ///
    xlabel(-0.16(0.04)0, ///
        format(%5.2f) labsize(small)) ///
    ylabel(1(1)5, ///
        valuelabel angle(horizontal) ///
        labsize(small) nogrid) ///
    yscale(reverse) ///
    xtitle("Estimated inflation coefficient", ///
        size(medsmall)) ///
    ytitle("") ///
    title("Robustness of the Linear Inflation Coefficient", ///
        size(medium) color(black)) ///
    subtitle("Alternative treatments of extreme inflation", ///
        size(medsmall) color(gs6)) ///
    legend(order(2 "Coefficient estimate" ///
        1 "95% confidence interval") ///
        rows(1) position(6) size(small) ///
        region(lcolor(none))) ///
    note("All models include country and year fixed effects." ///
        "Confidence intervals use country-clustered standard errors." ///
        "The winsorized coefficient refers to winsorized inflation.", ///
        size(vsmall)) ///
    graphregion(color(white)) ///
    plotregion(color(white)) ///
    xsize(8) ysize(5) ///
    name(Figure9, replace)

* 52. Export high-resolution PNG

graph export ///
    "$figures/Figure_9_Linear_Coefficient_Robustness.png", ///
    width(3000) replace

* 53. Save editable Stata graph

graph save ///
    "$figures/Figure_9_Linear_Coefficient_Robustness.gph", ///
    replace

* 54. Export vector PDF

graph export ///
    "$figures/Figure_9_Linear_Coefficient_Robustness.pdf", ///
    replace

* 55. Restore marginal-effects dataset

restore

* 56. Verify exported figures

dir "$figures/Figure_9*"

* 57. Confirm completion

display "FIGURE 9 EXPORT COMPLETED"
*==========================================================
* SECTION 6: INCOME GROUP HETEROGENEITY
*==========================================================

* 58. Preserve marginal-effects dataset

preserve

* 59. Load final estimation dataset

use "$clean/WDI_final_estimation.dta", clear

isid country_id year

xtset country_id year

* 60. Verify main estimation sample

count if main_estimation_sample == 1

assert r(N) == 2639

tabulate income_group if main_estimation_sample == 1

* 61. Load pooled linear interaction model

estimates use "$models/IG_INTERACTION_L.ster"

estimates replay

* 62. Retrieve formal heterogeneity test

quietly testparm i.income_group#c.inflation

local heterogeneity_p = r(p)

display "Income group heterogeneity p-value: " ///
    %9.6f `heterogeneity_p'

* 63. Initialize income-group results file

tempname ighandle
tempfile igresults

postfile `ighandle' ///
    byte group_order ///
    str30 income_category ///
    double coefficient ///
    double standard_error ///
    double ci_lower ///
    double ci_upper ///
    double p_value ///
    long observations ///
    using "`igresults'", replace

* 64. Extract income-group marginal effects

local df = e(df_r)

local critical = invttail(`df', 0.025)

foreach group in 1 2 3 {

    if `group' == 1 {

        local category "Low-income"

        quietly lincom inflation
    }
    else if `group' == 2 {

        local category "Lower-middle-income"

        quietly lincom ///
            inflation + 2.income_group#c.inflation
    }
    else if `group' == 3 {

        local category "Upper-middle-income"

        quietly lincom ///
            inflation + 3.income_group#c.inflation
    }

    local b = r(estimate)

    local se = r(se)

    local t = `b'/`se'

    local p = 2*ttail(`df', abs(`t'))

    local lb = `b' - `critical'*`se'

    local ub = `b' + `critical'*`se'

    quietly count if ///
        main_estimation_sample == 1 & ///
        income_group == `group'

    local n = r(N)

    display "Income group: `category'"

    display "Marginal effect: `b'"

    display "Standard error: `se'"

    display "P-value: `p'"

    post `ighandle' ///
        (`group') ///
        ("`category'") ///
        (`b') ///
        (`se') ///
        (`lb') ///
        (`ub') ///
        (`p') ///
        (`n')
}

* 65. Close income-group results file

postclose `ighandle'

* 66. Load income-group results

use "`igresults'", clear

* 67. Format and verify estimates

format coefficient standard_error ///
    ci_lower ci_upper %12.6f

format p_value %10.6f

sort group_order

list income_category coefficient ///
    standard_error ci_lower ci_upper ///
    p_value observations, noobs clean

* 68. Validate income-group results

assert _N == 3

isid group_order

assert coefficient < 0

assert standard_error > 0 & ///
    !missing(standard_error)

assert ci_lower <= coefficient

assert ci_upper >= coefficient

assert ci_upper < 0

assert p_value < 0.05

quietly summarize observations, meanonly

assert r(sum) == 2639

assert inrange(`heterogeneity_p', 0, 1)

* 69. Apply income-group labels

label define ig_labels ///
    1 "Low-income" ///
    2 "Lower-middle-income" ///
    3 "Upper-middle-income", replace

label values group_order ig_labels

* 70. Format heterogeneity test p-value

local heterogeneity_text : ///
    display %6.4f `heterogeneity_p'

* 71. Generate Figure 10

twoway ///
    (rcap ci_lower ci_upper group_order, ///
        horizontal ///
        lcolor(navy) ///
        lwidth(medium)) ///
    (scatter group_order coefficient, ///
        mcolor(navy) ///
        msymbol(O) ///
        msize(medium)), ///
    xline(0, lcolor(gs8) lpattern(dash)) ///
    xlabel(-0.08(0.02)0, ///
        format(%5.2f) labsize(small)) ///
    ylabel(1(1)3, ///
        valuelabel angle(horizontal) ///
        labsize(small) nogrid) ///
    yscale(reverse) ///
    xtitle("Marginal effect of inflation", ///
        size(medsmall)) ///
    ytitle("") ///
    title("Inflation and Growth across Income Groups", ///
        size(medium) color(black)) ///
    subtitle("Pooled linear interaction model", ///
        size(medsmall) color(gs6)) ///
    legend(order(2 "Marginal effect" ///
        1 "95% confidence interval") ///
        rows(1) position(6) size(small) ///
        region(lcolor(none))) ///
    note("Country and year fixed effects; country-clustered standard errors." ///
        "Joint test of equal inflation slopes: p = `heterogeneity_text'." ///
        "Income groups are based on historical World Bank classifications.", ///
        size(vsmall)) ///
    graphregion(color(white)) ///
    plotregion(color(white)) ///
    xsize(8) ysize(4.8) ///
    name(Figure10, replace)

* 72. Export high-resolution PNG

graph export ///
    "$figures/Figure_10_Income_Group_Heterogeneity.png", ///
    width(3000) replace

* 73. Save editable Stata graph

graph save ///
    "$figures/Figure_10_Income_Group_Heterogeneity.gph", ///
    replace

* 74. Export vector PDF

graph export ///
    "$figures/Figure_10_Income_Group_Heterogeneity.pdf", ///
    replace

* 75. Restore marginal-effects dataset

restore

* 76. Verify exported figures

dir "$figures/Figure_10*"

* 77. Confirm completion

display "FIGURE 10 EXPORT COMPLETED"
*==========================================================
* SECTION 7: TURNING-POINT SENSITIVITY
*==========================================================

* 78. Preserve marginal-effects dataset

preserve

* 79. Load previously exported turning-point estimates

use "$tables/Table_A4_Turning_Point_Estimates.dta", clear

* 80. Verify dataset structure

describe

assert _N == 6

isid model

* 81. Verify turning-point estimates

list specification turning_point ///
    ci_lower ci_upper quadratic_p ///
    shape, noobs clean

* 82. Verify observed-range support

list specification inflation_min ///
    inflation_max within_range ///
    within_central_range, noobs clean

* 83. Validate turning-point results

assert !missing(turning_point, ///
    ci_lower, ci_upper, quadratic_p)

assert ci_lower <= turning_point

assert ci_upper >= turning_point

assert inrange(quadratic_p, 0, 1)

assert below_turning + above_turning ///
    == observations

* 84. Generate model ordering

gen byte model_order = .

replace model_order = 1 if model == "M5"

replace model_order = 2 if model == "R200"

replace model_order = 3 if model == "R100"

replace model_order = 4 if model == "R50"

replace model_order = 5 if model == "RW"

replace model_order = 6 if model == "IHS_Q"

assert !missing(model_order)

isid model_order

sort model_order

* 85. Identify significant quadratic coefficients

gen byte significant_quadratic = ///
    quadratic_p < 0.05

label define quadratic_sig ///
    0 "Insignificant curvature" ///
    1 "Significant curvature", replace

label values significant_quadratic quadratic_sig

tabulate significant_quadratic

count if significant_quadratic == 1

assert r(N) == 3

* 86. Apply specification labels

label define tp_model_labels ///
    1 "Baseline quadratic" ///
    2 "Inflation <= 200%" ///
    3 "Inflation <= 100%" ///
    4 "Inflation <= 50%" ///
    5 "Winsorized inflation" ///
    6 "IHS quadratic", replace

label values model_order tp_model_labels

* 87. Verify distributional support

list specification turning_point ///
    pct_below pct_above ///
    within_central_range, noobs clean

* 88. Generate Figure 11

twoway ///
    (rcap ci_lower ci_upper model_order ///
        if significant_quadratic == 1, ///
        horizontal lcolor(navy) ///
        lwidth(medium)) ///
    (scatter model_order turning_point ///
        if significant_quadratic == 1, ///
        mcolor(navy) msymbol(O) ///
        msize(medium)) ///
    (rcap ci_lower ci_upper model_order ///
        if significant_quadratic == 0, ///
        horizontal lcolor(gs9) ///
        lwidth(medium)) ///
    (scatter model_order turning_point ///
        if significant_quadratic == 0, ///
        mcolor(gs9) msymbol(D) ///
        msize(medium)), ///
    xline(0, lcolor(gs8) lpattern(dash)) ///
    xlabel(-600(300)900 1100, ///
        format(%6.0f) labsize(small)) ///
    xscale(range(-700 1100)) ///
    ylabel(1(1)6, ///
        valuelabel angle(horizontal) ///
        labsize(small) nogrid) ///
    yscale(reverse) ///
    xtitle("Estimated turning point (%)", ///
        size(medsmall)) ///
    ytitle("") ///
    title("Sensitivity of Estimated Inflation Turning Points", ///
        size(medium) color(black)) ///
    subtitle("Alternative quadratic specifications", ///
        size(medsmall) color(gs6)) ///
    legend(order(2 "Significant quadratic coefficient" ///
        4 "Insignificant quadratic coefficient") ///
        rows(2) position(6) size(small) ///
        region(lcolor(none))) ///
    note("Horizontal intervals represent delta-method 95% confidence intervals." ///
        "Significance refers to the quadratic coefficient at the 5% level." ///
        "Turning points are not necessarily within the observed inflation range." ///
        "Winsorized estimates refer to the winsorized inflation scale." ///
        "Intervals may be unreliable when the quadratic coefficient is near zero.", ///
        size(vsmall)) ///
    graphregion(color(white)) ///
    plotregion(color(white)) ///
    xsize(9) ysize(6) ///
    name(Figure11, replace)

* 89. Export high-resolution PNG

graph export ///
    "$figures/Figure_11_Turning_Point_Sensitivity.png", ///
    width(3000) replace

* 90. Save editable Stata graph

graph save ///
    "$figures/Figure_11_Turning_Point_Sensitivity.gph", ///
    replace

* 91. Export vector PDF

graph export ///
    "$figures/Figure_11_Turning_Point_Sensitivity.pdf", ///
    replace

* 92. Restore marginal-effects dataset

restore

* 93. Verify exported figures

dir "$figures/Figure_11*"

* 94. Confirm completion

display "FIGURE 11 EXPORT COMPLETED"
*==========================================================
* SECTION 8: FINAL FIGURE VERIFICATION
*==========================================================

* 95. Define econometric figure filenames

local figlist ///
    Figure_6_Baseline_Marginal_Effects ///
    Figure_7_Alternative_Inflation_Cutoffs ///
    Figure_8_Alternative_Functional_Forms ///
    Figure_9_Linear_Coefficient_Robustness ///
    Figure_10_Income_Group_Heterogeneity ///
    Figure_11_Turning_Point_Sensitivity

* 96. Verify all exported figure files

local verified = 0

foreach fig of local figlist {

    foreach ext in png gph pdf {

        confirm file "$figures/`fig'.`ext'"

        local ++verified

        display "Verified: `fig'.`ext'"
    }
}

* 97. Validate total number of files

assert `verified' == 18

display "Total econometric figure files: " ///
    `verified'

* 98. Verify restored dataset

assert _N == 106

isid model inflation_rate

* 99. Display completion summary

display "========================================"
display "ECONOMETRIC FIGURES COMPLETED"
display "Six econometric figures generated"
display "Eighteen figure files verified"
display "========================================"

* 100. Confirm completion of analytical stage

display "ALL ECONOMETRIC FIGURE EXPORTS COMPLETED"

*==========================================================
* END OF DO-FILE
*==========================================================
