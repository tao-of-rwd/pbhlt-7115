# Session 03b: Causal Navigator Workshop and Peer Protocol Critique

- **Week 3, Session 3b** | Format: Interactive Workshop
- **Q-D-M Phases:** Query (`Q`), Data (`D`)
- **8-Step Causal Roadmap:** Steps 1, 2, 3, and 4 ([Causal Navigator](https://navigator.tao-rwd.com))
- **Semester Milestone:** **Checkpoint 1 (`CP1`): Target Trial Protocol, DAG, and Initial Identifiability Verdict**
- **Unit of Analysis:** Student living study record

> **Key Message:** The Roadmap keeps us honest, and sharing our work makes the assumptions visible.

## Overview

In this hands-on workshop, we put the 8-step Causal Roadmap into practice inside [Causal Navigator](https://navigator.tao-rwd.com) (using the zero-login manual route). First, we audit a complete synthetic pneumococcal vaccination case study ($N = 5{,}000$), locking Steps 1 through 7 outcome-blind before revealing how covariate-adjusted estimation reverses the $+0.76$ percentage-point crude association. Second, each student initializes their semester-long living study record and completes **Checkpoint 1 (`CP1`: Steps 1 to 4)**, followed by structured peer protocol and DAG critique.

## Learning Objectives

1. Initialize a semester-long study record in [Causal Navigator](https://navigator.tao-rwd.com) (or the standalone Markdown Roadmap template).
2. Complete Steps 1 to 4 (`CP1`): Target Trial protocol, `dagitty` graph, observed data audit, and identifiability verdict.
3. Critique peer DAGs for collider conditioning, time-zero misalignment, and positivity threats.

## Checkpoint 1 (`CP1`) Deliverables

Verify that Steps 1 to 4 of your study record clearly document:

- **Step 1 (`Q`):** Target population, baseline intervention, comparator, aligned time zero ($t_0$), follow-up horizon, outcome, and counterfactual contrast $\psi^*$.
- **Step 2 (`Q`):** Attached `dagitty` specification distinguishing measured confounders $W$, plausible unmeasured confounders $U$, mediators, colliders, and censoring nodes.
- **Step 3 (`D`):** Data source provenance, unit of analysis (e.g., i.i.d. patient, case-only timeline, longitudinal stay-day, or jurisdiction panel), and exposure/outcome validation.
- **Step 4 (`D`):** Point-by-point evaluation of conditional exchangeability, positivity, consistency, and no interference, culminating in an honest identifiability verdict and named primary causal gap threat.

## Session Materials

- **Live Workshop Slides (PDF):** [`slides/session_03b_slides.pdf`](slides/session_03b_slides.pdf) ([LaTeX source](slides/session_03b_slides.tex))
- **Pneumonia Navigator Student Guide & CP1 Workbook (PDF):** [`guide/session_03b_guide.pdf`](guide/session_03b_guide.pdf) ([LaTeX source](guide/session_03b_guide.tex))
- **8-Step Living Study Record Template:** [`../../course/navigator-checkpoints/causal_roadmap_study_record.md`](../../course/navigator-checkpoints/causal_roadmap_study_record.md)
- **Web Workspace:** [Causal Navigator (`https://navigator.tao-rwd.com`)](https://navigator.tao-rwd.com)
