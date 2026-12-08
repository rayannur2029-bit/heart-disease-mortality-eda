# Heart Disease Mortality: Census Data Acquisition

library(tidyverse)

# Name Census variables so they are consistent with later scripts
acs_variables <- c(
  median_income = "B19013_001",
  total_population = "B01003_001",
  poverty_universe = "B17001_001",
  below_poverty = "B17001_002",
  population_25_plus = "B15003_001",
  bachelors = "B15003_022",
  masters = "B15003_023",
  professional = "B15003_024",
  doctorate = "B15003_025"
)

# Download ACS data only when a saved copy is unavailable
if (!file.exists("data/raw/acs_socioeconomic_2024.csv")) {
  
  library(tidycensus)
  
  acs_raw <- get_acs(
    geography = "county",
    variables = acs_variables,
    year = 2024,
    survey = "acs5",
    geometry = FALSE
  )
  
  write_csv(
    acs_raw,
    "data/raw/acs_socioeconomic_2024.csv"
  )
  
  acs_access_date <- as.character(Sys.Date())
  
} else {
  
  acs_raw <- read_csv(
    "data/raw/acs_socioeconomic_2024.csv",
    col_types = cols(GEOID = col_character()),
    show_col_types = FALSE
  )
  
  acs_access_date <- "2026-12-08"
  
  message("Using saved ACS data.")
}

# Download county boundaries only when needed
if (!file.exists("data/raw/county_boundaries_2024.rds")) {
  
  library(tigris)
  library(sf)
  
  county_boundaries <- counties(
    year = 2024,
    cb = TRUE,
    class = "sf"
  )
  
  saveRDS(
    county_boundaries,
    "data/raw/county_boundaries_2024.rds"
  )
  
  boundary_access_date <- as.character(Sys.Date())
  
} else {
  
  county_boundaries <- readRDS(
    "data/raw/county_boundaries_2024.rds"
  )
  
  boundary_access_date <- "2026-12-08"
  
  message("Using saved county boundaries.")
}

# Record data sources and acquisition dates
# Preserve the existing acquisition log if present
if (!file.exists("data/raw/acquisition_log.csv")) {
  
  acquisition_log <- tibble(
    source = c(
      "2020-2024 American Community Survey",
      "2024 Census Cartographic Boundary Files"
    ),
    file = c(
      "acs_socioeconomic_2024.csv",
      "county_boundaries_2024.rds"
    ),
    access_date = c(
      acs_access_date,
      boundary_access_date
    )
  )
  
  write_csv(
    acquisition_log,
    "data/raw/acquisition_log.csv"
  )
}

# Examine downloaded or cached datasets
print(dim(acs_raw))
print(dim(county_boundaries))

# Verify available ACS variables
acs_raw |>
  count(variable) |>
  print(n = Inf)

message("Census data acquisition complete.")