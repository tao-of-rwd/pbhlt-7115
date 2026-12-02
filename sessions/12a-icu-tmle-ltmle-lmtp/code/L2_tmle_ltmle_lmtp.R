# PBHLT 7115 Clinical Arc, lecture C2: TMLE, LTMLE and LMTP on the simulated ICU.
#
#   Rscript L2_tmle_ltmle_lmtp.R full     n = 5,000 stays; lmtp and ltmle on a 3,000-stay subsample
#   Rscript L2_tmle_ltmle_lmtp.R smoke    n = 800 / 500, tiny libraries: an API check (< 2 min)
#
# What it does, in the order of the deck
#   1. the point row: tmle() on the landmark frame (W and the day-1 record), crude RD,
#      propensity histogram                                  -> fig_L2_propensity
#   2. ltmle(): always adequate (abar), the Braden rule (rule), the natural course
#      (g-computation at the observed A) and, as a positivity exhibit only, never
#   3. lmtp_tmle(): four worlds (natural, always, responsive, immobile days), contrasts
#   4. cumulative weights and ESS per node                   -> fig_L2_ess_by_node
#   5. the trimming sensitivity (.trim = 0.95 on always)
#   6. estimates vs truth on matching estimand rows          -> fig_L2_estimates_vs_truth
#   7. numbers_L2.tex (the deck's macros), lmtp_bundle.rds (read by C3), the self-check
#
# Sign conventions.  The point row is on the injury scale (RD < 0 = fewer injuries).
# ltmle with survivalOutcome = TRUE returns P(injury by day 7); lmtp with
# outcome_type = "survival" returns P(injury-free by day 7).  Everything written to
# the deck's longitudinal macros is PERCENT INJURY-FREE, and an lmtp contrast
# (policy minus natural) is on that survival scale: negative = fewer injury-free.
#
# Each estimator is compared only with the truth on its own row of the estimand table
# (README): truth_point() for the point row, truth_policy() (censoring removed) for
# the longitudinal rows.  The never regime is excluded from the self-check.

args <- commandArgs(trailingOnly = TRUE)
cfg <- if (length(args)) args[1] else "full"
if (!cfg %in% c("full", "smoke")) stop("usage: Rscript L2_tmle_ltmle_lmtp.R full|smoke")
t_start <- proc.time()[["elapsed"]]

script_dir <- local({
  f <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(f)) dirname(normalizePath(sub("^--file=", "", f[1]))) else getwd()
})
source(file.path(script_dir, "..", "..", "clinical-arc-shared", "sim_icu.R"))
source(file.path(script_dir, "..", "..", "clinical-arc-shared", "pbhlt_plot.R"))
source(file.path(script_dir, "..", "..", "clinical-arc-shared", "pbhlt_learners.R"))   # SL.glm.trt_imm
suppressPackageStartupMessages({
  library(SuperLearner); library(tmle); library(ltmle); library(lmtp); library(ggplot2)
})
set.seed(7115)
out_dir <- file.path(script_dir, "..", "figures", cfg)
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

# --- Configuration ------------------------------------------------------------------
full <- cfg == "full"
N        <- if (full) 5000 else 800      # stays simulated
N_LMTP   <- if (full) 3000 else 500      # the longitudinal subsample (ltmle and lmtp)
N_TRUTH  <- if (full) 2e5 else 5e4       # stays behind each oracle value
FOLDS    <- if (full) 2 else 1           # lmtp cross-fitting folds (1 = none, allowed in 1.5.4)
SL_FOLDS <- if (full) 10 else 2          # SuperLearner folds inside each lmtp regression
TMLE_V   <- if (full) 5 else 2           # tmle() cross-validation folds
# The libraries must be able to represent the effect modification the question is
# about: turning protects only on immobile days in this simulation, so each library
# carries SL.glm.trt_imm (SL.glm plus treatment-by-immobility terms; see
# clinical-arc-shared/pbhlt_learners.R). LMTP_LIB_MAIN is the main-effects library, kept for the
# comparison printed in section 3b.
SL_LIB    <- c("SL.mean", "SL.glm", "SL.glmnet", "SL.glm.trt_imm")   # the point row
LMTP_LIB  <- c("SL.mean", "SL.glm", "SL.glm.trt_imm")                # lmtp, both nuisances
LMTP_LIB_MAIN <- c("SL.mean", "SL.glm")                              # main effects only
LTMLE_LIB <- if (full) c("SL.mean", "SL.glm") else "glm"   # "glm" bypasses SuperLearner
LTMLE_CV  <- list(V = 3)
ESS_FLOOR <- 0.05                                  # the prespecified floor: 5% of stays
stopifnot(!any(grepl("dbarts", c(SL_LIB, LMTP_LIB, LTMLE_LIB))))   # tmle's default needs dbarts

