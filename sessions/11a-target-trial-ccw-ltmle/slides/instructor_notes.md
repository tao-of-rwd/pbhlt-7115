# Instructor Notes: Session 11a
## Target Trial Emulation, Immortal Time Bias, and Clone-Censor-Weight vs. LTMLE

**Theme:** Target Trial Emulation defines what to estimate; `LTMLE` subsumes `CCW` on the same longitudinal G-formula estimand with double robustness and efficiency.

### Before Class Checklist
- Review Session 8a slides (`ltmle` and `lmtp`) so reactivation stays brisk.
- Have `slides/session_11a_slides.pdf` and `viz/tte-ccw-ltmle-visualization.html` ready.
- Point students to `code/Session_11a_Example.Rmd` and `code/session_11a_ltmle_vs_ccw.Rmd` for the full reproducible R workflow on the synthetic Maringe NSCLC cohort, plus `homework/HW11.pdf` (`homework/HW11_companion.Rmd`).

### Session Flow (90 minutes)

#### Part 1: Review of LTMLE and LMTP (~10 min)
- Quick side-by-side of `ltmle` and `lmtp` packages.
- Backward iteration diagram: reactivate the iterated conditional expectation visual from Session 8a.
- Three strategy types table: static, dynamic, and modified treatment policies (MTP).
- Causal contrast and the three sequential identification conditions.
- **Teaching prompt:** Ask a student to summarize backward targeting in one sentence before advancing.

#### Part 2: Target Trial Emulation and the 8-Step Causal Roadmap (~15 min)
- Dang & Balzer (2023) reconciliation: Target Trial protocol is Step 1 of the 8-step Causal Roadmap (`https://navigator.tao-rwd.com`); Steps 2 to 8 govern the causal model, data audit, identifiability, statistical estimand, estimator, sensitivity analysis, and interpretation.
- Walk the 7 protocol elements table: Elements 1 to 6 are clinical protocol choices; Element 7 is statistical estimation.
- Concrete surgery example in Stage I to II lung cancer (6-month grace period).

#### Part 3: Immortal Time Bias (~20 min)
- Naive timeline diagram: Patient A survives 3 months to surgery; Patient B dies at month 1.5 without the opportunity for surgery.
- Immortal time bracket: guaranteed survival prior to surgery is misattributed to the surgery group, biasing the hazard ratio downward toward apparent benefit.
- Structural anatomy from Hernan et al. (2024):
  - **Panel A (Selection bias):** Conditioning on intermediate survival $Y_3 = 0$ opens $A_0 \to Y_3 \leftarrow U \to Y_{12}$.
  - **Panel B (Misclassification bias):** Reconstructing $Z^* = f(A_{0\text{-}2}, Y_{1\text{-}2})$ from future treatment and survival creates a collider and opens non-causal paths through $U$.

#### Part 4: Clone-Censor-Weight (~20 min)
- Four-stage operational diagram: Clone at $t_0$, assign one clone to each strategy, censor at protocol deviation, reweight uncensored person-time via IPCW.
- Walk Scenario A (early surgery at 3 mo), Scenario B (no surgery through 6 mo), and Scenario C (early death at 2 mo before deviation: event counts in both arms!).
- Connect IPCW directly back to IPW from Session 4a: single robustness means bias returns if the censoring hazard model is misspecified.

#### Part 5: Why LTMLE Subsumes CCW (~15 min)
- Design layer (baseline cloning + grace-period compliance) vs. estimation layer (IPCW vs. targeted longitudinal G-computation).
- Three dimensions of subsumption: double robustness ($Q$ or $g$), semiparametric efficiency, and regime generality (static, dynamic, MTP) with analytic EIF inference instead of patient-level bootstrap.

#### Part 6: Synthetic NSCLC Worked Example & Bridge to Session 11b (~10 min)
- Walk through P1186 and P1074 clone timelines and IPCW trajectories (`HR = 0.40` naive vs. `HR = 0.61` after CCW).
- Preview Session 11b (`Clinical Arc I: Crude Effects and the Causal Roadmap on ICU Repositioning`), where we take longitudinal thinking into a 6-day ICU stay-day cohort with time-varying acuity and EHR measurement gaps.

### Common Student Questions
- **"If LTMLE has stronger statistical properties, why is CCW widely published?"**
  CCW communicates grace-period compliance directly to clinical and regulatory audiences on continuous-time survival scales. Running both provides valuable estimator triangulation.
- **"Does changing the grace period change the LTMLE answer too?"**
  Yes: changing the grace window changes the causal question (Step 1 of the Roadmap), defining a different treatment strategy and a different target estimand.
