# =============================================================================
# 03_visualization.R
# GBD 2010 Age-Specific Mortality — Publication-Ready Figures
# =============================================================================
# Description:
#   Generates five publication-quality ggplot2 figures saved to output/figures/.
#
# Input:  data/mortality_clean.rds  |  output/tables/*.csv
# Output: output/figures/*.png
# =============================================================================

library(tidyverse)
library(scales)
library(ggthemes)
library(here)

dir.create(here("output", "figures"), recursive = TRUE, showWarnings = FALSE)

# ── Shared theme ──────────────────────────────────────────────────────────────

theme_gbd <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      plot.title       = element_text(face = "bold", size = base_size + 2,
                                      margin = margin(b = 6)),
      plot.subtitle    = element_text(colour = "grey40", size = base_size - 1,
                                      margin = margin(b = 10)),
      plot.caption     = element_text(colour = "grey55", size = 8,
                                      hjust = 0, margin = margin(t = 8)),
      axis.title       = element_text(size = base_size - 1, colour = "grey30"),
      axis.text        = element_text(size = base_size - 2),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(colour = "grey92"),
      legend.title     = element_text(size = base_size - 1, face = "bold"),
      legend.text      = element_text(size = base_size - 2),
      strip.text       = element_text(face = "bold", size = base_size - 1)
    )
}

AGE_PALETTE <- c(
  "0-6 days"    = "#D62728",
  "7-27 days"   = "#FF7F0E",
  "28-364 days" = "#1F77B4",
  "1-4 years"   = "#2CA02C"
)

CAPTION_SRC <- "Source: IHME Global Burden of Disease Study 2010 | Analysis: my-project"

# ── Load data ─────────────────────────────────────────────────────────────────

df       <- readRDS(here("data", "mortality_clean.rds"))
df_both  <- df %>% filter(sex == "Both")
df_sex   <- df %>% filter(sex != "Both")

# ── Figure 1: Global death-rate trend 1970–2010 by age group ─────────────────

annual_global <- read_csv(here("output", "tables", "annual_global_trends.csv"),
                          show_col_types = FALSE) %>%
  mutate(age_group = factor(age_group,
                            levels = c("0-6 days","7-27 days","28-364 days","1-4 years")))

p1 <- ggplot(annual_global, aes(x = year, y = mean_rate, colour = age_group)) +
  geom_line(linewidth = 1.1, alpha = 0.9) +
  geom_point(size = 1.8, alpha = 0.7) +
  scale_colour_manual(values = AGE_PALETTE, name = "Age Group") +
  scale_x_continuous(breaks = seq(1970, 2010, 5)) +
  scale_y_continuous(labels = comma) +
  labs(
    title    = "Global Mean Mortality Rate by Age Group, 1970–2010",
    subtitle = "Average death rate per 100,000 population across all countries",
    x        = "Year",
    y        = "Death Rate per 100,000",
    caption  = CAPTION_SRC
  ) +
  theme_gbd()

ggsave(here("output", "figures", "fig1_trend_by_age_group.png"),
       p1, width = 10, height = 6, dpi = 300, bg = "white")
message("Saved: fig1_trend_by_age_group.png")

# ── Figure 2: Decadal mean death rates — faceted bar chart ───────────────────

decadal <- read_csv(here("output", "tables", "decadal_trends.csv"),
                    show_col_types = FALSE) %>%
  mutate(age_group = factor(age_group,
                            levels = c("0-6 days","7-27 days","28-364 days","1-4 years")))

p2 <- ggplot(decadal, aes(x = decade, y = mean_rate, fill = age_group)) +
  geom_col(position = "dodge", width = 0.75, alpha = 0.9) +
  geom_errorbar(
    aes(ymin = mean_rate - 0, ymax = mean_rate),
    position = position_dodge(0.75), width = 0, linewidth = 0
  ) +
  scale_fill_manual(values = AGE_PALETTE, name = "Age Group") +
  scale_y_continuous(labels = comma) +
  labs(
    title    = "Decadal Mean Death Rates by Age Group",
    subtitle = "Global average across all countries, per 100,000 population",
    x        = "Decade",
    y        = "Mean Death Rate per 100,000",
    caption  = CAPTION_SRC
  ) +
  theme_gbd()

ggsave(here("output", "figures", "fig2_decadal_bar_chart.png"),
       p2, width = 9, height = 6, dpi = 300, bg = "white")
message("Saved: fig2_decadal_bar_chart.png")

