# PBHLT 7115 Clinical Arc, C3 "Who Responds?": point-treatment heterogeneity on
# the simulated ICU (the core script; the longitudinal extensions live in
# L3_heterogeneity_extended.R and ADD their macros to the same numbers file).
#
# Run (from this folder):  Rscript L3_heterogeneity.R full | smoke | none
#   full   n = 5,000 stays, effect_mode = "immobile_only" (turning protects only
#          on immobile days, so heterogeneity is REAL here); also runs the same
#          stays with the effect switched off ("none") when the budget allows,
#          for the modifier-vs-none panels and the \LthreeNone* macros
#   smoke  n = 800, the API check (< 1 min)
#   none   effect_mode = "none": the instructor's null world, outputs to ../figures/none/
# Outputs: ../figures/<cfg>/fig_L3_{cate_by_mobility,toc,vte,tevim}.png and
#          ../figures/<cfg>/numbers_L3.tex (merged with whatever the extended
#          script has already written there)
#
# What it does, on the point row (landmark stays, A = A_1, Y = injury by day 7):
#   1. causal_forest (grf): the doubly robust ATE against truth_point, the
#      omnibus calibration test, the best linear projection, variable importance,
#      the CATE histogram by baseline mobility with the oracle CATE overlaid
#   2. RATE (AUTOC and QINI) on honest halves, both directions, with the benefit
#      orientation stated: on the injury scale a LOWER CATE is MORE benefit, so
#      "prioritise by predicted benefit" ranks by -CATE
#   3. the didactic VTE ladder: naive var(tau-hat), noise-corrected, the one-step
#      from the SS-B machinery with its influence-function CI, and the oracle VTE
#      from truth_cate() with its Monte Carlo SE
#   4. TE-VIM by the PUBLISHED Algorithm SS-B of Hines, Diaz-Ordaz and
#      Vansteelandt (2025) with nested cross-fitting (ss_b_nested below): for
#      each validation fold k the pseudo-outcome nuisances, the full-V CATE
#      regression and the reduced regressions are trained without fold k, and
#      the reduced regressions' TARGETS (tau-hat on the training folds) come from
#      inner cross-fits that also excluded fold k.  The pseudo-outcome is our
#      own AIPW score from those cross-fitted nuisances (grf's get_scores()
#      would use out-of-bag, not out-of-fold, nuisances).  The normalised share
#      psi_s = theta_s / VTE is reported ONLY when the VTE's lower 95% bound is
#      above zero; otherwise the words "not estimable".
#   5. the guard's unit test on controlled inputs
#
# Self-check rule (README): the forest ATE must lie within 3 SE of the point-row
# truth; the oracle VTE must be > 0 under immobile_only and 0 under none; the
# normalisation guard must behave on controlled inputs. RATE, the calibration
# test and the one-step VTE bound are statistical demonstrations: reported with
# their uncertainty, never gated on one sample (the calibration note: even the
# planted modifier does not bound the one-step VTE away from zero at n = 5,000).
# Budget: 5 minutes for the full run (the script fails itself over 6).

t0 <- proc.time()[["elapsed"]]
args <- commandArgs(trailingOnly = TRUE)
CFG <- if (length(args)) args[1] else "full"
if (!CFG %in% c("full", "smoke", "none")) stop("usage: Rscript L3_heterogeneity.R full | smoke | none")

suppressPackageStartupMessages({ library(grf); library(ggplot2) })

script_dir <- local({
  a <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(a)) dirname(normalizePath(sub("^--file=", "", a[1]))) else getwd()
})
source(file.path(script_dir, "..", "..", "clinical-arc-shared", "sim_icu.R"))
source(file.path(script_dir, "..", "..", "clinical-arc-shared", "pbhlt_plot.R"))
OUT <- normalizePath(file.path(script_dir, "..", "figures", CFG), mustWork = FALSE)
dir.create(OUT, recursive = TRUE, showWarnings = FALSE)

set.seed(7115)
SEED    <- 7115L
THREADS <- max(1L, parallel::detectCores() - 2L)
N       <- if (CFG == "smoke") 800L else 30000L   # about the real cohort's size: where a modifier of this size becomes detectable
EFFECT  <- if (CFG == "none") "none" else "immobile_only"
N_TREES <- 500L
K_SSB   <- 3L      # SS-B folds
R_BOOT  <- 200L    # RATE bootstrap replicates
K_TRUTH <- 50L     # truth_cate replicates
BUDGET_MIN <- 6
X_COLS  <- c(W_COLS, paste0(L_COLS, "_1"))   # truth_cate's conditioning set: W and the day-1 record
MODIFIERS <- c("mobility0", "braden0", "map0", "vent0", "vaso0", "labn0")
# each group holds its baseline variables AND the matching day-1 record, so dropping a
# group removes that information entirely (age and female stay in every model)
GROUPS <- list(mobility = c("mobility0", "braden0", "braden_1", "immobile_1"),
               physiology = c("map0", "vent0", "vaso0", "map_1"),
               intensity = c("labn0", "labn_1"))
elapsed_min <- function() (proc.time()[["elapsed"]] - t0) / 60
cat(sprintf("L3 core: cfg=%s n=%d effect=%s trees=%d threads=%d\n", CFG, N, EFFECT, N_TREES, THREADS))

