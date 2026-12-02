# Session 9b: Sensitivity Analysis: Quantifying the Causal Gap

**Course:** PBHLT 7115: Causal Methods in Public Health (Spring 2027)  
**Q-D-M Phase:** `D` · `M`  
**8-Step Causal Roadmap:** Step 4 (Assess Identifiability), Step 7 (Sensitivity Analysis), and Step 8 (Results & Interpretation)  
**Living Study Record Milestone:** **Checkpoint 4 (`CP4`)**  
**Unit of Analysis:** Identification error ($\psi^{\text{stat}} - \psi^{\text{causal}}$) vs. statistical error ($\hat{\psi} - \psi^{\text{stat}}$)

---

## Key Message

> "Excellent estimation is distinct from credible causal interpretation."

---

## Session Overview

Sessions `4a` through `9a` built an increasingly sophisticated statistical estimation toolkit (`IPW`, `Matching`, `G-computation`, `AIPW`, `TMLE`, `DoubleML`, `LTMLE`, `LMTP`). Yet every estimator operates solely on the observed data distribution $P_0$: as sample size grows, standard errors shrink around the **statistical estimand** $\psi^{\text{stat}}$, leaving any **identification error (the causal gap $\delta = \psi^{\text{stat}} - \psi^{\text{causal}}$)** completely untouched. Starting from a transparent 6-patient potential-outcomes table, this session traces the history of quantitative sensitivity analysis from Fisher and Cornfield (1959) through **Rosenbaum's $\Gamma$** (`sensitivitymw`), **VanderWeele and Ding's E-value**, **Cinelli and Hazlett's omitted-variable partial-$R^2$ bounds** (`sensemakr`), and **Diaz and van der Laan's nonparametric causal-gap / G-value bounds**. Students then log **Checkpoint 4 (`CP4`)** in their 8-Step Living Study Record.

---

## Learning Objectives

By the end of this session, you will be able to:

1. Decompose total estimation error into finite-sample statistical error ($\hat{\psi} - \psi^{\text{stat}}$) and structural identification error ($\psi^{\text{stat}} - \psi^{\text{causal}}$, the causal gap).
2. Walk through a 6-patient potential-outcomes example where G-computation, IPW, and TMLE achieve zero statistical error ($\hat{\psi} = \psi^{\text{stat}} = 5.0$) while missing the true causal estimand ($\psi^{\text{causal}} = 3.0$) due to an unrecorded confounder $U$.
3. Apply and interpret **Rosenbaum's $\Gamma$** (`sensitivitymw` on matched welders data), **VanderWeele's E-value** (for both the point estimate and the confidence limit closest to the null), and **Cinelli and Hazlett's robustness value $RV_q$ and covariate benchmarking** (`sensemakr` on Darfur survey data).
4. Verify by large-sample simulation how nonparametric sensitivity bounds bracket $\psi^{\text{causal}}$ when $G$-computation, IPW, and doubly robust estimators all converge to $\psi^{\text{stat}}$.
5. Prespecify a primary quantitative sensitivity plan in **Checkpoint 4 (`CP4`)** of your Living Study Record.

---

## Living Study Record: Checkpoint 4 (`CP4`)

At the end of Session `9b`, update **Steps 4 and 7** of your semester study record in [Causal Navigator](https://navigator.tao-rwd.com) (or offline in [`../../course/navigator-checkpoints/causal_roadmap_study_record.md`](../../course/navigator-checkpoints/causal_roadmap_study_record.md)):

- **Named Primary Causal Gap Threat (Step 4):** Pinpoint the single most plausible identification threat on your DAG (such as a named unmeasured clinical confounder $U$, differential outcome surveillance, or informative censoring).
- **Prespecified Quantitative Sensitivity Tool & Threshold (Step 7):** Commit before final outcome modeling to a concrete sensitivity metric (`E-value` for point + CI bound, `sensemakr` partial-$R^2$ benchmarked against your strongest measured confounder, `Rosenbaum Gamma`, negative-control outcome, or nonparametric causal-gap shift) and state the exact numerical threshold that would alter your substantive conclusion.

---

## Session Materials

| Resource | Path | Description |
| :--- | :--- | :--- |
| **Slides (PDF)** | [`slides/session_09b_slides.pdf`](slides/session_09b_slides.pdf) | Single-file Metropolis Beamer deck (`slides/session_09b_slides.tex`) |
| **R Sensitivity Lab** | [`code/session_09b_sensitivity.Rmd`](code/session_09b_sensitivity.Rmd) | `sensitivitymw`, `sensemakr` contours, E-values, and causal-gap bounds simulation |
| **Interactive Explorer** | [`viz/sensitivity_interactive.html`](viz/sensitivity_interactive.html) | Browser dashboard for the 6-patient decomposition, E-value/partial-$R^2$ contours, and causal gap |
| **Homework 9 (PDF)** | [`homework/HW9.pdf`](homework/HW9.pdf) | Student problem set on quantifying the causal gap & `CP4` (`homework/HW9.tex`) |

---

## Key Readings

- Cornfield J, Haenszel W, Hammond EC, et al. (1959). Smoking and lung cancer: recent evidence and a discussion of some questions. *Journal of the National Cancer Institute*, 22(1), 173–203.
- Rosenbaum PR (2002). *Observational Studies* (2nd ed.). Springer.
- Diaz I, van der Laan MJ (2013). Sensitivity analysis for causal inference under unmeasured confounding and measurement error problems. *International Journal of Biostatistics*, 9(2), 149–160.
- VanderWeele TJ, Ding P (2017). Sensitivity analysis in observational research: introducing the E-value. *Annals of Internal Medicine*, 167(4), 268–274.
- Cinelli C, Hazlett C (2020). Making sense of sensitivity: extending omitted variable bias. *Journal of the Royal Statistical Society: Series B*, 82(1), 39–67.

---

## Course Navigation

- **Previous:** [Session 9a: Dynamic Treatment Regimes and Threshold Policies](../09a-dynamic-regimes/README.md)
- **Next (Post-Spring Break):** [Session 11a: Target Trial Emulation, Immortal Time Bias, and Clone-Censor-Weight vs. LTMLE](../11a-target-trial-ccw-ltmle/README.md)
- **Companion Tool:** [Causal Navigator (`CP4`)](https://navigator.tao-rwd.com)
