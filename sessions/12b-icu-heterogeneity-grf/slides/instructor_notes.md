================================================================================
  CLINICAL ARC C3 INSTRUCTOR NOTES
  Who Responds? VTE and Causal Variable Importance
  PBHLT 7115 - Causal Methods in Public Health, Spring 2027
================================================================================

BEFORE-CLASS CHECKLIST
----------------------
[ ] Build the deck from sessions/12b-icu-heterogeneity-grf/slides:
      BIBINPUTS=../../clinical-arc-shared: latexmk -pdf -outdir=build session_12b_slides.tex
    (32 frames; metropolis adds a section page per part; references run
    to several pages under allowframebreaks)
[ ] Confirm figures/full/numbers_L3.tex exists so no slide says TBD
    (make r, then make r-extended for the longitudinal frames)
[ ] Open code/L3_heterogeneity.R in RStudio; check grf, lmtp and sandwich load
[ ] Have the `effect=none` run ready (make r-none) to show the null world live
[ ] Whiteboard or iPad for the E[phi | W] derivation (frame 6)
[ ] Print the study guide for students who want paper
[ ] Say the sentence on frame 32 to yourself once before you start

OVERALL STRUCTURE
-----------------
Total: 75 minutes of content, no separate buffer (the cuts below buy time)

  Part 1: Heterogeneity as an Estimand ............ Frames 1-5    (15 min)
  Part 2: CATE, Forests and the Honest RATE ....... Frames 6-11   (15 min)
  Part 3: The Longitudinal Case ................... Frames 12-16  (15 min)
  Part 4: TE-VIM and TEM-VIP ...................... Frames 17-22  (12 min)
  Part 5: Excursion Effects, Negative Control ..... Frames 23-26  (10 min)
  Part 6: SHAP Grown Up, Recommendations, Close ... Frames 27-32   (8 min)

Provenance labels, say them aloud the first time each appears:
  - the grey caveat line = a real-data frame; nothing on it says turning
    helps or harms anyone; the exposure is the charted record
  - "In the simulation:" (blue) = a simulated estimate
  - "Simulated truth:" (green) = an oracle value the analyst never has

================================================================================
FRAME-BY-FRAME NOTES
================================================================================

--- PART 1: HETEROGENEITY AS AN ESTIMAND (15 min) ---

Frame 1: Title  (1 min)
  - "C1 asked who got the care. C2 asked what the care did, on average.
    Today: who, if anyone, responds."

Frame 2: Where We've Been, and Where This Is Going  (2 min)
  - Walk the row: 7a (EIF) and 8a/C2 (LMTP) are callbacks; 12b (Super
    Learner) and 13a (SHAP) are forward pointers.
  - Say plainly: "Everything today is new. What you already hold is the
    efficient influence function; every method today is built from it."
  - "You will meet SHAP in 13a. Today is where it is going."

Frame 3: Transition - Who, if anyone, responds?  (1 min)
  - Pause. "Every number so far was an average. Averages hide people."

Frame 4: Three Questions Hiding in One  (4 min)
  - Read the three rows of the table in order: does it vary (VTE), who
    carries it (TE-VIM, TEM-VIP), can you rank by it (RATE).
  - "Answer them in that order, and say which one you answered."
  - Read the four sentences in the yellow box ALOUD. They recur on frames
    8 and 9 and in the guide; students should hear them before any number.
  - Anticipate: "Isn't this just subgroup analysis?" Answer: subgroup
    analysis asks the third question with the first two unasked.

Frame 5: The CATE and the VTE  *** CRITICAL SLIDE ***  (7 min)
  - Write tau(V) and VTE = Var(tau(V)) on the board.
  - Left column: a population parameter; zero means CONSTANT, not absent;
    coarsening V can only lower it.
  - Right column, slowly: (1) plug-in variance of predictions is biased
    upward because estimation noise is variance; (2) the efficient VTE
    estimator is not doubly robust; (3) at the null it sits on a boundary,
    so a negative one-step estimate and an interval covering zero are the
    honest report, not an error.
  - "Before asking who responds, ask whether the record can show that the
    effect varies at all." This sentence is the lecture.

--- PART 2: CATE, FORESTS AND THE HONEST RATE (15 min) ---

Frame 6: The DR-Learner Pseudo-Outcome  *** CRITICAL SLIDE ***  (4 min)
  - DERIVE E[phi | W] = tau(W) ON THE BOARD. Split (A - g)/(g(1-g)) into
    A/g - (1-A)/(1-g); condition on W; each correction term is
    (g/g)(E[Y|A=1,W] - mu_1) = 0 when mu_1 is right. Then tower over V.
  - "One number per patient. Forests regress it, the RATE integrates it,
    TE-VIM squares it."
  - Mention Kennedy (DR-learner), Nie-Wager (R-learner), Chernozhukov
    (DML) by name; the citations are on the frame.

