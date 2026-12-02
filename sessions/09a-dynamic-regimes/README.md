# Session 9a: Dynamic Treatment Regimes and Threshold Policies

**Course:** PBHLT 7115: Causal Methods in Public Health (Spring 2027)  
**Q-D-M Phase:** `Q` · `M`  
**8-Step Causal Roadmap:** Step 1 (Causal Question), Step 5 (Statistical Estimand), and Step 6 (Choose Estimator)  
**Unit of Analysis:** Adaptive clinical decision rule $d_t(H_t)$

---

## Key Message

> "Clinical care rarely commits to treat always; it adapts when a patient crosses a clinical threshold."

---

## Session Overview

Session `8a` introduced longitudinal treatment-confounder feedback ($A_1 \to L_2 \to A_2$) and showed how iterated expectations identify static and dynamic regimes. Session `9a` goes deeper into **Dynamic Treatment Regimes (`DTRs`)** and **threshold-based clinical policies**: rules of the form $d_t(H_t) \in \{0, 1\}$ that initiate, escalate, or withhold therapy when a patient's evolving biomarker or risk score crosses a prespecified threshold $\tau$ (such as starting antiretroviral therapy when CD4 falls below a cutoff, escalating vasopressors when MAP drops, or repositioning immobile ICU patients). Combining an interactive web primer in [Causal Navigator (`learn/dtr`)](https://navigator.tao-rwd.com/learn/dtr) with a self-contained R lab (`code/session_09a_dtr_policies.Rmd`), we compare **backward Q-learning** for optimal regime discovery against doubly robust policy evaluation with `ltmle`, `ltmleMSM` (treatment-switching marginal structural models), and `lmtp`.

---

## Learning Objectives

By the end of this session, you will be able to:

1. Formalize deterministic threshold-based dynamic treatment regimes $d_t(H_t) = \mathbb{I}(L_t < \tau)$ and treatment-switching regimes as causal targets in Roadmap Steps 1 and 5.
2. Implement two-stage **backward Q-learning** (dynamic programming with blip functions) in base R to identify the optimal individualized rule $d^* = (d_1^*, d_2^*)$ and explain why Q-learning separates regime discovery from doubly robust evaluation.
3. Evaluate candidate threshold grids and switching Marginal Structural Models (`ltmleMSM`) alongside `ltmle()` and `lmtp_tmle()` on synthetic longitudinal trajectories.
4. Connect dynamic threshold policies to the interactive [Causal Navigator DTR & Q-Learning Tutorial](https://navigator.tao-rwd.com/learn/dtr) and preview the 6-day ICU Repositioning Clinical Arc (`Weeks 11b–12b`).

---

## Session Materials

| Resource | Path | Description |
| :--- | :--- | :--- |
| **R Policy Lab** | [`code/session_09a_dtr_policies.Rmd`](code/session_09a_dtr_policies.Rmd) | Self-contained longitudinal DTR, backward Q-learning, `ltmleMSM`, `ltmle`, and `lmtp` lab |
| **Interactive DTR Tutorial** | [`https://navigator.tao-rwd.com/learn/dtr`](https://navigator.tao-rwd.com/learn/dtr) | Browser walkthrough of two-stage dynamic regimes, blip functions, and backward induction |

---

## Lab Structure

1. **Interactive Primer (`navigator.tao-rwd.com/learn/dtr`):** Stepping through Stage 2 and Stage 1 optimal action selection via backward induction.
2. **Base-R Longitudinal Clinical Trajectory Simulator:** Two-stage biomarker trajectory $(L_1, A_1, L_2, A_2, Y)$ where treatment benefits severe patients ($L_t < \tau^*$) and harms mild patients.
3. **Backward Q-Learning vs. Grid Policy Evaluation:** Finding $d^*$ via Stage 2 and Stage 1 Q-models, then evaluating a grid of clinical thresholds $\tau \in [-1.0, +1.0]$ with `ltmle` and `lmtp_tmle`.
4. **Treatment-Switching Marginal Structural Models (`ltmleMSM`):** Summarizing multi-period initiation timing on longitudinal CD4 trajectories (`sampleDataForLtmleMSM`).

---

## Course Navigation

- **Previous:** [Session 8b: Midpoint Synthesis: The Causal Toolkit Matchmaker](../08b-midpoint-toolkit/README.md)
- **Next:** [Session 9b: Sensitivity Analysis: Quantifying the Causal Gap (`CP4`)](../09b-sensitivity-analysis/README.md)
- **Interactive Primer:** [Causal Navigator DTR Tutorial](https://navigator.tao-rwd.com/learn/dtr)