checks <- list()
check <- function(name, ok, detail) {
  checks[[name]] <<- isTRUE(ok)
  cat(sprintf("CHECK %-4s %s: %s\n", if (isTRUE(ok)) "PASS" else "FAIL", name, detail))
}

# --- Numbers file: merge with what is already there -----------------------------------
# The extended script writes the longitudinal macros to the same numbers_L3.tex;
# whichever script runs second keeps the other's lines.
read_numbers <- function(path) {
  if (!file.exists(path)) return(list())
  l <- readLines(path); m <- regmatches(l, regexec("^\\\\renewcommand\\{\\\\([A-Za-z]+)\\}\\{(.*)\\}$", l))
  m <- Filter(function(x) length(x) == 3, m)
  setNames(lapply(m, function(x) gsub("\\\\%", "%", x[3])), vapply(m, `[`, "", 2))
}
write_numbers_merged <- function(path, values) {
  old <- read_numbers(path); old[names(values)] <- values
  write_numbers(path, old)
}

# --- The normalisation guard (shared by the unit test and the analysis) ----------------
#' Unscaled TE-VIM theta_s with influence-function SEs, the one-step VTE with
#' its CI, and the normalised share psi_s = theta_s / VTE with its delta-method
#' influence function ONLY when the VTE's lower 95% bound is above zero.
normalise_tevim <- function(theta_i, vte_i, z = qnorm(0.975)) {
  n <- length(vte_i)
  theta <- colMeans(theta_i); se <- apply(theta_i, 2, sd) / sqrt(n)
  vte <- mean(vte_i); vte_se <- sd(vte_i) / sqrt(n); lo <- vte - z * vte_se
  bounded <- is.finite(lo) && lo > 0
  psi <- psi_se <- rep(NA_real_, ncol(theta_i)); names(psi) <- names(psi_se) <- colnames(theta_i)
  if (bounded) {
    psi <- theta / vte
    psi_if <- (theta_i - outer(vte_i, psi)) / vte      # d(theta/vte): (theta_i - psi vte_i) / vte
    psi_se <- apply(psi_if, 2, sd) / sqrt(n)
  }
  list(theta = theta, se = se, ci_lo = theta - z * se, ci_hi = theta + z * se,
       vte = vte, vte_se = vte_se, vte_ci = c(lo, vte + z * vte_se),
       psi = psi, psi_se = psi_se, psi_ci_lo = psi - z * psi_se, psi_ci_hi = psi + z * psi_se,
       status = if (bounded) "estimable" else "not estimable")
}

# --- Algorithm SS-B with nested cross-fitting --------------------------------------------
#' For K folds. For each validation fold k, with T = the other folds:
#'   (a) a causal forest and two regression forests (E[Y|V], E[A|V]) on T give
#'       tau-hat(V) and the AIPW pseudo-outcome phi on fold k;
#'   (b) INNER cross-fitting on T: the fold labels of T serve as inner folds,
#'       so every unit of T gets a tau-hat from a causal forest that saw
#'       neither fold k nor the unit's own inner fold;
#'   (c) for each group s a regression forest of those out-of-fold tau-hats on
#'       V without the group, trained on T, predicted on fold k.
#' theta_s(i) = (phi - tau_minus_s)^2 - (phi - tau_hat)^2 and
#' vte(i) = (phi - mean(phi))^2 - (phi - tau_hat)^2 are then averages over
#' every fold's validation units, with sd / sqrt(n) as the IF standard error.
ss_b_nested <- function(X, Y, A, groups, K = K_SSB, seed = SEED) {
  n <- nrow(X)
  set.seed(seed); fold <- sample(rep(seq_len(K), length.out = n))
  cf <- function(idx, s) causal_forest(X[idx, , drop = FALSE], Y[idx], A[idx], num.trees = N_TREES,
                                       honesty = TRUE, seed = s, num.threads = THREADS)
  rf <- function(Xtr, ytr, s) regression_forest(Xtr, ytr, num.trees = N_TREES, honesty = TRUE,
                                                seed = s, num.threads = THREADS)
  phi <- tau_hat <- rep(NA_real_, n)
  tau_minus <- matrix(NA_real_, n, length(groups), dimnames = list(NULL, names(groups)))
  for (k in seq_len(K)) {
    tr <- which(fold != k); va <- which(fold == k)
    f_tau <- cf(tr, seed + k)
    f_m <- rf(X[tr, , drop = FALSE], Y[tr], seed + 10L + k)
    f_e <- rf(X[tr, , drop = FALSE], A[tr], seed + 20L + k)
    tau_va <- predict(f_tau, X[va, , drop = FALSE])$predictions
    m_va <- predict(f_m, X[va, , drop = FALSE])$predictions
    e_va <- pmin(pmax(predict(f_e, X[va, , drop = FALSE])$predictions, 0.01), 0.99)
    # the AIPW score in grf's get_scores() form, every nuisance trained without fold k
    phi[va] <- tau_va + (A[va] - e_va) / (e_va * (1 - e_va)) * (Y[va] - m_va - (A[va] - e_va) * tau_va)
    tau_hat[va] <- tau_va
    inner <- fold[tr]; tau_oof <- rep(NA_real_, length(tr))
    for (j in unique(inner)) {
      f_j <- cf(tr[inner != j], seed + 100L * k + j)
      tau_oof[inner == j] <- predict(f_j, X[tr[inner == j], , drop = FALSE])$predictions
    }
    for (s in seq_along(groups)) {
      keep <- setdiff(colnames(X), groups[[s]])
      f_s <- rf(X[tr, keep, drop = FALSE], tau_oof, seed + 1000L * k + s)
      tau_minus[va, s] <- predict(f_s, X[va, keep, drop = FALSE])$predictions
    }
  }
  full_loss <- (phi - tau_hat)^2
  theta_i <- (phi - tau_minus)^2 - full_loss
  vte_i <- (phi - mean(phi))^2 - full_loss
  stopifnot(all(is.finite(theta_i)), all(is.finite(vte_i)))
  list(phi = phi, tau_hat = tau_hat, theta_i = theta_i, vte_i = vte_i, fold = fold)
}

