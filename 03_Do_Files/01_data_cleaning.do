*==========================================================
* PROJECT: Inflation and Economic Growth in Developing
*          Economies: A Nonlinear Panel Data Analysis
* AUTHOR:  Eugene Kwesi Awuah
* SOURCE:  World Development Indicators (World Bank)
* PURPOSE: Data import and preliminary assessment
*==========================================================

version 18.0
clear all
set more off

* 1. Define project directory

* Run from the project root (the folder containing 01_Raw_Data).
global root "`c(pwd)'"

* 2. Define subdirectories

global raw "$root/01_Raw_Data"
global clean "$root/02_Cleaned_Data"
global dofiles "$root/03_Do_Files"
global tables "$root/04_Tables"
global figures "$root/05_Figures"

* 3. Import raw dataset
* Use insheet to avoid Java dependency

* Accept the original extracted folder or a flat copy of the source CSV.
local wdifile "$raw/WDI_raw.csv/WDI_raw.csv.csv"
capture confirm file "`wdifile'"
if _rc {
    local wdifile "$raw/WDI_raw.csv.csv"
    capture confirm file "`wdifile'"
    if _rc {
        local wdifile "$raw/WDI_raw.csv"
    }
}
confirm file "`wdifile'"

* Keep the original header as a data row for the cleaning steps below.
insheet using "`wdifile'", comma nonames clear

* 4. Examine dataset structure

describe

* 5. Examine variable characteristics

codebook, compact

* 6. Count observations

count

* 7. Examine first five observations

list in 1/5
*==========================================================
* SECTION 2: DATA CLEANING AND VARIABLE PREPARATION
*==========================================================

* 8. Rename variables

rename v1 year
rename v2 time_code
rename v3 country
rename v4 country_code
rename v5 growth
rename v6 inflation
rename v7 investment
rename v8 trade
rename v9 government
rename v10 pop_growth
rename v11 gdp_growth
rename v12 inflation_deflator
rename v13 gdp_pc
rename v14 fdi
rename v15 private_credit
rename v16 money_growth
rename v17 capital_formation
rename v18 population

* 9. Identify non-data rows

list year time_code country country_code ///
    if missing(real(year)), noobs

* 10. Remove headers, blank rows and metadata rows

drop if missing(real(year))

* 11. Convert year to numeric

destring year, replace

* 12. Replace WDI missing-value indicators

foreach var of varlist growth-population {
    replace `var' = "" if trim(`var') == ".."
}

* 13. Convert economic variables to numeric

destring growth-population, replace

* 14. Remove redundant time code

drop time_code

* 15. Verify year coverage

tab year

* 16. Check for duplicate country-year observations

duplicates report country_code year

* 17. Verify unique country-year observations

isid country_code year

* 18. Examine cleaned dataset

describe

count

summarize
* 19. Assign descriptive variable labels

label variable year "Year"
label variable country "Country name"
label variable country_code "Country code"

label variable growth "Real GDP per capita growth (%)"
label variable inflation "Consumer price inflation (%)"
label variable investment "Gross fixed capital formation (% GDP)"
label variable trade "Trade openness (% GDP)"
label variable government "Government consumption (% GDP)"
label variable pop_growth "Population growth (%)"
label variable gdp_growth "Real GDP growth (%)"
label variable inflation_deflator "GDP deflator inflation (%)"
label variable gdp_pc "Real GDP per capita (constant 2015 USD)"
label variable fdi "FDI net inflows (% GDP)"
label variable private_credit "Domestic credit to private sector (% GDP)"
label variable money_growth "Broad money growth (%)"
label variable capital_formation "Gross capital formation (% GDP)"
label variable population "Total population"

* 20. Order variables

order country country_code year growth inflation ///
      investment trade government pop_growth

* 21. Sort observations

sort country_code year

* 22. Save intermediate cleaned dataset
capture mkdir "$clean"
save "$clean/WDI_cleaned_all.dta", replace
