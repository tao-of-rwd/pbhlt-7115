# PopHIVE MCP Setup Guide, Epistemic Guardrails, & Utah Flu Case Study

**Course:** PBHLT 7115 · Causal Methods in Public Health (Session 15a, Spring 2027)  
**Official PopHIVE AI Access Documentation:** <https://www.pophive.org/ai-access>  
**MCP Endpoint (Zero API Keys, Logins, or Accounts Required):** `https://mcp.pophive.org/mcp`

---

## 1. One-Minute MCP Setup Across Clients

The **Model Context Protocol (MCP)** acts as a standardized connector allowing AI assistants to query harmonized public-health surveillance streams and structured causal study tools directly rather than guessing numbers from training memory.

### A. Google Antigravity (Gemini)
Open `~/.gemini/config/mcp_config.json` (or click `...` -> **MCP Servers** -> **Manage MCP Servers** -> **View raw config**) and add:

```json
{
  "mcpServers": {
    "pophive": {
      "serverUrl": "https://mcp.pophive.org/mcp"
    }
  }
}
```

### B. Claude Web, Claude Desktop, & Claude Code CLI
- **Claude web / desktop:** Click `+` -> **Add connector** -> **Browse connectors** -> search **"PopHIVE"** (or add custom remote MCP `https://mcp.pophive.org/mcp`).
- **Claude Code CLI:**
  ```bash
  claude mcp add --scope user --transport http pophive https://mcp.pophive.org/mcp
  ```

### C. Cursor / VS Code / ChatGPT / Codex
- **Cursor (`~/.cursor/mcp.json`):**
  ```json
  {
    "mcpServers": {
      "pophive": {
        "url": "https://mcp.pophive.org/mcp"
      }
    }
  }
  ```
- **ChatGPT (Developer Mode -> Plugins -> `+`):**
  - Server URL: `https://mcp.pophive.org/mcp`
  - Authentication: `None`
- **Codex CLI:**
  ```bash
  codex mcp add pophive --url https://mcp.pophive.org/mcp
  ```

