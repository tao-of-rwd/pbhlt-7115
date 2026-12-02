# The simulated ICU of the PBHLT 7115 clinical arc: one world for lectures C1-C3.
#
# Sourcing this file is SIDE-EFFECT FREE: it defines parameters and functions,
# reads nothing and writes nothing.  `Rscript sim_icu.R --check` runs the
# calibration self-test and prints PASS / FAIL per target (exit 1 on any FAIL).
#
# The stay.  Six decision days t = 1..6.  Each morning the record
# L_t = (braden_t, immobile_t, map_t, labn_t) is written; the true turning
# decision T_t follows perceived risk (confounding by indication); the chart
# records A_t (equal to T_t unless sens or spec < 1); at the end of the day
# the stay may leave (C_t = 0: discharge or death, neither caused by T_t);
# next morning the injury Y_{t+1} is found (monotone: once 1, always 1).
# Baseline W is generated from a latent acuity U the analyst never sees.
# With u_strength > 0, U also drives T_t, Y_{t+1} and death: the
# unmeasured-confounding world that the death negative control must detect.
# Turning protects only on immobile days (effect_mode = "immobile_only"), so
# C3's heterogeneity is real here even though the real data found none.
#
# Node order of the wide frame (lmtp's): W, L_1, A_1, C_1, Y_2, L_2, A_2, C_2,
# Y_3, ..., L_6, A_6, C_6, Y_7.  Blanking follows the research repo's
# build_wide(): after a stay leaves (C_t = 0), every later L, A, C and Y is NA
# (C_t = 1 means still observed after day t); after the first injury, later L
# and A are NA, C is 1 and Y is carried forward as 1.
#
# What it holds
#   sim_icu()                 n stays -> list(wide, long, noise, oracle)
#   to_point()                the landmark (point-treatment) frame
#   truth_point(), truth_policy(), truth_cate()   oracle values, one per estimand row
#   pol_*                     policies  policy(t, state, a_nat) -> a_t
#   lmtp_shift_*              lmtp shift functions (repo port)
#   g_design(), g_predict()   the one design matrix of the frozen propensity model
#   supported_rule(), support_matrix(), supported_policy()   supported shifts
#   weight_summary(), policy_bite()   repo ports
#   sim_check()               the calibration self-test behind --check
#
# Every exogenous draw is stored as a uniform or normal in `noise`, so a
# counterfactual world (another policy, another effect_mode) replays the SAME
# stays with the same luck: only the structural equations change.

SIM_DAYS <- 1:6
W_COLS   <- c("age", "female", "braden0", "mobility0", "map0", "vent0", "vaso0", "labn0")
L_COLS   <- c("braden", "immobile", "map", "labn")

# Tuned intercepts (the calibration job; targets and realised values in
# sim_calibration.md).  Slopes are part of the structure and stay put.
SIM_PAR <- c(
  g0     = -0.10,   # turning:   g_t = plogis(g0 + 0.10 (14 - braden_t) + 0.7 immobile_t + 0.35 log1p(labn_t) + 0.6 T_{t-1} + 0.4 vent0 - u_strength U)
  imm0   = -0.65,   # immobility: plogis(imm0 + 0.9 immobile_{t-1} + 0.35 (14 - braden_t) + 0.8 vent0 - 0.3 T_{t-1})
  disch0 = -3.40,   # discharge: plogis(disch0 + 0.25 (braden_t - 14) - 0.8 immobile_t)
  death0 = -5.20,   # death:     plogis(death0 + 0.08 (70 - map_t) + 0.9 vaso0 + 0.5 vent0 + u_strength U)
  y0     = -3.95,   # injury:    plogis(y0 + 0.12 (14 - braden_t) + 0.9 immobile_t + 0.05 (70 - map_t) + 0.4 vent0 + u_strength U + beta_A(t))
  drift  =  0.15,   # Braden:    braden_t = braden_{t-1} + drift - 0.4 vent0 + 0.3 T_{t-1} + N(0, 1)
  lab0   =  1.00)   # labs:      labn_t ~ Pois(exp(lab0 + 0.5 log1p(labn_{t-1}) + 0.3 immobile_t))
MOB_CUTS <- c(-2.2, -0.2, 1.6)   # ordered-logit cuts of mobility0 on braden0 (1-2 = immobile)
# Truth functions use their own seed stream, offset from the observed draw (seed
# 7115 in the scripts), so an oracle never shares initial uniforms with the sample
# it is compared with (Codex review 2026-10-22).
TRUTH_SEED <- 7115L + 1000000L

SIM_BETA <- -1.6                 # default beta_A: the logit effect of turning on an immobile day (tuned, see sim_calibration.md)

clip <- function(x, lo, hi) pmin(pmax(x, lo), hi)

# --- Noise and baseline -------------------------------------------------------------

#' Every exogenous draw of n stays: baseline draws and one n x 6 matrix per
#' daily equation.  Uniforms become Bernoulli / Poisson draws by inversion,
#' so a counterfactual world reuses the same luck.
sim_noise <- function(n, seed) {
  set.seed(seed)
  m <- function() matrix(runif(n * 6), n, 6)
  z <- function() matrix(rnorm(n * 6), n, 6)
  list(n = n, seed = seed,
       U = rnorm(n), age = rnorm(n), female = runif(n), braden0 = rnorm(n),
       mobility0 = runif(n), map0 = rnorm(n), vent0 = runif(n), vaso0 = runif(n), labn0 = runif(n),
       e_braden = z(), u_immobile = m(), e_map = z(), u_labn = m(),
       u_A = m(), u_chart = m(), u_disch = m(), u_death = m(), u_Y = m())
}

