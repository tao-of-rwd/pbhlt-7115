# PBHLT 7115 Clinical Arc, C1: crude effects and the causal roadmap on the simulated ICU.
#
# One simulated world where turning helps (on immobile days) and the chart
# records it imperfectly (sens = 0.85, spec = 0.95).  The script lands the
# stays on the point-treatment frame and walks the C1 estimators by hand:
# the 2x2 tables on the charted exposure A and on turning delivered T, a
# Mantel-Haenszel stratification by severity tertile, g-computation
# (glm + standardisation, 200-replicate bootstrap) and stabilised IPW
# (Hajek), each against the oracle from clinical-arc-shared/sim_icu.R.  It writes the four
# C1 figures and figures/<cfg>/numbers_L1.tex (the \Lone... macros).
#
# Usage: Rscript L1_crude_roadmap.R [full | smoke | none]   (full: n = 5,000;
# smoke: n = 800; none: n = 5,000 with every T -> Y path off).  Runs from any
# working directory; outputs land next to the script in ../figures/<cfg>/.
#
# Self-check (the arc's rule): g-computation and IPW on charted A in a second
# simulation with sens = spec = 1 must land within 3 SE of truth_point's RD or
# the script stops; the crude contrast and the misclassified and u_strength = 1
# estimates are biased by design, sign-checked and printed as "expected biased".
cfg <- if (length(commandArgs(TRUE))) commandArgs(TRUE)[1] else "full"
stopifnot(cfg %in% c("full", "smoke", "none"))
t_start <- proc.time()[["elapsed"]]
script_dir <- local({
  a <- grep("^--file=", commandArgs(trailingOnly = FALSE), value = TRUE)
  if (length(a)) dirname(normalizePath(sub("^--file=", "", a[1]))) else getwd()
})
shared  <- file.path(script_dir, "..", "..", "clinical-arc-shared")
out_dir <- file.path(script_dir, "..", "figures", cfg)
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
source(file.path(shared, "sim_icu.R"))
source(file.path(shared, "pbhlt_plot.R"))
set.seed(7115)

n      <- if (cfg == "smoke") 800 else 5000
mode   <- if (cfg == "none") "none" else "immobile_only"
SENS   <- 0.85; SPEC <- 0.95          # the L1 misclassification world
B      <- 200                         # bootstrap replicates
ADJ    <- c(W_COLS, paste0(L_COLS, "_1"))   # adjustment set: baseline W and the day-1 record; never U
pct    <- function(x, d = 1) sprintf(paste0("%.", d, "f"), 100 * x)
sgn    <- function(x) sprintf("%+.2f", x)
ci_txt <- function(ci) sprintf("(%s, %s)", sprintf("%.2f", ci[1]), sprintf("%.2f", ci[2]))
cat(sprintf("L1 crude roadmap: cfg = %s, n = %d, effect_mode = %s, sens = %.2f, spec = %.2f\n", cfg, n, mode, SENS, SPEC))

# --- Simulate and land on the point frame ------------------------------------------
sim <- sim_icu(n, seed = 7115, effect_mode = mode, sens = SENS, spec = SPEC)
pt  <- to_point(sim)                  # A = charted A_1, T = turning delivered (oracle), Y = injury by day 7
cat(sprintf("point frame: %d stays, P(A = 1) = %.3f, P(T = 1) = %.3f, P(Y = 1) = %.3f\n",
            nrow(pt), mean(pt$A), mean(pt$T), mean(pt$Y)))

