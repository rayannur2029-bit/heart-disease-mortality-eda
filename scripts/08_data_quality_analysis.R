# Heart Disease Mortality: Data Quality Analysis

library(tidyverse)

# Import the primary analytical dataset
county_us <- read_csv(
  "data/processed/county_us.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

dir.create("tables", showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)

# Summarise overall mortality data availability
quality_summary <- county_us |>
  summarise(
    total_records = n(),
    unique_counties = n_distinct(location_id),
    missing_mortality = sum(is.na(mortality_rate)),
    percent_missing = mean(is.na(mortality_rate)) * 100
  )

print(quality_summary)

# Missing mortality by race and ethnicity
missing_by_race <- county_us |>
  group_by(race_ethnicity) |>
  summarise(
    total_records = n(),
    missing_records = sum(is.na(mortality_rate)),
    percent_missing = mean(is.na(mortality_rate)) * 100,
    .groups = "drop"
  ) |>
  arrange(desc(percent_missing))

print(missing_by_race)

# Missing mortality by sex
missing_by_sex <- county_us |>
  group_by(sex) |>
  summarise(
    total_records = n(),
    missing_records = sum(is.na(mortality_rate)),
    percent_missing = mean(is.na(mortality_rate)) * 100,
    .groups = "drop"
  )

print(missing_by_sex)

# Missing mortality by region and race
missing_by_region_race <- county_us |>
  group_by(region, race_ethnicity) |>
  summarise(
    total_records = n(),
    percent_missing = mean(is.na(mortality_rate)) * 100,
    .groups = "drop"
  )

print(missing_by_region_race, n = Inf)

# Select one population estimate per county
county_population <- county_us |>
  distinct(location_id, total_population) |>
  filter(!is.na(total_population))

# Check county identifiers
county_population |>
  count(location_id) |>
  filter(n > 1) |>
  print()

# Calculate population quartile boundaries
population_breaks <- quantile(
  county_population$total_population,
  probs = 0:4 / 4
)

print(population_breaks)

# Classify counties using population quartiles
county_population <- county_population |>
  mutate(
    population_group = cut(
      total_population,
      breaks = population_breaks,
      include.lowest = TRUE,
      labels = c(
        "Q1: Smallest",
        "Q2",
        "Q3",
        "Q4: Largest"
      )
    )
  )

# Examine population group boundaries
population_summary <- county_population |>
  group_by(population_group) |>
  summarise(
    counties = n(),
    minimum_population = min(total_population),
    maximum_population = max(total_population),
    .groups = "drop"
  )

print(population_summary)

# Join population classifications to mortality records
missing_population_data <- county_us |>
  left_join(
    county_population |>
      select(location_id, population_group),
    join_by(location_id),
    relationship = "many-to-one"
  )

# Examine missingness by population and race
missing_by_population <- missing_population_data |>
  filter(!is.na(population_group)) |>
  group_by(population_group, race_ethnicity) |>
  summarise(
    total_records = n(),
    percent_missing = mean(is.na(mortality_rate)) * 100,
    .groups = "drop"
  )

print(missing_by_population, n = Inf)

# Check missing socioeconomic information
socioeconomic_missing <- county_us |>
  distinct(
    location_id,
    median_income,
    total_population,
    poverty_rate,
    education_rate
  ) |>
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
  )

print(socioeconomic_missing)

# Figure 1: Missing mortality by race
missing_race_plot <- ggplot(
  missing_by_race,
  aes(
    x = fct_reorder(
      race_ethnicity,
      percent_missing
    ),
    y = percent_missing
  )
) +
  geom_col(fill = "steelblue") +
  geom_text(
    aes(
      label = paste0(
        round(percent_missing, 1), "%"
      )
    ),
    hjust = -0.1,
    size = 3.5
  ) +
  coord_flip() +
  scale_y_continuous(
    limits = c(0, 110)
  ) +
  labs(
    title = "Mortality Data Availability by Race and Ethnicity",
    subtitle = "County demographic records, 2022-2024",
    x = NULL,
    y = "Missing mortality records (%)",
    caption = "Source: CDC Heart Disease Mortality Data"
  ) +
  theme_minimal(base_size = 12)

# Figure 2: Geographic missingness heatmap
missing_region_plot <- ggplot(
  missing_by_region_race,
  aes(
    x = region,
    y = race_ethnicity,
    fill = percent_missing
  )
) +
  geom_tile(color = "white") +
  geom_text(
    aes(
      label = paste0(
        round(percent_missing), "%"
      )
    ),
    size = 3
  ) +
  scale_fill_gradient(
    low = "lightyellow",
    high = "indianred",
    limits = c(0, 100)
  ) +
  labs(
    title = "Missing Mortality Data Across Census Regions",
    subtitle = "Percentage missing within each demographic group",
    x = NULL,
    y = NULL,
    fill = "Missing (%)",
    caption = "Source: CDC Heart Disease Mortality Data"
  ) +
  theme_minimal(base_size = 12)

# Figure 3: Population and missingness heatmap
missing_population_plot <- ggplot(
  missing_by_population,
  aes(
    x = population_group,
    y = race_ethnicity,
    fill = percent_missing
  )
) +
  geom_tile(color = "white") +
  geom_text(
    aes(
      label = paste0(
        round(percent_missing), "%"
      )
    ),
    size = 3
  ) +
  scale_fill_gradient(
    low = "lightyellow",
    high = "indianred",
    limits = c(0, 100)
  ) +
  labs(
    title = "Mortality Data Availability by County Population",
    subtitle = "Population quartiles from smallest to largest",
    x = "County population quartile",
    y = NULL,
    fill = "Missing (%)",
    caption = "Sources: CDC and 2020-2024 ACS"
  ) +
  theme_minimal(base_size = 12)

# Save figures using iteration
quality_plots <- list(
  missing_race_plot,
  missing_region_plot,
  missing_population_plot
)

quality_paths <- c(
  "figures/missing_by_race.png",
  "figures/missing_by_region.png",
  "figures/missing_by_population.png"
)

walk2(
  quality_paths,
  quality_plots,
  \(path, plot) ggsave(
    filename = path,
    plot = plot,
    width = 11,
    height = 6,
    dpi = 300
  )
)

# Save summary tables
write_csv(
  quality_summary,
  "tables/quality_summary.csv"
)

write_csv(
  missing_by_race,
  "tables/missing_by_race.csv"
)

write_csv(
  missing_by_sex,
  "tables/missing_by_sex.csv"
)

write_csv(
  missing_by_region_race,
  "tables/missing_by_region_race.csv"
)

write_csv(
  missing_by_population,
  "tables/missing_by_population.csv"
)

write_csv(
  population_summary,
  "tables/population_summary.csv"
)

write_csv(
  socioeconomic_missing,
  "tables/socioeconomic_missing.csv"
)

# Display figures
print(missing_race_plot)
print(missing_region_plot)
print(missing_population_plot)

message("Data quality analysis complete.")
