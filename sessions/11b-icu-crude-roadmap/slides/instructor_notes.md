================================================================================
  CLINICAL ARC C1 INSTRUCTOR NOTES
  Crude Effects and the Causal Roadmap, on a Real ICU Question
  PBHLT 7115 - Causal Methods in Public Health, Spring 2027
================================================================================

KEY MESSAGE (say it on frame 5, frame 24 and frame 30):
  "A crude effect is a fact about who got the care, not about what the care did."

BEFORE-CLASS CHECKLIST
----------------------
[ ] Build the deck from sessions/11b-icu-crude-roadmap/slides:
      BIBINPUTS=../../clinical-arc-shared: latexmk -pdf -interaction=nonstopmode -halt-on-error -outdir=build session_11b_slides.tex
[ ] Confirm figures/full/numbers_L1.tex exists and no slide prints "TBD"
    (grep -c TBD build/session_11b_slides.pdf must be 0; if not, run the L1 script in
    full mode first: cd ../R && Rscript L1_crude_roadmap.R full)
[ ] Confirm the four script figures in figures/full/ are real plots, not the
    grey Phase 0 placeholders
[ ] Open code/L1_crude_roadmap.R in RStudio; test "Rscript L1_crude_roadmap.R smoke"
    (under 1 minute) in case there is time to run it live at frame 21
[ ] Test-render frames 8, 9, 16 and 19 on the projector (the real DAG, the
    TikZ DAG, the Braden panels and the showdown have small footer text)
[ ] Have the whiteboard ready for the two back-door paths (frame 9) and the
    cover-then-reveal on the showdown (frame 19: cover the lab-draw points)
[ ] Print a few copies of the study guide; the in-class exercise (frame 28)
    works best on paper
[ ] Re-read the guardrail: on real-data frames nothing says turning helps or
    harms anyone. Every real-data frame carries the grey caveat line; point to
    it once (frame 8) and then let it sit.
[ ] Note: metropolis inserts a section title page before each of the five
    parts (38 PDF pages for 32 frames); they are not counted below, as in 8a.

OVERALL STRUCTURE
-----------------
Total: 75 minutes of content (no separate buffer; frame 28 is the slack)

  Part 1: The Question and the Patients ................ Frames 1-5    (10 min)
  Part 2: Roadmap Steps 1-5, on Turning ................ Frames 6-14   (25 min)
  Part 3: Crude Effects: Who Gets Turned, the Showdown . Frames 15-22  (20 min)
  Part 4: What a Crude Effect Can and Cannot Say ....... Frames 23-29  (15 min)
  Close ................................................ Frames 30-32  (5 min)

================================================================================
FRAME-BY-FRAME NOTES
================================================================================

--- PART 1: THE QUESTION AND THE PATIENTS (10 min) ---

Frame 1: Title slide (1 min)
  - "Clinical Arc, session one of three. Same ICU question all the way through."
  - Say once what the arc is: one real research question (the owner's
    repositioning report on MIMIC-IV) carried through the roadmap (today),
    the estimators (C2), and heterogeneity (C3).

Frame 2: Where We've Been, and What Is New Today (2 min)
  - Timeline: 3a (roadmap) is highlighted; 5b-8a are the estimators on
    synthetic examples; C1 is today.
  - Say exactly: "This is an applied review of 3a with one new idea:
    measurement as a node in the DAG."
  - Forward pointers, briefly: C2 = 6b and 8a on this question; C3 = who
    responds. Do not expand.

Frame 3: Transition, "Does turning protect?" (1 min)
  - Pause. Ask for a show of hands: who believes q2h turning prevents pressure
    injury? (Most will.) "Hold that belief; nothing today will test it. Today
    is about what the record can and cannot say."

Frame 4: Two Stylized Patients (3 min)
  - SAY ALOUD: "These two are composites, described in prose. They are not
    patient records." (The report has two real pseudonymized stays; the
    deck does not use them.)
  - Walk Hector then Lisa. End on the yellow box: compare them naively and
    turning causes injuries.
  - "That absurdity is the whole problem in miniature."

