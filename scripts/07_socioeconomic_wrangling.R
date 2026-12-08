# Heart Disease Mortality: Exploratory Data Analysis

library(tidyverse)

# Import the consistent primary analytical dataset
county_us <- read_csv(
  "data/processed/county_us.csv",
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
  )

# Check that each county has one overall observation
county_overall |>
  count(location_id) |>
  filter(n > 1) |>
  print()

# Summarise overall mortality
mortality_summary <- county_overall |>
  summarise(
    counties = n(),
    available_rates = sum(!is.na(mortality_rate)),
    minimum = min(mortality_rate, na.rm = TRUE),
    q1 = quantile(mortality_rate, 0.25, na.rm = TRUE),
    median = median(mortality_rate, na.rm = TRUE),
    mean = mean(mortality_rate, na.rm = TRUE),
    q3 = quantile(mortality_rate, 0.75, na.rm = TRUE),
    maximum = max(mortality_rate, na.rm = TRUE)
  )

print(mortality_summary)

# Select counties with available income
county_income <- county_overall |>
  filter(!is.na(median_income))

# Create income quartiles using quantile boundaries
# Include counties regardless of mortality availability
income_breaks <- quantile(
  county_income$median_income,
  probs = 0:4 / 4
)

print(income_breaks)

county_income <- county_income |>
  mutate(
    income_group = cut(
      median_income,
      breaks = income_breaks,
      include.lowest = TRUE,
      labels = c(
        "Lowest",
        "Lower-middle",
        "Upper-middle",
        "Highest"
      )
    )
  )

# Select counties with both mortality and income available
county_analysis <- county_income |>
  filter(!is.na(mortality_rate))

print(dim(county_analysis))

# Summarise mortality by income quartile
income_mortality_summary <- county_analysis |>
  group_by(income_group) |>
  summarise(
    counties = n(),
    median_rate = median(mortality_rate),
    mean_rate = mean(mortality_rate),
    .groups = "drop"
  )

print(income_mortality_summary)

# Figure 1: Overall mortality distribution
mortality_plot <- county_overall |>
  filter(!is.na(mortality_rate)) |>
  ggplot(aes(x = mortality_rate)) +
  geom_histogram(
    bins = 30,
    fill = "steelblue",
    color = "white"
  ) +
  labs(
    title = "Distribution of County Heart Disease Mortality",
    subtitle = "50 states and District of Columbia, 2022-2024",
    x = "Age-adjusted deaths per 100,000",
    y = "Number of counties"
  ) +
  theme_minimal()

# Figure 2: Household income distribution
income_histogram <- county_income |>
  ggplot(aes(x = median_income)) +
  geom_histogram(
    bins = 30,
    fill = "seagreen",
    color = "white"
  ) +
  labs(
    title = "Distribution of County Household Income",
    subtitle = "2020-2024 American Community Survey",
    x = "Median household income ($)",
    y = "Number of counties"
  ) +
  theme_minimal()

# Figure 3: Mortality by income quartile
income_plot <- county_analysis |>
  ggplot(aes(
    x = income_group,
    y = mortality_rate
  )) +
  geom_boxplot(fill = "lightblue") +
  labs(
    title = "Heart Disease Mortality by Income Quartile",
    x = "County household income quartile",
    y = "Age-adjusted deaths per 100,000"
  ) +
  theme_minimal()

# Select counties with available male and female mortality
sex_data <- county_us |>
  filter(
    race_ethnicity == "Overall",
    sex %in% c("Male", "Female"),
    !is.na(mortality_rate)
  ) |>
  group_by(location_id) |>
  filter(n_distinct(sex) == 2) |>
  ungroup()

# Summarise mortality by sex in matched counties
sex_summary <- sex_data |>
  group_by(sex) |>
  summarise(
    counties = n_distinct(location_id),
    median_rate = median(mortality_rate),
    mean_rate = mean(mortality_rate),
    .groups = "drop"
  )

print(sex_summary)

