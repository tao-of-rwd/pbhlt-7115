# Session 02a: DAGs, d-Separation, and Structural Simulation

- **Week 2, Session 2a** | Format: Lecture + Base-R Simulation Notebook
- **Q-D-M Phases:** Query (`Q`)
- **8-Step Causal Roadmap:** Step 2 ([Causal Navigator](https://navigator.tao-rwd.com))
- **Unit of Analysis:** Simulated structural causal model

> **Key Message:** d-Separation tells us which associations are spurious; simulation lets us verify.

## Overview

Graphical d-separation rules determine whether two variables are conditionally independent under a postulated Directed Acyclic Graph without touching data. Conditioning on the middle node of a chain ($A \rightarrow M \rightarrow Y$) or fork ($A \leftarrow L \rightarrow Y$) blocks information flow, whereas conditioning on a collider ($A \rightarrow C \leftarrow Y$) or its descendant opens a non-causal pathway. This session pairs graphical d-separation with explicit base-R structural causal models (`course/shared-sim/base_r_scm.R`) so every independence claim and selection-bias trap is verified both analytically and numerically.

## Learning Objectives

1. Apply d-separation rules to forks, chains, and colliders.
2. Translate a DAG into transparent base-R structural equations with explicit `do()` interventions.
3. Verify analytically and by simulation why conditioning on a collider induces bias.

## Session Materials

- **Slides (PDF):** [`slides/session_02a_slides.pdf`](slides/session_02a_slides.pdf) ([LaTeX source](slides/session_02a_slides.tex))
- **R Notebook:** [`code/session_02a_d_separation_scm.Rmd`](code/session_02a_d_separation_scm.Rmd) (Forks, chains, colliders, descendant-of-collider traps, and M-bias in base R)
- **Shared Simulation Toolkit:** [`../../course/shared-sim/base_r_scm.R`](../../course/shared-sim/base_r_scm.R)
