# Session 14b: Difference-in-Differences, Parallel Trends, and Staggered-Adoption Traps

## Instructor Notes (Public Teaching Flow)

### Key Message
"When treatment varies across groups and time, compare changes rather than levels, and beware forbidden comparisons under staggered rollouts."

### Pre-Class Checklist
- Slides: `slides/session_14b_slides.pdf` (focused 26-frame deck; full-semester synthesis now lives in Session 15b)
- Interactive browser app: `viz/did-visualization.html` (four tabs: $2\times 2$ DiD, Parallel Trends, Dynamic Event Study, and Goodman-Bacon Staggered TWFE)
- Study guide and homework: `guide/session_14b_guide.pdf`, `homework/HW14.pdf`
- R companion and dataset: `code/session_14b_did.Rmd`, `code/aca_medicaid_did.csv`

---

### Timing and Flow (~75 minutes)

#### Part 1: The $2 \times 2$ DiD Estimand and Regression (25 min)
1. Connect back to Session 14a: when an entire state adopts Medicaid expansion in 2014 without an age cutoff, adding non-expansion states provides a contemporaneous baseline trend.
2. Walk through the $2 \times 2$ cell table and have students compute $\Delta_T - \Delta_C$ by hand before showing how the OLS interaction term $\beta_3$ and Two-Way Fixed Effects (`fixest::feols`) recover the identical number.
3. Emphasize state-clustered standard errors (`cluster = ~state_fips`) because policy is assigned at the state level and serial correlation persists within states over time.

#### Part 2: Parallel Trends, Scale Dependence, and Event Studies (25 min)
1. Open Tab 2 of `viz/did-visualization.html` and toggle from Parallel to Diverging pre-trends while sliding the pre-trend divergence rate so students see exact bias $\hat{\tau}_{\mathrm{DiD}} - \tau$ emerge.
2. Flag functional-form scale dependence (additive percentage points vs. log rates when baseline uninsured levels differ) and Ashenfelter anticipation dips at $k = -1$.
3. Open Tab 3 of `viz/did-visualization.html` and walk through dynamic event-study leads ($k \le -2$) and lags ($k \ge 0$).

#### Part 3: Staggered Rollouts and Goodman-Bacon Decomposition (25 min)
1. Show that seven states expanded Medicaid between 2015 and 2019 rather than in 2014.
2. Use Tab 4 of `viz/did-visualization.html` to demonstrate Goodman-Bacon's decomposition: when early adopters experience a growing post-treatment effect, using already-treated early adopters as "controls" for late adopters biases static TWFE toward zero or flips its sign.
3. Walk through `fixest::sunab(cohort, year)` in `code/session_14b_did.Rmd` and preview Session 15a (`CP6`), where `sunab`, exact Fisher permutation, and Triple-Differences evaluate state vaccine-exemption repeals on Yale PopHIVE streams.