Frame 7: Causal Forests  (2 min)
  - Honesty: split on one subsample, estimate on another.
  - Local centering: residual on residual, localised by forest weights.
  - The three diagnostics in order: ATE, calibration, BLP.
  - Split frequency is NOT a causal importance. Say it now; Part 4 proves it.

Frame 8: The Honest RATE  (3 min)
  - Draw a TOC curve: x = coverage q, y = benefit of the top q minus the
    average. AUTOC is the area; Qini weights by q.
  - Honest = ranking learned on one half, evaluated on the other.
  - Benefit orientation box: on the injury scale, priorities = -tau_hat.
    Say this twice. Then: a significantly negative AUTOC means the ordering
    runs the wrong way, which is itself heterogeneity, not "none".

Frame 9: The Point Treatment: Nothing to Find  *** CRITICAL SLIDE ***  (4 min)
  - This is a real-data frame; point at the grey caveat line.
  - READ THE NEGATIVE z ALOUD: "AUTOC minus 0.014, z minus 3.2; the other
    way minus 0.009, z minus 1.6." Then: "Ranking by the forest's predicted
    effect does worse than random, and no prespecified subgroup departs
    from the average."
  - Then the guardrail: NOT proof of homogeneity. Failing to detect
    heterogeneity does not establish its absence.
  - The yellow box: no VTE was run, and that is a result, not an omission.
    Some students will want the VTE anyway; ask them what its true value
    could be here and what its bias is near zero (frame 5).

Frame 10: In Code: Forest, Calibration and the Honest RATE  (1 min)
  - Point at `prio <- -predict(...)`: the minus sign is the orientation.
  - The simulation plants an immobile-only effect; read the blue line.
  - If running SHORT, live-run the RATE here and then `effect=none`.

Frame 11: What a Found Ranking Looks Like  (1 min)
  - Left: TOC curves, planted modifier vs the none world.
  - Right: CATEs by mobility; negative is protective.
  - Green line = oracle VTE; blue line = naive / corrected / one-step.
    "The naive variance overstates the truth; the one-step lands on it."

--- PART 3: THE LONGITUDINAL CASE (15 min) ---

Frame 12: Transition - A treatment that evolves  (1 min)
  - "Six decision days, three policies, and no published longitudinal VTE."

Frame 13: The EIF-Regression Recipe  *** CRITICAL SLIDE ***  (5 min)
  - D_i = EIF^d - EIF^nat per stay; its mean is the committed contrast.
    Survival scale: negative is more injuries (the C2 sign frame).
  - Walk the six steps; dwell on the PARITY CHECK: if mean(D) is not the
    committed contrast to 2e-3, you are not regressing the estimand you
    think you are.
  - Point at `fit$estimate@eif` in the code: that is where the per-stay
    influence functions live in lmtp.
  - The yellow box is mandatory: the LMTP nuisances were not fitted on
    nested folds, so the real analysis is an "exploratory score
    regression". Students should be able to say why by the end.

Frame 14: Bite Before Response  *** CRITICAL SLIDE ***  (5 min)
  - Real-data frame. Define bite: the days a policy would actually change.
  - Panel A: the contrast follows the bite. Panel B: most patients are
    left alone. Panel C1: find the cell.
  - LET THE -166 CELL SIT. Say "minus one hundred and sixty-six per
    hundred" and wait. Then: "No probability contrast can take that value.
    This is the targeted estimator extrapolating a never-adequate history
    to an always-adequate one."
  - "The unfavorable averages of C2 are carried by a few hundred rarely
    charted stays."

Frame 15: Two Readings to Resist, One Estimand to Name  (2 min)
  - Left: E[D | bite] is NOT a conditional effect (post-baseline,
    outcome-dependent). D_i is not a probability.
  - Right: the supported shift is a different, named estimand with a
    frozen rule and a cap of 5; it is not a bias fix. The per-day floor of
    0.05 binds nowhere; positivity here is cumulative (C2 frame 28).

Frame 16: The Supported Refits Beside the Committed Contrasts  (2 min)
  - Real-data frame. All stays: -0.79 vs -0.83, -0.59 vs -0.58,
    -0.55 vs -0.55 (one job inconclusive by the ESS floor).
  - Persistent tier: every estimate moves toward zero by 0.06 to 0.12 per
    100 while every interval still includes zero.
  - The yellow box: "stability under one restriction, not independence
    from extrapolation." The cap trims little, so the contrast barely moves.