#' Baseline W from the latent acuity U (never returned in W).
sim_baseline <- function(nz) {
  U <- nz$U
  age      <- clip(65 + 14 * nz$age, 18, 95)
  female   <- as.integer(nz$female < 0.45)
  braden0  <- clip(round(15 - 2.2 * U + 1.5 * nz$braden0), 6, 23)
  lat      <- 0.45 * (braden0 - 14) + qlogis(nz$mobility0)       # ordered logit on braden0
  mobility0 <- 1L + (lat > MOB_CUTS[1]) + (lat > MOB_CUTS[2]) + (lat > MOB_CUTS[3])
  map0     <- 75 - 4 * U + 10 * nz$map0
  vent0    <- as.integer(nz$vent0 < plogis(-1.2 + 0.9 * U))
  vaso0    <- as.integer(nz$vaso0 < plogis(-1.6 + 1.0 * U))
  labn0    <- qpois(nz$labn0, exp(1.3 + 0.35 * U + 0.4 * vent0))
  list(W = data.frame(age, female, braden0, mobility0, map0, vent0, vaso0, labn0), U = U)
}

# --- The daily structural equations ---------------------------------------------------

#' Days 1..6 for every stay, vectorised over stays.  Returns n x 6 matrices in
#' the observed convention (NA once a stay is gone or past its injury).
#'   policy       NULL (natural course) or policy(t, state, a_nat) -> T_t
#'   L1           optional data.frame(braden, immobile, map, labn) to start
#'                from a given day-1 record (truth_cate conditions on it)
#'   censor_from  first day on which leaving is possible (truth_cate keeps
#'                the landmark condition C_1 = 1 by starting at day 2)
#'   force_T1     0 or 1 sets T_1 and leaves days 2..6 natural (the point
#'                row's intervention; the same as policy = pol_point(a), faster)
sim_days <- function(W, U, nz, policy, effect_mode, beta_A, u_strength, sens, spec,
                     censor, L1 = NULL, censor_from = 1L, force_T1 = NULL) {
  n <- nrow(W)
  M <- function() matrix(NA_real_, n, 6)
  braden <- immobile <- map <- labn <- Tt <- A <- g <- C <- Y <- M()
  disch <- death <- matrix(NA_integer_, n, 6)
  active <- rep(TRUE, n)                      # observed and injury-free this morning
  p_braden <- W$braden0; p_imm <- as.integer(W$mobility0 <= 2)
  p_map <- W$map0; p_labn <- W$labn0; a_prev <- rep(0L, n)
  fb <- if (effect_mode == "none") 0 else 1     # "none" switches every T -> Y path off, feedback included
  for (t in SIM_DAYS) {
    # L_t: slow recovery plus treatment feedback (T_{t-1} raises Braden, lowers immobility)
    if (t == 1L && !is.null(L1)) {
      b <- L1$braden; im <- L1$immobile; mp <- L1$map; lb <- L1$labn
    } else {
      b  <- clip(round(p_braden + SIM_PAR[["drift"]] - 0.4 * W$vent0 + 0.3 * fb * a_prev + nz$e_braden[, t]), 6, 23)
      im <- as.integer(nz$u_immobile[, t] <
              plogis(SIM_PAR[["imm0"]] + 0.9 * p_imm + 0.35 * (14 - b) + 0.8 * W$vent0 - 0.3 * fb * a_prev))
      mp <- 0.7 * p_map + 22.5 - 3 * W$vaso0 + 6 * nz$e_map[, t]
      lb <- qpois(nz$u_labn[, t], exp(SIM_PAR[["lab0"]] + 0.5 * log1p(p_labn) + 0.3 * im))
    }
    # T_t: turning follows perceived risk; the policy may override the natural draw
    gt <- plogis(SIM_PAR[["g0"]] + 0.10 * (14 - b) + 0.7 * im + 0.35 * log1p(lb) +
                 0.6 * a_prev + 0.4 * W$vent0 - u_strength * U)
    a_nat <- as.integer(nz$u_A[, t] < gt)
    a <- if (!is.null(force_T1) && t == 1L) rep(as.integer(force_T1), n)
         else if (is.null(policy) || !is.null(force_T1)) a_nat
         else {
           state <- data.frame(W, braden = b, immobile = im, map = mp, labn = lb, a_prev = a_prev)
           as.integer(policy(t, state, a_nat))
         }
    # A_t: the chart; sensitivity rises with measurement intensity
    sens_t <- plogis(qlogis(sens) + 0.3 * log1p(lb) + 0.3 * im)
    chart <- a * (nz$u_chart[, t] < sens_t) + (1L - a) * (nz$u_chart[, t] < 1 - spec)
    # C_t: discharge and death at the end of the day; neither depends on T_t
    leave <- dth <- rep(FALSE, n)
    if (censor && t >= censor_from) {
      h_d <- plogis(SIM_PAR[["disch0"]] + 0.25 * (b - 14) - 0.8 * im)
      h_m <- plogis(SIM_PAR[["death0"]] + 0.08 * (70 - mp) + 0.9 * W$vaso0 + 0.5 * W$vent0 + u_strength * U)
      dth <- nz$u_death[, t] < h_m
      leave <- dth | (nz$u_disch[, t] < h_d)
    }
    # Y_{t+1}: the injury hazard, with the turning effect on the chosen scale
    beta_t <- switch(effect_mode,
                     immobile_only  = beta_A * a * im,
                     constant_logit = beta_A * a,
                     none           = 0)
    h_y <- plogis(SIM_PAR[["y0"]] + 0.12 * (14 - b) + 0.9 * im + 0.05 * (70 - mp) +
                  0.4 * W$vent0 + u_strength * U + beta_t)
    y <- !leave & (nz$u_Y[, t] < h_y)          # an injury is found only if the stay is still here
    k <- active
    braden[k, t] <- b[k]; immobile[k, t] <- im[k]; map[k, t] <- mp[k]; labn[k, t] <- lb[k]
    Tt[k, t] <- a[k]; A[k, t] <- chart[k]; g[k, t] <- gt[k]
    C[k, t] <- as.integer(!leave[k]); Y[k, t] <- as.integer(y[k])
    disch[k, t] <- as.integer(leave[k] & !dth[k]); death[k, t] <- as.integer(dth[k])
    p_braden <- b; p_imm <- im; p_map <- mp; p_labn <- lb; a_prev <- a
    active <- active & !leave & !y
  }
  # build_wide()'s carry-forward: after the first injury C is 1 and Y stays 1
  for (t in 1:5) {
    ev <- !is.na(Y[, t]) & Y[, t] == 1
    C[ev, (t + 1):6] <- 1; Y[ev, (t + 1):6] <- 1
  }
  list(braden = braden, immobile = immobile, map = map, labn = labn, T = Tt, A = A, g = g,
       C = C, Y = Y, disch = disch, death = death)
}