nd <- lmtp_nodes()
A_NODES <- nd$trt; C_NODES <- nd$cens; Y_NODES <- nd$outcomes
L_NODES <- nd$time_vary                  # lmtp's shape: one vector per decision day
BRADEN_COLS <- paste0("braden_", SIM_DAYS)
W_POINT <- c(W_COLS, paste0(L_COLS, "_1"))   # what truth_point conditions on: W and the day-1 record

fmt_s <- function(x, d = 2) sprintf(paste0("%+.", d, "f"), x)
fmt_ci <- function(lo, hi, d = 2) sprintf(paste0("(%.", d, "f, %.", d, "f)"), lo, hi)
cat(sprintf("== L2 (%s): n = %d, longitudinal subsample %d, seed 7115 ==\n", cfg, N, N_LMTP))

# --- 1. The point row: tmle() on the landmark frame ---------------------------------
sim <- sim_icu(N, 7115)
pt <- to_point(sim)
cat(sprintf("point frame: %d landmark stays, A prevalence %.3f, injury by day 7 %.3f\n",
            nrow(pt), mean(pt$A), mean(pt$Y)))
crude_rd <- mean(pt$Y[pt$A == 1]) - mean(pt$Y[pt$A == 0])
fit_tmle <- tmle(Y = pt$Y, A = pt$A, W = pt[, W_POINT], family = "binomial",
                 Q.SL.library = SL_LIB, g.SL.library = SL_LIB, V.Q = TMLE_V, V.g = TMLE_V)
tmle_rd <- fit_tmle$estimates$ATE$psi; tmle_ci <- fit_tmle$estimates$ATE$CI
tmle_se <- sqrt(fit_tmle$estimates$ATE$var.psi); tmle_rr <- fit_tmle$estimates$RR$psi
g1W <- fit_tmle$g$g1W
g_min <- min(g1W); g_p01 <- unname(quantile(g1W, 0.01))
tp1 <- truth_point(1, n = N_TRUTH); tp0 <- truth_point(0, n = N_TRUTH)
truth_rd <- tp1[["value"]] - tp0[["value"]]; truth_rd_se <- sqrt(tp1[["mc_se"]]^2 + tp0[["mc_se"]]^2)
cat(sprintf("crude RD %s, TMLE RD %s %s (SE %.2f), RR %.2f, g1W in [%.3f, %.3f], p01 %.3f; truth RD %s (MC SE %.2f), per 100\n",
            fmt_s(100 * crude_rd), fmt_s(100 * tmle_rd), fmt_ci(100 * tmle_ci[1], 100 * tmle_ci[2]), 100 * tmle_se,
            tmle_rr, g_min, max(g1W), g_p01, fmt_s(100 * truth_rd), 100 * truth_rd_se))

p_g <- ggplot(data.frame(g = g1W), aes(g)) +
  geom_histogram(bins = 40, fill = pbhlt_cols[["exposureblue"]], colour = "white", linewidth = 0.3) +
  geom_vline(xintercept = g_p01, colour = pbhlt_cols[["uteahred"]], linewidth = 0.8) +
  annotate("text", x = g_p01, y = Inf, label = sprintf("1st percentile %.3f\nminimum %.3f", g_p01, g_min),
           hjust = -0.05, vjust = 1.3, colour = pbhlt_cols[["uteahred"]], size = 4) +
  labs(title = "Estimated propensity of charted turning on day 1",
       subtitle = sprintf("Super Learner (mean, GLM, lasso) on %s landmark stays; read g before psi", format(nrow(pt), big.mark = ",")),
       x = expression(hat(g)(1 ~ "|" ~ W, L[1])), y = "stays") +
  theme_pbhlt()
save_fig(annotate_sim(p_g, "Point row; the 1st percentile is the research report's audit line."), out_dir, "fig_L2_propensity")

# --- 2. The longitudinal subsample and ltmle() --------------------------------------
set.seed(7115 + 1)                          # the subsample has its own seed, independent of the oracle calls above
ids <- sort(sample(sim$wide$id, N_LMTP))
wide <- sim$wide[match(ids, sim$wide$id), ]; rownames(wide) <- NULL
truths <- sapply(list(natural = pol_natural, always = pol_always, dynamic = pol_dynamic,
                      responsive = pol_responsive, immobile = pol_immobile), truth_policy, n = N_TRUTH)
cat("truth, % injury-free by day 7 (censoring removed):",
    paste(sprintf("%s %.2f", colnames(truths), 100 * truths["value", ]), collapse = "; "), "\n")

