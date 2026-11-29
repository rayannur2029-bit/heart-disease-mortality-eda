
# Heart Disease Mortality: Data Cleaning

library(tidyverse)

# Import locally stored CDC data
heart_raw <- read_csv(
  "data/raw/heart_disease_mortality.csv",
  show_col_types = FALSE
)

# Select and rename relevant variables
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

# Examine missingness across demographic groups
heart_clean |>
  group_by(geographic_level, race_ethnicity) |>
  summarise(
    total = n(),
    missing = sum(missing_rate),
    percent_missing = round(mean(missing_rate) * 100, 1),
    .groups = "drop"
  ) |>
  print(n = Inf)

# Classify states into Census regions
heart_clean <- heart_clean |>
  mutate(
    region = case_when(
      state %in% c("CT", "ME", "MA", "NH", "RI",
                   "VT", "NJ", "NY", "PA") ~ "Northeast",
      
      state %in% c("IL", "IN", "MI", "OH", "WI",
                   "IA", "KS", "MN", "MO", "NE",
                   "ND", "SD") ~ "Midwest",
      
      state %in% c("DE", "FL", "GA", "MD", "NC",
                   "SC", "VA", "DC", "WV", "AL",
                   "KY", "MS", "TN", "AR", "LA",
                   "OK", "TX") ~ "South",
      
      state %in% c("AZ", "CO", "ID", "MT", "NV",
                   "NM", "UT", "WY", "AK", "CA",
                   "HI", "OR", "WA") ~ "West",
      
      TRUE ~ "Other"
    )
  )

# Check regional classification
heart_clean |>
  count(region)

# Save cleaned heart disease data
write_csv(heart_clean, "data/processed/heart_clean.csv")