first_day <- function(M) {                  # first day with a 1, NA if none
  d <- rep(NA_integer_, nrow(M))
  for (t in rev(seq_len(ncol(M)))) d[!is.na(M[, t]) & M[, t] == 1] <- t
  d
}

# --- The simulator -------------------------------------------------------------------

#' n stays, seeded.  Returns
#'   wide    id, W, then L_t, A_t, C_t, Y_{t+1} for t = 1..6 in lmtp's node order
#'   long    one row per OBSERVED stay-day: id, t, W, L_t, a_prev (charted A_{t-1},
#'           0 on day 1), A, C, disch, death, Y_next, and the oracle columns
#'           T (turning delivered) and g (the true propensity)
#'   noise   every exogenous draw (pass it back as `noise` to replay the stays)
#'   oracle  id, U, T_1..T_6, g_1..g_6, event_day (the morning the injury is found),
#'           exit_day, death_day, disch_day
sim_icu <- function(n, seed, policy = NULL,
                    effect_mode = c("immobile_only", "constant_logit", "none"),
                    beta_A = SIM_BETA, u_strength = 0, sens = 1, spec = 1, censor = TRUE,
                    noise = NULL) {
  effect_mode <- match.arg(effect_mode)
  nz <- if (is.null(noise)) sim_noise(n, seed) else noise
  if (nz$n != n) stop("sim_icu: noise was drawn for ", nz$n, " stays, not ", n)
  base <- sim_baseline(nz); W <- base$W
  d <- sim_days(W, base$U, nz, policy, effect_mode, beta_A, u_strength, sens, spec, censor)
  wide <- data.frame(id = seq_len(n), W)
  for (t in SIM_DAYS) {
    wide[[paste0("braden_", t)]] <- d$braden[, t]; wide[[paste0("immobile_", t)]] <- d$immobile[, t]
    wide[[paste0("map_", t)]] <- d$map[, t];       wide[[paste0("labn_", t)]] <- d$labn[, t]
    wide[[paste0("A_", t)]] <- d$A[, t]; wide[[paste0("C_", t)]] <- d$C[, t]
    wide[[paste0("Y_", t + 1)]] <- d$Y[, t]
  }
  obs <- which(!is.na(d$A))                       # observed stay-days, stay-major within day
  i <- row(d$A)[obs]; t <- col(d$A)[obs]
  A_prev <- cbind(0L, d$A[, 1:5])                  # the charted decision of the day before (0 on day 1)
  long <- data.frame(id = i, t = t, W[i, ],
                     braden = d$braden[obs], immobile = d$immobile[obs], map = d$map[obs], labn = d$labn[obs],
                     a_prev = A_prev[obs], T = d$T[obs], g = d$g[obs],
                     A = d$A[obs], C = d$C[obs], disch = d$disch[obs], death = d$death[obs], Y_next = d$Y[obs])
  long <- long[order(long$id, long$t), ]; rownames(long) <- NULL
  oracle <- data.frame(id = seq_len(n), U = base$U, d$T, d$g,
                       event_day = first_day(d$Y) + 1L, death_day = first_day(d$death), disch_day = first_day(d$disch))
  names(oracle)[3:14] <- c(paste0("T_", SIM_DAYS), paste0("g_", SIM_DAYS))
  oracle$exit_day <- pmin(oracle$death_day, oracle$disch_day, na.rm = TRUE)
  list(wide = wide, long = long, noise = nz, oracle = oracle, truth_world = FALSE,
       settings = list(effect_mode = effect_mode, beta_A = beta_A, u_strength = u_strength,
                       sens = sens, spec = spec, censor = censor))
}

#' The landmark frame: stays still in the ICU at the end of day 1 (C_1 = 1,
#' which depends on L_1 but not on A_1, so the point estimand is well
#' defined; every stay is injury-free when A_1 is decided).  A = A_1;
#' Y = injury by day 7, with a stay that left injury-free counted as 0.
#' Covariates: W and the day-1 record L_1.  Given the whole sim object it
#' also carries the oracle T (turning delivered on day 1).
to_point <- function(x) {
  wide <- if (is.data.frame(x)) x else x$wide
  keep <- !is.na(wide$C_1) & wide$C_1 == 1
  Ymat <- as.matrix(wide[keep, paste0("Y_", 2:7)])
  out <- data.frame(id = wide$id[keep], wide[keep, W_COLS],
                    wide[keep, paste0(L_COLS, "_1")],
                    A = wide$A_1[keep], Y = as.integer(rowSums(Ymat == 1, na.rm = TRUE) > 0))
  if (!is.data.frame(x)) out$T <- x$oracle$T_1[keep]
  out
}

# --- Policies ---------------------------------------------------------------------
# policy(t, state, a_nat) -> a_t, vectorised over stays.  `state` is a data.frame
# with W, the morning record (braden, immobile, map, labn) and a_prev = T_{t-1};
# a_nat is the natural draw, which an MTP reads and a static / dynamic rule ignores.

pol_natural    <- function(t, state, a_nat) a_nat
pol_always     <- function(t, state, a_nat) rep(1L, length(a_nat))
pol_never      <- function(t, state, a_nat) rep(0L, length(a_nat))   # positivity exhibit only
pol_dynamic    <- function(t, state, a_nat) as.integer(state$braden <= 14)
pol_responsive <- function(t, state, a_nat) ifelse(state$braden <= 14, 1L, a_nat)
pol_immobile   <- function(t, state, a_nat) ifelse(state$immobile == 1L, 1L, a_nat)
pol_point      <- function(a) { force(a); function(t, state, a_nat) if (t == 1L) rep(as.integer(a), length(a_nat)) else a_nat }

