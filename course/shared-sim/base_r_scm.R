# Shared Base-R Structural Causal Model (SCM) & Credence Benchmark Toolkit
# Course: PBHLT 7115 Causal Methods in Public Health
#
# Sourcing this file is side-effect free: it defines functions only and requires
# zero non-CRAN or archived packages (replaces CRAN-archived `simcausal`).
# Run `Rscript course/shared-sim/base_r_scm.R --check` to execute self-tests.

.shared_sim_script_dir <- local({
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- grep("^--file=", args, value = TRUE)
  if (length(file_arg) > 0L) {
    return(dirname(normalizePath(sub("^--file=", "", file_arg[[1L]]), winslash = "/", mustWork = FALSE)))
  }
  for (i in rev(seq_len(sys.nframe()))) {
    ofile <- sys.frame(i)$ofile
    if (!is.null(ofile) && nzchar(ofile)) {
      return(dirname(normalizePath(ofile, winslash = "/", mustWork = FALSE)))
    }
  }
  NULL
})

#' Locate `course/shared-sim/data` from any session subfolder or repo root
find_shared_sim_data_dir <- function(data_dir = NULL) {
  if (!is.null(data_dir) && dir.exists(data_dir)) {
    return(normalizePath(data_dir, winslash = "/", mustWork = TRUE))
  }
  candidates <- unique(c(
    if (!is.null(.shared_sim_script_dir)) file.path(.shared_sim_script_dir, "data"),
    "course/shared-sim/data",
    "pbhlt-7115/course/shared-sim/data",
    "../course/shared-sim/data",
    "../../course/shared-sim/data",
    "../../../course/shared-sim/data",
    "data"
  ))
  for (cand in candidates) {
    if (file.exists(file.path(cand, "credence_pneumonia_observed.csv"))) {
      return(normalizePath(cand, winslash = "/", mustWork = TRUE))
    }
  }
  stop(
    "Could not locate `course/shared-sim/data/credence_pneumonia_observed.csv`. ",
    "Run `python course/shared-sim/generate_credence_benchmarks.py` from the repository root."
  )
}

#' Simulate the Session 1a Pneumonia Vaccine Paradox via explicit structural equations
#'
#' Encodes confounding by indication: older adults and patients with prior
#' pneumonia or prior vaccination are much more likely to receive the current
#' pneumococcal vaccine (`A = 1`) and also carry higher baseline hospitalization
#' risk (`Y = 1`), causing a protective vaccine (`beta_A < 0`) to appear harmful
#' in naive unadjusted comparisons.
simulate_pneumonia_paradox <- function(
  n = 5000L,
  seed = 2026L,
  beta_0 = -2.65,
  beta_A = -0.65,
  beta_age = 0.55,
  beta_prevpn = 1.75,
  beta_priorvax = -0.10,
  alpha_0 = -1.25,
  alpha_age = 0.55,
  alpha_prevpn = 1.65,
  alpha_priorvax = 1.20
) {
  n <- as.integer(n)
  set.seed(as.integer(seed))

  # Exogenous disturbance draws stored so `intervene_scm()` replays the exact same people
  noise <- list(
    z_age = rnorm(n),
    u_prevpn = runif(n),
    u_priorvax = runif(n),
    u_A = runif(n),
    u_Y = runif(n)
  )

  params <- list(
    kind = "pneumonia_paradox",
    n = n,
    seed = as.integer(seed),
    beta_0 = beta_0,
    beta_A = beta_A,
    beta_age = beta_age,
    beta_prevpn = beta_prevpn,
    beta_priorvax = beta_priorvax,
    alpha_0 = alpha_0,
    alpha_age = alpha_age,
    alpha_prevpn = alpha_prevpn,
    alpha_priorvax = alpha_priorvax
  )

  age <- 65 + 12 * noise$z_age
  p_prevpn <- plogis(-1.60 + 0.06 * (age - 65))
  priorPneumonia <- as.integer(noise$u_prevpn < p_prevpn)

  p_priorvax <- plogis(-1.20 + 0.08 * (age - 65))
  priorVaccine <- as.integer(noise$u_priorvax < p_priorvax)

  ps_A <- plogis(
    alpha_0 +
      alpha_age * ((age - 65) / 10) +
      alpha_prevpn * priorPneumonia +
      alpha_priorvax * priorVaccine
  )
  A <- as.integer(noise$u_A < ps_A)

  lp0 <- beta_0 +
    beta_age * ((age - 65) / 10) +
    beta_prevpn * priorPneumonia +
    beta_priorvax * priorVaccine
  p0 <- plogis(lp0)
  p1 <- plogis(lp0 + beta_A)

  Y0 <- as.integer(noise$u_Y < p0)
  Y1 <- as.integer(noise$u_Y < p1)
  Y <- ifelse(A == 1L, Y1, Y0)

  observed <- data.frame(
    ID = seq_len(n),
    age = age,
    priorPneumonia = priorPneumonia,
    priorVaccine = priorVaccine,
    A = A,
    Y = Y
  )

  oracle <- data.frame(
    ID = seq_len(n),
    ps_true = ps_A,
    p0 = p0,
    p1 = p1,
    Y0 = Y0,
    Y1 = Y1,
    ite = Y1 - Y0
  )

  list(
    kind = "pneumonia_paradox",
    observed = observed,
    oracle = oracle,
    noise = noise,
    params = params,
    dagitty = "dag { age -> A; age -> Y; priorPneumonia -> A; priorPneumonia -> Y; priorVaccine -> A; priorVaccine -> Y; A -> Y }"
  )
}

