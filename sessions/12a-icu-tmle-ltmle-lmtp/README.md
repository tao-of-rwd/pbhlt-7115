# Session 12a: Clinical Arc II: TMLE, LTMLE, and LMTP on the Same ICU Question

**Course:** PBHLT 7115: Causal Methods in Public Health
**Week:** 12, Session a (Clinical Arc C2 of 3)
**Format:** Lab & Applied Lecture (90 minutes)
**Q-D-M Phases:** Data (`D`), Model (`M`)
**8-Step Causal Roadmap:** Steps 4, 5, 6, 8 ([Causal Navigator](https://navigator.tao-rwd.com))
**Navigator Checkpoint:** **Checkpoint 5 (`CP5`): Time-Zero Alignment and Static, Dynamic, or MTP Longitudinal Audit**
**Unit of Analysis:** 6-day ICU trajectory (point, static, dynamic, MTP & supported MTP)

## Key Message

Adjustment did real work and found no protection; the longitudinal question found none either. The record audits the process, rather than the protection.

## Session Overview

Session 12a carries the ICU HAPrI repositioning question from Step 5 into Step 6 estimation. First, point-treatment `TMLE` with `SuperLearner` on the hour-48 landmark cohort removes nearly 70% of the crude confounding excess and lands near the null. Next, we rebuild the question in its honest longitudinal lagged form across six daily ICU shifts using `LTMLE` and `LMTP`, comparing the natural course against static always-adequate turning, a Braden-responsive dynamic rule, an immobile-day modified treatment policy (MTP), and a density-ratio-supported MTP while auditing cumulative effective sample size (ESS).

## Navigator Checkpoint 5 (`CP5`)

At the end of Session 12a, log **Checkpoint 5 (`CP5`)** in [Causal Navigator](https://navigator.tao-rwd.com) (Steps 1, 3, 5, 6):
- Verify that eligibility, covariate measurement, and exposure assignment obey strict temporal ordering (preventing exit-day mechanical artifacts and exposure-window collider conditioning).
- Specify whether your study's intervention is point-treatment, static longitudinal, deterministic dynamic, or a modified treatment policy (`mtp = TRUE`), and record your cumulative positivity / Kish ESS floor before reading effect estimates.

## Learning Objectives

1. Compare landmark point-treatment `TMLE` against 6-day longitudinal `LTMLE` and `LMTP` on the same ICU simulator (`sim_icu.R`).
2. Audit cumulative density-ratio weights and per-node Kish effective sample size (ESS) across static always-turn, Braden dynamic, immobile-day MTP, and positivity-supported MTP rules.
3. Verify empirically why a main-effects `SuperLearner` library misses subgroup-specific longitudinal protection without treatment-by-modifier candidate learners (`SL.glm.trt_imm`).

## Materials

| Resource | Path |
|----------|------|
| Lecture slides (PDF) | [`slides/session_12a_slides.pdf`](slides/session_12a_slides.pdf) |
| Lecture slides source (LaTeX) | [`slides/session_12a_slides.tex`](slides/session_12a_slides.tex) |
| Instructor teaching flow | [`slides/instructor_notes.md`](slides/instructor_notes.md) |
| Student study guide & exercises (PDF) | [`guide/session_12a_guide.pdf`](guide/session_12a_guide.pdf) |
| Clinical Arc II R script (`tmle`, `ltmle`, `lmtp`) | [`code/L2_tmle_ltmle_lmtp.R`](code/L2_tmle_ltmle_lmtp.R) |
| Shared `SuperLearner` wrapper & simulator | [`../clinical-arc-shared/pbhlt_learners.R`](../clinical-arc-shared/pbhlt_learners.R) · [`../clinical-arc-shared/sim_icu.R`](../clinical-arc-shared/sim_icu.R) |

## Reproducing the Simulation & Figures

```bash
cd sessions/12a-icu-tmle-ltmle-lmtp/code
Rscript L2_tmle_ltmle_lmtp.R smoke   # Fast API and 3-SE oracle gate (< 2 min)
Rscript L2_tmle_ltmle_lmtp.R full    # Full n = 5,000 point + n = 3,000 LMTP run
```

## Connections

- **Previous (06b, 08a, 11a, 11b):** Point `TMLE`, longitudinal `LTMLE`/`LMTP`, grace-period `CCW`, and Clinical Arc I Roadmap Steps 1 to 5.
- **Next (12b: Clinical Arc III: Who Responds? CATE, VTE, Causal Forests, and TE-VIM):** Moves from population averages to treatment-effect heterogeneity, asking whether the effect varies, who carries it, and whether stays can be ranked reliably.