# --- The oracle ---------------------------------------------------------------------
# Truth for turning delivered: intervene on T_1 (days 2..6 natural, discharge kept).
tp <- sapply(0:1, truth_point, effect_mode = mode)
truth_T <- 100 * (tp["value", 2] - tp["value", 1])
truth_T_se <- 100 * sqrt(sum(tp["mc_se", ]^2))
# Truth for the charted exposure: the g-formula on A with the true conditional
# means.  Given (W, L_1) the chart noise is independent of everything else, so
# E(Y | A = 1, W) - E(Y | A = 0, W) = (PPV_W + NPV_W - 1) (Q1_W - Q0_W), with
# P(T_1 = 1 | W) = the oracle g_1 and the chart sensitivity of the simulator,
# plogis(qlogis(sens) + 0.3 log1p(labn_1) + 0.3 immobile_1) (specificity flat).
# Averaged over the landmark stays with truth_cate's per-stay Q1, Q0 (K = 50).
tc     <- truth_cate(pt, K = 50, effect_mode = mode)
g1     <- sim$oracle$g_1[pt$id]
sens_w <- plogis(qlogis(SENS) + 0.3 * log1p(pt$labn_1) + 0.3 * pt$immobile_1)
ppv_w  <- g1 * sens_w / (g1 * sens_w + (1 - g1) * (1 - SPEC))
npv_w  <- (1 - g1) * SPEC / ((1 - g1) * SPEC + g1 * (1 - sens_w))
truth_A <- 100 * mean((ppv_w + npv_w - 1) * (tc$Q1 - tc$Q0))
ppv <- mean(pt$T[pt$A == 1]); npv <- 1 - mean(pt$T[pt$A == 0])     # marginal, on the point frame
cat(sprintf("truth: RD of turning delivered T = %s per 100 (MC SE %.2f); risk %.4f under T_1 = 0, %.4f under T_1 = 1\n",
            sgn(truth_T), truth_T_se, tp["value", 1], tp["value", 2]))
cat(sprintf("truth: RD of the charted exposure A = %s per 100 (stay-level Monte Carlo; marginal PPV %.3f, NPV %.3f give the product approximation %s)\n",
            sgn(truth_A), ppv, npv, sgn(truth_T * (ppv + npv - 1))))

# --- Crude 2x2 tables, charted A and delivered T -------------------------------------
two_by_two <- function(x, y) {
  tab <- table(exposure = x, injury = y)
  r <- prop.table(tab, 1)[, "1"]
  c(rd = 100 * (r[["1"]] - r[["0"]]), rr = r[["1"]] / r[["0"]],
    or = (tab["1", "1"] * tab["0", "0"]) / (tab["1", "0"] * tab["0", "1"]))
}
crude_A <- two_by_two(pt$A, pt$Y); crude_T <- two_by_two(pt$T, pt$Y)
cat("\n2x2 on charted A:\n"); print(table(A = pt$A, Y = pt$Y))
cat("2x2 on turning delivered T:\n"); print(table(T = pt$T, Y = pt$Y))
cat(sprintf("crude, charted A:    RD %s per 100, RR %.2f, OR %.2f\n", sgn(crude_A[["rd"]]), crude_A[["rr"]], crude_A[["or"]]))
cat(sprintf("crude, delivered T:  RD %s per 100, RR %.2f, OR %.2f\n", sgn(crude_T[["rd"]]), crude_T[["rr"]], crude_T[["or"]]))

# --- One stratification: Mantel-Haenszel by severity tertile (braden0) ----------------
sev_cut <- quantile(pt$braden0, 0:3 / 3)
sev_of  <- function(d) cut(d$braden0, sev_cut, include.lowest = TRUE, labels = c("high risk", "moderate", "mild"))
mh <- function(d, a) {                 # RR_MH = sum a_k n0k / n_k over sum b_k n1k / n_k; RD_MH of Greenland and Robins
  num_rr <- den_rr <- num_rd <- den_rd <- 0
  for (k in split(seq_len(nrow(d)), sev_of(d))) {
    x <- d[k, ]; nk <- nrow(x); n1 <- sum(x[[a]] == 1); n0 <- nk - n1
    ev1 <- sum(x$Y[x[[a]] == 1]); ev0 <- sum(x$Y[x[[a]] == 0])
    num_rr <- num_rr + ev1 * n0 / nk; den_rr <- den_rr + ev0 * n1 / nk
    num_rd <- num_rd + (ev1 * n0 - ev0 * n1) / nk; den_rd <- den_rd + n1 * n0 / nk
  }
  c(rr = num_rr / den_rr, rd = 100 * num_rd / den_rd)
}
mh_A <- mh(pt, "A")
cat("\nMantel-Haenszel by severity tertile of braden0 (cuts", paste(sev_cut, collapse = ", "), "):\n")
print(do.call(rbind, lapply(split(pt, sev_of(pt)), function(x)
  c(stays = nrow(x), share_A = round(mean(x$A), 3), risk_A1 = round(mean(x$Y[x$A == 1]), 3), risk_A0 = round(mean(x$Y[x$A == 0]), 3)))))
