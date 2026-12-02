# Reproducible De-Trending (First-Differences) & Lead-Lag CCF Check
# Data: Yale School of Public Health PopHIVE (DOI: 10.5281/zenodo.17345935)

library(nanoparquet)
library(dplyr)
library(tidyr)

download.file(
  "https://raw.githubusercontent.com/PopHIVE/Ingest/main/data/bundle_respiratory/dist/flu_overall_trends.parquet",
  tf <- tempfile(fileext = ".parquet"), mode = "wb", quiet = TRUE
)
df <- read_parquet(tf) |>
  filter(is.na(suppressed_flag) | suppressed_flag == 0)

ut <- df |>
  filter(geography == "Utah", source %in% c("CDC NWSS", "CDC NSSP", "CDC NHSN", "Epic Cosmos, ED")) |>
  mutate(date = as.Date(date)) |>
  select(date, source, value) |>
  pivot_wider(names_from = source, values_from = value, values_fn = mean) |>
  arrange(date)

d_nwss <- c(NA, diff(ut[["CDC NWSS"]]))
d_nssp <- c(NA, diff(ut[["CDC NSSP"]]))

cat("Utah Unsmoothed First-Difference Lead-Lag CCF (k > 0: Wastewater leads ED by k weeks):\n")
for (k in -4:4) {
  shifted_ww <- if (k >= 0) dplyr::lag(d_nwss, k) else dplyr::lead(d_nwss, -k)
  ok <- complete.cases(shifted_ww, d_nssp)
  ct <- cor.test(shifted_ww[ok], d_nssp[ok])
  cat(sprintf("  Lag %+dw: r = %+.3f (p = %.4g, n = %d)\n", k, ct$estimate, ct$p.value, sum(ok)))
}
