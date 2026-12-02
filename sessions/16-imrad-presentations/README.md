# Session 16: Structuring Causal Studies with IMRAD and Student Presentations

**Course:** PBHLT 7115 · Causal Methods in Public Health  
**Week:** 16  
**Format:** Capstone Briefing Workshop & Student Presentations  
**Q-D-M Phases:** Query (`Q`), Data (`D`), Model (`M`)  
**8-Step Causal Roadmap:** Steps 1, 2, 3, 4, 5, 6, 7, 8 ([Causal Navigator](https://navigator.tao-rwd.com))  
**Unit of Analysis:** Student capstone causal study

---

## Key Message

> "Every credible causal analysis tells an honest story: IMRAD maps directly onto the 8-step Causal Roadmap."

---

## Session Overview

Communicating a causal study clearly is the final step of rigorous inference. This session maps the 8-step Causal Roadmap directly onto the classic scientific **IMRAD** format (**I**ntroduction: Steps 1–2; **M**ethods: Steps 3–7; **R**esults and **D**iscussion: Step 8). Using a transparent Framingham-inspired base-R structural causal model of anemia and coronary heart disease (`anemia_demo.Rmd`), students see how to present unadjusted vs. confounding-adjusted estimates alongside explicit causal-gap accounting, then adapt the starter kit (`anemia_kit.Rmd`) and 2-page LaTeX template (`writeup_template.tex`) for their capstone briefings.

---

## Learning Objectives

By the end of this session, students will be able to:

1. Map the 8-step Causal Roadmap onto Introduction (Steps 1–2), Methods (Steps 3–7), Results, and Discussion (Step 8).
2. Walk a complete synthetic anemia-to-CHD causal briefing template in base R without external archived simulation packages.
3. Present and peer-review empirical or simulation-backed causal analyses with explicit causal-gap accounting.

---

## Mapping the 8-Step Causal Roadmap to IMRAD

| IMRAD Section | Roadmap Steps | Core Questions Answered for the Audience |
|---|---|---|
| **Introduction** | Steps 1–2 (`Q`) | What is the target trial contrast, who is the population, what is time zero, and why does the decision matter? |
| **Methods** | Steps 3–7 (`D` · `M`) | Where did the data come from, what is the unit of analysis, which DAG paths create confounding or collider bias, what statistical functional $\psi(P_0)$ and estimator were chosen, did positivity/overlap hold, and how was sensitivity to the causal gap quantified? |
| **Results** | Step 8 (`Q` · `D` · `M`) | How much did adjustment shift the crude estimate, what do balance or pre-trend diagnostics show, and what unmeasured confounding strength (E-value / `sensemakr` / permutation) would alter the conclusion? |
| **Discussion** | Step 8 (`Q` · `D` · `M`) | What strength-matched substantive conclusion do the assumptions support, what threats remain inside the causal gap, and how would an alternative design triangulate the answer? |

---

## Materials

| Resource | Path | Description |
|---|---|---|
| Slides (PDF) | [`slides/session_16_slides.pdf`](slides/session_16_slides.pdf) | Metropolis Beamer briefing guide and worked anemia/CHD walkthrough |
| Slides source (LaTeX) | [`slides/session_16_slides.tex`](slides/session_16_slides.tex) | Portable LaTeX Beamer source |
| Instructor notes | [`slides/instructor_notes.md`](slides/instructor_notes.md) | Public-safe workshop flow and peer-critique prompts |
| IMRAD Write-Up Template (PDF) | [`guide/writeup_template.pdf`](guide/writeup_template.pdf) | Two-page student causal write-up template aligned with Steps 1–8 |
| IMRAD Write-Up Source (LaTeX) | [`guide/writeup_template.tex`](guide/writeup_template.tex) | Editable LaTeX template with TikZ DAG and results table |
| Worked Anemia/CHD Demo (Rmd) | [`code/anemia_demo.Rmd`](code/anemia_demo.Rmd) | Complete base-R structural causal model demo (oracle truth, Crude, Stabilized IPTW, G-comp, E-value) |
| Student Briefing Starter Kit (Rmd) | [`code/anemia_kit.Rmd`](code/anemia_kit.Rmd) | Fill-in-the-blank base-R / empirical IMRAD starter notebook |

---

## Running the Worked Demo

No archived packages are required; the simulation uses pure base-R structural equations with explicit `do()` interventions:

```r
install.packages(c("tidyverse", "sandwich", "lmtest", "knitr", "rmarkdown"))
rmarkdown::render("sessions/16-imrad-presentations/code/anemia_demo.Rmd")
```