# ltmle wants: nodes in time order, no id, censoring as a factor, and after an
# event (Y = 1) every later non-Y node NA (the simulator keeps C = 1 there).
wl <- wide[, setdiff(names(wide), "id")]
for (t in 2:6) wl[[C_NODES[t]]][!is.na(wl[[Y_NODES[t - 1]]]) & wl[[Y_NODES[t - 1]]] == 1] <- NA
for (cn in C_NODES) wl[[cn]] <- BinaryToCensoring(is.uncensored = wl[[cn]])
quiet <- function(expr) withCallingHandlers(suppressMessages(expr), warning = function(w) {
  if (grepl("rank-deficient|fitted probabilities|did not converge|gcomp", conditionMessage(w))) invokeRestart("muffleWarning") })
run_ltmle <- function(...) quiet(ltmle(wl, Anodes = A_NODES, Cnodes = C_NODES, Lnodes = unlist(L_NODES),
                                       Ynodes = Y_NODES, survivalOutcome = TRUE, SL.library = LTMLE_LIB,
                                       SL.cvControl = LTMLE_CV, estimate.time = FALSE, ...))
ltmle_free <- function(fit, estimator = "tmle") {   # P(injury) -> percent injury-free, CI flipped
  s <- summary(fit, estimator = estimator)$treatment
  c(est = 100 * (1 - unname(s$estimate)), se = 100 * unname(s$std.dev),
    lo = 100 * (1 - unname(s$CI[1, 2])), hi = 100 * (1 - unname(s$CI[1, 1])))
}
t0 <- proc.time()[["elapsed"]]
fit_always <- run_ltmle(abar = rep(1, 6))
braden_rule <- function(row) as.numeric(row[BRADEN_COLS] <= 14)   # the dynamic rule, per row
fit_dyn <- run_ltmle(rule = braden_rule)
# ltmle has no natural-course estimand.  The "natural" column is its sequential
# g-computation evaluated at the OBSERVED treatment (abar = the A matrix, gcomp = TRUE),
# which removes censoring and leaves care as it was; ltmle's IC-based SE is not
# valid for gcomp, so the macro carries the point estimate only.
A_obs <- as.matrix(wide[, A_NODES]); A_obs[is.na(A_obs)] <- 0
fit_natural <- run_ltmle(abar = A_obs, gcomp = TRUE)
fit_never <- run_ltmle(abar = rep(0, 6))                           # positivity exhibit only
lt_always <- ltmle_free(fit_always); lt_dyn <- ltmle_free(fit_dyn)
lt_natural <- ltmle_free(fit_natural, "gcomp"); lt_never <- ltmle_free(fit_never)
never_hits <- sum(fit_never$cum.g.unbounded < 0.01, na.rm = TRUE)
cat(sprintf("ltmle (%.0f s): always %.2f (SE %.2f), Braden rule %.2f (SE %.2f), natural by g-computation %.2f; %% injury-free\n",
            proc.time()[["elapsed"]] - t0, lt_always[["est"]], lt_always[["se"]], lt_dyn[["est"]], lt_dyn[["se"]], lt_natural[["est"]]))
cat(sprintf("ltmle never (positivity exhibit, not an estimand): %.2f%% injury-free, SE %.2f, CI %s; cumulative g under the 0.01 bound on %d stay-nodes, smallest %.1e\n",
            lt_never[["est"]], lt_never[["se"]], fmt_ci(lt_never[["lo"]], lt_never[["hi"]], 1), never_hits,
            min(fit_never$cum.g.unbounded, na.rm = TRUE)))

# --- 3. lmtp_tmle(): four worlds -----------------------------------------------------
# forked workers inherit SL.glm.trt_imm from this session (multisession workers would not)
future::plan(future::multicore, workers = 4)
run <- function(shift, mtp, trim = 0.999, lib = LMTP_LIB) {
  quiet(lmtp_tmle(wide, trt = A_NODES, outcome = Y_NODES, baseline = W_COLS, time_vary = L_NODES,
                  cens = C_NODES,                         # cens: 1 = still observed after day t
                  shift = shift, mtp = mtp, outcome_type = "survival", folds = FOLDS,
                  learners_outcome = lib, learners_trt = lib,
                  control = lmtp_control(.trim = trim, .learners_outcome_folds = SL_FOLDS,
                                         .learners_trt_folds = SL_FOLDS)))
}
t0 <- proc.time()[["elapsed"]]
f_nat <- run(NULL, FALSE)                       # the natural course, censoring removed
f_alw <- run(lmtp_shift_always, FALSE)          # static: mtp = FALSE is valid
f_res <- run(lmtp_shift_responsive, TRUE)       # reads the observed A_t: an MTP, mtp = TRUE
f_imm <- run(lmtp_shift_immobile, TRUE)
fits <- list(natural = f_nat, always = f_alw, responsive = f_res, immobile = f_imm)
theta <- sapply(fits, function(f) f$estimate@x); theta_se <- sapply(fits, function(f) f$estimate@std_error)
# contrasts policy minus natural, survival scale: negative = fewer injury-free
contr <- lapply(fits[-1], function(f) lmtp_contrast(f, ref = f_nat)$estimates)
cat(sprintf("lmtp (%.0f s): %s; %% injury-free\n", proc.time()[["elapsed"]] - t0,
            paste(sprintf("%s %.2f (SE %.2f)", names(theta), 100 * theta, 100 * theta_se), collapse = ", ")))
