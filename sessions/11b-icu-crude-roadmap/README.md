# Session 11b: Clinical Arc I: Crude Effects and the Causal Roadmap on ICU Repositioning

**Course:** PBHLT 7115: Causal Methods in Public Health
**Week:** 11, Session b (Clinical Arc C1 of 3)
**Format:** Lecture (90 minutes)
**Q-D-M Phases:** Query (`Q`), Data (`D`)
**8-Step Causal Roadmap:** Steps 1, 2, 3, 4, 5 ([Causal Navigator](https://navigator.tao-rwd.com))
**Unit of Analysis:** 6-day ICU stay-day cohort (HAPrI repositioning)

## Key Message

A crude effect is a fact about who got the care, rather than what the care did.

## Session Overview

Session 11b opens the three-session **ICU Repositioning Clinical Arc** (`11b`, `12a`, `12b`) on a canonical critical-care question: does scheduled bedside turning prevent hospital-acquired pressure injury (HAPrI)? Walking Steps 1 to 5 of the 8-step Causal Roadmap (`https://navigator.tao-rwd.com`), we separate bedside turning delivered ($T_t$) from electronic flowsheet charting ($A_t$), trace how illness severity enters the EHR twice (raising both bedside turning need and documentation density), and pair allowlisted aggregate ICU benchmarks with our calibrated 6-day longitudinal base-R simulator (`../clinical-arc-shared/sim_icu.R`).

## Learning Objectives

1. Walk Steps 1 to 5 of the 8-step Causal Roadmap on a clinical ICU pressure-injury (HAPrI) repositioning question.
2. Separate true bedside turning $T_t$ from charted turning $A_t$, and diagnose differential vs. non-differential exposure misclassification alongside latent acuity $U$.
3. Explain why measurement intensity (lab draws, prophylactic device notes) acts as a strong prognostic readout of risk while failing consistency as an interventional exposure.
4. Calibrate and run the 6-day longitudinal base-R ICU simulator (`sim_icu.R`) to verify how crude charted contrasts invert the sign of genuine subgroup protection.

## Materials

| Resource | Path |
|----------|------|
| Lecture slides (PDF) | [`slides/session_11b_slides.pdf`](slides/session_11b_slides.pdf) |
| Lecture slides source (LaTeX) | [`slides/session_11b_slides.tex`](slides/session_11b_slides.tex) |
| Instructor teaching flow | [`slides/instructor_notes.md`](slides/instructor_notes.md) |
| Student study guide & exercises (PDF) | [`guide/session_11b_guide.pdf`](guide/session_11b_guide.pdf) |
| Clinical Arc I simulation & estimators (R) | [`code/L1_crude_roadmap.R`](code/L1_crude_roadmap.R) |
| Shared 6-day ICU simulator & calibration | [`../clinical-arc-shared/sim_icu.R`](../clinical-arc-shared/sim_icu.R) · [`../clinical-arc-shared/sim_calibration.md`](../clinical-arc-shared/sim_calibration.md) |

## Reproducing the Simulation & Figures

```bash
cd sessions/11b-icu-crude-roadmap/code
Rscript L1_crude_roadmap.R smoke   # Quick API and oracle self-check (< 1 min)
Rscript L1_crude_roadmap.R full    # Full n = 5,000 calibration run
```

## Connections

- **Previous (03a & 11a):** Target Trial Emulation, time-zero alignment, and the 8-step Causal Roadmap.
- **Next (12a: Clinical Arc II: TMLE, LTMLE, and LMTP on the Same ICU Question):** Advances to Roadmap Step 6 and **Checkpoint 5 (`CP5`)**, comparing landmark point-treatment `TMLE` against 6-day `LTMLE` and `LMTP` across static, dynamic, and modified treatment policies.
