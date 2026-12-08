# Heart Disease Mortality: Review Final Results

library(tidyverse)

# Import the primary analytical dataset
county_us <- read_csv(
  "data/processed/county_us.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

# Import the complete county dataset for scope comparisons
county_enriched <- read_csv(
  "data/processed/county_enriched.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

# Import cleaned CDC data for original missingness comparisons
heart_clean <- read_csv(
  "data/processed/heart_clean.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

# Select overall county mortality observations
county_overall <- county_us |>
  filter(
    sex == "Overall",
    race_ethnicity == "Overall"
  )

# Compare missingness across different geographic scopes
# This explains differences between the memos and final report
scope_summary <- tibble(
  dataset = c(
    "Original CDC dataset",
    "All county records including territories",
    "Primary analysis: 50 states and DC"
  ),
  records = c(
    nrow(heart_clean),
    nrow(county_enriched),
    nrow(county_us)
  ),
  missing_mortality = c(
    sum(is.na(heart_clean$mortality_rate)),
    sum(is.na(county_enriched$mortality_rate)),
    sum(is.na(county_us$mortality_rate))
  )
) |>
  mutate(
    percent_missing = missing_mortality / records * 100
  )

print(scope_summary)

# Summarise socioeconomic distributions
# Reshape variables to create a readable summary table
socioeconomic_summary <- county_overall |>
  select(
    median_income,
    poverty_rate,
    education_rate,
    total_population
  ) |>
  pivot_longer(
    cols = everything(),
    names_to = "variable",
    values_to = "value"
  ) |>
  group_by(variable) |>
  summarise(
    available = sum(!is.na(value)),
    missing = sum(is.na(value)),
    minimum = min(value, na.rm = TRUE),
    q1 = quantile(value, 0.25, na.rm = TRUE),
    median = median(value, na.rm = TRUE),
    mean = mean(value, na.rm = TRUE),
    q3 = quantile(value, 0.75, na.rm = TRUE),
    maximum = max(value, na.rm = TRUE),
    .groups = "drop"
  )

print(socioeconomic_summary, width = Inf)

# Import matched demographic mortality gaps
sex_gaps <- read_csv(
  "data/processed/county_sex_gaps.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

race_gaps <- read_csv(
  "data/processed/county_race_gaps.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

# Combine demographic gaps into a common format
demographic_gaps <- bind_rows(
  sex_gaps |>
    transmute(
      location_id,
      comparison = "Male minus female",
      gap = sex_gap
    ),
  race_gaps |>
    transmute(
      location_id,
      comparison = "Black minus White",
      gap = race_gap
    )
)

# Summarise both demographic comparisons
gap_summary <- demographic_gaps |>
  group_by(comparison) |>
  summarise(
    matched_counties = n(),
    minimum = min(gap),
    q1 = quantile(gap, 0.25),
    median = median(gap),
    mean = mean(gap),
    q3 = quantile(gap, 0.75),
    maximum = max(gap),
    percent_positive = mean(gap > 0) * 100,
    .groups = "drop"
  )

print(gap_summary, width = Inf)

# Examine counties with the highest mortality rates
highest_mortality <- county_overall |>
  filter(!is.na(mortality_rate)) |>
  select(
    location_id,
    location,
    state,
    mortality_rate,
    total_population
  ) |>
  arrange(desc(mortality_rate)) |>
  slice_head(n = 10)

print(highest_mortality, n = Inf)

# Examine counties with the lowest education estimates
lowest_education <- county_overall |>
  filter(!is.na(education_rate)) |>
  select(
    location_id,
    location,
    state,
    education_rate,
    total_population
  ) |>
  arrange(education_rate) |>
  slice_head(n = 10)

print(lowest_education, n = Inf)

# Examine the largest male-female mortality gaps
largest_sex_gaps <- sex_gaps |>
  left_join(
    county_overall |>
      select(
        location_id,
        location,
        state,
        total_population
      ),
    join_by(location_id),
    relationship = "one-to-one"
  ) |>
  arrange(desc(sex_gap)) |>
  slice_head(n = 10)

print(largest_sex_gaps, n = Inf)

# Save additional summary tables
write_csv(
  scope_summary,
  "tables/scope_summary.csv"
)

write_csv(
  socioeconomic_summary,
  "tables/socioeconomic_summary.csv"
)

write_csv(
  gap_summary,
  "tables/demographic_gap_summary.csv"
)

write_csv(
  highest_mortality,
  "tables/highest_mortality.csv"
)

write_csv(
  lowest_education,
  "tables/lowest_education.csv"
)

write_csv(
  largest_sex_gaps,
  "tables/largest_sex_gaps.csv"
)

# Check that the primary dataset excludes territories
geographic_check <- county_us |>
  summarise(
    records = n(),
    counties = n_distinct(location_id),
    states = n_distinct(state),
    other_region_records = sum(region == "Other")
  )

print(geographic_check)

# Check that overall county identifiers are unique
duplicate_counties <- county_overall |>
  count(location_id) |>
  filter(n > 1)

print(duplicate_counties)

# Verify consistency between analytical datasets
income_region_summary <- read_csv(
  "tables/income_region_summary.csv",
  show_col_types = FALSE
)

county_analysis <- read_csv(
  "data/processed/county_analysis.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

income_coverage_check <- tibble(
  analytical_counties = nrow(county_analysis),
  regional_counties = sum(
    income_region_summary$counties
  ),
  difference = nrow(county_analysis) -
    sum(income_region_summary$counties)
)

print(income_coverage_check)

# Identify all saved summary tables
table_files <- list.files(
  "tables",
  pattern = "\\.csv$",
  full.names = TRUE
)

# Read saved tables using iteration
results <- map(
  table_files,
  \(path) read_csv(
    path,
    col_types = cols(.default = col_character()),
    show_col_types = FALSE
  )
)

# Identify all saved figures
figure_files <- list.files(
  "figures",
  pattern = "\\.png$"
)

# Export numerical results for report preparation
# capture.output is a base R helper used only for documentation
capture.output({
  
  cat("HEART DISEASE MORTALITY: FINAL RESULTS\n")
  cat("Primary analysis: 50 states and District of Columbia\n")
  cat("Mortality period: 2022-2024\n")
  cat("Socioeconomic period: 2020-2024 ACS\n")
  
  cat("\nGEOGRAPHIC VALIDATION\n")
  print(geographic_check, width = Inf)
  
  cat("\nDUPLICATE COUNTY IDENTIFIERS\n")
  print(duplicate_counties, n = Inf)
  
  cat("\nINCOME COVERAGE VALIDATION\n")
  print(income_coverage_check, width = Inf)
  
  # Print each saved summary table
  walk2(
    basename(table_files),
    results,
    \(name, data) {
      
      cat("\n")
      cat("----------------------------------------\n")
      cat(name, "\n")
      cat("----------------------------------------\n")
      
      print(
        data,
        n = Inf,
        width = Inf
      )
    }
  )
  
  # List available figures
  cat("\nAVAILABLE FIGURES\n")
  print(figure_files)
  
  cat("\nTOTAL FIGURES\n")
  print(length(figure_files))
  
  cat("\nTOTAL SUMMARY TABLES\n")
  print(length(table_files))
  
}, file = "final_results.txt")

message("Results saved to final_results.txt")