cat("lmtp contrasts (policy - natural; negative = fewer injury-free), per 100:",
    paste(sprintf("%s %s %s", names(contr), fmt_s(100 * sapply(contr, `[[`, "estimate")),
                  sapply(contr, function(k) fmt_ci(100 * k$conf.low, 100 * k$conf.high))), collapse = "; "), "\n")

# --- 3b. The same contrast with a main-effects library --------------------------------
# One treatment coefficient averages the effect over immobile and mobile days. Applied
# only on immobile days (where the true effect is large) it pulls the estimate toward
# zero; "always" is spared because the diluted coefficient is applied everywhere.
f_nat_main <- run(NULL, FALSE, lib = LMTP_LIB_MAIN)
f_imm_main <- run(lmtp_shift_immobile, TRUE, lib = LMTP_LIB_MAIN)
contr_main <- lmtp_contrast(f_imm_main, ref = f_nat_main)$estimates
cat(sprintf("main-effects library (SL.mean + SL.glm): immobile - natural %s %s per 100 vs %s with SL.glm.trt_imm; truth %s\n",
            fmt_s(100 * contr_main$estimate), fmt_ci(100 * contr_main$conf.low, 100 * contr_main$conf.high),
            fmt_s(100 * contr$immobile$estimate), fmt_s(100 * (truths["value", "immobile"] - truths["value", "natural"]))))

# --- 4. Cumulative weights and ESS by node ------------------------------------------
ws <- lapply(fits, weight_summary, ess_floor = ESS_FLOOR)
for (k in names(ws)) cat(sprintf("ESS by node, %-10s %s  (max weight %.1f, p99 %.1f%s)\n", k,
                                 paste(sprintf("%5.0f", ws[[k]]$ess_by_node), collapse = " "), ws[[k]]$max, ws[[k]]$p99,
                                 if (ws[[k]]$inconclusive) "; INCONCLUSIVE under the floor" else ""))
ess_min_always <- min(ws$always$ess_by_node)
cum_w <- function(f) t(apply(f$density_ratios, 1, cumprod))
ess_df <- do.call(rbind, lapply(names(fits), function(k)
  data.frame(panel = "ESS per node (all stays)", fit = k, node = SIM_DAYS, value = ws[[k]]$ess_by_node, q = "ESS")))
cw <- cum_w(f_alw)
wq_df <- do.call(rbind, lapply(c(median = 0.5, "90th pct" = 0.9, "99th pct" = 0.99, max = 1), function(p)
  data.frame(panel = "Cumulative weight, always fit", fit = "always", node = SIM_DAYS,
             value = apply(cw, 2, quantile, probs = p), q = NA)))
wq_df$q <- rep(c("median", "90th pct", "99th pct", "max"), each = 6)
fit_labels <- c(natural = "natural", always = "always", responsive = "responsive", immobile = "immobile days")
fit_cols <- c(natural = pbhlt_cols[["confoundergray"]], always = pbhlt_cols[["uteahred"]],
              responsive = pbhlt_cols[["exposureblue"]], immobile = pbhlt_cols[["outcomegreen"]])
ess_df$series <- fit_labels[ess_df$fit]; wq_df$series <- wq_df$q
plot_df <- rbind(ess_df, wq_df)
plot_df$panel <- factor(plot_df$panel, levels = c(ess_df$panel[1], wq_df$panel[1]))
plot_df$colour <- ifelse(plot_df$panel == ess_df$panel[1], fit_cols[plot_df$fit],
                         c(median = pbhlt_cols[["confoundergray"]], "90th pct" = pbhlt_cols[["exposureblue"]],
                           "99th pct" = pbhlt_cols[["accentorange"]], max = pbhlt_cols[["uteahred"]])[plot_df$q])
