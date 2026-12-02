================================================================================
  CLINICAL ARC C2 INSTRUCTOR NOTES
  TMLE, LTMLE and LMTP on the Same Question
  PBHLT 7115 - Causal Methods in Public Health, Spring 2027
================================================================================

KEY MESSAGE (say it at frame 3 and again at frame 31)
  Adjustment did real work and found no protection; the longitudinal question
  found none either. The record audits the process, not the protection.

BEFORE-CLASS CHECKLIST
----------------------
[ ] Build: from sessions/12a-icu-tmle-ltmle-lmtp/slides run
      BIBINPUTS=../../clinical-arc-shared: latexmk -pdf -interaction=nonstopmode -outdir=build session_12a_slides.tex
    (or `make pdfs` from the arc root). Zero Overfull, zero undefined.
[ ] Confirm figures/full/numbers_L2.tex exists (the L2 script has run): no
    "TBD" anywhere in the PDF. If it still says TBD, run `make r` first.
[ ] Open code/L2_tmle_ltmle_lmtp.R in RStudio; `Rscript L2_tmle_ltmle_lmtp.R smoke`
    finishes in under two minutes and is the live-run fallback.
[ ] Verify tmle, ltmle, lmtp, SuperLearner (glmnet) and future are installed.
[ ] Test-render frames 12 and 29 (TikZ DAGs) and frame 27 (the tall ladder
    figure) on the projector; the ladder PNG is small type.
[ ] Whiteboard: you will redraw the 8a DAG before frame 12 and write
    (1/0.4)^6 at frame 23.
[ ] Print a few study guides.
[ ] Re-read the real-data guardrail: on every real-data frame the exposure is
    the charted record. Nothing today says turning helps or harms anyone.

OVERALL STRUCTURE
-----------------
Total: 75 minutes of content (no buffer; the "if long" cuts below give ~8 min)

  Part 1: The point-treatment headline .......... Frames 1-9    (15 min)
  Part 2: Why the question is longitudinal ...... Frames 10-13  (15 min)
  Part 3: Policies, LTMLE and LMTP .............. Frames 14-20  (20 min)
  Part 4: Positivity, cumulatively .............. Frames 21-25  (12 min)
  Part 5: The eligibility ladder ................ Frames 26-29  (10 min)
  Close ......................................... Frames 30-32  (3 min)

SIGN CONVENTION (say it twice, at frame 17 and whenever a number appears)
  Point TMLE: injury scale, positive = more injuries (+0.55 per 100).
  LMTP contrasts: survival scale, negative = more injuries (-0.83, -0.58, -0.55).
  Both lean non-protective. Never flip one to match the other.

================================================================================
FRAME-BY-FRAME NOTES
================================================================================

--- PART 1: THE POINT-TREATMENT HEADLINE (15 min) ---

Frame 1: Title (1 min)
  - "Same question as C1. Today the confounders go in, three times."
  - Name the three estimators now: TMLE at a single time, LTMLE for a
    regime over six days, LMTP for policies that read the patient.

Frame 2: Where We've Been (2 min)
  - Parts 1 and 3 are applied review of 6b and 8a; parts 2, 4, 5 are new.
  - Say the forward pointers out loud: 11a (CCW) answers frame 29; 12b
    (Super Learner) answers frame 19. "You do not need them today."

Frame 3: Transition (1 min)
  - Read the line. Pause. "Attenuates" is the finding; "nothing protective
    remains" is the surprise. Say the key message once here.

Frame 4: The Point Setup and TMLE in Five Steps (2 min)
  - Left column is the research setup verbatim (36 covariates, three codings,
    HAPrI by hour 384). Right column is 6b in 30 seconds; do not re-teach it.
  - The appendix line is the owner's own: read it with the smile it carries.

Frame 5: The Headline Table  *** CRITICAL SLIDE *** (3 min)
  - Cover the TMLE column with your hand first; ask what adjustment will do.
  - Then reveal: every crude number shrinks, none crosses zero.
  - Read the primary row slowly: +1.75 to +0.55 (-0.00, +1.10), RR 1.12
    (1.00 to 1.26). "On the null, not below it."
  - Say the footer. Every real-data frame today carries it.