#' Simulate the three fundamental triplet path structures (Fork, Chain, Collider)
#'
#' Generates explicit base-R structural equations for:
#'   1. `fork`:     L -> A, L -> Y, and A -> Y (confounding; adjust for L)
#'   2. `chain`:    A -> M -> Y, plus direct A -> Y (mediation; do NOT adjust for M for total effect)
#'   3. `collider`: A -> C <- Y, plus direct A -> Y (selection/collider; do NOT adjust for C)
simulate_three_structures <- function(
  n = 5000L,
  seed = 7115L,
  fork_effect = 2.0,
  chain_direct = 1.0,
  chain_a_to_m = 1.5,
  chain_m_to_y = 1.2,
  collider_effect = 0.0
) {
  n <- as.integer(n)
  set.seed(as.integer(seed))

  # 1. Confounding Fork: L -> A, L -> Y, A -> Y
  L <- rnorm(n, mean = 0, sd = 1)
  A_fork <- rbinom(n, size = 1, prob = plogis(-0.2 + 1.1 * L))
  eps_fork <- rnorm(n, mean = 0, sd = 1)
  Y0_fork <- 1.0 + 1.8 * L + eps_fork
  Y1_fork <- Y0_fork + fork_effect
  Y_fork <- ifelse(A_fork == 1L, Y1_fork, Y0_fork)

  fork_df <- data.frame(
    id = seq_len(n),
    L = L,
    A = A_fork,
    Y = Y_fork,
    Y0 = Y0_fork,
    Y1 = Y1_fork
  )

  # 2. Mediation Chain: A -> M -> Y (total effect = chain_direct + chain_a_to_m * chain_m_to_y)
  A_chain <- rbinom(n, size = 1, prob = 0.5)
  eps_m <- rnorm(n, mean = 0, sd = 1)
  eps_y_chain <- rnorm(n, mean = 0, sd = 1)
  M0 <- 0.5 + eps_m
  M1 <- 0.5 + chain_a_to_m + eps_m
  M_chain <- ifelse(A_chain == 1L, M1, M0)
  Y0_chain <- 2.0 + chain_m_to_y * M0 + eps_y_chain
  Y1_chain <- 2.0 + chain_direct + chain_m_to_y * M1 + eps_y_chain
  Y_chain <- ifelse(A_chain == 1L, Y1_chain, Y0_chain)

  chain_df <- data.frame(
    id = seq_len(n),
    A = A_chain,
    M = M_chain,
    Y = Y_chain,
    Y0 = Y0_chain,
    Y1 = Y1_chain
  )

  # 3. Collider: A -> C <- Y (default true effect = 0 so conditioning on C creates spurious correlation)
  A_col <- rnorm(n, mean = 0, sd = 1)
  eps_y_col <- rnorm(n, mean = 0, sd = 1)
  Y_col <- collider_effect * A_col + eps_y_col
  p_col <- plogis(-0.4 + 1.3 * A_col + 1.3 * Y_col)
  C_col <- rbinom(n, size = 1, prob = p_col)
  C_score <- 1.3 * A_col + 1.3 * Y_col + rnorm(n, mean = 0, sd = 0.8)

  collider_df <- data.frame(
    id = seq_len(n),
    A = A_col,
    Y = Y_col,
    C = C_col,
    C_score = C_score
  )

  list(
    fork = fork_df,
    chain = chain_df,
    collider = collider_df,
    truths = list(
      fork_ate = fork_effect,
      chain_direct = chain_direct,
      chain_indirect = chain_a_to_m * chain_m_to_y,
      chain_total = chain_direct + chain_a_to_m * chain_m_to_y,
      collider_ate = collider_effect
    )
  )
}

