# Instructor Notes: Session 13a
## From XAI and Goodhart Proxy Traps to Causal Price-Elastic Recourse (CAPRE)

**Key Message:** Lowering an observational risk score by cutting lab draws leaves true clinical risk untouched; actionable recourse requires a causal graph, workflow prices, and overlap checks.

### Session Timing & Arc (90 minutes, 30 frames)

| Part | Time | Frames | Focus |
|------|------|--------|-------|
| 1 | 10 min | 1--4 | Bridge from Weeks 11--12 ICU Clinical Arc to bedside decision support (`ICU-0486`) |
| 2 | 20 min | 5--11 | XAI foundation (Global, Local `SHAP`, `DiCE`) + 4 published XAI critiques |
| 3 | 15 min | 12--16 | The Diagnostic-Proxy Goodhart Trap (`proxy-paths.pdf`, score flip vs. zero causal effect) |
| 4 | 35 min | 17--26 | `CAPRE` (`capre` v0.3.0) Pillars 1, 2, and 3 (DAG gating + FWL + Abduct-Act-Predict; $\kappa_d + \|z\|_2^2$ warp + ICER; `SuperLearner` $\sigma_{\mathrm{MD}}$ + Mahalanobis Kish `overlap_ess`) |
| 5 | 10 min | 27--30 | R & Python `capre` API, 6-stay oracle preview, and Session 13b workshop launch |

### Teaching Pointers by Section

1. **Part 1 (Frames 1--4):**
   - Remind students of Session 11b's Showdown figure: 48-hour lab draws carried a $3.7\times$ injury gradient inside mild-risk stays because acuity drives phlebotomy.
   - Put `ICU-0486` (`mobility = 2`, `turning = 40%`, `lab_count_48h = 44`, `lactate_draws_48h = 5`) on the screen early and ask pairs to vote between Proposal A (cut 12 labs + 3 lactates) and Proposal B (raise mobility to 3 + turn completion to 80%).

2. **Part 2 (Frames 5--11):**
   - Keep the XAI ladder crisp: Global (what the fitted model uses overall), Local (`SHAP`/Break Down: additive attribution of $f(x)$), Counterfactual (`DiCE`: proximity-weighted input perturbation).
   - Emphasize the 4 published critiques table (Hooker 2021 extrapolation, Krishna 2022 disagreement, Slack 2020 manipulability, Rudin 2019 infidelity). Connect Krishna's explainer disagreement directly to our Session 12b table contrasting predictive `SHAP` with population TE-VIM.

3. **Part 3 (Frames 12--16):**
   - Walk `figures/proxy-paths.pdf` carefully: trace every outgoing edge from `lab_count_48h` and `lactate_draws_48h`. None exist!
   - Show why adding operational prices *without* a causal graph (`flat_priced`) actually **worsens** proxy gaming: withholding routine lab orders is operationally cheap (`0.08` effort units/SD), so an unconstrained optimizer selects proxy cuts on 5 of 6 flagged stays in the synthetic ward and 25 of 25 stays in empirical MIMIC-IV HAPrI!

4. **Part 4 (Frames 17--26):**
   - Contrast the 4 modes (`flat_unpriced`, `flat_priced`, `flat_locked_priced`, `causal_priced`). Highlight why `flat_locked_priced` suffers *mediator starvation*: locking `tissue_tolerance` and `serum_albumin` while refusing to propagate upstream changes blocks the main biological pathway by which turning and nutrition reduce HAPrI.
   - **FWL Callback (Session 7a):** When using `DAGSpec.from_tiers(baseline, levers, mediators, sinks)`, reduced-form partialling out means downstream mediator-to-outcome predictions do not depend on unknown internal mediator-to-mediator wiring, provided sinks and colliders are excluded!
   - **Board calculation (`ICU-0486`):** Variable effort `2.453` + shared mobility-team setup `0.450` = `2.903 <= 3.0` (fits budget!), whereas two uncoordinated visits pay `0.450` twice (`3.353 > 3.0`).
   - **Pillar 3 diagnostics:** Walk `0.42 + 0.5 * 0.08 = 0.46 > 0.45` (`SuperLearner` dispersion gate) and `ESS = 1 / (0.49 + 0.01 + 0.01 + 0.01) = 1.92` (Kish support concentration). Remind students that neither metric proves absence of unmeasured confounding $U$; that is why Roadmap Step 7 pairs them with structural sensitivity checks.

5. **Part 5 (Frames 27--30):**
   - Have students verify before Session 13b that either R (`jsonlite`) or Python (`numpy`, `pandas`, `scikit-learn>=1.3`) runs cleanly on their laptop for `sessions/13b-capre-workshop/`.