Frame 6: Three Readings, in Order (2 min)
  - The shrinkages are per coding: 69% (no gap), 31% (strict 3 h), 59%
    (tertiles). Do not average them.
  - Reading 3 is the one students mis-hear: residual indication is a
    POSSIBLE explanation; the adjustment does not prove it. Say so.

Frame 7: Positivity at the Point (1 min)
  - Left: the real g quantiles per coding (0.003 for strict charting is a
    weight near 300). Right: the simulated histogram, labelled as such.
  - "Read g before psi" is the habit; it returns cumulatively in part 4.

Frame 8: tmle() on the Simulated Cohort (2 min)
  - Point at Q.SL.library / g.SL.library: explicit because the package
    default needs dbarts, which is not installed. The research run used V = 10.
  - truth_point() is the oracle on the SAME estimand row; say that the
    comparison is only meaningful row by row.

Frame 9: Crude, TMLE and the Truth on the Point Row (1 min)
  - Say aloud: "simulated truth is a teaching device; the real cohort has no
    truth column."
  - The simulation plants protection on immobile days and the crude still
    runs the wrong way. "That is the first half of the real story. Nothing
    real gives us the second half."

--- PART 2: WHY THE QUESTION IS LONGITUDINAL (15 min) ---

Frame 10: Transition (1 min)
  - "A decision remade every shift, in response to the deterioration that
    also causes injuries." That sentence is the whole part.

Frame 11: What the Landmark Analysis Is, as Implemented (4 min)
  - Precision matters here: the point TMLE does NOT freeze care. It
    summarises hours 0-48 and never looks at care after hour 48.
  - Two consequences: covariates measured during the exposure window are
    not clean baseline confounders; later care responds to the patient and
    the estimand never sees it.
  - Contrast with C1's target trial (assign once, follow a strategy). The
    landmark design is the contrast, not the emulation.

Frame 12: The 8a DAG in ICU Clothing (4 min)
  - BEFORE showing this frame, redraw the 8a two-time-point DAG on the
    board from memory with the class: L1 -> A1 -> L2 -> A2 -> Y, red arrow
    A1 -> L2. Then show the frame: the same drawing with ICU labels.
  - "Turning changes tomorrow's Braden; tomorrow's Braden is a confounder
    for tomorrow's turning and a mediator of today's."
  - Read the person-day numbers once: 234,643 person-days; days 3-8;
    30,907 stays; 915 injuries; censoring at discharge and death.

Frame 13: The Lagged Design and What Outside Review Caught  *** CRITICAL SLIDE *** (6 min)
  - Walk the four nodes of the lagged design: L_t is YESTERDAY's record,
    A_t is today's adequacy over the hours actually observed, Y_{t+1} is
    injury by the end of tomorrow.
  - The exit-day artifact is the teaching moment: 39% of exit days reached
    four chartings against 96% of other days. A patient discharged at 09:00
    was coded "inadequate" by construction. Ask the class which world that
    hurts (the natural course, the only one estimated from observed
    exposures).
  - "A design is a falsifiable object." Two outside reviewers falsified the
    first one. The fix is in the estimand (adequacy over hours observed, one-
    day lag), not in the learner.

--- PART 3: POLICIES, LTMLE AND LMTP (20 min) ---

Frame 14: Four Worlds, the 8a Taxonomy on the ICU (3 min)
  - Map each world to the 8a type: always = static; responsive and immobile
    days = MTPs because on unflagged days they return the OBSERVED a_t.
  - The "never" regime appears once, as a positivity exhibit: six untreated
    days in a row almost never happen. It is not an estimand; do not let a
    student write it down as one.
  - Estimand per policy is on the survival scale: theta_d = P(injury-free
    through day 9). Flag that this is the first time the scale flips.

