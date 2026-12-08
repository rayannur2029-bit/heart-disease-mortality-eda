# Heart Disease Mortality in the United States

**Rayan Nur | STAT 301-1 | Fall 2026**

## Project Overview

This project explores how heart disease mortality varies across U.S. counties and how these differences relate to socioeconomic conditions, geographic location, sex, and race/ethnicity.

I started with CDC mortality data and expanded the project by incorporating Census data on household income, poverty, educational attainment, and population. I also added county boundaries to explore geographic patterns through maps.

The primary analysis focuses on the **50 states and the District of Columbia**. Mortality rates cover 2022–2024 and are age-adjusted deaths per 100,000 adults aged 35 and older.

## Research Questions

- How does heart disease mortality vary across U.S. counties?
- How are income, poverty, and educational attainment associated with mortality?
- Do these relationships differ across geographic regions?
- How do mortality differences by sex and race vary across socioeconomic conditions?
- How does missing data affect which populations and counties can be included in the analysis?

## Data Sources

### CDC Heart Disease Mortality Data

[Original CDC Dataset](https://data.cdc.gov/Heart-Disease-Stroke-Prevention/Heart-Disease-Mortality-Data-Among-US-Adults-35-by/mri7-5jtw/about_data)

- **Mortality period:** 2022–2024
- **Original dataset:** 78,792 records
- **Accessed:** November 29, 2026
- A static copy is saved in `data/raw/`.

### American Community Survey (ACS)

[U.S. Census Bureau American Community Survey](https://www.census.gov/programs-surveys/acs)

- **Survey period:** 2020–2024 five-year estimates
- **Variables:** Median household income, population, poverty, and educational attainment
- **Acquisition method:** Census API using `tidycensus`
- **Retrieved:** December 8, 2026

### County Boundaries

[U.S. Census Bureau Cartographic Boundary Files](https://www.census.gov/geographies/mapping-files/time-series/geo/cartographic-boundary.html)

- **Boundary year:** 2024
- **Acquisition method:** `tigris`
- **Retrieved:** December 8, 2026
- Geographic boundaries are saved locally for reproducibility.

Additional dataset descriptions and variable definitions are provided in [data/README.md](data/README.md).

## Main Findings

- **Data coverage:** The primary dataset contains 75,408 records across 3,142 counties and county equivalents.
- **Overall mortality:** Rates are available for 3,129 counties, with a median of 357.6 deaths per 100,000.
- **Income:** Counties in the lowest income quartile have a median mortality rate of 435.9, compared with 296.6 in the highest quartile.
- **Geography:** The South has the highest regional median mortality rate, while the West has the lowest.
- **Socioeconomic conditions:** Among counties with complete socioeconomic data, income has the strongest observed linear association with mortality, followed by education and poverty.
- **Sex differences:** Male mortality exceeds female mortality in approximately 99.8% of counties with both rates available.
- **Racial differences:** Black mortality exceeds White mortality in approximately 76% of counties with both rates available.
- **Missing data:** Missing mortality rates are more common among certain racial and ethnic groups and in smaller counties.

## Repository Organization

| Folder | Description |
| --- | --- |
| `data/raw/` | Original datasets and geographic boundaries |
| `data/processed/` | Cleaned and joined datasets |
| `scripts/` | Data preparation, analysis, and visualization |
| `figures/` | Saved plots and county maps |
| `tables/` | Summary statistics and validation tables |
| `memo_1/` | First progress memo |
| `memo_2/` | Second progress memo |

## Reproducing the Analysis

### 1. Open the Project

Open `heart-disease-mortality-eda.Rproj` in RStudio to set the working directory to the main project folder.

### 2. Install Required Packages

```r
install.packages(c("tidyverse", "tidycensus", "tigris", "sf"))
```

### 3. Run the Scripts

Run the scripts in numerical order.

| Script | Purpose |
| --- | --- |
| `01_Imported_Data.R` | Import and inspect CDC data |
| `02_clean_data.R` | Clean mortality data |
| `03_clean_income.R` | Clean household income data |
| `04_join_data.R` | Join mortality and income data |
| `05_exploratory_analysis.R` | Perform initial exploratory analyses |
| `06_acquire_census_data.R` | Acquire and load Census data |
| `07_socioeconomic_wrangling.R` | Prepare socioeconomic variables |
| `08_data_quality_analysis.R` | Examine missing data and coverage |
| `09_spatial_analysis.R` | Create county-level maps |
| `10_multivariate_analysis.R` | Explore relationships across multiple variables |
| `11_review_results.R` | Review and validate results |

All raw data needed for the analysis are saved in the repository. A Census API key is only needed if the Census data need to be downloaded again.

The completed analysis produces **19 figures and 31 summary tables**.

## Limitations

- **Causality:** This is an exploratory analysis. Observed relationships should not be interpreted as causal.
- **Unit of analysis:** The data describe counties rather than individuals. Each county receives equal weight in county-level summaries.
- **Missing data:** Counties with complete demographic data may differ systematically from counties with missing data.
- **Geographic differences:** Some historical CDC county identifiers do not match the 2024 Census geography, particularly in Connecticut and Alaska. These unmatched records are documented rather than assigned to potentially incorrect geographic areas.
- **Map coverage:** Maps focus on the contiguous United States, while the primary statistical analysis includes all 50 states and the District of Columbia.

## Tools and References

- R and RStudio
- Quarto
- `tidyverse`
- `tidycensus`
- `tigris`
- `sf`
- [R for Data Science, 2nd Edition](https://r4ds.hadley.nz/) by Hadley Wickham, Mine Çetinkaya-Rundel, and Garrett Grolemund

## Generative AI Disclosure

ChatGPT was used to assist with organizing the analysis, developing and debugging R code, reviewing statistical interpretations, and improving documentation. I ran the analysis in RStudio and reviewed the resulting tables and figures.