# PBHLT 7115: Myocarditis special session
# Fully synthetic case-series timings. No patient-derived inputs or packages.
# Run: Rscript code/myocarditis_workshop.R (from the session folder)
args <- commandArgs(trailingOnly = FALSE)
script <- sub("^--file=", "", args[grepl("^--file=", args)])
root <- if (length(script)) dirname(dirname(normalizePath(script))) else getwd()
out <- file.path(root, "code", "output")
dir.create(out, recursive = TRUE, showWarnings = FALSE)
set.seed(7115)

# Conditional simulation: exactly one event per synthetic case. This represents
# the event-time distribution conditional on being a case, not a full cohort.
n <- 2000L
days <- 0:179
truth_ri <- 2.5
truth_calendar <- 3
vaccination_day <- sample(50:105, n, replace = TRUE)
event_day <- vapply(vaccination_day, function(v) {
  exposed <- days >= v + 1 & days <= v + 7
  high_calendar <- days >= 60 & days <= 119
  rate <- truth_ri^exposed * truth_calendar^high_calendar
  sample(days, 1, prob = rate)
}, integer(1))
cases <- data.frame(synthetic_id = seq_len(n), observation_start = 0L,
                    observation_end = 179L, vaccination_day, event_day,
                    data_origin = "independent synthetic simulation")
write.csv(cases, file.path(out, "synthetic_cases.csv"), row.names = FALSE)

# Aggregate days into exposure-by-calendar cells. Disconnected days may be
# combined because their model covariates and intensities are identical.
make_cells <- function(window = 7L) {
  cells <- lapply(seq_len(n), function(i) {
    exposed <- as.integer(days >= vaccination_day[i] + 1 &
                          days <= vaccination_day[i] + window)
    high <- as.integer(days >= 60 & days <= 119)
    group <- 1L + exposed + 2L * high
    count <- tabulate(group, nbins = 4)
    event_group <- group[match(event_day[i], days)]
    d <- data.frame(id = i, exposure = c(0, 1, 0, 1),
                    calendar_high = c(0, 0, 1, 1),
                    duration = count, events = as.integer(1:4 == event_group))
    d[d$duration > 0, ]
  })
  do.call(rbind, cells)
}

# Conditional Poisson likelihood given each person's total. The individual
# baseline incidence cancels. Durations are essential to the likelihood.
fit_conditional <- function(cells, adjust_calendar = TRUE) {
  x <- as.matrix(cells[, if (adjust_calendar)
    c("exposure", "calendar_high") else "exposure", drop = FALSE])
  loglik <- function(beta) {
    eta <- drop(x %*% beta)
    weight <- cells$duration * exp(eta)
    normalizer <- rowsum(weight, cells$id, reorder = FALSE)[, 1]
    totals <- rowsum(cells$events, cells$id, reorder = FALSE)[, 1]
    # Dropped terms depend only on observed durations and event counts.
    -sum(cells$events * eta) + sum(totals * log(normalizer))
  }
  fit <- optim(rep(0, ncol(x)), loglik, method = "BFGS", hessian = TRUE,
               control = list(reltol = 1e-11))
  stopifnot(fit$convergence == 0, all(eigen(fit$hessian)$values > 0))
  se <- sqrt(diag(solve(fit$hessian)))
  list(estimate = exp(fit$par), lower = exp(fit$par - 1.96 * se),
       upper = exp(fit$par + 1.96 * se), beta = fit$par, objective = loglik)
}

cells <- make_cells()
stopifnot(all(rowsum(cells$duration, cells$id) == 180),
          all(rowsum(cells$events, cells$id) == 1),
          all(cases$event_day >= 0 & cases$event_day <= 179))
unadjusted <- fit_conditional(cells, FALSE)
adjusted <- fit_conditional(cells, TRUE)
diluted <- fit_conditional(make_cells(30), TRUE)
row <- function(label, fit, target) data.frame(model = label, RI = fit$estimate[1],
    lower_95 = fit$lower[1], upper_95 = fit$upper[1], target = target)
results <- rbind(row("Days 1-7, no calendar adjustment", unadjusted, 2.5),
                 row("Days 1-7, calendar adjusted", adjusted, 2.5),
                 row("Days 1-30, calendar adjusted", diluted, NA_real_))
write.csv(results, file.path(out, "model_results.csv"), row.names = FALSE)
write.csv(cells, file.path(out, "synthetic_analysis_cells.csv"), row.names = FALSE)

# Independent numerical check: daily and aggregated conditional likelihoods
# must match (up to constants that have been dropped from both).
probe <- log(c(1.8, 2.2))
daily_objective <- sum(vapply(seq_len(n), function(i) {
  x <- as.integer(days >= vaccination_day[i] + 1 & days <= vaccination_day[i] + 7)
  z <- as.integer(days >= 60 & days <= 119)
  eta <- probe[1] * x + probe[2] * z
  log(sum(exp(eta))) - eta[match(event_day[i], days)]
}, numeric(1)))
stopifnot(abs(daily_objective - adjusted$objective(probe)) < 1e-7)

pdf(file.path(out, "synthetic_results.pdf"), width = 10.5, height = 4.5,
    family = "Helvetica", useDingbats = FALSE)
par(mar = c(4.8, 15.5, 2.5, 1), xpd = FALSE)
plot(results$RI, 3:1, xlim = c(0.8, max(results$upper_95) + 0.4),
     ylim = c(0.5, 3.5), yaxt = "n", ylab = "", pch = 19, cex = 1.4,
     xlab = "",
     col = c("#62788A", "#BE0000", "#62788A"),
     main = "Synthetic data: calendar adjustment and window choice")
axis(2, at = 3:1, labels = c("Days 1-7: unadjusted", "Days 1-7: adjusted",
                            "Days 1-30: adjusted"), las = 1, tick = FALSE)
segments(results$lower_95, 3:1, results$upper_95, 3:1, lwd = 2)
abline(v = 1, lty = 3, col = "grey60")
abline(v = truth_ri, lty = 2, col = "#BE0000")
mtext("Estimated relative incidence (95% interval)", side = 1, line = 2.1, cex = 0.95)
mtext("Dashed red line: generating RI = 2.5 during days 1-7 only", side = 1,
      line = 3.8, cex = 0.75)
dev.off()

fmt <- function(x) sprintf("%.2f", x)
tex <- c(paste0("\\newcommand{\\CrudeRI}{", fmt(unadjusted$estimate[1]), "}"),
         paste0("\\newcommand{\\AdjustedRI}{", fmt(adjusted$estimate[1]), "}"),
         paste0("\\newcommand{\\AdjustedLow}{", fmt(adjusted$lower[1]), "}"),
         paste0("\\newcommand{\\AdjustedHigh}{", fmt(adjusted$upper[1]), "}"),
         paste0("\\newcommand{\\WideRI}{", fmt(diluted$estimate[1]), "}"))
writeLines(tex, file.path(out, "results.tex"))
capture.output(sessionInfo(), file = file.path(out, "sessionInfo.txt"))
writeLines(c("All records were generated independently of the course patient files.",
             "Seed 7115; 2,000 cases; one event per case; days 0-179 inclusive.",
             "Generating RI 2.5 on days 1-7; calendar multiplier 3 on days 60-119.",
             "The simulation does not estimate clinical vaccine safety effects.",
             "Daily/aggregated likelihood equivalence and interval totals verified."),
           file.path(out, "validation.txt"))
print(results, row.names = FALSE)
cat("\nVerified daily/aggregated likelihood equivalence and event/time totals.\n")
