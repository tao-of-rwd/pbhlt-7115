# Shared Base-R Structural Causal Model & Credence Benchmark Toolkit

This folder provides the open, CRAN-safe simulation backbone for **PBHLT 7115: Causal Methods in Public Health**. Earlier editions of the course used `simcausal`, which is archived on CRAN and requires manual archive builds on modern R installations. Every session now pairs transparent base-R structural causal models (SCMs) with semi-synthetic **Credence** cohorts (`https://github.com/andystats/causally-credible`) so students can inspect structural equations line by line while testing estimators on realistic clinical covariates with sealed ground truth.

## Contents

- [`base_r_scm.R`](base_r_scm.R): Side-effect-free base-R structural causal model generators, explicit `do()` intervention helpers, and Credence benchmark loaders/evaluators:
  - `simulate_pneumonia_paradox()`: Confounding-by-indication vaccine paradox (Session 01a).
  - `simulate_three_structures()`: Explicit structural equations for forks ($A \leftarrow L \rightarrow Y$), chains ($A \rightarrow M \rightarrow Y$), and colliders ($A \rightarrow C \leftarrow Y$) (Sessions 01b and 02a).
  - `simulate_point_scm()`: Point-treatment SCM with tunable measured confounding (`lambda`), unmeasured confounding (`rho`), nonlinear response surfaces, mediation (`inflammation`), and downstream selection colliders (Sessions 02b and 06b).
  - `intervene_scm()`: Applies Pearl's $do(A = a)$ operator by severing incoming arrows into $A$ and replaying downstream equations on the exact same individual exogenous draws.
  - `load_credence_benchmark()`: Loads analyst-visible `observed.csv` cohorts and (when `include_oracle = TRUE`) unseals `oracle_truth.csv`.
  - `evaluate_against_oracle()`: Scores point estimates and confidence intervals against ground-truth average treatment effects.
- [`generate_credence_benchmarks.py`](generate_credence_benchmarks.py): Pure-NumPy + scikit-learn implementation of the two-part Credence architecture (Parikh et al., ICML 2022):
  1. **Realism half (`CredenceTabularVAE`)**: Fits a minibatch Tabular Variational Autoencoder on clinical covariates (`age`, `female`, `copd`, `prior_pneumonia`, `prior_vax`, `comorbidity_count`, `baseline_frailty`) without seeing outcomes or treatment effects, and verifies out-of-sample fidelity via Standardized Mean Differences (SMD), two-sample Kolmogorov-Smirnov distances, and 5-fold cross-validated discriminator AUROC.
  2. **Truth half**: Applies explicit propensity ($\lambda = 1.35$), unmeasured acuity ($\rho \in \{0.00, 0.45\}$), and counterfactual outcome equations ($\tau_0 = +5.0$ points on 30-day `recovery_score`; protective log-odds $-0.78$ on 1-year `hospitalized`).
- `data/`:
  - `credence_pneumonia_observed.csv` ($n = 2{,}000$ observed rows; zero oracle columns)
  - `credence_pneumonia_oracle_truth.csv` (`y0`, `y1`, `ite`, `hosp_p0`, `hosp_p1`, `hosp_y0`, `hosp_y1`, `hosp_ite`, `ps_true`, `ps_measured`, `u`; named `oracle_truth.csv` rather than `answer_key.csv` to keep public-repository checks unambiguous)
  - `credence_pneumonia_measured_only_observed.csv` and `credence_pneumonia_measured_only_oracle_truth.csv` (companion $\rho = 0.00$ cohort on the identical 2,000 synthetic patients)
  - `credence_pneumonia_manifest.json` (seed, $\tau_0$, $\lambda$, $\rho$, overlap diagnostics, and covariate SMD/KS/AUROC fidelity metrics)

## Reproducing & Verifying

From the repository root:

```bash
python course/shared-sim/generate_credence_benchmarks.py
Rscript course/shared-sim/base_r_scm.R --check
```
