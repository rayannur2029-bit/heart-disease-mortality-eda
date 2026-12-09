# Heart Disease Mortality Across U.S. Counties

**Rayan Nur | STAT 301-1 | Fall 2026**

[GitHub Repository](https://github.com/rayannur2029-bit/heart-disease-mortality-eda)

## Project Overview

For my final project, I wanted to explore how heart disease mortality varies across U.S. counties and whether these differences are associated with socioeconomic conditions, geographic location, sex, and race and ethnicity.

I started with CDC mortality data and expanded my analysis by incorporating Census data on household income, poverty, educational attainment, and population. I also included county boundaries to investigate geographic patterns.

The primary analysis focuses on the 50 states and Washington, D.C. Mortality rates cover 2022–2024 and represent age-adjusted deaths per 100,000 adults aged 35 and older.

## Project Navigation

| Directory | Description |
| --- | --- |
| [Executive Summary](executive_summary/) | Condensed overview of the main findings and conclusions. |
| [Final Report](final_report/) | Complete exploratory data analysis, interpretations, and limitations. |
| [Data](data/README.md) | Original and processed datasets, sources, and variable definitions. |
| [Scripts](scripts/README.md) | Detailed descriptions of all 11 R scripts. |
| [Figures](figures/README.md) | Documentation of all 19 visualizations and geographic maps. |
| [Tables](tables/README.md) | Documentation of all 31 statistical summary tables. |
| [Progress Memo 1](memo_1/) | Initial research questions and data exploration plans. |
| [Progress Memo 2](memo_2/) | Initial data augmentation and exploratory analysis. |

## Research Questions

- How does heart disease mortality vary across U.S. counties?
- How are income, poverty, and educational attainment associated with mortality?
- Do these relationships differ across geographic regions?
- How do mortality differences by sex and race vary across socioeconomic conditions?
- How does missing data affect the populations and counties included in the analysis?

## Data Sources

### CDC Heart Disease Mortality Data

[Original CDC Dataset](https://data.cdc.gov/Heart-Disease-Stroke-Prevention/Heart-Disease-Mortality-Data-Among-US-Adults-35-by/mri7-5jtw/about_data)

- Mortality period: 2022–2024
- Original dataset: 78,792 records
- Accessed: November 29, 2026
- A static copy is saved in `data/raw/`.

### American Community Survey (ACS)

[U.S. Census Bureau American Community Survey](https://www.census.gov/programs-surveys/acs)

- Survey period: 2020–2024 five-year estimates
- Variables: Household income, population, poverty, and educational attainment
- Acquisition method: Census API using `tidycensus`
- Retrieved: December 8, 2026

### County Boundaries

[U.S. Census Bureau Cartographic Boundary Files](https://www.census.gov/geographies/mapping-files/time-series/geo/cartographic-boundary.html)

- Boundary year: 2024
- Acquisition method: `tigris`
- Retrieved: December 8, 2026

Additional information is available in the [Data README](data/README.md).

## Main Findings

| Finding | Result |
| --- | --- |
| Data coverage | 75,408 records across 3,142 counties and county equivalents. |
| Overall mortality | Median county mortality rate of 357.6 deaths per 100,000 across 3,129 counties. |
| Household income | Median mortality of 435.9 in the lowest income quartile compared with 296.6 in the highest. |
| Geographic differences | The South had the highest regional median mortality at 409.4, while the West had the lowest at 292.4. |
| Socioeconomic relationships | Income had the strongest observed linear association with mortality (r = -0.577), followed by education and poverty. |
| Combined disadvantage | Counties with high poverty and low educational attainment had a median mortality rate of 455.2. |
| Sex differences | Male mortality exceeded female mortality in approximately 99.8% of matched counties. |
| Racial differences | Black mortality exceeded White mortality in approximately 76% of matched counties. |
| Missing data | Missing mortality estimates were more common among certain racial and ethnic groups and smaller counties. |

One of my main takeaways was that although socioeconomic disadvantage is associated with higher mortality, household income alone does not account for all geographic and demographic differences.

## Analysis Workflow

The analysis is organized into 11 R scripts.

| Script | Purpose |
| --- | --- |
| `01_Imported_Data.R` | Import and inspect CDC data. |
| `02_clean_data.R` | Clean mortality data. |
| `03_clean_income.R` | Clean original household income data. |
| `04_join_data.R` | Join mortality and income data. |
| `05_acquire_census_data.R` | Acquire expanded Census data and geographic boundaries. |
| `06_socioeconomic_wrangling.R` | Prepare and join socioeconomic variables. |
| `07_exploratory_analysis.R` | Conduct univariate and bivariate analyses. |
| `08_data_quality_analysis.R` | Investigate missingness and data coverage. |
| `09_spatial_analysis.R` | Create county-level geographic maps. |
| `10_multivariate_analysis.R` | Examine relationships between multiple variables. |
| `11_review_results.R` | Review final results and statistical consistency. |

More detailed explanations are provided in the [Scripts README](scripts/README.md).

## Reproducing the Analysis

1. Open `heart-disease-mortality-eda.Rproj` in RStudio.
2. Install the required packages: `tidyverse`, `tidycensus`, `tigris`, and `sf`.
3. Run the scripts in numerical order from the main project directory.

The original datasets are saved locally in the repository. A Census API key is only needed if the Census data must be downloaded again.

The completed analysis generates 19 figures and 31 summary tables, which are used throughout the final report.

## Limitations

- This is an exploratory analysis, and observed relationships should not be interpreted as causal.
- The data describe counties rather than individuals.
- Counties receive equal weight in county-level summaries.
- Missing demographic mortality estimates may affect the representativeness of comparisons.
- Some historical county identifiers do not match the 2024 Census geography, particularly in Connecticut and Alaska.
- Geographic maps cover the contiguous United States, while the primary statistical analysis includes all 50 states and Washington, D.C.
- Margins of error for Census socioeconomic estimates are not incorporated into the analysis.

## Tools and References

- R and RStudio
- Quarto
- `tidyverse`
- `ggplot2`
- `tidycensus`
- `tigris`
- `sf`
- [R for Data Science, 2nd Edition](https://r4ds.hadley.nz/) by Hadley Wickham, Mine Çetinkaya-Rundel, and Garrett Grolemund.

## Generative AI Disclosure

I used ChatGPT as a supplemental resource for coding, troubleshooting, and refining my written explanations throughout the project.