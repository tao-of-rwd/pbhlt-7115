# Reproduce the Utah Wastewater vs. ED First-Difference Lead-Lag Animation in R
# Data: Yale PopHIVE (DOI: 10.5281/zenodo.17345935), zero API keys needed
# One-time setup if needed:
# install.packages(c("nanoparquet", "dplyr", "tidyr", "ggplot2", "gganimate", "gifski"))

library(nanoparquet)
library(dplyr)
library(tidyr)
library(ggplot2)
library(gganimate)
library(gifski)

download.file(
  "https://raw.githubusercontent.com/PopHIVE/Ingest/main/data/bundle_respiratory/dist/flu_overall_trends.parquet",
  tf <- tempfile(fileext = ".parquet"), mode = "wb", quiet = TRUE
)

ut <- read_parquet(tf) |>
  filter(geography == "Utah", is.na(suppressed_flag) | suppressed_flag == 0,
         source %in% c("CDC NWSS", "CDC NSSP")) |>
  mutate(date = as.Date(date), src = ifelse(source == "CDC NSSP", "ed", "ww")) |>
  pivot_wider(id_cols = date, names_from = src, values_from = value, values_fn = mean) |>
  arrange(date) |>
  mutate(d_ed = as.numeric(scale(c(NA, diff(ed)))),
         d_ww = as.numeric(scale(c(NA, diff(ww))))) |>
  filter(!is.na(d_ed), !is.na(d_ww))

lags <- bind_rows(lapply(-4:4, function(k) {
  ww_s <- if (k >= 0) dplyr::lag(ut$d_ww, k) else dplyr::lead(ut$d_ww, -k)
  r <- cor(ww_s, ut$d_ed, use = "complete.obs")
  ut |> transmute(k, date, ww_date = date + 7 * k, d_ed, d_ww,
                  lbl = sprintf("Lag %+dw (WW -> ED)  |  Unsmoothed Delta r = %+.2f", k, r))
})) |> mutate(lbl = reorder(lbl, k))

p_base <- ggplot(lags) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey65") +
  geom_line(aes(date, d_ed, group = 1), color = "#0284c7", linewidth = 0.9) +
  geom_line(aes(ww_date, d_ww, group = 1), color = "#dc2626", linewidth = 0.85) +
  labs(title = "Utah Influenza Weekly Changes: ED Visits (Blue) vs Shifted Wastewater (Red)",
       x = NULL, y = "Standardized Weekly Change (Delta Z-score)",
       caption = "Source: CDC NSSP & CDC NWSS via Yale PopHIVE (DOI: 10.5281/zenodo.17345935)") +
  theme_minimal(base_size = 12)

# 1. Optional instant static preview of all 9 lags in the Plots pane:
p_base + facet_wrap(~ lbl, ncol = 3)

# 2. Render animated GIF (explicit gifski_renderer avoids gganimate's silent file_renderer fallback):
anim <- animate(
  p_base + labs(subtitle = "{closest_state}") + transition_states(lbl, transition_length = 2, state_length = 3),
  width = 850, height = 450, res = 110, fps = 12, renderer = gifski_renderer()
)

# View live in RStudio Viewer pane, then save to disk:
anim
anim_save("utah_lead_lag.gif", animation = anim)
