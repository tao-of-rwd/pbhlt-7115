# Session 04b: Propensity Score Matching and Balance Diagnostics

- **Week 4, Session 4b** | Format: Computational Lab
- **Q-D-M Phases:** Data (`D`), Model (`M`)
- **8-Step Causal Roadmap:** Steps 4, 5, and 6 ([Causal Navigator](https://navigator.tao-rwd.com))
- **Unit of Analysis:** Matched vs. weighted sample (Cattaneo birthweight cohort)

> **Key Message:** "Diagnostics is a critically important activity in most observational studies." (Donald Rubin, 2001)

## Overview

Propensity score adjustment is an outcome-blind design phase: before estimating any treatment effect on $Y$, we must verify whether weighting or matching actually balanced the measured confounders $W$ across treatment arms. Using `MatchIt`, `WeightIt`, and `cobalt` on the empirical Cattaneo birthweight cohort, this lab contrasts nearest-neighbor and caliper matching against IPW, distinguishes the Average Treatment Effect on the Treated (`ATT`) from the population `ATE`, examines King and Nielsen's (2019) cautions regarding propensity-score pruning and estimand drift, and produces Standardized Mean Difference (SMD) tables and Love plots.

## Learning Objectives

1. Implement nearest-neighbor and caliper matching with `MatchIt` and distinguish `ATT` from `ATE`.
2. Evaluate King and Nielsen's cautions regarding pruning, imbalance, and estimand drift.
3. Produce standardized mean difference tables and Love plots with `cobalt` across matched and weighted samples.

## Session Materials

- **Slides (PDF):** [`slides/session_04b_slides.pdf`](slides/session_04b_slides.pdf) ([LaTeX source](slides/session_04b_slides.tex))
- **Study Guide (PDF):** [`guide/session_04b_guide.pdf`](guide/session_04b_guide.pdf) ([LaTeX source](guide/session_04b_guide.tex))
- **R Lab Notebook:** [`code/session_04b_matching.Rmd`](code/session_04b_matching.Rmd) (`MatchIt`, caliper vs. nearest-neighbor matching, `cobalt` Love plots across matched and IPW samples, and cluster-robust inference)
- **Homework 4 (Student Prompt & Starter Template):** [`homework/HW4.pdf`](homework/HW4.pdf) ([LaTeX source](homework/HW4.tex), [`homework/HW4_template.Rmd`](homework/HW4_template.Rmd))