lab_df <- plot_df[plot_df$node == 6, ]
p_ess <- ggplot(plot_df, aes(node, value, group = series, colour = colour)) +
  geom_hline(data = data.frame(panel = factor(ess_df$panel[1], levels(plot_df$panel)), y = ESS_FLOOR * N_LMTP), aes(yintercept = y),
             linetype = "dashed", colour = pbhlt_cols[["confoundergray"]]) +
  geom_line(linewidth = 0.9) + geom_point(size = 2.2) +
  geom_text(data = lab_df, aes(label = series), hjust = -0.15, size = 3.6, show.legend = FALSE) +
  scale_colour_identity() +
  scale_x_continuous(breaks = SIM_DAYS, limits = c(1, 7.8)) +
  facet_wrap(~panel, scales = "free_y") +
  labs(title = "Positivity, cumulatively: the clever covariate is a product",
       subtitle = sprintf("ESS per node for the four lmtp fits (dashed: the %.0f%% floor); cumulative weight quantiles of the always fit",
                          100 * ESS_FLOOR),
       x = "decision day (node)", y = NULL) +
  theme_pbhlt()
save_fig(annotate_sim(p_ess, sprintf("%s stays, .trim = 0.999.", format(N_LMTP, big.mark = ","))), out_dir, "fig_L2_ess_by_node")

# --- 5. The trimming sensitivity ----------------------------------------------------
f_alw95 <- run(lmtp_shift_always, FALSE, trim = 0.95)
contr95 <- lmtp_contrast(f_alw95, ref = f_nat)$estimates
cat(sprintf("trim sensitivity: always minus natural %s per 100 at .trim = 0.95 (max weight %.1f) vs %s at 0.999 (max weight %.1f)\n",
            fmt_s(100 * contr95$estimate), weight_summary(f_alw95, ESS_FLOOR)$max,
            fmt_s(100 * contr$always$estimate), ws$always$max))
future::plan(future::sequential)

# --- 6. Estimates vs truth, on matching rows -----------------------------------------
row <- function(panel, label, est, lo, hi, truth, kind) data.frame(panel, label, est, lo, hi, truth, kind)
pt_panel <- "Point row: RD per 100, injury scale"
lg_panel <- "Longitudinal rows: % injury-free by day 7"
ct_panel <- "lmtp contrasts vs natural, per 100"
est_df <- rbind(
  row(pt_panel, "crude", 100 * crude_rd, NA, NA, 100 * truth_rd, "crude (expected biased)"),
  row(pt_panel, "TMLE", 100 * tmle_rd, 100 * tmle_ci[1], 100 * tmle_ci[2], 100 * truth_rd, "TMLE / lmtp"),
  row(lg_panel, "ltmle always", lt_always[["est"]], lt_always[["lo"]], lt_always[["hi"]], 100 * truths["value", "always"], "ltmle"),
  row(lg_panel, "ltmle Braden rule", lt_dyn[["est"]], lt_dyn[["lo"]], lt_dyn[["hi"]], 100 * truths["value", "dynamic"], "ltmle"),
  row(lg_panel, "ltmle never (exhibit)", lt_never[["est"]], lt_never[["lo"]], lt_never[["hi"]], NA, "positivity exhibit"),
  row(lg_panel, "lmtp natural", 100 * theta[["natural"]], 100 * f_nat$estimate@conf_int[1], 100 * f_nat$estimate@conf_int[2], 100 * truths["value", "natural"], "TMLE / lmtp"),
  row(lg_panel, "lmtp always", 100 * theta[["always"]], 100 * f_alw$estimate@conf_int[1], 100 * f_alw$estimate@conf_int[2], 100 * truths["value", "always"], "TMLE / lmtp"),
  row(lg_panel, "lmtp responsive", 100 * theta[["responsive"]], 100 * f_res$estimate@conf_int[1], 100 * f_res$estimate@conf_int[2], 100 * truths["value", "responsive"], "TMLE / lmtp"),
  row(lg_panel, "lmtp immobile days", 100 * theta[["immobile"]], 100 * f_imm$estimate@conf_int[1], 100 * f_imm$estimate@conf_int[2], 100 * truths["value", "immobile"], "TMLE / lmtp"),
  row(ct_panel, "always - natural", 100 * contr$always$estimate, 100 * contr$always$conf.low, 100 * contr$always$conf.high,
      100 * (truths["value", "always"] - truths["value", "natural"]), "TMLE / lmtp"),
  row(ct_panel, "responsive - natural", 100 * contr$responsive$estimate, 100 * contr$responsive$conf.low, 100 * contr$responsive$conf.high,
      100 * (truths["value", "responsive"] - truths["value", "natural"]), "TMLE / lmtp"),
  row(ct_panel, "immobile days - natural", 100 * contr$immobile$estimate, 100 * contr$immobile$conf.low, 100 * contr$immobile$conf.high,
      100 * (truths["value", "immobile"] - truths["value", "natural"]), "TMLE / lmtp"))
