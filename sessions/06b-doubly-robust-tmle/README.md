# Session 6b: Doubly Robust Estimation: AIPW and Point-Treatment TMLE

**Course:** PBHLT 7115: Causal Methods in Public Health (Spring 2027)  
**Q-D-M Phase:** `M` (Model & Estimation)  
**8-Step Causal Roadmap:** Step 5 (Define Statistical Estimand) and Step 6 (Choose Estimator)  
**Unit of Analysis:** Base-R Structural Causal Model & Credence Semi-Synthetic Benchmark

---

## Key Message

> "Doubly robust estimators give you two distinct opportunities for consistent estimation and valid inference with machine learning."

---

## Session Overview

Session `4a` estimated causal effects by modeling treatment assignment $g_0(W) = P(A = 1 \mid W)$, whereas Session `6a` modeled the outcome surface $Q_0(A, W) = E[Y \mid A, W]$. Each single-nuisance strategy fails when its sole model is misspecified. This lab session introduces **Augmented Inverse Probability Weighting (AIPW)** and **Targeted Minimum Loss-Based Estimation (TMLE)**, which combine $\hat{Q}(A, W)$ and $\hat{g}(W)$ through the efficient influence function (EIF). You will implement TMLE's clever-covariate logistic fluctuation step from scratch in base R, stress-test double robustness across all four specification regimes (`both correct`, `Q misspecified`, `g misspecified`, `both misspecified`), and triangulate six point-treatment estimators on the **Credence** (`causally-credible`) semi-synthetic pneumonia benchmark.

---

## Learning Objectives

By the end of this session, you will be able to:

1. Decompose the AIPW estimator into its G-computation plug-in term and inverse-probability residual augmentation term, proving why consistency holds if either $\hat{Q}$ or $\hat{g}$ is consistent.
2. Execute the point-treatment TMLE targeting algorithm: initial $\hat{Q}^0(A, W)$, propensity $\hat{g}(W)$, clever covariate $H(A, W)$, logistic fluctuation $\hat{\varepsilon}$ solving the EIF score equation, plug-in substitution $\hat{Q}^*$, and influence-function standard errors.
3. Verify double robustness empirically across a 4-way specification stress test using transparent base-R structural equations (replacing CRAN-archived `simcausal`).
4. Triangulate naive, propensity-matched/weighted, G-computation, AIPW, manual TMLE, and `tmle::tmle()` (`SuperLearner`) estimates against sealed **Credence** oracle ground truth.

---

## Session Materials

| Resource | Path | Description |
| :--- | :--- | :--- |
| **Slides (PDF)** | [`slides/session_06b_slides.pdf`](slides/session_06b_slides.pdf) | Single-file Metropolis Beamer deck (`slides/session_06b_slides.tex`) |
| **Study Guide (PDF)** | [`guide/session_06b_guide.pdf`](guide/session_06b_guide.pdf) | AIPW & TMLE equations, EIF inference, and Base-R/Credence workflow (`guide/session_06b_guide.tex`) |
| **R Simulation Lab** | [`code/session_06b_tmle_lab.Rmd`](code/session_06b_tmle_lab.Rmd) | Manual AIPW/TMLE, 4-way double-robustness stress test, and Credence triangulation |
| **Homework 6 (PDF)** | [`homework/HW6.pdf`](homework/HW6.pdf) | Student problem set on G-computation, AIPW, and TMLE (`homework/HW6.tex`) |

---

## Session Outline

1. **The Single-Model Dilemma:** Comparing failure modes of pure IPW ($g$-only) and pure G-computation ($Q$-only).
2. **AIPW Anatomy:** Residual bias correction and why expected augmentation vanishes when either nuisance model converges.
3. **Point-Treatment TMLE:** Logistic tilting with offset $\operatorname{logit}(\hat{Q}^0)$, clever covariate $H(A, W)$, EIF score equation, parameter-space respect, and Wald CIs via $\operatorname{Var}(\text{IF})/n$.
4. **4-Way Stress Test & Credence Benchmark:**Replacing `simcausal` with explicit base-R structural equations and semi-synthetic **Credence** cohorts (`course/shared-sim/data/credence_pneumonia_observed.csv`).
5. **Estimator Triangulation:** Interpreting agreement and divergence across IPW, G-computation, AIPW, and TMLE.

---

## Course Navigation

- **Previous:** [Session 6a: Introduction to Parametric and Flexible G-Computation](../06a-g-computation/README.md)
- **Next:** [Session 7a: From Partialling Out (1933) to Orthogonal Machine Learning](../07a-fwl-orthogonal-learning/README.md)
- **Companion Frameworks:** [Credence (`causally-credible`)](https://github.com/andystats/causally-credible) | [Causal Navigator](https://navigator.tao-rwd.com)
