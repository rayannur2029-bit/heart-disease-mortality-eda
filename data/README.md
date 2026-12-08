# Data Documentation

This folder contains the original and processed datasets used in my exploratory analysis of heart disease mortality across U.S. counties.

## Raw Data

The `raw/` folder contains saved copies of the original datasets. These files are retained so the analysis can be reproduced without downloading the data again.

### CDC Heart Disease Mortality

- **File:** `heart_disease_mortality.csv`
- **Source:** [CDC Heart Disease Mortality Data](https://data.cdc.gov/Heart-Disease-Stroke-Prevention/Heart-Disease-Mortality-Data-Among-US-Adults-35-by/mri7-5jtw/about_data)
- **Period:** 2022–2024
- **Accessed:** November 29, 2026
- **Original records:** 78,792

The dataset contains age-adjusted heart disease mortality rates per 100,000 adults aged 35 and older, with breakdowns by geographic location, sex, and race/ethnicity.

County-level mortality estimates are spatially smoothed.

### American Community Survey

- **Source:** [U.S. Census Bureau](https://www.census.gov/programs-surveys/acs)
- **Period:** 2020–2024 five-year estimates

| File | Description |
| --- | --- |
| `median_income.csv` | Original household income data used in Memo 2 |
| `acs_socioeconomic_2024.csv` | Expanded socioeconomic data retrieved through the Census API |
| `acquisition_log.csv` | Documentation of data acquisition |

The expanded Census dataset was acquired using the `tidycensus` package.

### County Boundaries

- **File:** `county_boundaries_2024.rds`
- **Source:** [Census Cartographic Boundary Files](https://www.census.gov/geographies/mapping-files/time-series/geo/cartographic-boundary.html)
- **Boundary year:** 2024

County boundaries were retrieved using `tigris` and saved locally for geographic analysis.

## Census Variables

| Variable | Description |
| --- | --- |
| B19013_001 | Median household income |
| B01003_001 | Total population |
| B17001_001 | Population for whom poverty status is determined |
| B17001_002 | Population below the poverty level |
| B15003_001 | Population aged 25 and older |
| B15003_022 | Bachelor's degree |
| B15003_023 | Master's degree |
| B15003_024 | Professional school degree |
| B15003_025 | Doctorate degree |

## Processed Data

The `processed/` folder contains datasets created by the R scripts.

| File | Description |
| --- | --- |
| `heart_clean.csv` | Cleaned CDC mortality data |
| `income_clean.csv` | Cleaned household income data |
| `heart_income.csv` | Mortality data joined with original income data |
| `county_analysis.csv` | Initial county-level analytical dataset |
| `county_socioeconomic.csv` | Prepared Census socioeconomic variables |
| `county_enriched.csv` | Mortality data joined with expanded socioeconomic variables |
| `county_us.csv` | Primary dataset restricted to the 50 states and DC |
| `county_income_groups.csv` | County income quartile classifications |
| `county_disadvantage.csv` | Combined poverty and education classifications |
| `county_sex_gaps.csv` | Matched male and female mortality differences |
| `county_race_gaps.csv` | Matched Black and White mortality differences |

## Variable Definitions

| Variable | Description |
| --- | --- |
| `location_id` | Geographic identifier stored as text to preserve leading zeros |
| `location` | County or county-equivalent name |
| `state` | State abbreviation |
| `region` | Census geographic region |
| `year` | Mortality reporting period |
| `geographic_level` | Geographic level of the observation |
| `mortality_rate` | Age-adjusted heart disease deaths per 100,000 adults aged 35 and older |
| `rate_type` | Type of mortality rate |
| `sex` | Sex classification |
| `race_ethnicity` | Race or ethnicity classification |
| `footnote` | CDC data footnote |
| `missing_rate` | Indicator of missing mortality data |
| `latitude` | Geographic latitude |
| `longitude` | Geographic longitude |
| `median_income` | Median household income in dollars |
| `total_population` | Estimated county population |
| `poverty_rate` | Percentage of the eligible population below the poverty level |
| `education_rate` | Percentage of adults aged 25 and older with a bachelor's degree or higher |
| `income_group` | County household income quartile |
| `poverty_group` | County poverty rate quartile |
| `education_group` | County educational attainment quartile |
| `sex_gap` | Male mortality rate minus female mortality rate |
| `race_gap` | Black mortality rate minus White mortality rate |

## Derived Variables

**Poverty rate:** Population below the poverty level divided by the population for whom poverty status is determined, multiplied by 100.

**Educational attainment:** Population aged 25 and older with a bachelor's, master's, professional, or doctorate degree divided by the total population aged 25 and older, multiplied by 100.

**Mortality gaps:** Differences between demographic mortality rates within the same county. Both rates must be available for a county to be included.

## Data Coverage

| Dataset | Records | Missing Mortality |
| --- | ---: | ---: |
| Original CDC dataset | 78,792 | 55.50% |
| All county records, including territories | 77,424 | 56.01% |
| Primary analysis: 50 states and DC | 75,408 | 55.16% |

The primary dataset contains 3,142 counties and county equivalents. Overall mortality rates are available for 3,129 of these counties.

## Cleaning and Joining Decisions

- Geographic identifiers are stored as character values to preserve leading zeros.
- County-level datasets are joined using geographic identifiers rather than county names.
- U.S. territories are excluded from the primary statistical analysis.
- Missing mortality values are retained rather than replaced with zero.
- Analyses use available observations for the variables being examined.
- Demographic comparisons use counties with both relevant mortality rates available.
- Groups with fewer than 10 observations are flagged because their summaries may be unstable.
- Maps are restricted to the contiguous United States.

## Data Limitations

### Missing Mortality Rates

Missingness differs substantially across demographic groups and county population sizes. This limits the representativeness of demographic comparisons.

### Geographic Compatibility

Nine CDC county identifiers do not match the 2024 Census geography in the primary dataset.

Eight are historical Connecticut counties, which have been replaced by planning regions in Census geography. The remaining identifier corresponds to Valdez-Cordova in Alaska.

These records are documented rather than matched to potentially incorrect geographic areas.

### Census Estimates

The socioeconomic variables are survey-based estimates. Their margins of error are not incorporated into the statistical comparisons.

### Interpretation

The analysis describes county-level associations rather than individual-level relationships. Counties receive equal weight in county-level summaries, regardless of population size.

The results should not be interpreted as evidence of causation.

## Reproducibility

The raw datasets are saved locally. Processed datasets can be regenerated by running the R scripts in numerical order from the project root.

A Census API key is only required if the saved Census data need to be downloaded again.