cat(sprintf("MH RR of A = %.2f (crude RR %.2f); MH RD = %s per 100\n", mh_A[["rr"]], crude_A[["rr"]], sgn(mh_A[["rd"]])))

# --- g-computation and stabilised IPW by hand -------------------------------------------
# Outcome model: main effects plus the treatment-by-immobility term. The planted
# effect lives only on immobile days, so a main-effects Q averages it away (C2
# shows the same failure with lmtp). Propensity: labn enters as log1p(labn), the
# form in which measurement intensity drives charting in the simulator.
Q_TERMS <- c(ADJ, "IMM_X")                # IMM_X = A x immobile_1, built per call
G_TERMS <- c(setdiff(ADJ, c("labn0", "labn_1")), "log1p(labn0)", "log1p(labn_1)")
gcomp <- function(d, a = "A") {         # glm(Y ~ A + A:immobile_1 + W + L_1), standardise
  d$IMM_X <- d[[a]] * d$immobile_1
  q <- glm(reformulate(c(a, Q_TERMS), "Y"), family = binomial, data = d)
  d1 <- d; d1[[a]] <- 1L; d1$IMM_X <- d1$immobile_1; d0 <- d; d0[[a]] <- 0L; d0$IMM_X <- 0L
  100 * mean(predict(q, d1, type = "response") - predict(q, d0, type = "response"))
}
ipw <- function(d, a = "A") {           # stabilised weights, Hajek estimator
  gh <- fitted(glm(reformulate(G_TERMS, a), family = binomial, data = d))
  pa <- mean(d[[a]])
  sw <- ifelse(d[[a]] == 1, pa / gh, (1 - pa) / (1 - gh))
  m  <- function(v) weighted.mean(d$Y[d[[a]] == v], sw[d[[a]] == v])
  list(rd = 100 * (m(1) - m(0)), sw = sw, gh = gh)
}
estimators <- function(d) c(crude_A = two_by_two(d$A, d$Y)[["rd"]], mh_A = mh(d, "A")[["rd"]],
                            gcomp_A = gcomp(d, "A"), ipw_A = ipw(d, "A")$rd,
                            crude_T = two_by_two(d$T, d$Y)[["rd"]], gcomp_T = gcomp(d, "T"))
boot <- function(d, f, B) replicate(B, f(d[sample(nrow(d), replace = TRUE), ]))
est  <- estimators(pt)
bt   <- boot(pt, estimators, B)
se   <- apply(bt, 1, sd)
ci   <- apply(bt, 1, quantile, probs = c(0.025, 0.975))
w_A  <- ipw(pt, "A")
cat(sprintf("\nestimators on the point frame (RD per 100, %d-replicate bootstrap):\n", B))
print(round(cbind(estimate = est, SE = se, lower = ci[1, ], upper = ci[2, ]), 2))
cat(sprintf("stabilised weights: max %.2f, mean %.3f, propensity range %.3f to %.3f\n",
            max(w_A$sw), mean(w_A$sw), min(w_A$gh), max(w_A$gh)))