Frame 15: ltmle(): the Static Regime and the Braden Rule (3 min)
  - abar = rep(1, 6) for the static regime; rule = for the dynamic one.
  - BinaryToCensoring: ltmle wants censored/uncensored factors; the
    simulator (and lmtp) use 1 = observed. Students lose an afternoon here.
  - survivalOutcome = TRUE returns P(injury): the script prints 100*(1-est).
  - Why ltmle cannot express the repair policies: its clever covariate is an
    indicator that the observed history equals the regime; a policy defined
    by the observed value has no such indicator.

Frame 16: lmtp_tmle(): Three Shift Functions, Two mtp Flags (3 min)
  - Read shift_responsive line by line: sub("A_", "braden_", trt) finds the
    same day's Braden; the ifelse returns 1 on flagged days and data[[trt]]
    otherwise.
  - mtp = FALSE for always (static), TRUE for the two repair policies. The
    FALSE path multiplies the density ratio by "followed" and is wrong for a
    policy that reads a_t.
  - .trim = 0.999 primary; the sensitivity at 0.95 is frame 25.

Frame 17: Two Scales, One Direction: the Sign Convention (3 min)
  - SAY THE CONVENTION TWICE. Once reading the two blocks, once reading the
    yellow box.
  - Point: injury scale, positive = more injuries, +0.55, RR 1.12 (1.00 to
    1.26). LMTP: survival scale, negative = more injuries, -0.83, -0.58,
    -0.55. Both lean non-protective.
  - The code trap is the same trap: ltmle reports the event, lmtp the
    survival. "Say which scale you are on every time you print a number."

Frame 18: The Longitudinal Result  *** CRITICAL SLIDE *** (4 min)
  - Read the natural course first: 94.8% injury-free. Then each policy:
    always 93.9, responsive 94.2, immobile days 94.2. Then the contrasts:
    -0.83 (-1.34, -0.33), -0.58 (-0.81, -0.35), -0.55 (-0.76, -0.35). All
    three intervals exclude zero on the non-protective side; always vs
    responsive (-0.25, interval including zero) is the one pairwise
    comparison that does not separate.
  - "The ordering is the story": the less a policy overrides the nurses,
    the closer it sits to the natural course. Name it as the point artifact
    in longitudinal clothes.
  - Then the footer, aloud. Nothing here says turning harms anyone.

Frame 19: Learner Sensitivity Before and After the Fix (2 min)
  - First-pass design: restricted-tier contrasts crossed zero when the
    library changed. Lagged design: every tier agrees to a tenth of a point.
  - "The learner dependence was a property of the flawed design, not of
    the data." Learner choice is a sensitivity you owe the reader.
  - Forward pointer to 12b for building the library.

Frame 20: ltmle, lmtp and the Truth on the Longitudinal Rows (2 min)
  - Simulated frame: every number is a macro inside \simest or \simtruth.
    Say "in the simulation" before reading any of them.
  - Each estimator is compared only with the truth on ITS row; the Braden
    rule has no lmtp cell and the MTPs have no ltmle cell, by design.
  - Close the part: "The simulation knows turning helps on immobile days.
    The real ordering runs the other way. C3 asks whether anyone can tell
    why."

--- PART 4: POSITIVITY, CUMULATIVELY (12 min) ---

Frame 21: Transition (1 min)
  - "A per-day floor can bind nowhere while the product explodes." Let it
    sit; the next three frames prove it.

Frame 22: The Clever Covariate is a Product (3 min)
  - 8a's H_t with the product in the denominator; today the indicator
    becomes a density ratio r_t = g^d / g, and the weight is the product.
  - For a binary exposure and a repair rule: r_t = 1 on an untouched day,
    1/g_t(1 | h_t) on a day the rule changes care. The weights come from the
    days the policy touches.

