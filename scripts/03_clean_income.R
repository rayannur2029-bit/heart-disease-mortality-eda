library(tidyverse)

# Import income data
income_raw <- read_csv("data/raw/median_income.csv")

# Clean income data
income_clean <- income_raw |>
  filter(str_detect(GEO_ID, "^0500000US")) |>
  transmute(
    location_id = str_sub(GEO_ID, -5),
    county = NAME,
    median_income = as.numeric(B19013_001E)
  )

# Check cleaned data
head(income_clean)
dim(income_clean)
sum(is.na(income_clean$median_income))


# Save cleaned income data
write_csv(income_clean, "data/processed/income_clean.csv")