# --- The other world: U also drives A and Y (u_strength = 1) ------------------------------
sim_u  <- sim_icu(n, seed = 7115, effect_mode = mode, u_strength = 1, sens = SENS, spec = SPEC)
pt_u   <- to_point(sim_u)
gc_u   <- gcomp(pt_u, "A")
cat(sprintf("\nu_strength = 1: g-computation RD of A on the same W = %s per 100 (crude %s); calibration says the bias runs toward protection\n",
            sgn(gc_u), sgn(two_by_two(pt_u$A, pt_u$Y)[["rd"]])))

# --- Same patient, two worlds: the first six landmark stays replayed with T_1 fixed --------
base <- sim_baseline(sim$noise); keep <- !is.na(sim$wide$C_1) & sim$wide$C_1 == 1
y_do <- sapply(c(1L, 0L), function(a) {
  d <- sim_days(base$W, base$U, sim$noise, NULL, mode, SIM_BETA, 0, SENS, SPEC, censor = TRUE, force_T1 = a)
  as.integer(rowSums(d$Y[keep, ] == 1, na.rm = TRUE) > 0)
})
two_worlds <- data.frame(id = pt$id, braden_1 = pt$braden_1, immobile_1 = pt$immobile_1,
                         T_delivered = pt$T, A_charted = pt$A, Y_observed = pt$Y,
                         Y_if_turned = y_do[, 1], Y_if_not = y_do[, 2])
cat("\nsame patient, two worlds (same stays, same luck, T_1 fixed):\n")
print(head(two_worlds, 6), row.names = FALSE)
cat("the first six stays where the two worlds differ:\n")
print(head(two_worlds[two_worlds$Y_if_turned != two_worlds$Y_if_not, ], 6), row.names = FALSE)
cat(sprintf("sample-average oracle RD over the %d landmark stays: %s per 100 (population truth %s)\n",
            nrow(pt), sgn(100 * mean(y_do[, 1] - y_do[, 2])), sgn(truth_T)))

# --- Figures --------------------------------------------------------------------------
cols <- pbhlt_cols; note <- sprintf("%s, n = %s landmark stays, sens %.2f, spec %.2f", cfg, format(nrow(pt), big.mark = ","), SENS, SPEC)
fig_w <- 8; fig_h <- 4.5; base <- 16

# who gets charted: share A = 1 and injury risk by Braden band on admission
band <- cut(pt$braden0, c(-Inf, 12, 14, 18, Inf), labels = c("<= 12\nhigh", "13-14\nmoderate", "15-18\nmild", ">= 19\nnone"))
who <- do.call(rbind, lapply(split(pt, band), function(x)
  data.frame(band = band[match(x$id[1], pt$id)], stays = nrow(x),
             measure = c("charted regular repositioning", "injury by day 7"), value = c(mean(x$A), mean(x$Y)))))
p_who <- ggplot(who, aes(band, value, fill = measure)) +
  geom_col(width = 0.7) +
  geom_text(aes(label = pct(value, 0)), vjust = -0.3, size = 4.5) +
  facet_wrap(~measure, scales = "free_y") +
  scale_fill_manual(values = c(cols[["exposureblue"]], cols[["outcomegreen"]]), guide = "none") +
  scale_y_continuous(labels = function(v) paste0(pct(v, 0), "%"), expand = expansion(mult = c(0, 0.2))) +
  labs(title = "Who gets charted: both rise with severity", x = "Braden on admission", y = NULL) +
  theme_pbhlt(base)
save_fig(annotate_sim(p_who, note), out_dir, "fig_L1_who_gets_charted", fig_w, fig_h)

