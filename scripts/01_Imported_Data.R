# STAT 301-1 Final Project
# Rayan Nur
# Heart Disease Mortality EDA
# 01 - Import and inspect CDC data

library(tidyverse)

# Import saved CDC data for reproducibility.
# Keep geographic identifiers as characters to preserve leading zeros.
heart_data <- read_csv(
  "data/raw/heart_disease_mortality.csv",
  col_types = cols(LocationID = col_character()),
  show_col_types = FALSE
)

# Examine dataset dimensions and variable types
dim(heart_data)
glimpse(heart_data)

# Identify variables with missing observations
heart_data |>
  summarise(
    across(everything(), \(x) sum(is.na(x)))
  ) |>
  pivot_longer(
    everything(),
    names_to = "variable",
    values_to = "missing_records"
  ) |>
  arrange(desc(missing_records)) |>
  print(n = Inf)