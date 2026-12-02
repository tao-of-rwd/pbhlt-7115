# Session 01a: Introduction to Causal Methods in Public Health

- **Week 1, Session 1a** | Format: Lecture + R Demonstration
- **Q-D-M Phases:** Query (`Q`), Data (`D`)
- **8-Step Causal Roadmap:** Steps 1 and 2 ([Causal Navigator](https://navigator.tao-rwd.com))
- **Unit of Analysis:** Individual patient (point exposure)

> **Key Message:** "The causes aren't in the data." (Judea Pearl)

## Overview

Observational public-health records routinely exhibit associations that reverse the direction of true clinical effects. When older or higher-risk patients preferentially receive a preventive vaccine, naive comparisons between vaccinated and unvaccinated groups mix biological protection with baseline vulnerability. This opening session introduces the two foundational languages of modern causal inference (Neyman-Rubin potential outcomes and Pearl structural causal models), walks through confounding by indication in a pneumococcal vaccination paradox, and previews how the 8-step Causal Roadmap keeps assumptions explicit.

## Learning Objectives

1. Explain why observational associations alone cannot establish causal effects.
2. Contrast the Neyman-Rubin potential-outcomes tradition and the Pearl structural causal model tradition.
3. Define potential outcomes, individual causal effects, and average treatment effects.
4. Read a directed acyclic graph (DAG) in a confounding-by-indication vaccine paradox.
5. Compare randomized trials with observational studies in public health.

## Session Materials

- **Slides (PDF):** [`slides/session_01a_slides.pdf`](slides/session_01a_slides.pdf) ([LaTeX source](slides/session_01a_slides.tex))
- **R Notebook:** [`code/session_01a_pneumonia_paradox.Rmd`](code/session_01a_pneumonia_paradox.Rmd) (Base-R structural causal model of the pneumonia vaccine paradox, historical note on `simcausal`, and Rung 1 vs. Rung 2 surveillance preview)
- **Shared Simulation Toolkit:** [`../../course/shared-sim/base_r_scm.R`](../../course/shared-sim/base_r_scm.R)
