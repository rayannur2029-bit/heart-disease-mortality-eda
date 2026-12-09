
# Heart Disease Mortality: Multivariate Analysis

library(tidyverse)

# --------------------------------------------------
# 1. Import and prepare data
# --------------------------------------------------

# Import the primary analytical dataset
county_us <- read_csv(
  "data/processed/county_us.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

# Import consistent income quartile assignments
income_groups <- read_csv(
  "data/processed/county_income_groups.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

dir.create("figures", showWarnings = FALSE)
dir.create("tables", showWarnings = FALSE)

# Select overall county mortality observations
county_overall <- county_us |>
  filter(
    sex == "Overall",
    race_ethnicity == "Overall"
  ) |>
  arrange(location_id)

# Check that county identifiers are unique
county_overall |>
  count(location_id) |>
  filter(n > 1) |>
  print()

# Define the order of socioeconomic quartiles
quartile_labels <- c(
  "Lowest",
  "Lower-middle",
  "Upper-middle",
  "Highest"
)

# Reuse income quartiles from exploratory analysis
county_income <- county_overall |>
  filter(!is.na(median_income)) |>
  left_join(
    income_groups,
    join_by(location_id),
    relationship = "one-to-one"
  ) |>
  mutate(
    income_group = factor(
      income_group,
      levels = quartile_labels
    )
  )

# Check for missing income group assignments
county_income |>
  filter(is.na(income_group)) |>
  print()


# --------------------------------------------------
# 2. Reusable analysis functions
# --------------------------------------------------

# Identify groups with small sample sizes
# Used consistently across grouped summaries
sample_size_note <- function(counties) {
  case_when(
    counties < 10 ~ "Small sample: fewer than 10",
    counties < 20 ~ "Limited sample: fewer than 20",
    TRUE ~ ""
  )
}

# Create socioeconomic scatterplots by Census region
# A function avoids repeating the same plotting code
plot_socioeconomic <- function(data, variable,
                               plot_title, x_label,
                               point_color) {
  data |>
    filter(
      !is.na({{ variable }}),
      !is.na(mortality_rate)
    ) |>
    ggplot(aes(
      x = {{ variable }},
      y = mortality_rate
    )) +
    geom_point(
      color = point_color,
      alpha = 0.4
    ) +
    geom_smooth(
      method = "lm",
      se = FALSE,
      color = "darkred"
    ) +
    facet_wrap(~ region) +
    labs(
      title = plot_title,
      subtitle = "Comparisons across four Census regions",
      x = x_label,
      y = "Age-adjusted deaths per 100,000"
    ) +
    theme_minimal()
}

# Create demographic mortality gap boxplots
# Groups with fewer than 10 counties are excluded
plot_mortality_gap <- function(data, gap_variable,
                               plot_title, y_label,
                               fill_color) {
  data |>
    filter(!is.na(income_group)) |>
    group_by(region, income_group) |>
    filter(n() >= 10) |>
    ungroup() |>
    ggplot(aes(
      x = income_group,
      y = {{ gap_variable }}
    )) +
    geom_boxplot(fill = fill_color) +
    geom_hline(
      yintercept = 0,
      linetype = "dashed"
    ) +
    facet_wrap(~ region) +
    labs(
      title = plot_title,
      x = "County income quartile",
      y = y_label,
      caption = "Groups with fewer than 10 counties are excluded."
    ) +
    theme_minimal() +
    theme(
      axis.text.x = element_text(
        angle = 30,
        hjust = 1
      )
    )
}

# Summarise demographic mortality gaps consistently
summarise_mortality_gap <- function(data, gap_variable) {
  data |>
    filter(!is.na(income_group)) |>
    group_by(region, income_group) |>
    summarise(
      counties = n(),
      median_gap = median({{ gap_variable }}),
      mean_gap = mean({{ gap_variable }}),
      .groups = "drop"
    ) |>
    mutate(
      sample_note = sample_size_note(counties)
    )
}


# --------------------------------------------------
# 3. Socioeconomic conditions and mortality
# --------------------------------------------------

# Summarise income quartile boundaries
income_summary <- county_income |>
  group_by(income_group) |>
  summarise(
    counties = n(),
    minimum_income = min(median_income),
    maximum_income = max(median_income),
    .groups = "drop"
  )

print(income_summary)

# Compare income and mortality across Census regions
income_region_plot <- plot_socioeconomic(
  data = county_income,
  variable = median_income,
  plot_title = "Household Income and Heart Disease Mortality",
  x_label = "Median household income",
  point_color = "steelblue"
) +
  scale_x_continuous(
    labels = scales::label_dollar()
  )

# Summarise income and mortality by region
income_region_summary <- county_income |>
  filter(!is.na(mortality_rate)) |>
  group_by(region, income_group) |>
  summarise(
    counties = n(),
    median_mortality = median(mortality_rate),
    mean_mortality = mean(mortality_rate),
    .groups = "drop"
  ) |>
  mutate(
    sample_note = sample_size_note(counties)
  )

print(income_region_summary, n = Inf)

# Compare poverty and mortality across regions
poverty_plot <- plot_socioeconomic(
  data = county_overall,
  variable = poverty_rate,
  plot_title = "Poverty and Heart Disease Mortality",
  x_label = "Population below poverty level (%)",
  point_color = "darkorange"
)

# Compare education and mortality across regions
education_plot <- plot_socioeconomic(
  data = county_overall,
  variable = education_rate,
  plot_title = "Educational Attainment and Heart Disease Mortality",
  x_label = "Adults aged 25+ with bachelor's degree or higher (%)",
  point_color = "seagreen"
)


# --------------------------------------------------
# 4. Socioeconomic correlations
# --------------------------------------------------

# Reshape socioeconomic variables for correlation analysis
# Each variable is compared using available county observations
socioeconomic_long <- county_overall |>
  select(
    location_id,
    region,
    mortality_rate,
    median_income,
    poverty_rate,
    education_rate
  ) |>
  pivot_longer(
    cols = c(
      median_income,
      poverty_rate,
      education_rate
    ),
    names_to = "variable",
    values_to = "value"
  ) |>
  filter(
    !is.na(value),
    !is.na(mortality_rate)
  )

# Calculate Pearson correlations for each variable
correlation_summary <- socioeconomic_long |>
  group_by(variable) |>
  summarise(
    counties = n(),
    correlation = cor(value, mortality_rate),
    .groups = "drop"
  )

print(correlation_summary)

# Compare correlations within each Census region
regional_correlations <- socioeconomic_long |>
  group_by(region, variable) |>
  summarise(
    counties = n(),
    correlation = cor(value, mortality_rate),
    .groups = "drop"
  )

print(regional_correlations, n = Inf)

# Compare all three correlations using the same counties
# This checks whether differing missingness affects comparisons
complete_case_correlations <- county_overall |>
  filter(
    !is.na(median_income),
    !is.na(poverty_rate),
    !is.na(education_rate),
    !is.na(mortality_rate)
  ) |>
  pivot_longer(
    cols = c(
      median_income,
      poverty_rate,
      education_rate
    ),
    names_to = "variable",
    values_to = "value"
  ) |>
  group_by(variable) |>
  summarise(
    counties = n(),
    correlation = cor(value, mortality_rate),
    .groups = "drop"
  )

print(complete_case_correlations)


# --------------------------------------------------
# 5. Sex differences across socioeconomic conditions
# --------------------------------------------------

# Import matched male-female mortality gaps
sex_gaps <- read_csv(
  "data/processed/county_sex_gaps.csv",
  col_types = cols(location_id = col_character()),
  show_col_types = FALSE
)

# Add income and regional information
sex_analysis <- sex_gaps |>
  left_join(
    county_income |>
      select(
        location_id,
        region,
        median_income,
        income_group
      ),
    join_by(location_id),
    relationship = "one-to-one"
  )

# Compare male-female gaps across income groups
sex_income_plot <- plot_mortality_gap(
  data = sex_analysis,
  gap_variable = sex_gap,
  plot_title = "Male-Female Mortality Differences by Income",
  y_label = "Male minus female deaths per 100,000",
  fill_color = "lightblue"
)

# Summarise sex disparities by region and income
sex_gap_summary <- summarise_mortality_gap(
  data = sex_analysis,
  gap_variable = sex_gap
)

print(sex_gap_summary, n = Inf)


# --------------------------------------------------
# 6. Racial differences across socioeconomic conditions
# --------------------------------------------------

# Calculate Black-White mortality gaps in matched counties
race_gaps <- county_us |>
  filter(
    sex == "Overall",
    race_ethnicity %in% c("Black", "White")
  ) |>
  select(
    location_id,
    race_ethnicity,
    mortality_rate
  ) |>
  pivot_wider(
    names_from = race_ethnicity,
    values_from = mortality_rate
  ) |>
  filter(
    !is.na(Black),
    !is.na(White)
  ) |>
  mutate(
    race_gap = Black - White
  )

# Check that each matched county appears once
race_gaps |>
  count(location_id) |>
  filter(n > 1) |>
  print()

# Add income and regional information
race_analysis <- race_gaps |>
  left_join(
    county_income |>
      select(
        location_id,
        region,
        median_income,
        income_group
      ),
    join_by(location_id),
    relationship = "one-to-one"
  )

# Compare Black-White gaps across income groups
race_income_plot <- plot_mortality_gap(
  data = race_analysis,
  gap_variable = race_gap,
  plot_title = "Black-White Mortality Differences by Income",
  y_label = "Black minus White deaths per 100,000",
  fill_color = "plum"
)

# Summarise racial disparities by region and income
race_gap_summary <- summarise_mortality_gap(
  data = race_analysis,
  gap_variable = race_gap
)

print(race_gap_summary, n = Inf)

# Compare counties with and without matched racial mortality
# This evaluates whether available counties are representative
race_coverage <- county_overall |>
  mutate(
    matched_race_data = if_else(
      location_id %in% race_gaps$location_id,
      "Both rates available",
      "One or both rates missing"
    )
  ) |>
  group_by(matched_race_data) |>
  summarise(
    counties = n(),
    median_population = median(
      total_population, na.rm = TRUE
    ),
    median_income = median(
      median_income, na.rm = TRUE
    ),
    median_mortality = median(
      mortality_rate, na.rm = TRUE
    ),
    .groups = "drop"
  )

print(race_coverage)


# --------------------------------------------------
# 7. Combined socioeconomic disadvantage
# --------------------------------------------------

# Select counties with all three relevant variables available
county_disadvantage <- county_overall |>
  filter(
    !is.na(poverty_rate),
    !is.na(education_rate),
    !is.na(mortality_rate)
  )

# Calculate quartile boundaries from the same complete cases
poverty_breaks <- quantile(
  county_disadvantage$poverty_rate,
  probs = 0:4 / 4
)

education_breaks <- quantile(
  county_disadvantage$education_rate,
  probs = 0:4 / 4
)

print(poverty_breaks)
print(education_breaks)

# Classify counties using consistent quartile boundaries
county_disadvantage <- county_disadvantage |>
  mutate(
    poverty_group = cut(
      poverty_rate,
      breaks = poverty_breaks,
      include.lowest = TRUE,
      labels = quartile_labels
    ),
    education_group = cut(
      education_rate,
      breaks = education_breaks,
      include.lowest = TRUE,
      labels = quartile_labels
    )
  )

# Summarise poverty and education together
combined_disadvantage <- county_disadvantage |>
  group_by(poverty_group, education_group) |>
  summarise(
    counties = n(),
    median_mortality = median(mortality_rate),
    .groups = "drop"
  ) |>
  mutate(
    sample_note = sample_size_note(counties)
  )

print(combined_disadvantage, n = Inf)

# Verify that every eligible county is represented
tibble(
  eligible_counties = nrow(county_disadvantage),
  grouped_counties = sum(combined_disadvantage$counties),
  difference = nrow(county_disadvantage) -
    sum(combined_disadvantage$counties)
) |>
  print()

# Examine counties with both high poverty and high education
high_poverty_education <- county_disadvantage |>
  filter(
    poverty_group == "Highest",
    education_group == "Highest"
  ) |>
  select(
    location_id,
    location,
    state,
    poverty_rate,
    education_rate,
    mortality_rate,
    total_population
  ) |>
  arrange(desc(education_rate))

print(high_poverty_education, n = 25)

# Verify that the detailed county list matches the heatmap
tibble(
  listed_counties = nrow(high_poverty_education),
  heatmap_counties = sum(
    combined_disadvantage$counties[
      combined_disadvantage$poverty_group == "Highest" &
        combined_disadvantage$education_group == "Highest"
    ]
  )
) |>
  print()

# Visualize poverty and education together
# Small groups are labeled without displaying their median
disadvantage_plot <- combined_disadvantage |>
  mutate(
    displayed_mortality = if_else(
      counties >= 10,
      median_mortality,
      NA_real_
    ),
    cell_label = if_else(
      counties >= 10,
      paste0(
        round(median_mortality),
        "\nn = ", counties
      ),
      paste0(
        "Small sample",
        "\nn = ", counties
      )
    )
  ) |>
  ggplot(aes(
    x = education_group,
    y = poverty_group,
    fill = displayed_mortality
  )) +
  geom_tile(color = "white") +
  geom_text(
    aes(label = cell_label),
    size = 3.5
  ) +
  scale_fill_gradient(
    low = "lightyellow",
    high = "indianred",
    na.value = "gray85"
  ) +
  labs(
    title = "Poverty, Education and Heart Disease Mortality",
    subtitle = "Median mortality within socioeconomic quartiles",
    x = "Educational attainment quartile",
    y = "Poverty rate quartile",
    fill = "Deaths per\n100,000",
    caption = paste(
      "Each county contributes equally.",
      "Medians are not displayed for groups with fewer than 10 counties."
    )
  ) +
  theme_minimal() +
  theme(
    axis.text.x = element_text(
      angle = 25,
      hjust = 1
    )
  )


# --------------------------------------------------
# 8. Save multivariate visualizations
# --------------------------------------------------

# Store all multivariate figures in a list
analysis_plots <- list(
  income_region_plot,
  poverty_plot,
  education_plot,
  sex_income_plot,
  race_income_plot,
  disadvantage_plot
)

analysis_paths <- c(
  "figures/income_by_region.png",
  "figures/poverty_mortality.png",
  "figures/education_mortality.png",
  "figures/sex_gap_income.png",
  "figures/race_gap_income.png",
  "figures/combined_disadvantage.png"
)

# Save figures using iteration
walk2(
  analysis_paths,
  analysis_plots,
  \(path, plot) ggsave(
    filename = path,
    plot = plot,
    width = 11,
    height = 7,
    dpi = 300
  )
)


# --------------------------------------------------
# 9. Save statistical summary tables
# --------------------------------------------------

# Store summary tables in a named list
analysis_tables <- list(
  income_quartiles = income_summary,
  income_region_summary = income_region_summary,
  correlation_summary = correlation_summary,
  regional_correlations = regional_correlations,
  complete_case_correlations = complete_case_correlations,
  sex_gap_summary = sex_gap_summary,
  race_gap_summary = race_gap_summary,
  race_coverage = race_coverage,
  combined_disadvantage = combined_disadvantage,
  high_poverty_education = high_poverty_education
)

# Save each table using its corresponding name
# This avoids repeating separate write_csv() calls
iwalk(
  analysis_tables,
  \(table, name) write_csv(
    table,
    file.path("tables", paste0(name, ".csv"))
  )
)


# --------------------------------------------------
# 10. Save processed analytical datasets
# --------------------------------------------------

# Save matched racial mortality gaps
write_csv(
  race_gaps,
  "data/processed/county_race_gaps.csv"
)

# Save consistent poverty and education classifications
write_csv(
  county_disadvantage,
  "data/processed/county_disadvantage.csv"
)


# --------------------------------------------------
# 11. Display final visualizations
# --------------------------------------------------

print(income_region_plot)
print(poverty_plot)
print(education_plot)
print(sex_income_plot)
print(race_income_plot)
print(disadvantage_plot)

message("Multivariate analysis complete.")
