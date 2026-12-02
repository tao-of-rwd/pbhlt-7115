# Session 14a: Cutoffs in Time (ITS) vs. Cutoffs in a Running Variable (RDD)

**Course:** PBHLT 7115 · Causal Methods in Public Health  
**Week:** 14, Session a  
**Q-D-M Phases:** Data (`D`), Model (`M`)  
**8-Step Causal Roadmap:** Steps 3, 4, 5, 6 ([Causal Navigator](https://navigator.tao-rwd.com))  
**Unit of Analysis:** Time series vs. threshold-assigned cohort

---

## Key Message

> "A cutoff in calendar time carries very different identification threats than a cutoff in an individual running variable."

---

## Session Overview

This session introduces two quasi-experimental designs that exploit structural breaks: Interrupted Time Series (ITS) and Regression Discontinuity Design (RDD). Using *The Simpsons* episode IMDb ratings as an intuitive ITS laboratory and New York City COVID-19 vaccine eligibility at age 65 (Greene et al., 2022) as an empirical RDD anchor, students compare how each design identifies causal effects and why threshold-based assignment yields sharper internal validity than a calendar break.

---

## Learning Objectives

By the end of this session, students will be able to:

1. Distinguish segmented-regression Interrupted Time Series (level shifts, slope changes, autocorrelation, and concurrent shocks) from Regression Discontinuity.
2. State continuity, no-manipulation (McCrary density check), and local randomization or bandwidth trade-offs in sharp and fuzzy RDD.
3. Implement segmented generalized least squares (`nlme::gls`) and local polynomial estimation (`rdrobust`, `rddensity`) in R.

---

## Session Structure

### Part 1: Interrupted Time Series with *The Simpsons*
- Episode IMDb ratings over episode order with a hypothesized break at the Season 8/9 boundary
- Segmented regression parameters: baseline level, pre-trend slope, immediate level shift, and post-break slope change
- Sensitivity to analyst-chosen cutoff placement
- Identification threats: concurrent history shocks, maturation, instrumentation shifts, and functional-form misspecification
- Serial correlation and `nlme::gls()` AR(1) standard errors

### Part 2: Regression Discontinuity Concepts and NYC Vaccine Eligibility
- January 2021 New York City COVID-19 vaccine eligibility threshold at age 65 (Greene et al., 2022)
- Running variable (age), cutoff (65 years), treatment (vaccine eligibility), and outcome (COVID-19 hospitalization)
- Sharp vs. fuzzy RDD and the connection between fuzzy RDD and local instrumental variables at the threshold
- Public NYC surveillance files (`weekly-hosp-rate-age.csv`) for descriptive context alongside the granularity requirement of single-year age data

### Part 3: Local Polynomial RDD in Practice (`rdrobust`)
- Continuity of potential outcomes and the local average treatment effect at the cutoff
- Bandwidth selection and the bias-variance trade-off
- Data-driven MSE-optimal bandwidths and bias-corrected confidence intervals via `rdrobust`
- Manipulation testing via `rddensity` (McCrary density check) on a synthetic exact-age cohort

### Part 4: ITS vs. RDD Architecture Contrast
- Side-by-side comparison across cutoff provenance, comparison units, and core assumptions
- The specificity argument: fewer competing mechanisms produce an abrupt jump at an exact institutional score threshold
- Internal validity ordering across RCT, RDD, DiD, ITS, and simple pre-post comparisons

---

## Materials

| Resource | Path | Description |
|---|---|---|
| Slides (PDF) | [`slides/session_14a_slides.pdf`](slides/session_14a_slides.pdf) | Single-file Metropolis Beamer deck |
| Slides source (LaTeX) | [`slides/session_14a_slides.tex`](slides/session_14a_slides.tex) | Portable LaTeX Beamer source |
| Instructor notes | [`slides/instructor_notes.md`](slides/instructor_notes.md) | Public-safe pacing and discussion prompts |
| Study guide (PDF) | [`guide/session_14a_guide.pdf`](guide/session_14a_guide.pdf) | Student reference sheet with estimands and R syntax |
| R companion (Rmd) | [`code/session_14a_rdd_its.Rmd`](code/session_14a_rdd_its.Rmd) | Segmented GLS ITS and synthetic exact-age `rdrobust` workflow |
| Datasets (CSV) | [`code/simpsons_episodes.csv`](code/simpsons_episodes.csv), [`code/weekly-hosp-rate-age.csv`](code/weekly-hosp-rate-age.csv) | Public episode ratings and NYC age-band hospitalization rates |
| Interactive explorer | [`viz/rdd-its-visualization.html`](viz/rdd-its-visualization.html) | Five-tab interactive cutoff, bandwidth, and fuzzy-RDD explorer |

---

## Running the Code

```r
install.packages(c("tidyverse", "nlme", "rdrobust", "rddensity"))
rmarkdown::render("sessions/14a-its-and-rdd/code/session_14a_rdd_its.Rmd")
```

---

## Anchor Reading and Data References

1. Greene SK, Levin-Rector A, McGibbon E, et al. Reduced COVID-19 hospitalizations among New York City residents following age-based SARS-CoV-2 vaccine eligibility: Evidence from a regression discontinuity design. *Vaccine: X*. 2022;10:100134. doi:[10.1016/j.jvacx.2021.100134](https://doi.org/10.1016/j.jvacx.2021.100134) (PMCID: [PMC8694652](https://pmc.ncbi.nlm.nih.gov/articles/PMC8694652/)).
2. Cattaneo MD, Idrobo N, Titiunik R. *A Practical Introduction to Regression Discontinuity Designs: Foundations*. Cambridge University Press; 2019. doi:[10.1017/9781108684606](https://doi.org/10.1017/9781108684606).
3. Bernal JL, Cummins S, Gasparrini A. Interrupted time series regression for the evaluation of public health interventions: a tutorial. *International Journal of Epidemiology*. 2017;46(1):348-355. doi:[10.1093/ije/dyw098](https://doi.org/10.1093/ije/dyw098).
4. NYC Department of Health and Mental Hygiene public surveillance archive: <https://github.com/nychealth/coronavirus-data>.