# --- One world: simulate, forest, RATE, VTE ladder, TE-VIM ------------------------------
run_world <- function(effect_mode) {
  sim <- sim_icu(N, SEED, effect_mode = effect_mode)
  pt <- to_point(sim)
  X <- as.matrix(pt[, X_COLS]); Y <- pt$Y; A <- pt$A; n <- nrow(pt)
  cat(sprintf("\n== world %s: %d landmark stays, %d turned on day 1, %d injuries by day 7\n",
              effect_mode, n, sum(A), sum(Y)))

  # 1. the full forest
  forest <- causal_forest(X, Y, A, num.trees = N_TREES, honesty = TRUE, seed = SEED, num.threads = THREADS)
  tau <- predict(forest, estimate.variance = TRUE)
  ate <- average_treatment_effect(forest, target.sample = "all")
  calib <- test_calibration(forest)
  blp <- best_linear_projection(forest, X[, MODIFIERS])
  imp <- setNames(variable_importance(forest)[, 1], colnames(X))
  cat(sprintf("forest ATE %+.2f per 100 (SE %.2f); calibration mean %.2f (p %.3f), differential %.2f (p %.3f)\n",
              100 * ate[["estimate"]], 100 * ate[["std.err"]], calib[1, 1], calib[1, 4], calib[2, 1], calib[2, 4]))
  cat("best linear projection of the CATE (per 100 per unit):\n")
  print(round(cbind(estimate = 100 * blp[, 1], se = 100 * blp[, 2], t = blp[, 3]), 3))
  cat("variable importance (split frequency):", paste(names(sort(imp, decreasing = TRUE))[1:4], collapse = " > "), "\n")
  # The pre-specified subgroup contrast, doubly robust (the forest's AIPW on a
  # subset): what the planted modifier looks like when you know where to look.
  imm <- pt$immobile_1 == 1
  sub <- sapply(list(immobile = which(imm), mobile = which(!imm)), function(s) average_treatment_effect(forest, subset = s))
  sub_gap <- sub["estimate", "immobile"] - sub["estimate", "mobile"]; sub_se <- sqrt(sum(sub["std.err", ]^2))
  cat(sprintf("DR subgroup ATE: immobile on day 1 %+.2f (SE %.2f), mobile %+.2f (SE %.2f); gap %+.2f per 100 (SE %.2f, z %.1f)\n",
              100 * sub["estimate", "immobile"], 100 * sub["std.err", "immobile"], 100 * sub["estimate", "mobile"],
              100 * sub["std.err", "mobile"], 100 * sub_gap, 100 * sub_se, sub_gap / sub_se))

  # the truths on the CATE / point rows
  tp <- sapply(0:1, truth_point, effect_mode = effect_mode)
  rd_true <- tp["value", 2] - tp["value", 1]; rd_mc_se <- sqrt(sum(tp["mc_se", ]^2))
  tc <- truth_cate(pt, K = K_TRUTH, effect_mode = effect_mode)
  cat(sprintf("truth: point-row RD %+.2f per 100 (MC SE %.2f); oracle VTE %.2f x 1e-4 (MC SE %.2f), oracle ATE %+.2f\n",
              100 * rd_true, 100 * rd_mc_se, 1e4 * tc$vte, 1e4 * tc$vte_mc_se, 100 * tc$ate))

  # 2. RATE on honest halves, both directions.  Benefit orientation: the forest
  # is fitted on the INJURY outcome, so its CATE and its doubly robust scores
  # are on the injury scale (negative = benefit).  "Prioritise the most
  # protected" is priorities = -CATE, and the evaluation scores must be on the
  # SAME benefit scale, DR.scores = -get_scores(f_ev): then TOC(q) =
  # E[benefit | top q] - E[benefit] and AUTOC > 0 means the top of the ranking
  # benefits more than average.  (Ranking by -CATE but scoring on the injury
  # scale would flip the sign.)  A significantly negative AUTOC would mean the
  # supplied ordering runs the wrong way, not "no heterogeneity".
  set.seed(SEED); half <- sample(rep(1:2, length.out = n))
  rate <- list()
  for (h in 1:2) {
    tr <- half == h; ev <- !tr
    f_tr <- causal_forest(X[tr, ], Y[tr], A[tr], num.trees = N_TREES, honesty = TRUE, seed = SEED + h, num.threads = THREADS)
    f_ev <- causal_forest(X[ev, ], Y[ev], A[ev], num.trees = N_TREES, honesty = TRUE, seed = SEED + 10L + h, num.threads = THREADS)
    prio <- -predict(f_tr, X[ev, ])$predictions          # benefit = -CATE on the injury scale
    benefit_scores <- -get_scores(f_ev)                   # the evaluation forest's AIPW scores, benefit-oriented
    for (target in c("AUTOC", "QINI")) {
      r <- rank_average_treatment_effect.fit(DR.scores = benefit_scores, priorities = prio, target = target, R = R_BOOT)
      rate[[paste(h, target)]] <- list(train_half = h, target = target, estimate = r$estimate, se = r$std.err,
                                       z = r$estimate / r$std.err, toc = r$TOC)
      cat(sprintf("RATE %s, half %d ranks half %d: %+.4f (SE %.4f, z %.1f)\n", target, h, 3 - h, r$estimate, r$std.err, r$estimate / r$std.err))
    }
  }

  # 4. TE-VIM by nested SS-B (the one-step VTE for step 3 comes from the same object)
  ssb <- ss_b_nested(X, Y, A, GROUPS)
  tv <- normalise_tevim(ssb$theta_i, ssb$vte_i)
  cat(sprintf("TE-VIM theta (x 1e-4): %s; one-step VTE %.2f (95%% CI %.2f, %.2f) x 1e-4; share: %s\n",
              paste(sprintf("%s %+.2f (SE %.2f)", names(tv$theta), 1e4 * tv$theta, 1e4 * tv$se), collapse = ", "),
              1e4 * tv$vte, 1e4 * tv$vte_ci[1], 1e4 * tv$vte_ci[2],
              if (tv$status == "estimable") paste(sprintf("%s %.0f%%", names(tv$psi), 100 * tv$psi), collapse = ", ") else tv$status))

  # 3. the VTE ladder
  vte <- c(naive = var(tau$predictions),
           corrected = max(0, var(tau$predictions) - mean(tau$variance.estimates)),
           onestep = tv$vte, oracle = tc$vte)
  cat(sprintf("VTE ladder (x 1e-4): naive %.2f, noise-corrected %.2f, one-step %.2f, oracle %.2f\n", 1e4 * vte[1], 1e4 * vte[2], 1e4 * vte[3], 1e4 * vte[4]))

  list(effect_mode = effect_mode, pt = pt, n = n, forest = forest, tau = tau, ate = ate, calib = calib, blp = blp, imp = imp,
       sub = sub, sub_gap = sub_gap, sub_se = sub_se,
       rd_true = rd_true, rd_mc_se = rd_mc_se, tc = tc, rate = rate, ssb = ssb, tv = tv, vte = vte)
}