# lmtp shift functions, ported from the research repo's het_common.R (policy_always /
# policy_responsive / policy_immobile_only); braden_t and immobile_t are the
# same-day morning record here.
lmtp_shift_always <- function(data, trt) rep(1L, nrow(data))
lmtp_shift_responsive <- function(data, trt) {
  d <- sub("A_", "braden_", trt)
  ifelse(!is.na(data[[d]]) & data[[d]] <= 14, 1L, data[[trt]])
}
lmtp_shift_immobile <- function(data, trt) {
  d <- sub("A_", "immobile_", trt)
  ifelse(!is.na(data[[d]]) & data[[d]] == 1L, 1L, data[[trt]])
}

#' The node names lmtp and ltmle need, and the list shape the repo ports take.
lmtp_nodes <- function() list(
  trt = paste0("A_", SIM_DAYS), cens = paste0("C_", SIM_DAYS), outcomes = paste0("Y_", SIM_DAYS + 1),
  time_vary = lapply(SIM_DAYS, function(t) paste0(L_COLS, "_", t)), baseline = W_COLS)
sim_w <- function(wide) c(list(wide = wide), lmtp_nodes())

# --- Oracle values ----------------------------------------------------------------------

#' The point row: risk of injury by day 7 among landmark stays when T_1 = a and
#' days 2..6 follow the natural course of the intervened history; discharge
#' kept and counted as injury-free, exactly as to_point() codes it.
truth_point <- function(a, n = 2e5, seed = TRUTH_SEED, effect_mode = "immobile_only", beta_A = SIM_BETA,
                        u_strength = 0) {
  nz <- sim_noise(n, seed); base <- sim_baseline(nz)
  d <- sim_days(base$W, base$U, nz, NULL, effect_mode, beta_A, u_strength, 1, 1, censor = TRUE, force_T1 = a)
  keep <- !is.na(d$C[, 1]) & d$C[, 1] == 1
  y <- as.numeric(rowSums(d$Y[keep, ] == 1, na.rm = TRUE) > 0)
  c(value = mean(y), mc_se = sd(y) / sqrt(length(y)))
}

#' The longitudinal rows: P(injury-free by day 7) under a policy with censoring
#' removed (lmtp's survival estimand), by re-simulation at n stays.
truth_policy <- function(policy, n = 2e5, seed = TRUTH_SEED, ...) {
  s <- sim_icu(n, seed, policy = policy, censor = FALSE, ...)
  v <- mean(s$wide$Y_7 == 0)
  c(value = v, mc_se = sqrt(v * (1 - v) / n))
}

#' The CATE row: E[Y^1 - Y^0 | W, L_1] for every landmark stay, by K
#' conditional replicates of days 1..6 from the stay's own covariates (fresh
#' luck each replicate, shared between the two arms; C_1 = 1 held because the
#' stay is a landmark stay; discharge kept from day 2).  `x` is the sim object
#' or a to_point() frame.  Requires u_strength = 0: with U in play the CATE
#' given the observed covariates would also need U | W.
#' Returns cate (per stay), vte = Var(cate) minus the Monte Carlo noise it
#' carries, vte_mc_se (a delta-method Monte Carlo SE, not sampling over
#' stays), the noise floor removed, ate, and the per-stay Q1, Q0.
truth_cate <- function(x, K = 50, seed = TRUTH_SEED, effect_mode = "immobile_only", beta_A = SIM_BETA,
                       u_strength = 0) {
  if (u_strength != 0) stop("truth_cate is defined for u_strength = 0")
  p <- if (is.data.frame(x)) x else to_point(x$wide)
  W <- p[, W_COLS]; m <- nrow(W)
  L1 <- data.frame(braden = p$braden_1, immobile = p$immobile_1, map = p$map_1, labn = p$labn_1)
  s1 <- s2 <- y1 <- y0 <- numeric(m)
  for (k in seq_len(K)) {
    nz <- sim_noise(m, seed + k)
    yk <- lapply(c(1L, 0L), function(a) {
      d <- sim_days(W, U = rep(0, m), nz, NULL, effect_mode, beta_A, 0, 1, 1,
                    censor = TRUE, L1 = L1, censor_from = 2L, force_T1 = a)
      as.numeric(rowSums(d$Y == 1, na.rm = TRUE) > 0)
    })
    dk <- yk[[1]] - yk[[2]]
    s1 <- s1 + dk; s2 <- s2 + dk^2; y1 <- y1 + yk[[1]]; y0 <- y0 + yk[[2]]
  }
  cate <- s1 / K
  within <- (s2 - K * cate^2) / (K - 1)       # replicate variance of Y^1 - Y^0 per stay
  floor <- mean(within / K)                    # the Monte Carlo noise in Var(cate)
  vte <- var(cate) - floor
  dev <- cate - mean(cate)
  vte_mc_se <- sqrt(sum(4 * dev^2 * within / K + 2 * (within / K)^2)) / m   # approximate (dev carries MC noise; see sim_calibration.md)
  list(cate = cate, vte = vte, vte_mc_se = vte_mc_se, noise_floor = floor,
       ate = mean(cate), Q1 = y1 / K, Q0 = y0 / K, K = K)
}

# --- The frozen propensity model and supported shifts ----------------------------------

#' One design matrix for the daily propensity P(A_t = 1 | history), used by
#' the estimation scripts and by supported_rule() alike: the morning record,
#' the previous charted decision, day dummies and W.  `t` may be a scalar or
#' one value per row (a long frame).
g_design <- function(state, a_prev, t) {
  day <- if (length(t) == 1L) rep(t, nrow(state)) else t
  X <- cbind(as.matrix(state[, W_COLS]), as.matrix(state[, L_COLS]), a_prev = a_prev,
             sapply(2:6, function(d) as.integer(day == d)))
  colnames(X) <- c(W_COLS, L_COLS, "a_prev", paste0("day", 2:6))
  X
}

#' Predicted propensity from a glm (fitted on data.frame(A, g_design(...))),
#' a glmnet or a cv.glmnet object.
g_predict <- function(g_fit, X) {
  if (inherits(g_fit, "cv.glmnet")) as.numeric(predict(g_fit, X, s = "lambda.1se", type = "response"))
  else if (inherits(g_fit, "glmnet")) as.numeric(predict(g_fit, X, type = "response"))
  else as.numeric(predict(g_fit, newdata = as.data.frame(X), type = "response"))
}

