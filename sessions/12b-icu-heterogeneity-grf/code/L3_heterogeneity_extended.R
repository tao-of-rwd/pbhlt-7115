# PBHLT 7115 Clinical Arc, C3 "Who Responds?": the longitudinal extensions
# (make r-extended; separate budget of 8 minutes).  Reads the L2 lmtp bundle and
# ADDS the longitudinal macros to the numbers_L3.tex the core script wrote.
#
# Run (from this folder):  Rscript L3_heterogeneity_extended.R full | smoke | none
#   full   the L2 bundle of ../../12a-icu-tmle-ltmle-lmtp/figures/full/ (3,000 of the
#          5,000 simulated stays, lmtp with 2 folds); if the bundle is absent the
#          natural and immobile-days fits are refitted here (2 folds, the same
#          3,000-stay subsample) and the log says so
#   smoke  n = 800 stays, 500 in the lmtp subsample, the API check
#   none   effect_mode = "none" (the instructor's null world), outputs to ../figures/none/
#
# Four pieces, each on the estimand row it belongs to (README):
#   1. EIF regression of the immobile-days-vs-natural lmtp contrast: D_i is the
#      difference of the two fits' uncentered influence functions (survival
#      scale: positive = more stays injury-free under the policy).  Parity
#      (mean D = the lmtp contrast), the best linear projection of D on
#      baseline modifiers with HC1 errors, an honest regression forest of D on
#      W (calibration slope), and the RATE with priorities learned on one half
#      and scored on the other.  EXPLORATORY SCORE REGRESSION: the lmtp
#      nuisances were not fitted on nested folds, so this is a reading of the
#      score, not the efficient estimator (the research port's own caveat).
#   2. Bite vs response: policy_bite() counts the decision days the shift would
#      change per stay; mean D by fraction-changed stratum and the HC1 slope.
#      Descriptive, both quantities are post-baseline.
#   3. The supported shift: a lasso propensity of A_t on (L_t, A_{t-1}, day, W)
#      fitted on a seeded half of the stays and frozen; supported_rule() enforces
#      the immobile-days policy only while a stay's running product of 1/g-hat
#      stays at or under cap 5; one lmtp refit (mtp = TRUE, 2 folds); the
#      contrast against the SAME natural fit; its own truth from
#      truth_policy(supported_rule(...)), the same rule along simulated histories.
#   4. Excursion effects (research stage 5, simplified): per stay-day, the
#      doubly robust estimate of the log relative risk of next-day injury under
#      A_t = 1 vs 0 with a working model beta0 + beta' (immobile_t, braden_t - 14,
#      vent0); cross-fitted cv.glmnet nuisances (3 folds by stay), DR
#      pseudo-outcomes, damped Newton on the orthogonal score, stay-clustered
#      sandwich, a 200-draw multiplier bootstrap.  The death negative control
#      runs the same machinery on next-day death in fresh simulations at
#      u_strength = 0 (nothing unmeasured: expect zero) and u_strength = 1 (the
#      unmeasured acuity lowers charting and raises death: the crude contrast
#      turns negative; after adjustment for the measured history, which
#      carries much of U, what remains is reported as it comes).  The headline
#      number is the average-state log RR, the working model at the mean state.
#
# Self-check rule: the parity check must pass; the supported contrast must lie
# within 3 SE of its truth; the death negative control at u_strength = 0 must
# lie within 3 SE of zero; at u_strength = 1 it is sign-checked and reported as
# "expected biased".  The BLP, calibration, RATE and bite slope are reported
# with their uncertainty, never gated.

t0 <- proc.time()[["elapsed"]]
args <- commandArgs(trailingOnly = TRUE)
CFG <- if (length(args)) args[1] else "full"
if (!CFG %in% c("full", "smoke", "none")) stop("usage: Rscript L3_heterogeneity_extended.R full | smoke | none")

suppressPackageStartupMessages({ library(lmtp); library(grf); library(glmnet); library(sandwich); library(SuperLearner); library(ggplot2) })

script_dir <- local({
  a <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(a)) dirname(normalizePath(sub("^--file=", "", a[1]))) else getwd()
})
source(file.path(script_dir, "..", "..", "clinical-arc-shared", "sim_icu.R"))
source(file.path(script_dir, "..", "..", "clinical-arc-shared", "pbhlt_plot.R"))
source(file.path(script_dir, "..", "..", "clinical-arc-shared", "pbhlt_learners.R"))   # SL.glm.trt_imm
OUT <- normalizePath(file.path(script_dir, "..", "figures", CFG), mustWork = FALSE)
dir.create(OUT, recursive = TRUE, showWarnings = FALSE)
BUNDLE <- file.path(script_dir, "..", "..", "12a-icu-tmle-ltmle-lmtp", "figures", if (CFG == "none") "none" else CFG, "lmtp_bundle.rds")