--- PART 4: TE-VIM AND TEM-VIP (12 min) ---

Frame 17: Transition - Which baseline variables modify the contrast?  (1 min)

Frame 18: TE-VIM: Psi_s, One-Step, Algorithm SS-B  *** CRITICAL SLIDE ***  (4 min)
  - Psi_s = what the CATE loses without group s = Var(tau) - Var(tau_-s).
  - One-step: a loss difference per unit; average; sd/sqrt(n).
  - Algorithm SS-B, the published form: the reduced model is trained on
    the OUT-OF-FOLD tau_hat, so its training targets never depend on the
    validation fold. This is the nesting the real longitudinal analysis
    could not do for the LMTP nuisances (frame 13's box).
  - Negative estimates are retained, not clipped. They are information.

Frame 19: The Guarded Normalisation  (2 min)
  - Share = theta_s / VTE, reported only when the VTE's lower bound > 0.
  - "The guard is the ethics of the method." A share of nothing is not a
    small number; it is undefined. It is a unit test in the script.
  - Blue line: under effect=none the status is "not estimable"; with the
    planted modifier the mobility share is reported.

Frame 20: TE-VIM on the Three Charted-Care Contrasts  (2 min)
  - Real-data frame. VTE not bounded away from zero for any policy
    (always-adequate -1.02 x 1e-4, CI -2.33 to +0.29).
  - Every theta_s negative and the same size: dropping ANY group improves
    the out-of-fold fit; a forest fitting noise.
  - "There is no ranking of modifiers to read, and that is the result."

Frame 21: In Code: The SS-B Loop and the Guard  (2 min)
  - Point at step 2: `oof(V[, -g], tau_hat)` trains on the out-of-fold
    tau_hat, never on phi. Point at the last two lines: the guard.
  - Right: the simulated theta_s, planted modifier vs none.

Frame 22: Two Neighbours: TEM-VIP and Permutation Importance  (1 min)
  - TEM-VIP: the slope of tau on one modifier; direction as well as size.
  - Williamson's permutation importance: the same idea for prediction;
    Hooker's extrapolation warning, which 13a will draw.
  - CUT THIS FRAME if running long; it is a pointer.

--- PART 5: EXCURSION EFFECTS AND THE NEGATIVE CONTROL (10 min) ---

Frame 23: Transition - Which daily states respond?  (1 min)

Frame 24: The Causal Excursion Effect, Protocol First  (3 min)
  - beta(s): a per-day log relative risk from observed practice, moderated
    by the morning's state, under an intervention that also prevents
    day-t censoring. Working model beta_0 + beta_1' f(s).
  - Pseudo-outcomes psi_1, psi_0 with the censoring factor on the residual
    only; the orthogonal score; stay-clustered sandwich.
  - "Protocol first": written, adversarially reviewed, frozen, run. The
    amendment (floor of 50 unexposed events) was stated before the re-run.

Frame 25: The Floor, and the Clearest Picture of Confounding by Indication
          *** CRITICAL SLIDE ***  (4 min)
  - Real-data frame. Injury: 16 unexposed events of 915, below the floor;
    not estimable. "Solvable, and meaningless."
  - Death, the negative control: log RR -1.47 (-1.73 to -1.22); RR 0.11 to
    0.15 in every state; steepest on immobile and low-Braden mornings.
  - Say the sentence: "Charting cannot cause survival; dying patients are
    not charted. The same force acts on injury, and no day-level model with
    this exposure can separate it from turning."
  - Read the reading rule at the bottom of the figure once.

Frame 26: Negative Controls as a Method, and the Score in Code  (2 min)
  - What a negative control CAN do (detect residual confounding) and
    CANNOT do (quantify or remove it on the real outcome). Before the
    headline, as a standing check.
  - Code: the two pseudo-outcomes and the score; "the same call with
    Y = death." Blue line: u_strength 0 vs 1 in the simulation.
  - The direction of the misclassification run is a property of the DGP,
    not a law; the guide reports whatever it realises.

--- PART 6: SHAP GROWN UP, RECOMMENDATIONS, CLOSE (8 min) ---

Frame 27: Interaction SHAP, Grown Up  (2 min)
  - Walk the table row by row against 13a: the pair, the scale, the
    object, the validation, the gate, the claim.
  - The line: "Interaction SHAP, grown up: it moved out and got an
    estimand :)" Let them smile; then say it is exactly true.