#' A supported variant of a policy, as a policy: on each day the policy's
#' decision is enforced only while the stay's running product of 1 / g-hat
#' over its enforced days stays at or under `cap`; otherwise care is left as
#' observed (a_nat).  A day is "enforced" when the policy fixes the decision
#' regardless of the natural draw (a static or dynamic rule every day, an
#' MTP on the days it acts), and its weight is 1 / g-hat(a_t | history) from
#' the frozen model, so the same rule serves estimation (support_matrix)
#' and truth (truth_policy).  The rule is stateful across days of one
#' simulation: call it in day order; it resets when t = 1.
supported_rule <- function(g_fit, cap, policy) {
  force(g_fit); force(cap); force(policy)
  running <- enforced <- NULL            # kept in the closure: environment(rule)$enforced after a call
  rule <- function(t, state, a_nat) {
    if (t == 1L) running <<- rep(1, length(a_nat))
    a_pol <- as.integer(policy(t, state, a_nat))
    forced <- a_pol == as.integer(policy(t, state, 1L - a_nat))   # the policy ignores the natural draw
    ghat <- g_predict(g_fit, g_design(state, state$a_prev, t))
    w <- ifelse(a_pol == 1L, ghat, 1 - ghat)
    keep <- forced & running / w <= cap
    keep[is.na(keep)] <- FALSE
    running[keep] <<- running[keep] / w[keep]
    enforced <<- keep
    ifelse(keep, a_pol, a_nat)
  }
  rule
}

#' The support matrix of a supported rule along the OBSERVED histories of a
#' wide frame: 1 on the stay-days the rule enforces, 0 where care is left as
#' observed, NA where A_t is blank.  Feed it to supported_policy().
support_matrix <- function(rule, wide) {
  n <- nrow(wide); trt <- lmtp_nodes()$trt
  S <- matrix(NA_integer_, n, 6, dimnames = list(NULL, trt))
  for (t in SIM_DAYS) {
    obs <- !is.na(wide[[trt[t]]])
    state <- data.frame(wide[, W_COLS], wide[, paste0(L_COLS, "_", t)],
                        a_prev = if (t == 1L) 0L else wide[[trt[t - 1]]])
    names(state) <- c(W_COLS, L_COLS, "a_prev")
    for (cl in L_COLS) state[[cl]][!obs] <- 0          # blank days: harmless filler, never kept
    state$a_prev[is.na(state$a_prev)] <- 0L
    a_nat <- ifelse(obs, wide[[trt[t]]], 0L)
    rule(t, state, a_nat)
    enf <- environment(rule)$enforced
    S[obs, t] <- as.integer(enf[obs])
  }
  S
}

#' A supported variant of a policy: the original shift applied only on the
#' stay-days the support matrix marks 1; elsewhere care is left as observed.
#' `support` is a row-aligned matrix (nrow = nrow(wide)) with the A_d names
#' as columns, captured by the closure: lmtp passes shifts only the declared
#' node columns, so support can never travel as a column of the data. Always
#' mtp = TRUE.
supported_policy <- function(policy, support) {
  force(policy); force(support)
  function(data, trt) {
    stopifnot(nrow(data) == nrow(support), trt %in% colnames(support))
    s <- support[, trt]
    a <- policy(data, trt)
    ifelse(!is.na(s) & s == 1L, a, data[[trt]])
  }
}

# --- Weights and bite (repo ports) ---------------------------------------------------

#' lmtp stores NODE density ratios; the weight that matters is their
#' cumulative product. ESS at each node over all stays (zeros contribute
#' nothing), the final-node weight quantiles, and the inconclusive flag:
#' any node's ESS under `ess_floor` of the stays, or a zero / non-finite
#' weight sum.
weight_summary <- function(fit, ess_floor) {
  r <- fit$density_ratios; cum <- t(apply(r, 1, cumprod))
  ess <- apply(cum, 2, function(wt) { s <- sum(wt); if (!is.finite(s) || s <= 0) 0 else s^2 / sum(wt^2) })
  last <- cum[, ncol(cum)]
  list(ess_by_node = unname(ess), ess_final = unname(ess[length(ess)]),
       p99 = unname(quantile(last, .99)), max = max(last),
       inconclusive = any(ess < ess_floor * nrow(r)) || any(!is.finite(ess)))
}

#' Per stay: the decision days available to the policy (observed, pre-event,
#' uncensored: A_d not NA) and the days on which the policy's shift would
#' change the observed A_d. Descriptive: both counts are post-baseline.
#' (`w` is sim_w(wide); the stay key is `id` here, not the repo's.)
policy_bite <- function(w, policy) {
  wide <- w$wide
  avail <- changed <- integer(nrow(wide))
  for (trt in w$trt) {
    a <- wide[[trt]]
    s <- policy(wide, trt)
    obs <- !is.na(a)
    if (any(obs & is.na(s))) stop("policy_bite: the shift is blank on an observed decision day (", trt, ")")
    avail <- avail + obs
    changed <- changed + (obs & s != a & obs)
  }
  data.frame(id = wide$id, days_available = avail, days_changed = changed,
             frac_changed = ifelse(avail > 0, changed / avail, NA_real_))
}

# --- The calibration self-test (--check) --------------------------------------------

#' Cumulative always-adequate weights from the TRUE propensity: 1{A_t = 1}/g_t
#' on observed days, 1 after an injury (the outcome is settled), 0 after
#' censoring; shaped like an lmtp fit for weight_summary().
true_always_ratios <- function(s) {
  A <- as.matrix(s$wide[, paste0("A_", SIM_DAYS)]); G <- as.matrix(s$oracle[, paste0("g_", SIM_DAYS)])
  Yp <- cbind(0, as.matrix(s$wide[, paste0("Y_", 2:6)]))          # injury known before day t
  r <- ifelse(!is.na(A), (A == 1) / G, ifelse(!is.na(Yp) & Yp == 1, 1, 0))
  list(density_ratios = r)
}

