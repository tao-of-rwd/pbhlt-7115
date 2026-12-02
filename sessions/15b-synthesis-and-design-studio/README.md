# Session 15b: Course Synthesis and Design Studio

**Course:** PBHLT 7115 · Causal Methods in Public Health  
**Week:** 15, Session b  
**Format:** Capstone Design Studio & Synthesis Workshop  
**Q-D-M Phases:** Query (`Q`), Data (`D`), Model (`M`)  
**8-Step Causal Roadmap:** Steps 1, 2, 3, 4, 5, 6, 7, 8 ([Causal Navigator](https://navigator.tao-rwd.com))  
**Unit of Analysis:** Full-semester cross-regime architecture

---

## Key Message

> "Every estimator in your toolkit answers a causal question honestly only after the unit of analysis, data provenance, and identification assumptions earn the right."

---

## Studio Overview

Across fifteen weeks, PBHLT 7115 has progressed from potential outcomes, directed acyclic graphs, and target trial protocols through semiparametric machine-learning estimators, longitudinal clinical strategies, individualized recourse, and macro-policy panel designs. Session 15b brings all five causal regimes onto one table so students can justify why a given study design fits a public-health problem, audit their completed 6-checkpoint [Causal Navigator](https://navigator.tao-rwd.com) study record, and prepare crisp Week 16 IMRAD briefings.

---

## Learning Objectives

By the end of this studio, students will be able to:

1. Compare all five course regimes side by side: point-treatment i.i.d., within-person case-only, longitudinal patient trajectory, individualized causal recourse, and jurisdiction panel policy.
2. Audit completed 8-step Causal Navigator study records across Checkpoints `CP1` through `CP6` ahead of final IMRAD presentations.
3. Translate Checkpoints `CP1` to `CP6` into transparent Introduction, Methods, Sensitivity, Results, and Limitations sections.

---

## 1. The Five-Regime Causal Architecture Table

Every method covered in PBHLT 7115 solves a specific structural bottleneck defined by **where treatment is assigned**, **how units interact**, and **which confounders are observed**.

| Regime & Sessions | Unit of Analysis & Target Estimand | SUTVA / Interference | Positivity Requirement | Unmeasured Confounding Strategy | Primary R / Python Tools |
|---|---|---|---|---|---|
| **1. Point-Treatment i.i.d.**<br>*(Weeks 4, 6, 7, 9b)* | Independent patient or participant $i$ ($n = 10^3\text{–}10^6$); marginal $\mathrm{ATE}$, $\mathrm{ATT}$, or complier $\mathrm{LATE}$ | Assumes zero interference across patients ($Y_i(a_i)$ independent of $a_{-i}$) | Smooth propensity support $0 < g(W_i) < 1$ across measured baseline $W_i$; audit via Love plots and weight tails | Backdoor conditioning on $W_i$ (`IPW`, `G-comp`, `TMLE`, `DML`); valid instrument $Z_i$ (`IV` / `2SLS`) when $U_i$ blocks backdoor; quantify residual gap via E-values and `sensemakr` | `WeightIt`, `MatchIt`, `cobalt`, `SuperLearner`, `tmle`, `DoubleML`, `ivreg`, `sensemakr` |
| **2. Within-Person Case-Only**<br>*(Week 5: SCCS & Myocarditis)* | Person-time risk vs. control intervals inside individuals experiencing the event ($Y_{i+} \ge 1$); causal relative incidence ($\mathrm{RI}$) | Within-person intervals compared conditionally on $N_i$; baseline absolute population risk omitted | Each case contributes both post-exposure risk time and unexposed control time across age/season strata | Conditioning on total individual event count cancels **all time-invariant** unmeasured confounders $U_i$ multiplicatively; adjust explicitly for rapid age and calendar-season trends | `SCCS`, `survival::clogit`, `gnm` (conditional Poisson), base-R timeline simulators |
| **3. Longitudinal Patient Trajectory**<br>*(Weeks 8, 9a, 11, 12)* | Repeated stay-day or person-period trajectory $(W, L_1, A_1, \dots, L_K, A_K, Y)$; counterfactual risk under static, dynamic $d_t(H_t)$, or MTP shift policies, plus $\mathrm{CATE}$ / $\mathrm{VTE}$ / $\mathrm{RATE}$ | Individual patient trajectory assumed non-interfering; aligning eligibility, assignment, and follow-up at $t_0$ prevents immortal time bias | Cumulative sequential overlap $\prod_{t=1}^K g_t(A_t \mid H_t) > 0$; when deterministic rules collapse ESS, target positivity-supported modified treatment policies (`LMTP`) | Sequential exchangeability $Y^{\bar{d}} \perp A_t \mid H_t$ handling treatment-confounder feedback ($A_1 \to L_2 \to A_2$) via iterated G-formula; audit latent acuity $U$ and charting sinks ($T_t$ vs. $A_t$) | `ltmle`, `lmtp`, `survival::survSplit` (`CCW`), `SuperLearner`, `grf` (`causal_forest`, `rank_average_treatment_effect`) |
| **4. Individualized Clinical Recourse**<br>*(Week 13: CAPRE)* | Single flagged high-risk patient stay $x_i$; minimum-effort interventional action bundle $\delta^*$ achieving target risk reduction under partial DAG knowledge | Recourse acts on one patient's modifiable upstream clinical levers while holding unit workflow prices explicit | Proposed counterfactual bundle must remain inside empirical covariate support, audited via Mahalanobis Kish `overlap_ess` | Partial-knowledge DAG ancestor gating blocks Goodhart manipulation of downstream recording proxies (`lab_count_48h`); SuperLearner ensemble dispersion $\sigma_{\mathrm{MD}}$ penalizes epistemic extrapolation | `capre` (R and Python), `SuperLearner`, `scikit-learn`, Credence / base-R structural oracles |
| **5. Jurisdiction Panel Policy**<br>*(Weeks 14, 15a: ITS, RDD, DiD, PopHIVE)* | Aggregate time series $t$, score-threshold cohort $X_i \approx c$, or state-by-year panel $(s, t)$ ($N \approx 50$, $T \approx 10\text{–}20$); break shift, cutoff $\mathrm{LATE}$, cohort $\mathrm{ATT}$, or $\mathrm{DDD}$ | State-cohort aggregation **internalizes** within-state herd-immunity spillovers; check cross-border spillovers | Cross-sectional state $g(W_s)$ collapses when $G_1$ is small ($G_1 = 4 \Rightarrow \mathrm{ESS}=2.89$); rely on clean never-treated donor cohorts and local density around $c$ | Two-way fixed effects and `sunab` difference out time-invariant state culture $U_s$ and national shocks $\lambda_t$; falsify time-varying shocks via pre-trend leads, within-child negative controls (`DDD`), McCrary checks, and exact Fisher permutation | `nlme::gls`, `rdrobust`, `rddensity`, `fixest` (`feols`, `sunab`), `nanoparquet`, PopHIVE + Navigator MCP |

---

## 2. Four-Question Design Matchmaker (In-Class Studio Exercise)

When reviewing a peer's capstone protocol or encountering a new real-world dataset, run these four questions in strict order before naming an estimator:

1. **Where does treatment vary, and do units interfere?**
   - Individual assignment with minimal spillover points toward Regimes 1 through 4.
   - Cluster or state law assignment ($N \approx 50$) or infectious-disease herd immunity points toward Regime 5 panel designs (`sunab`, `DDD`, exact permutation) or threshold `RDD` when an eligibility score assigns treatment.
2. **Is the exposure a single baseline decision, a transient acute window, or a sustained longitudinal strategy?**
   - Transient acute risk windows with strong time-invariant frailty fit **SCCS** (Regime 2), provided outcomes neither censor observation nor alter subsequent exposure probability.
   - Sustained clinical decisions with treatment-confounder feedback ($A_{t-1} \to L_t \to A_t$) require **CCW, LTMLE, or LMTP** (Regime 3) with explicit time-zero alignment.
3. **Is the decision target a population contrast, a prioritized subgroup rule, or an individualized bedside action plan?**
   - Population contrast: `TMLE`, `AIPW`, `DML`, `LTMLE`, `LMTP`, `rdrobust`, or `sunab`.
   - Subgroup prioritization: test global heterogeneity (`VTE`), then evaluate `grf` targeting operator characteristics (`RATE`).
   - Bedside action bundle for an individual stay: gate downstream proxies with a DAG, price workflow effort, and audit `overlap_ess` + learner dispersion via **CAPRE** (Regime 4).
4. **What sits inside the Causal Gap (Roadmap Step 4 & Step 7)?**
   - Every observational design leaves at least one untestable assumption. Pair the primary estimate with a design-matched falsification or sensitivity check: `sensemakr` / E-values (Regime 1), pre-exposure risk windows (Regime 2), cumulative density-ratio ESS & charting-sink audits (Regime 3), $\sigma_{\mathrm{MD}}$ & `overlap_ess` against structural oracles (Regime 4), or pre-trend leads, negative-control outcomes, and placebo-in-space permutation (Regime 5).

---

## 3. Pre-Presentation Audit Protocol: Exporting Checkpoints `CP1`–`CP6` to IMRAD

In Week 16 (`sessions/16-imrad-presentations/`), every capstone presentation and 2-page briefing follows the **IMRAD** structure mapped directly onto the **8-Step Causal Roadmap** ([`course/navigator-checkpoints/causal_roadmap_study_record.md`](../../course/navigator-checkpoints/causal_roadmap_study_record.md)). Complete this six-point audit during today's studio:

| Checkpoint | Originating Session | Roadmap Steps | Audit Verification Check | Target IMRAD Section |
|---|---|---|---|---|
| **`CP1`** | Session `3b` | Steps 1, 2, 3, 4 | Are population, intervention, comparator, outcome, time zero, and contrast stated without estimator jargon? Does the `dagitty` DAG distinguish measured $W$, unmeasured $U$, mediators, colliders, and recording sinks? | **Introduction** (Steps 1–2) & **Methods: Data / Identification** (Steps 3–4) |
| **`CP2`** | Session `5b` | Steps 1, 3, 5 | Does the unit of analysis match the research question (cohort absolute risk vs. SCCS relative incidence vs. state-year panel)? Are outcome validation and denominator provenance documented? | **Methods: Data & Statistical Estimand** (Steps 3 & 5) |
| **`CP3`** | Session `7b` | Steps 4, 5, 6 | Is the statistical estimand $\psi(P_0)$ written explicitly, and is the estimator (`TMLE`, `DML`, `IV`, `LTMLE`, `LMTP`, `CAPRE`, `rdrobust`, `sunab`) justified by the identification structure rather than software convenience? | **Methods: Identification & Estimation** (Steps 4–6) |
| **`CP4`** | Session `9b` | Steps 4, 7 | Is the single most plausible causal-gap threat named upfront, paired with a quantitative sensitivity or falsification check (`sensemakr`, E-value, Rosenbaum $\Gamma$, negative control, or permutation)? | **Methods: Sensitivity Plan** & **Results: Robustness** (Step 7) |
| **`CP5`** | Session `12a` | Steps 1, 3, 5, 6 | Are eligibility, treatment assignment, and start of follow-up aligned at $t_0 = 0$ (zero immortal time)? Have propensity overlap, weight distributions, or cumulative density ratios been inspected? | **Methods: Time-Zero & Positivity Diagnostics** (Steps 3, 4, 6) |
| **`CP6`** | Session `15a` | Steps 1–8 | Are simulated vs. empirical numbers labeled unambiguously? Does the conclusion match the strength of identification, and have you contrasted your chosen design against at least one alternative feasible design? | **Results & Discussion** (Step 8) |

### Exporting from Causal Navigator (`https://navigator.tao-rwd.com`)

1. Open your study in [Causal Navigator](https://navigator.tao-rwd.com) and confirm all eight step cards show completed entries and an attached `dagitty` graph in Step 2.
2. Export the structured Markdown/PDF study summary (or finalize [`course/navigator-checkpoints/causal_roadmap_study_record.md`](../../course/navigator-checkpoints/causal_roadmap_study_record.md)).
3. Map your exported fields into the Week 16 LaTeX write-up template ([`../16-imrad-presentations/guide/writeup_template.tex`](../16-imrad-presentations/guide/writeup_template.tex)) or R Markdown briefing kit ([`../16-imrad-presentations/code/anemia_kit.Rmd`](../16-imrad-presentations/code/anemia_kit.Rmd)):
   - **Introduction (2–3 sentences / 2 slides):** Step 1 Causal Question + clinical or policy stakes.
   - **Methods (3–4 paragraphs / 4–5 slides):** Step 2 DAG, Step 3 Data provenance & unit of analysis, Step 4 Identifiability verdict & causal gap, Step 5–6 Estimand & Estimator + positivity/balance diagnostics, Step 7 Sensitivity specification.
   - **Results (1 table + 1 figure / 2–3 slides):** Unadjusted baseline association alongside adjusted causal estimate(s), 95% confidence intervals, overlap/pre-trend diagnostics, and Step 7 sensitivity output.
   - **Discussion (3 short paragraphs / 2 slides):** Step 8 strength-matched substantive interpretation, explicit causal-gap limitations, and comparison to an alternative design.

---

## Materials

| Resource | Path | Description |
|---|---|---|
| Capstone Design Matrix & Audit Guide | [`README.md`](README.md) | Five-Regime Causal Architecture Table and `CP1`–`CP6` to IMRAD protocol |
| 8-Step Living Study Record Template | [`../../course/navigator-checkpoints/causal_roadmap_study_record.md`](../../course/navigator-checkpoints/causal_roadmap_study_record.md) | Standalone Markdown study record accompanying Causal Navigator |
| Week 16 IMRAD Briefing Templates | [`../16-imrad-presentations/`](../16-imrad-presentations/) | Slide deck, LaTeX write-up template, and base-R SCM starter kit |
