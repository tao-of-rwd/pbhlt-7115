# Session 8b: Midpoint Synthesis: The Causal Toolkit Matchmaker

**Course:** PBHLT 7115: Causal Methods in Public Health (Spring 2027)  
**Q-D-M Phase:** `Q` · `D` · `M`  
**8-Step Causal Roadmap:** Steps 1 to 6 (Question, Model, Data, Identifiability, Estimand, and Estimator)  
**Unit of Analysis:** Cross-design midpoint synthesis (preparing for Take-Home Midterm & Weeks 9–16)

---

## Key Message

> "Start with the question. Draw the DAG. Check identification. Match the estimator to the structure."

---

## Session Overview

Session `8b` marks the **halfway milestone** of PBHLT 7115, synthesizing Weeks `1` through `8a` ahead of the comprehensive Take-Home Midterm. Rather than introducing new equations, this interactive studio maps how every method in the first half of the semester fits onto the **8-Step Causal Roadmap**: identification first (`Weeks 1–3`), followed by point, within-person, instrumental, and longitudinal estimation (`Weeks 4–8a`). Working in small teams, students diagnose four novel public-health vignettes, defend design and estimator choices, trace shared mathematical building blocks (`g(W)` linking IPW and TMLE; `Q(A, W)` linking G-computation and TMLE; the efficient influence function uniting AIPW, TMLE, DML, and LTMLE), and preview the second half of the course (`Weeks 9–16`: Dynamic Regimes, Sensitivity Analysis, the ICU Repositioning Clinical Arc, CAPRE Causal Price-Elastic Recourse, ITS/RDD/DiD, Yale PopHIVE + MCP, and IMRAD Briefings).

---

## Learning Objectives

By the end of this session, you will be able to:

1. Synthesize Weeks `1` to `8a` across identification (`Counterfactuals`, `DAGs`, `d-separation`, `Target Trial Emulation`, `8-Step Causal Roadmap`) and estimation (`IPW`, `Matching`, `SCCS`, `G-computation`, `AIPW`, `TMLE`, `DoubleML`, `IV/2SLS`, `LTMLE`, `LMTP`).
2. Select and defend an identification strategy, unit of analysis, statistical estimand, and estimator for novel public-health and clinical scenarios.
3. Trace shared building blocks across methods: propensity models connect IPW, matching, and TMLE; outcome regressions connect G-computation and TMLE; Neyman orthogonality and the EIF unite AIPW, TMLE, DML, and LTMLE.
4. Articulate where first-half estimators stop and why second-half tools (sensitivity bounds in `9b`, grace-period CCW vs. LTMLE in `11a`, heterogeneous effects in `12b`, individualized CAPRE recourse in `13`, and macro-policy panels in `14–15`) are needed.

---

## Session Materials

| Resource | Path | Description |
| :--- | :--- | :--- |
| **Midpoint Review Slides (PDF)** | [`slides/session_08b_slides.pdf`](slides/session_08b_slides.pdf) | Single-file Metropolis Beamer deck with Method Matchmaker vignettes (`slides/session_08b_slides.tex`) |
| **Living Study Record** | [`../../course/navigator-checkpoints/causal_roadmap_study_record.md`](../../course/navigator-checkpoints/causal_roadmap_study_record.md) | 8-Step Causal Roadmap study record (`CP1`–`CP3` completed; `CP4`–`CP6` ahead) |

---

## Studio Structure

| Part | Duration | Focus |
| :--- | :--- | :--- |
| **1. First-Half Architecture** | 15 min | Identification (`Weeks 1–3`) vs. Estimation (`Weeks 4–8a`) on the 8-Step Roadmap |
| **2. Method-by-Method Recap** | 25 min | Core assumptions, estimands (`ATE`, `ATT`, `RI`, `LATE`, `E[Y^d]`), and failure modes |
| **3. Toolkit Matchmaker Studio** | 35 min | Small-group diagnosis and plenary debate across four public-health vignettes |
| **4. Shared Engine & Second-Half Arc** | 15 min | Midterm scope (`Weeks 1–8a`) and preview of `Weeks 9–16` |

---

## Course Navigation

- **Previous:** [Session 8a: From One Decision to a Longitudinal Treatment Strategy](../08a-longitudinal-ltmle-lmtp/README.md)
- **Next:** [Session 9a: Dynamic Treatment Regimes and Threshold Policies](../09a-dynamic-regimes/README.md)
- **Companion Tool:** [Causal Navigator](https://navigator.tao-rwd.com)
