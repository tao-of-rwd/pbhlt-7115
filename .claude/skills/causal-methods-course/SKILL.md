---
name: causal-methods-course
description: Canonical v2.0 authoring, revision, and public-release playbook for PBHLT 7115 Causal Methods in Public Health. Use whenever building or updating session slides, study guides, R/Python labs, Credence/base-R simulations, CAPRE recourse workshops, PopHIVE policy modules, interactive HTML visualizations, or Causal Navigator checkpoints.
---

# PBHLT 7115 Course Development Playbook (v2.0)

## Autonomy Directive

Work autonomously. Make decisions, execute, and keep moving. Only check in with Andy when:
- A decision would be difficult or expensive to reverse
- Information cannot be resolved from the repository, `course/curriculum.json`, or this skill
- Genuine strategic ambiguity remains

## Course Context & Living Architecture

- **Course:** PBHLT 7115: Causal Methods in Public Health (University of Utah, Instructor: Andy Wilson)
- **Living Repository:** `tao-of-rwd/pbhlt-7115` (student- and public-facing open courseware)
- **Private Vault (External):** Exam keys, homework answer keys, student submissions, enrollment codes, DUA datasets, and copyrighted commercial PDFs remain strictly outside Git in the instructor's private Box archive. Never copy keys, grades, local paths, or restricted datasets into this repository. Always run `python tools/validate_public_repo.py --require-manifest` before committing.

## Canonical Session Layout

Every session lives in `sessions/{code}-{slug}/` (e.g., `sessions/01a-intro/`, `sessions/13a-capre/`, `sessions/15a-pophive-policy/`) and maps to `course/curriculum.json`:

```text
sessions/{code}-{slug}/
├── README.md                     # Overview, Key Message, Q-D-M + Navigator steps, objectives, links
├── slides/                       # Single-file Metropolis Beamer (.tex + .pdf) and optional Quarto (.qmd + .html)
│   ├── session_{code}_slides.tex
│   ├── session_{code}_slides.pdf
│   ├── instructor_notes.md       # Public-safe teaching flow, timing, and discussion prompts (no exam/HW keys)
│   └── images/
├── guide/                        # Student reference sheet (article class .tex + .pdf)
│   ├── session_{code}_guide.tex
│   └── session_{code}_guide.pdf
├── code/                         # Reproducible open-data or synthetic R/Python scripts & notebooks
├── viz/                          # Standalone interactive HTML visualization(s)
└── homework/                     # Student-facing homework prompt (.tex + .pdf) when assigned (NO answer keys)
```

## Methodological & Visual Backbone (Tao of RWD + Causal Navigator)

### 1. The 8-Step Causal Roadmap (`https://navigator.tao-rwd.com`)
Always use the **8-step Causal Navigator numbering** across all slides, study guides, and labs:
1. **Define Causal Question** (`Q` `#950606`): Population, treatment strategies, comparator, outcome, follow-up, time zero, summary contrast (Target Trial protocol + ICH E9(R1)).
2. **Specify Causal Model** (`Q` `#950606`): `dagitty` DAG, measured confounders $W$, unmeasured $U$, mediators, colliders, recording sinks, censoring mechanism.
3. **Consider Observed Data** (`D` `#0891b2`): Data provenance, unit of analysis (i.i.d. patient, case-only, longitudinal stay-day, or jurisdiction panel), sample size, exposure/outcome validation, time-zero alignment.
4. **Assess Identifiability** (`D` `#0891b2`): Exchangeability, positivity/overlap, consistency, no interference (SUTVA), explicit identifiability verdict, and causal gap.
5. **Define Statistical Estimand** (`M` `#008f5d`): Computable functional $\psi(P_0)$ of the observed data distribution and censoring handling.
6. **Choose Estimator** (`M` `#008f5d`): Statistical model, doubly robust / semiparametric estimators (`TMLE`, `AIPW`, `DML`, `LTMLE`, `LMTP`, `CAPRE`, `sunab`), `SuperLearner` nuisance library, outcome-blind simulation checks.
7. **Sensitivity Analysis** (`M` `#008f5d`): E-value / G-value, `sensemakr`, Rosenbaum $\Gamma$, `CAPRE` learner dispersion $\sigma_{\mathrm{MD}}$ & Mahalanobis `overlap_ess`, negative-control outcomes / Triple-Difference, placebo-in-space permutation.
8. **Results, Recourse & Design Comparison** (`Q`·`D`·`M`): Unadjusted vs. adjusted comparison, strength-matched interpretation, actionable recourse, and comparison to alternative feasible designs.