Frame 28: Recommendations in Order, and the Map  (2 min)
  - Real-data frame. The map is editorial; nothing sits in the upper right.
  - The five recommendations in the report's order: heterogeneity closed
    for this exposure; measure turning delivered; emulate "escalate when
    flagged"; keep the negative control, bite and ESS; reuse the machinery.

Frame 29: Seven Tools, One Question Each  (1 min)
  - Students can read it; say only the order of use: VTE, then TE-VIM or
    TEM-VIP, then RATE; excursion when the question is per day.

Frame 30: Five Takeaways  (2 min)
  - Read the five; end on the key message in the box.

Frame 31: References  (0 min)
  - Skip in class; it is for the PDF.

Frame 32: Close  (1 min)
  - Read the sentence as written: "None of this says turning helps or
    harms anyone. It says the record cannot tell us who it helps, and what
    kind of data could." Then the three arc messages, C1 to C3. Stop.

================================================================================
ANTICIPATED STUDENT QUESTIONS
================================================================================

Q: "Why not just interact A with Braden in the TMLE?"
A: You can, and the report's prespecified subgroups are that (sixteen of
   them, all between -0.15 and +0.86 per 100). An interaction answers "can
   you rank by this one variable" with the first two questions unasked,
   and it inherits the point analysis's bias. TE-VIM asks which variables
   carry variation after asking whether any variation exists.

Q: "Is a causal forest doubly robust?"
A: Its average_treatment_effect is the AIPW mean of the pseudo-outcome, so
   yes for the ATE. The CATE predictions themselves are locally centred
   residual-on-residual fits (the R-learner loss); their consistency needs
   both nuisances to converge at a product rate. The VTE's efficient
   estimator is not doubly robust at all.

Q: "Why were the LMTP nuisances not nested?"
A: The committed LMTP fits were made once, on two folds, as the C2
   estimates; the TE-VIM forests were fitted afterwards on their own five
   folds. Nesting would mean refitting every LMTP world inside every forest
   fold, which the sub-project did not do. The analysis is therefore an
   exploratory score regression and is labelled so everywhere.

Q: "Could the negative control be fixed by conditioning on more?"
A: Conditioning on more of the morning's state is what the moderators do,
   and the association is steepest exactly where acuity is highest. The
   negative control is not something to fix; it is the measurement of what
   the record cannot adjust away. The fix is a different exposure: turning
   delivered.

Q: "If the VTE can be negative, is the method broken?"
A: No. The one-step estimator subtracts an estimated noise term; near the
   null the difference can land below zero. The interval covering zero is
   the honest report, and the guard refuses to divide by it.

Q: "Why is the supported shift not just trimming?"
A: Trimming drops or caps weights after the fact and leaves the estimand
   unnamed. The supported shift changes the intervention itself, before
   any fit, by a rule frozen in advance; what is estimated is the effect of
   that policy. Different estimand, same data.

================================================================================
TIMING GUIDE
================================================================================

Minutes per frame (must sum to 75):
  Part 1:  F1 1, F2 2, F3 1, F4 4, F5 7 ........................ 15
  Part 2:  F6 4, F7 2, F8 3, F9 4, F10 1, F11 1 ................ 15
  Part 3:  F12 1, F13 5, F14 5, F15 2, F16 2 ................... 15
  Part 4:  F17 1, F18 4, F19 2, F20 2, F21 2, F22 1 ............ 12
  Part 5:  F23 1, F24 3, F25 4, F26 2 .......................... 10
  Part 6:  F27 2, F28 2, F29 1, F30 2, F31 0, F32 1 ............  8
  Total ........................................................ 75

If running LONG:
  - Cut Frame 22 (TEM-VIP and permutation importance; a pointer frame)
  - Cut Frame 15's left column to one sentence ("E[D | bite] is
    descriptive") and move on to Frame 16
  - Let students read Frame 29 after class

If running SHORT:
  - Live-run the RATE at Frame 10, then rerun with effect=none and show the
    flat TOC
  - Derive the one-step VTE identity at Frame 18 (expand (phi - mean)^2 -
    (phi - tau_hat)^2 and take the mean)
  - Open the study guide's Exercise 8 (the power calculation) at Frame 20

CRITICAL SLIDES (never skip):
  - Frame 5  (CATE and VTE)
  - Frame 6  (the DR-learner pseudo-outcome; derive it)
  - Frame 9  (point results; read the negative z aloud)
  - Frame 13 (the EIF-regression recipe and the parity check)
  - Frame 14 (bite before response; let the -166 cell sit)
  - Frame 18 (TE-VIM and Algorithm SS-B)
  - Frame 25 (the negative control)
