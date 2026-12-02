# Session 05b Instructor Notes: Myocarditis Study Architecture Workshop

- **Theme:** Each question needs its own target, comparison, and assumptions.
- **Anchor:** Public-safe teaching adaptation of a 2021 clinical vaccine-safety study-planning request, paired with Le Vu et al. (2022) and Cao et al. (2025).
- **Semester Milestone:** **Checkpoint 2 (`CP2`)** on Steps 1, 3, and 5 of the 8-step Causal Roadmap (`https://navigator.tao-rwd.com`).

## Preparation Before Class

1. Emphasize that a study-planning request lists intended aims rather than completed causal findings.
2. Run `Rscript code/myocarditis_workshop.R` from `sessions/05b-myocarditis-study-design/` to verify `code/output/model_results.csv`, `code/output/results.tex`, and `code/output/validation.txt`. Every case record in this workshop is generated from an independent base-R synthetic conditional simulation (`seed = 7115`).
3. Review Cao et al. (*Science Translational Medicine*, 2025) alongside the Stanford Medicine news summary to guide students in separating preclinical mechanistic manipulations from human population incidence claims.

## 90-Minute Teaching Flow

- **0 to 10 min (Omnibus Request Decomposition):** Present the four bundled aims (case validation, short-term incidence, post-diagnosis recovery, biological mechanism) and ask students to name the unit of analysis and comparison group for each.
- **10 to 25 min (Protocol & Conditional Likelihood):** Specify a short-term safety target together. Distinguish symptom onset from diagnosis/coding date, review positive predictive value vs. sensitivity sampling, and walk through the conditional multinomial probability and four SCCS assumptions.
- **25 to 50 min (Synthetic R Pair Lab):** Have pairs predict the direction of calendar-time confounding before inspecting `code/output/model_results.csv`. Discuss why person-level conditioning cancels $\alpha_i$ while leaving calendar-wave multipliers active, and why widening a 7-day true risk window to 30 days changes and dilutes the estimand.
- **50 to 65 min (Post-Diagnosis Prognosis & Collider Bias):** Sketch $V \rightarrow M \leftarrow U \rightarrow L$ on the board. Show how restricting follow-up to myocarditis cases ($M = 1$) opens a non-causal path between vaccination ($V$) and downstream severity ($L$) via non-vaccine etiologies ($U$).
- **65 to 78 min (Mechanistic vs. Population Evidence):** Separate observational human plasma measurements from preclinical cytokine-blockade experiments in Cao et al. (2025), naming the transport assumptions required before making clinical prevention claims.
- **78 to 90 min (One-Page Study Brief & Checkpoint 2 Audit):** Have students log **Checkpoint 2 (`CP2`)** in Causal Navigator (`Steps 1, 3, and 5`), checking their own semester project's unit of analysis and case-only vs. cohort fit.

## Methodological Guardrails to Reinforce

- **Causal Relative Incidence vs. Baseline Absolute Risk:** Under its four assumptions and proper time-varying confounder control, SCCS identifies a causal relative incidence for the prespecified risk window, while omitting baseline absolute incidence rates and excess event counts per million doses.
- **Window Width Is Part of the Estimand:** When the true generating rate elevation lasts 7 days, fitting a single constant 30-day multiplier averages 7 elevated days with 23 baseline days rather than estimating the 7-day parameter.
- **Time-Varying Infections Require Temporal Care:** Concurrent viral infection can confound calendar time, yet post-vaccination infection can also lie downstream of vaccination; draw the time-indexed DAG before conditioning.
- **Event-Dependent Observation & Exposure:** Never discard deceased cases or post-event person-time ad hoc; diagnose Assumption A2 and A3 violations explicitly and match the design or SCCS extension to the observation process.

## Study-Brief Rubric Overview (10 Points)

- Clear decision context and causal vs. descriptive target specification: **2 pts**
- Explicit population, index time zero, exposure/comparator, and outcome horizon: **2 pts**
- Appropriate unit of analysis and study design fit (Roadmap Step 3): **2 pts**
- Primary identification or measurement threat and concrete design/sensitivity response: **2 pts**
- Calibrated synthesis of preclinical mechanistic evidence: **2 pts**
