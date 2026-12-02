# Session 05a: Self-Controlled Case Series (SCCS)

- **Week 5, Session 5a** | Format: Lecture + Synthetic R Lab
- **Q-D-M Phases:** Data (`D`), Model (`M`)
- **8-Step Causal Roadmap:** Steps 3, 4, 5, and 6 ([Causal Navigator](https://navigator.tao-rwd.com))
- **Unit of Analysis:** Within-person person-time intervals (cases only)

> **Key Message:** When individuals act as their own control, time-invariant confounders cancel in the conditional likelihood.

## Overview

Between-person cohort and propensity-score comparisons remain vulnerable whenever baseline clinical frailty, genetics, or healthcare-seeking habits are unmeasured. Introduced by Farrington (1995) for vaccine safety surveillance, the **Self-Controlled Case Series (SCCS)** design shifts the unit of analysis to within-person person-time intervals among individuals who experienced the event. Conditioning each case's Poisson count process on their total observed events eliminates all multiplicative time-invariant confounders ($U_i$, measured or unmeasured) automatically. Under its four structural assumptions (rare or independent recurrent events, event-independent observation periods, event-independent subsequent exposures, and exposure-independent outcome ascertainment) plus adjustment for time-varying confounders such as age or season, **SCCS estimates a causal relative incidence** in the specified risk window while **omitting baseline absolute risk** (which requires external population denominators).

## Learning Objectives

1. Explain how conditioning on total individual event count eliminates time-invariant confounding.
2. Clarify that SCCS estimates a causal relative incidence under its four assumptions while omitting baseline absolute risk.
3. Diagnose event-dependent exposure, mortality censoring, and age/season time-varying confounding.
4. Fit a conditional Poisson SCCS model in R on fully synthetic post-vaccination timelines.

## Session Materials

- **Slides (PDF):** [`slides/session_05a_slides.pdf`](slides/session_05a_slides.pdf) ([LaTeX source](slides/session_05a_slides.tex))
- **Study Guide (PDF):** [`guide/session_05a_guide.pdf`](guide/session_05a_guide.pdf) ([LaTeX source](guide/session_05a_guide.tex))
- **R Notebook:** [`code/session_05a_sccs_synthetic.Rmd`](code/session_05a_sccs_synthetic.Rmd) (100% synthetic SCCS post-vaccination cohort generator, `SCCS::standardsccs()`, risk-window sensitivity, and pre-exposure deferral washout check)
- **Homework 5 (Student Prompt):** [`homework/HW5.pdf`](homework/HW5.pdf) ([LaTeX source](homework/HW5.tex))