### D. Optional Dual-MCP Pairing with Causal Navigator
To build a structured 8-step Causal Roadmap study alongside live surveillance streams in the same conversation, connect **Causal Navigator** alongside PopHIVE (instructions at <https://navigator.tao-rwd.com/connect>):
- **Causal Navigator MCP URL:** `https://api.tao-rwd.com/api/copilot/mcp` (uses your Navigator account OAuth consent).

---

## 2. How PopHIVE's Two-Tier Design Enforces Epidemiological Rigor

1. **Tier 1: Six Pre-Verified Verdict Tools (`get_overview`, `get_current_status`, `get_trend`, `get_map`, `compare`, `get_coverage`):**
   - Returns a server-computed `evidence` block and mandatory `caveats` (such as preliminary 2-week reporting lags in NSSP/NHSN, clinical vs. shedding delays, and explicit reminders that correlation reflects **Ladder Rung 1 co-movement** rather than causal intervention).
   - The language model relays verified rates without improvising arithmetic.
2. **Tier 2 & 3: `get_data` Raw-Data Gateway & Public GitHub Parquet:**
   - Returns exact schemas, `default_filters`, `caveats`, and the zero-auth `provenance.data_url` on `https://raw.githubusercontent.com/PopHIVE/Ingest/main/data/...` so you can audit and run custom causal or time-series code directly in R (`{nanoparquet}`) or Python (`pandas`).

### Starter Prompts Worth Trying Once Connected

- **Session 15a (Vaccine Exemption Laws):**
  - *"How have kindergarten vaccine exemptions changed nationally and in California, New York, Maine, Connecticut, and Utah? Give me the raw PopHIVE Parquet URL so I can unpack medical vs. personal exemptions in R."*
  - *"Compare kindergarten MMR and DTaP vaccination coverage in Washington state before and after 2019."*
- **Multi-Source Surveillance & Selection Bias:**
  - *"Is flu rising in Utah right now, and do wastewater and ED visits agree?"*
  - *"Do wastewater, Epic Cosmos, and CDC ED visits agree on RSV and flu in [your state] over the past 12 weeks?"*
  - *"Compare diabetes prevalence in Epic Cosmos vs BRFSS across states: what selection or reporting differences could explain the gap?"*
  - *"Give me runnable R code using the raw PopHIVE Parquet file so I can audit and reproduce every number in this table myself."*

---

## 3. Bonus Case Study: Why Smoothed Curves Inflate $r$ (Utah Influenza Lead-Lag Analysis)

This case study (with companion scripts and animations in [`assets_and_scripts/`](./assets_and_scripts/)) serves as a compact companion on **Ladder Rung 1 vs. Rung 2**, **common-trend correlation inflation**, and **latent common-cause DAGs**:

1. **The Rung-1 Snapshot (through Nov 14, 2026):**
   - 6 of 7 Utah influenza streams rose together over 4 weeks (CDC NSSP ED visits `0.58% -> 2.43%`; Epic Cosmos ED up to `1.97%`; CDC NWSS wastewater `1.82 -> 6.61 WVAL`; NHSN hospital admissions `28.5 -> 117`).
   - Across a 12-week smoothed autumn ramp, Utah wastewater (CDC NWSS) and ED visits (CDC NSSP) correlate at **$r = 0.996$** (with Utah ranked `#14 of 48` on ED share and `#13 of 45` on wastewater).
2. **Why 3-Week Smoothing Across a Seasonal Ramp Inflates $r$ (and How to Check Properly in R):**
   - Correlating two 3-week smoothed series over a shared seasonal climb inflates $r$ and can manufacture multi-week lag artifacts.
   - Pulling all 104 unsuppressed weeks (`Nov 2024 to Nov 2026`) from `flu_overall_trends.parquet`, taking **unsmoothed first differences** ($\Delta y_t = y_t - y_{t-1}$, $n = 103$), and computing cross-correlations across lags $k = -4$ to $+4$ weeks (`reproduce_lead_lag_ccf.R` & `5-gganimate-lead-lag.R`):
     - **Utah unsmoothed $\Delta y_t$:** $r$ moderates to **$r = 0.69$ ($p < 0.0001$) at lag $0\text{w}$** and **$r = 0.54$ at lag $+1\text{w}$** (wastewater leading ED by 1 week; active-season log-growth reaches $r = 0.75$ at $0\text{w}$ and $0.64$ at $+1\text{w}$). Beyond $\pm 2$ weeks, $|r| \le 0.22$ (noise).
     - **Across 48 states + DC (49 jurisdictions):** 44 of 49 peak tightly inside $[-1\text{w}, +1\text{w}]$ on unsmoothed weekly changes (median $r = 0.45$ at lag $0\text{w}$, near zero by $\pm 2\text{w}$).
     - **Clinical severity cascade on unsmoothed $\Delta y_t$:** CDC NSSP ED vs. Epic Cosmos ED agree at **$r = 0.96$ ($0\text{w}$)**, and ED visits lead NHSN hospital admissions by **$+1\text{w}$ at $r = 0.78$**.
3. **The Causal DAG Lesson:**
   - Unobserved community infection incidence $I_t$ acts as a **latent common cause** ($I_t \to W_t$ immediately via viral shedding; $I_t \to E_t$ after symptom progression; $I_t \to H_{t+1}$ after clinical decompensation). Intervening on the sewer sensor $do(W_t = 0)$ leaves hospitalizations unchanged.

---

## 4. Reproducible Assets in `assets_and_scripts/`

| File | Description |
|---|---|
| [`reproduce_utah_flu.R`](./assets_and_scripts/reproduce_utah_flu.R) | 4-step `{nanoparquet}` verification of Utah influenza figures across PopHIVE streams |
| [`reproduce_lead_lag_ccf.R`](./assets_and_scripts/reproduce_lead_lag_ccf.R) | Unsmoothed first-difference ($\Delta y_t$) cross-correlation check ($k = -4$ to $+4$ weeks) |
| [`5-gganimate-lead-lag.R`](./assets_and_scripts/5-gganimate-lead-lag.R) | Full `{gganimate}` + `{gifski}` sliding lead-lag animation and 9-lag facet script |
| [`pophive_mcp_walkthrough.gif`](./assets_and_scripts/pophive_mcp_walkthrough.gif) | Screen walkthrough of connecting and querying PopHIVE MCP |
| [`pophive_us_utah_flu_map.png`](./assets_and_scripts/pophive_us_utah_flu_map.png) | National + Utah multi-signal influenza snapshot |
| [`pophive_lead_lag_static_summary.png`](./assets_and_scripts/pophive_lead_lag_static_summary.png) | Static summary of de-trended lead-lag correlations |
| [`pophive_lead_lag_walkthrough.gif`](./assets_and_scripts/pophive_lead_lag_walkthrough.gif) | Walkthrough animation of the lead-lag analysis |
| [`utah_lead_lag.gif`](./assets_and_scripts/utah_lead_lag.gif) | Rendered `{gganimate}` sliding lag comparison (`-4w` to `+4w`) |

---

*Data Attribution: CDC NHSN, CDC NSSP, CDC NSSP Commercial Lab, CDC NWSS, CDC RespNET, CDC SchoolVaxView, CDC NIS, Delphi, and Epic Cosmos data via PopHIVE, Yale School of Public Health (`DOI: 10.5281/zenodo.17345935`); Epic Cosmos attributed to Epic Cosmos.*