# measurement-intensity gradient: P(A = 1) and P(Y = 1) by labn0 decile, and the
# simulated showdown: within Braden strata, the injury risk ratio of the top vs
# bottom labn0 tertile beside that of charted turning (A = 1 vs 0)
dec_cut <- unique(quantile(pt$labn0, 0:10 / 10))
dec <- cut(pt$labn0, dec_cut, include.lowest = TRUE)
grad <- do.call(rbind, lapply(split(pt, dec), function(x)
  data.frame(x = sprintf("%.1f", mean(x$labn0)), series = c("charted regular repositioning", "injury by day 7"),
             value = 100 * c(mean(x$A), mean(x$Y)))))
grad$x <- factor(grad$x, levels = unique(grad$x))
lab_t <- cut(pt$labn0, quantile(pt$labn0, 0:3 / 3), include.lowest = TRUE, labels = c("low", "mid", "high"))
show <- do.call(rbind, lapply(split(seq_len(nrow(pt)), sev_of(pt)), function(k) {
  x <- pt[k, ]; lt <- lab_t[k]
  data.frame(x = as.character(sev_of(pt)[k[1]]),
             series = c("labs: top vs bottom tertile", "charted A: 1 vs 0"),
             value = c(mean(x$Y[lt == "high"]) / mean(x$Y[lt == "low"]), mean(x$Y[x$A == 1]) / mean(x$Y[x$A == 0])))
}))
show$x <- factor(show$x, levels = c("mild", "moderate", "high risk"))
grad$panel <- "percent by labn0 decile (mean shown)"
show$panel <- "injury risk ratio within Braden strata"
grad$panel <- factor(grad$panel, c(grad$panel[1], show$panel[1])); show$panel <- factor(show$panel, levels(grad$panel))
p_grad <- ggplot() +
  geom_line(data = grad, aes(x, value, colour = series, group = series), linewidth = 1.2) +
  geom_point(data = grad, aes(x, value, colour = series), size = 2.5) +
  geom_hline(data = data.frame(panel = show$panel[1], y = 1), aes(yintercept = y), linetype = "dashed", colour = cols[["confoundergray"]]) +
  geom_col(data = show, aes(x, value, fill = series), position = position_dodge(width = 0.7), width = 0.65) +
  geom_text(data = show, aes(x, value, label = sprintf("%.1fx", value), group = series),
            position = position_dodge(width = 0.7), vjust = -0.3, size = 4) +
  facet_wrap(~panel, scales = "free") +
  scale_colour_manual(values = c(cols[["exposureblue"]], cols[["outcomegreen"]])) +
  scale_fill_manual(values = c(cols[["exposureblue"]], cols[["accentorange"]])) +
  scale_y_continuous(expand = expansion(mult = c(0, 0.2))) +
  guides(colour = guide_legend(order = 1), fill = guide_legend(order = 2)) +
  labs(title = "Measurement runs hot; the chart runs with severity", x = NULL, y = NULL) +
  theme_pbhlt(base) + theme(legend.text = element_text(size = rel(0.8)), legend.box = "vertical", legend.spacing.y = unit(0, "pt"),
                            strip.text = element_text(size = rel(0.85)), axis.text.x = element_text(size = rel(0.8)))
save_fig(annotate_sim(p_grad, note), out_dir, "fig_L1_intensity_gradient", fig_w, fig_h)

# stabilised IPW weights
wd <- data.frame(sw = w_A$sw, A = factor(pt$A, 0:1, c("A = 0", "A = 1")))
p_w <- ggplot(wd, aes(sw, fill = A)) +
  geom_histogram(bins = 60, colour = "white", linewidth = 0.2) +
  geom_vline(xintercept = max(wd$sw), linetype = "dashed", colour = cols[["uteahred"]]) +
  annotate("text", x = max(wd$sw), y = Inf, label = sprintf("max %.1f", max(wd$sw)), hjust = 1.1, vjust = 1.5, colour = cols[["uteahred"]], size = 5) +
  scale_fill_manual(values = c(cols[["confoundergray"]], cols[["exposureblue"]])) +
  labs(title = "Stabilised weights sw = P(A = a) / P(A = a | W)", subtitle = sprintf("mean %.2f; estimated propensity %.3f to %.3f", mean(wd$sw), min(w_A$gh), max(w_A$gh)),
       x = "stabilised weight", y = "stays") +
  theme_pbhlt(base)
