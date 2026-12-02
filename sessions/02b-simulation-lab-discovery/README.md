# Session 02b: Credence Semi-Synthetic Lab and Limits of Causal Discovery

- **Week 2, Session 2b** | Format: Computational Lab + Interactive Discovery Sandbox
- **Q-D-M Phases:** Query (`Q`), Data (`D`)
- **8-Step Causal Roadmap:** Steps 2 and 4 ([Causal Navigator](https://navigator.tao-rwd.com))
- **Unit of Analysis:** Semi-synthetic cohort (Credence + base R)

> **Key Message:** Simulation is your laboratory: test estimators and discovery algorithms where ground truth is known.

## Overview

Hand-written toy simulations teach graphical intuition, yet critics reasonably ask whether an estimator still works on realistic clinical covariate distributions. **Credence** (`https://github.com/andystats/causally-credible`, following Parikh et al., ICML 2022) separates *realism* (learning joint covariate distributions via a Tabular Variational Autoencoder without touching outcomes) from *truth* (seeding explicit propensity $\lambda$, unmeasured confounding $\rho$, and counterfactual treatment effects $\tau_0$). In this lab, students pair explicit base-R structural causal models with the sealed Credence pneumonia benchmark (`observed.csv` vs. `oracle_truth.csv`) across measured and unmeasured confounding, then explore Markov equivalence classes and causal discovery limits in a browser-native interactive sandbox.

## Learning Objectives

1. Pair explicit base-R structural equations with Credence semi-synthetic cohorts and sealed oracle truths.
2. Quantify how measured and unmeasured confounding shift naive vs. adjusted estimates.
3. Inspect Markov equivalence classes and see why score- and constraint-based causal discovery cannot replace domain assumptions.

## Session Materials

- **Slides (PDF):** [`slides/session_02b_slides.pdf`](slides/session_02b_slides.pdf) ([LaTeX source](slides/session_02b_slides.tex))
- **R Lab Notebook:** [`code/session_02b_credence_scm_lab.Rmd`](code/session_02b_credence_scm_lab.Rmd) (Base-R SCMs + Credence `observed.csv` and sealed `oracle_truth.csv` across $\rho = 0.00$ and $\rho = 0.45$)
- **Interactive Web App:** [`viz/causal-discovery-visualization.html`](viz/causal-discovery-visualization.html) (Interactive Causal Discovery & Markov Equivalence Sandbox)
- **Homework 2 (Student Prompt):** [`homework/HW2.pdf`](homework/HW2.pdf) ([LaTeX source](homework/HW2.tex))
