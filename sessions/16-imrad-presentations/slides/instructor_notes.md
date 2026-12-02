# Session 16: Structuring Causal Studies with IMRAD and Student Presentations

## Instructor Notes (Public Workshop Flow)

### Key Message
"Every credible causal analysis tells an honest story: IMRAD maps directly onto the 8-step Causal Roadmap."

### Pre-Class Checklist
- Slides: `slides/session_16_slides.pdf`
- Write-up template: `guide/writeup_template.pdf` (`guide/writeup_template.tex`)
- Worked base-R demo: `code/anemia_demo.Rmd`
- Student starter kit: `code/anemia_kit.Rmd`

---

### Workshop Flow

1. **Opening & Build-A-Bear Framing (10 min):**
   - Connect Session 15b's Five-Regime Architecture Table and Checkpoints `CP1`–`CP6` to the final communication step.
   - Walk through the Roadmap-to-IMRAD mapping: Introduction covers Steps 1–2 (`Q`), Methods covers Steps 3–7 (`D` and `M`), and Results + Discussion cover Step 8.
2. **Worked Synthetic Briefing (`anemia_demo.Rmd`, 20 min):**
   - Walk through the Framingham-inspired anemia-to-CHD base-R structural causal model (`sim_anemia_chd()`), highlighting how explicit `do(Anemia = 1)` and `do(Anemia = 0)` interventions replace archived `simcausal` while keeping ground truth transparent.
   - Show how stabilized IPTW and standardized G-computation both remove upward confounding from Age, Sex, and CKD, and how an E-value frames the Discussion for real-world observational data.
3. **Briefing Craft & Student Presentations (Remaining Time):**
   - Review the five presentation pitfalls and peer-critique rubric (clarity of Step 1 question, Step 2 DAG defense, Step 4 positivity/pre-trend diagnostics, and Step 7–8 causal-gap honesty).