save_fig(annotate_sim(p_w, note), out_dir, "fig_L1_weights", fig_w, fig_h)

# naive vs truth
lab <- c(crude_A = "crude", mh_A = "MH-stratified (severity tertiles)", gcomp_A = "g-computation", ipw_A = "stabilised IPW",
         crude_T = "crude, delivered T", gcomp_T = "g-computation, delivered T")
nv <- data.frame(est = lab[names(est)], rd = est, lo = ci[1, ], hi = ci[2, ],
                 exposure = ifelse(grepl("_A$", names(est)), "charted A", "delivered T"))
nv$est <- factor(nv$est, levels = rev(lab))
truths <- data.frame(x = c(truth_T, truth_A), lt = c("solid", "dashed"))
p_nv <- ggplot(nv, aes(rd, est, colour = exposure)) +
  geom_vline(xintercept = 0, colour = cols[["confoundergray"]]) +
  geom_vline(data = truths, aes(xintercept = x, linetype = lt), colour = cols[["outcomegreen"]], linewidth = 1) +
  geom_errorbar(aes(xmin = lo, xmax = hi), width = 0.25, linewidth = 0.8) +
  geom_point(size = 3.2) +
  scale_colour_manual(values = c(cols[["exposureblue"]], cols[["accentorange"]])) +
  scale_linetype_identity() +
  labs(title = "Every estimator against the oracle",
       subtitle = sprintf("simulated truth per 100: delivered T %s (solid), charted A %s (dashed)", sgn(truth_T), sgn(truth_A)),
       x = "risk difference per 100 (95% bootstrap CI)", y = NULL) +
  theme_pbhlt(base) + theme(plot.subtitle = element_text(colour = cols[["outcomegreen"]]))
save_fig(annotate_sim(p_nv, note), out_dir, "fig_L1_naive_vs_truth", fig_w, fig_h)

# --- Numbers for the deck and guide ---------------------------------------------------
numbers <- list(
  LoneN = format(nrow(pt), big.mark = ","), LonePrevA = pct(mean(pt$A), 0), LoneIncidence = pct(mean(pt$Y), 1),
  LoneSens = sprintf("%.2f", SENS), LoneSpec = sprintf("%.2f", SPEC),
  LoneTruthRDT = sgn(truth_T), LoneTruthRDA = sgn(truth_A),
  LoneCrudeRDA = sgn(crude_A[["rd"]]), LoneCrudeRRA = sprintf("%.2f", crude_A[["rr"]]), LoneCrudeRDT = sgn(crude_T[["rd"]]),
  LoneMHRR = sprintf("%.2f", mh_A[["rr"]]),
  LoneGcompRD = sgn(est[["gcomp_A"]]), LoneGcompCI = ci_txt(ci[, "gcomp_A"]),
  LoneIPWRD = sgn(est[["ipw_A"]]), LoneIPWCI = ci_txt(ci[, "ipw_A"]),
  LoneWeightMax = sprintf("%.1f", max(w_A$sw)), LoneUconfRD = sgn(gc_u))
write_numbers(file.path(out_dir, "numbers_L1.tex"), numbers, manifest = file.path(shared, "numbers_manifest.csv"))
cat("\nnumbers_L1.tex:\n"); for (k in names(numbers)) cat(sprintf("  %-16s %s\n", k, numbers[[k]]))