#' General-purpose point-treatment base-R Structural Causal Model
#'
#' Supports measured confounding (`lambda`), unmeasured confounding (`rho`),
#' nonlinear response surfaces, and an optional mediator (`inflammation`) for
#' total vs. direct effect experiments in Sessions 1b, 2a, 2b, and 6b.
simulate_point_scm <- function(
  n = 2000L,
  seed = 7115L,
  tau_direct = 5.0,
  lambda = 1.25,
  rho = 0.0,
  nonlinearity = TRUE,
  include_mediator = TRUE
) {
  n <- as.integer(n)
  set.seed(as.integer(seed))

  noise <- list(
    z_age = rnorm(n),
    u_comorb = rgamma(n, shape = 2.0, rate = 1.0),
    u_sex = runif(n),
    e_bio = rnorm(n, mean = 0, sd = 12),
    U = rnorm(n, mean = 0, sd = 1),
    u_A = runif(n),
    e_med = rnorm(n, mean = 0, sd = 2.5),
    e_Y = rnorm(n, mean = 0, sd = 6.5)
  )

  age <- pmin(pmax(65 + 12 * noise$z_age, 35), 95)
  comorbidity <- noise$u_comorb
  female <- as.integer(noise$u_sex < 0.52)
  biomarker <- 100 + 0.45 * (age - 65) + 3.2 * comorbidity - 4.0 * female + noise$e_bio
  U <- noise$U

  age_s <- (age - 65) / 12
  com_s <- (comorbidity - 2.0) / 1.4
  bio_s <- (biomarker - 105) / 14
  nl_term <- if (isTRUE(nonlinearity)) 0.35 * (age_s^2 - 1.0) + 0.30 * age_s * com_s else 0.0

  logit_ps <- -0.15 + lambda * (0.45 * age_s + 0.40 * com_s + 0.30 * bio_s + 0.20 * nl_term) + rho * U
  ps_true <- plogis(logit_ps)
  A <- as.integer(noise$u_A < ps_true)

  # Optional mediator: inflammation lowered by A = 1 (-3.0 units), which raises recovery (+1.5 per unit lowered = +4.5 indirect)
  med_0 <- 12.0 + 1.8 * com_s + 0.9 * age_s + 0.6 * rho * U + noise$e_med
  med_1 <- med_0 - (if (isTRUE(include_mediator)) 3.0 else 0.0)
  inflammation <- ifelse(A == 1L, med_1, med_0)

  med_coef <- if (isTRUE(include_mediator)) -1.5 else 0.0
  base_prog <- 60.0 - 3.6 * age_s - 4.2 * com_s - 2.2 * bio_s - 2.5 * nl_term - 4.5 * rho * U
  y0 <- base_prog + med_coef * med_0 + noise$e_Y
  y1 <- base_prog + tau_direct + med_coef * med_1 + noise$e_Y
  Y <- ifelse(A == 1L, y1, y0)

  # Collider downstream of both A and Y (e.g. specialty follow-up clinic referral)
  follow_up_referral <- as.integer(plogis(-1.0 + 1.1 * A - 0.08 * (Y - 50)) > runif(n))

  observed <- data.frame(
    id = seq_len(n),
    age = round(age, 2),
    female = female,
    comorbidity = round(comorbidity, 3),
    biomarker = round(biomarker, 2),
    A = A,
    inflammation = round(inflammation, 3),
    Y = round(Y, 3),
    follow_up_referral = follow_up_referral
  )

  oracle <- data.frame(
    id = seq_len(n),
    y0 = y0,
    y1 = y1,
    ite = y1 - y0,
    ps_true = ps_true,
    u = U,
    med_0 = med_0,
    med_1 = med_1
  )

  list(
    kind = "point_scm",
    observed = observed,
    oracle = oracle,
    noise = noise,
    params = list(
      n = n,
      seed = as.integer(seed),
      tau_direct = tau_direct,
      tau_indirect = if (isTRUE(include_mediator)) 4.5 else 0.0,
      tau_total = tau_direct + (if (isTRUE(include_mediator)) 4.5 else 0.0),
      lambda = lambda,
      rho = rho,
      nonlinearity = nonlinearity,
      include_mediator = include_mediator
    )
  )
}