Frame 5: Intensity of Care Is a Readout of Risk Before It Is a Treatment (3 min)
  - The arc's thesis. Read it twice.
  - Three columns = three sessions. Point at each for ten seconds.
  - Say the key message for the first time. It returns on 24 and 30.

--- PART 2: ROADMAP STEPS 1-5, ON TURNING (25 min) ---

Frame 6: Step 1: The Question, Stated So It Can Fail (3 min)
  - Population / exposure / outcome / contrast. Students have seen this
    template in 3a; the point is to fill it with something real.
  - The landmark at hour 48: exposure window closed before follow-up starts.
    Name immortal time (Suissa 2008) and move on; it returns in Q&A.
  - "Why 'regular'?": nurses do not turn or not turn; they keep a schedule or
    lapse. The three codings on frame 13 are three ways to say "regular."

Frame 7: Step 1, in Target-Trial Form (3 min)
  - Seven elements (Hernan and Robins 2016); the seventh is "Analysis plan
    (and adherence monitoring)", the same wording as the exercise on frame 28.
    Read the two red rows aloud.
  - "Assignment and adherence are both known to us only through what a nurse
    wrote down." This is the sentence the in-class exercise (frame 28) reuses.

Frame 8: Step 2: The Causal Model  *** CRITICAL SLIDE ***  (4 min)
  - SPEND 4 MINUTES. This is the report's own DAG, committed figure.
  - Read it left to right as the bullets do: severity -> perceived risk ->
    turning -> pressure -> injury; severity -> tolerance -> injury.
  - Then the teal arrows: "The database sees the charted record. The
    exposure of interest is turning. These are different nodes."
  - Dashed boxes are latent: severity, turning delivered, pressure, charting
    practice. Solid: Braden, the chart, the injury. "Count the solid boxes.
    Three. That is what MIMIC-IV holds about this question."
  - Point at the grey caveat line once: "That line is on every real-data
    frame in this arc. It is not a disclaimer; it is the finding."

Frame 9: Two Confounding Paths and One Measurement Step (3 min)
  - TikZ redraw of frame 8 with the paths coloured. Trace Path 1 (indication)
    and Path 2 (documentation tracks acuity) on the board.
  - Yellow box: "Severity enters the record twice." Say it slowly; it is the
    sentence students quote back in C2.
  - The dashed blue arrow U -> A is differential misclassification, which is
    the next frame.

Frame 10: Charting Is Not Turning (3 min)
  - Sensitivity and specificity of the chart as a measurement of turning.
  - Non-differential: contrast on A pulled toward the null. Differential:
    either direction, and no sample size fixes it.
  - Piccininni 2020: draw the measurement as its own node and the conclusion
    is forced. "Adjustment can close the back-door paths into A. It cannot
    turn A into T."
  - Yellow box: "It records that a nurse wrote 'Left Side' at 14:00."

Frame 11: Step 5: Define the Statistical Estimand, and the One the Data Can Reach (2 min)
  - Three quantities: psi_T (want: a potential-outcome contrast on turning
    delivered), psi_A (what a perfect adjustment on the chart recovers: the
    g-formula functional on A, an ADJUSTED ASSOCIATION, not a causal contrast,
    because a chart entry has no causal path to injury), RD_crude (have).
  - Two gaps, two remedies: confounding (adjustment, C2) and the measurement
    step (no adjustment). Keep the subscripts T and A on the board for the
    rest of the session.

Frame 12: Step 3: Consider the Observed Data (2 min)
  - Numbers to say: 31,224 stays, 1,562 injuries, 97,904 patient-days, 36
    covariates, 17 flowsheet items.
  - The drumbeat in one sentence: median 2.0 h between chartings, 08:00 and
    20:00 peaks, 99.8% of eligible stays. "The q2h culture is real, on paper."
    The regularity figure itself is in the study guide; do not linger.

Frame 13: Three Codings of One Exposure (1 min)
  - Three A's, three psi_A's, none of them T. The strict coding is rare "for
    a reason" (it is the one most tied to perceived risk; frame 14 picks this
    up as positivity).

