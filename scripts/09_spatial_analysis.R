# Heart Disease Mortality: Spatial Analysis

library(tidyverse)
library(sf)

# Import the primary analytical dataset
county_us <- read_csv(
  "data/processed/county_us.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

# Import saved county boundaries
county_boundaries <- readRDS(
  "data/raw/county_boundaries_2024.rds"
)

dir.create("figures", showWarnings = FALSE)
dir.create("tables", showWarnings = FALSE)

# Select one overall mortality observation per county
county_overall <- county_us |>
  filter(
    sex == "Overall",
    race_ethnicity == "Overall"
  ) |>
  select(
    location_id,
    location,
    state,
    region,
    mortality_rate,
    median_income,
    total_population,
    poverty_rate,
    education_rate
  )

# Check for duplicate county identifiers
county_overall |>
  count(location_id) |>
  filter(n > 1) |>
  print()

# Prepare county boundaries
county_shapes <- county_boundaries |>
  select(
    location_id = GEOID,
    state_fips = STATEFP,
    geometry
  )

# Check that geographic identifiers are unique
county_shapes |>
  st_drop_geometry() |>
  count(location_id) |>
  filter(n > 1) |>
  print()

# Identify CDC counties without matching boundaries
unmatched_geography <- county_overall |>
  anti_join(
    st_drop_geometry(county_shapes),
    join_by(location_id)
  )

print(as_tibble(unmatched_geography), n = Inf)

# Join geographic boundaries with county data
county_map_data <- county_shapes |>
  left_join(
    county_overall,
    join_by(location_id),
    relationship = "one-to-one"
  )

# Restrict maps to the contiguous United States
# Use a projection appropriate for the mapped area
county_map_data <- county_map_data |>
  filter(
    !state_fips %in% c(
      "02", "15", "60", "66",
      "69", "72", "78"
    )
  ) |>
  st_transform(5070)

# Use a consistent theme across all maps
map_theme <- theme_void(base_size = 12) +
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "right"
  )

# Map 1: Heart disease mortality
# Limit displayed colors to improve geographic contrast
# Values outside the limits retain the endpoint colors
mortality_map <- ggplot(county_map_data) +
  geom_sf(
    aes(fill = mortality_rate),
    color = NA
  ) +
  scale_fill_gradient(
    low = "mistyrose",
    high = "darkred",
    limits = c(200, 600),
    oob = scales::squish,
    na.value = "gray85"
  ) +
  labs(
    title = "Heart Disease Mortality by County",
    subtitle = "Adults aged 35+, 2022-2024",
    fill = "Deaths per\n100,000",
    caption = paste(
      "Source: CDC. Age-adjusted, spatially smoothed rates.",
      "Color scale capped at 200 and 600; gray indicates unavailable data.",
      "Alaska, Hawaii and territories excluded.",
      "Connecticut has incompatible county identifiers.",
      sep = "\n"
    )
  ) +
  map_theme

# Map 2: Median household income
income_map <- ggplot(county_map_data) +
  geom_sf(
    aes(fill = median_income),
    color = NA
  ) +
  scale_fill_gradient(
    low = "honeydew",
    high = "darkgreen",
    labels = scales::label_dollar(),
    na.value = "gray85"
  ) +
  labs(
    title = "Median Household Income by County",
    subtitle = "2020-2024 American Community Survey",
    fill = "Median\nincome",
    caption = paste(
      "Source: US Census Bureau.",
      "Gray indicates unavailable or unmatched data.",
      "Alaska, Hawaii and territories excluded.",
      sep = "\n"
    )
  ) +
  map_theme

# Map 3: Poverty rates
poverty_map <- ggplot(county_map_data) +
  geom_sf(
    aes(fill = poverty_rate),
    color = NA
  ) +
  scale_fill_gradient(
    low = "cornsilk",
    high = "darkorange",
    labels = scales::label_number(suffix = "%"),
    na.value = "gray85"
  ) +
  labs(
    title = "Poverty Rates by County",
    subtitle = "Percentage below the poverty level",
    fill = "Poverty\nrate",
    caption = paste(
      "Source: 2020-2024 ACS.",
      "Gray indicates unavailable or unmatched data.",
      "Alaska, Hawaii and territories excluded.",
      sep = "\n"
    )
  ) +
  map_theme

# Import previously calculated matched mortality gaps
# This avoids recalculating gaps inside the mapping script
sex_gaps <- read_csv(
  "data/processed/county_sex_gaps.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

# Summarise male-female mortality differences
sex_gaps |>
  summarise(
    matched_counties = n(),
    minimum_gap = min(sex_gap),
    median_gap = median(sex_gap),
    mean_gap = mean(sex_gap),
    maximum_gap = max(sex_gap),
    percent_positive = mean(sex_gap > 0) * 100
  ) |>
  print()

# Join matched mortality differences with boundaries
sex_map_data <- county_map_data |>
  left_join(
    sex_gaps,
    join_by(location_id),
    relationship = "one-to-one"
  )

# Map 4: Male-female mortality differences
# A sequential scale emphasizes the magnitude of the gap
sex_gap_map <- ggplot(sex_map_data) +
  geom_sf(
    aes(fill = sex_gap),
    color = NA
  ) +
  scale_fill_gradient(
    low = "lavender",
    high = "purple4",
    na.value = "gray85"
  ) +
  labs(
    title = "Male-Female Heart Disease Mortality Differences",
    subtitle = "Male mortality rate minus female mortality rate",
    fill = "Difference per\n100,000",
    caption = paste(
      "Source: CDC. Positive values indicate higher male mortality.",
      "Gray indicates unavailable data.",
      "Alaska, Hawaii and territories excluded.",
      sep = "\n"
    )
  ) +
  map_theme

# Check geographic coverage
map_coverage <- county_map_data |>
  st_drop_geometry() |>
  summarise(
    geographic_counties = n(),
    available_mortality = sum(!is.na(mortality_rate)),
    missing_mortality = sum(is.na(mortality_rate)),
    available_income = sum(!is.na(median_income)),
    available_poverty = sum(!is.na(poverty_rate)),
    available_education = sum(!is.na(education_rate))
  )

print(map_coverage)

# Check coverage of the matched sex-gap map
sex_map_coverage <- sex_map_data |>
  st_drop_geometry() |>
  summarise(
    geographic_counties = n(),
    available_sex_gaps = sum(!is.na(sex_gap)),
    missing_sex_gaps = sum(is.na(sex_gap))
  )

print(sex_map_coverage)

# Examine Connecticut boundary identifiers
connecticut_boundaries <- county_shapes |>
  st_drop_geometry() |>
  filter(state_fips == "09")

print(as_tibble(connecticut_boundaries), n = Inf)

# Store maps in a list
spatial_plots <- list(
  mortality_map,
  income_map,
  poverty_map,
  sex_gap_map
)

spatial_paths <- c(
  "figures/mortality_map.png",
  "figures/income_map.png",
  "figures/poverty_map.png",
  "figures/sex_gap_map.png"
)

# Save all four maps using iteration
walk2(
  spatial_paths,
  spatial_plots,
  \(path, plot) ggsave(
    filename = path,
    plot = plot,
    width = 12,
    height = 8,
    dpi = 300
  )
)

# Save geographic coverage summaries
write_csv(
  map_coverage,
  "tables/map_coverage.csv"
)

write_csv(
  unmatched_geography,
  "tables/unmatched_geography.csv"
)

write_csv(
  sex_map_coverage,
  "tables/sex_map_coverage.csv"
)

# Display maps
print(mortality_map)
print(income_map)
print(poverty_map)
print(sex_gap_map)

message("Spatial analysis complete.")