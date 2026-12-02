# Session 14b: Difference-in-Differences, Parallel Trends, and Staggered-Adoption Traps

**Course:** PBHLT 7115 · Causal Methods in Public Health  
**Week:** 14, Session b  
**Q-D-M Phases:** Data (`D`), Model (`M`)  
**8-Step Causal Roadmap:** Steps 3, 4, 5, 6 ([Causal Navigator](https://navigator.tao-rwd.com))  
**Unit of Analysis:** Group-by-time panel (state Medicaid expansion)

---

## Key Message

> "When treatment varies across groups and time, compare changes rather than levels, and beware forbidden comparisons under staggered rollouts."

---

## Session Overview

When a policy applies to entire jurisdictions on a calendar date without an individual running-variable threshold, neither single-series ITS nor RDD isolates the effect from nationwide secular shocks. Difference-in-Differences (DiD) adds untreated comparison jurisdictions and compares pre-to-post changes across groups. Using U.S. Census Small Area Health Insurance Estimates (SAHIE) around Affordable Care Act Medicaid expansion, this session builds from the hand-computed $2 \times 2$ ATT table to dynamic event-study diagnostics and Goodman-Bacon's decomposition of staggered two-way fixed effects (TWFE), setting up Session 15a's `fixest::sunab` and Triple-Difference analyses on live Yale PopHIVE streams.

---

## Learning Objectives

By the end of this session, students will be able to:

1. Derive the $2 \times 2$ Difference-in-Differences ATT estimand and connect hand-computed cell means to interaction regression and two-way fixed effects.
2. Scrutinize parallel pre-trends, anticipation, and functional-form scale dependence via dynamic event-study plots.
3. Explain Goodman-Bacon's decomposition showing how already-treated units act as contaminated controls under staggered TWFE, and apply `fixest::sunab()` for cohort-specific event studies.

---

## Session Structure

### Part 1: The $2 \times 2$ Difference-in-Differences Framework
- Motivating policy: 2014 ACA Medicaid expansion vs. non-expansion states on Census SAHIE uninsured rates (2010 to 2019)
- Double differencing: removing time-invariant state differences and common national shocks simultaneously
- Target causal estimand: Average Treatment Effect on the Treated ($\mathrm{ATT}$)
- Connecting the $2 \times 2$ cell table to OLS interaction regression and Two-Way Fixed Effects (`fixest::feols`) with state-clustered standard errors

### Part 2: Parallel Trends, Scale Dependence, and Event Studies
- Parallel counterfactual trends: assessable via pre-treatment leads, untestable in post-treatment periods
- Scale dependence (additive percentage-point trends vs. multiplicative log-odds trends when baseline levels differ)
- Anticipation checks (Ashenfelter's dip) and stable-composition audits
- Dynamic event-study specification normalized to $k = -1$

### Part 3: Staggered Adoption and Forbidden Comparisons
- Why states adopting in staggered waves (2014, 2015, 2016, 2019) break static TWFE
- Goodman-Bacon (2021) theorem: static TWFE weights clean Treated-vs.-Never-Treated $2 \times 2$ contrasts alongside contaminated Later-vs.-Already-Treated $2 \times 2$ contrasts
- Negative weights under dynamic treatment effects and cohort-specific solutions (`fixest::sunab`, Callaway and Sant'Anna)
- Bridge to Session 15a: small-cluster inference ($G_1 = 4$), interference, and live PopHIVE policy evaluation

---

## Materials

| Resource | Path | Description |
|---|---|---|
| Slides (PDF) | [`slides/session_14b_slides.pdf`](slides/session_14b_slides.pdf) | Focused 26-frame Metropolis Beamer deck |
| Slides source (LaTeX) | [`slides/session_14b_slides.tex`](slides/session_14b_slides.tex) | Portable LaTeX Beamer source |
| Instructor notes | [`slides/instructor_notes.md`](slides/instructor_notes.md) | Public-safe pacing and discussion prompts |
| Study guide (PDF) | [`guide/session_14b_guide.pdf`](guide/session_14b_guide.pdf) | Reference sheet on $2 \times 2$ DiD, event studies, and `sunab` |
| R companion (Rmd) | [`code/session_14b_did.Rmd`](code/session_14b_did.Rmd) | Census SAHIE $2 \times 2$ DiD, `feols` event study, and staggered `sunab` |
| Dataset (CSV) | [`code/aca_medicaid_did.csv`](code/aca_medicaid_did.csv) | State-by-year Census SAHIE uninsured rates (2010 to 2019) |
| Interactive explorer | [`viz/did-visualization.html`](viz/did-visualization.html) | Four-tab interactive DiD, parallel-trends, event-study, and Goodman-Bacon explorer |
| Homework 14 (PDF) | [`homework/HW14.pdf`](homework/HW14.pdf) | Combined problem set covering ITS, RDD, and DiD |

---

## Running the Code

```r
install.packages(c("tidyverse", "fixest"))
rmarkdown::render("sessions/14b-difference-in-differences/code/session_14b_did.Rmd")
```

---

## Key References

1. Goodman-Bacon A. Difference-in-differences with variation in treatment timing. *Journal of Econometrics*. 2021;225(2):254-277. doi:[10.1016/j.jeconom.2021.03.014](https://doi.org/10.1016/j.jeconom.2021.03.014).
2. Sun L, Abraham S. Estimating dynamic treatment effects in event studies with heterogeneous treatment effects. *Journal of Econometrics*. 2021;225(2):175-199. doi:[10.1016/j.jeconom.2020.09.006](https://doi.org/10.1016/j.jeconom.2020.09.006).
3. Callaway B, Sant'Anna PHC. Difference-in-differences with multiple time periods. *Journal of Econometrics*. 2021;225(2):200-230. doi:[10.1016/j.jeconom.2020.12.001](https://doi.org/10.1016/j.jeconom.2020.12.001).
4. Roth J, Sant'Anna PHC, Bilinski A, Poe J. What's trending in difference-in-differences? A synthesis of the recent econometrics literature. *Journal of Econometrics*. 2023;235(2):2218-2244. doi:[10.1016/j.jeconom.2023.03.008](https://doi.org/10.1016/j.jeconom.2023.03.008).
