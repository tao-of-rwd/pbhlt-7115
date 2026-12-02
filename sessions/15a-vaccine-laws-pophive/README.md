# Session 15a: Right Data, Clever Identifiability, and the Unit of Analysis (PopHIVE + MCP)

**Course:** PBHLT 7115 · Causal Methods in Public Health  
**Week:** 15, Session a  
**Q-D-M Phases:** Query (`Q`), Data (`D`), Model (`M`)  
**8-Step Causal Roadmap:** Steps 1, 2, 3, 4, 5, 6, 7, 8 ([Causal Navigator](https://navigator.tao-rwd.com))  
**Living Study Checkpoint:** **Checkpoint 6 (`CP6`)** · Full 8-Step Audit, Policy/Panel Design Contrast, and IMRAD Export  
**Unit of Analysis:** 50-state jurisdiction panel (`2009–2025` CDC SchoolVaxView via Yale PopHIVE, `DOI: 10.5281/zenodo.17345935`)

---

## Key Message

> "When policy acts on 50 states rather than 50,000 independent patients, credibility comes from getting granular data, respecting the unit of analysis, and designing sharp falsification checks."

---

## Session Overview

Following Interrupted Time Series and Regression Discontinuity (Session 14a) and Difference-in-Differences (Session 14b), this session addresses a central architectural question in public-health causal inference: **when policy acts on entire jurisdictions, why do econometric panel designs (`sunab` staggered DiD, Triple-Differences, and exact Fisher permutation) outperform individual-level estimators such as IPW, G-computation, or TMLE?**

Using 17 school years (`2009–2025`) of harmonized kindergarten immunization and exemption streams from Yale School of Public Health's **PopHIVE** platform (`DOI: 10.5281/zenodo.17345935`), students evaluate U.S. state repeals of non-medical vaccine exemptions: California (`SB 277`, 2016; `SB 276`, 2021), New York (`S2994A`, 2019), Maine (`LD 798`, 2021), Connecticut (`HB 6423`, 2021/22), and Washington's **MMR-only** repeal (`HB 1638`, 2019). Unpacking non-medical vs. medical strata exposes behavioral substitution ("squeezing the balloon"), while Sun and Abraham cohort event studies, exact Fisher randomization inference, and within-child DTaP negative-control Triple-Differences isolate causal policy effects transparently.

---

## Learning Objectives

By the end of this session, students will be able to:

1. Explain why jurisdiction-level policy assignment ($N \approx 50$, $G_1 = 4$, herd-immunity interference, and unmeasured state culture $U_s$) favors panel quasi-experiments over individual-level cross-sectional TMLE.
2. Audit live Parquet streams from Yale PopHIVE in R (`{nanoparquet}`), diagnose schema and reshaping traps (`id_cols` splits, `"NReq"` strings, cluster vs. census coverage, statutory phase-in), and uncover personal-to-medical exemption substitution ("squeezing the balloon") in California and Maine vs. New York.
3. Implement Sun and Abraham interaction-weighted staggered event studies (`fixest::sunab`) paired with exact Fisher permutation inference for small numbers of treated states ($G_1 = 4$).
4. Exploit Washington's 2019 MMR-only repeal with within-child kindergarten DTaP as a negative-control outcome (Triple-Difference), connect PopHIVE + Causal Navigator MCP servers, and complete **Checkpoint 6 (`CP6`)**.

---

## Checkpoint 6 (`CP6`): Full 8-Step Audit & Policy Contrast

Before Session 15b's design studio and Week 16's IMRAD briefings, log **Checkpoint 6 (`CP6`)** in [Causal Navigator](https://navigator.tao-rwd.com) (or [`course/navigator-checkpoints/causal_roadmap_study_record.md`](../../course/navigator-checkpoints/causal_roadmap_study_record.md)):

1. Verify that Steps 1 through 8 are populated with explicit distinction between your causal estimand, statistical estimand, and causal gap.
2. Confirm that your chosen estimator matches the **unit of treatment assignment** and interference structure (contrasting individual longitudinal estimators against jurisdiction panel designs).
3. Record provenance, DOI attribution, and measurement caveats in Step 3, and document your Step 7 sensitivity or falsification check (E-value, `sensemakr`, learner dispersion, negative-control outcome, or exact permutation).

---

## Materials

| Resource | Path | Description |
|---|---|---|
| Slides (PDF) | [`slides/session_15a_slides.pdf`](slides/session_15a_slides.pdf) | Metropolis Beamer slide deck with live PopHIVE figures and `CP6` |
| Slides source (LaTeX) | [`slides/session_15a_slides.tex`](slides/session_15a_slides.tex) | Portable LaTeX Beamer source |
| Instructor notes | [`slides/instructor_notes.md`](slides/instructor_notes.md) | Public-safe pacing and discussion guide |
| Study guide (PDF) | [`guide/session_15a_guide.pdf`](guide/session_15a_guide.pdf) | Two-page reference sheet on unit of analysis, `sunab`, Fisher RI, and DDD |
| R companion (Rmd) | [`code/session_15a_vaccine_laws_pophive.Rmd`](code/session_15a_vaccine_laws_pophive.Rmd) | Live PopHIVE Parquet workflow (`nanoparquet` + `fixest`) |
| Knitted companion (HTML) | [`code/session_15a_vaccine_laws_pophive.html`](code/session_15a_vaccine_laws_pophive.html) | Standalone rendered HTML output |
| MCP & Utah Flu Guide | [`mcp-guide/POPHIVE_MCP_SETUP_AND_NOTES.md`](mcp-guide/POPHIVE_MCP_SETUP_AND_NOTES.md) | Zero-key PopHIVE + Navigator MCP setup and Utah influenza lead-lag case study |
| Reproducible Flu Scripts | [`mcp-guide/assets_and_scripts/`](mcp-guide/assets_and_scripts/) | `reproduce_utah_flu.R`, `reproduce_lead_lag_ccf.R`, `5-gganimate-lead-lag.R`, and plots/GIFs |

---

## Connecting to PopHIVE MCP (Zero API Keys Required)

Any MCP-compatible AI client can query PopHIVE's open surveillance server (`https://mcp.pophive.org/mcp`; documentation at <https://www.pophive.org/ai-access>):

- **Google Antigravity (`~/.gemini/config/mcp_config.json`):**
  ```json
  { "mcpServers": { "pophive": { "serverUrl": "https://mcp.pophive.org/mcp" } } }
  ```
- **Claude Web / Desktop:** Click `+` -> **Add connector** -> search **"PopHIVE"**.
- **Claude Code CLI:** `claude mcp add --scope user --transport http pophive https://mcp.pophive.org/mcp`
- **Cursor (`~/.cursor/mcp.json`):** `{ "mcpServers": { "pophive": { "url": "https://mcp.pophive.org/mcp" } } }`
- **Dual-MCP with Causal Navigator:** Pair with `https://api.tao-rwd.com/api/copilot/mcp` (<https://navigator.tao-rwd.com/connect>) to record Step 3 and Step 4 caveats directly into your study record.

---

## Running the Code

```r
install.packages(c("nanoparquet", "tidyverse", "fixest", "knitr", "rmarkdown"))
rmarkdown::render("sessions/15a-vaccine-laws-pophive/code/session_15a_vaccine_laws_pophive.Rmd")
```

---

## Data Attribution

CDC SchoolVaxView kindergarten vaccination and exemption records and respiratory surveillance streams obtained via **PopHIVE**, Yale School of Public Health (`DOI: 10.5281/zenodo.17345935`, <https://www.pophive.org>). Upstream data providers retain their own terms.