set.seed(7115)
SEED     <- 7115L
THREADS  <- max(1L, parallel::detectCores() - 2L)
full     <- CFG != "smoke"
N        <- if (full) 5000L else 800L
N_LMTP   <- if (full) 3000L else 500L
N_TRUTH  <- if (full) 2e5 else 5e4
EFFECT   <- if (CFG == "none") "none" else "immobile_only"
FOLDS    <- 2L                                   # lmtp cross-fitting folds (the L2 setting)
SL_FOLDS <- if (full) 10L else 2L
LMTP_LIB <- c("SL.mean", "SL.glm", "SL.glm.trt_imm")   # the L2 library: it must represent the immobile-day modification
TRIM     <- 0.999
ESS_FLOOR <- 0.05
CAP      <- 5
N_TREES  <- if (full) 2000L else 500L
R_BOOT   <- 200L
EXC_FOLDS <- 3L
BOOT_B   <- 200L
TRUNC_Q  <- 0.995
MIN_UNEXPOSED_EVENTS <- if (full) 28L else 15L   # identification floor: 7 unexposed events per parameter of the 4-parameter working model (the research protocol asked 50 for 7)
MODIFIERS <- c("mobility0", "braden0", "map0", "vent0", "vaso0", "labn0", "age")
BUDGET_MIN <- 8
elapsed_min <- function() (proc.time()[["elapsed"]] - t0) / 60
cat(sprintf("L3 extended: cfg=%s n=%d lmtp subsample=%d effect=%s threads=%d\n", CFG, N, N_LMTP, EFFECT, THREADS))

checks <- list()
check <- function(name, ok, detail) {
  checks[[name]] <<- isTRUE(ok)
  cat(sprintf("CHECK %-4s %s: %s\n", if (isTRUE(ok)) "PASS" else "FAIL", name, detail))
}
quiet <- function(expr) withCallingHandlers(suppressMessages(expr), warning = function(w) {
  if (grepl("rank-deficient|fitted probabilities|did not converge|gcomp", conditionMessage(w))) invokeRestart("muffleWarning") })
pick <- function(frame, ...) { for (nm in c(...)) if (!is.null(frame[[nm]])) return(frame[[nm]]); NA_real_ }
hc1_se <- function(fit) sqrt(diag(vcovHC(fit, type = "HC1")))

# numbers file: merge with the core script's macros (same helper as the core script)
read_numbers <- function(path) {
  if (!file.exists(path)) return(list())
  l <- readLines(path); m <- regmatches(l, regexec("^\\\\renewcommand\\{\\\\([A-Za-z]+)\\}\\{(.*)\\}$", l))
  m <- Filter(function(x) length(x) == 3, m)
  setNames(lapply(m, function(x) gsub("\\\\%", "%", x[3])), vapply(m, `[`, "", 2))
}
write_numbers_merged <- function(path, values) { old <- read_numbers(path); old[names(values)] <- values; write_numbers(path, old) }

# --- The simulated stays and the L2 bundle -----------------------------------------------
sim <- sim_icu(N, SEED, effect_mode = EFFECT)
nd <- lmtp_nodes()
run_lmtp <- function(wide, shift, mtp) {
  quiet(lmtp_tmle(wide, trt = nd$trt, outcome = nd$outcomes, baseline = nd$baseline, time_vary = nd$time_vary,
                  cens = nd$cens, shift = shift, mtp = mtp, outcome_type = "survival", folds = FOLDS,
                  learners_outcome = LMTP_LIB, learners_trt = LMTP_LIB,
                  control = lmtp_control(.trim = TRIM, .learners_outcome_folds = SL_FOLDS, .learners_trt_folds = SL_FOLDS)))
}
future::plan(future::multicore, workers = 4)   # forked workers inherit SL.glm.trt_imm
bundle_source <- "L2 bundle"
if (file.exists(BUNDLE)) {
  b <- readRDS(BUNDLE)
  ok <- is.list(b$fits) && inherits(b$fits$natural, "lmtp") && inherits(b$fits$immobile, "lmtp") && is.data.frame(b$wide)
  if (!ok) { cat("the L2 bundle has an unexpected shape; refitting\n"); b <- NULL }
} else {
  cat("no L2 bundle at", normalizePath(BUNDLE, mustWork = FALSE), "\n"); b <- NULL
}
if (is.null(b)) {
  bundle_source <- sprintf("refit here (no L2 bundle): natural and immobile-days lmtp with %d folds on a %d-stay subsample", FOLDS, N_LMTP)
  set.seed(SEED); ids <- sort(sample.int(N, N_LMTP)); wide <- sim$wide[ids, ]; rownames(wide) <- NULL
  t1 <- proc.time()[["elapsed"]]
  b <- list(fits = list(natural = run_lmtp(wide, NULL, FALSE), immobile = run_lmtp(wide, lmtp_shift_immobile, TRUE)),
            ids = ids, wide = wide, cfg = CFG, seed = SEED)
  cat(sprintf("refit done in %.0f s\n", proc.time()[["elapsed"]] - t1))
}
cat("bundle:", bundle_source, "\n")
wide <- b$wide; ids <- b$ids; n <- nrow(wide)
fit_nat <- b$fits$natural; fit_imm <- b$fits$immobile
# the bundle's stays must be the same simulated stays, row for row
stopifnot(identical(as.integer(ids), as.integer(wide$id)))
same <- isTRUE(all.equal(sim$wide[match(ids, sim$wide$id), names(wide)], wide, check.attributes = FALSE, tolerance = 1e-10))
check("bundle ids and rows match the simulated stays", same && length(fit_nat$estimate@eif) == n,
      sprintf("%d stays, %d columns, eif length %d", n, ncol(wide), length(fit_nat$estimate@eif)))
if (!same) stop("the bundle's wide frame is not the simulated frame for its ids")
V <- as.matrix(wide[, W_COLS])