Frame 14: Step 4: Assess Identifiability, Assumption by Assumption  *** CRITICAL SLIDE ***  (4 min)
  - SPEND 4 MINUTES. The three assumptions are stated for turning delivered
    T; the third row shows what happens when the charted A stands in for T:
    consistency breaks, the same functional on A is psi_A (an adjusted
    association), and psi_A != psi_T. Same split as frame 29's table.
  - Exchangeability: W must carry what the nurse saw. "36 covariates is the
    report's attempt. Whatever was seen and not charted is U."
  - Positivity: strict coding, propensities to 0.003 (a C2 preview; do not
    show the TMLE numbers today).
  - Consistency: holds for A as "the chart reads a," which is not the
    intervention anyone cares about. For turning it is the causal gap.
  - Yellow box: identification is a statement about psi_A. "The roadmap
    cannot get us to psi_T from this record. It can tell us exactly where it
    stops." That is the best thing a roadmap does.

--- PART 3: CRUDE EFFECTS: WHO GETS TURNED, AND THE SHOWDOWN (20 min) ---

Frame 15: Transition, "Who gets turned?" (1 min)
  - "Before any contrast, look at the allocation." This is check 2 of the
    study guide's five-check box.

Frame 16: The Confounding Engine  *** CRITICAL SLIDE ***  (4 min)
  - SPEND 4 MINUTES. Left panel: who is charted most, by Braden group. Right
    panel: injuries per 1,000 patient-days after hour 48.
  - Numbers to say: 49% vs 28% in the most-charted tertile; gaps over 6 h in
    44% of mild vs 24% of high risk; Turns by Self 81% vs 19%.
  - "Nurses' judgment is visible in the record, and it is well calibrated."
    Then: "Severity enters the record twice" (frame 9), now with numbers.
  - Caveat line: the exposure is the charted record. Say nothing about what
    turning does.

Frame 17: The Device Example (2 min)
  - 47% vs 33% carry a device; within every Braden group, device-charted
    patients have about twice the injury rate (27.6 vs 13.9 per 1,000
    patient-days at high risk).
  - Yellow box, read verbatim: "Nobody believes the Mepilex causes the
    injury. The Mepilex finds the patients the nurses were right to worry
    about." This is confounding by indication in its purest form.

Frame 18: The Crude Risk Differences (3 min)
  - Transcribed from the committed estimates table. Say the three RDs:
    +1.75, +2.72, +2.86 per 100. Positive = more documented repositioning,
    more injuries.
  - The "adjusted" column says C2. Do not fill it in. If asked, "C2."
  - "Frames 16 and 17 predicted this before any outcome was tabulated."
  - Ask the room: what is this a fact about? Answer: who got the care.

Frame 19: The Showdown  *** CRITICAL SLIDE ***  (4 min)
  - COVER-THEN-REVEAL: cover the teal (lab-draw) points and show only the
    navy position-charting gradient: 1.4x, 1.1x, 0.9x. "Flat-ish."
  - Ask: "If documentation intensity is just a readout of risk, what should
    the same contrast on lab draws look like?" Take two answers.
  - Reveal: 3.7x, 2.6x, 2.1x. Same cohort, same strata, same hours.
  - "Measurement runs hot, repositioning runs flat." Let it sit.
  - Caveat line again; the figure's own footer says descriptive.

Frame 20: Reading the Showdown (2 min)
  - Measurement density is the hot wire; the AJCC model found the same from
    the prediction side (top predictors are measurement counts).
  - The playful line is on the slide ("shock Team Whirlybird to her very
    core :)"); say it with a smile and move on.
  - Then the bridge to C2, said aloud (it is not on the slide): "Hold the
    thought: adjustment on these 36 covariates removes most of the crude
    excess, and nothing protective is left. That is C2."

