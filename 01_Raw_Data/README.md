# Original data inputs

The repository uses two original World Bank source files, retrieved for the study on December 25, 2026. The data are public-access country-level series; verify any indicator-specific reuse and redistribution restrictions before publishing the original snapshots. The analytical scripts require the exact vintage and column order to reproduce the study.

## Required files (place locally in this folder)

| Local filename | Source | SHA-256 of original input |
| --- | --- | --- |
| `WDI_raw.csv` | [World Development Indicators (DataBank)](https://databank.worldbank.org/source/world-development-indicators), last updated December 16, 2026 | `f324b782938c38c9ad719e63064872771984c6ae37a774afa8836822260d8fbe` |
| `WB_income_classification.xlsx` | [World Bank country and lending groups: historical classification](https://datahelpdesk.worldbank.org/knowledgebase/articles/906519-world-bank-country-and-lending-groups) | `a4024eb8052150155034559daf053aabbc16336d8290efeb5629e6eeb6515a60` |

The WDI file was originally named `WDI_raw.csv.csv`. Renaming it to `WDI_raw.csv` is optional and does not change its contents. The do-files accept both names and the original nested folder path. Leave the CSV header, all data rows, and footer unchanged. Do not open and resave either input in Excel before replication.

The historical classification workbook uses the worksheet `Country Analytical History`. The scripts match historical fiscal-year classifications to the observation year following the paper's sample-selection procedure.

### WDI extraction details

The original raw extract included calendar years 1990–2025 and 266 economies/aggregate entities. The estimation period is restricted to 2000–2024 in the do-files. Export a wide DataBank CSV with observations as rows (Time, Time Code, Country Name, Country Code) and the following 14 indicators in this exact column order:

| Order | WDI code | Indicator |
| --- | --- | --- |
| 1 | `NY.GDP.PCAP.KD.ZG` | GDP per capita growth (annual %) |
| 2 | `FP.CPI.TOTL.ZG` | Inflation, consumer prices (annual %) |
| 3 | `NE.GDI.FTOT.ZS` | Gross fixed capital formation (% of GDP) |
| 4 | `NE.TRD.GNFS.ZS` | Trade (% of GDP) |
| 5 | `NE.CON.GOVT.ZS` | General government final consumption expenditure (% of GDP) |
| 6 | `SP.POP.GROW` | Population growth (annual %) |
| 7 | `NY.GDP.MKTP.KD.ZG` | GDP growth (annual %) |
| 8 | `NY.GDP.DEFL.KD.ZG` | Inflation, GDP deflator (annual %) |
| 9 | `NY.GDP.PCAP.KD` | GDP per capita (constant 2015 US$) |
| 10 | `BX.KLT.DINV.WD.GD.ZS` | Foreign direct investment, net inflows (% of GDP) |
| 11 | `FS.AST.PRVT.GD.ZS` | Domestic credit to private sector (% of GDP) |
| 12 | `FM.LBL.BMNY.ZG` | Broad money growth (annual %) |
| 13 | `NE.GDI.TOTL.ZS` | Gross capital formation (% of GDP) |
| 14 | `SP.POP.TOTL` | Population, total |

Current downloads are useful for approximate reconstruction, but revised source vintages may change the sample and estimates. Use the frozen original inputs for exact replication; if an exact vintage cannot be obtained, report the difference rather than modifying the assertions to force a match.

### Verify files on Windows

In PowerShell, from the repository root:

```powershell
Get-FileHash .\01_Raw_Data\WDI_raw.csv -Algorithm SHA256
Get-FileHash .\01_Raw_Data\WB_income_classification.xlsx -Algorithm SHA256
```

Compare the results to the table above.

**Attribution:** World Bank, World Development Indicators (and underlying data providers); World Bank, historical income classifications. [Dataset terms of use](https://www.worldbank.org/ext/en/legal/terms-conditions/datasets).