est_df$panel <- factor(est_df$panel, levels = c(pt_panel, lg_panel, ct_panel))
est_df$label <- factor(est_df$label, levels = rev(unique(est_df$label)))
# the never exhibit's interval can run to 0; the panel is clipped at 80 and the clipped end labelled
never_i <- which(est_df$label == "ltmle never (exhibit)")
clip_df <- NULL
if (est_df$lo[never_i] < 80) {
  clip_df <- data.frame(panel = est_df$panel[never_i], label = est_df$label[never_i], x = 80,
                        txt = sprintf("interval reaches %.0f", est_df$lo[never_i]))
  est_df$lo[never_i] <- 80
}
kind_cols <- c("crude (expected biased)" = pbhlt_cols[["confoundergray"]], "TMLE / lmtp" = pbhlt_cols[["exposureblue"]],
               ltmle = pbhlt_cols[["accentorange"]], "positivity exhibit" = pbhlt_cols[["uteahred"]])
kind_shapes <- c("crude (expected biased)" = 15, "TMLE / lmtp" = 16, ltmle = 17, "positivity exhibit" = 4)
p_est <- ggplot(est_df, aes(y = label)) +
  geom_errorbar(aes(xmin = lo, xmax = hi, colour = kind), width = 0.25, linewidth = 0.7, orientation = "y", na.rm = TRUE) +
  geom_point(aes(x = est, colour = kind, shape = kind), size = 3) +
  geom_point(aes(x = truth), shape = 18, size = 4, colour = pbhlt_cols[["outcomegreen"]], na.rm = TRUE) +
  { if (!is.null(clip_df)) geom_text(data = clip_df, aes(x = x, label = txt), hjust = -0.05, vjust = -0.9,
                                     size = 3, colour = pbhlt_cols[["uteahred"]]) } +
  scale_colour_manual(values = kind_cols) + scale_shape_manual(values = kind_shapes) +
  facet_wrap(~panel, scales = "free", ncol = 1) +
  labs(title = "Estimates (95% intervals) against the simulated truth (green diamonds)",
       subtitle = "Each estimator on its own estimand row; survival scale: negative = fewer injury-free",
       x = NULL, y = NULL) +
  theme_pbhlt(base_size = 12) + theme(legend.position = "none", panel.spacing.y = unit(0.6, "lines"))
save_fig(annotate_sim(p_est, sprintf("Point row %s stays; longitudinal rows %s stays; truth from re-simulation at n = %s.",
                                     format(nrow(pt), big.mark = ","), format(N_LMTP, big.mark = ","),
                                     format(N_TRUTH, big.mark = ",", scientific = FALSE))),
         out_dir, "fig_L2_estimates_vs_truth", width = 8, height = 5.3)   # fits the deck's half-width column with text below