#' Apply an explicit Pearl `do(A = set_A)` intervention to a base-R SCM object
#'
#' Severs all incoming arrows into `A`, assigns `A <- set_A` (scalar 0/1 or length-n
#' policy vector), and propagates forward through downstream structural equations
#' while holding every individual's exogenous noise draws fixed.
intervene_scm <- function(scm_obj, set_A = 1L, set_M = NULL) {
  if (!is.list(scm_obj) || is.null(scm_obj$kind)) {
    stop("`scm_obj` must be returned by `simulate_pneumonia_paradox()` or `simulate_point_scm()`.")
  }
  n <- nrow(scm_obj$observed)
  a_vec <- if (length(set_A) == 1L) rep(as.integer(set_A), n) else as.integer(set_A)
  if (length(a_vec) != n || any(!a_vec %in% c(0L, 1L))) {
    stop("`set_A` must be 0, 1, or a binary integer vector of length n.")
  }

  if (identical(scm_obj$kind, "pneumonia_paradox")) {
    p <- scm_obj$params
    obs <- scm_obj$observed
    lp <- p$beta_0 +
      p$beta_A * a_vec +
      p$beta_age * ((obs$age - 65) / 10) +
      p$beta_prevpn * obs$priorPneumonia +
      p$beta_priorvax * obs$priorVaccine
    prob_y <- plogis(lp)
    y_cf <- as.integer(scm_obj$noise$u_Y < prob_y)
    return(data.frame(
      ID = obs$ID,
      age = obs$age,
      priorPneumonia = obs$priorPneumonia,
      priorVaccine = obs$priorVaccine,
      A = a_vec,
      prob_Y = prob_y,
      Y = y_cf
    ))
  }

  if (identical(scm_obj$kind, "point_scm")) {
    p <- scm_obj$params
    nz <- scm_obj$noise
    age <- pmin(pmax(65 + 12 * nz$z_age, 35), 95)
    comorbidity <- nz$u_comorb
    female <- as.integer(nz$u_sex < 0.52)
    biomarker <- 100 + 0.45 * (age - 65) + 3.2 * comorbidity - 4.0 * female + nz$e_bio
    U <- nz$U

    age_s <- (age - 65) / 12
    com_s <- (comorbidity - 2.0) / 1.4
    bio_s <- (biomarker - 105) / 14
    nl_term <- if (isTRUE(p$nonlinearity)) 0.35 * (age_s^2 - 1.0) + 0.30 * age_s * com_s else 0.0

    med_nat <- 12.0 + 1.8 * com_s + 0.9 * age_s + 0.6 * p$rho * U -
      (if (isTRUE(p$include_mediator)) 3.0 * a_vec else 0.0) + nz$e_med
    med_cf <- if (is.null(set_M)) med_nat else rep(as.numeric(set_M), length.out = n)

    med_coef <- if (isTRUE(p$include_mediator)) -1.5 else 0.0
    base_prog <- 60.0 - 3.6 * age_s - 4.2 * com_s - 2.2 * bio_s - 2.5 * nl_term - 4.5 * p$rho * U
    y_cf <- base_prog + p$tau_direct * a_vec + med_coef * med_cf + nz$e_Y

    return(data.frame(
      id = seq_len(n),
      age = round(age, 2),
      female = female,
      comorbidity = round(comorbidity, 3),
      biomarker = round(biomarker, 2),
      A = a_vec,
      inflammation = round(med_cf, 3),
      Y = y_cf
    ))
  }

  stop("Unsupported SCM kind: ", scm_obj$kind)
}

