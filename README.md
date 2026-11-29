# Heart Disease Mortality in the United States

Building off of Memo #1, this repo contains my STAT 301-1 final project: an exploratory analysis of how heart disease death rates differ across U.S. counties by household income, sex, race/ethnicity, and region. Since Memo #1, I saved a static copy of the CDC data, cleaned it, added Census median household income, joined the two datasets, and completed my first set of explorations (the work in Memo #2).

## The data

- **CDC heart disease mortality data:** Heart Disease Mortality Data Among US Adults (35+) by State/Territory and County, 2022-2024. Rates are deaths per 100,000 adults, age-adjusted three-year averages (county rates are also spatially smoothed). The data only has one year value (2023), so I can't look at trends over time.
  Link: https://data.cdc.gov/d/mri7-5jtw (accessed DATE)
- **Census median household income:** American Community Survey 5-year estimates, 2020-2024, Table B19013, in 2024 inflation-adjusted dollars.
  Link: https://data.census.gov/table/ACSDT5Y2024.B19013 (accessed DATE)

The two datasets are joined using 5-digit county FIPS codes.

## What's in this repo

| Folder / file | What it is |
| --- | --- |
| `data/raw/` | The original CDC and Census files, untouched |
| `data/processed/` | Cleaned and joined data |
| `scripts/` | R scripts, numbered in the order to run them |
| `figures/` | Saved plots used in the memos |
| `memo_1/` | Progress Memo 1 |
| `progress_memo_2.qmd` | Progress Memo 2 |

## The scripts

| Script | What it does |
| --- | --- |
| `01_Imported_Data.R` | Imports the CDC data and looks at its structure |
| `02_clean_data.R` | Cleans the CDC data, checks missing values, and builds the region variable |
| `03_clean_income.R` | Cleans the Census income data |
| `04_join_data.R` | Joins income to mortality and checks which counties didn't match |
| `05_exploratory_analysis.R` | Does the analysis (income, sex, race/ethnicity, region) and saves the figures |

## How to run it

1. Open the `.Rproj` file in RStudio.
2. Make sure the tidyverse is installed.
3. Run scripts 01 through 05 in order.
4. Render `progress_memo_2.qmd` with Quarto.

## A few things to know about the data

- Each row is an estimate for a place and a sex/race group, not a person, so counties show up many times.
- A lot of death rates are missing for smaller racial and ethnic groups, so I compare groups carefully.
- Everything here is county-level, so the results describe counties, not individuals.

## Where things stand

Data cleaning, joining, and the first round of exploration are done. I still plan to do multivariate exploration for the final project.