# --- 1. EIF regression (exploratory score regression) --------------------------------------
cat("\n== 1. EIF regression of the immobile-days contrast (exploratory score regression)\n")
D <- as.numeric(fit_imm$estimate@eif - fit_nat$estimate@eif)        # survival scale: positive = more injury-free
ct <- lmtp_contrast(fit_imm, ref = fit_nat)$estimates
theta_ct <- pick(ct, "theta", "estimate"); se_ct <- pick(ct, "std.error", "std_error")
parity <- mean(D) - theta_ct
cat(sprintf("mean D %+.4f (se %.4f) vs lmtp contrast %+.4f (SE %.4f): gap %+.5f\n", mean(D), sd(D) / sqrt(n), theta_ct, se_ct, parity))
check("parity: |mean(D) - lmtp contrast| < 2e-3", abs(parity) < 2e-3, sprintf("gap %+.5f", parity))

blp <- lm(D ~ mobility0 + braden0 + map0 + vent0 + vaso0 + labn0 + age, data = wide)
blp_tab <- cbind(estimate = 100 * coef(blp), se = 100 * hc1_se(blp)); blp_tab <- cbind(blp_tab, t = blp_tab[, 1] / blp_tab[, 2])
cat("BLP of D on baseline modifiers (per 100 per unit, HC1):\n"); print(round(blp_tab, 3))
blp_mob <- blp_tab["mobility0", ]

forest_D <- regression_forest(V, D, num.trees = N_TREES, honesty = TRUE, seed = SEED, num.threads = THREADS)
pred <- predict(forest_D, estimate.variance = TRUE)
cal <- lm(D ~ I(pred$predictions - mean(pred$predictions)))
cal_slope <- coef(cal)[2]; cal_se <- hc1_se(cal)[2]
naive_vte_D <- max(0, var(pred$predictions) - mean(pred$variance.estimates))
cat(sprintf("regression forest of D on W: calibration slope %.2f (HC1 SE %.2f, z %.1f); pred sd %.2f per 100; naive VTE %.2f x 1e-4 (labelled naive)\n",
            cal_slope, cal_se, cal_slope / cal_se, 100 * sd(pred$predictions), 1e4 * naive_vte_D))

# RATE.fit on honest halves with D as the doubly robust score.  Benefit
# orientation: D is on the SURVIVAL scale, so a HIGHER predicted D is more
# benefit and priorities = +predicted D (the core script's -CATE on the
# injury scale is the same rule).
set.seed(SEED); half <- sample(rep(1:2, length.out = n)); rate_D <- list()
for (h in 1:2) {
  tr <- half == h; ev <- !tr
  f_tr <- regression_forest(V[tr, ], D[tr], num.trees = N_TREES, honesty = TRUE, seed = SEED + h, num.threads = THREADS)
  prio <- predict(f_tr, V[ev, ])$predictions
  for (target in c("AUTOC", "QINI")) {
    r <- rank_average_treatment_effect.fit(DR.scores = D[ev], priorities = prio, target = target, R = R_BOOT)
    rate_D[[paste(h, target)]] <- c(estimate = r$estimate, se = r$std.err, z = r$estimate / r$std.err)
    cat(sprintf("RATE.fit %s, half %d ranks half %d: %+.4f (SE %.4f, z %.1f)\n", target, h, 3 - h, r$estimate, r$std.err, r$estimate / r$std.err))
  }
}

# --- 2. Bite vs response (descriptive) ---------------------------------------------------------
cat("\n== 2. bite vs response (descriptive)\n")
bite <- policy_bite(sim_w(wide), lmtp_shift_immobile)
stopifnot(identical(bite$id, wide$id))
bite$stratum <- cut(bite$frac_changed, c(-Inf, 0, 1/3, 2/3, 1), labels = c("none changed", "(0, 1/3]", "(1/3, 2/3]", "(2/3, 1]"))
bite_tab <- do.call(rbind, lapply(levels(bite$stratum), function(s) {
  k <- which(bite$stratum == s)
  data.frame(stratum = s, stays = length(k), mean_D = 100 * mean(D[k]), se = 100 * sd(D[k]) / sqrt(length(k)))
}))
print(bite_tab, digits = 3)
bite_fit <- lm(D ~ frac_changed, data = data.frame(D = D, frac_changed = bite$frac_changed))
bite_slope <- 100 * coef(bite_fit)[2]; bite_slope_se <- 100 * hc1_se(bite_fit)[2]
cat(sprintf("HC1 slope of D on the fraction of days changed: %+.2f per 100 (SE %.2f); mean days changed %.2f of %.2f available\n",
            bite_slope, bite_slope_se, mean(bite$days_changed), mean(bite$days_available)))

# --- 3. The supported shift --------------------------------------------------------------------
cat("\n== 3. supported immobile-days shift (cap 5)\n")
lg <- sim$long[sim$long$id %in% ids, ]
set.seed(SEED + 1L); halfA <- sample(rep(c(TRUE, FALSE), length.out = n)); trainA <- halfA[match(lg$id, ids)]
Xg <- g_design(lg, lg$a_prev, lg$t)
set.seed(SEED + 2L)
g_fit <- cv.glmnet(Xg[trainA, ], lg$A[trainA], family = "binomial", alpha = 1, nfolds = 5)
ghat <- g_predict(g_fit, Xg)
cat(sprintf("lasso propensity on half A (%d stay-days of %d): lambda.1se %.4f; g-hat quantiles %s\n", sum(trainA), nrow(Xg),
            g_fit$lambda.1se, paste(sprintf("%.3f", quantile(ghat, c(0, .01, .5, .99, 1))), collapse = " ")))
