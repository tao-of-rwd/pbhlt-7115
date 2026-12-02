# Session 15a: Right Data, Clever Identifiability, and the Unit of Analysis (PopHIVE + MCP)

## Instructor Notes (Public Teaching Flow)

### Key Message
"When policy acts on 50 states rather than 50,000 independent patients, credibility comes from getting granular data, respecting the unit of analysis, and designing sharp falsification checks."

### Pre-Class Checklist
- Slides: `slides/session_15a_slides.pdf`
- Study guide: `guide/session_15a_guide.pdf`
- R companion and rendered HTML: `code/session_15a_vaccine_laws_pophive.Rmd`, `code/session_15a_vaccine_laws_pophive.html`
- MCP setup and Utah flu case study: `mcp-guide/POPHIVE_MCP_SETUP_AND_NOTES.md`
- Causal Navigator Checkpoint 6 (`CP6`): `https://navigator.tao-rwd.com`

---

### Timing and Flow (~90 minutes)

#### Part 1: Unit of Analysis and Why Jurisdiction Panels Differ from Individual TMLE (20 min)
1. Frame the central question: students spent Weeks 4 to 13 building propensity weighting, G-computation, TMLE, DML, LTMLE, LMTP, `grf`, and CAPRE on individual patient records, and met ITS, RDD, and DiD in Week 14. Why reach for panel quasi-experiments on state vaccine laws when 3.8 million kindergartners enroll each fall?
2. Walk through the four structural reasons:
   - Effective sample size is $N \approx 50$ state clusters ($G_1 = 4$ full repealers), where semiparametric $\sqrt{n}$ rates fail.
   - Within-state herd immunity creates interference across children, which state-cohort aggregation internalizes.
   - Unmeasured state political and institutional culture $U_s$ confounds cross-sectional comparisons.
   - Empirical positivity collapse: even a 3-covariate logistic propensity model across 46 states shrinks treated ESS to `2.89` states.

#### Part 2: Right Data First with Yale PopHIVE & "Squeezing the Balloon" (20 min)
1. Introduce Yale School of Public Health's PopHIVE platform (`DOI: 10.5281/zenodo.17345935`) and its two-tier architecture: Tier 1 server-verified Rung-1 MCP summaries (`https://mcp.pophive.org/mcp`) paired with Tier 3 public GitHub Parquet files (`{nanoparquet}`).
2. Highlight the four Step 3 data-hygiene findings (`full_exempt` state vs. county numerators, WA 2019 `pivot_wider` `id_cols` split, `"NReq"` strings and cluster samples, and Connecticut's 2021 pre-K grandfathering).
3. Inspect `fig2_balloon_squeeze.pdf`: repealing personal exemptions quadrupled medical exemptions in California (`0.2% -> 0.8%` prior to SB 276) and tripled them in Maine (`0.5% -> 1.5%`), whereas strict preexisting medical review in New York (`0.1%`) prevented substitution.

#### Part 3: Staggered Event Studies (`sunab`) & Exact Fisher Permutation (25 min)
1. Construct the clean donor pool (4 full repealers + 43 never-repealed states, excluding always-strict MS/WV and partial repeals VT/WA).
2. Connect back to Session 14b's Goodman-Bacon decomposition and show the Sun-Abraham (`fixest::sunab`) interaction-weighted event study (`ATT = -3.49 pp`).
3. Contrast the tiny asymptotic clustered standard error (`SE = 0.28` on $G_1 = 4$ states) against exact Fisher randomization inference (500 random state-cohort assignments; 95% null band `[-1.53, +1.68] pp`, `0 of 500` reaching `-3.73 pp`, exact $p = 0.0020$).

#### Part 4: Within-Child Triple-Difference (Washington MMR vs. DTaP) & Checkpoint 6 (25 min)
1. Walk through Washington's May 2019 `HB 1638`, which repealed personal exemptions exclusively for MMR while leaving DTaP exemptions legal in the exact same kindergarten classrooms.
2. Show how saturated state-by-year, state-by-vaccine, and vaccine-by-year fixed effects sweep out COVID-19 closures and reporting shocks (`DDD = +1.17 pp`), and discuss single-state placebo honesty (`G_1 = 1`, rank `#3 of 44`, 1-sided $p = 0.068$).
3. Guide students through **Checkpoint 6 (`CP6`)** in Causal Navigator ahead of Session 15b's cross-regime design studio.
