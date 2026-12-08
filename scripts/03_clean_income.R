# Heart Disease Mortality: Original Income Data Cleaning
# Retained to reproduce the progress memo analyses

library(tidyverse)

# Import the original ACS income dataset used in Memo 2
income_raw <- read_csv(
  "data/raw/median_income.csv",
  col_types = cols(
    GEO_ID = col_character(),
    B19013_001E = col_character()
  ),
  show_col_types = FALSE
)

# Select county records and create compatible geographic identifiers
income_clean <- income_raw |>
  filter(
    str_detect(GEO_ID, "^0500000US")
  ) |>
  transmute(
    location_id = str_sub(GEO_ID, -5),
    county = NAME,
    median_income = as.numeric(na_if(B19013_001E, "-"))
  ) |>
  mutate(
    median_income = if_else(
      median_income < 0,
      NA_real_,
      median_income
    )
  )

# Check dataset dimensions
print(dim(income_clean))

# Examine income data availability
income_clean |>
  summarise(
    total_counties = n(),
    unique_counties = n_distinct(location_id),
    missing_income = sum(is.na(median_income)),
    percent_missing = round(
      mean(is.na(median_income)) * 100, 2
    )
  ) |>
  print()

# Check whether geographic identifiers are unique
income_clean |>
  count(location_id) |>
  filter(n > 1) |>
  print()

# Examine the distribution of household income
income_clean |>
  summarise(
    minimum = min(median_income, na.rm = TRUE),
    median = median(median_income, na.rm = TRUE),
    mean = mean(median_income, na.rm = TRUE),
    maximum = max(median_income, na.rm = TRUE)
  ) |>
  print()

# Save original cleaned income data
write_csv(
  income_clean,
  "data/processed/income_clean.csv"
)