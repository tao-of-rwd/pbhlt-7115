# Session 12b: Clinical Arc III: Who Responds? CATE, VTE, Causal Forests, and TE-VIM

**Course:** PBHLT 7115: Causal Methods in Public Health
**Week:** 12, Session b (Clinical Arc C3 of 3)
**Format:** Lecture & Lab (90 minutes)
**Q-D-M Phases:** Model (`M`)
**8-Step Causal Roadmap:** Steps 5, 6, 8 ([Causal Navigator](https://navigator.tao-rwd.com))
**Unit of Analysis:** Conditional treatment effect surface $E[Y^1 - Y^0 \mid W, L_1]$

## Key Message

Three questions hide in one: does the effect vary, who carries it, and can you rank by it. Answer them in that order, and state which one you answered.

## Session Overview

Session 12b concludes the three-part ICU Repositioning Clinical Arc by decomposing "who responds?" into three distinct semiparametric estimands built from the efficient influence function (Session 7a): global variance of the treatment effect (one-step VTE), conditional prioritization via `grf` causal forests and honest rank-weighted average treatment effects (TOC/AUTOC/Qini RATE), and treatment-effect variable importance (Algorithm SS-B TE-VIM with guarded normalization), alongside per-day causal excursion effects and the next-day mortality negative control.

## Learning Objectives

1. Separate global effect-variance testing (one-step VTE), subgroup targeting (`grf` causal forests, TOC/RATE), and modifier importance (TE-VIM) as distinct population parameters.
2. Explain the statistical power hierarchy: detecting a directional calibration slope or RATE contrast requires a far smaller sample size than bounding VTE away from zero.
3. Diagnose extrapolation cells via policy bite ($D_i$ EIF contrasts) and residual confounding via negative-control outcomes (next-day ICU death).
4. Connect subgroup susceptibility in Weeks 11 to 12 directly to individualized, workflow-priced bedside recourse in Week 13 (`CAPRE`).

## Materials

| Resource | Path |
|----------|------|
| Lecture slides (PDF) | [`slides/session_12b_slides.pdf`](slides/session_12b_slides.pdf) |
| Lecture slides source (LaTeX) | [`slides/session_12b_slides.tex`](slides/session_12b_slides.tex) |
| Instructor teaching flow | [`slides/instructor_notes.md`](slides/instructor_notes.md) |
| Student study guide & exercises (PDF) | [`guide/session_12b_guide.pdf`](guide/session_12b_guide.pdf) |
| Clinical Arc III core script (`grf`, VTE, RATE, TE-VIM) | [`code/L3_heterogeneity.R`](code/L3_heterogeneity.R) |
| Longitudinal heterogeneity extension script | [`code/L3_heterogeneity_extended.R`](code/L3_heterogeneity_extended.R) |

## Reproducing the Simulation & Figures

```bash
cd sessions/12b-icu-heterogeneity-grf/code
Rscript L3_heterogeneity.R smoke     # Fast smoke run
Rscript L3_heterogeneity.R full      # Calibrated n = 30,000 heterogeneity run
Rscript L3_heterogeneity.R none      # Instructor null-world check (true VTE = 0)
```

## Bridge to Week 13 (`CAPRE`: Causal Price-Elastic Recourse)

Clinical Arc I to III analyzed population and subgroup causal contrasts across ICU stays and uncovered a striking tension: **surveillance counts** (48-hour lab draws, lactate orders) carry massive predictive signal for HAPrI because sicker patients are tested more intensely, whereas genuine **bedside interventions** (assisted mobilization, scheduled q2h turning, enteral nutrition) operate through physiological mediators under tight nursing effort budgets. In **Week 13 (`13a-capre-causal-recourse` and `13b-capre-workshop`)**, we step to the bedside of a single flagged ICU stay and see how off-the-shelf XAI and cost-weighted counterfactuals fall into the **Diagnostic-Proxy Goodhart Trap**, and how **CAPRE v0.3.0** (`https://github.com/andystats/capre`) combines DAG ancestor gating, microeconomic effort warping, and `SuperLearner`/Mahalanobis overlap diagnostics for credible individualized recourse.
