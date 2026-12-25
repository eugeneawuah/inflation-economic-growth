*==========================================================
* PROJECT: Inflation and Economic Growth in Developing
*          Economies: A Nonlinear Panel Data Analysis
* AUTHOR:  Eugene Kwesi Awuah
* PURPOSE: Country classification and sample selection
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
* SECTION 1: HISTORICAL INCOME CLASSIFICATION
*==========================================================

* 2. Import relevant worksheet

import excel using "$raw/WB_income_classification.xlsx", ///
    sheet("Country Analytical History") ///
    cellrange(A1:AO235) allstring clear

* 3. Retain country identifiers and classification columns

keep A-AO

* 4. Rename country identifiers

rename A country_code
rename B classification_country

* 5. Rename classification columns using fiscal years

local fy = 1989

foreach var of varlist C-AO {
    rename `var' income`fy'
    local fy = `fy' + 1
}

* 6. Remove introductory headings

drop in 1/6

* 7. Clean country identifiers

replace country_code = strtrim(country_code)

* 8. Remove rows without valid three-letter country codes

drop if !regexm(country_code, "^[A-Z][A-Z][A-Z]$")

* 9. Verify unique country codes

isid country_code

* 10. Reshape from wide to long format
* Manual transformation to avoid Stata reshape error

expand 39

bysort country_code: gen year = 1988 + _n

gen str10 income = ""

forvalues y = 1989/2027 {
    replace income = income`y' if year == `y'
}

drop income1989-income2027

sort country_code year

* Verify successful transformation

assert _N == 223 * 39

isid country_code year

* 11. Clean income classification codes

replace income = upper(strtrim(income))

* 12. Examine classification categories

tab income, missing

* 13. Examine year coverage

tab year

* 14. Verify unique country-year observations

isid country_code year

* 15. Examine dataset

describe
count

list country_code classification_country year income ///
    if country_code == "GHA" & inrange(year, 2000, 2024), ///
    noobs clean
	*==========================================================
* SECTION 2: CLASSIFICATION VALIDATION AND DATA MERGING
*==========================================================

* 16. Identify special classification codes

list country_code classification_country year income ///
    if income == "LM*", noobs clean

* 17. Standardize unclassified observations

replace income = "" if income == ".."

* 18. Verify classification categories

assert inlist(income, "", "L", "LM", "UM", "H", "LM*")

* 19. Assign variable labels

label variable income "World Bank historical income classification"
label variable year "Calendar year (beginning-year classification)"
label variable country_code "Country code"
label variable classification_country "World Bank economy name"

* 20. Compress dataset

compress

* 21. Verify unique country-year observations

isid country_code year

* 22. Save historical income classification dataset

save "$clean/WB_income_classification_long.dta", replace

*==========================================================
* SECTION 3: MERGE WITH WDI DATASET
*==========================================================

* 23. Load cleaned WDI dataset

use "$clean/WDI_cleaned_all.dta", clear

* 24. Verify unique country-year observations

isid country_code year

* 25. Merge with historical income classifications

merge 1:1 country_code year using ///
    "$clean/WB_income_classification_long.dta"

* 26. Examine merge results

tab _merge

* 27. Identify unmatched WDI entities

preserve

keep if _merge == 1

keep country_code country

duplicates drop

sort country_code

list country_code country, noobs clean

restore

* 28. Identify unmatched classification economies

preserve

keep if _merge == 2 & inrange(year, 1990, 2025)

keep country_code classification_country

duplicates drop

list country_code classification_country, noobs clean

restore

* 29. Examine income classifications among matched observations

tab income if _merge == 3, missing
*==========================================================
* SECTION 4: RESEARCH SAMPLE SELECTION
*==========================================================

* 30. Retain successfully matched observations

keep if _merge == 3

drop _merge

assert _N == 7812

* 31. Save merged dataset before sample restrictions

compress

save "$clean/WDI_merged_all_economies.dta", replace

* 32. Restrict the study period to 2000-2024

keep if inrange(year, 2000, 2024)

count

tab year

* 33. Examine income classifications before restriction

tab income, missing

* 34. Retain low- and middle-income economies

keep if inlist(income, "L", "LM", "UM")

* 35. Verify sample restrictions

assert inrange(year, 2000, 2024)

assert inlist(income, "L", "LM", "UM")

isid country_code year

* 36. Generate numerical income group variable

gen byte income_group = .

replace income_group = 1 if income == "L"
replace income_group = 2 if income == "LM"
replace income_group = 3 if income == "UM"

label define income_lbl 1 "Low income" ///
    2 "Lower-middle income" ///
    3 "Upper-middle income"

label values income_group income_lbl

label variable income_group "Historical income group"

assert !missing(income_group)

*==========================================================
* SECTION 5: PANEL DATA DECLARATION
*==========================================================

* 37. Generate numerical country identifier

encode country_code, gen(country_id)

label variable country_id "Country panel identifier"

* 38. Declare panel structure

xtset country_id year

* 39. Examine panel structure

xtdescribe

* 40. Count unique economies

egen country_tag = tag(country_id)

count if country_tag == 1

drop country_tag

* 41. Examine final sample distribution

count

tab income_group

tab year

tab income_group year

* 42. Examine missing observations

misstable summarize growth inflation investment ///
    trade government pop_growth

* 43. Preliminary summary statistics

summarize growth inflation investment ///
    trade government pop_growth

* 44. Verify unique country-year observations

isid country_id year

* 45. Organize dataset

order country_id country_code country year ///
    income income_group growth inflation ///
    investment trade government pop_growth

sort country_id year

compress

* 46. Save developing economies panel dataset

save "$clean/WDI_developing_economies_panel.dta", replace
