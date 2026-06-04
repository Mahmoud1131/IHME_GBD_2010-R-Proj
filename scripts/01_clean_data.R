# =============================================================================
# 01_clean_data.R
# GBD 2010 Age-Specific Mortality — Data Cleaning & Validation
# =============================================================================
# Description:
#   Loads the raw IHME GBD 2010 mortality CSV, performs type coercion,
#   standardises column names, audits for missing values and duplicates,
#   and writes a clean RDS object for downstream scripts.
#
# Input:  data/IHME_GBD_2010_MORTALITY_AGE_SPECIFIC_BY_COUNTRY_1970_2010.csv
# Output: data/mortality_clean.rds
# =============================================================================

library(tidyverse)
library(janitor)
library(here)

# ── 1. Load raw data ──────────────────────────────────────────────────────────

raw_path <- here("data",
                 "IHME_GBD_2010_MORTALITY_AGE_SPECIFIC_BY_COUNTRY_1970_2010.csv")

message("Reading raw data from: ", raw_path)

raw <- read_csv(
  raw_path,
  col_types = cols(
    `Country Code`          = col_character(),
    `Country Name`          = col_character(),
    Year                    = col_integer(),
    `Age Group`             = col_character(),
    Sex                     = col_character(),
    `Number of Deaths`      = col_character(),   # comma-formatted; fix below
    `Death Rate Per 100,000` = col_character()   # comma-formatted; fix below
  ),
  show_col_types = FALSE
)

message("Raw dimensions: ", nrow(raw), " rows x ", ncol(raw), " cols")

# ── 2. Standardise column names ───────────────────────────────────────────────

df <- raw %>%
  clean_names() %>%                          # snake_case via janitor
  rename(
    country_code   = country_code,
    country_name   = country_name,
    year           = year,
    age_group      = age_group,
    sex            = sex,
    n_deaths       = number_of_deaths,
    death_rate     = death_rate_per_100_000
  )

# ── 3. Type coercion ─────────────────────────────────────────────────────────
# Numeric columns are stored as comma-formatted strings ("19,241") — strip commas

df <- df %>%
  mutate(
    n_deaths   = as.numeric(gsub(",", "", n_deaths)),
    death_rate = as.numeric(gsub(",", "", death_rate))
  )

# ── 4. Factor ordering ────────────────────────────────────────────────────────

age_levels <- c("0-6 days", "7-27 days", "28-364 days", "1-4 years")

df <- df %>%
  mutate(
    age_group = factor(age_group, levels = age_levels),
    sex       = factor(sex, levels = c("Male", "Female", "Both"))
  )

# ── 5. Missing value audit ────────────────────────────────────────────────────

message("\n── Missing value summary ──────────────────────────────────────────")
df %>%
  summarise(across(everything(), ~ sum(is.na(.)))) %>%
  pivot_longer(everything(), names_to = "column", values_to = "n_missing") %>%
  filter(n_missing > 0) %>%
  { if (nrow(.) == 0) message("  No missing values detected.") else print(.) }

# ── 6. Duplicate check ────────────────────────────────────────────────────────

key_cols <- c("country_code", "year", "age_group", "sex")
n_dupes   <- df %>% select(all_of(key_cols)) %>% duplicated() %>% sum()
message("\nDuplicate rows (by key): ", n_dupes)

if (n_dupes > 0) {
  df <- df %>% distinct(across(all_of(key_cols)), .keep_all = TRUE)
  message("  Duplicates removed. New row count: ", nrow(df))
}

# ── 7. Value range validation ─────────────────────────────────────────────────

message("\n── Numeric variable ranges ────────────────────────────────────────")
df %>%
  summarise(
    n_deaths_min  = min(n_deaths,   na.rm = TRUE),
    n_deaths_max  = max(n_deaths,   na.rm = TRUE),
    rate_min      = min(death_rate, na.rm = TRUE),
    rate_max      = max(death_rate, na.rm = TRUE),
    year_min      = min(year),
    year_max      = max(year),
    n_countries   = n_distinct(country_code)
  ) %>%
  glimpse()

# ── 8. Save clean data ────────────────────────────────────────────────────────

out_path <- here("data", "mortality_clean.rds")
saveRDS(df, out_path)
message("\nClean data saved to: ", out_path)
message("Final dimensions: ", nrow(df), " rows x ", ncol(df), " cols")
