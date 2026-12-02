# Session 7b: Instrumental Variables and Local Average Treatment Effects

**Course:** PBHLT 7115: Causal Methods in Public Health (Spring 2027)  
**Q-D-M Phase:** `Q` · `D` · `M`  
**8-Step Causal Roadmap:** Step 2 (Causal Model), Step 4 (Identifiability), Step 5 (Statistical Estimand), and Step 6 (Estimator)  
**Living Study Record Milestone:** **Checkpoint 3 (`CP3`)**  
**Unit of Analysis:** Complier principal stratum (`Card 1995` & `NHEFS`)

---

## Key Message

> "When unmeasured confounders block the back door, a valid instrument identifies a local causal effect for compliers."

---

## Session Overview

Every backdoor adjustment estimator from Sessions `4a` through `7a` (`IPW`, `Matching`, `G-computation`, `AIPW`, `TMLE`, `DoubleML`) rests on conditional exchangeability ($Y^a \perp\!\!\!\perp A \mid W$). When unmeasured common causes $U$ (such as baseline clinical frailty, patient motivation, or undocumented health behavior) influence both treatment and outcome, backdoor adjustment retains a structural causal gap regardless of how flexible our machine learning learners are. **Instrumental Variable (IV)** analysis shifts identification strategies: instead of blocking $A \leftarrow U \to Y$, it exploits an external source of variation $Z$ that shifts treatment uptake $A$ while having zero direct path to $Y$ and zero association with $U$. We formalize the four IV assumptions, partition individuals into principal compliance strata to derive the **Local Average Treatment Effect (`LATE` / `CACE`)**, implement the **Wald ratio** and **Two-Stage Least Squares (`2SLS`)** with weak-instrument $F$ diagnostics, and complete **Causal Navigator Checkpoint 3 (`CP3`)**.

---

## Learning Objectives

By the end of this session, you will be able to:

1. Evaluate the four IV assumptions: **relevance** ($Z \not\perp\!\!\!\perp A$, empirically testable via first-stage $F > 10$), **exclusion restriction** (no direct $Z \to Y$ path), **instrument exchangeability** ($Z \perp\!\!\!\perp U$), and **monotonicity** ($A^{z=1} \ge A^{z=0}$, ruling out defiers).
2. Partition a target population into **compliers**, **always-takers**, **never-takers**, and **defiers**, explaining why IV identifies `LATE`/`CACE` rather than the population `ATE`.
3. Derive the **Wald estimator** $\widehat{\text{CACE}} = \text{ITT} / P(\text{compliers})$ and show why naive per-protocol comparisons lose randomization balance under non-adherence (illustrated with the 2026 *Lancet* TRICORDER trial).
4. Implement **2SLS** and weak-instrument diagnostics in R across two benchmarks: college proximity and wages (`Card, 1995`) and cigarette price and post-cessation weight change (`NHEFS`, Hernan and Robins Chapter 16).
5. Log **Checkpoint 3 (`CP3`)** in your 8-Step Living Study Record, auditing your primary point-treatment estimator and any plausible IV versus backdoor trade-offs.

---

## Living Study Record: Checkpoint 3 (`CP3`)

At the conclusion of Session `7b`, update **Steps 4, 5, and 6** of your semester study record in [Causal Navigator](https://navigator.tao-rwd.com) (or offline in [`../../course/navigator-checkpoints/causal_roadmap_study_record.md`](../../course/navigator-checkpoints/causal_roadmap_study_record.md)):

- **Backdoor Estimator Choice (Step 6):** Specify your primary point-treatment estimator (`TMLE`, `AIPW`, `DoubleML`, `G-computation`, or `IPW/Matching`), candidate `SuperLearner` library, and outcome-blind overlap diagnostics.
- **Unmeasured-Confounding & IV Audit (Steps 4 & 5):** Name the strongest unmeasured confounder $U$ threatening backdoor exchangeability in your study, and evaluate whether a credible instrument $Z$ exists (comparing `LATE` among compliers against population `ATE`).
- **Equal Credit for Retaining Backdoor Adjustment:** Most observational public-health studies lack a valid instrument satisfying the exclusion restriction; clearly explaining why no defensible instrument exists and retaining your backdoor `TMLE`/`DoubleML` target earns full credit alongside a justified IV revision.

---

## Session Materials

| Resource | Path | Description |
| :--- | :--- | :--- |
| **Slides (PDF)** | [`slides/session_07b_slides.pdf`](slides/session_07b_slides.pdf) | Single-file Metropolis Beamer deck (`slides/session_07b_slides.tex`) |
| **Study Guide (PDF)** | [`guide/session_07b_guide.pdf`](guide/session_07b_guide.pdf) | IV assumptions, principal strata, Wald/2SLS math, and `CP3` checklist (`guide/session_07b_guide.tex`) |
| **R Lab Notebook** | [`code/session_07b_iv_analysis.Rmd`](code/session_07b_iv_analysis.Rmd) | Wald & 2SLS analysis on Card (1995) and NHEFS (`code/NHEFS.xls`) |
| **Interactive Explorer** | [`viz/iv-visualization.html`](viz/iv-visualization.html) | Browser sandbox for compliance strata, Wald rescaling, weak IVs, and TRICORDER |
| **Homework 7 (PDF)** | [`homework/HW7.pdf`](homework/HW7.pdf) | Student problem set covering DML (`7a`) and Instrumental Variables (`7b`) (`homework/HW7.tex`) |

---

## Course Navigation

- **Previous:** [Session 7a: From Partialling Out (1933) to Orthogonal Machine Learning](../07a-fwl-orthogonal-learning/README.md)
- **Next:** [Session 8a: From One Decision to a Longitudinal Treatment Strategy](../08a-longitudinal-ltmle-lmtp/README.md)
- **Companion Tool:** [Causal Navigator (`CP3`)](https://navigator.tao-rwd.com)