# --- Figures ---------------------------------------------------------------------------
BASE <- 17   # the deck shows these at a third of the frame height: large type
MOB_COLS <- setNames(pbhlt_cols[c("uteahred", "accentorange", "confoundergray", "exposureblue")],
                     c("1 (bedfast)", "2", "3", "4 (walks)"))
sim_note <- function(w) sprintf("n = %s landmark stays, effect = %s, seed 7115", format(w$n, big.mark = ","), w$effect_mode)
sim_note_worlds <- function(worlds) sprintf("n = %s landmark stays, seed 7115; %s (the none world: the same stays, every turning effect off)",
                                            format(worlds[[1]]$n, big.mark = ","), paste(sapply(worlds, `[[`, "effect_mode"), collapse = " vs "))
world_label <- function(x) factor(x, levels = c("immobile_only", "none"), labels = c("planted modifier (immobile_only)", "effect = none"))

fig_cate <- function(w) {
  mob <- factor(w$pt$mobility0, levels = 1:4, labels = names(MOB_COLS))
  d <- data.frame(cate = 100 * w$tau$predictions, mob = mob)
  truth <- data.frame(mob = names(MOB_COLS),
                      cate = 100 * tapply(w$tc$cate, factor(w$pt$mobility0, levels = 1:4), mean))
  p <- ggplot(d, aes(cate, fill = mob)) +
    geom_histogram(bins = 40, colour = "white", linewidth = 0.2) +
    geom_vline(data = truth, aes(xintercept = cate, colour = mob), linetype = "dashed", linewidth = 1.1, show.legend = FALSE) +
    scale_fill_manual(values = MOB_COLS) + scale_colour_manual(values = MOB_COLS) +
    labs(title = "Forest CATEs by baseline mobility (injury scale)",
         subtitle = sprintf("bars: forest predictions; dashed: oracle mean CATE per level (truth_cate)\nDR contrast immobile vs mobile on day 1: %+.1f per 100 (SE %.1f)",
                            100 * w$sub_gap, 100 * w$sub_se),
         x = "estimated effect of turning on day 1 (per 100; negative = fewer injuries)", y = "stays") +
    theme_pbhlt(BASE) + guides(fill = guide_legend(nrow = 1))
  annotate_sim(p, sim_note(w))
}