### 2. Editorial Visual Tokens (`brand-tokens.md` + Quiet Editorial Primer)
- **Surfaces:** Paper `#fbf7ef` / `#ffffff`, warm bone `#f4ede0`, crisp `1px` hairlines `#d6cdba` / `#e6dfcf`.
- **Ink & Accent:** Ink `#1a1814`, secondary `#3a342c`, muted `#6b6258`, primary accent orange `#e07020` (hover `#c96018`), tool navy `#0a1628`.
- **Q-D-M Phase Badges:** Query `#950606`, Data `#0891b2`, Model `#008f5d`.
- **Typography:** `Newsreader` serif headlines/prose + `Inter` sans UI/tables + monospace session codes.
- **Anti-Patterns:** Never use background gradient orbs, generic 3-column SaaS feature-icon grids, pill-badge trust strips, or scroll-triggered fade-ups. Prefer `<details>` progressive disclosure and hairlines.

## Simulation & Computing Conventions (Open Reproducibility)

1. **Base-R Structural Equations + `Credence` (`causally-credible`) Instead of `simcausal`:**
   - `simcausal` is archived on CRAN and must not block student or public R environments.
   - Write transparent base-R / `tibble` structural causal model generators (`sim_*()` + explicit `intervene()` / oracle truth helpers, following `sim_icu.R` and `myocarditis_workshop.R`).
   - Pair explicit SCMs with **Credence** (`https://github.com/andystats/causally-credible`) semi-synthetic benchmarks (`observed.csv` for estimation + separate `oracle_truth.csv` + `manifest.json`) so students experience realistic covariate distributions with sealed ground-truth potential outcomes.
2. **Post-Midterm Clinical Thread (Weeks 11–13):**
   - Weeks 11b–12b run the three-part **ICU HAPrI Repositioning Clinical Arc** (`C1` Crude Effects & Roadmap; `C2` `TMLE`, `LTMLE`, and `LMTP` across static, dynamic, MTP, and density-ratio-supported regimes; `C3` CATE, VTE, `grf` causal forests, RATE, and TE-VIM), setting up **Week 13 (`CAPRE` v0.3.0: Causal Price-Elastic Recourse, `https://github.com/andystats/capre`)** on the ICU HAPrI recourse problem in both R and Python.
3. **Macro-Policy & Reproducible AI-MCP (Session 15a / `14c`):**
   - Demonstrates why state-level policy shocks ($N \approx 50$ states, interference, $G_1 = 4$) call for staggered panel designs (`fixest::sunab`), exact Fisher permutation, and within-child Triple-Differences on live zero-key **Yale PopHIVE** Parquet streams (`DOI: 10.5281/zenodo.17345935`) paired with PopHIVE + Causal Navigator MCP guardrails.
4. **Survival Package >= 3.8 Compatibility:**
   - Always use `survSplit(Surv(fup, event) ~ ., data = d, cut = times, start = "Tstart", end = "fup")`.

## Slide Conventions (Single-File Metropolis Beamer)

- **One `.tex` file per session** (`session_{code}_slides.tex`): serves both projection and student study.
- **Zero overlay commands:** Do not use `\pause`, `\onslide`, `\only`, `\uncover`, or `<+->`. Pace ideas by giving each concept its own uncluttered frame ("break it up, not build it up", ~22–32 frames).
- **Minimalist transition frames:** Use `[plain]` centered frames with one bold question/insight and a muted gray subtitle between major parts.
- **No slide numbers or activity timers on slides:** Include `\setbeamertemplate{footline}{}`.
- **Logo Portability:** Always wrap institutional branding in `\IfFileExists{images/U_Logo.png}{\includegraphics[width=1.8cm]{images/U_Logo.png}}{}` so external forks compile cleanly without proprietary assets.
- **Overflow Check:** Run `pdflatex -interaction=nonstopmode` twice, inspect for `Overfull \vbox` (>15pt) or `Overfull \hbox`, and remove auxiliary files.

## Writing & Prose Rules (Mandatory)

- **Zero em-dashes** in prose, slides, guides, or UI copy: use colons, semicolons, parentheses, commas, or separate sentences. (En-dashes in numeric ranges like `Steps 1–4` or `2009–2025` are fine.)
- **Zero negation formulas** ("Not X, but Y", "not only... but") and **zero staccato triple-beat fragment lists**. State what things are directly.
- **Zero AI-tell vocabulary:** Ban *delve, tapestry, landscape, underscore, showcase, pivotal, crucial, vibrant, seamless, compelling, testament to, plays a vital role, boasts, grounded, anchored, tethered, rooted*.
- **Attributions & Numbers:** Never fabricate quotes. Clearly distinguish simulated oracle/estimated numbers from empirical real-data numbers on every slide and table.

## Multi-Agent Delegation Pattern

- **Codex CLI (`codex exec`):** Mechanical LaTeX refactoring, compilation & overfull-box sweeps, base-R DGP calibration, numeric verification, and `codex-review`.
- **Claude Code (`claude -p`):** Narrative study guides, interactive HTML visualization authoring/restyling, and curriculum-consistency audits.
- **Finalization Gate:** Run `python -m unittest discover -s tools/tests -v` and `python tools/validate_public_repo.py --require-manifest` after every batch of edits.
