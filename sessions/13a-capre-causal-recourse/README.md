# Session 13a: From XAI and Goodhart Proxy Traps to Causal Price-Elastic Recourse (CAPRE)

**Course:** PBHLT 7115: Causal Methods in Public Health
**Week:** 13, Session a
**Format:** Lecture (90 minutes)
**Q-D-M Phases:** Query (`Q`), Data (`D`), Model (`M`)
**8-Step Causal Roadmap:** Steps 2, 4, 6, 7, 8 ([Causal Navigator](https://navigator.tao-rwd.com))
**Unit of Analysis:** Individual flagged ICU stay (HAPrI bedside recourse)

## Key Message

Lowering an observational risk score by cutting lab draws leaves true clinical risk untouched; actionable recourse requires a causal graph, workflow prices, and overlap checks.

## Session Overview

Weeks 11 to 12 evaluated population and subgroup treatment effects of ICU repositioning (`TMLE`, `LTMLE`, `LMTP`, VTE, `grf`, TE-VIM) and demonstrated that documentation and phlebotomy counts (`lab_count_48h`, `lactate_draws_48h`) act as powerful readouts of latent severity $U$ without causing pressure injury. Session 13a asks what happens when a hospital deploys a predictive risk score at the bedside of a single flagged stay (`ICU-0486`) and attaches explainable AI (XAI) or counterfactual recourse (`DiCE`).

We move briskly from global importance and local `SHAP` attributions through four published critiques of perturbation explainers (extrapolation, disagreement, manipulability, infidelity) into **CAPRE (`capre` v0.3.0, "DiCE 2.0")** ([`andystats/capre`](https://github.com/andystats/capre)):

1. **The Diagnostic-Proxy Goodhart Trap:** Why cost-weighted counterfactual search on an associative risk surface edits downstream surveillance sinks (`lab_count_48h`, `lactate_draws_48h`), flipping the predicted score below `0.45` while leaving unit-level interventional risk $P(Y = 1 \mid \mathrm{do}(\text{proxy cut}), u, e)$ completely unchanged.
2. **Pillar 1 (Structural Graph Gating & Abduct-Act-Predict):** Partial-knowledge ancestor gating (`DAGSpec.from_dagitty` or `from_tiers`, leveraging Frisch-Waugh-Lovell reduced-form invariance from Session 7a), extrema-collider protection, Interventional Causal Shapley prioritization, and residual-abducted mediator propagation (`tissue_tolerance`, `serum_albumin`).
3. **Pillar 2 (Microeconomic Disutility & Effort-Isometric Warping):** Shared nursing visit setup costs $\kappa_d$ (economies of scope), directional convex marginal effort $(c_j^\pm, \gamma_j)$, the coordinate warp $z_j = \operatorname{sign}(\delta_j)\sqrt{c_j^\pm |\delta_j|^{\gamma_j}}$ satisfying $\kappa_d + \|z\|_2^2 = C(x \to x'_S) \le B$, and Incremental Cost-Effectiveness Ratios (`ICER`).
4. **Pillar 3 (`SuperLearner` Model Dependence & Overlap `ESS`):** King & Zeng (2006) inter-learner dispersion $\sigma_{\mathrm{MD}}(x')$ under conservative gating $\hat{p}_{\mathrm{SL}}(x') + \lambda_{\mathrm{MD}}\sigma_{\mathrm{MD}}(x') \le \tau^*$ paired with regularized Mahalanobis Gaussian-kernel Kish `overlap_ess`.

## Learning Objectives

1. Contrast global importance, local `SHAP` attributions, and `DiCE` counterfactual recourse alongside four published XAI failure modes (Hooker et al., 2021; Krishna et al., 2022; Slack et al., 2020; Rudin, 2019).
2. Diagnose the Diagnostic-Proxy Goodhart Trap when cost-weighted counterfactual search manipulates downstream surveillance counts (`lab_count_48h`, `lactate_draws_48h`).
3. Explain `CAPRE` v0.3.0's three pillars: partial-knowledge DAG ancestor gating with Abduct-Act-Predict propagation, effort-isometric microeconomic warping and `ICER`, and `SuperLearner` model-dependence $\sigma_{\mathrm{MD}}$ + Mahalanobis Kish `overlap_ess`.

## Materials

| Resource | Path |
|----------|------|
| Lecture slides (PDF) | [`slides/session_13a_slides.pdf`](slides/session_13a_slides.pdf) |
| Lecture slides source (LaTeX) | [`slides/session_13a_slides.tex`](slides/session_13a_slides.tex) |
| Instructor teaching flow | [`slides/instructor_notes.md`](slides/instructor_notes.md) |
| Student & educator study guide (PDF) | [`guide/session_13a_guide.pdf`](guide/session_13a_guide.pdf) |
| Proxy-paths vector diagram (`.drawio` + `.pdf`) | [`figures/proxy-paths.drawio`](figures/proxy-paths.drawio) · [`figures/proxy-paths.pdf`](figures/proxy-paths.pdf) |
| Interactive Recourse & Price-Elasticity Explorer | [`viz/dice-pricefactuals-visualization.html`](viz/dice-pricefactuals-visualization.html) |
| CAPRE open-source R & Python repository | [`https://github.com/andystats/capre`](https://github.com/andystats/capre) |

## Connections

- **Previous (11b, 12a, 12b):** The ICU HAPrI Clinical Arc established measurement-as-signal (`lab_count_48h`), `SuperLearner` stacking, cumulative Kish ESS, and population vs. subgroup heterogeneity (`grf`, TE-VIM).
- **Previous (07a):** Frisch-Waugh-Lovell reduced-form partialling out underpins `CAPRE`'s partial-knowledge tier invariance `(baseline, levers, mediators, sinks)` without requiring internal mediator-to-mediator edges.
- **Next (13b: CAPRE Classroom Workshop):** Dual-track R (`code/r-workshop/`) and Python (`code/python-workshop/`) hands-on lab evaluating `flat_unpriced`, `flat_priced`, `flat_locked_priced`, and `causal_priced` search modes on 600 synthetic ICU stays against sealed structural oracle truth.
