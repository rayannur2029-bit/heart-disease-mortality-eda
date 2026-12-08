# Heart Disease Mortality: Original County Data Integration
# Retained to reproduce the progress memo analyses

library(tidyverse)

# Import cleaned mortality data
heart_clean <- read_csv(
  "data/processed/heart_clean.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

# Import original cleaned income data
income_clean <- read_csv(
  "data/processed/income_clean.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

# Restrict mortality data to county-level observations
heart_county <- heart_clean |>
  filter(geographic_level == "County")

# Check that each county has at most one income record
income_clean |>
  count(location_id) |>
  filter(n > 1) |>
  print()

# Join by geographic identifier.
# A county can have multiple mortality records but one income estimate.
heart_income <- heart_county |>
  left_join(
    income_clean,
    join_by(location_id),
    relationship = "many-to-one"
  )

# Verify that the join preserved the original mortality records
tibble(
  rows_before_join = nrow(heart_county),
  rows_after_join = nrow(heart_income),
  rows_added = nrow(heart_income) - nrow(heart_county)
) |>
  print()

# Examine missing income values after the join
heart_income |>
  summarise(
    total_records = n(),
    missing_income = sum(is.na(median_income)),
    percent_missing = round(
      mean(is.na(median_income)) * 100, 2
    )
  ) |>
  print()

# Identify counties without matching income records
unmatched_counties <- heart_county |>
  distinct(location_id, state, location) |>
  anti_join(
    income_clean,
    join_by(location_id)
  ) |>
  arrange(state, location)

print(unmatched_counties, n = Inf)

# Identify counties with missing income estimates
heart_income |>
  filter(is.na(median_income)) |>
  distinct(location_id, state, location) |>
  arrange(state, location) |>
  print(n = Inf)

# Examine geographic differences in income data availability
heart_income |>
  distinct(location_id, region, median_income) |>
  group_by(region) |>
  summarise(
    counties = n(),
    missing_income = sum(is.na(median_income)),
    percent_missing = round(
      mean(is.na(median_income)) * 100, 2
    ),
    .groups = "drop"
  ) |>
  print()

# Check final dataset dimensions
print(dim(heart_income))

# Save the joined dataset used in the progress memos
write_csv(
  heart_income,
  "data/processed/heart_income.csv"
)