rule <- supported_rule(g_fit, CAP, pol_immobile)
S <- support_matrix(rule, wide)
Amat <- as.matrix(wide[, nd$trt]); Imat <- as.matrix(wide[, paste0("immobile_", SIM_DAYS)])
acting <- !is.na(Imat) & Imat == 1
cat(sprintf("support: %.1f%% of the %d acting (immobile) stay-days kept under cap %g; %d of %d changed days kept\n",
            100 * mean(S[acting] == 1), sum(acting), CAP, sum(S[acting & Amat == 0] == 1, na.rm = TRUE), sum(acting & Amat == 0, na.rm = TRUE)))
shift_sup <- supported_policy(lmtp_shift_immobile, S)
t1 <- proc.time()[["elapsed"]]
fit_sup <- run_lmtp(wide, shift_sup, TRUE)
cat(sprintf("supported refit in %.0f s\n", proc.time()[["elapsed"]] - t1))
ct_sup <- lmtp_contrast(fit_sup, ref = fit_nat)$estimates
theta_sup <- pick(ct_sup, "theta", "estimate"); se_sup <- pick(ct_sup, "std.error", "std_error")
ws_orig <- weight_summary(fit_imm, ESS_FLOOR); ws_sup <- weight_summary(fit_sup, ESS_FLOOR)
cat(sprintf("ESS by node, original  %s (max weight %.1f)\nESS by node, supported %s (max weight %.1f)%s\n",
            paste(sprintf("%5.0f", ws_orig$ess_by_node), collapse = " "), ws_orig$max,
            paste(sprintf("%5.0f", ws_sup$ess_by_node), collapse = " "), ws_sup$max, if (ws_sup$inconclusive) " INCONCLUSIVE" else ""))
truths <- sapply(list(natural = pol_natural, immobile = pol_immobile, supported = rule), truth_policy, n = N_TRUTH, effect_mode = EFFECT)
tr_imm <- truths["value", "immobile"] - truths["value", "natural"]; tr_sup <- truths["value", "supported"] - truths["value", "natural"]
mc_imm <- sqrt(sum(truths["mc_se", c("immobile", "natural")]^2)); mc_sup <- sqrt(sum(truths["mc_se", c("supported", "natural")]^2))
cat(sprintf("contrast vs natural, per 100 injury-free: original %+.2f (SE %.2f; truth %+.2f), supported %+.2f (SE %.2f; truth %+.2f)\n",
            100 * theta_ct, 100 * se_ct, 100 * tr_imm, 100 * theta_sup, 100 * se_sup, 100 * tr_sup))
se3 <- sqrt(se_sup^2 + mc_sup^2)
sup_detail <- sprintf("est %+.2f vs truth %+.2f per 100, |diff| %.2f vs 3 SE = %.2f", 100 * theta_sup, 100 * tr_sup, 100 * abs(theta_sup - tr_sup), 300 * se3)
if (full) check("supported contrast within 3 SE of its truth", abs(theta_sup - tr_sup) < 3 * se3, sup_detail) else
  cat("info supported contrast vs truth (smoke: 500 stays, a 1-fold bundle, not gated):", sup_detail, "\n")
cat(sprintf("info original immobile-days contrast vs its truth: z %+.1f (the L2 row, reported)\n", (theta_ct - tr_imm) / sqrt(se_ct^2 + mc_imm^2)))
future::plan(future::sequential)

# --- 4. Excursion effects and the death negative control ------------------------------------------
cat("\n== 4. per-day excursion effects (DR, log RR working model) and the death negative control\n")
auc <- function(y, p) { ok <- !is.na(y); y <- y[ok]; p <- p[ok]; if (length(unique(y)) < 2) return(NA_real_)
  r <- rank(p); n1 <- sum(y == 1); n0 <- sum(y == 0); (sum(r[y == 1]) - n1 * (n1 + 1) / 2) / (n1 * n0) }

