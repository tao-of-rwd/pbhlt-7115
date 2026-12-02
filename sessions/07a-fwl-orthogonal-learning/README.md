# Session 7a: From Partialling Out (1933) to Orthogonal Machine Learning

**Course:** PBHLT 7115: Causal Methods in Public Health (Spring 2027)  
**Q-D-M Phase:** `M` (Model & Estimation)  
**8-Step Causal Roadmap:** Step 5 (Define Statistical Estimand) and Step 6 (Choose Estimator)  
**Unit of Analysis:** Individual unit (semiparametric nuisance residualization)

---

## Key Message

> "Partialling out confounders connects Frisch-Waugh-Lovell (1933) directly to Double Machine Learning and the efficient influence function."

---

## Session Overview

Why do **Double/Debiased Machine Learning (`DoubleML`)** and **Targeted Minimum Loss-Based Estimation (`TMLE`)** both permit $\sqrt{n}$-consistent causal inference with machine learning learners when naive ML plug-in regressions fail? This session traces one continuous mathematical line from Ragnar Frisch and Frederick Waugh's 1933 partialling-out theorem to modern semiparametric theory. We show that ordinary least squares adjustment equals regressing outcome residuals $\tilde{Y} = Y - \hat{E}[Y \mid W]$ on treatment residuals $\tilde{A} = A - \hat{E}[A \mid W]$, explain why replacing OLS with machine learning introduces first-order regularization bias without **Neyman orthogonality** and **cross-fitting**, and compare how `DoubleML` (moment conditions) and `TMLE` (targeted substitution) exploit the **efficient influence function (EIF)**.

---

## Learning Objectives

By the end of this session, you will be able to:

1. State and verify the Frisch-Waugh-Lovell (FWL) theorem in R, demonstrating exact numerical equivalence between multiple regression and residual-on-residual regression.
2. Explain why naive machine learning plug-in estimators suffer $O(n^{-1/4})$ regularization and overfitting bias that invalidates standard confidence intervals.
3. Define **Neyman orthogonality** and **$K$-fold cross-fitting**, showing how orthogonal scores convert first-order nuisance errors into negligible second-order products.
4. Read the three pieces of the ATE efficient influence function (EIF) and contrast how `DoubleML` (estimating equations) and `TMLE` (logistic fluctuation substitution) operationalize it.
5. Compare seven point-treatment estimators (`Crude`, `PS Matching`, `PS Weighting`, `G-computation`, `FWL`, `TMLE`, and `DoubleML`) on a single base-R statin-cholesterol structural simulation.

---

## Session Materials

| Resource | Path | Description |
| :--- | :--- | :--- |
| **Slides (PDF)** | [`slides/session_07a_slides.pdf`](slides/session_07a_slides.pdf) | Single-file Metropolis Beamer deck (`slides/session_07a_slides.tex`) |
| **Study Guide (PDF)** | [`guide/session_07a_guide.pdf`](guide/session_07a_guide.pdf) | FWL, Neyman orthogonality, cross-fitting, EIF, and `DoubleML` vs. `TMLE` (`guide/session_07a_guide.tex`) |
| **R Worked Example** | [`code/session_07a_worked_example.Rmd`](code/session_07a_worked_example.Rmd) | Seven-estimator comparison in R on a base-R statin SCM |
| **Interactive Explorer** | [`viz/eif-visualization.html`](viz/eif-visualization.html) | Browser sandbox for influence functions, FWL stages, TMLE tilting, and DML folds |

---

## Session Outline

1. **The Frisch-Waugh-Lovell Theorem (1933):** Breaking multiple regression into explicit treatment and outcome residualization.
2. **Regularization Bias & Cross-Fitting:** Why flexible ML learners require out-of-fold nuisance predictions and orthogonal scores (`Chernozhukov et al., 2018`).
3. **The Efficient Influence Function (EIF):** One equation uniting IPW weights, outcome residuals, G-computation plug-in predictions, and semiparametric variance bounds.
4. **Two Orthogonal Traditions (`DoubleML` vs. `TMLE`):** Econometric moment equations versus biostatistical targeted substitution.
5. **Seven-Method Synthesis:** Side-by-side empirical recovery on synthetic statin data.

---

## Course Navigation

- **Previous:** [Session 6b: Doubly Robust Estimation: AIPW and Point-Treatment TMLE](../06b-doubly-robust-tmle/README.md)
- **Next:** [Session 7b: Instrumental Variables and Local Average Treatment Effects](../07b-instrumental-variables/README.md)
- **Companion Tool:** [Causal Navigator (8-Step Causal Roadmap)](https://navigator.tao-rwd.com)