Frame 23: A Per-Day Floor Binds Nowhere; the Product Explodes  *** CRITICAL SLIDE *** (4 min)
  - Left: the daily propensity (lasso support rule): min 0.11, p01 0.39,
    median 0.92, no stay-day under 0.05. "Every single day looks fine."
  - Right: the stage 3 refits' audit (cap 5, all stays): max cumulative
    weight 80.8 / 134.8 / 168.2; ESS 1,835 / 1,610 / 1,369 of 30,907. Say
    that these are the refits' audit and that the cap trimmed little (98.2%
    of enforced stay-days stayed under it).
  - WRITE (1/0.4)^6 ~ 244 ON THE BOARD. A patient at the first percentile
    on each of six days carries a weight in the hundreds with no single day
    under any sensible floor.
  - "The floor you prespecified per day is not the floor that binds."

Frame 24: Density Ratios and ESS from an lmtp Fit (2 min)
  - fit$density_ratios are NODE ratios; cumprod along the row is the weight.
  - ESS formula in words: equally weighted stays carrying the same
    information. Prespecify the floor; report "inconclusive"; do not trim
    until it passes.
  - Live-run option if ahead of time: weight_summary(f_alw, 0.05) on the
    smoke fit.

Frame 25: ESS by Node (2 min)
  - Simulated frame (macros). Trimming shrinks the variance and moves the
    estimand: a trimmed weight is a different policy on the stays it
    touches. Report both and say which is primary.

--- PART 5: THE ELIGIBILITY LADDER (10 min) ---

Frame 26: Transition (1 min)
  - Jenny is the nurse reader of the report. Her question is the right one:
    turning only matters for patients who cannot turn themselves.

Frame 27: The Ladder  *** CRITICAL SLIDE *** (4 min)
  - The figure is tall and small; talk the class down the five rungs for the
    primary coding using the table beside it (A 31,224; B 29,155; C 16,971;
    D 7,106; E 4,931).
  - Jenny's literal rule barely bites (93%) because the file carries
    subscale minima. Tier C is her intent; tier E uses no Turn-item value.
  - Each rung is a different estimand: E[Y(1) - Y(0) | S = 1] for its own S.
  - Footer aloud.

Frame 28: Reading the Ladder, Point and Longitudinal (3 min)
  - The crude excess halves in tier C before any modeling (+1.75 to +0.86);
    TMLE then moves it little (+0.75). "A comparison of two populations,
    not a decomposition of confounding."
  - Adjusted RR 1.12, 1.12, 1.11, 1.12, 1.04 down A-E. Tier E's 1.04 (0.87
    to 1.25) is the most nearly null number in the report; say that the
    interval is wide and that a small benefit is not excluded in D and E.
  - Longitudinal: the ordering holds on every rung; in D and E every
    contrast's interval includes zero.

Frame 29: Eligibility Shares the Exposure Window (2 min)
  - The DAG: severity drives charting, Turns by Self and injury; the red
    arrow is charting -> Turns by Self, same hands, same window. Tier C
    conditions on a possible collider.
  - The landmark itself is defined on the exposure window (immortal-time
    flavour; Suissa). Tier E and the lagged design are the answers.
  - Forward pointer: 11a makes this a method (clone-censor-weight).

--- CLOSE (3 min) ---

Frame 30: Point TMLE, LTMLE and LMTP on One Question (1 min)
  - Do not read the table; point at the "estimand, sign" row and the
    "real result" row. "All three are TMLEs. What changes is the estimand,
    and with it the positivity you must audit."

Frame 31: Five Takeaways (2 min)
  - Read the five. Then the key message in the yellow box, slowly.
  - Next: C3, who (if anyone) responds.

Frame 32: References (0 min)
  - Leave it up while students pack. The study guide carries the same keys.

================================================================================
ANTICIPATED STUDENT QUESTIONS
================================================================================

Q: "Why censor at death instead of treating it as a competing risk?"
A: Censoring at death targets a hypothetical world without death; it is the
   convention lmtp's survival estimand supports out of the box and the one
   the report names in its manifests. A competing-risk formulation estimates
   the cumulative incidence of injury with death as a competing event, in the
   world as it is; it is first on the report's "what's next" list precisely
   because dying patients are the patients turned and charted most.