#' Load the verified Credence semi-synthetic pneumonia benchmark
#'
#' Keeps `oracle_truth.csv` sealed unless `include_oracle = TRUE` so students
#' fit estimators on analyst-visible columns first and unseal ground truth only
#' at the evaluation step.
load_credence_benchmark <- function(
  regime = c("primary", "measured_only"),
  include_oracle = FALSE,
  data_dir = NULL
) {
  regime <- match.arg(regime)
  d_dir <- find_shared_sim_data_dir(data_dir)

  obs_file <- if (identical(regime, "primary")) {
    file.path(d_dir, "credence_pneumonia_observed.csv")
  } else {
    file.path(d_dir, "credence_pneumonia_measured_only_observed.csv")
  }
  oracle_file <- if (identical(regime, "primary")) {
    file.path(d_dir, "credence_pneumonia_oracle_truth.csv")
  } else {
    file.path(d_dir, "credence_pneumonia_measured_only_oracle_truth.csv")
  }
  manifest_file <- file.path(d_dir, "credence_pneumonia_manifest.json")

  observed <- read.csv(obs_file, stringsAsFactors = FALSE)
  manifest <- if (requireNamespace("jsonlite", quietly = TRUE)) {
    jsonlite::fromJSON(manifest_file)
  } else {
    list(manifest_path = manifest_file)
  }

  out <- list(
    regime = regime,
    observed = observed,
    oracle = if (isTRUE(include_oracle)) read.csv(oracle_file, stringsAsFactors = FALSE) else NULL,
    manifest = manifest,
    data_dir = d_dir
  )
  out
}

#' Score one or more causal effect estimates against sealed Credence oracle truth
#'
#' @param estimates Named numeric vector of point estimates, or a data.frame with
#'   columns `estimator`, `estimate`, and optional `ci_low`, `ci_high`.
#' @param oracle_df Data frame read from `credence_pneumonia_oracle_truth.csv`.
#' @param outcome Either `"recovery_score"` (ATE = `mean(ite)`) or `"hospitalized"`
#'   (RD = `mean(hosp_ite)`).
evaluate_against_oracle <- function(
  estimates,
  oracle_df,
  outcome = c("recovery_score", "hospitalized")
) {
  outcome <- match.arg(outcome)
  if (is.null(oracle_df) || !is.data.frame(oracle_df)) {
    stop("`oracle_df` must be a data.frame loaded via `load_credence_benchmark(..., include_oracle = TRUE)$oracle`.")
  }

  truth <- if (identical(outcome, "recovery_score")) {
    mean(oracle_df$ite)
  } else {
    mean(oracle_df$hosp_ite)
  }

  if (is.numeric(estimates)) {
    nms <- names(estimates)
    if (is.null(nms)) nms <- paste0("estimator_", seq_along(estimates))
    est_df <- data.frame(
      estimator = nms,
      estimate = as.numeric(estimates),
      ci_low = NA_real_,
      ci_high = NA_real_,
      stringsAsFactors = FALSE
    )
  } else if (is.data.frame(estimates)) {
    if (!all(c("estimator", "estimate") %in% names(estimates))) {
      stop("`estimates` data.frame must include `estimator` and `estimate` columns.")
    }
    est_df <- data.frame(
      estimator = as.character(estimates$estimator),
      estimate = as.numeric(estimates$estimate),
      ci_low = if ("ci_low" %in% names(estimates)) as.numeric(estimates$ci_low) else NA_real_,
      ci_high = if ("ci_high" %in% names(estimates)) as.numeric(estimates$ci_high) else NA_real_,
      stringsAsFactors = FALSE
    )
  } else {
    stop("`estimates` must be a named numeric vector or data.frame.")
  }

  est_df$outcome <- outcome
  est_df$oracle_truth <- truth
  est_df$bias <- est_df$estimate - truth
  est_df$abs_error <- abs(est_df$bias)
  est_df$covers_truth <- ifelse(
    is.na(est_df$ci_low) | is.na(est_df$ci_high),
    NA,
    est_df$ci_low <= truth & truth <= est_df$ci_high
  )
  rownames(est_df) <- NULL
  est_df
}