#' One run on a long frame (one row per observed stay-day).  Y is the next-day
#' outcome (NA where unobserved), C = 1 when it is observed; H the history
#' design; F the working-model design with the intercept as the reference state.
excursion <- function(long, Y, C, label, seed = SEED) {
  H <- g_design(long, long$a_prev, long$t); A <- long$A
  F <- cbind(1, immobile = long$immobile, braden_c = long$braden - 14, vent0 = long$vent0); colnames(F)[1] <- "(Intercept)"
  n_ue <- sum(Y[A == 0 & C == 1], na.rm = TRUE)
  estimable <- n_ue >= MIN_UNEXPOSED_EVENTS
  set.seed(seed)
  stays <- unique(long$id); fold <- setNames(sample(rep(seq_len(EXC_FOLDS), length.out = length(stays))), stays)[as.character(long$id)]
  fit_cf <- function(X, y, use = rep(TRUE, length(y)), what) {       # cross-fitted lasso-logistic by stay
    out <- rep(NA_real_, length(y))
    for (k in seq_len(EXC_FOLDS)) {
      tr <- fold != k & use & !is.na(y); te <- fold == k
      if (sum(y[tr]) < 5 || sum(1 - y[tr]) < 5) { out[te] <- mean(y[tr]); next }
      m <- cv.glmnet(X[tr, , drop = FALSE], y[tr], family = "binomial", alpha = 1, nfolds = 5)
      out[te] <- as.numeric(predict(m, X[te, , drop = FALSE], s = "lambda.1se", type = "response"))
    }
    cat(sprintf("  nuisance %-22s cross-fitted AUC %s\n", what, if (is.na(auc(y[use], out[use]))) "(constant)" else sprintf("%.3f", auc(y[use], out[use]))))
    out
  }
  p  <- fit_cf(H, A, what = "propensity")
  pi <- fit_cf(cbind(H, A = A), C, what = "censoring")
  mu1 <- fit_cf(H, Y, use = A == 1 & C == 1, what = "outcome | A = 1")
  mu0 <- fit_cf(H, Y, use = A == 0 & C == 1, what = "outcome | A = 0")
  Yc <- ifelse(is.na(Y), 0, Y)
  p <- pmin(pmax(p, 0.01), 0.99); pi <- pmax(pi, 0.01)
  w1 <- ifelse(A == 1, C / (p * pi), 0); w0 <- ifelse(A == 0, C / ((1 - p) * pi), 0)
  cap1 <- quantile(w1[w1 > 0], TRUNC_Q); cap0 <- quantile(w0[w0 > 0], TRUNC_Q)
  w1 <- pmin(w1, cap1); w0 <- pmin(w0, cap0)
  psi1 <- mu1 + w1 * (Yc - mu1); psi0 <- mu0 + w0 * (Yc - mu0)          # the DR pseudo-outcomes
  score <- function(b) { e <- exp(as.numeric(F %*% b)); s <- F * (psi1 - e * psi0); list(sum = colSums(s), rows = s, e = e) }
  jac <- function(e) -crossprod(F, F * (e * psi0))
  ridge <- function(J) J - 1e-6 * max(1, max(abs(diag(J)))) * diag(ncol(J))
  b <- rep(0, ncol(F))                                                    # damped Newton from beta = 0
  for (it in 1:50) {
    sc <- score(b); J <- ridge(jac(sc$e)); step <- tryCatch(solve(J, sc$sum), error = function(err) NULL)
    if (is.null(step)) break
    lambda <- 1; improved <- FALSE
    for (h in 1:20) { b_new <- b - lambda * step; v <- sum(score(b_new)$sum^2)
      if (is.finite(v) && v < sum(sc$sum^2)) { b <- b_new; improved <- TRUE; break }; lambda <- lambda / 2 }
    if (!improved || sqrt(sum(score(b)$sum^2)) < 1e-8) break
  }
  sc <- score(b); J <- ridge(jac(sc$e)); Jinv <- solve(J)
  U <- rowsum(sc$rows, long$id)                                           # stay-clustered sandwich
  Vb <- Jinv %*% crossprod(U) %*% t(Jinv); se <- sqrt(diag(Vb))
  IF <- -U %*% t(Jinv)                                                    # score-multiplier bootstrap, no refits
  set.seed(seed); boot <- replicate(BOOT_B, { xi <- rnorm(nrow(IF)); b + colSums(IF * xi) })
  boot_ci <- apply(boot, 1, quantile, c(0.025, 0.975))
  names(b) <- names(se) <- colnames(F)
  cat(sprintf("  %s: beta0 (reference state: mobile, Braden 14, not ventilated) %+.2f (SE %.2f; bootstrap CI %+.2f, %+.2f); immobile %+.2f (SE %.2f), braden %+.3f, vent0 %+.2f; %d unexposed events%s\n",
              label, b[1], se[1], boot_ci[1, 1], boot_ci[2, 1], b[2], se[2], b[3], b[4], n_ue,
              if (estimable) "" else sprintf(" (UNDER THE FLOOR OF %d: not estimable)", MIN_UNEXPOSED_EVENTS)))
  states <- list("all stay-days" = rep(TRUE, nrow(long)), "mobile" = long$immobile == 0, "immobile" = long$immobile == 1,
                 "Braden <= 12" = long$braden <= 12, "Braden >= 15" = long$braden >= 15, "ventilated" = long$vent0 == 1)
  st <- do.call(rbind, lapply(names(states), function(nm) {
    m <- states[[nm]]; fbar <- colMeans(F[m, , drop = FALSE])
    data.frame(outcome = label, state = nm, stay_days = sum(m), events = sum(Y[m], na.rm = TRUE),
               log_rr = sum(fbar * b), se = sqrt(as.numeric(t(fbar) %*% Vb %*% fbar)))
  }))
  if (!estimable) { st$log_rr <- NA; st$se <- NA }
  # the crude Mantel-Haenszel log RR within immobile strata (the calibration's own negative-control readout)
  mh <- { num <- den <- 0
    for (s in 0:1) { k <- long$immobile == s & !is.na(Y); N <- sum(k); n1 <- sum(A[k] == 1); n0 <- N - n1
      num <- num + sum(Y[k & A == 1]) * n0 / N; den <- den + sum(Y[k & A == 0]) * n1 / N }
    log(num / den) }
  cat(sprintf("  %s: average-state log RR %+.2f (SE %.2f); crude MH log RR within immobile strata %+.2f\n",
              label, st$log_rr[1], st$se[1], mh))
  list(b = b, se = se, V = Vb, boot_ci = boot_ci, n_ue = n_ue, estimable = estimable, states = st, avg = c(st$log_rr[1], st$se[1]), mh = mh,
       n = nrow(long), events = sum(Y, na.rm = TRUE), score_norm = sqrt(sum(sc$sum^2)))
}
# the injury frame: every observed stay-day of the simulated cohort; Y_{t+1} is
# observed only when the stay is still there after day t (C_t = 1)
inj_long <- sim$long
inj_Y <- ifelse(inj_long$C == 1, inj_long$Y_next, NA)
cat(sprintf("injury frame: %d stay-days, %d stays, %d with A = 0, %d next-day injuries, %d unexposed; %d censored on the day\n",
            nrow(inj_long), length(unique(inj_long$id)), sum(inj_long$A == 0), sum(inj_Y, na.rm = TRUE),
            sum(inj_Y[inj_long$A == 0] == 1, na.rm = TRUE), sum(inj_long$C == 0)))