# Figure 4: Matched mortality distributions by sex
sex_plot <- sex_data |>
  ggplot(aes(
    x = sex,
    y = mortality_rate,
    fill = sex
  )) +
  geom_boxplot() +
  scale_fill_manual(
    values = c(
      "Female" = "plum",
      "Male" = "lightblue"
    )
  ) +
  labs(
    title = "Heart Disease Mortality by Sex",
    subtitle = "Counties with available rates for both sexes",
    x = "Sex",
    y = "Age-adjusted deaths per 100,000"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

# Select counties with available Black and White mortality
race_data <- county_us |>
  filter(
    sex == "Overall",
    race_ethnicity %in% c("Black", "White"),
    !is.na(mortality_rate)
  ) |>
  group_by(location_id) |>
  filter(n_distinct(race_ethnicity) == 2) |>
  ungroup()

# Summarise matched racial mortality distributions
race_summary <- race_data |>
  group_by(race_ethnicity) |>
  summarise(
    counties = n_distinct(location_id),
    median_rate = median(mortality_rate),
    mean_rate = mean(mortality_rate),
    .groups = "drop"
  )

print(race_summary)

# Figure 5: Matched mortality distributions by race
race_plot <- race_data |>
  ggplot(aes(
    x = race_ethnicity,
    y = mortality_rate,
    fill = race_ethnicity
  )) +
  geom_boxplot() +
  scale_fill_manual(
    values = c(
      "Black" = "mediumpurple",
      "White" = "lightgray"
    )
  ) +
  labs(
    title = "Black and White Heart Disease Mortality",
    subtitle = "Counties with available rates for both groups",
    x = "Race",
    y = "Age-adjusted deaths per 100,000"
  ) +
  theme_minimal() +
  theme(legend.position = "none")

# Select available overall mortality by region
region_data <- county_overall |>
  filter(!is.na(mortality_rate))

# Summarise regional mortality
region_summary <- region_data |>
  group_by(region) |>
  summarise(
    counties = n_distinct(location_id),
    median_rate = median(mortality_rate),
    mean_rate = mean(mortality_rate),
    .groups = "drop"
  ) |>
  arrange(desc(median_rate))

print(region_summary)

# Figure 6: Mortality distributions by region
region_plot <- region_data |>
  ggplot(aes(
    x = fct_reorder(region, mortality_rate, median),
    y = mortality_rate
  )) +
  geom_boxplot(fill = "lightblue") +
  labs(
    title = "Heart Disease Mortality by Census Region",
    x = "Census region",
    y = "Age-adjusted deaths per 100,000"
  ) +
  theme_minimal()

# Save figures using iteration
exploratory_plots <- list(
  mortality_plot,
  income_histogram,
  income_plot,
  sex_plot,
  race_plot,
  region_plot
)

exploratory_paths <- c(
  "figures/mortality_plot.png",
  "figures/income_histogram.png",
  "figures/income_plot.png",
  "figures/sex_plot.png",
  "figures/race_plot.png",
  "figures/region_plot.png"
)

walk2(
  exploratory_paths,
  exploratory_plots,
  \(path, plot) ggsave(
    filename = path,
    plot = plot,
    width = 8,
    height = 5,
    dpi = 300
  )
)

# Save numerical summaries for the final report
write_csv(
  mortality_summary,
  "tables/mortality_summary.csv"
)

write_csv(
  income_mortality_summary,
  "tables/income_mortality_summary.csv"
)

write_csv(
  sex_summary,
  "tables/sex_summary.csv"
)

write_csv(
  race_summary,
  "tables/race_summary.csv"
)

write_csv(
  region_summary,
  "tables/region_summary.csv"
)

# Save consistent income quartile assignments
write_csv(
  county_income |>
    select(location_id, income_group),
  "data/processed/county_income_groups.csv"
)

# Save counties with both mortality and income available
write_csv(
  county_analysis,
  "data/processed/county_analysis.csv"
)

# Display figures
print(mortality_plot)
print(income_histogram)
print(income_plot)
print(sex_plot)
print(race_plot)
print(region_plot)

message("Exploratory data analysis complete.")