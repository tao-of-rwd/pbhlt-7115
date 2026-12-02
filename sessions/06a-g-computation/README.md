# Session 6a: Introduction to Parametric and Flexible G-Computation

**Course:** PBHLT 7115: Causal Methods in Public Health (Spring 2027)  
**Q-D-M Phase:** `M` (Model & Estimation)  
**8-Step Causal Roadmap:** Step 5 (Define Statistical Estimand) and Step 6 (Choose Estimator)  
**Unit of Analysis:** Individual participant (`NHEFS` smoking-cessation cohort)

---

## Key Message

> "G-computation imputes the missing potential outcomes using a model of the outcome process."

---

## Session Overview

Propensity score weighting (`4a`) and matching (`4b`) address confounding by modeling the treatment assignment mechanism $P(A = 1 \mid W)$. This session introduces **G-computation** (Robins's 1986 parametric g-formula, also known as standardization), which approaches the identical causal estimand from the outcome side: model $Q(A, W) = E[Y \mid A, W]$, predict counterfactual outcomes under $A = 1$ and $A = 0$ for every participant, and average over the empirical covariate distribution. Using the National Health and Nutrition Examination Survey Epidemiologic Follow-up Study (`NHEFS`), we implement parametric G-computation with `glm()`, `marginaleffects`, and non-parametric bootstrap inference, then introduce `SuperLearner` ensemble stacking to reduce functional-form misspecification risk.

---

## Learning Objectives

By the end of this session, you will be able to:

1. Contrast propensity score weighting (modeling $P(A \mid W)$) with G-computation (modeling $E[Y \mid A, W]$) within Roadmap Steps 5 and 6.
2. Execute the four-step point-treatment G-computation algorithm: fit $\hat{Q}(A, W)$, predict $\hat{Y}^1$, predict $\hat{Y}^0$, and marginalize over $W$.
3. Implement G-computation in R on `NHEFS` data using `glm()`/`predict()`, the Hernan and Robins three-copy clone trick, and `marginaleffects::comparisons()`.
4. Construct valid 95% confidence intervals for multi-step standardization using the non-parametric bootstrap (`boot`).
5. Fit a cross-validated `SuperLearner` ensemble (`SL.glm`, `SL.glmnet`, `SL.ranger`) for flexible outcome modeling and understand why pure ML plug-in predictions motivate targeted learning (`6b`).

---

## Session Materials

| Resource | Path | Description |
| :--- | :--- | :--- |
| **Slides (PDF)** | [`slides/session_06a_slides.pdf`](slides/session_06a_slides.pdf) | Single-file Metropolis Beamer deck (`slides/session_06a_slides.tex`) |
| **Study Guide (PDF)** | [`guide/session_06a_guide.pdf`](guide/session_06a_guide.pdf) | Mathematical reference sheet and R workflow (`guide/session_06a_guide.tex`) |
| **R Lab Notebook** | [`code/session_06a_g_computation.Rmd`](code/session_06a_g_computation.Rmd) | Reproducible `NHEFS` G-computation, bootstrap, and `SuperLearner` walkthrough |
| **Dataset** | [`code/nhefs.imputed.csv`](code/nhefs.imputed.csv) | Imputed `NHEFS` cohort from Hernan and Robins Chapter 13 |

---

## Session Outline

1. **Roadmap Steps 5 & 6 Context:** Translating $\psi^* = E[Y^1 - Y^0]$ into the standardization functional $\psi(P_0) = E_W[E(Y \mid A=1, W) - E(Y \mid A=0, W)]$.
2. **The Four Steps of G-Computation:** Fit $Q(A, W)$, intervene in software (`qsmk = 1` and `qsmk = 0`), and average individual contrasts.
3. **Empirical Application (`NHEFS`):** Smoking cessation (`qsmk`) and 11-year weight change (`wt82_71`), comparing naive unadjusted means (+2.54 kg) with covariate-standardized G-computation (+3.52 kg).
4. **Uncertainty Propagation:** Why naive regression SEs miss standardization variance, and how `boot` and delta-method `marginaleffects` address inference.
5. **Flexible Outcome Regression (`SuperLearner`):** Cross-validated stacking and why prediction-optimal tuning sets up doubly robust targeting in Session `6b`.

---

## Course Navigation

- **Previous:** [Session 5b: Myocarditis: From a Safety Question to a Study Architecture](../05b-myocarditis-study-design/README.md)
- **Next:** [Session 6b: Doubly Robust Estimation: AIPW and Point-Treatment TMLE](../06b-doubly-robust-tmle/README.md)
- **Companion Tool:** [Causal Navigator (8-Step Causal Roadmap)](https://navigator.tao-rwd.com)