# --- Self-check -----------------------------------------------------------------------
# Consistent estimators are gated on a second simulation of the same stays with
# sens = spec = 1 (the chart equals the act), against truth_point's RD.
sim1 <- sim_icu(n, seed = 7115, effect_mode = mode, sens = 1, spec = 1)
pt1  <- to_point(sim1)
stopifnot(all(pt1$A == pt1$T))
f1   <- function(d) c(gcomp = gcomp(d, "A"), ipw = ipw(d, "A")$rd)
e1   <- f1(pt1); se1 <- apply(boot(pt1, f1, B), 1, sd)
checks <- character(); ok <- TRUE
gate <- function(name, pass, detail) {
  checks <<- c(checks, sprintf("  %-4s %s: %s", if (pass) "PASS" else "FAIL", name, detail)); ok <<- ok && pass
}
for (k in names(e1)) gate(sprintf("%s on A at sens = spec = 1 within 3 SE of truth", k), abs(e1[[k]] - truth_T) < 3 * se1[[k]],
                          sprintf("%s vs %s, SE %.2f (%.1f SE)", sgn(e1[[k]]), sgn(truth_T), se1[[k]], abs(e1[[k]] - truth_T) / se1[[k]]))
if (mode != "none") {
  gate("crude RD on charted A positive", crude_A[["rd"]] > 0, sprintf("%s per 100: expected biased (confounding by indication)", sgn(crude_A[["rd"]])))
  gate("crude RD on delivered T positive", crude_T[["rd"]] > 0, sprintf("%s per 100: expected biased", sgn(crude_T[["rd"]])))
  gate("u_strength = 1 g-computation printed", TRUE, sprintf("%s vs %s at u_strength = 0: expected biased, realised direction %s",
       sgn(gc_u), sgn(est[["gcomp_A"]]), if (gc_u < est[["gcomp_A"]]) "toward protection" else "away from protection"))
} else {
  gate("crude RD on charted A printed", TRUE, sprintf("%s per 100 under effect none: expected biased, not sign-gated", sgn(crude_A[["rd"]])))
}
att <- abs(est[["gcomp_A"]]) < abs(truth_T)
gate("misclassified g-computation reported against the T truth", TRUE,
     sprintf("%s at sens %.2f, spec %.2f vs truth %s: %s; vs %s on the same stays at sens = spec = 1: %s (expected biased, direction as realised)",
             sgn(est[["gcomp_A"]]), SENS, SPEC, sgn(truth_T), if (att) "attenuated toward the null" else "NOT attenuated in this sample",
             sgn(e1[["gcomp"]]), if (abs(est[["gcomp_A"]]) < abs(e1[["gcomp"]])) "closer to the null" else "not closer to the null"))
elapsed <- proc.time()[["elapsed"]] - t_start
gate("elapsed under 6 minutes", cfg != "full" || elapsed < 360, sprintf("%.1f s", elapsed))
cat("\nself-check:\n"); cat(checks, sep = "\n")
cat(sprintf("\nelapsed: %.1f s\n", elapsed))
if (!ok) { cat("SELF-CHECK: FAIL\n"); quit(status = 1) }
cat("SELF-CHECK: PASS\n")

