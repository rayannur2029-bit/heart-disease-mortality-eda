library(tidyverse)

# Import processed datasets
heart_clean <- read_csv(
  "data/processed/heart_clean.csv",
  col_types = cols(location_id = col_character())
)

heart_income <- read_csv(
  "data/processed/heart_income.csv",
  col_types = cols(location_id = col_character())
)

# Select overall county mortality rates
county_analysis <- heart_income |>
  filter(
    geographic_level == "County",
    sex == "Overall",
    race_ethnicity == "Overall",
    !is.na(mortality_rate),
    !is.na(median_income)
  )

# Check analysis dataset
print(dim(county_analysis))

print(summary(county_analysis$mortality_rate))

print(summary(county_analysis$median_income))

# Check for duplicate counties
county_analysis |>
  count(location_id) |>
  filter(n > 1) |>
  print()

# Visualize relationship between income and mortality
county_analysis |>
  ggplot(aes(x = median_income, y = mortality_rate)) +
  geom_point(alpha = 0.3) +
  geom_smooth(method = "lm", se = FALSE) +
  labs(
    title = "Household Income and Heart Disease Mortality",
    x = "Median Household Income ($)",
    y = "Deaths per 100,000 Population"
  ) +
  theme_minimal()

# Compare mortality rates across income groups
county_analysis |>
  mutate(income_group = ntile(median_income, 4)) |>
  group_by(income_group) |>
  summarize(
    counties = n(),
    median_rate = median(mortality_rate)
  ) |>
  print()

# Visualize mortality distributions across income groups
income_plot <- county_analysis |>
  mutate(income_group = ntile(median_income, 4)) |>
  ggplot(aes(x = factor(income_group),
             y = mortality_rate)) +
  geom_boxplot() +
  labs(
    title = "Heart Disease Mortality by Income Group",
    x = "Income Group (1 = Lowest, 4 = Highest)",
    y = "Deaths per 100,000 Population"
  ) +
  theme_minimal()

print(income_plot)

# Compare mortality rates by sex
heart_clean |>
  filter(
    geographic_level == "County",
    race_ethnicity == "Overall",
    sex != "Overall",
    !is.na(mortality_rate)
  ) |>
  group_by(sex) |>
  summarize(
    counties = n_distinct(location_id),
    median_rate = median(mortality_rate),
    mean_rate = mean(mortality_rate)
  ) |>
  print()

# Visualize mortality differences by sex
sex_plot <- heart_clean |>
  filter(
    geographic_level == "County",
    race_ethnicity == "Overall",
    sex != "Overall",
    !is.na(mortality_rate)
  ) |>
  ggplot(aes(x = sex, y = mortality_rate)) +
  geom_boxplot() +
  labs(
    title = "Heart Disease Mortality by Sex",
    x = "Sex",
    y = "Deaths per 100,000 Population"
  ) +
  theme_minimal()

print(sex_plot)

# Compare mortality rates by race and ethnicity
heart_clean |>
  filter(
    geographic_level == "County",
    sex == "Overall",
    race_ethnicity != "Overall",
    !is.na(mortality_rate)
  ) |>
  group_by(race_ethnicity) |>
  summarize(
    counties = n_distinct(location_id),
    median_rate = median(mortality_rate),
    mean_rate = mean(mortality_rate)
  ) |>
  arrange(desc(counties)) |>
  print()

# Compare Black and White mortality rates
# in counties with data for both groups
race_plot <- heart_clean |>
  filter(
    geographic_level == "County",
    sex == "Overall",
    race_ethnicity %in% c("Black", "White"),
    !is.na(mortality_rate)
  ) |>
  group_by(location_id) |>
  filter(n_distinct(race_ethnicity) == 2) |>
  ungroup() |>
  ggplot(aes(x = race_ethnicity, y = mortality_rate)) +
  geom_boxplot() +
  labs(
    title = "Heart Disease Mortality by Race",
    x = "Race",
    y = "Deaths per 100,000 Population"
  ) +
  theme_minimal()

print(race_plot)

# Summarize mortality rates in matching counties
heart_clean |>
  filter(
    geographic_level == "County",
    sex == "Overall",
    race_ethnicity %in% c("Black", "White"),
    !is.na(mortality_rate)
  ) |>
  group_by(location_id) |>
  filter(n_distinct(race_ethnicity) == 2) |>
  ungroup() |>
  group_by(race_ethnicity) |>
  summarize(
    counties = n_distinct(location_id),
    median_rate = median(mortality_rate),
    mean_rate = mean(mortality_rate)
  ) |>
  print()

# Compare mortality rates across regions
heart_clean |>
  filter(
    geographic_level == "County",
    sex == "Overall",
    race_ethnicity == "Overall",
    region != "Other",
    !is.na(mortality_rate)
  ) |>
  group_by(region) |>
  summarize(
    counties = n_distinct(location_id),
    median_rate = median(mortality_rate),
    mean_rate = mean(mortality_rate)
  ) |>
  arrange(desc(median_rate)) |>
  print()

# Visualize mortality differences by region
region_plot <- heart_clean |>
  filter(
    geographic_level == "County",
    sex == "Overall",
    race_ethnicity == "Overall",
    region != "Other",
    !is.na(mortality_rate)
  ) |>
  ggplot(aes(x = region, y = mortality_rate)) +
  geom_boxplot() +
  labs(
    title = "Heart Disease Mortality by Region",
    x = "Region",
    y = "Deaths per 100,000 Population"
  ) +
  theme_minimal()

print(region_plot)

# Save visualizations
ggsave("figures/income_plot.png", plot = income_plot,
       width = 8, height = 5)

ggsave("figures/sex_plot.png", plot = sex_plot,
       width = 8, height = 5)

ggsave("figures/race_plot.png", plot = race_plot,
       width = 8, height = 5)

ggsave("figures/region_plot.png", plot = region_plot,
       width = 8, height = 5)



# Examine the distribution of county mortality rates
mortality_plot <- heart_clean |>
  filter(
    geographic_level == "County",
    sex == "Overall",
    race_ethnicity == "Overall",
    !is.na(mortality_rate)
  ) |>
  ggplot(aes(x = mortality_rate)) +
  geom_histogram(
    bins = 30,
    fill = "lightblue",
    color = "white"
  ) +
  labs(
    title = "Distribution of County Heart Disease Mortality",
    x = "Deaths per 100,000 Population",
    y = "Number of Counties"
  ) +
  theme_minimal()

print(mortality_plot)

ggsave("figures/mortality_plot.png",
       plot = mortality_plot,
       width = 8, height = 5)


# Investigate counties classified as Other
heart_clean |>
  filter(
    geographic_level == "County",
    sex == "Overall",
    race_ethnicity == "Overall",
    region == "Other"
  ) |>
  group_by(state) |>
  summarize(
    counties = n_distinct(location_id)
  ) |>
  print()


# Save the prepared county-level analytical dataset
write_csv(
  county_analysis,
  "data/processed/county_analysis.csv"
)

# Visualize household income distribution
income_histogram <- county_analysis |>
  ggplot(aes(x = median_income)) +
  geom_histogram(
    bins = 30,
    fill = "lightblue",
    color = "white"
  ) +
  labs(
    x = "Median Household Income ($)",
    y = "Number of Counties"
  ) +
  theme_minimal()

ggsave(
  "figures/income_histogram.png",
  plot = income_histogram,
  width = 8,
  height = 5
)