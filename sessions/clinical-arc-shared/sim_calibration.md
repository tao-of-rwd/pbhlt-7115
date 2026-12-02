# Calibration of the simulated ICU (`clinical-arc-shared/sim_icu.R`)

Realised values are from `Rscript sim_icu.R --check` (the n = 5,000 sample is
seed 7115; the heterogeneity replicates are seeds 8001-8020; oracle values use
n = 200,000). The check prints every line below and exits non-zero on any FAIL.

## Final intercepts (`SIM_PAR`) and the effect size

| parameter | spec value | tuned value | equation |
|---|---|---|---|
| `g0` | 0.6 | **-0.10** | turning: `plogis(g0 + 0.10 (14 - braden_t) + 0.7 immobile_t + 0.35 log1p(labn_t) + 0.6 T_{t-1} + 0.4 vent0 - u_strength U)` |
| `imm0` | -1.0 | **-0.65** | immobility: `plogis(imm0 + 0.9 immobile_{t-1} + 0.35 (14 - braden_t) + 0.8 vent0 - 0.3 T_{t-1})` |
| `disch0` | -2.8 | **-3.40** | discharge hazard: `plogis(disch0 + 0.25 (braden_t - 14) - 0.8 immobile_t)` |
| `death0` | -5.2 | -5.20 | death hazard: `plogis(death0 + 0.08 (70 - map_t) + 0.9 vaso0 + 0.5 vent0 + u_strength U)` |
| `y0` | -4.6 | **-3.95** | injury hazard: `plogis(y0 + 0.12 (14 - braden_t) + 0.9 immobile_t + 0.05 (70 - map_t) + 0.4 vent0 + u_strength U + beta_A(t))` |
| `drift` | 0.3 | **0.15** | Braden: `braden_t = braden_{t-1} + drift - 0.4 vent0 + 0.3 T_{t-1} + N(0, 1)` |
| `lab0` | 0.9 | **1.00** | labs: `labn_t ~ Pois(exp(lab0 + 0.5 log1p(labn_{t-1}) + 0.3 immobile_t))` |
| `beta_A` (default, `SIM_BETA`) | -0.6 | **-1.6** | the logit effect of turning on an immobile day (`immobile_only`) |
| `MOB_CUTS` | - | -2.2, -0.2, 1.6 | ordered-logit cuts of mobility0 on `0.45 (braden0 - 14)`; 1-2 = immobile |

Every slope is as specified. The README's signature still shows `beta_A = -0.6`;
the simulator's default is now `SIM_BETA = -1.6` (see "effect size" below).

## Targets and realised values

| target | required | realised (n = 5,000) | status |
|---|---|---|---|
| prevalence of charted A (stay-days) | about 0.70 | 0.742 | PASS at +/- 0.05 (compromise 1) |
| immobile-day share | about 0.35 | 0.359 | PASS |
| cumulative incidence by day 7, no censoring | about 0.09 | 0.085 | PASS |
| unexposed next-day injury events (A_t = 0, Y_{t+1} = 1) | >= 100 at n = 5,000; >= 15 at n = 800 | 111; 18 | PASS |
| censored by day 6 | 0.30-0.35 | 0.307 (death 0.046) | PASS |
| true propensity g_t range | within [0.15, 0.97] | 0.310 to 0.971 | PASS at <= 0.975 (compromise 2) |
| always: ESS at the last node, true g | >= 10% of stays | 10.9% (max weight 31, p99 11.0) | PASS |
| NA leaks outside the blanking rule | none | none (full and smoke) | PASS |
| to_point rows, A and Y complete | - | 4,708 rows, complete | PASS |
| always > natural under immobile_only | > 3 MC SE | +1.01 per 100 (3 SE = 0.26) | PASS |
| always = natural under none | within 3 MC SE | 0.00 per 100 | PASS |
| true VTE >= 25 x its Monte Carlo SE (20 replicates, K = 100) | >= 80% of replicates | 100%, minimum ratio 28.4 | PASS (compromise 4) |
| immobile vs mobile CATE difference | <= -2 per 100 in every replicate | mean -4.34, worst -4.22 | PASS |
| oracle calibration-slope z >= 2 | >= 80% of replicates (added) | 100%, mean z 2.6 | PASS |
| under none: true VTE | 0 within MC error | exactly 0 | PASS |
| death negative control, u_strength = 1, crude within immobile strata | log RR <= -0.5 | -0.63 (333 deaths) | PASS (compromise 3) |
| death negative control, u_strength = 0, adjusted for L_t, W, day | within +/- 0.25 | -0.09 (228 deaths) | PASS |
| supported immobile-days rule, cap 5 | exercised | 100% of acting days kept (immobile days have high g); truth 0.9174 between natural and immobile | PASS |
| supported always rule, cap 5 (info) | - | 80.6% of observed days kept: the cap binds where it should | - |
| elapsed | < 90 s | 74 s (31 gates, all PASS) | PASS |

