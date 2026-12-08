# Heart Disease Mortality: Socioeconomic Data Wrangling

library(tidyverse)

# Import locally stored ACS data
acs_raw <- read_csv(
  "data/raw/acs_socioeconomic_2024.csv",
  col_types = cols(GEOID = col_character()),
  show_col_types = FALSE
)

# Import cleaned CDC mortality data
heart_clean <- read_csv(
  "data/processed/heart_clean.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

# Standardize variable names for both old and new ACS downloads
acs_raw <- acs_raw |>
  mutate(
    variable = case_when(
      variable == "B19013_001" ~ "median_income",
      variable == "B01003_001" ~ "total_population",
      variable == "B17001_001" ~ "poverty_universe",
      variable == "B17001_002" ~ "below_poverty",
      variable == "B15003_001" ~ "population_25_plus",
      variable == "B15003_022" ~ "bachelors",
      variable == "B15003_023" ~ "masters",
      variable == "B15003_024" ~ "professional",
      variable == "B15003_025" ~ "doctorate",
      TRUE ~ variable
    )
  )

# Check that each county has one estimate per variable
acs_raw |>
  count(GEOID, variable) |>
  filter(n > 1) |>
  print()

# Convert ACS data from long to wide format
county_socioeconomic <- acs_raw |>
  select(GEOID, NAME, variable, estimate) |>
  mutate(
    estimate = if_else(
      estimate < 0,
      NA_real_,
      estimate
    )
  ) |>
  pivot_wider(
    names_from = variable,
    values_from = estimate
  ) |>
  rename(
    location_id = GEOID,
    county = NAME
  ) |>
  mutate(
    poverty_rate = if_else(
      poverty_universe > 0,
      below_poverty / poverty_universe * 100,
      NA_real_
    ),
    education_rate = if_else(
      population_25_plus > 0,
      (bachelors + masters + professional + doctorate) /
        population_25_plus * 100,
      NA_real_
    )
  ) |>
  select(
    location_id,
    county,
    median_income,
    total_population,
    poverty_rate,
    education_rate
  )

# Check socioeconomic data dimensions
print(dim(county_socioeconomic))

# Verify that county identifiers are unique
county_socioeconomic |>
  count(location_id) |>
  filter(n > 1) |>
  print()

# Summarise missing socioeconomic estimates
county_socioeconomic |>
  summarise(
    across(
      c(
        median_income,
        total_population,
        poverty_rate,
        education_rate
      ),
      \(x) sum(is.na(x))
    )
  ) |>
  print()

# Examine socioeconomic distributions
county_socioeconomic |>
  summarise(
    across(
      c(
        median_income,
        total_population,
        poverty_rate,
        education_rate
      ),
      list(
        min = \(x) min(x, na.rm = TRUE),
        median = \(x) median(x, na.rm = TRUE),
        max = \(x) max(x, na.rm = TRUE)
      )
    )
  ) |>
  print(width = Inf)

# Check for impossible percentage values
county_socioeconomic |>
  filter(
    poverty_rate < 0 |
      poverty_rate > 100 |
      education_rate < 0 |
      education_rate > 100
  ) |>
  print()

# Save cleaned socioeconomic data
write_csv(
  county_socioeconomic,
  "data/processed/county_socioeconomic.csv"
)

# Retain all county-level CDC records
heart_county <- heart_clean |>
  filter(geographic_level == "County")

# Join mortality and socioeconomic information
county_enriched <- heart_county |>
  left_join(
    county_socioeconomic,
    join_by(location_id),
    relationship = "many-to-one"
  )

# Verify that the join preserved all mortality records
tibble(
  rows_before_join = nrow(heart_county),
  rows_after_join = nrow(county_enriched),
  rows_added = nrow(county_enriched) - nrow(heart_county)
) |>
  print()

# Identify unmatched geographic identifiers
unmatched_counties <- heart_county |>
  distinct(location_id, state, location) |>
  anti_join(
    county_socioeconomic,
    join_by(location_id)
  ) |>
  arrange(state, location)

print(unmatched_counties, n = Inf)

# Save the complete enriched dataset
write_csv(
  county_enriched,
  "data/processed/county_enriched.csv"
)

# Restrict primary analysis to the 50 states and DC
county_us <- county_enriched |>
  filter(region != "Other")

# Verify the geographic scope of the primary analysis
county_us |>
  summarise(
    records = n(),
    counties = n_distinct(location_id),
    states = n_distinct(state)
  ) |>
  print()

# Save a consistent dataset for all final analyses
write_csv(
  county_us,
  "data/processed/county_us.csv"
)

# Calculate matched male-female mortality differences
# independently of geographic mapping
sex_gaps <- county_us |>
  filter(
    race_ethnicity == "Overall",
    sex %in% c("Male", "Female")
  ) |>
  select(
    location_id,
    sex,
    mortality_rate
  ) |>
  pivot_wider(
    names_from = sex,
    values_from = mortality_rate
  ) |>
  filter(
    !is.na(Male),
    !is.na(Female)
  ) |>
  mutate(
    sex_gap = Male - Female
  )

# Check matched county coverage
sex_gaps |>
  summarise(
    matched_counties = n(),
    median_gap = median(sex_gap),
    mean_gap = mean(sex_gap)
  ) |>
  print()

# Save matched gaps for spatial and multivariate analyses
write_csv(
  sex_gaps,
  "data/processed/county_sex_gaps.csv"
)

print(dim(county_enriched))
print(dim(county_us))

message("Socioeconomic data wrangling complete.")