# Session 04a: Inverse Probability Weighting with Propensity Scores

- **Week 4, Session 4a** | Format: Lecture + R Estimation Notebook
- **Q-D-M Phases:** Data (`D`), Model (`M`)
- **8-Step Causal Roadmap:** Steps 4 and 6 ([Causal Navigator](https://navigator.tao-rwd.com))
- **Unit of Analysis:** Individual patient (Cattaneo birthweight cohort)

> **Key Message:** The propensity score is a balancing score.

## Overview

Rosenbaum and Rubin (1983) proved that the scalar propensity score $e(W) = P(A = 1 \mid W)$ summarizes high-dimensional confounders $W$ for treatment balance: if conditional exchangeability holds given $W$, it also holds given $e(W)$. Inverse Probability Weighting (IPW) uses estimated propensity scores to construct a pseudo-population in which baseline covariates are balanced across treatment arms. Using the empirical Cattaneo maternal-smoking and infant-birthweight cohort ($N = 4{,}642$), we compare unstabilized Horvitz-Thompson and stabilized Hajek IPW estimators with design-based survey standard errors, audit propensity overlap and extreme weights, and contrast parametric `glm` propensity models against ensemble `SuperLearner`.

## Learning Objectives

1. Derive inverse probability weights from estimated propensity scores to construct a pseudo-population.
2. Contrast unstabilized Horvitz-Thompson and stabilized Hajek IPW estimators with survey-robust variance.
3. Audit propensity overlap and extreme weights using `glm` and `SuperLearner` on the Cattaneo dataset.

## Session Materials

- **Slides (PDF):** [`slides/session_04a_slides.pdf`](slides/session_04a_slides.pdf) ([LaTeX source](slides/session_04a_slides.tex))
- **R Notebook:** [`code/session_04a_ipw.Rmd`](code/session_04a_ipw.Rmd) (Horvitz-Thompson vs. Hajek IPW, `survey` robust variance, overlap diagnostics, and `SuperLearner` propensity estimation)
- **Dataset:** [`code/cattaneo2.csv`](code/cattaneo2.csv) (Empirical Cattaneo singleton birthweight cohort)
