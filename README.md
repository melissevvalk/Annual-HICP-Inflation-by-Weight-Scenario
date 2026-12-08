# Annual HICP Inflation by Weight Scenario (Germany)

This project illustrates how different household consumption baskets lead to different experienced inflation rates, even when all groups face the exact same underlying category price indices. Using official Eurostat Harmonised Index of Consumer Prices (HICP) sub-indices for Germany (`DE`), it computes group-specific CPI series and year-over-year inflation rates under three illustrative expenditure weight scenarios.

## Data & Methodology

* **Source:** Eurostat dataset `prc_hicp_midx` (monthly index, `unit = "I15"`, 2015 = 100), covering the 12 main COICOP divisions (`CP01`–`CP12`) through December 2025.
* **Weight Scenarios:** Three normalized consumption baskets (`official_average`, `Low_Income`, and `High_Income`) with differing shares across categories such as food (`CP01`), housing & energy (`CP04`), transport (`CP07`), and services (`CP09`, `CP11`).
* **Inflation Calculation:** For each group $g$ and month $t$, a weighted CPI is aggregated across the 12 COICOP divisions, and annual inflation is calculated as:
  $$\pi_{g,t} = \left(\frac{\text{CPI}_{g,t}}{\text{CPI}_{g,t-12}} - 1\right) \times 100$$

### Illustrative Basket Weights

| COICOP | Category | `official_average` | `Low_Income` | `High_Income` |
| :--- | :--- | :---: | :---: | :---: |
| `CP01` | Food & non-alcoholic beverages | 0.12 | 0.25 | 0.08 |
| `CP02` | Alcohol & tobacco | 0.04 | 0.04 | 0.03 |
| `CP03` | Clothing & footwear | 0.05 | 0.04 | 0.06 |
| `CP04` | Housing, water, electricity, gas | 0.26 | 0.35 | 0.20 |
| `CP05` | Furnishings & household equipment | 0.06 | 0.04 | 0.07 |
| `CP06` | Health | 0.05 | 0.05 | 0.05 |
| `CP07` | Transport | 0.13 | 0.08 | 0.16 |
| `CP08` | Communications | 0.03 | 0.03 | 0.03 |
| `CP09` | Entertainment & culture | 0.09 | 0.05 | 0.12 |
| `CP10` | Education | 0.01 | 0.01 | 0.02 |
| `CP11` | Restaurants & hotels | 0.06 | 0.03 | 0.10 |
| `CP12` | Miscellaneous goods & services | 0.10 | 0.03 | 0.08 |

## Results

[hicp_weight_scenarios_plot.png]

* Because `Low_Income` households allocate larger shares to food (`CP01`) and housing/energy (`CP04`), their simulated inflation spikes significantly higher during the 2022–2023 energy and food price surge compared to `High_Income` and `official_average`.
* Full monthly comparison results are saved in `hicp_weight_scenarios_results.csv`.

## Limitations & Extensions

* The group weights are illustrative stylized scenarios rather than official household budget survey weights.
* Index aggregation uses a fixed-weight weighted sum across 2-digit COICOP levels rather than annual chain-linking (`prc_hicp_inw`).
* **Possible extensions:** Incorporate official Eurostat item weights (`prc_hicp_inw`), compare across multiple Eurozone countries, or switch to the 2026+ COICOP classification once full history is available.

## How to Reproduce

1. Install the required R packages:
   ```r
   install.packages(c("eurostat", "dplyr", "tidyr", "lubridate", "ggplot2"))
