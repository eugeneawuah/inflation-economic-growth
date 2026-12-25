# Inflation and Economic Growth in Developing Economies

**A Nonlinear Panel Data Analysis**

**Author:** Eugene Kwesi Awuah  
**Year:** 2026  
**Status:** Independent working paper (not peer-reviewed)  
**Software:** Stata/SE 18.0

[Read the working paper (PDF)](07_Manuscript/Eugene_Awuah_Inflation_and_Economic_Growth_2026.pdf)

## Overview

This repository provides the Stata replication scripts, selected original regression and descriptive exports, figures, and the working paper for an empirical study of inflation and real GDP per capita growth in developing economies. The study examines whether the estimated association varies with inflation and whether the fitted nonlinear relationship is robust to alternative functional forms, sample restrictions, and historical income groups.

The analysis uses an unbalanced panel of 133 developing economies over 2000–2024. The common baseline estimation sample contains 2,639 country-year observations. The data are drawn from the World Bank's World Development Indicators (WDI) and historical income classifications.

## Research design

- Pooled OLS, country fixed effects, and two-way (country and year) fixed effects.
- Linear and quadratic inflation specifications, including inverse hyperbolic sine (IHS) transformations.
- Country-clustered standard errors, marginal effects, turning points, and endpoint-slope tests.
- Sensitivity to extreme inflation, alternative outcome and inflation measures, lagged inflation, income-group interactions, crisis-period exclusions, and supplementary Driscoll–Kraay inference.

The baseline controls are gross fixed capital formation, trade openness, government consumption, and population growth. The estimates identify conditional associations, not causal effects.

## Main findings

1. The contemporaneous linear inflation coefficient is negative across the reported sensitivity specifications. The unrestricted two-way fixed-effects estimate is −0.024710; the estimates for inflation at or below 100% and 50% are −0.095163 and −0.098540, respectively, and the winsorized estimate is −0.106758. Each is statistically significant at the 1% level.
2. The estimated nonlinear shape is sensitive to specification and treatment of extreme observations. The unrestricted quadratic implies a fitted minimum at approximately 352.75% inflation, with only four observations at or above that rate. The quadratic IHS specification instead implies a fitted maximum near 0.58%. Neither establishes a policy-optimal inflation rate.
3. The pooled interaction tests provide insufficient evidence of systematic income-group heterogeneity. The failure to reject equality does not establish identical relationships.

The differences across restricted samples do not identify distinct regime-specific slopes. The paper's contribution is to distinguish robustness of the estimated negative sign from sensitivity of the magnitude and fitted shape.

![Figure 9. Robustness of the linear inflation coefficient](05_Figures/Figure_9_Linear_Coefficient_Robustness.png)

*Figure 9. Original Stata figure. Bars show 95% confidence intervals using country-clustered standard errors.*

## Repository structure

| Folder or file | Contents |
| --- | --- |
| [01_Raw_Data/](01_Raw_Data/) | Data provenance, exact input filenames and SHA-256 checksums; raw data are not bundled. |
| [02_Cleaned_Data/](02_Cleaned_Data/) | Generated intermediate and final estimation datasets (created locally). |
| [03_Do_Files/](03_Do_Files/) | Master script and six sequential Stata do-files. |
| [04_Tables/](04_Tables/) | Selected original Stata table exports, plus a note identifying the three superseded exports that must be regenerated or copied from the final successful run. |
| [05_Figures/](05_Figures/) | All 11 figures appearing in the working paper (PNG). |
| [06_References/](06_References/) | Reference and data-source information; full bibliography is in the manuscript. |
| [07_Manuscript/](07_Manuscript/) | Final working-paper PDF, including the full set of tables and figures. |
| [CITATION.cff](CITATION.cff) | Citation metadata for the working paper. |

## Data access and reproducibility

See [data instructions](01_Raw_Data/README.md) for the original WDI indicator order, data vintage, workbook, and exact filenames. The original WDI snapshot was last updated on December 16, 2026; the sources were accessed on December 25, 2026. A new WDI download or revised classification workbook may not exactly reproduce the paper. Raw inputs and generated country-year datasets are not included here pending review of applicable redistribution terms.

**Sources:** World Bank, [World Development Indicators](https://databank.worldbank.org/source/world-development-indicators) and [historical income classification](https://datahelpdesk.worldbank.org/knowledgebase/articles/906519-world-bank-country-and-lending-groups). See the [World Bank dataset terms](https://www.worldbank.org/ext/en/legal/terms-conditions/datasets) for attribution and any third-party conditions.

### Requirements

Stata 18 and the following user-written commands. Install only if they are missing:

```stata
ssc install estout
net install st0039, from(http://www.stata-journal.com/software/sj3-2)
ssc install xtscc
ssc install xtcsd
```

The master script checks for required commands. The Pesaran CD test is supplementary; it is attempted and its outcome is documented, even when unavailable.

### Replication

1. Download or clone this repository and place the two original input files in `01_Raw_Data/` as described in the data instructions.
2. In Stata, set the working directory to the root of the downloaded repository (the folder containing this README).
3. Run the master do-file:

```stata
cd "path/to/inflation-economic-growth"
do "03_Do_Files/00_master.do"
```

The master runs these files in order:

| Do-file | Purpose |
| --- | --- |
| `01_data_cleaning.do` | Import, clean, and organize WDI data. |
| `02_sample_selection.do` | Merge historical income groups and select developing-economy observations. |
| `03_descriptive_statistics.do` | Create the analysis-ready data, descriptive tables, and Figures 1–5. |
| `04_econometric_analysis.do` | Estimate baseline and sensitivity models and create the final estimation dataset. |
| `05_results_export.do` | Export regression tables, turning points, shape tests, marginal effects, and diagnostics. |
| `06_econometric_figures.do` | Export Figures 6–11. |

A full run replaces generated results and creates `Replication_Log.txt`. Use a fresh local copy if you want to preserve the included output snapshots. A successful run ends with `FULL REPLICATION COMPLETED SUCCESSFULLY`.

Expected checks for the original data vintage are 2,639 baseline observations, 133 economies, 51 stored estimates, 106 marginal-effect records, and 11 figures. The original author-side Stata run completed on December 25, 2026. The GitHub preparation involved static checks and copying files only; it did not rerun the econometric analysis.

## Citation

Awuah, E. K. (2026). *Inflation and economic growth in developing economies: A nonlinear panel data analysis* [Working paper].

Please cite the paper and the original World Bank data providers when using this project. Third-party data and software retain their own terms. No separate open-source license is assigned here pending the author's choice.

## Limitations

Annual growth and inflation are jointly determined, and fixed effects cannot remove all time-varying confounding or reverse causality. The complete-case sample is unbalanced, fitted turning points can be poorly supported by the data, and the IHS transformation is sensitive to measurement units. The study does not establish a causal inflation effect or a universal inflation target. See the paper for a fuller discussion.
