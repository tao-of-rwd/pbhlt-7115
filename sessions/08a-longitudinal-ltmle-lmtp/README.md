# Session 8a: From One Decision to a Longitudinal Treatment Strategy

**Course:** PBHLT 7115: Causal Methods in Public Health (Spring 2027)  
**Q-D-M Phase:** `Q` · `D` · `M`  
**8-Step Causal Roadmap:** Step 1 (Causal Question), Step 2 (Causal Model), Step 5 (Statistical Estimand), and Step 6 (Choose Estimator)  
**Unit of Analysis:** Longitudinal patient trajectory $(L_1, A_1, L_2, A_2, Y)$

---

## Key Message

> "When treatment unfolds over time with treatment-confounder feedback, iterate conditioning backwards through the timeline."

---

## Session Overview

Sessions `4a` through `7b` studied single-timepoint exposures. Yet real clinical and public-health interventions unfold across time: antiretroviral regimens, ICU bedside turning (`Weeks 11–12`), insulin titration, and multi-visit behavioral programs. When prior treatment alters intermediate clinical state ($A_1 \to L_2$) and that updated clinical state guides subsequent treatment ($L_2 \to A_2$) while predicting the final outcome ($L_2 \to Y$), $L_2$ acts simultaneously as a **confounder** for $A_2 \to Y$ and a **mediator** of $A_1 \to Y$. Standard regression induces bias whether $L_2$ is included or omitted. This session introduces Robins's **longitudinal G-formula** as iterated conditional expectations, extends Session `6b`'s targeting step backward through time via **Longitudinal TMLE (`ltmle`)**, and introduces **Longitudinal Modified Treatment Policies (`lmtp`)** for static, dynamic, and natural-value-shifted interventions.

---

## Learning Objectives

By the end of this session, you will be able to:

1. Show on a two-period DAG $(L_1, A_1, L_2, A_2, Y)$ why standard single-regression adjustment and baseline-only IPW fail under treatment-confounder feedback ($A_1 \to L_2 \to A_2$).
2. Write the longitudinal G-formula recursively as iterated conditional expectations ($\bar{Q}_t = E[\bar{Q}_{t+1} \mid \bar{L}_t, \bar{A}_t]$) and state sequential exchangeability, consistency, and cumulative positivity.
3. Distinguish **static regimes** ($\bar{a} = (1, 1)$), **deterministic dynamic rules** ($d_t(\bar{L}_t)$), and **modified treatment policies (`MTP`)** ($f_t(A_t^{\text{nat}}, \bar{L}_t)$) that preserve positivity by shifting observed doses.
4. Implement sequential backward targeting with `ltmle::ltmle()` and `lmtp::lmtp_tmle()` in R and verify recovery against Monte Carlo oracle truth.

---

## Session Materials

| Resource | Path | Description |
| :--- | :--- | :--- |
| **Slides (PDF)** | [`slides/session_08a_slides.pdf`](slides/session_08a_slides.pdf) | Single-file Metropolis Beamer deck (`slides/session_08a_slides.tex`) |
| **Study Guide (PDF)** | [`guide/session_08a_guide.pdf`](guide/session_08a_guide.pdf) | Iterated G-formula, LTMLE algorithm, cumulative clever covariates, and `ltmle` vs. `lmtp` (`guide/session_08a_guide.tex`) |
| **R Longitudinal Lab** | [`code/session_08a_ltmle_demo.Rmd`](code/session_08a_ltmle_demo.Rmd) | Static, dynamic, and MTP estimation in R with `ltmle` and `lmtp` |
| **Ordinal Exposure Supplement** | [`code/session_08a_ordinal_tmle.Rmd`](code/session_08a_ordinal_tmle.Rmd) | Self-contained multi-level point-treatment `tmle` supplement (serum iron quintiles) |

---

## Session Outline

1. **Why Time Changes Identification:** Unfolding apparent feedback loops into forward causal arrows ($L_1 \to A_1 \to L_2 \to A_2 \to Y$) and diagnosing the mediator-confounder dilemma.
2. **Iterated G-Formula & Backward LTMLE:** Repeating Session `6b`'s clever-covariate logistic fluctuation from $t = K$ down to $t = 1$ using cumulative inverse-propensity products.
3. **Policy Taxonomy & `lmtp`:** Moving beyond static "always treat" contrasts to threshold dynamic rules and positivity-preserving modified treatment policies.
4. **Preview of Post-Break Longitudinal Threads:** Dynamic treatment regimes (`9a`), Clone-Censor-Weight vs. `LTMLE` (`11a`), and the 6-day ICU Repositioning Clinical Arc (`11b–12b`).

---

## Course Navigation

- **Previous:** [Session 7b: Instrumental Variables and Local Average Treatment Effects (`CP3`)](../07b-instrumental-variables/README.md)
- **Next:** [Session 8b: Midpoint Synthesis: The Causal Toolkit Matchmaker](../08b-midpoint-toolkit/README.md)
- **Companion Tool:** [Causal Navigator](https://navigator.tao-rwd.com)