# --- 7. Numbers, the bundle for C3, the self-check ------------------------------------
pct <- function(x) sprintf("%.1f", x)
write_numbers(file.path(out_dir, "numbers_L2.tex"), list(
  LtwoN = format(nrow(pt), big.mark = ","), LtwoNlmtp = format(N_LMTP, big.mark = ","),
  LtwoTmleRD = fmt_s(100 * tmle_rd), LtwoTmleCI = fmt_ci(100 * tmle_ci[1], 100 * tmle_ci[2]),
  LtwoTmleRR = sprintf("%.2f", tmle_rr), LtwoTruthPoint = fmt_s(100 * truth_rd), LtwoCrudeRD = fmt_s(100 * crude_rd),
  LtwoGmin = sprintf("%.3f", g_min), LtwoGpone = sprintf("%.3f", g_p01),
  LtwoTruthNatural = pct(100 * truths["value", "natural"]), LtwoTruthAlways = pct(100 * truths["value", "always"]),
  LtwoTruthDynamic = pct(100 * truths["value", "dynamic"]), LtwoTruthResponsive = pct(100 * truths["value", "responsive"]),
  LtwoTruthImmobile = pct(100 * truths["value", "immobile"]),
  LtwoLtmleNatural = pct(lt_natural[["est"]]), LtwoLtmleAlways = pct(lt_always[["est"]]),
  LtwoLtmleAlwaysCI = fmt_ci(lt_always[["lo"]], lt_always[["hi"]], 1), LtwoLtmleDynamic = pct(lt_dyn[["est"]]),
  LtwoLtmleNever = pct(lt_never[["est"]]), LtwoLtmleNeverCI = fmt_ci(lt_never[["lo"]], lt_never[["hi"]], 1),
  LtwoLmtpNatural = pct(100 * theta[["natural"]]), LtwoLmtpAlways = pct(100 * theta[["always"]]),
  LtwoLmtpResponsive = pct(100 * theta[["responsive"]]), LtwoLmtpImmobile = pct(100 * theta[["immobile"]]),
  LtwoContrastAlways = fmt_s(100 * contr$always$estimate),
  LtwoContrastAlwaysCI = fmt_ci(100 * contr$always$conf.low, 100 * contr$always$conf.high),
  LtwoContrastResponsive = fmt_s(100 * contr$responsive$estimate), LtwoContrastImmobile = fmt_s(100 * contr$immobile$estimate),
  LtwoEssMinAlways = sprintf("%d", round(ess_min_always)), LtwoWeightMaxAlways = sprintf("%.1f", ws$always$max),
  LtwoWeightPninetynine = sprintf("%.1f", ws$always$p99), LtwoTrimSens = fmt_s(100 * contr95$estimate),
  LtwoContrastImmobileMain = fmt_s(100 * contr_main$estimate),
  LtwoContrastImmobileMainCI = fmt_ci(100 * contr_main$conf.low, 100 * contr_main$conf.high),
  LtwoContrastImmobileCI = fmt_ci(100 * contr$immobile$conf.low, 100 * contr$immobile$conf.high),
  LtwoTruthContrastImmobile = fmt_s(100 * (truths["value", "immobile"] - truths["value", "natural"]))))

saveRDS(list(fits = fits, ids = ids, wide = wide, cfg = cfg,
             hash = sum(wide$age) + sum(wide$braden_1) + sum(wide$A_1) + sum(wide$Y_7, na.rm = TRUE),
             seed = 7115, truth = truths), file.path(out_dir, "lmtp_bundle.rds"))

# Consistent estimators must sit within 3 SE of the truth on their own row; crude is
# sign-checked only; the never regime is an exhibit and is not gated.
checks <- rbind(
  data.frame(what = "TMLE RD vs truth_point (per 100)", est = 100 * tmle_rd, truth = 100 * truth_rd, se = 100 * tmle_se),
  data.frame(what = "ltmle always vs truth_policy (%)", est = lt_always[["est"]], truth = 100 * truths["value", "always"], se = lt_always[["se"]]),
  data.frame(what = "ltmle Braden rule vs truth_policy (%)", est = lt_dyn[["est"]], truth = 100 * truths["value", "dynamic"], se = lt_dyn[["se"]]),
  do.call(rbind, lapply(names(fits), function(k) data.frame(
    what = sprintf("lmtp %s vs truth_policy (%%)", k), est = 100 * theta[[k]], truth = 100 * truths["value", k], se = 100 * theta_se[[k]]))),
  do.call(rbind, lapply(names(contr), function(k) data.frame(
    what = sprintf("lmtp %s - natural (per 100)", k), est = 100 * contr[[k]]$estimate,
    truth = 100 * (truths["value", k] - truths["value", "natural"]), se = 100 * contr[[k]]$std.error))))
checks$z <- (checks$est - checks$truth) / checks$se
# a compatibility check, not proof of recovery: finite estimate, finite positive SE, |z| < 3
checks$ok <- is.finite(checks$est) & is.finite(checks$se) & checks$se > 0 & abs(checks$z) < 3
for (i in seq_len(nrow(checks)))
  cat(sprintf("%-4s %-40s est %7.2f  truth %7.2f  SE %5.2f  z %+5.2f\n", if (checks$ok[i]) "PASS" else "FAIL",
              checks$what[i], checks$est[i], checks$truth[i], checks$se[i], checks$z[i]))
cat(sprintf("info crude RD %s vs truth %s per 100: %s\n", fmt_s(100 * crude_rd), fmt_s(100 * truth_rd),
            if (sign(crude_rd) != sign(truth_rd)) "opposite sign, expected biased (confounding by indication)" else "same sign"))
cat(sprintf("info ltmle natural (g-computation at the observed A) %.2f vs truth %.2f: reported, not gated\n",
            lt_natural[["est"]], 100 * truths["value", "natural"]))
cat(sprintf("info main-effects library, immobile - natural %s vs truth %s per 100: expected biased (cannot represent the modification)\n",
            fmt_s(100 * contr_main$estimate), fmt_s(100 * (truths["value", "immobile"] - truths["value", "natural"]))))
