install.packages("eurostat")
install.packages("dplyr")
install.packages("tidyr")
install.packages("lubridate")
install.packages("ggplot2")
library(eurostat)
library(dplyr)
library(tidyr)
library(lubridate)
library(ggplot2)

country <- "DE"
coicop_groups <- c("CP01", "CP02", "CP03", "CP04", "CP05",
                     "CP06", "CP07", "CP08", "CP09", "CP10",
                     "CP11", "CP12")

hicp_raw <- get_eurostat(
  "prc_hicp_midx",
  filters = list(geo = country, unit = "I15", coicop = coicop_groups),
  time_format = "date"
)

if ("TIME_PERIOD" %in% names(hicp_raw)) {
  hicp_raw <- rename(hicp_raw, time = TIME_PERIOD)
}

hicp_raw <- hicp_raw %>%
  filter(!is.na(values)) %>%
  select(coicop, time, index = values)

scenario_weights <- tibble::tribble(
  ~coicop, ~official_average, ~Low_Income, ~High_Income,
  "CP01",   0.12,            0.25,           0.08,  # Food & non-alcoholic beverages
  "CP02",   0.04,            0.04,           0.03,  # Alcohol & tobacco
  "CP03",   0.05,            0.04,           0.06,  # Clothing & footwear
  "CP04",   0.26,            0.35,           0.20,  # Housing, water, electricity, gas
  "CP05",   0.06,            0.04,           0.07,  # Furnishings & household equipment
  "CP06",   0.05,            0.05,           0.05,  # Health
  "CP07",   0.13,            0.08,           0.16,  # Transport
  "CP08",   0.03,            0.03,           0.03,  # Communications
  "CP09",   0.09,            0.05,           0.12,  # Entertainment & culture
  "CP10",   0.01,            0.01,           0.02,  # Education
  "CP11",   0.06,            0.03,           0.10,  # Restaurants & hotels
  "CP12",   0.10,            0.03,           0.08   # Miscellaneous goods & services
) %>%
  pivot_longer(-coicop, names_to = "group", values_to = "weight") %>%
  group_by(group) %>%
  mutate(weight = weight / sum(weight)) %>%
  ungroup()

group_cpi <- hicp_raw %>%
  inner_join(scenario_weights, by = "coicop", relationship = "many-to-many") %>%
  group_by(group, time) %>%
  summarise(cpi = sum(index * weight, na.rm = TRUE), .groups = "drop") %>%
  arrange(group, time) %>%
  group_by(group) %>%
  mutate(annual_inflation = (cpi / lag(cpi, 12) - 1) * 100) %>%
  ungroup()

comparisation <- group_cpi %>%
  filter(!is.na(annual_inflation)) %>%
  select(time, group, annual_inflation) %>%
  pivot_wider(names_from = group, values_from = annual_inflation)

tail(comparisation, 12) # Son 12 ayı göster

p <- group_cpi %>%
  filter(!is.na(annual_inflation), time >= as.Date("2018-01-01")) %>%
  ggplot(aes(x = time, y = annual_inflation, color = group)) +
  geom_line(linewidth = 0.9) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey50") +
  labs(
    title= paste0("Annual HICP Inflation by Weight Scenario (", country, ")"),
    subtitle= "Year-over-year % change across consumption basket weights (2018–2025)",
    y= "Annual Inflation (%)",
    color= "group",
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

print(p)

ggsave("hicp_weight_scenarios_plot.png", p, width = 8, height = 4.5, dpi = 150)
write.csv(comparisation, "hicp_weight_scenarios_results.csv", row.names = FALSE)