# ── Figure 3: Male vs Female death rate — scatter, 2010 ──────────────────────

sex_wide_2010 <- df_sex %>%
  filter(year == 2010) %>%
  select(country_code, country_name, age_group, sex, death_rate) %>%
  pivot_wider(names_from = sex, values_from = death_rate) %>%
  drop_na(Male, Female) %>%
  mutate(age_group = factor(age_group,
                            levels = c("0-6 days","7-27 days","28-364 days","1-4 years")))

p3 <- ggplot(sex_wide_2010, aes(x = Female, y = Male, colour = age_group)) +
  geom_point(alpha = 0.55, size = 2) +
  geom_abline(slope = 1, intercept = 0, linetype = "dashed",
              colour = "grey50", linewidth = 0.8) +
  scale_colour_manual(values = AGE_PALETTE, name = "Age Group") +
  scale_x_continuous(labels = comma) +
  scale_y_continuous(labels = comma) +
  facet_wrap(~ age_group, scales = "free", ncol = 2) +
  labs(
    title    = "Male vs. Female Death Rates by Age Group (2010)",
    subtitle = "Points above the dashed line indicate male excess mortality",
    x        = "Female Death Rate per 100,000",
    y        = "Male Death Rate per 100,000",
    caption  = CAPTION_SRC
  ) +
  theme_gbd() +
  theme(legend.position = "none")

ggsave(here("output", "figures", "fig3_sex_scatter_2010.png"),
       p3, width = 10, height = 8, dpi = 300, bg = "white")
message("Saved: fig3_sex_scatter_2010.png")

# ── Figure 4: Top 10 highest-mortality countries in 2010 ─────────────────────

top10_2010 <- df_both %>%
  filter(year == 2010) %>%
  group_by(country_name) %>%
  summarise(mean_rate = mean(death_rate, na.rm = TRUE), .groups = "drop") %>%
  slice_max(mean_rate, n = 10) %>%
  mutate(country_name = fct_reorder(country_name, mean_rate))

p4 <- ggplot(top10_2010, aes(x = mean_rate, y = country_name)) +
  geom_col(fill = "#D62728", alpha = 0.85, width = 0.7) +
  geom_text(aes(label = comma(round(mean_rate))),
            hjust = -0.1, size = 3.5, colour = "grey25") +
  scale_x_continuous(labels = comma,
                     expand = expansion(mult = c(0, 0.15))) +
  labs(
    title    = "Top 10 Countries by Mean Death Rate (2010)",
    subtitle = "Average across all age groups; deaths per 100,000 population",
    x        = "Mean Death Rate per 100,000",
    y        = NULL,
    caption  = CAPTION_SRC
  ) +
  theme_gbd()

ggsave(here("output", "figures", "fig4_top10_countries_2010.png"),
       p4, width = 9, height = 6, dpi = 300, bg = "white")
message("Saved: fig4_top10_countries_2010.png")

# ── Figure 5: % change in death rate 1970–2010, top 20 improving countries ───

rate_change <- read_csv(
  here("output", "tables", "country_rate_change_1970_2010.csv"),
  show_col_types = FALSE
) %>% drop_na(pct_change)

top20_improve <- rate_change %>%
  slice_min(pct_change, n = 20) %>%
  mutate(
    country_name = fct_reorder(country_name, -pct_change),
    direction    = ifelse(pct_change < 0, "Decrease", "Increase")
  )

p5 <- ggplot(top20_improve, aes(x = pct_change, y = country_name,
                                fill = direction)) +
  geom_col(width = 0.7, alpha = 0.88) +
  geom_vline(xintercept = 0, linewidth = 0.7, colour = "grey40") +
  scale_fill_manual(values = c("Decrease" = "#1F77B4", "Increase" = "#D62728"),
                    guide = "none") +
  scale_x_continuous(labels = function(x) paste0(x, "%")) +
  labs(
    title    = "Top 20 Countries: % Change in Death Rate, 1970–2010",
    subtitle = "Countries with the greatest reductions in age-standardised mortality",
    x        = "Percentage Change (%)",
    y        = NULL,
    caption  = CAPTION_SRC
  ) +
  theme_gbd()

ggsave(here("output", "figures", "fig5_pct_change_top20.png"),
       p5, width = 10, height = 7, dpi = 300, bg = "white")
message("Saved: fig5_pct_change_top20.png")

message("\n✔  All 5 figures saved to output/figures/")
