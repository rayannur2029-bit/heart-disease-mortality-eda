library(tidyverse)

# Join county mortality and income data
heart_income <- heart_clean |>
  filter(geographic_level == "County") |>
  left_join(income_clean,
            by = "location_id",
            relationship = "many-to-one")

# Check the joined dataset
dim(heart_income)

head(heart_income)

# Check missing income values after joining
heart_income |>
  summarise(
    total = n(),
    missing_income = sum(is.na(median_income)),
    percent_missing = mean(is.na(median_income)) * 100
  )

# Identify counties with missing income data
heart_income |>
  filter(is.na(median_income)) |>
  distinct(location_id, state, location) |>
  arrange(state)


# Identify counties without matching income records
heart_clean |>
  filter(geographic_level == "County") |>
  distinct(location_id, state, location) |>
  anti_join(income_clean, by = "location_id")


# Save joined heart disease and income data
write_csv(heart_income, "data/processed/heart_income.csv")
