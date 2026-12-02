# Session 13b: CAPRE Classroom Workshop: Surveillance Proxies vs. Bedside Bundles (R & Python)

**Course:** PBHLT 7115: Causal Methods in Public Health
**Week:** 13, Session b
**Format:** Hands-on Dual-Track R & Python Workshop (90 minutes)
**Q-D-M Phases:** Query (`Q`), Data (`D`), Model (`M`)
**8-Step Causal Roadmap:** Steps 2, 4, 6, 7, 8 ([Causal Navigator](https://navigator.tao-rwd.com))
**Unit of Analysis:** 600-stay synthetic ICU HAPrI cohort (6 flagged held-out stays)

## Key Message

Fit on observed stays, price the workflow honestly, gate non-ancestors with the DAG, and grade proposals against the structural oracle.

## Workshop Overview

Can a lower observational risk score buy a better clinical outcome for the same ICU stay? In this paired R and Python workshop built on **CAPRE v0.3.0** ([`andystats/capre`](https://github.com/andystats/capre)), students compare a cut in 48-hour surveillance counts (`lab_count_48h`, `lactate_draws_48h`) against a coordinated nursing mobility and turning visit (`braden_mobility`, `turning_q2h_pct`) across 600 synthetic ICU records. You will fit two cross-validated `SuperLearner` stacks on 480 training stays, generate counterfactual proposals across four search modes on six flagged test stays in Exercises 1 to 4, and then unseal `code/data/icu-ward-oracle-truth.csv` in Exercise 5 to grade every proposal against unit-level structural truth.

### Suggested 75-to-90 Minute Classroom Timing

| Minutes | Activity |
|---------|----------|
| 0--10 | Inspect flagged stay `ICU-0486` and commit to predictions on proxy cut vs. turning bundle |
| 10--25 | Exercise 1 & 2: Audit the 480/120 split, DAG ancestors (`Anc_G(hapri)`), and proxy price elasticity (`0.08` vs. `0.80`) |
| 25--40 | Exercise 3: Reconstruct shared nursing visit setup costs (`0.450`) and effort-isometric warped coordinates |
| 40--55 | Exercise 4: Stress-test `SuperLearner` dispersion (`lambda_md` in `{0, 0.5, 1.0}`) and Mahalanobis Kish `overlap_ess` |
| 55--75 | Exercise 5: Unseal `icu-ward-oracle-truth.csv`, grade proposals against budget `B = 3.0`, and run `gamma_u = 0` sensitivity |
| 75--90 | Pair debrief and Roadmap Step 8 bedside synthesis |

---

## R Track Quick Start

From the repository root (or from `sessions/13b-capre-workshop/`):

```sh
cd sessions/13b-capre-workshop/code/r-workshop
Rscript class-lab.R output
```

Uses base R (`stats`, `splines`, `grDevices`) plus `jsonlite` (`install.packages("jsonlite")` if absent); the full `capre` R implementation is bundled locally in `code/r-workshop/R/`. For interactive pair work, open [`code/r-workshop/student-worksheet.Rmd`](code/r-workshop/student-worksheet.Rmd) in RStudio with `code/r-workshop/` as the working directory:

```r
source("class-lab.R")
summary_table <- run_class_lab(output_dir = "output")
print(summary_table)

source("capre-exercise.R")
higher_price <- run_capre_exercise(proxy_cost = 0.80)
print(higher_price$summary)
```

---

## Python Track Quick Start

From the repository root (or from `sessions/13b-capre-workshop/`):

```sh
cd sessions/13b-capre-workshop/code/python-workshop
python class_lab.py --output-dir output
```

Requires Python 3.10+ with `numpy`, `pandas`, and `scikit-learn>=1.3` (`python -m pip install numpy pandas "scikit-learn>=1.3"`). The full `capre` Python package is bundled locally in `code/python-workshop/capre/`. For interactive pair work, open [`code/python-workshop/student_workshop.ipynb`](code/python-workshop/student_workshop.ipynb) with `code/python-workshop/` as the kernel working directory:

```python
from class_lab import run_class_lab
from capre_exercise import run_capre_exercise

summary_table = run_class_lab("output")
print(summary_table)

higher_price = run_capre_exercise(proxy_cost=0.80)
print(higher_price["summary"])
```

---

## Cohort Schema (`code/data/icu-ward-cohort.csv`)

Seed `20261128` generates 600 synthetic ICU stays sorted by `patient_id` (`ICU-0001` through `ICU-0600`): rows 1 to 480 form the training set and rows 481 to 600 form the test set. The observable ward flag selects the first six test stays with `braden_mobility <= 2`, `turning_q2h_pct <= 65`, and `lab_count_48h >= 36` (`ICU-0486`, `ICU-0507`, `ICU-0515`, `ICU-0517`, `ICU-0524`, `ICU-0525`).

| Column | Role in DAG | Description |
|--------|-------------|-------------|
| `patient_id` | Identifier | Synthetic stay ID (`ICU-0001` to `ICU-0600`) |
| `bmi` | Baseline ancestor (locked) | Body mass index in kg/m$^2$ |
| `braden_mobility` | Actionable lever | Simulated ordinal mobility score (`1` to `4`; assisted mobilization) |
| `turning_q2h_pct` | Actionable lever | Percentage of scheduled q2h turns completed (`0` to `100`) |
| `enteral_nutrition_pct` | Actionable lever | Percentage of enteral nutrition target delivered (`0` to `100`) |
| `serum_albumin` | Mediator (locked, propagated) | Simulated serum albumin in g/dL (downstream of nutrition) |
| `tissue_tolerance` | Mediator (locked, propagated) | Simulated tissue-resilience index (downstream of mobility, turning, albumin, BMI) |
| `lab_count_48h` | Surveillance sink (gated) | Total 48-hour laboratory draw count (child of unobserved severity $U$) |
| `lactate_draws_48h` | Surveillance sink (gated) | 48-hour lactate test count (child of unobserved severity $U$) |
| `hapri` | Outcome | Observed binary hospital-acquired pressure injury (`0` or `1`) |

---

## Comparing the Four Counterfactual Search Modes

- **`flat_unpriced`:** Edits any of the 8 predictors ranked by standardized $\ell_1$ distance; ignores the `3.0` effort budget and can directly alter locked physiological states (`tissue_tolerance`).
- **`flat_priced`:** Locks `bmi`, `serum_albumin`, and `tissue_tolerance` and applies workflow effort prices under budget `B = 3.0`, while leaving `lab_count_48h` and `lactate_draws_48h` open. Both R and Python select surveillance cuts in **5 of 6** flagged stays, achieving **0 of 6** oracle recourse crossings.
- **`flat_locked_priced`:** Gates out both surveillance counts via `Anc_G(hapri)` (6 ancestors), while holding unedited mediators frozen at factual values (mediator starvation).
- **`causal_priced` (`CAPRE`):** Gates non-ancestors, ranks levers via Interventional Causal Shapley, prices shared nursing setups (`0.450` mobility-team room entry), propagates interventions via Abduct-Act-Predict, and applies `SuperLearner` dispersion (`lambda_md = 0.5`) alongside Mahalanobis Kish `overlap_ess`.

---

## Workshop File Map

| Path | Purpose |
|------|---------|
| [`code/data/workshop-design.json`](code/data/workshop-design.json) | Shared `dagitty` graph, directional prices, structural parameters, ward flag, and action targets |
| [`code/data/icu-ward-cohort.csv`](code/data/icu-ward-cohort.csv) | 600-stay observed synthetic cohort (latent severity $U$ withheld) |
| [`code/data/icu-ward-oracle-truth.csv`](code/data/icu-ward-oracle-truth.csv) | Sealed unit-level oracle factual, proxy-cut, and turn-bundle counterfactual truths (open in Exercise 5) |
| [`code/r-workshop/student-worksheet.Rmd`](code/r-workshop/student-worksheet.Rmd) | R student worksheet covering Exercises 1 to 5 |
| [`code/r-workshop/class-lab.R`](code/r-workshop/class-lab.R) · [`capre-exercise.R`](code/r-workshop/capre-exercise.R) · [`design.R`](code/r-workshop/design.R) | R cohort runner, five-argument scenario sensitivity helper, and shared oracle replay |
| [`code/python-workshop/student_workshop.ipynb`](code/python-workshop/student_workshop.ipynb) | Python Jupyter student notebook covering Exercises 1 to 5 |
| [`code/python-workshop/class_lab.py`](code/python-workshop/class_lab.py) · [`capre_exercise.py`](code/python-workshop/capre_exercise.py) · [`class_design.py`](code/python-workshop/class_design.py) | Python cohort runner, scenario sensitivity helper, and paired Park-Miller generator |

## Connections

- **Previous (13a: From XAI and Goodhart Proxy Traps to CAPRE):** Lecture slides ([`../13a-capre-causal-recourse/slides/session_13a_slides.pdf`](../13a-capre-causal-recourse/slides/session_13a_slides.pdf)) and study guide ([`../13a-capre-causal-recourse/guide/session_13a_guide.pdf`](../13a-capre-causal-recourse/guide/session_13a_guide.pdf)).
- **Next (Week 14: Quasi-Experimental Designs I):** Shifts from patient-level clinical recourse to population policy cutoffs in time (Interrupted Time Series) and running variables (Regression Discontinuity).
