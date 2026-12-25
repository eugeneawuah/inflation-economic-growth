*==========================================================
* PROJECT: INFLATION AND ECONOMIC GROWTH IN DEVELOPING
*          ECONOMIES: A NONLINEAR PANEL DATA ANALYSIS
*
* AUTHOR: Eugene Kwesi Awuah
* DO-FILE: 00_master.do
* PURPOSE: Rebuild the analysis from the original data snapshot
*==========================================================

version 18.0
set more off

* Run this file from the project root:
* cd "path/to/Inflation_Economic_Growth"
* do "03_Do_Files/00_master.do"

global root "`c(pwd)'"

* Confirm project structure and original inputs before rebuilding.

confirm file "$root/03_Do_Files/01_data_cleaning.do"
confirm file "$root/01_Raw_Data/WB_income_classification.xlsx"

local wdifile "$root/01_Raw_Data/WDI_raw.csv/WDI_raw.csv.csv"
capture confirm file "`wdifile'"
if _rc {
    local wdifile "$root/01_Raw_Data/WDI_raw.csv.csv"
    capture confirm file "`wdifile'"
    if _rc {
        local wdifile "$root/01_Raw_Data/WDI_raw.csv"
    }
}
confirm file "`wdifile'"

* Required packages: fail early if absent, without changing the
* user's installation. See README_replication.md for setup.

foreach cmd in esttab estadd xtserial xtscc {
    capture which `cmd'
    if _rc {
        display as error "Required command not installed: `cmd'"
        exit 199
    }
}

* The CD test is optional; its actual outcome is recorded in A7.
capture which xtcsd
if _rc {
    display as text "xtcsd unavailable; CD test will be reported as unavailable."
}

* Create outputs if they do not yet exist.

foreach folder in 02_Cleaned_Data 04_Tables 05_Figures {
    capture mkdir "$root/`folder'"
}

capture mkdir "$root/04_Tables/Stored_Models"

* Capture the full replication output in a named text log.
* Re-running replaces this log and previously generated outputs.

capture log close replication
log using "$root/Replication_Log.txt", text replace name(replication)

local scripts 01_data_cleaning 02_sample_selection ///
    03_descriptive_statistics 04_econometric_analysis ///
    05_results_export 06_econometric_figures

foreach script of local scripts {

    display as text "=========================================="
    display as text "Running `script'.do"
    display as text "=========================================="

    capture noisily do "03_Do_Files/`script'.do"
    local rc = _rc

    if `rc' != 0 {
        display as error "Replication stopped in `script'.do; return code `rc'."
        capture log close replication
        exit `rc'
    }
}

* The last script verifies the 18 econometric figure files.
* Confirm the final data and major exported tables also exist.

confirm file "$root/02_Cleaned_Data/WDI_final_estimation.dta"
confirm file "$root/04_Tables/Table_4_Baseline_Regression.rtf"
confirm file "$root/04_Tables/Table_A4_Turning_Point_Estimates.xlsx"
confirm file "$root/04_Tables/Table_A7_Econometric_Diagnostics.xlsx"

display as result "FULL REPLICATION COMPLETED SUCCESSFULLY"
log close replication