fig_toc <- function(worlds) {
  d <- do.call(rbind, lapply(worlds, function(w) do.call(rbind, lapply(w$rate, function(r) {
    if (r$target != "AUTOC") return(NULL)
    data.frame(world = w$effect_mode, half = sprintf("half %s ranks half %s", c("A", "B")[r$train_half], c("B", "A")[r$train_half]),
               q = r$toc$q, est = 100 * r$toc$estimate, se = 100 * r$toc$std.err)
  }))))
  d$world <- world_label(d$world)
  p <- ggplot(d, aes(q, est, colour = half, fill = half)) +
    geom_hline(yintercept = 0, colour = pbhlt_cols[["confoundergray"]]) +
    geom_ribbon(aes(ymin = est - 1.96 * se, ymax = est + 1.96 * se), alpha = 0.15, colour = NA) +
    geom_line(linewidth = 1.2) + geom_point(size = 2.5) +
    facet_wrap(~ world) +
    scale_colour_manual(values = unname(pbhlt_cols[c("uteahred", "exposureblue")])) +
    scale_fill_manual(values = unname(pbhlt_cols[c("uteahred", "exposureblue")])) +
    labs(title = "TOC: benefit among the top q by predicted benefit, minus the average benefit",
         subtitle = "priorities = -CATE and scores = -AIPW score (benefit orientation on the injury scale)\nhonest halves, both ways; AUTOC = the area under the curve",
         x = "fraction treated first, q", y = "benefit (injury reduction) per 100") +
    theme_pbhlt(BASE)
  annotate_sim(p, if (length(worlds) > 1) sim_note_worlds(worlds) else sim_note(worlds[[1]]))
}

fig_vte <- function(w) {
  z <- qnorm(0.975)
  d <- data.frame(what = factor(c("naive\nvar(tau-hat)", "noise-\ncorrected", "one-step\n(IF 95% CI)", "oracle\n(MC band)"),
                                levels = c("naive\nvar(tau-hat)", "noise-\ncorrected", "one-step\n(IF 95% CI)", "oracle\n(MC band)")),
                  value = 1e4 * w$vte,
                  lo = 1e4 * c(NA, NA, w$tv$vte_ci[1], w$tc$vte - z * w$tc$vte_mc_se),
                  hi = 1e4 * c(NA, NA, w$tv$vte_ci[2], w$tc$vte + z * w$tc$vte_mc_se))
  cols <- unname(pbhlt_cols[c("confoundergray", "confoundergray", "exposureblue", "outcomegreen")])
  p <- ggplot(d, aes(what, value, fill = what)) +
    geom_hline(yintercept = 0, colour = pbhlt_cols[["confoundergray"]]) +
    geom_col(width = 0.6) +
    geom_errorbar(aes(ymin = lo, ymax = hi), width = 0.2, linewidth = 1, na.rm = TRUE) +
    geom_text(aes(y = ifelse(is.na(hi), pmax(value, 0), hi), label = sprintf("%.2f", value)), vjust = -0.6, size = BASE / 3.2) +
    scale_y_continuous(expand = expansion(mult = c(0.05, 0.15))) +
    scale_fill_manual(values = cols, guide = "none") +
    labs(title = "Four readings of the variance of the treatment effect",
         subtitle = sprintf("x 1e-4; one-step 95%% CI (%.2f, %.2f) %s zero; oracle %.2f (Monte Carlo SE %.2f)",
                            1e4 * w$tv$vte_ci[1], 1e4 * w$tv$vte_ci[2], if (w$tv$vte_ci[1] > 0) "clears" else "covers",
                            1e4 * w$tc$vte, 1e4 * w$tc$vte_mc_se),
         x = NULL, y = "VTE x 1e-4") +
    theme_pbhlt(BASE)
  annotate_sim(p, sim_note(w))
}

fig_tevim <- function(worlds) {
  strip <- function(w) sprintf("%s\nVTE 95%% CI (%.1f, %.1f): %s", as.character(world_label(w$effect_mode)),
                               1e4 * w$tv$vte_ci[1], 1e4 * w$tv$vte_ci[2],
                               if (w$tv$status == "estimable") sprintf("estimable (mobility %.0f%%)", 100 * w$tv$psi[["mobility"]]) else "not estimable")
  d <- do.call(rbind, lapply(worlds, function(w) data.frame(
    world = strip(w), group = names(w$tv$theta), theta = 1e4 * w$tv$theta, lo = 1e4 * w$tv$ci_lo, hi = 1e4 * w$tv$ci_hi)))
  d$group <- factor(d$group, levels = rev(names(GROUPS)))
  d$world <- factor(d$world, levels = sapply(worlds, strip))
  p <- ggplot(d, aes(theta, group)) +
    geom_vline(xintercept = 0, colour = pbhlt_cols[["confoundergray"]]) +
    geom_errorbar(aes(xmin = lo, xmax = hi), width = 0.25, linewidth = 1, colour = pbhlt_cols[["exposureblue"]], orientation = "y") +
    geom_point(size = 4, colour = pbhlt_cols[["uteahred"]]) +
    facet_wrap(~ world, scales = "free_x") +
    labs(title = "TE-VIM: unscaled theta_s by covariate group (nested SS-B)",
         subtitle = "x 1e-4 with IF 95% CI; groups: mobility = {mobility0, braden0, braden_1, immobile_1},\nphysiology = {map0, vent0, vaso0, map_1}, intensity = {labn0, labn_1}; the share needs a VTE lower bound > 0",
         x = "theta_s x 1e-4 (loss increase when the group is dropped)", y = NULL) +
    theme_pbhlt(BASE)
  annotate_sim(p, if (length(worlds) > 1) sim_note_worlds(worlds) else sim_note(worlds[[1]]))
}