#' The blanking rule, row by row: an observed day is complete; a day after the
#' injury has L and A blank, C = 1 and Y = 1; a day after leaving is all blank.
blanking_ok <- function(wide) {
  for (t in SIM_DAYS) {
    L <- as.matrix(wide[, paste0(L_COLS, "_", t)]); A <- wide[[paste0("A_", t)]]
    C <- wide[[paste0("C_", t)]]; Y <- wide[[paste0("Y_", t + 1)]]
    obs  <- !is.na(A) & rowSums(is.na(L)) == 0 & !is.na(C) & !is.na(Y)
    post <- is.na(A) & rowSums(is.na(L)) == 4 & !is.na(C) & C == 1 & !is.na(Y) & Y == 1
    gone <- is.na(A) & rowSums(is.na(L)) == 4 & is.na(C) & is.na(Y)
    if (t == 1L && !all(obs)) return(FALSE)
    if (!all(obs | post | gone)) return(FALSE)
  }
  TRUE
}

sim_check <- function() {
  t0 <- proc.time()[["elapsed"]]
  fails <- 0L
  gate <- function(name, value, ok, fmt = "%.3f", note = "") {
    cat(sprintf("%-4s %-52s %s %s\n", if (ok) "PASS" else "FAIL", name, sprintf(fmt, value), note))
    if (!ok) fails <<- fails + 1L
    invisible(value)
  }
  info <- function(name, value, fmt = "%.3f") cat(sprintf("info %-52s %s\n", name, sprintf(fmt, value)))

  cat("== observed world, effect_mode = immobile_only, u_strength = 0 ==\n")
  full <- sim_icu(5000, 7115); smoke <- sim_icu(800, 7115)
  lg <- full$long
  gate("prevalence of charted A (stay-days)", mean(lg$A), abs(mean(lg$A) - 0.70) <= 0.05, note = "target 0.70 (+/- 0.05)")
  gate("immobile-day share", mean(lg$immobile), abs(mean(lg$immobile) - 0.35) < 0.05, note = "target 0.35")
  nc <- sim_icu(5000, 7115, censor = FALSE)
  inc <- mean(nc$wide$Y_7)
  gate("cumulative incidence by day 7, no censoring", inc, inc >= 0.07 & inc <= 0.11, note = "target 0.09")
  ue <- sum(lg$A == 0 & lg$Y_next == 1); ues <- sum(smoke$long$A == 0 & smoke$long$Y_next == 1)
  gate("unexposed next-day injury events, n = 5,000", ue, ue >= 100, "%d", note = ">= 100")
  gate("unexposed next-day injury events, n = 800", ues, ues >= 15, "%d", note = ">= 15")
  cens <- mean(!is.na(full$oracle$exit_day))
  gate("censored by day 6", cens, cens >= 0.30 & cens <= 0.35, note = "target 0.30-0.35")
  info("  of which death", mean(!is.na(full$oracle$death_day)))
  gate("min true propensity g_t", min(lg$g), min(lg$g) >= 0.15, note = ">= 0.15")
  gate("max true propensity g_t", max(lg$g), max(lg$g) <= 0.975, note = "<= 0.975 (about 0.97)")
  ws <- weight_summary(true_always_ratios(full), 0.10)
  gate("always: ESS at the last node / stays (true g)", ws$ess_final / 5000, is.finite(ws$max) && ws$ess_final >= 0.10 * 5000, note = ">= 0.10")
  info("  always: max cumulative weight", ws$max, "%.1f")
  info("  always: p99 cumulative weight", ws$p99, "%.1f")
  gate("no NA outside the blanking rule (wide)", blanking_ok(full$wide) && blanking_ok(smoke$wide), blanking_ok(full$wide) && blanking_ok(smoke$wide), "%d")
  pt <- to_point(full)
  gate("to_point rows = stays with C_1 = 1", nrow(pt), nrow(pt) == sum(full$wide$C_1 == 1, na.rm = TRUE), "%d")
  gate("to_point: A and Y complete", sum(is.na(pt$A)) + sum(is.na(pt$Y)), !anyNA(pt$A) && !anyNA(pt$Y), "%d")
  info("  point-frame incidence", mean(pt$Y))
  info("  point-frame prevalence of A", mean(pt$A))

  cat("== oracle values (n = 200,000, no censoring) ==\n")
  tp <- sapply(list(natural = pol_natural, always = pol_always, dynamic = pol_dynamic,
                    responsive = pol_responsive, immobile = pol_immobile), truth_policy)
  for (p in colnames(tp)) info(sprintf("  P(injury-free by day 7) %-10s", p), tp["value", p], "%.4f")
  gap <- tp["value", "always"] - tp["value", "natural"]; se <- sqrt(sum(tp["mc_se", c("always", "natural")]^2))   # arms share noise: this independent-arm SE is conservative
  gate("always > natural under immobile_only (per 100)", 100 * gap, gap > 3 * se, "%.2f", note = sprintf("> 3 MC SE (%.2f)", 300 * se))
  tn <- sapply(list(natural = pol_natural, always = pol_always), truth_policy, n = 1e5, effect_mode = "none")
  gapn <- tn["value", "always"] - tn["value", "natural"]; sen <- sqrt(sum(tn["mc_se", ]^2))
  gate("always = natural under none (per 100)", 100 * gapn, abs(gapn) < 3 * sen, "%.2f", note = sprintf("within 3 MC SE (%.2f)", 300 * sen))
  tpt <- sapply(0:1, truth_point)
  info("  point row: risk under A_1 = 0 / 1", tpt["value", 1], "%.4f"); info("  point row: risk under A_1 = 1", tpt["value", 2], "%.4f")
  info("  point row: true RD (per 100)", 100 * (tpt["value", 2] - tpt["value", 1]), "%.2f")

  cat("== heterogeneity on 20 independent replicates (n = 5,000, K = 100) ==\n")
  # Per replicate: the oracle CATE on the point row, its VTE with the Monte
  # Carlo SE, and two detectability proxies from the oracle influence functions:
  #   z_calib    the calibration (BLP) slope of the DR pseudo-outcome on the true
  #              CATE, sd(CATE) sqrt(n) / sd(phi - CATE): what test_calibration sees
  #   z_onestep  the one-step VTE against its own IF standard error
  het <- t(sapply(1:20, function(r) {
    s <- sim_icu(5000, 8000 + r); p <- to_point(s); tc <- truth_cate(p, K = 100, seed = 9000 + 100 * r)
    g1 <- s$oracle$g_1[p$id]
    vphi <- tc$Q1 * (1 - tc$Q1) / g1 + tc$Q0 * (1 - tc$Q0) / (1 - g1)   # Var(phi - CATE | covariates)
    dev <- tc$cate - tc$ate
    se1 <- sqrt(mean(4 * dev^2 * vphi + (dev^2 - tc$vte)^2)) / sqrt(nrow(p))
    c(vte = tc$vte, mc_se = tc$vte_mc_se, floor = tc$noise_floor, ate = tc$ate,
      diff = mean(tc$cate[p$immobile_1 == 1]) - mean(tc$cate[p$immobile_1 == 0]),
      z_calib = sqrt(max(tc$vte, 0) * nrow(p) / mean(vphi)), z_onestep = tc$vte / se1)
  }))
  info("  mean true ATE on the point row (per 100)", 100 * mean(het[, "ate"]), "%.2f")
  info("  mean true VTE (x 1e-4)", 1e4 * mean(het[, "vte"]), "%.2f")
  info("  mean Monte Carlo SE of the VTE (x 1e-4)", 1e4 * mean(het[, "mc_se"]), "%.2f")
  info("  mean Monte Carlo noise removed from Var(cate) (x 1e-4)", 1e4 * mean(het[, "floor"]), "%.2f")
  ratio <- het[, "vte"] / het[, "mc_se"]
  gate("true VTE >= 25 x its Monte Carlo SE (share of replicates)", mean(ratio >= 25), mean(ratio >= 25) >= 0.8, "%.2f",
       note = sprintf("min ratio %.1f", min(ratio)))
  gate("immobile vs mobile CATE difference (per 100, mean)", 100 * mean(het[, "diff"]), all(het[, "diff"] <= -0.02), "%.2f",
       note = sprintf("<= -2 in every replicate; max %.2f", 100 * max(het[, "diff"])))
  gate("calibration z proxy >= 2 (share of replicates)", mean(het[, "z_calib"] >= 2), mean(het[, "z_calib"] >= 2) >= 0.8, "%.2f",
       note = sprintf("mean z %.1f", mean(het[, "z_calib"])))
  info("  one-step VTE z proxy (VTE / oracle IF SE), mean", mean(het[, "z_onestep"]), "%.2f")
  info("  share of replicates with one-step z proxy >= 2", mean(het[, "z_onestep"] >= 2), "%.2f")
  hn <- t(sapply(1:3, function(r) {
    s <- sim_icu(5000, 8000 + r, effect_mode = "none"); p <- to_point(s)
    tc <- truth_cate(p, K = 50, seed = 9000 + 100 * r, effect_mode = "none")
    c(vte = tc$vte, mc_se = tc$vte_mc_se)
  }))
  gate("under none: true VTE within 3 MC SE of zero (3 replicates)", 1e4 * max(abs(hn[, "vte"])), all(abs(hn[, "vte"]) <= 3 * hn[, "mc_se"]), "%.2f",
       note = "max |VTE| x 1e-4 (exactly 0: no T -> Y path at all)")

  cat("== supported shifts, bite and the lmtp shifts (API exercise on the n = 5,000 sample) ==\n")
  X <- g_design(lg, lg$a_prev, lg$t)
  g_fit <- glm(A ~ ., family = binomial, data = data.frame(A = lg$A, X))
  rule <- supported_rule(g_fit, cap = 5, pol_immobile)
  S <- support_matrix(rule, full$wide)
  Amat <- as.matrix(full$wide[, lmtp_nodes()$trt]); Imat <- as.matrix(full$wide[, paste0("immobile_", SIM_DAYS)])
  gate("support matrix: NA exactly where A_t is blank", sum(is.na(S) != is.na(Amat)), all(is.na(S) == is.na(Amat)), "%d")
  enf <- !is.na(Imat) & Imat == 1                     # the days the immobile policy acts
  kept <- mean(S[enf] == 1)
  gate("supported immobile-days: share of acting days kept under cap 5", kept, kept > 0.5 && kept <= 1, "%.3f", note = "in (0.5, 1]; immobile days have high g, so the cap rarely binds")
  Sa <- support_matrix(supported_rule(g_fit, cap = 5, pol_always), full$wide)
  info("  supported always: share of observed days kept under cap 5", mean(Sa[!is.na(Sa)] == 1))
  gate("support matrix: never enforces where the policy does not act", sum(S[!enf & !is.na(S)] == 1), all(S[!enf & !is.na(S)] == 0), "%d")
  ts <- truth_policy(rule, n = 5e4)
  lo <- tp["value", "natural"] - 3 * ts[["mc_se"]]; hi <- tp["value", "immobile"] + 3 * ts[["mc_se"]]
  gate("truth under the supported rule lies between natural and immobile", ts[["value"]], ts[["value"]] >= lo && ts[["value"]] <= hi, "%.4f")
  sp <- supported_policy(lmtp_shift_immobile, S)
  same <- sapply(lmtp_nodes()$trt, function(trt) {
    a <- full$wide[[trt]]; s1 <- sp(full$wide, trt); s0 <- lmtp_shift_immobile(full$wide, trt); k <- !is.na(a)
    all(ifelse(S[k, trt] == 1, s0[k], a[k]) == s1[k]) })
  gate("supported_policy follows the shift where S = 1 and the record elsewhere", sum(same), all(same), "%d")
  bite <- policy_bite(sim_w(full$wide), lmtp_shift_immobile)
  gate("policy_bite: mean days changed by the immobile-days shift", mean(bite$days_changed), mean(bite$days_changed) > 0 && all(bite$days_changed <= bite$days_available), "%.2f")
  info("  policy_bite: mean days changed by always", mean(policy_bite(sim_w(full$wide), lmtp_shift_always)$days_changed), "%.2f")

  cat("== death negative control (long frame, n = 5,000) ==\n")
  u1 <- sim_icu(5000, 7115, u_strength = 1)$long
  mh <- function(d) {                       # Mantel-Haenszel RR of death for A = 1 vs 0 within immobile strata
    num <- den <- 0
    for (s in 0:1) { x <- d[d$immobile == s, ]; N <- nrow(x)
      n1 <- sum(x$A == 1); n0 <- N - n1
      num <- num + sum(x$death[x$A == 1]) * n0 / N; den <- den + sum(x$death[x$A == 0]) * n1 / N }
    log(num / den)
  }
  gate("u_strength = 1: crude log RR of death, within immobile strata", mh(u1), mh(u1) <= -0.5, "%.2f", note = "<= -0.5")
  info("  u_strength = 1: deaths", sum(u1$death), "%d")
  adj <- glm(death ~ A + braden + immobile + map + labn + factor(t) + age + female + braden0 + mobility0 + map0 + vent0 + vaso0 + labn0,
             family = poisson, data = lg)
  gate("u_strength = 0: adjusted log RR of death", coef(adj)[["A"]], abs(coef(adj)[["A"]]) < 0.25, "%.2f", note = "within +/- 0.25")
  info("  u_strength = 0: deaths", sum(lg$death), "%d")
  info("  u_strength = 0: crude log RR within immobile strata", mh(lg), "%.2f")

  el <- proc.time()[["elapsed"]] - t0
  gate("elapsed seconds", el, el < 90, "%.1f", note = "< 90")
  cat(sprintf("\n%s: %d target(s) failed\n", if (fails) "FAIL" else "PASS", fails))
  invisible(fails)
}