Frame 21: A Simulated ICU Where Turning Helps (2 min)
  - Code mirrors the script: sim_icu(), to_point(), the crude 2x2, the
    Mantel-Haenszel RISK ratio by hand (the script's mh(); say aloud that
    mantelhaen.test() would return a common ODDS ratio, which is not what
    \LoneMHRR is), g-computation by hand, stabilised IPW with the Hajek
    formula beside it.
  - The green line at the bottom is the ORACLE: the T truth intervenes on
    T_1; the A value is the oracle ADJUSTED ASSOCIATION for the charted
    exposure, a stay-level Monte Carlo of the attenuation identity
    (PPV_W + NPV_W - 1)(Q1_W - Q0_W). Neither comes from an estimator.
  - If running short, switch to RStudio and run the smoke mode live here
    (under one minute); otherwise point to the guide's R workflow.

Frame 22: Simulated Truth Versus the Chart (2 min)
  - SAY ALOUD: "Simulated truth is a teaching device. The simulation was
    built so that turning helps; the real data make no such claim."
  - Left: estimators vs truth. Middle: the simulated engine. Right: the
    simulated showdown. Both reproduce the real pattern by construction.
  - Read the table in one breath: crude on A has the wrong sign; stratifying
    moves it; g-computation and IPW recover the oracle adjusted association
    for A (the dashed line), not the T truth (the solid line).
  - Every number on this frame is blue (simulated estimate) or green
    (simulated truth). Say why the colours exist.

--- PART 4: WHAT A CRUDE EFFECT CAN AND CANNOT SAY (15 min) ---

Frame 23: Transition, "What can a crude effect say?" (1 min)
  - "More than nothing, less than you were told."

Frame 24: What It Can Say, and What It Cannot (2 min)
  - Left column is the honest defence of descriptive work: direction of
    indication, calibrated judgment, documentation is prognostic, the sign of
    the bias to remove.
  - Right column: nothing about turning in either direction; nothing about
    who benefits (C3); nothing about a q2h policy versus observed care (C2).
  - Key message, second time.

Frame 25: Measurement as Signal, Measurement as Treatment (2 min)
  - The grant-facing line: the same column can be an excellent predictor and
    a useless exposure; which it is depends on the question, not the column.
  - CUT THIS FRAME if running long; the guide carries it.

Frame 26: Step 7 Preview: Sensitivity Analysis and Negative Controls (2 min)
  - Lipsitch 2010 in one sentence; next-day death as the turning control.
  - The report's number: about one eighth the next-day mortality after an
    adequately charted day, "which charting cannot cause." That is
    confounding by indication measured in full; C3 returns to it.
  - Simulated line (blue): g-computation RD at u_strength 0 vs 1. "Same
    patients, two worlds, and nothing observed tells them apart."
  - Yellow box: a negative control does not fix confounding; it tells you
    whether you are allowed to believe you fixed it.

Frame 27: Step 8: Interpretation, Written Before the Estimate (1 min)
  - Four sentences, read as written. The fourth is C2's key message arriving
    early: "The record audits the process, not the protection."
  - "Adjustment can change the number; it cannot change what the number is
    about."

