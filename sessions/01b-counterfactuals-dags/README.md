# Session 01b: Counterfactuals, Identifiability, and DAGs

- **Week 1, Session 1b** | Format: Lecture + R DAG Lab
- **Q-D-M Phases:** Query (`Q`), Data (`D`)
- **8-Step Causal Roadmap:** Steps 1, 2, and 4 ([Causal Navigator](https://navigator.tao-rwd.com))
- **Unit of Analysis:** Individual patient and public-health surveillance stream

> **Key Message:** Association equals causation only when consistency, positivity, and conditional exchangeability hold.

## Overview

This session formalizes counterfactual notation ($Y^a$) for individual and population causal contrasts and states the core identifiability conditions linking observable conditional expectations to hypothetical interventions: consistency (and no interference under SUTVA), positivity, and conditional exchangeability. Using Directed Acyclic Graphs (DAGs) in `dagitty` and `ggdag`, we distinguish confounding forks, causal mediators, and selection colliders, separate Ladder Rung 1 surveillance co-movement from Rung 2 interventions, and verify adjustment sets on base-R structural simulations.

## Learning Objectives

1. Express individual and population causal contrasts in potential-outcome notation.
2. State consistency, positivity, and conditional exchangeability formally.
3. Distinguish Ladder Rung 1 co-movement from Rung 2 intervention using DAGs and public-health surveillance.
4. Use `dagitty` and `ggdag` to identify minimally sufficient adjustment sets.

## Session Materials

- **Slides (PDF):** [`slides/session_01b_slides.pdf`](slides/session_01b_slides.pdf) ([LaTeX source](slides/session_01b_slides.tex))
- **Study Guide (PDF):** [`guide/session_01b_guide.pdf`](guide/session_01b_guide.pdf) ([LaTeX source](guide/session_01b_guide.tex))
- **R Notebook:** [`code/session_01b_dags.Rmd`](code/session_01b_dags.Rmd) (DAGs, minimal sufficient adjustment sets, and base-R confounding/collider simulations)
- **Homework 1 (Student Prompt):** [`homework/HW1.pdf`](homework/HW1.pdf) ([LaTeX source](homework/HW1.tex))