exc_inj <- excursion(inj_long, inj_Y, inj_long$C, "injury")
# the death negative control on fresh simulations of the same n (seed 7116 at
# both u_strength values: the same luck, the unmeasured acuity switched on);
# death at the end of day t is recorded on every observed stay-day (nothing censors it)
nc <- lapply(c(0, 1), function(u) {
  s <- sim_icu(N, SEED + 1L, effect_mode = EFFECT, u_strength = u)$long
  cat(sprintf("death frame, u_strength = %g: %d stay-days, %d deaths\n", u, nrow(s), sum(s$death)))
  excursion(s, s$death, rep(1L, nrow(s)), sprintf("death (negative control), u_strength = %g", u))
})
# The negative control's headline is the average-state log RR (the working
# model evaluated at the mean state), not the reference-state intercept: with a
# few hundred deaths the intercept extrapolates to one corner of the state space.
if (nc[[1]]$estimable) {
  check("death negative control at u_strength = 0 within 3 SE of zero (average state)", abs(nc[[1]]$avg[1]) < 3 * nc[[1]]$avg[2],
        sprintf("log RR %+.2f (SE %.2f); crude MH %+.2f", nc[[1]]$avg[1], nc[[1]]$avg[2], nc[[1]]$mh))
} else cat(sprintf("info death negative control at u_strength = 0: %d unexposed deaths, under the floor of %d, not estimable (crude MH %+.2f); not gated\n",
                   nc[[1]]$n_ue, MIN_UNEXPOSED_EVENTS, nc[[1]]$mh))
cat(sprintf("info death negative control at u_strength = 1 (expected biased: U lowers charting and raises death): adjusted log RR %+.2f (SE %.2f, z %+.1f), crude MH %+.2f: %s\n",
            nc[[2]]$avg[1], nc[[2]]$avg[2], nc[[2]]$avg[1] / nc[[2]]$avg[2], nc[[2]]$mh,
            if (nc[[2]]$avg[1] < -2 * nc[[2]]$avg[2]) "clearly negative after adjustment" else "negative in the crude contrast; the measured history absorbs most of U after adjustment (reported)"))
cat(sprintf("info injury excursion, reference state: log RR %+.2f (SE %.2f); immobile state %+.2f: the planted effect lives on immobile days%s\n",
            exc_inj$b[1], exc_inj$se[1], exc_inj$states$log_rr[exc_inj$states$state == "immobile"], if (EFFECT == "none") " (effect = none: expect zero everywhere)" else ""))

# --- Figures ------------------------------------------------------------------------------------
BASE <- 17
note <- sprintf("%s stays in the lmtp subsample of %s, effect = %s, seed 7115", format(n, big.mark = ","), format(N, big.mark = ","), EFFECT)

p_bite <- ggplot(bite_tab, aes(stratum, mean_D)) +
  geom_hline(yintercept = 0, colour = pbhlt_cols[["confoundergray"]]) +
  geom_errorbar(aes(ymin = mean_D - 1.96 * se, ymax = mean_D + 1.96 * se), width = 0.2, linewidth = 1, colour = pbhlt_cols[["exposureblue"]]) +
  geom_point(size = 4.5, colour = pbhlt_cols[["uteahred"]]) +
  geom_text(aes(label = sprintf("n = %s", format(stays, big.mark = ",")), y = mean_D + 1.96 * se), vjust = -0.8, size = BASE / 3.6, colour = pbhlt_cols[["confoundergray"]]) +
  scale_y_continuous(expand = expansion(mult = c(0.1, 0.25))) +
  labs(title = "Bite vs response: DESCRIPTIVE, both post-baseline",
       subtitle = sprintf("mean D (immobile-days minus natural, per 100 injury-free) by the fraction of decision days the shift changes\nHC1 slope of D on the fraction changed %+.2f per 100 (SE %.2f)", bite_slope, bite_slope_se),
       x = "fraction of the stay's decision days the immobile-days shift changes", y = "mean D, per 100 injury-free") +
  theme_pbhlt(BASE)
save_fig(annotate_sim(p_bite, note), OUT, "fig_L3_bite_vs_response")

sup_df <- data.frame(what = factor(c("immobile-days policy\n(L2 fit)", sprintf("supported variant\n(cap %g)", CAP)),
                                   levels = c("immobile-days policy\n(L2 fit)", sprintf("supported variant\n(cap %g)", CAP))),
                     est = 100 * c(theta_ct, theta_sup), se = 100 * c(se_ct, se_sup), truth = 100 * c(tr_imm, tr_sup),
                     ess = c(min(ws_orig$ess_by_node), min(ws_sup$ess_by_node)))