# Expected output (Rscript L1_crude_roadmap.R full; times and the last digit vary with the machine and BLAS):
# L1 crude roadmap: cfg = full, n = 5000, effect_mode = immobile_only, sens = 0.85, spec = 0.95
# point frame: 4708 stays, P(A = 1) = 0.637, P(T = 1) = 0.677, P(Y = 1) = 0.077
# truth: RD of turning delivered T = -2.11 per 100 (MC SE 0.09); risk 0.0974 under T_1 = 0, 0.0762 under T_1 = 1
# truth: RD of the charted exposure A = -1.47 per 100 (stay-level Monte Carlo; marginal PPV 0.974, NPV 0.844 give the product approximation -1.73)
# 2x2 on charted A:
#    Y
# A      0    1
#   0 1588  119
#   1 2757  244
# 2x2 on turning delivered T:
#    Y
# T      0    1
#   0 1417  102
#   1 2928  261
# crude, charted A:    RD +1.16 per 100, RR 1.17, OR 1.18
# crude, delivered T:  RD +1.47 per 100, RR 1.22, OR 1.24
# Mantel-Haenszel by severity tertile of braden0 (cuts 6, 14, 16, 23 ):
#           stays share_A risk_A1 risk_A0
# high risk  2053   0.720   0.110   0.110
# moderate   1321   0.618   0.056   0.067
# mild       1334   0.528   0.051   0.035
# MH RR of A = 1.02 (crude RR 1.17); MH RD = +0.17 per 100
# estimators on the point frame (RD per 100, 200-replicate bootstrap):
#         estimate   SE lower upper
# crude_A     1.16 0.85 -0.38  2.85
# mh_A        0.17 0.85 -1.43  1.79
# gcomp_A    -1.12 0.91 -2.77  0.48
# ipw_A      -1.07 0.93 -2.72  0.65
# crude_T     1.47 0.82  0.11  3.13
# gcomp_T    -1.22 0.99 -2.87  0.71
# stabilised weights: max 3.43, mean 1.000, propensity range 0.320 to 0.909
# u_strength = 1: g-computation RD of A on the same W = -4.26 per 100 (crude -5.96); calibration says the bias runs toward protection
# same patient, two worlds (same stays, same luck, T_1 fixed):
#  id braden_1 immobile_1 T_delivered A_charted Y_observed Y_if_turned Y_if_not
#   1       12          1           0         0          0           0        0
#   2       17          0           1         1          0           0        0
#   3       13          0           1         0          0           0        0
#   4       18          1           0         0          0           0        0
#   5       13          0           1         1          0           0        0
#   6       13          1           0         0          0           0        0
# the first six stays where the two worlds differ:
#   id braden_1 immobile_1 T_delivered A_charted Y_observed Y_if_turned Y_if_not
#   46       11          1           0         0          1           0        1
#   54       14          1           1         1          0           0        1
#   78       13          1           1         1          0           0        1
#   84       12          1           1         1          0           0        1
#  228       15          1           1         1          0           0        1
#  234       10          1           1         1          0           0        1
# sample-average oracle RD over the 4708 landmark stays: -2.12 per 100 (population truth -2.11)
# numbers_L1.tex:
#   LoneN            4,708
#   LonePrevA        64
#   LoneIncidence    7.7
#   LoneSens         0.85
#   LoneSpec         0.95
#   LoneTruthRDT     -2.11
#   LoneTruthRDA     -1.47
#   LoneCrudeRDA     +1.16
#   LoneCrudeRRA     1.17
#   LoneCrudeRDT     +1.47
#   LoneMHRR         1.02
#   LoneGcompRD      -1.12
#   LoneGcompCI      (-2.77, 0.48)
#   LoneIPWRD        -1.07
#   LoneIPWCI        (-2.72, 0.65)
#   LoneWeightMax    3.4
#   LoneUconfRD      -4.26
# self-check:
#   PASS gcomp on A at sens = spec = 1 within 3 SE of truth: -1.22 vs -2.11, SE 0.89 (1.0 SE)
#   PASS ipw on A at sens = spec = 1 within 3 SE of truth: -0.73 vs -2.11, SE 0.88 (1.6 SE)
#   PASS crude RD on charted A positive: +1.16 per 100: expected biased (confounding by indication)
#   PASS crude RD on delivered T positive: +1.47 per 100: expected biased
#   PASS u_strength = 1 g-computation printed: -4.26 vs -1.12 at u_strength = 0: expected biased, realised direction toward protection
#   PASS misclassified g-computation reported against the T truth: -1.12 at sens 0.85, spec 0.95 vs truth -2.11: attenuated toward the null; vs -1.22 on the same stays at sens = spec = 1: closer to the null (expected biased, direction as realised)
#   PASS elapsed under 6 minutes: 19.3 s
# elapsed: 19.3 s
# SELF-CHECK: PASS