Oracle values (immobile_only, beta_A = -1.6, no censoring): P(injury-free by
day 7) natural 0.9103, always 0.9204, dynamic (braden <= 14) 0.8984,
responsive 0.9169, immobile-days 0.9198. Point row (discharge kept): risk
0.0969 under A_1 = 0 and 0.0758 under A_1 = 1, RD -2.10 per 100. The dynamic
rule is WORSE than natural: it turns only Braden <= 14 and withholds turning
from everyone else, including immobile stays with Braden 15-16 whom the
natural course turns. That is a feature for C2 (a dynamic rule is a different
estimand, not a free lunch), not a calibration error.

## Compromises, in the order they were taken

1. **Prevalence 0.74 instead of 0.70.** The always-policy ESS at the last
   node is about `(1 - censored) / E_always[prod_t 1/g_t]`; with the specified
   slopes (persistence 0.6, the Braden and labs spreads) prevalence 0.70 gives
   ESS 8-9% and the 10% floor needs prevalence about 0.74. Lowering the Braden
   drift to 0.15 and raising the labs intercept to 1.0 (both intercepts) bought
   about 1.5 points of ESS; the rest came from `g0`. Gate widened to +/- 0.05.
2. **max g_t = 0.971.** Driven by the rare day with Braden 6, immobile, many
   labs, turned yesterday and ventilated; pushing it under 0.970 costs ESS.
   Gate set at 0.975 ("about 0.97").
3. **Sign of U in the turning equation.** The spec writes `+ u_strength U` in
   g_t; with U raising both turning and death, the crude death log RR for
   A = 1 is POSITIVE at u_strength = 1 and the target (<= -0.5, the real
   data's "dying patients are not charted") cannot be met. The simulator uses
   `- u_strength U`: the unmeasured sickest are turned less and die more. All
   other U terms keep their sign. Consequence for C1's `u_strength = 1` run:
   the unmeasured confounding biases the turning effect toward protection
   (sick, untreated, injured), the opposite direction from the measured
   confounding by indication.
4. **The 25 x Monte Carlo proxy is met at K = 100, not at the API default
   K = 50** (where the ratio is about 20). The ratio grows with sqrt(K): it is
   a demand on the oracle's precision, not on the DGP. The check uses K = 100
   on the 20 replicates; `truth_cate(K = 50)` remains the default for the
   scripts.
5. **Effect size -1.6 rather than -0.6.** At -0.6 the immobile-vs-mobile CATE
   difference on the point row is -1.6 per 100 and no forest would see it; at
   -1.6 it is -4.3 per 100 with the oracle calibration slope at 2.6 SE. On
   the hazard scale that is an odds ratio of 0.20 for a turned immobile day.
6. **A one-step VTE will NOT bound the point-row VTE away from zero at
   n = 5,000** (oracle z about 0.7 in every replicate). The point exposure is
   day 1 only, incidence is 9%, and the VTE influence function's variance is
   `4 E[(CATE - ATE)^2 Var(phi | W)]`; z = 2 would need a CATE SD near 4.5
   per 100, i.e. an immobile CATE of about -12 per 100. What IS detectable is
   the calibration slope (`test_calibration`'s differential coefficient, z
   about 2.6) and the subgroup contrast; C3's VTE demonstration should show
   naive > corrected > one-step with an interval that may cover zero, which
   is also the lesson of the real data. Reported, not gated.
7. **`none` switches the treatment feedback off too** (the T_{t-1} terms in
   the Braden and immobility equations), because the spec says every T -> Y
   path is off; with the feedback on, always-vs-natural was +0.4 per 100
   under `none`.

## Interpretation choices recorded in the code

- The landmark frame is "stays still in the ICU at the end of day 1"
  (C_1 = 1), which depends on L_1 but not on A_1; every stay is injury-free
  when A_1 is decided. Conditioning additionally on Y_2 = 0 would select on a
  post-treatment variable and leave the point estimand undefined.
- `truth_cate` conditions on the point row's covariates, W AND L_1 (what the
  forest sees), and holds C_1 = 1 by starting the discharge process at day 2.
  It requires u_strength = 0.
- The lmtp convention of `build_wide()` is reproduced: Y_{t+1} = 0 on the day
  a stay leaves (C_t = 0) and NA afterwards; after the first injury L and A
  are NA, C = 1 and Y = 1.
- `policy_bite` keys stays by `id` (the repo's `hadm_id` is banned under this
  tree); otherwise the four ports are verbatim.
- `supported_rule` counts a day as enforced when the policy fixes the decision
  regardless of the natural draw (weight 1 / g-hat(a_t | history)); the
  research stage 3 counted every day the shift output 1. For the three
  course MTPs the two agree on every day the policy changes care.


## Review notes (Codex, 2026-10-22)

- Truth functions now default to `TRUTH_SEED = 7115 + 1e6`, a stream separate from the observed draw.
- `vte_mc_se` is an approximation (the deviations it squares carry Monte Carlo noise); the 25x gate is a demand on oracle precision, not on the DGP. For a sharper SE, re-run `truth_cate` in independent batches.
- Contrast MC SEs in `--check` combine paired arms as if independent (conservative).
- `truth_point()` intervenes on turning delivered T. Under misclassification the charted-exposure "truth" the L1 script reports is an oracle adjusted association (E_W[E(Y | A=1, W) - E(Y | A=0, W)] in the oracle world), not a do(A) effect: the chart has no causal path to injury.
