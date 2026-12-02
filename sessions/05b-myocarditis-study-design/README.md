# Session 05b: Myocarditis: From a Safety Question to a Study Architecture

- **Week 5, Session 5b** | Format: Case-Architecture Workshop
- **Q-D-M Phases:** Query (`Q`), Data (`D`), Model (`M`)
- **8-Step Causal Roadmap:** Steps 1, 2, 3, 4, and 5 ([Causal Navigator](https://navigator.tao-rwd.com))
- **Semester Milestone:** **Checkpoint 2 (`CP2`): Unit of Analysis, Case-Only vs. Cohort Fit, and Estimand Check**
- **Unit of Analysis:** Case validation vs. cohort vs. SCCS vs. preclinical mechanism

> **Key Message:** Each question needs its own target, comparison, and assumptions.

## Overview

When an acute safety signal emerges after a public-health intervention, stakeholders routinely bundle four distinct questions into a single request: *How do we find and validate cases? Does vaccination raise short-term incidence? How do diagnosed patients recover long term? What biological pathway drives tissue injury?* Drawing on a 2021 study-planning scenario alongside recent epidemiology (Le Vu et al., 2022) and translational immunology (Cao et al., 2025), this workshop decomposes an omnibus request into separate study architectures, runs a 100% synthetic conditional Poisson laboratory (`code/myocarditis_workshop.R`, $N = 2{,}000$ synthetic cases) showing calendar-time confounding and risk-window dilution, diagnoses collider bias when restricting post-diagnosis prognosis comparisons to cases ($V \rightarrow M \leftarrow U \rightarrow L$), and records **Checkpoint 2 (`CP2`)**.

## Learning Objectives

1. Decompose an omnibus clinical safety request into distinct measurement, incidence, relative-incidence, prognosis, and mechanistic questions.
2. Show how calendar-time trends and mis-sized risk windows bias naive SCCS estimates on synthetic myocarditis data.
3. Identify collider/selection bias when comparing post-myocarditis outcomes restricted to diagnosed cases.
4. Contrast bench mechanistic findings with population-level causal risk estimation.

## Checkpoint 2 (`CP2`) Deliverables

Update your semester living study record in [Causal Navigator](https://navigator.tao-rwd.com) (`Steps 1, 3, and 5`):

- **Step 1 (`Q`):** Confirm that your causal contrast matches a single, well-defined scientific question (separating measurement validation, incidence, and post-event prognosis).
- **Step 3 (`D`):** Audit your **unit of analysis** and state why a between-person cohort, within-person case-only design (SCCS), longitudinal trajectory, or jurisdiction panel fits your exposure and data structure.
- **Step 5 (`M`):** Write down the exact observed-data statistical estimand $\psi(P_0)$ (for example, standardized risk difference vs. conditional Poisson relative incidence) and note what baseline denominator information it retains or omits.

## Session Materials

- **Slides (PDF):** [`slides/session_05b_slides.pdf`](slides/session_05b_slides.pdf) ([LaTeX source](slides/session_05b_slides.tex), [`slides/instructor_notes.md`](slides/instructor_notes.md))
- **Study Guide (PDF):** [`guide/session_05b_guide.pdf`](guide/session_05b_guide.pdf) ([LaTeX source](guide/session_05b_guide.tex))
- **Synthetic R Workshop:** [`code/myocarditis_workshop.R`](code/myocarditis_workshop.R) (Base-R conditional Poisson simulation and `code/output/` results)
- **Homework 5b (Student Prompt):** [`homework/HW_myocarditis.pdf`](homework/HW_myocarditis.pdf) ([LaTeX source](homework/HW_myocarditis.tex))
