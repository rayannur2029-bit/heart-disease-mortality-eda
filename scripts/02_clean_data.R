# Heart Disease Mortality: Data Cleaning

library(tidyverse)

# Import the original CDC dataset
heart_raw <- read_csv(
  "data/raw/heart_disease_mortality.csv",
  col_types = cols(LocationID = col_character()),
  show_col_types = FALSE
)

# Select and rename variables relevant to the analysis
heart_clean <- heart_raw |>
  select(
    year = Year,
    state = LocationAbbr,
    location = LocationDesc,
    geographic_level = GeographicLevel,
    location_id = LocationID,
    mortality_rate = Data_Value,
    rate_type = Data_Value_Type,
    sex = Stratification1,
    race_ethnicity = Stratification2,
    footnote = Data_Value_Footnote,
    latitude = Y_lat,
    longitude = X_lon
  ) |>
  mutate(
    missing_rate = is.na(mortality_rate)
  )

# Classify states into the four Census regions.
# Territories and other geographic units are retained as Other.
heart_clean <- heart_clean |>
  mutate(
    region = case_when(
      state %in% c(
        "CT", "ME", "MA", "NH", "RI",
        "VT", "NJ", "NY", "PA"
      ) ~ "Northeast",
      
      state %in% c(
        "IL", "IN", "MI", "OH", "WI",
        "IA", "KS", "MN", "MO", "NE",
        "ND", "SD"
      ) ~ "Midwest",
      
      state %in% c(
        "DE", "FL", "GA", "MD", "NC",
        "SC", "VA", "DC", "WV", "AL",
        "KY", "MS", "TN", "AR", "LA",
        "OK", "TX"
      ) ~ "South",
      
      state %in% c(
        "AZ", "CO", "ID", "MT", "NV",
        "NM", "UT", "WY", "AK", "CA",
        "HI", "OR", "WA"
      ) ~ "West",
      
      TRUE ~ "Other"
    )
  )

# Examine missingness across geographic and demographic groups
heart_clean |>
  group_by(geographic_level, race_ethnicity) |>
  summarise(
    total = n(),
    missing = sum(missing_rate),
    percent_missing = round(
      mean(missing_rate) * 100, 1
    ),
    .groups = "drop"
  ) |>
  print(n = Inf)

# Check regional classification
heart_clean |>
  count(region) |>
  print()

# Check which states and territories are classified as Other
heart_clean |>
  filter(region == "Other") |>
  count(state, geographic_level) |>
  print(n = Inf)

# Check whether county records have duplicate keys
duplicate_records <- heart_clean |>
  filter(geographic_level == "County") |>
  count(
    location_id,
    year,
    sex,
    race_ethnicity,
    rate_type
  ) |>
  filter(n > 1)

print(duplicate_records)

# Verify county identifiers retain their expected length
heart_clean |>
  filter(geographic_level == "County") |>
  count(
    identifier_length = str_length(location_id)
  ) |>
  print()

# Check cleaned dataset dimensions
print(dim(heart_clean))

# Save cleaned data for subsequent scripts
write_csv(
  heart_clean,
  "data/processed/heart_clean.csv"
)