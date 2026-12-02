# 8-Step Causal Roadmap: Living Study Record (`CP1` to `CP6`)

**Course:** PBHLT 7115: Causal Methods in Public Health (Spring 2027)  
**Companion Web & MCP App:** [https://navigator.tao-rwd.com](https://navigator.tao-rwd.com) | MCP Setup: [https://navigator.tao-rwd.com/connect](https://navigator.tao-rwd.com/connect)  
**Canonical Template Path:** `course/navigator-checkpoints/causal_roadmap_study_record.md` (printable PDF: `causal_roadmap_study_record.pdf`)

---

## How to Use This Living Study Record

Throughout the semester, you will develop one coherent causal question from initial protocol specification to final IMRAD reporting across **six lightweight checkpoints (`CP1` to `CP6`)**. Each checkpoint revisits your study as new identification designs, estimators, and sensitivity tools enter your toolkit.

### Two Equal-Credit Completion Paths (Online Navigator or Standalone Offline File)

1. **Causal Navigator Web or MCP (`https://navigator.tao-rwd.com`):** Create a study record in the browser or connect your local coding agent via the Causal Navigator MCP endpoint (`https://navigator.tao-rwd.com/connect`). Export your Markdown study snapshot at each checkpoint.
2. **Standalone Offline Completion (Full Equal Credit):** Enrolled students who prefer local version-controlled files and public self-learners working offline with zero account sign-up may copy and update `causal_roadmap_study_record.md` (or `causal_roadmap_study_record.tex`) directly alongside their R/Python code. Both formats are graded on identical scientific criteria.

### Retain vs. Revise Policy (Equal Credit)

Every checkpoint asks whether a newly introduced design or estimator strengthens your study. **A well-defended decision to retain your existing target estimand, unit of analysis, or estimator earns full and equal credit to a justified revision.** Good causal inference matches the method to the question and data structure rather than forcing every study into the latest technique. If your question targets an individual point-treatment cohort with credible backdoor overlap, explaining clearly why Self-Controlled Case Series (`CP2`), an instrumental variable (`CP3`), or a multi-step dynamic regime (`CP5`) is unnecessary or ill-suited demonstrates mastery.

---

## Semester Checkpoint Schedule (`CP1` to `CP6`)

| Checkpoint | Session | Roadmap Steps | Focus & Deliverable Question | Disposition (`Retain` or `Revise`) |
| :--- | :--- | :--- | :--- | :--- |
| **`CP1`** | **3b** | Steps 1, 2, 3, 4 | **Target Trial Protocol, DAG, and Initial Identifiability Verdict:** Specify your target trial, attach a `dagitty` graph, audit observed data provenance, and state your initial causal gap. | Initial baseline specification |
| **`CP2`** | **5b** | Steps 1, 3, 5 | **Unit of Analysis, Case-Only vs. Cohort Fit, and Estimand Check:** Audit whether your exposure is transient with acute outcomes suited to within-person SCCS (relative incidence) or requires a cohort/panel denominator for absolute risk contrasts. | `[ ] Retain` / `[ ] Revise` |
| **`CP3`** | **7b** | Steps 4, 5, 6 | **Point-Treatment Estimator Selection and Unmeasured-Confounding Path Audit:** Choose your primary backdoor estimator (`G-comp`, `IPW`, `AIPW`, `TMLE`, `DoubleML`) and evaluate whether any valid instrument exists (`LATE` vs. `ATE`). | `[ ] Retain` / `[ ] Revise` |
| **`CP4`** | **9b** | Steps 4, 7 | **Prespecified Sensitivity Analysis Plan for Primary Causal Gap Threat:** Name your weakest identification assumption and prestate an exact quantitative benchmark (Rosenbaum $\Gamma$, E-value, `sensemakr` $RV_q$, or negative control) before viewing final outcomes. | `[ ] Retain` / `[ ] Revise` |
| **`CP5`** | **12a** | Steps 1, 3, 5, 6 | **Time-Zero Alignment and Static, Dynamic, or MTP Longitudinal Audit:** Verify eligibility, treatment assignment, and follow-up alignment at $t_0$; determine whether treatment-confounder feedback ($A_1 \to L_2 \to A_2$) calls for `CCW`, `LTMLE`, or `LMTP`. | `[ ] Retain` / `[ ] Revise` |
| **`CP6`** | **15a** | Steps 1 to 8 | **Full 8-Step Audit, Policy/Panel Design Contrast, and IMRAD Export:** Complete Step 8 results, compare against alternative feasible designs (including panel DiD/ITS/RDD or individualized recourse where relevant), and export to IMRAD sections. | Final pre-IMRAD lock |

---

## Study Metadata

- **Study Title:**
- **Author / Decision Owner:**
- **Peer Reviewers:**
- **Current Checkpoint (`CP1` to `CP6`) & Date:**
- **Data Provenance Tier:** `[ ] Open public cohort` / `[ ] Semi-synthetic Credence or base-R SCM` / `[ ] Live surveillance stream (e.g., PopHIVE)` / `[ ] Approved empirical dataset`
- **Repository or Navigator Study Link:**

---

## The 8-Step Causal Roadmap Record

For each step below, document the **substantive decision**, the **supporting evidence or diagnostic**, the **remaining uncertainty**, and the **trigger that would require revision**.

### Step 1 (`Q`): Define Causal Question (Target Trial Protocol)

Specify the causal question before selecting an estimator. Map the seven target-trial protocol components clearly.

- **Question Type & Motivation:**
- **Target Population & Eligibility Criteria:**
- **Treatment / Exposure Strategy ($A = 1$ or regime $d_1$):**
- **Comparator Strategy ($A = 0$ or regime $d_0$):**
- **Outcome Definition ($Y$) & Follow-Up Window:**
- **Time Zero ($t_0$) Alignment (eligibility, assignment, start of follow-up):**
- **Primary Summary Causal Contrast (e.g., $\psi^* = E[Y^{a=1}] - E[Y^{a=0}]$, ATT, LATE, or longitudinal policy contrast):**
- **Remaining Uncertainty & Revision Trigger:**

---

### Step 2 (`Q`): Specify Causal Model (DAG & Structural Assumptions)

Represent domain knowledge explicitly, separating measured baseline common causes from unmeasured threats, mediators, colliders, recording sinks, and censoring processes.

- **Study Design Architecture:**
- **Measured Baseline Confounders ($W$) & Time-Varying Covariates ($L_t$):**
- **Unmeasured Common Causes ($U$):**
- **Mediators, Colliders, and Downstream Surveillance/Recording Sinks (variables excluded from adjustment):**
- **Censoring / Competing-Event Mechanism ($C$):**
- **`dagitty` Model Code:**
  ```text
  dag {
    A [exposure]
    Y [outcome]
    # Add nodes and directed edges here
  }
  ```
- **Implied Minimally Sufficient Adjustment Set(s):**
- **Remaining Uncertainty & Revision Trigger:**

---

### Step 3 (`D`): Consider Observed Data (Provenance & Unit of Analysis)

Audit whether the available data actually measure the constructs in Steps 1 and 2 at the proper unit of analysis.

- **Data Source & Provenance:**
- **Unit of Analysis:** `[ ] i.i.d. individual` / `[ ] Within-person interval (SCCS)` / `[ ] Longitudinal patient-period` / `[ ] Flagged stay for recourse` / `[ ] Jurisdiction-time panel`
- **Sample Size ($N$, treated/exposed count, outcome event count):**
- **Exposure Validation (true exposure vs. charted/administrative record):**
- **Outcome Validation (sensitivity, specificity, surveillance intensity):**
- **Covariate Timing Verification (all baseline $W$ recorded strictly prior to $t_0$) & Missingness:**
- **Remaining Uncertainty & Revision Trigger:**

---

### Step 4 (`D`): Assess Identifiability & State the Causal Gap

Evaluate each assumption connecting your counterfactual target in Step 1 to the observed data distribution $P_0$.

- **Conditional Exchangeability ($Y^a \perp A \mid W$, parallel trends, or IV/within-person assumptions):**
- **Positivity / Overlap ($0 < P(A = a \mid W = w) < 1$ or density-ratio support):**
- **Consistency (well-defined intervention without hidden treatment versions):**
- **No Interference / SUTVA (absence of spillover or herd-immunity transmission across units):**
- **Explicit Identifiability Verdict & Named Causal Gap:**
- **Design Modifications Considered (active comparator, restriction, case-only, IV, panel contrast):**

---

### Step 5 (`M`): Define Statistical Estimand

Write the exact functional $\psi(P_0)$ of the observed data distribution that your estimator will target, even when a non-zero causal gap remains.

- **Causal Estimand ($\psi^*$):**
- **Statistical Estimand ($\psi(P_0)$):**
- **Scale & Target Standardization Population (risk difference, risk ratio, hazard/incidence rate ratio, mean difference):**
- **Censoring & Missing-Data Translation:**
- **Check That Step 5 Matches Step 1 Unit and Horizon:**

---

### Step 6 (`M`): Choose Estimator & Outcome-Blind Diagnostics

Select an estimator matched to $\psi(P_0)$ and Step 3's unit of analysis, specifying nuisance learners and diagnostics prior to inspecting treatment-outcome contrasts.

- **Primary Estimator (`TMLE`, `AIPW`, `G-computation`, `IPW/Matching`, `DoubleML`, `SCCS`, `2SLS`, `LTMLE`, `LMTP`, `CAPRE`, `fixest::sunab`, `rdrobust`):**
- **Triangulation / Secondary Comparator Estimator(s):**
- **Nuisance Model Specification (`Q` and `g` parametric forms or `SuperLearner` candidate library & cross-fitting folds):**
- **Outcome-Blind Diagnostics (propensity overlap range, `cobalt` Love plot SMDs, Kish effective sample size, weak-IV $F$-statistic, or pre-trend check):**
- **Variance & Confidence Interval Method (efficient influence function SE, cluster-robust SE, bootstrap, or exact Fisher permutation):**
- **Simulation / Synthetic Calibration Check (base-R SCM or Credence verification):**

---

### Step 7 (`M`): Sensitivity Analysis Plan

Quantify how strong unmeasured confounding, measurement error, or model dependence would need to be to alter your substantive conclusion.

- **Primary Causal Gap Vulnerability (from Step 4):**
- **Prespecified Quantitative Sensitivity Tool (E-value / G-value, `sensemakr` partial-$R^2$ contours and benchmark covariate, Rosenbaum $\Gamma$, learner dispersion $\sigma_{\mathrm{MD}}$, or negative-control outcome/exposure):**
- **Nullification / Decision-Reversal Threshold (what numerical value would overturn your interpretation?):**
- **Secondary Falsification or Robustness Checks:**

---

### Step 8 (`Q` · `D` · `M`): Results, Recourse & Design Comparison

Connect empirical or semi-synthetic estimates back to Step 1 with strength-matched language that respects the causal gap documented in Steps 4 and 7.

- **Unadjusted (Crude) Contrast:**
- **Primary Adjusted Estimate & 95% Confidence Interval:**
- **Triangulation Table Across Estimators & Sensitivity Bounds:**
- **Strength-Matched Interpretation (`Causal effect under credible assumptions` vs. `Adjusted association with quantified causal gap` vs. `Simulation/workflow demonstration`):**
- **Actionable Recourse or Policy Implication (and why downstream proxies cannot be manipulated directly):**
- **Comparison to Alternative Feasible Study Designs:**
- **Key Limitations & Evidence That Would Change the Conclusion:**

---

## Checkpoint Revision & Audit Log (`CP1` to `CP6`)

Record each checkpoint review below, including retained decisions and any AI-assisted or MCP-assisted edits.

| CP | Date | Steps Reviewed | Disposition (`Retain` / `Revise`) | Summary of Decision & Supporting Evidence | Downstream Impact on Estimand or Code | Owner / Reviewer |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| **CP1** | | 1, 2, 3, 4 | Baseline | | | |
| **CP2** | | 1, 3, 5 | | | | |
| **CP3** | | 4, 5, 6 | | | | |
| **CP4** | | 4, 7 | | | | |
| **CP5** | | 1, 3, 5, 6 | | | | |
| **CP6** | | 1 to 8 | | | | |

---

## Final Pre-IMRAD Consistency Checklist

- [ ] **Alignment:** Population, intervention, comparator, outcome, and $t_0$ match across Step 1 (Introduction), Step 5 (Estimand), Step 6 (Estimator), and Step 8 (Discussion).
- [ ] **DAG Discipline:** Adjustment variables come from Step 2 backdoor paths prior to $t_0$; mediators, colliders, and post-treatment recording sinks are excluded.
- [ ] **Diagnostics Before Claims:** Overlap, balance (`cobalt`), effective sample size, or instrument/pre-trend diagnostics are reported transparently rather than selectively.
- [ ] **Quantified Causal Gap:** Step 7 directly tests the primary unmeasured threat named in Step 4.
- [ ] **Strength-Matched Prose:** Conclusions match identification credibility and distinguish simulated oracle benchmarks from empirical real-world estimates.
