# Plot and numbers helpers shared by the three lecture scripts (PBHLT 7115 clinical arc).
#
# Sourcing this file is side-effect free.  It gives the scripts
#   pbhlt_cols        the course colours, a named vector
#   theme_pbhlt()     the ggplot2 theme of every lecture figure
#   annotate_sim()    the bottom-left "Simulated data" caption (figure-level provenance)
#   save_fig()        write a figure as PNG only, 16:9 by default
#   write_numbers()   write figures/<config>/numbers_L?.tex from a named list,
#                     checked against shared/numbers_manifest.csv
suppressPackageStartupMessages(library(ggplot2))

pbhlt_cols <- c(uteahred = "#BE0000", exposureblue = "#4682B4", outcomegreen = "#228B22",
                confoundergray = "#808080", accentorange = "#D2691E")

# Where this file lives (sourced from a lecture's R/ folder, or run directly).
pbhlt_shared_dir <- local({
  f <- tryCatch(sys.frame(1)$ofile, error = function(e) NULL)
  if (is.null(f)) {
    a <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
    if (length(a)) f <- sub("^--file=", "", a[1])
  }
  if (is.null(f) || !file.exists(f)) getwd() else dirname(normalizePath(f))
})

# --- Theme and figures --------------------------------------------------------------

theme_pbhlt <- function(base_size = 14) {
  theme_minimal(base_size = base_size) +
    theme(plot.title = element_text(face = "bold"), plot.title.position = "plot",
          plot.subtitle = element_text(colour = pbhlt_cols[["confoundergray"]]),
          panel.grid.minor = element_blank(),
          strip.text = element_text(face = "bold"),
          legend.position = "bottom", legend.title = element_blank(),
          plot.caption = element_text(hjust = 0, colour = pbhlt_cols[["confoundergray"]], size = rel(0.8)),
          plot.caption.position = "plot")
}

#' The provenance caption every simulated figure carries, bottom left:
#' "Simulated data", followed by `text` when given (e.g. the configuration).
annotate_sim <- function(p, text = NULL) {
  p + labs(caption = if (is.null(text)) "Simulated data" else paste0("Simulated data. ", text)) +
    theme(plot.caption = element_text(hjust = 0), plot.caption.position = "plot")
}

#' Write a figure as <dir>/<name>.png (PNG only, 16:9 at 10 x 5.6 in) and
#' return the path.
save_fig <- function(p, dir, name, width = 10, height = 5.6, dpi = 150) {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  # ggplot2 does not wrap titles: wrap each line of the title, subtitle and caption
  # to what fits the figure width (characters per inch at the theme's sizes, with
  # the base size read back from the plot's theme), so nothing is clipped.
  base <- tryCatch(p$theme$text$size, error = function(e) NULL); if (is.null(base)) base <- 14
  per_in <- function(rel) 150 / (base * rel)     # rough characters per inch at that size
  wrap <- function(x, rel) {
    if (is.null(x) || !is.character(x)) return(x)
    paste(unlist(lapply(strsplit(x, "\n")[[1]], function(l)
      strwrap(l, width = floor(width * per_in(rel))))), collapse = "\n")
  }
  p$labels$title <- wrap(p$labels$title, 1.2)
  p$labels$subtitle <- wrap(p$labels$subtitle, 1.0)
  p$labels$caption <- wrap(p$labels$caption, 0.8)
  path <- file.path(dir, paste0(sub("\\.png$", "", name), ".png"))
  ggsave(path, p, width = width, height = height, dpi = dpi, bg = "white")
  invisible(path)
}

# --- Numbers -------------------------------------------------------------------------

#' Write one \renewcommand{\Macro}{value} per element of the named list
#' `values` to `path` (a numbers_L?.tex file; the lecture is read from the
#' file name).  Every name must be in the manifest for that lecture (anything
#' else stops: a deck would silently keep TBD); manifest names not written
#' are warned about.  Bare %, &, # and _ in a value are escaped for TeX (values are
#' plain numbers or short phrases; pass TeX markup through the macros, not here).
write_numbers <- function(path, values, manifest = file.path(pbhlt_shared_dir, "numbers_manifest.csv")) {
  lecture <- regmatches(basename(path), regexpr("L[0-9]+", basename(path)))
  if (!length(lecture)) stop("write_numbers: cannot read the lecture from the file name ", basename(path))
  man <- read.csv(manifest, stringsAsFactors = FALSE)
  allowed <- man$macro[man$lecture == lecture]
  if (!length(allowed)) stop("write_numbers: no manifest entries for ", lecture)
  if (is.null(names(values)) || any(names(values) == "")) stop("write_numbers: every value needs a name")
  bad <- setdiff(names(values), allowed)
  if (length(bad)) stop("write_numbers: not in the manifest for ", lecture, ": ", paste(bad, collapse = ", "))
  missing <- setdiff(allowed, names(values))
  if (length(missing)) warning("write_numbers: manifest macros not written for ", lecture, " (they stay TBD): ",
                               paste(missing, collapse = ", "), call. = FALSE)
  val <- vapply(values, function(v) gsub("(?<!\\\\)([%&#_])", "\\\\\\1", as.character(v)[1], perl = TRUE), character(1))
  lines <- c(sprintf("%% %s: written by the lecture script on %s; macros from numbers_manifest.csv.", lecture, format(Sys.time(), "%Y-%m-%d %H:%M")),
             sprintf("\\renewcommand{\\%s}{%s}", names(values), val))
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  writeLines(lines, path)
  invisible(path)
}
