# GBD 2010 Age-Specific Mortality Analysis
### Global Burden of Disease Study — Country-Level Mortality Trends, 1970–2010

[![R Version](https://img.shields.io/badge/R-%3E%3D4.1.0-blue)](https://www.r-project.org/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

---

## Overview

This project performs a reproducible biostatistical analysis of the **IHME Global Burden of Disease (GBD) 2010** age-specific mortality dataset, covering **187 countries** from **1970 to 2010**. The analysis examines temporal trends in all-cause mortality by country, age group, and sex, producing publication-ready figures and summary tables.

---

## Dataset

| Field | Details |
|---|---|
| **Source** | Institute for Health Metrics and Evaluation (IHME) |
| **Study** | Global Burden of Disease 2010 |
| **File** | `IHME_GBD_2010_MORTALITY_AGE_SPECIFIC_BY_COUNTRY_1970_2010.csv` |
| **Rows** | ~58,905 observations |
| **Period** | 1970 – 2010 |
| **Variables** | Country Code, Country Name, Year, Age Group, Sex, Number of Deaths, Death Rate per 100,000 |

---

## Project Structure

```
my-project/
├── my-project.Rproj          # RStudio project file
├── README.md                 # This file
├── .gitignore                # Git ignore rules
│
├── data/
│   └── IHME_GBD_2010_MORTALITY_AGE_SPECIFIC_BY_COUNTRY_1970_2010.csv
│
├── scripts/
│   ├── 01_clean_data.R       # Data ingestion, cleaning, validation
│   ├── 02_analysis.R         # Descriptive statistics & trend analysis
│   └── 03_visualization.R    # Publication-ready figures
│
├── output/
│   ├── figures/              # PNG/SVG plots
│   └── tables/               # CSV summary tables
│
└── report/
    └── report.Rmd            # Full reproducible R Markdown report
```

---

## Analyses Performed

1. **Data Cleaning** — type coercion, missing value audit, duplicate removal
2. **Descriptive Statistics** — mortality summaries by country, age group, and sex
3. **Temporal Trends** — decade-over-decade death rate changes (1970–2010)
4. **Age-Group Comparisons** — neonatal vs. infant vs. early childhood mortality
5. **Sex Differentials** — male vs. female mortality rate ratios
6. **Top/Bottom Countries** — rankings by death rate in 2010
7. **Visualization** — trend lines, heatmaps, bar charts, sex-ratio plots

---

## Reproducing the Analysis

### Prerequisites

```r
install.packages(c("tidyverse", "janitor", "scales", "ggthemes",
                   "knitr", "rmarkdown", "kableExtra", "here"))
```

### Run in order

```r
source("scripts/01_clean_data.R")
source("scripts/02_analysis.R")
source("scripts/03_visualization.R")
```

Or render the full report:

```r
rmarkdown::render("report/report.Rmd")
```

---

## Outputs

| Output | Description |
|---|---|
| `output/tables/summary_stats.csv` | Descriptive statistics by age group & sex |
| `output/tables/top_countries_2010.csv` | Country rankings by death rate, 2010 |
| `output/tables/decadal_trends.csv` | Mean death rates per decade |
| `output/figures/trend_overall.png` | Global death rate trend 1970–2010 |
| `output/figures/age_group_comparison.png` | Death rates by age group |
| `output/figures/sex_ratio_heatmap.png` | Male:Female mortality ratio heatmap |
| `output/figures/top10_countries_2010.png` | Top 10 countries by death rate |
| `report/report.html` | Full reproducible report |

---

## Citation

> Institute for Health Metrics and Evaluation (IHME). *GBD 2010 Age-Specific Mortality by Country, 1970–2010*. Seattle, WA: IHME, 2012. Available from [http://ghdx.healthdata.org](http://ghdx.healthdata.org)

---

## License

This project is licensed under the MIT License. The underlying IHME data are subject to IHME's [Free-of-Charge Non-Commercial User Agreement](https://www.healthdata.org/Data-tools-practices/data-practices/ihme-free-charge-non-commercial-user-agreement).
