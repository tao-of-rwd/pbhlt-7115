# Session 14a: Cutoffs in Time (ITS) vs. Cutoffs in a Running Variable (RDD)

## Instructor Notes (Public Teaching Flow)

### Key Message
"A cutoff in calendar time carries very different identification threats than a cutoff in an individual running variable."

### Pre-Class Checklist
- Slides: `slides/session_14a_slides.pdf`
- Interactive browser app: `viz/rdd-its-visualization.html` (five tabs with live cutoff and bandwidth sliders)
- Study guide: `guide/session_14a_guide.pdf`
- R companion and open CSVs: `code/session_14a_rdd_its.Rmd`, `code/simpsons_episodes.csv`, `code/weekly-hosp-rate-age.csv`
- Anchor article link: Greene et al. (2022), *Vaccine: X*, doi:10.1016/j.jvacx.2021.100134 (`PMC8694652`)

---

### Timing and Flow (~75 minutes)

#### Part 1: Interrupted Time Series with *The Simpsons* (20 min)
1. Pose the opening question on broadcast episode ratings and ask students where they believe quality shifted.
2. Walk through the segmented regression parameterization ($\beta_0, \beta_1, \beta_2, \beta_3$) and highlight the dashed pre-trend projection as the ITS counterfactual.
3. Open Tab 1 of `viz/rdd-its-visualization.html` and drag the cutoff slider across Seasons 6 to 15 so students watch $\hat{\beta}_2$ and $\hat{\beta}_3$ change in real time.
4. Discuss history shocks, maturation, instrumentation shifts, and why `nlme::gls()` with `corAR1()` widens standard errors under positive serial correlation.

#### Part 2: Regression Discontinuity and NYC Vaccine Eligibility (25 min)
1. Introduce New York City's January 2021 COVID-19 vaccine eligibility expansion at age 65 (Greene et al., 2022).
2. Contrast the external policy threshold ($c = 65$ on individual age) against the analyst-chosen calendar break in *The Simpsons*.
3. Connect sharp vs. fuzzy RDD directly back to Session 7b: when crossing $c = 65$ raises vaccination uptake probabilistically, the fuzzy RDD ratio acts as a local instrumental variable estimator for compliers at age 65.
4. Highlight the Roadmap Step 3 data audit: public NYC repositories publish 10-year age groups (`55-64`, `65-74`), whereas local polynomial RDD requires single-year age near 65.

#### Part 3: Local Polynomial Estimation with `rdrobust` (15 min)
1. Use Tab 2 of `viz/rdd-its-visualization.html` to vary the bandwidth $h$ and illustrate the bias-variance trade-off.
2. Walk through `rdrobust()` (MSE-optimal bandwidth + bias-corrected robust CIs) and `rddensity()` (McCrary sorting diagnostic) on the 25,000-person synthetic exact-age cohort in `code/session_14a_rdd_its.Rmd` (oracle jump $= -0.04$).
3. Prompt students on compound treatments at age 65: Medicare eligibility also begins at 65, illustrating why Step 4 requires checking whether multiple policies share the same threshold.

#### Part 4: Synthesis and Bridge to Session 14b (15 min)
1. Synthesize the specificity argument: contemporaneous 64.9-year-olds and 65.1-year-olds experience the same weekly epidemic wave, ruling out calendar history shocks that threaten single-series ITS.
2. Preview Session 14b: when an entire state adopts a policy on one date without an individual score cutoff, adding untreated comparison states yields Difference-in-Differences.