# --- 5. The guard's unit test on controlled inputs -----------------------------------------
cat("\n== guard unit test (controlled inputs, n = 2,000)\n")
set.seed(1)
m <- 2000L
theta_test <- cbind(a = rnorm(m, 2, 1), b = rnorm(m, 0.5, 1))
g_cover <- normalise_tevim(theta_test, rnorm(m, 0, 1))          # VTE interval covers zero
g_clear <- normalise_tevim(theta_test, rnorm(m, 5, 1))          # VTE bounded away from zero
cat(sprintf("VTE interval (%.3f, %.3f) covering zero -> status '%s', psi = %s\n",
            g_cover$vte_ci[1], g_cover$vte_ci[2], g_cover$status, paste(g_cover$psi, collapse = ", ")))
cat(sprintf("VTE interval (%.3f, %.3f) above zero    -> status '%s', psi_a = %.3f (95%% CI %.3f, %.3f), psi_b = %.3f\n",
            g_clear$vte_ci[1], g_clear$vte_ci[2], g_clear$status, g_clear$psi[["a"]], g_clear$psi_ci_lo[["a"]], g_clear$psi_ci_hi[["a"]], g_clear$psi[["b"]]))
check("guard: interval covering zero -> not estimable", g_cover$status == "not estimable" && all(is.na(g_cover$psi)), g_cover$status)
check("guard: bound above zero -> share with CI",
      g_clear$status == "estimable" && abs(g_clear$psi[["a"]] - 0.4) < 0.05 && is.finite(g_clear$psi_se[["a"]]) &&
        g_clear$psi_ci_lo[["a"]] < g_clear$psi[["a"]] && g_clear$psi_ci_hi[["a"]] > g_clear$psi[["a"]],
      sprintf("psi_a %.3f (expected 0.40), CI width %.3f", g_clear$psi[["a"]], g_clear$psi_ci_hi[["a"]] - g_clear$psi_ci_lo[["a"]]))

# --- The main world ------------------------------------------------------------------------
main <- run_world(EFFECT)
cat(sprintf("main world done at %.1f min\n", elapsed_min()))
worlds <- list(main)

# The null world inside the full run (same stays, same luck, every T -> Y path
# off) for the modifier-vs-none panels and the \LthreeNone* macros, budget
# permitting; the `none` configuration IS the null world and skips this.
none <- NULL
if (CFG == "full" && elapsed_min() < 2.6) {
  none <- run_world("none")
  worlds <- list(main, none)
  cat(sprintf("inner none world done at %.1f min\n", elapsed_min()))
} else if (CFG == "full") {
  cat("budget: the inner none world is skipped; \\LthreeNone* macros read 'see the none run'\n")
}
none_src <- if (CFG == "none") main else none

# --- Self-checks on the main world ------------------------------------------------------------
se_ate <- sqrt(main$ate[["std.err"]]^2 + main$rd_mc_se^2)
check("forest ATE within 3 SE of truth_point RD", abs(main$ate[["estimate"]] - main$rd_true) < 3 * se_ate,
      sprintf("forest %+.2f vs truth %+.2f per 100, |diff| %.2f < 3 SE = %.2f", 100 * main$ate[["estimate"]], 100 * main$rd_true,
              100 * abs(main$ate[["estimate"]] - main$rd_true), 300 * se_ate))
if (EFFECT == "none") {
  check("oracle VTE = 0 under none", abs(main$tc$vte) <= 3 * main$tc$vte_mc_se + 1e-12,
        sprintf("oracle VTE %.3f x 1e-4 (MC SE %.3f)", 1e4 * main$tc$vte, 1e4 * main$tc$vte_mc_se))
} else {
  check("oracle VTE > 0 under immobile_only", main$tc$vte > 3 * main$tc$vte_mc_se,
        sprintf("oracle VTE %.2f x 1e-4 > 3 MC SE = %.2f", 1e4 * main$tc$vte, 3e4 * main$tc$vte_mc_se))
}
if (!is.null(none)) {
  check("inner none world: oracle VTE = 0", abs(none$tc$vte) <= 3 * none$tc$vte_mc_se + 1e-12,
        sprintf("oracle VTE %.3f x 1e-4", 1e4 * none$tc$vte))
}
cat(sprintf("REPORTED (not gated): calibration differential %.2f (one-sided p %.3f); DR immobile-vs-mobile gap z %.1f; AUTOC z %.1f and %.1f; one-step VTE z %.1f; share %s\n",
            main$calib[2, 1], main$calib[2, 4], main$sub_gap / main$sub_se, main$rate[["1 AUTOC"]]$z, main$rate[["2 AUTOC"]]$z,
            main$tv$vte / main$tv$vte_se, main$tv$status))

