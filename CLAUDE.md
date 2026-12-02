# PBHLT 7115: Causal Methods in Public Health (Agent Instructions)

Scope: Applies to the entire `pbhlt-7115` repository across Antigravity, Claude Code, and Codex.

## Single Source of Truth

Before creating, editing, or reviewing any course material, read and follow:
1. [`.agents/skills/causal-methods-course/SKILL.md`](.agents/skills/causal-methods-course/SKILL.md) (mirrored in `.claude/skills/causal-methods-course/SKILL.md`)
2. [`course/curriculum.json`](course/curriculum.json) (canonical 16-week session map, Q-D-M phases, 8-step Causal Navigator tags, and material paths)

## Non-Negotiable Guardrails

1. **Public-Safe Repository Only:** Never commit student records, grades, enrollment codes, homework/exam answer keys, DUA clinical datasets (e.g., row-level MIMIC-IV or unperturbed patient timelines), confidential client decks, commercial textbook/journal PDFs, or local user filesystem paths.
2. **8-Step Causal Navigator Alignment:** Always reference the 8-step Causal Roadmap at `https://navigator.tao-rwd.com` (never the 9-step variant or legacy `roadmap` subdomain).
3. **Single-File Slides & Portable Builds:** One overlay-free Metropolis Beamer `.tex` deck per session (`\setbeamertemplate{footline}{}`, `\IfFileExists` around optional logos). Prefer base-R structural causal models + **Credence** (`https://github.com/andystats/causally-credible`) semi-synthetic cohorts over CRAN-archived `simcausal`.
4. **Prose Standards:** Zero em-dashes in prose; zero "Not X, but Y" negation formulas; zero AI-tell buzzwords; label simulated vs. empirical numbers explicitly.
5. **Mandatory Verification Gate:** Run `python -m unittest discover -s tools/tests -v` and `python tools/validate_public_repo.py --require-manifest` before finalizing any task.
