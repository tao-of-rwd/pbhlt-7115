# Session 11a: Target Trial Emulation, Immortal Time Bias, and Clone-Censor-Weight vs. LTMLE

**Course:** PBHLT 7115: Causal Methods in Public Health
**Week:** 11, Session a
**Format:** Lecture (90 minutes)
**Q-D-M Phases:** Query (`Q`), Data (`D`), Model (`M`)
**8-Step Causal Roadmap:** Steps 1, 3, 4, 5, 6 ([Causal Navigator](https://navigator.tao-rwd.com))
**Unit of Analysis:** Grace-period survival cohort (synthetic NSCLC)

## Key Message

Target Trial Emulation specifies what to estimate; LTMLE subsumes Clone-Censor-Weighting with double robustness and efficiency.

## Session Overview

This session connects the longitudinal `LTMLE` and `LMTP` framework from Session 8a to Target Trial Emulation (TTE) and Clone-Censor-Weighting (CCW). Students diagnose how post-baseline treatment initiation windows induce immortal time bias through selection and exposure misclassification, trace how CCW emulates baseline randomization via cloning, artificial censoring, and IPCW, and see why `LTMLE` targets the identical G-formula estimand while adding double robustness, semiparametric efficiency, and closed-form influence-curve inference.

## Learning Objectives

1. Align eligibility, treatment assignment, and start of follow-up at time zero to prevent immortal time bias.
2. Distinguish Hernan et al. (2024) Panel A selection bias from Panel B reconstructed-strategy collider misclassification.
3. Implement the Clone-Censor-Weight (CCW) recipe with IPCW for grace-period treatment initiation on synthetic NSCLC data.
4. Demonstrate why `LTMLE` targets the identical longitudinal G-formula estimand as CCW while adding double robustness and semiparametric efficiency.

## Session Structure

| Part | Topic |
|------|-------|
| 1 | Review of longitudinal G-formula, `ltmle`, and `lmtp` (Session 8a) |
| 2 | Target Trial Emulation protocol and the 8-step Causal Roadmap |
| 3 | Structural anatomy of immortal time bias (Selection vs. Misclassification) |
| 4 | Clone-Censor-Weight (CCW): clone, censor on deviation, reweight with IPCW |
| 5 | Why `LTMLE` subsumes CCW: double robustness, efficiency, and regime flexibility |
| 6 | Worked example on synthetic NSCLC surgery data (`maringe_lung.rds` / `synth_Meringe.csv`) |

## Materials

| Resource | Path |
|----------|------|
| Lecture slides (PDF) | [`slides/session_11a_slides.pdf`](slides/session_11a_slides.pdf) |
| Lecture slides source (LaTeX) | [`slides/session_11a_slides.tex`](slides/session_11a_slides.tex) |
| Instructor teaching flow | [`slides/instructor_notes.md`](slides/instructor_notes.md) |
| Student study guide (PDF) | [`guide/session_11a_guide.pdf`](guide/session_11a_guide.pdf) |
| CCW vs. LTMLE worked example (Rmd) | [`code/session_11a_ltmle_vs_ccw.Rmd`](code/session_11a_ltmle_vs_ccw.Rmd) |
| Naive vs. CCW walkthrough (Rmd) | [`code/Session_11a_Example.Rmd`](code/Session_11a_Example.Rmd) |
| Interactive Immortal Time, CCW & LTMLE Explorer | [`viz/tte-ccw-ltmle-visualization.html`](viz/tte-ccw-ltmle-visualization.html) |
| Interactive CCW Step-by-Step Tutorial | [`viz/ccw-tutorial.html`](viz/ccw-tutorial.html) |
| Homework 11 prompt (PDF) | [`homework/HW11.pdf`](homework/HW11.pdf) |
| Homework 11 starter companion (Rmd) | [`homework/HW11_companion.Rmd`](homework/HW11_companion.Rmd) |

## Connections

- **Previous (08a):** Longitudinal treatment strategies, time-varying confounding, backward iteration, `ltmle`, and `lmtp`.
- **Previous (09a & 09b):** Dynamic threshold policies and quantitative sensitivity analysis for the causal gap.
- **Previous (04a & 06b):** Inverse probability weighting (reappearing as IPCW) and point-treatment TMLE double robustness.
- **Next (11b: Clinical Arc I: Crude Effects and the Causal Roadmap on ICU Repositioning):** Launches our three-session ICU pressure-injury clinical arc, walking Steps 1 to 5 of the 8-step Causal Roadmap (`https://navigator.tao-rwd.com`) and separating bedside care from electronic charting.