p_sup <- ggplot(sup_df, aes(what, est)) +
  geom_hline(yintercept = 0, colour = pbhlt_cols[["confoundergray"]]) +
  geom_errorbar(aes(ymin = est - 1.96 * se, ymax = est + 1.96 * se), width = 0.2, linewidth = 1, colour = pbhlt_cols[["exposureblue"]]) +
  geom_point(aes(shape = "lmtp estimate, 95% CI"), size = 4.5, colour = pbhlt_cols[["uteahred"]]) +
  geom_point(aes(y = truth, shape = "simulated truth"), size = 5, colour = pbhlt_cols[["outcomegreen"]]) +
  geom_text(aes(label = sprintf("smallest ESS %d", round(ess)), y = est + 1.96 * se), vjust = -0.8, size = BASE / 3.6, colour = pbhlt_cols[["confoundergray"]]) +
  scale_shape_manual(values = c("lmtp estimate, 95% CI" = 16, "simulated truth" = 18)) +
  scale_y_continuous(expand = expansion(mult = c(0.1, 0.25))) +
  labs(title = "Original vs supported immobile-days contrast (vs natural)",
       subtitle = sprintf("per 100 injury-free; the cap keeps %.0f%% of the acting days, so the estimand barely moves", 100 * mean(S[acting] == 1)),
       x = NULL, y = "contrast vs natural, per 100") +
  theme_pbhlt(BASE)
save_fig(annotate_sim(p_sup, note), OUT, "fig_L3_supported")

exc_df <- rbind(cbind(exc_inj$states, series = "injury (u = 0)"),
                cbind(nc[[1]]$states, series = "death, u = 0"), cbind(nc[[2]]$states, series = "death, u = 1"))
exc_df$series <- factor(exc_df$series, levels = c("injury (u = 0)", "death, u = 0", "death, u = 1"))
exc_df$state <- factor(exc_df$state, levels = rev(c("all stay-days", "mobile", "immobile", "Braden <= 12", "Braden >= 15", "ventilated")))
p_exc <- ggplot(exc_df, aes(log_rr, state, colour = series)) +
  geom_vline(xintercept = 0, colour = pbhlt_cols[["confoundergray"]]) +
  geom_errorbar(aes(xmin = log_rr - 1.96 * se, xmax = log_rr + 1.96 * se), width = 0.3, linewidth = 1, orientation = "y", na.rm = TRUE) +
  geom_point(size = 4, na.rm = TRUE) +
  facet_wrap(~ series) +
  scale_colour_manual(values = unname(pbhlt_cols[c("exposureblue", "outcomegreen", "uteahred")]), guide = "none") +
  labs(title = "Per-day excursion log RR of A_t = 1 vs 0 by morning state",
       subtitle = sprintf("DR, cross-fitted lasso nuisances, stay-clustered 95%% CI; %d unexposed injury events; death cannot be caused by turning",
                          exc_inj$n_ue),
       x = "log relative risk of the next-day outcome", y = NULL) +
  theme_pbhlt(BASE)
save_fig(annotate_sim(p_exc, sprintf("n = %s stays, effect = %s; death frames are fresh simulations (seed 7116)", format(N, big.mark = ","), EFFECT)), OUT, "fig_L3_excursion")
cat("figures written to", OUT, "\n")

# --- Numbers (added to the core script's file) -----------------------------------------------------
nums <- list(
  LthreeEifParity = sprintf("%+.3f", 100 * parity),
  LthreeBlpMobility = sprintf("%+.2f", blp_mob[["estimate"]]),
  LthreeBiteSlope = sprintf("%+.2f", bite_slope),
  LthreeSupportedContrast = sprintf("%+.2f", 100 * theta_sup),
  LthreeSupportedEss = sprintf("%d", round(min(ws_sup$ess_by_node))),
  LthreeNcLogRR = if (nc[[1]]$estimable) sprintf("%+.2f", nc[[1]]$avg[1]) else "not estimable",
  LthreeNcLogRRU = if (nc[[2]]$estimable) sprintf("%+.2f", nc[[2]]$avg[1]) else "not estimable",
  LthreeExcInjury = if (exc_inj$estimable) sprintf("%+.2f", exc_inj$b[1]) else "not estimable",
  LthreeUnexposedEvents = sprintf("%d", exc_inj$n_ue))
num_path <- file.path(OUT, "numbers_L3.tex")
suppressWarnings(write_numbers_merged(num_path, nums))
cat("numbers added to", num_path, "\n")

# --- Close -------------------------------------------------------------------------------------
el <- elapsed_min()
if (CFG == "full") check("elapsed under budget", el < BUDGET_MIN, sprintf("%.1f min (budget %d)", el, BUDGET_MIN))
cat(sprintf("elapsed: %.1f min\n", el))
if (all(unlist(checks))) cat("SELF-CHECK: PASS\n") else { cat("SELF-CHECK: FAIL\n"); quit(status = 1) }