Frame 28: In-Class Exercise (5 min)
  - Pairs, prophylactic device versus none, seven elements, circle the one
    the record cannot fill. Walk the room.
  - Debrief: most pairs circle assignment; accept strategies ("device
    charted" is a note, not a protocol) as well. Tie back to frame 7.
  - This is the slack in the session: 5 minutes nominal, 8 if the earlier
    parts ran short, 3 if they ran long.

Frame 29: Crude, Adjusted, Causal: Three Different Sentences (2 min)
  - Three columns, three sentences. The adjusted column is C2's; the causal
    column "needs a different measurement, not a different estimator."
  - If running long, hand this to the guide (it is reproduced there).

--- CLOSE (5 min) ---

Frame 30: Five Takeaways (3 min)
  - Read the five. Restate the key message (third time). The caveat line is
    on this frame and the next because both restate real-data results.
  - "Before C2: guide exercises 1-4, and run the L1 script in smoke mode."

Frame 31: Next: the Same Question, Three More Times (2 min)
  - C2: TMLE on the point contrast, then LTMLE and LMTP day by day.
  - C3: who responds; 12b and 13a are forward pointers ("you will meet SHAP in
    13a; C3 is where it is going"). 11a (CCW) is the clinical route to the
    same longitudinal estimand.
  - The two numbers to carry into C2 are on the slide (blue and green).

Frame 32: References (0 min)
  - Leave up during questions. Readings for C2: Hernan and Robins (2020)
    chapters on the g-formula and target trials; Petersen and van der Laan
    (2014) roadmap; Lipsitch (2010) negative controls.

================================================================================
ANTICIPATED STUDENT QUESTIONS
================================================================================

Q: "Why not just adjust for Braden and be done?"
A: Braden is one coarse readout of what the nurse saw. The engine on frame
   16 runs WITHIN Braden groups: 49% vs 28% most-charted is already
   stratified. The report adjusts for 36 covariates (C2) and still ends on
   the null, which is the story. And no adjustment closes the measurement
   step: A is still the chart, not the turning.

Q: "Is a lab draw itself harmful? The 3.7x looks like a cause."
A: No. A lab draw is a marker of attention and acuity; the figure is
   descriptive and its own footer says so. The showdown is a comparison of
   two documentation intensities as SIGNALS of risk, not as treatments
   (frame 25). The same logic that forbids reading the position-charting RD
   as harm forbids reading the lab-draw ratio as harm.

Q: "Why landmark at 48 hours? Why not use the whole stay?"
A: Immortal time (Suissa 2008). If exposure is summarised over a window that
   overlaps follow-up, a patient who is discharged or dies early cannot
   accumulate "regular" charting, and survival gets booked as exposure. The
   landmark closes the window before follow-up starts. The price is that
   turning is frozen at hour 48; C2's longitudinal design pays that price
   back.

Q: "Can't we get turning delivered from the Turn item (Side to Side, Logroll)?"
A: That item is also a nurse's note. It is a better proxy for the act than
   Position alone, and it carries "Turns by Self," but it is still the record.
   The gap between A and T is a measurement problem that needs a different
   instrument (observation, sensors, a trial), not a different column.

Q: "If the crude RD is positive and adjustment moves it to the null, doesn't
    that prove turning does nothing?"
A: No, on two counts. The estimate is about the charted exposure, not
   turning delivered; and "on the null" with a confidence interval is not
   "zero." What C2 will say is narrower: no detectable marginal effect of
   charted regular repositioning, under every coding tried. Frame 27 wrote
   that sentence in advance.

Q: "The simulation says turning helps. Isn't that smuggling in the answer?"
A: The simulation is a teaching device with a known truth, so that
   estimators can be checked against it. It was built to help only on
   immobile days (a C3 point). It does not say anything about the real ICU;
   that is why every simulated number is blue or green on the slides.

================================================================================
TIMING GUIDE
================================================================================

Per-frame minutes (sum = 75):

  Part 1 (10): F1 1 | F2 2 | F3 1 | F4 3 | F5 3
  Part 2 (25): F6 3 | F7 3 | F8 4 | F9 3 | F10 3 | F11 2 | F12 2 | F13 1 | F14 4
  Part 3 (20): F15 1 | F16 4 | F17 2 | F18 3 | F19 4 | F20 2 | F21 2 | F22 2
  Part 4 (15): F23 1 | F24 2 | F25 2 | F26 2 | F27 1 | F28 5 | F29 2
  Close  (5):  F30 3 | F31 2 | F32 0

If running LONG (>75 min):
  - Cut frame 25 (measurement as signal vs treatment); the guide carries it
  - Compress frame 12 to the four cohort numbers (skip the drumbeat bullets)
  - Hand frame 29 (comparison table) to the guide
  - Shorten the in-class exercise (frame 28) to 3 minutes with a show of hands

If running SHORT (<70 min):
  - Live-run code/L1_crude_roadmap.R in smoke mode at frame 21 (under a minute)
    and read the printed truths against the table on frame 22
  - Extend the showdown discussion (frame 19) with a third round of "what
    else would run hot?" (ventilation hours, vasopressor days)
  - Let the in-class exercise run to 8 minutes

CRITICAL SLIDES (never skip):
  - Frame 8 (the real DAG: measurement as a node)
  - Frame 14 (identifiability, assumption by assumption)
  - Frame 16 (the confounding engine)
  - Frame 19 (the showdown, cover-then-reveal)