if ("--check" %in% commandArgs(trailingOnly = TRUE)) {
  fails <- sim_check()
  if (fails > 0) quit(status = 1)
}

# Expected output (Rscript sim_icu.R --check; elapsed varies with the machine):
# == observed world, effect_mode = immobile_only, u_strength = 0 ==
# PASS prevalence of charted A (stay-days)                  0.742 target 0.70 (+/- 0.05)
# PASS immobile-day share                                   0.359 target 0.35
# PASS cumulative incidence by day 7, no censoring          0.085 target 0.09
# PASS unexposed next-day injury events, n = 5,000          111 >= 100
# PASS unexposed next-day injury events, n = 800            18 >= 15
# PASS censored by day 6                                    0.307 target 0.30-0.35
# info   of which death                                     0.046
# PASS min true propensity g_t                              0.310 >= 0.15
# PASS max true propensity g_t                              0.971 <= 0.975 (about 0.97)
# PASS always: ESS at the last node / stays (true g)        0.109 >= 0.10
# info   always: max cumulative weight                      31.3
# info   always: p99 cumulative weight                      11.0
# PASS no NA outside the blanking rule (wide)               1 
# PASS to_point rows = stays with C_1 = 1                   4708 
# PASS to_point: A and Y complete                           0 
# info   point-frame incidence                              0.077
# info   point-frame prevalence of A                        0.677
# == oracle values (n = 200,000, no censoring) ==
# info   P(injury-free by day 7) natural                    0.9103
# info   P(injury-free by day 7) always                     0.9204
# info   P(injury-free by day 7) dynamic                    0.8984
# info   P(injury-free by day 7) responsive                 0.9169
# info   P(injury-free by day 7) immobile                   0.9198
# PASS always > natural under immobile_only (per 100)       1.01 > 3 MC SE (0.26)
# PASS always = natural under none (per 100)                0.00 within 3 MC SE (0.52)
# info   point row: risk under A_1 = 0 / 1                  0.0969
# info   point row: risk under A_1 = 1                      0.0758
# info   point row: true RD (per 100)                       -2.10
# == heterogeneity on 20 independent replicates (n = 5,000, K = 100) ==
# info   mean true ATE on the point row (per 100)           -2.09
# info   mean true VTE (x 1e-4)                             7.70
# info   mean Monte Carlo SE of the VTE (x 1e-4)            0.26
# info   mean Monte Carlo noise removed from Var(cate) (x 1e-4) 2.18
# PASS true VTE >= 25 x its Monte Carlo SE (share of replicates) 1.00 min ratio 28.4
# PASS immobile vs mobile CATE difference (per 100, mean)   -4.34 <= -2 in every replicate; max -4.22
# PASS calibration z proxy >= 2 (share of replicates)       1.00 mean z 2.6
# info   one-step VTE z proxy (VTE / oracle IF SE), mean    0.70
# info   share of replicates with one-step z proxy >= 2     0.00
# PASS under none: true VTE within 3 MC SE of zero (3 replicates) 0.00 max |VTE| x 1e-4 (exactly 0: no T -> Y path at all)
# == supported shifts, bite and the lmtp shifts (API exercise on the n = 5,000 sample) ==
# PASS support matrix: NA exactly where A_t is blank        0 
# PASS supported immobile-days: share of acting days kept under cap 5 1.000 in (0.5, 1]; immobile days have high g, so the cap rarely binds
# info   supported always: share of observed days kept under cap 5 0.806
# PASS support matrix: never enforces where the policy does not act 0 
# PASS truth under the supported rule lies between natural and immobile 0.9174 
# PASS supported_policy follows the shift where S = 1 and the record elsewhere 6 
# PASS policy_bite: mean days changed by the immobile-days shift 0.22 
# info   policy_bite: mean days changed by always           1.29
# == death negative control (long frame, n = 5,000) ==
# PASS u_strength = 1: crude log RR of death, within immobile strata -0.63 <= -0.5
# info   u_strength = 1: deaths                             333
# PASS u_strength = 0: adjusted log RR of death             -0.09 within +/- 0.25
# info   u_strength = 0: deaths                             228
# info   u_strength = 0: crude log RR within immobile strata 0.02
# PASS elapsed seconds                                      74.1 < 90
# PASS: 0 target(s) failed