# --- Figures ------------------------------------------------------------------------------
save_fig(fig_cate(main), OUT, "fig_L3_cate_by_mobility")
save_fig(fig_toc(worlds), OUT, "fig_L3_toc")
save_fig(fig_vte(main), OUT, "fig_L3_vte")
save_fig(fig_tevim(worlds), OUT, "fig_L3_tevim")
cat("figures written to", OUT, "\n")

# --- Numbers ------------------------------------------------------------------------------
ci_txt <- function(ci) sprintf("(%.2f, %.2f)", 1e4 * ci[1], 1e4 * ci[2])
psi_txt <- function(tv) if (tv$status == "estimable") sprintf("%.0f%%", 100 * tv$psi[["mobility"]]) else "not estimable"
nums <- list(
  LthreeN = format(main$n, big.mark = ","),
  LthreeAteForest = sprintf("%+.2f", 100 * main$ate[["estimate"]]),
  LthreeAteForestSE = sprintf("%.2f", 100 * main$ate[["std.err"]]),
  LthreeCalibDiff = sprintf("%.2f", main$calib[2, 1]),
  LthreeCalibP = sprintf("%.3f", main$calib[2, 4]),
  LthreeAutocOne = sprintf("%.3f", main$rate[["1 AUTOC"]]$estimate),
  LthreeAutocOneZ = sprintf("%.1f", main$rate[["1 AUTOC"]]$z),
  LthreeAutocTwo = sprintf("%.3f", main$rate[["2 AUTOC"]]$estimate),
  LthreeAutocTwoZ = sprintf("%.1f", main$rate[["2 AUTOC"]]$z),
  LthreeVteNaive = sprintf("%.2f", 1e4 * main$vte[["naive"]]),
  LthreeVteCorr = sprintf("%.2f", 1e4 * main$vte[["corrected"]]),
  LthreeVteOnestep = sprintf("%.2f", 1e4 * main$vte[["onestep"]]),
  LthreeVteOnestepCI = ci_txt(main$tv$vte_ci),
  LthreeVteTrue = sprintf("%.2f", 1e4 * main$tc$vte),
  LthreeVteTrueSE = sprintf("%.2f", 1e4 * main$tc$vte_mc_se),
  LthreeTevimMobility = sprintf("%+.2f", 1e4 * main$tv$theta[["mobility"]]),
  LthreeTevimPhysiology = sprintf("%+.2f", 1e4 * main$tv$theta[["physiology"]]),
  LthreeTevimIntensity = sprintf("%+.2f", 1e4 * main$tv$theta[["intensity"]]),
  LthreePsiMobility = psi_txt(main$tv),
  LthreeNoneVteCI = if (is.null(none_src)) "see the none run" else ci_txt(none_src$tv$vte_ci),
  LthreeNoneStatus = if (is.null(none_src)) "see the none run" else none_src$tv$status)
num_path <- file.path(OUT, "numbers_L3.tex")
suppressWarnings(write_numbers_merged(num_path, nums))   # the extended script's macros may still be TBD
cat("numbers written to", num_path, "\n")

# --- Close --------------------------------------------------------------------------------
el <- elapsed_min()
if (CFG == "full") check("elapsed under budget", el < BUDGET_MIN, sprintf("%.1f min (budget %d)", el, BUDGET_MIN))
cat(sprintf("elapsed: %.1f min\n", el))
if (all(unlist(checks))) cat("SELF-CHECK: PASS\n") else { cat("SELF-CHECK: FAIL\n"); quit(status = 1) }


