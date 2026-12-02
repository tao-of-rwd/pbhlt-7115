# Reproducible verification of PopHIVE MCP Utah influenza surveillance figures
# Source: Yale School of Public Health PopHIVE (DOI: 10.5281/zenodo.17345935)

library(nanoparquet)
library(dplyr)

download.file(
  "https://raw.githubusercontent.com/PopHIVE/Ingest/main/data/bundle_respiratory/dist/flu_overall_trends.parquet",
  tf <- tempfile(fileext = ".parquet"), mode = "wb", quiet = TRUE
)
flu <- read_parquet(tf)

utah_latest <- flu |>
  filter(geography == "Utah", as.Date(date) >= as.Date("2026-10-17")) |>
  arrange(source, date) |>
  select(geography, source, date, value)

print(utah_latest, n = 50)
