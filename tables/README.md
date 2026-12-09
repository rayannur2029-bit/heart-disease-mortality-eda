# Summary Tables

**Rayan Nur | STAT 301-1 | Fall 2026**

[Main GitHub Repository](https://github.com/rayannur2029-bit/heart-disease-mortality-eda)

## Overview

This directory contains the 31 summary tables generated throughout my exploratory data analysis. I created these tables to examine statistical relationships, compare mortality across different groups, investigate data quality, and support the interpretations in my final report.

## Exploratory Analysis

| File | Description |
| --- | --- |
| `mortality_summary.csv` | Summary statistics for overall county mortality rates. |
| `income_mortality_summary.csv` | Mortality rates across household income quartiles. |
| `region_summary.csv` | Mortality comparisons across Census regions. |
| `sex_summary.csv` | Male and female mortality comparisons. |
| `race_summary.csv` | Black and White mortality comparisons. |

## Data Quality and Missingness

| File | Description |
| --- | --- |
| `quality_summary.csv` | Overall mortality data availability. |
| `missing_by_race.csv` | Missing mortality estimates by race and ethnicity. |
| `missing_by_sex.csv` | Missing mortality estimates by sex. |
| `missing_by_population.csv` | Missingness across county population quartiles. |
| `missing_by_region_race.csv` | Geographic differences in missing mortality data by race. |
| `population_summary.csv` | County population quartile boundaries and counts. |
| `socioeconomic_missing.csv` | Missing socioeconomic estimates. |
| `scope_summary.csv` | Dataset coverage at different stages of preparation. |
| `race_coverage.csv` | Comparison of counties with and without matched racial mortality estimates. |

## Geographic Analysis

| File | Description |
| --- | --- |
| `map_coverage.csv` | Data availability across mapped counties. |
| `sex_map_coverage.csv` | Geographic coverage of male-female mortality differences. |
| `unmatched_geography.csv` | County identifiers that could not be matched to Census boundaries. |

## Socioeconomic Analysis

| File | Description |
| --- | --- |
| `income_quartiles.csv` | Household income quartile boundaries. |
| `income_region_summary.csv` | Mortality across income groups and geographic regions. |
| `correlation_summary.csv` | Correlations between socioeconomic variables and mortality. |
| `regional_correlations.csv` | Socioeconomic correlations within each Census region. |
| `complete_case_correlations.csv` | Correlations using counties with complete socioeconomic and mortality data. |
| `combined_disadvantage.csv` | Mortality across combinations of poverty and education quartiles. |
| `high_poverty_education.csv` | Counties with both high poverty and high educational attainment. |
| `socioeconomic_summary.csv` | Summary statistics for socioeconomic variables. |

## Demographic Differences and Unusual Observations

| File | Description |
| --- | --- |
| `sex_gap_summary.csv` | Male-female mortality differences across income groups and regions. |
| `race_gap_summary.csv` | Black-White mortality differences across income groups and regions. |
| `demographic_gap_summary.csv` | Overall summary of matched demographic mortality differences. |
| `highest_mortality.csv` | Counties with the highest observed mortality rates. |
| `lowest_education.csv` | Counties with the lowest educational attainment estimates. |
| `largest_sex_gaps.csv` | Counties with the largest male-female mortality differences. |

## Purpose of These Tables

I included these tables because visualizations are useful for identifying general patterns, while tables allow me to examine exact values, sample sizes, and differences between groups.

The tables also helped me investigate unexpected findings and determine whether missing data could influence my interpretations.

Mortality rates and mortality differences are expressed per 100,000 adults aged 35 and older.

## Related Directories

- [Analysis Scripts](../scripts/)
- [Figures and Maps](../figures/)
- [Data Documentation](../data/)
- [Final Report](../final_report/)
- [Executive Summary](../executive_summary/)