cat(sprintf("info never regime excluded from the self-check (estimate %.1f%%, %d cumulative g below the bound)\n", lt_never[["est"]], never_hits))
elapsed <- proc.time()[["elapsed"]] - t_start
time_ok <- !full || elapsed <= 360
cat(sprintf("%-4s elapsed %.0f s%s\n", if (time_ok) "PASS" else "FAIL", elapsed, if (full) " (budget 360)" else ""))
ok <- all(checks$ok) && time_ok
cat(if (ok) "SELF-CHECK: PASS\n" else "SELF-CHECK: FAIL\n")
if (!ok) quit(status = 1)

# Expected output (Rscript L2_tmle_ltmle_lmtp.R full; times and the last digit vary with the machine and BLAS):
# == L2 (full): n = 5000, longitudinal subsample 3000, seed 7115 ==
# point frame: 4708 landmark stays, A prevalence 0.677, injury by day 7 0.077
# crude RD +1.47, TMLE RD -0.86 (-2.68, 0.96) (SE 0.93), RR 0.90, g1W in [0.401, 0.938], p01 0.445; truth RD -2.11 (MC SE 0.09), per 100
# truth, % injury-free by day 7 (censoring removed): natural 91.02; always 92.03; dynamic 89.79; responsive 91.70; immobile 91.99 
# ltmle (13 s): always 91.33 (SE 1.29), Braden rule 86.75 (SE 6.23), natural by g-computation 90.98; % injury-free
# ltmle never (positivity exhibit, not an estimand): 92.91% injury-free, SE 33.37, CI (27.5, 100.0); cumulative g under the 0.01 bound on 12254 stay-nodes, smallest 1.5e-07
# lmtp (31 s): natural 91.13 (SE 0.58), always 91.61 (SE 1.28), responsive 91.91 (SE 0.58), immobile 92.42 (SE 0.60); % injury-free
# lmtp contrasts (policy - natural; negative = fewer injury-free), per 100: always +0.48 (-1.75, 2.70); responsive +0.78 (0.33, 1.23); immobile +1.29 (0.62, 1.95) 
# main-effects library (SL.mean + SL.glm): immobile - natural +0.27 (-0.03, 0.57) per 100 vs +1.29 with SL.glm.trt_imm; truth +0.97
# ESS by node, natural     2806  2594  2387  2205  1991  1808  (max weight 3.2, p99 2.4)
# ESS by node, always      1775  1217   802   526   331   199  (max weight 87.9, p99 17.7)
# ESS by node, responsive  2661  2397  2138  1908  1697  1511  (max weight 6.1, p99 3.5)
# ESS by node, immobile    2572  2273  2011  1779  1558  1374  (max weight 4.3, p99 3.0)
# trim sensitivity: always minus natural +0.16 per 100 at .trim = 0.95 (max weight 53.9) vs +0.48 at 0.999 (max weight 87.9)
# PASS TMLE RD vs truth_point (per 100)         est   -0.86  truth   -2.11  SE  0.93  z +1.35
# PASS ltmle always vs truth_policy (%)         est   91.33  truth   92.03  SE  1.29  z -0.54
# PASS ltmle Braden rule vs truth_policy (%)    est   86.75  truth   89.79  SE  6.23  z -0.49
# PASS lmtp natural vs truth_policy (%)         est   91.13  truth   91.02  SE  0.58  z +0.19
# PASS lmtp always vs truth_policy (%)          est   91.61  truth   92.03  SE  1.28  z -0.33
# PASS lmtp responsive vs truth_policy (%)      est   91.91  truth   91.70  SE  0.58  z +0.36
# PASS lmtp immobile vs truth_policy (%)        est   92.42  truth   91.99  SE  0.60  z +0.71
# PASS lmtp always - natural (per 100)          est    0.48  truth    1.01  SE  1.13  z -0.47
# PASS lmtp responsive - natural (per 100)      est    0.78  truth    0.68  SE  0.23  z +0.43
# PASS lmtp immobile - natural (per 100)        est    1.29  truth    0.97  SE  0.34  z +0.93
# info crude RD +1.47 vs truth -2.11 per 100: opposite sign, expected biased (confounding by indication)
# info ltmle natural (g-computation at the observed A) 90.98 vs truth 91.02: reported, not gated
# info main-effects library, immobile - natural +0.27 vs truth +0.97 per 100: expected biased (cannot represent the modification)
# info never regime excluded from the self-check (estimate 92.9%, 12254 cumulative g below the bound)
# PASS elapsed 82 s (budget 360)
# SELF-CHECK: PASS