Q: "Why a one-day lag? Doesn't that throw away same-day information?"
A: The lag is there so that a day's covariates cannot follow that day's
   turning decisions and so that charting after a recognised injury cannot
   enter its own exposure. Same-day covariates are partly consequences of
   the exposure; adjusting for them conditions on a mediator. The cost is
   that yesterday's record is a slightly stale confounder; the benefit is
   that the estimand is well defined.

Q: "Why is the responsive policy an MTP and not a dynamic rule?"
A: Because on an unflagged day it returns the OBSERVED exposure a_t. A
   dynamic rule is a function of history alone; an MTP is a function of the
   natural exposure and the history. That is also why it needs mtp = TRUE and
   why its positivity condition is weaker: it only asks that the shifted
   value have support where the natural value does.

Q: "Could the ordering (always worst, natural best) be a positivity
    artifact rather than residual confounding?"
A: Partly, and that is C3's question. The always policy touches the most
   days (its bite is largest) and carries weights from the sickest days; the
   stage 3 supported-shift refits (cap 5) moved the full-cohort contrasts
   very little (-0.79 vs -0.83 for always), which is stability under one
   restriction, not independence from extrapolation. Hold the question for
   C3 frames 17-21.

Q: "Why not just add an A x Braden interaction to the TMLE?"
A: An interaction in the outcome model changes the initial fit, not the
   estimand; the marginal psi is the same parameter. Effect modification is
   a different estimand (a CATE), with its own identification and its own
   inference problems. That is C3.

Q: "Does tmle() really fail without specifying the libraries?"
A: On this machine, yes: the package defaults include dbarts, which is not
   installed. Always pass Q.SL.library and g.SL.library explicitly; it is
   also the only way the reader knows what was fit.

================================================================================
TIMING GUIDE
================================================================================

Per-frame minutes (sum = 75):
  Part 1 (15): F1 1, F2 2, F3 1, F4 2, F5 3, F6 2, F7 1, F8 2, F9 1
  Part 2 (15): F10 1, F11 4, F12 4, F13 6
  Part 3 (20): F14 3, F15 3, F16 3, F17 3, F18 4, F19 2, F20 2
  Part 4 (12): F21 1, F22 3, F23 4, F24 2, F25 2
  Part 5 (10): F26 1, F27 4, F28 3, F29 2
  Close  (3):  F30 1, F31 2, F32 0

If running LONG (> 75 min):
  - Cut frame 15 (ltmle code) to one sentence: "abar for static, rule for
    dynamic, factors for censoring; ltmle cannot express an MTP." (-2 min)
  - Cut frame 19 (learner sensitivity) to its yellow box. (-1.5 min)
  - Skip frame 30 (comparison table); the study guide carries it. (-1 min)
  - Compress frame 20 to the simtruth line. (-1 min)
  - The censoring discussion (competing risk) lives in the guide, not the
    deck; do not open it unless asked.

If running SHORT (< 70 min):
  - Live-run weight_summary() and the .trim = 0.95 sensitivity at frame 24
    on the smoke fit (+4 min).
  - Expand frame 11 with the C1 target-trial table side by side (+2 min).
  - Let students write the immobile-days shift function at frame 16 (+3 min).

CRITICAL SLIDES (never skip):
  - Frame 5  (the headline table: crude to TMLE)
  - Frame 13 (the lagged design and the exit-day artifact)
  - Frame 18 (the longitudinal result and its ordering)
  - Frame 23 (a per-day floor binds nowhere; the product explodes)
  - Frame 27 (the ladder)

PROVENANCE REMINDERS
  - Real-data frames (5, 6, 7 left column, 12, 13, 17, 18, 19, 23, 27, 28,
    29, 30, 31) carry the footer; read it at least on 5, 18 and 27.
  - Simulated frames (7 right column, 8, 9, 20, 24, 25) print numbers only
    through \simest / \simtruth; say "in the simulation" before each.
  - The never regime (frames 14, 15) is a positivity exhibit, not an estimand.