# Self-test harness invoked via `Rscript course/shared-sim/base_r_scm.R --check`
if (sys.nframe() == 0L && "--check" %in% commandArgs(trailingOnly = TRUE)) {
  cat("Running shared-sim base-R SCM and Credence verification checks...\n")

  # 1. Pneumonia paradox check: true RD < 0 while naive RD > 0
  pneu <- simulate_pneumonia_paradox(n = 5000L, seed = 2026L)
  cf1 <- intervene_scm(pneu, set_A = 1L)
  cf0 <- intervene_scm(pneu, set_A = 0L)
  true_rd <- mean(cf1$Y - cf0$Y)
  naive_rd <- with(pneu$observed, mean(Y[A == 1L]) - mean(Y[A == 0L]))
  stopifnot(true_rd < -0.03, naive_rd > 0.02, identical(cf1$Y - cf0$Y, pneu$oracle$ite))
  cat(sprintf("  [PASS] Pneumonia paradox: true RD = %+.4f, naive RD = %+.4f\n", true_rd, naive_rd))

  # 2. Three structures check: fork bias corrected, chain blocked by M, collider bias induced by C
  tri <- simulate_three_structures(n = 8000L, seed = 7115L)
  fork_adj <- coef(lm(Y ~ A + L, data = tri$fork))[["A"]]
  chain_tot <- coef(lm(Y ~ A, data = tri$chain))[["A"]]
  chain_dir <- coef(lm(Y ~ A + M, data = tri$chain))[["A"]]
  col_unadj <- coef(lm(Y ~ A, data = tri$collider))[["A"]]
  col_biased <- coef(lm(Y ~ A + C, data = tri$collider))[["A"]]
  stopifnot(
    abs(fork_adj - 2.0) < 0.1,
    abs(chain_tot - 2.8) < 0.12,
    abs(chain_dir - 1.0) < 0.1,
    abs(col_unadj) < 0.06,
    col_biased < -0.15
  )
  cat(sprintf(
    "  [PASS] Three structures: fork adj = %.3f, chain total = %.3f (direct = %.3f), collider unadj = %+.3f vs conditioned = %+.3f\n",
    fork_adj, chain_tot, chain_dir, col_unadj, col_biased
  ))

  # 3. Point SCM + do-intervention check
  pscm <- simulate_point_scm(n = 4000L, seed = 7115L, tau_direct = 5.0, include_mediator = TRUE)
  do1 <- intervene_scm(pscm, set_A = 1L)
  do0 <- intervene_scm(pscm, set_A = 0L)
  stopifnot(abs(mean(do1$Y - do0$Y) - 9.5) < 1e-9)
  cat(sprintf("  [PASS] Point SCM do(A=1) - do(A=0) total effect = %.3f (direct 5.0 + indirect 4.5)\n", mean(do1$Y - do0$Y)))

  # 4. Credence benchmark loader + oracle evaluator check
  b_main <- load_credence_benchmark("primary", include_oracle = TRUE)
  b_clean <- load_credence_benchmark("measured_only", include_oracle = TRUE)
  cov_formula <- recovery_score ~ vax + age + I((pmax(age - 70, 0) / 10)^2) + female + copd * baseline_frailty + prior_pneumonia + prior_vax + comorbidity_count

  fit_clean_naive <- coef(lm(recovery_score ~ vax, data = b_clean$observed))[["vax"]]
  fit_clean_adj <- coef(lm(cov_formula, data = b_clean$observed))[["vax"]]
  eval_clean <- evaluate_against_oracle(c(Naive = fit_clean_naive, Adjusted_X = fit_clean_adj), b_clean$oracle)

  merged_u <- cbind(b_main$observed, u = b_main$oracle$u)
  fit_main_naive <- coef(lm(recovery_score ~ vax, data = b_main$observed))[["vax"]]
  fit_main_adj_x <- coef(lm(cov_formula, data = b_main$observed))[["vax"]]
  fit_main_adj_xu <- coef(lm(update(cov_formula, . ~ . + u), data = merged_u))[["vax"]]
  eval_main <- evaluate_against_oracle(
    c(Naive = fit_main_naive, Adjusted_X = fit_main_adj_x, Oracle_Adjusted_XU = fit_main_adj_xu),
    b_main$oracle
  )
  stopifnot(abs(eval_clean$bias[2]) < 0.6, abs(eval_main$bias[3]) < 0.6, abs(eval_main$bias[2]) > abs(eval_main$bias[3]))
  print(eval_main, digits = 3)
  cat("All shared-sim checks PASSED.\n")
}
