# =============================================================================
# 02_analysis.R
# GBD 2010 Age-Specific Mortality — Descriptive Statistics & Trend Analysis
# =============================================================================
# Description:
#   Produces summary statistics tables, decadal trend analysis, sex-ratio
#   comparisons, and country rankings. All outputs written to output/tables/.
#
# Input:  data/mortality_clean.rds
# Output: output/tables/*.csv
# =============================================================================

library(tidyverse)
library(here)

# ── 0. Load clean data ────────────────────────────────────────────────────────

df <- readRDS(here("data", "mortality_clean.rds"))
dir.create(here("output", "tables"), recursive = TRUE, showWarnings = FALSE)

# Restrict to combined sex for most population-level summaries
df_both <- df %>% filter(sex == "Both")
df_sex  <- df %>% filter(sex != "Both")   # Male / Female only

# ── 1. Descriptive statistics by age group ────────────────────────────────────

summary_by_age <- df_both %>%
  group_by(age_group) %>%
  summarise(
    n_obs          = n(),
    mean_rate      = round(mean(death_rate, na.rm = TRUE), 2),
    median_rate    = round(median(death_rate, na.rm = TRUE), 2),
    sd_rate        = round(sd(death_rate, na.rm = TRUE), 2),
    min_rate       = round(min(death_rate, na.rm = TRUE), 2),
    max_rate       = round(max(death_rate, na.rm = TRUE), 2),
    total_deaths   = sum(n_deaths, na.rm = TRUE),
    .groups = "drop"
  )

write_csv(summary_by_age, here("output", "tables", "summary_by_age_group.csv"))
message("Saved: summary_by_age_group.csv")
print(summary_by_age)

# ── 2. Descriptive statistics overall (all-age combined = Both sex) ───────────

summary_stats <- df_both %>%
  summarise(
    total_obs       = n(),
    total_deaths    = sum(n_deaths, na.rm = TRUE),
    mean_rate       = round(mean(death_rate, na.rm = TRUE), 2),
    median_rate     = round(median(death_rate, na.rm = TRUE), 2),
    sd_rate         = round(sd(death_rate, na.rm = TRUE), 2),
    n_countries     = n_distinct(country_code),
    year_range      = paste(min(year), max(year), sep = "–")
  )

write_csv(summary_stats, here("output", "tables", "summary_stats.csv"))
message("Saved: summary_stats.csv")
print(summary_stats)

# ── 3. Decadal trends in global mean death rate ───────────────────────────────

decadal_trends <- df_both %>%
  mutate(decade = paste0(floor(year / 10) * 10, "s")) %>%
  group_by(decade, age_group) %>%
  summarise(
    mean_rate    = round(mean(death_rate, na.rm = TRUE), 2),
    median_rate  = round(median(death_rate, na.rm = TRUE), 2),
    n_obs        = n(),
    .groups = "drop"
  ) %>%
  arrange(decade, age_group)

write_csv(decadal_trends, here("output", "tables", "decadal_trends.csv"))
message("Saved: decadal_trends.csv")
print(decadal_trends)

# ── 4. Annual global mean death rate (for trend plots) ───────────────────────

annual_global <- df_both %>%
  group_by(year, age_group) %>%
  summarise(
    mean_rate   = round(mean(death_rate, na.rm = TRUE), 2),
    total_deaths = sum(n_deaths, na.rm = TRUE),
    .groups = "drop"
  )

write_csv(annual_global, here("output", "tables", "annual_global_trends.csv"))
message("Saved: annual_global_trends.csv")

# ── 5. Sex-ratio analysis (Male rate / Female rate) ───────────────────────────

sex_ratio <- df_sex %>%
  select(country_code, country_name, year, age_group, sex, death_rate) %>%
  pivot_wider(names_from = sex, values_from = death_rate) %>%
  mutate(
    sex_ratio = round(Male / Female, 3),
    sex_ratio_label = case_when(
      sex_ratio > 1.1 ~ "Male excess",
      sex_ratio < 0.9 ~ "Female excess",
      TRUE            ~ "Approximate parity"
    )
  )

write_csv(sex_ratio, here("output", "tables", "sex_ratio_by_country_year.csv"))
message("Saved: sex_ratio_by_country_year.csv")

sex_ratio_summary <- sex_ratio %>%
  group_by(age_group) %>%
  summarise(
    mean_ratio   = round(mean(sex_ratio, na.rm = TRUE), 3),
    median_ratio = round(median(sex_ratio, na.rm = TRUE), 3),
    sd_ratio     = round(sd(sex_ratio, na.rm = TRUE), 3),
    pct_male_excess = round(mean(sex_ratio > 1.1, na.rm = TRUE) * 100, 1),
    .groups = "drop"
  )

write_csv(sex_ratio_summary, here("output", "tables", "sex_ratio_summary.csv"))
message("Saved: sex_ratio_summary.csv")
print(sex_ratio_summary)

# ── 6. Top & bottom 10 countries by death rate in 2010 ───────────────────────

top_bottom_2010 <- df_both %>%
  filter(year == 2010) %>%
  group_by(country_code, country_name) %>%
  summarise(
    mean_rate    = round(mean(death_rate, na.rm = TRUE), 2),
    total_deaths = sum(n_deaths, na.rm = TRUE),
    .groups = "drop"
  ) %>%
  arrange(desc(mean_rate))

top10    <- head(top_bottom_2010, 10) %>% mutate(rank = row_number(), group = "Highest")
bottom10 <- tail(top_bottom_2010, 10) %>% mutate(rank = row_number(), group = "Lowest")
top_countries_2010 <- bind_rows(top10, bottom10)

write_csv(top_countries_2010, here("output", "tables", "top_countries_2010.csv"))
message("Saved: top_countries_2010.csv")
print(top_countries_2010)

# ── 7. Country-level longitudinal change 1970 → 2010 ────────────────────────

rate_change <- df_both %>%
  filter(year %in% c(1970, 2010)) %>%
  group_by(country_code, country_name, year) %>%
  summarise(mean_rate = round(mean(death_rate, na.rm = TRUE), 2), .groups = "drop") %>%
  pivot_wider(names_from = year, values_from = mean_rate,
              names_prefix = "rate_") %>%
  mutate(
    absolute_change = round(rate_2010 - rate_1970, 2),
    pct_change      = round((rate_2010 - rate_1970) / rate_1970 * 100, 1)
  ) %>%
  arrange(pct_change)

write_csv(rate_change, here("output", "tables", "country_rate_change_1970_2010.csv"))
message("Saved: country_rate_change_1970_2010.csv")

message("\n✔  All analysis tables written to output/tables/")
