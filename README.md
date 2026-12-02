# PBHLT 7115: Causal Methods in Public Health

**Official Spring 2027 Course Companion & Open Courseware Hub**  
**Institution:** Department of Population Health Sciences, University of Utah  
**Instructor:** Andy Wilson, Ph.D., MSTAT ([The Tao of RWD](https://www.tao-rwd.com))  
**Companion Website:** <https://tao-of-rwd.github.io/pbhlt-7115/>  
**Methodological Spine:** Query · Data · Model (`Q` · `D` · `M`) & the 8-Step Causal Roadmap at [Causal Navigator](https://navigator.tao-rwd.com)  
**Open Access:** Free and public with zero login walls. Original course prose, slides, and guides carry **CC BY 4.0**; simulation, analysis, and web code carry **MIT** (see [`LICENSE`](LICENSE)).

---

## How Spring 2027 University of Utah Students & Open Learners Use This Hub

- **Enrolled University of Utah Students (`PBHLT 7115-001`, Spring 2027):** Use this companion site alongside **University of Utah Canvas** (<https://utah.instructure.com>). Canvas handles official announcements, assignment and checkpoint submissions, individualized feedback, gradebook tracking, and the take-home midterm. This hub provides interactive capabilities beyond Canvas: live browser causal primers, the filterable 8-step Roadmap and Q-D-M matrix, up-to-date Beamer slide decks and printable math study guides, reproducible R and Python workshops (`Credence`, `CAPRE`, `PopHIVE` + MCP), and direct integration with [Causal Navigator](https://navigator.tao-rwd.com).
- **Public Learners & Colleagues Everywhere:** All lecture slides, study guides, interactive primers, synthetic and open-data computing labs, and homework prompts run openly with zero account requirements; homework and exam answer keys remain offline.

---

## Course Overview

**PBHLT 7115** is a graduate course on asking causal questions of real-world public-health and clinical data and answering them honestly. Across 15 instructional weeks (29 sessions and 6 living Causal Navigator checkpoints), the curriculum moves through three stages:

1. **Identification & Roadmap (Weeks 1 to 3):** Potential outcomes, structural causal models, DAGs, d-separation, transparent base-R and [Credence](https://github.com/andystats/causally-credible) semi-synthetic laboratories, target trial protocols, and the 8-step Causal Roadmap (`CP1`).
2. **Point & Longitudinal Estimation (Weeks 4 to 12):** Propensity weighting and matching diagnostics, within-person Self-Controlled Case Series (`SCCS`) and vaccine safety study architecture (`CP2`), G-computation, AIPW and TMLE, Frisch-Waugh-Lovell to Double Machine Learning, instrumental variables (`CP3`), longitudinal G-formula (`CCW`, `LTMLE`, `LMTP`), dynamic regimes, quantitative sensitivity analysis (`CP4`), and the three-part **ICU HAPrI Repositioning Clinical Arc** (`CP5`, `grf` causal forests, `VTE`, and `RATE`).
3. **Causal Recourse & Policy Designs (Weeks 13 to 16):** Explainable AI failure modes and causal price-elastic recourse ([`CAPRE`](https://github.com/andystats/capre)) in R and Python, Interrupted Time Series (`ITS`), Regression Discontinuity (`RDD`), Difference-in-Differences and Goodman-Bacon staggered rollouts, live Yale **PopHIVE** policy streams with `fixest::sunab`, exact Fisher permutation, and Triple-Differences (`CP6`), cross-regime synthesis, and IMRAD scientific briefings.

Homework prompts, slides, study guides, interactive browser primers, and reproducible R and Python scripts are published openly in this repository; homework and exam answer keys remain offline.

---

## Key Course Links

- **Course Hub (GitHub Pages):** <https://tao-of-rwd.github.io/pbhlt-7115/>
- **8-Step Causal Navigator:** <https://navigator.tao-rwd.com>
- **Syllabus (PDF):** [`course/syllabus/Syllabus.pdf`](course/syllabus/Syllabus.pdf)
- **Living 8-Step Study Record Template:** [`course/navigator-checkpoints/causal_roadmap_study_record.pdf`](course/navigator-checkpoints/causal_roadmap_study_record.pdf) ([Markdown version](course/navigator-checkpoints/causal_roadmap_study_record.md))
- **Shared Simulation & Credence Benchmarks:** [`course/shared-sim/README.md`](course/shared-sim/README.md)
- **Canonical Curriculum Manifest:** [`course/curriculum.json`](course/curriculum.json)

---

## Week-by-Week Curriculum Map

| Week | Code | Session Title | Q·D·M | Navigator Steps | Checkpoint | Folder |
|---:|:---:|---|:---:|:---:|:---:|---|
| 1 | `1a` | Introduction to Causal Methods in Public Health | `Q` · `D` | 1, 2 | | [`sessions/01a-intro-causal-methods/`](sessions/01a-intro-causal-methods/) |
| 1 | `1b` | Counterfactuals, Identifiability, and DAGs | `Q` · `D` | 1, 2, 4 | | [`sessions/01b-counterfactuals-dags/`](sessions/01b-counterfactuals-dags/) |
| 2 | `2a` | DAGs, d-Separation, and Structural Simulation | `Q` | 2 | | [`sessions/02a-d-separation-simulation/`](sessions/02a-d-separation-simulation/) |
| 2 | `2b` | Credence Semi-Synthetic Lab and Limits of Causal Discovery | `Q` · `D` | 2, 4 | | [`sessions/02b-simulation-lab-discovery/`](sessions/02b-simulation-lab-discovery/) |
| 3 | `3a` | Start with the Target Trial, Follow the 8-Step Roadmap | `Q` · `D` · `M` | 1–8 | | [`sessions/03a-target-trial-roadmap/`](sessions/03a-target-trial-roadmap/) |
| 3 | `3b` | Causal Navigator Workshop and Peer Protocol Critique | `Q` · `D` | 1, 2, 3, 4 | `CP1` | [`sessions/03b-navigator-workshop/`](sessions/03b-navigator-workshop/) |
| 4 | `4a` | Inverse Probability Weighting with Propensity Scores | `D` · `M` | 4, 6 | | [`sessions/04a-propensity-scores-ipw/`](sessions/04a-propensity-scores-ipw/) |
| 4 | `4b` | Propensity Score Matching and Balance Diagnostics | `D` · `M` | 4, 5, 6 | | [`sessions/04b-matching-diagnostics/`](sessions/04b-matching-diagnostics/) |
| 5 | `5a` | Self-Controlled Case Series (SCCS) | `D` · `M` | 3, 4, 5, 6 | | [`sessions/05a-sccs/`](sessions/05a-sccs/) |
| 5 | `5b` | Myocarditis: From a Safety Question to a Study Architecture | `Q` · `D` · `M` | 1, 2, 3, 4, 5 | `CP2` | [`sessions/05b-myocarditis-study-design/`](sessions/05b-myocarditis-study-design/) |
| 6 | `6a` | Introduction to Parametric and Flexible G-Computation | `M` | 5, 6 | | [`sessions/06a-g-computation/`](sessions/06a-g-computation/) |
| 6 | `6b` | Doubly Robust Estimation: AIPW and Point-Treatment TMLE | `M` | 5, 6 | | [`sessions/06b-doubly-robust-tmle/`](sessions/06b-doubly-robust-tmle/) |
| 7 | `7a` | From Partialling Out (1933) to Orthogonal Machine Learning | `M` | 5, 6 | | [`sessions/07a-fwl-orthogonal-learning/`](sessions/07a-fwl-orthogonal-learning/) |
| 7 | `7b` | Instrumental Variables and Local Average Treatment Effects | `Q` · `D` · `M` | 2, 4, 5, 6 | `CP3` | [`sessions/07b-instrumental-variables/`](sessions/07b-instrumental-variables/) |
| 8 | `8a` | From One Decision to a Longitudinal Treatment Strategy | `Q` · `D` · `M` | 1, 2, 5, 6 | | [`sessions/08a-longitudinal-ltmle-lmtp/`](sessions/08a-longitudinal-ltmle-lmtp/) |
| 8 | `8b` | Midpoint Synthesis: The Causal Toolkit Matchmaker | `Q` · `D` · `M` | 1–6 | | [`sessions/08b-midpoint-toolkit/`](sessions/08b-midpoint-toolkit/) |
| 9 | `9a` | Dynamic Treatment Regimes and Threshold Policies | `Q` · `M` | 1, 5, 6 | | [`sessions/09a-dynamic-regimes/`](sessions/09a-dynamic-regimes/) |
| 9 | `9b` | Sensitivity Analysis: Quantifying the Causal Gap | `D` · `M` | 4, 7, 8 | `CP4` | [`sessions/09b-sensitivity-analysis/`](sessions/09b-sensitivity-analysis/) |
| 11 | `11a` | Target Trial Emulation, Immortal Time Bias, and CCW vs. LTMLE | `Q` · `D` · `M` | 1, 3, 4, 5, 6 | | [`sessions/11a-target-trial-ccw-ltmle/`](sessions/11a-target-trial-ccw-ltmle/) |
| 11 | `11b` | Clinical Arc I: Crude Effects and the Causal Roadmap on ICU Repositioning | `Q` · `D` | 1, 2, 3, 4, 5 | | [`sessions/11b-icu-crude-roadmap/`](sessions/11b-icu-crude-roadmap/) |
| 12 | `12a` | Clinical Arc II: TMLE, LTMLE, and LMTP on the Same ICU Question | `Q` · `D` · `M` | 1, 3, 4, 5, 6, 8 | `CP5` | [`sessions/12a-icu-tmle-ltmle-lmtp/`](sessions/12a-icu-tmle-ltmle-lmtp/) |
| 12 | `12b` | Clinical Arc III: Who Responds? CATE, VTE, Causal Forests, and TE-VIM | `M` | 5, 6, 8 | | [`sessions/12b-icu-heterogeneity-grf/`](sessions/12b-icu-heterogeneity-grf/) |
| 13 | `13a` | From XAI and Goodhart Proxy Traps to Causal Price-Elastic Recourse (CAPRE) | `Q` · `D` · `M` | 2, 4, 6, 7, 8 | | [`sessions/13a-capre-causal-recourse/`](sessions/13a-capre-causal-recourse/) |
| 13 | `13b` | CAPRE Classroom Workshop: Surveillance Proxies vs. Bedside Bundles | `Q` · `D` · `M` | 2, 4, 6, 7, 8 | | [`sessions/13b-capre-workshop/`](sessions/13b-capre-workshop/) |
| 14 | `14a` | Cutoffs in Time (ITS) vs. Cutoffs in a Running Variable (RDD) | `D` · `M` | 3, 4, 5, 6 | | [`sessions/14a-its-and-rdd/`](sessions/14a-its-and-rdd/) |
| 14 | `14b` | Difference-in-Differences, Parallel Trends, and Staggered-Adoption Traps | `D` · `M` | 3, 4, 5, 6 | | [`sessions/14b-difference-in-differences/`](sessions/14b-difference-in-differences/) |
| 15 | `15a` | Right Data, Clever Identifiability, and the Unit of Analysis (PopHIVE + MCP) | `Q` · `D` · `M` | 1–8 | `CP6` | [`sessions/15a-vaccine-laws-pophive/`](sessions/15a-vaccine-laws-pophive/) |
| 15 | `15b` | Course Synthesis: Matching Unit of Analysis, Design, and Estimator | `Q` · `D` · `M` | 1–8 | | [`sessions/15b-synthesis-and-design-studio/`](sessions/15b-synthesis-and-design-studio/) |
| 16 | `16a` | Structuring Causal Studies with IMRAD and Student Presentations | `Q` · `D` · `M` | 1–8 | | [`sessions/16-imrad-presentations/`](sessions/16-imrad-presentations/) |

*(Week 10 corresponds to the University of Utah Spring Break.)*

---

## Quick Start

### 1. Preview the Interactive Course Hub Locally

Run a local static server from the repository root and open `http://localhost:8080`:

```bash
python -m http.server 8080
```

`index.html` also embeds a synchronized JSON fallback so the hub can be opened directly from disk (`file://`) when offline.

### 2. Core R Computing Stack

All simulations use transparent base-R structural causal models paired with [Credence](https://github.com/andystats/causally-credible) semi-synthetic cohorts (zero reliance on CRAN-archived `simcausal`):

```r
install.packages(c(
  "tidyverse", "dagitty", "ggdag", "MatchIt", "WeightIt", "cobalt",
  "SuperLearner", "tmle", "ltmle", "lmtp", "DoubleML", "grf",
  "SCCS", "survival", "sensemakr", "sensitivitymw", "ivreg",
  "nlme", "rdrobust", "rddensity", "fixest", "nanoparquet",
  "sandwich", "lmtest", "knitr", "rmarkdown"
))
```

### 3. Repository Integrity & Brand Sync Verification

Run the automated unit test suite, public-privacy and manifest validator, and brand TypeScript sync check:

```bash
python -m unittest discover -s tools/tests -v
python tools/validate_public_repo.py --require-manifest
python tools/sync_brand_manifest.py --check
```

To export the TypeScript course data module for the sibling Tao of RWD brand site:

```bash
python tools/sync_brand_manifest.py --output path/to/pbhlt-7115.ts
```

---

## Licensing & Attribution

- **Pedagogical Prose, Slides, Study Guides, and Homework Prompts:** Licensed under **Creative Commons Attribution 4.0 International (CC BY 4.0)**. Attribute to *Andy Wilson, PBHLT 7115: Causal Methods in Public Health (University of Utah / The Tao of RWD)*.
- **Software, Simulation Generators, Notebooks, and Web Code:** Licensed under the **MIT License**.
- **Open Surveillance & Benchmark Data:** Harmonized CDC SchoolVaxView and respiratory surveillance streams in Sessions 1b and 15a are accessed via **PopHIVE**, Yale School of Public Health (`DOI: 10.5281/zenodo.17345935`, <https://www.pophive.org>). See [`LICENSE`](LICENSE) for full details.