# Expected output (Rscript L3_heterogeneity.R full; times and the last digit vary with the machine and BLAS):
# L3 core: cfg=full n=30000 effect=immobile_only trees=500 threads=8
# == guard unit test (controlled inputs, n = 2,000)
# VTE interval (-0.059, 0.027) covering zero -> status 'not estimable', psi = NA, NA
# VTE interval (4.943, 5.032) above zero    -> status 'estimable', psi_a = 0.398 (95% CI 0.388, 0.408), psi_b = 0.103
# CHECK PASS guard: interval covering zero -> not estimable: not estimable
# CHECK PASS guard: bound above zero -> share with CI: psi_a 0.398 (expected 0.40), CI width 0.020
# == world immobile_only: 28449 landmark stays, 19647 turned on day 1, 2275 injuries by day 7
#   Estimated treatment propensities take values between 0.319 and 0.992 and in particular get very close to 0 or 1. In this case, using `target.sample=overlap`, or `subset` to filter data as in Crump, Hotz, Imbens, and Mitnik (Biometrika, 2009) may be helpful.
# forest ATE -2.11 per 100 (SE 0.46); calibration mean 0.94 (p 0.000), differential 0.51 (p 0.005)
# best linear projection of the CATE (per 100 per unit):
#             estimate    se      t
# (Intercept)  -14.910 5.045 -2.955
# mobility0      0.483 0.576  0.838
# braden0        0.179 0.234  0.766
# map0           0.129 0.045  2.885
# vent0         -2.779 1.399 -1.987
# vaso0         -1.483 1.417 -1.047
# labn0          0.042 0.234  0.179
# variable importance (split frequency): map_1 > map0 > immobile_1 > age 
# DR subgroup ATE: immobile on day 1 -4.71 (SE 0.94), mobile -0.24 (SE 0.41); gap -4.46 per 100 (SE 1.03, z -4.3)
# truth: point-row RD -2.11 per 100 (MC SE 0.09); oracle VTE 7.80 x 1e-4 (MC SE 0.18), oracle ATE -2.06
# RATE AUTOC, half 1 ranks half 2: +0.0241 (SE 0.0094, z 2.6)
# RATE QINI, half 1 ranks half 2: +0.0052 (SE 0.0022, z 2.4)
# RATE AUTOC, half 2 ranks half 1: +0.0246 (SE 0.0109, z 2.3)
# RATE QINI, half 2 ranks half 1: +0.0060 (SE 0.0021, z 2.9)
# TE-VIM theta (x 1e-4): mobility -0.64 (SE 1.71), physiology -1.26 (SE 2.37), intensity -2.75 (SE 1.35); one-step VTE 1.18 (95% CI -4.48, 6.85) x 1e-4; share: not estimable
# VTE ladder (x 1e-4): naive 7.19, noise-corrected 0.00, one-step 1.18, oracle 7.80
# 1: In average_treatment_effect(forest, target.sample = "all") :
#   Estimated treatment propensities go as high as 0.992 which means that treatment effects for some treated units may not be well identified. In this case, using `target.sample=control` may be helpful.
# 2: In average_treatment_effect(forest, subset = s) :
#   Estimated treatment propensities go as high as 0.992 which means that treatment effects for some treated units may not be well identified. In this case, using `target.sample=control` may be helpful.
# main world done at 1.3 min
# == world none: 28449 landmark stays, 19647 turned on day 1, 4784 injuries by day 7
#   Estimated treatment propensities take values between 0.319 and 0.992 and in particular get very close to 0 or 1. In this case, using `target.sample=overlap`, or `subset` to filter data as in Crump, Hotz, Imbens, and Mitnik (Biometrika, 2009) may be helpful.
# forest ATE -0.11 per 100 (SE 0.56); calibration mean 1.01 (p 0.286), differential 0.08 (p 0.357)
# best linear projection of the CATE (per 100 per unit):
#             estimate    se      t
# (Intercept)   -8.414 5.965 -1.410
# mobility0      0.515 0.690  0.747
# braden0       -0.166 0.284 -0.584
# map0           0.103 0.055  1.873
# vent0         -0.083 1.696 -0.049
# vaso0         -2.625 1.729 -1.518
# labn0          0.475 0.286  1.658
# variable importance (split frequency): map_1 > map0 > age > braden_1 
# DR subgroup ATE: immobile on day 1 -0.30 (SE 1.15), mobile +0.02 (SE 0.50); gap -0.32 per 100 (SE 1.25, z -0.3)
# truth: point-row RD +0.00 per 100 (MC SE 0.12); oracle VTE 0.00 x 1e-4 (MC SE 0.00), oracle ATE +0.00
# RATE AUTOC, half 1 ranks half 2: -0.0073 (SE 0.0088, z -0.8)
# RATE QINI, half 1 ranks half 2: -0.0005 (SE 0.0027, z -0.2)
# RATE AUTOC, half 2 ranks half 1: -0.0061 (SE 0.0103, z -0.6)
# RATE QINI, half 2 ranks half 1: +0.0005 (SE 0.0025, z 0.2)
# TE-VIM theta (x 1e-4): mobility -1.40 (SE 1.82), physiology +0.55 (SE 2.69), intensity -2.42 (SE 1.66); one-step VTE -0.05 (95% CI -5.67, 5.57) x 1e-4; share: not estimable
# VTE ladder (x 1e-4): naive 5.56, noise-corrected 0.00, one-step -0.05, oracle 0.00
# inner none world done at 2.6 min
# 1: In average_treatment_effect(forest, target.sample = "all") :
#   Estimated treatment propensities go as high as 0.992 which means that treatment effects for some treated units may not be well identified. In this case, using `target.sample=control` may be helpful.
# 2: In average_treatment_effect(forest, subset = s) :
#   Estimated treatment propensities go as high as 0.992 which means that treatment effects for some treated units may not be well identified. In this case, using `target.sample=control` may be helpful.
# CHECK PASS forest ATE within 3 SE of truth_point RD: forest -2.11 vs truth -2.11 per 100, |diff| 0.00 < 3 SE = 1.41
# CHECK PASS oracle VTE > 0 under immobile_only: oracle VTE 7.80 x 1e-4 > 3 MC SE = 0.55
# CHECK PASS inner none world: oracle VTE = 0: oracle VTE 0.000 x 1e-4
# REPORTED (not gated): calibration differential 0.51 (one-sided p 0.005); DR immobile-vs-mobile gap z -4.3; AUTOC z 2.6 and 2.3; one-step VTE z 0.4; share not estimable
# figures written to ../figures/full
# numbers written to ../figures/full/numbers_L3.tex
# CHECK PASS elapsed under budget: 2.6 min (budget 6)
# elapsed: 2.6 min
# SELF-CHECK: PASS