# Expected output (Rscript L3_heterogeneity_extended.R full; times and the last digit vary with the machine and BLAS):
# L3 extended: cfg=full n=5000 lmtp subsample=3000 effect=immobile_only threads=8
# bundle: L2 bundle 
# CHECK PASS bundle ids and rows match the simulated stays: 3000 stays, 51 columns, eif length 3000
# == 1. EIF regression of the immobile-days contrast (exploratory score regression)
# mean D +0.0126 (se 0.0034) vs lmtp contrast +0.0129 (SE 0.0034): gap -0.00022
# CHECK PASS parity: |mean(D) - lmtp contrast| < 2e-3: gap -0.00022
# BLP of D on baseline modifiers (per 100 per unit, HC1):
#             estimate    se      t
# (Intercept)   -0.374 3.575 -0.105
# mobility0      0.093 0.430  0.215
# braden0       -0.033 0.164 -0.203
# map0          -0.007 0.032 -0.214
# vent0          0.310 1.101  0.282
# vaso0         -0.322 1.017 -0.316
# labn0          0.161 0.164  0.979
# age            0.026 0.025  1.010
# regression forest of D on W: calibration slope -0.10 (HC1 SE 0.23, z -0.5); pred sd 1.40 per 100; naive VTE 0.00 x 1e-4 (labelled naive)
# RATE.fit AUTOC, half 1 ranks half 2: +0.0054 (SE 0.0065, z 0.8)
# RATE.fit QINI, half 1 ranks half 2: +0.0014 (SE 0.0016, z 0.9)
# RATE.fit AUTOC, half 2 ranks half 1: +0.0024 (SE 0.0037, z 0.7)
# RATE.fit QINI, half 2 ranks half 1: +0.0015 (SE 0.0011, z 1.4)
# == 2. bite vs response (descriptive)
#        stratum stays mean_D    se
# 1 none changed  2415 -0.171 0.182
# 2     (0, 1/3]   523  2.679 1.422
# 3   (1/3, 2/3]    43 33.913 8.224
# 4     (2/3, 1]    19 70.813 9.794
# HC1 slope of D on the fraction of days changed: +54.71 per 100 (SE 6.40); mean days changed 0.23 of 4.98 available
# == 3. supported immobile-days shift (cap 5)
# lasso propensity on half A (7423 stay-days of 14951): lambda.1se 0.0251; g-hat quantiles 0.450 0.507 0.730 0.922 0.951
# support: 100.0% of the 5345 acting (immobile) stay-days kept under cap 5; 675 of 675 changed days kept
# supported refit in 8 s
# ESS by node, original   2572  2273  2011  1779  1558  1374 (max weight 4.3)
# ESS by node, supported  2572  2270  2006  1774  1549  1359 (max weight 5.4)
# contrast vs natural, per 100 injury-free: original +1.29 (SE 0.34; truth +0.97), supported +1.29 (SE 0.34; truth +0.97)
# CHECK PASS supported contrast within 3 SE of its truth: est +1.29 vs truth +0.97 per 100, |diff| 0.33 vs 3 SE = 1.06
# info original immobile-days contrast vs its truth: z +0.9 (the L2 row, reported)
# == 4. per-day excursion effects (DR, log RR working model) and the death negative control
# injury frame: 24931 stay-days, 5000 stays, 6426 with A = 0, 363 next-day injuries, 111 unexposed; 1537 censored on the day
#   nuisance propensity             cross-fitted AUC 0.709
#   nuisance censoring              cross-fitted AUC 0.689
#   nuisance outcome | A = 1        cross-fitted AUC 0.525
#   nuisance outcome | A = 0        cross-fitted AUC 0.477
#   injury: beta0 (reference state: mobile, Braden 14, not ventilated) +0.16 (SE 0.22; bootstrap CI -0.24, +0.59); immobile -1.47 (SE 0.28), braden -0.064, vent0 -0.04; 111 unexposed events
#   injury: average-state log RR -0.47 (SE 0.13); crude MH log RR within immobile strata -0.41
# death frame, u_strength = 0: 24864 stay-days, 237 deaths
#   nuisance propensity             cross-fitted AUC 0.705
#   nuisance censoring              cross-fitted AUC (constant)
#   nuisance outcome | A = 1        cross-fitted AUC 0.726
#   nuisance outcome | A = 0        cross-fitted AUC 0.511
#   death (negative control), u_strength = 0: beta0 (reference state: mobile, Braden 14, not ventilated) +0.79 (SE 0.28; bootstrap CI +0.22, +1.47); immobile -0.44 (SE 0.39), braden -0.052, vent0 -0.91; 45 unexposed events
#   death (negative control), u_strength = 0: average-state log RR +0.31 (SE 0.18); crude MH log RR within immobile strata +0.26
# death frame, u_strength = 1: 23210 stay-days, 355 deaths
#   nuisance propensity             cross-fitted AUC 0.675
#   nuisance censoring              cross-fitted AUC (constant)
#   nuisance outcome | A = 1        cross-fitted AUC 0.823
#   nuisance outcome | A = 0        cross-fitted AUC 0.828
#   death (negative control), u_strength = 1: beta0 (reference state: mobile, Braden 14, not ventilated) -0.16 (SE 0.19; bootstrap CI -0.48, +0.15); immobile -0.18 (SE 0.25), braden -0.021, vent0 +0.07; 128 unexposed events
#   death (negative control), u_strength = 1: average-state log RR -0.24 (SE 0.16); crude MH log RR within immobile strata -0.61
# CHECK PASS death negative control at u_strength = 0 within 3 SE of zero (average state): log RR +0.31 (SE 0.18); crude MH +0.26
# info death negative control at u_strength = 1 (expected biased: U lowers charting and raises death): adjusted log RR -0.24 (SE 0.16, z -1.5), crude MH -0.61: negative in the crude contrast; the measured history absorbs most of U after adjustment (reported)
# info injury excursion, reference state: log RR +0.16 (SE 0.22); immobile state -1.28: the planted effect lives on immobile days
# figures written to ../figures/full
# numbers added to ../figures/full/numbers_L3.tex
# CHECK PASS elapsed under budget: 0.5 min (budget 8)
# elapsed: 0.5 min
# SELF-CHECK: PASS
