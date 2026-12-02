// PBHLT 7115 · Tao of RWD Open Courseware Hub
// Loads course/curriculum.json over HTTP(S) and falls back cleanly to #curriculum-fallback over file://.

(function () {
  if (window.__PBHLT_HUB_BOOTED__) return;
  window.__PBHLT_HUB_BOOTED__ = true;

  const KIND_LABELS = {
    slides: "Slides",
    guide: "Study guide",
    notebook: "Notebook",
    app: "Interactive",
    homework: "Homework",
    handout: "Handout",
    reading: "Reading",
  };

  const state = {
    data: null,
    selectedStep: null,   // 1..8 or null
    selectedQdm: "ALL",   // "ALL" | "Q" | "D" | "M"
    formatFilter: "all",  // "all" | "lecture" | "lab" | "workshop" | "checkpoint" | "app" | "homework"
    query: "",
  };

  function escapeHtml(value) {
    return String(value ?? "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#39;");
  }

  async function loadCurriculum() {
    if (window.location.protocol !== "file:") {
      try {
        const res = await fetch("./course/curriculum.json", { cache: "no-cache" });
        if (res.ok) {
          return await res.json();
        }
      } catch (_err) {
        // Fall through to embedded JSON script block
      }
    }
    const fallbackEl = document.getElementById("curriculum-fallback");
    if (fallbackEl && fallbackEl.textContent) {
      return JSON.parse(fallbackEl.textContent);
    }
    throw new Error("Unable to load course/curriculum.json");
  }

  function renderQdmTags(phases) {
    return (phases || [])
      .map((p) => {
        const lower = p.toLowerCase();
        return `<span class="qdm-tag ${escapeHtml(lower)}" title="${
          p === "Q" ? "Query" : p === "D" ? "Data" : "Model"
        }">${escapeHtml(p)}</span>`;
      })
      .join("");
  }

  function sessionMatches(session) {
    if (state.selectedStep !== null) {
      if (!(session.roadmapSteps || []).includes(state.selectedStep)) return false;
    }
    if (state.selectedQdm !== "ALL") {
      if (!(session.qdm || []).includes(state.selectedQdm)) return false;
    }
    if (state.formatFilter === "lecture" || state.formatFilter === "lab" || state.formatFilter === "workshop") {
      if ((session.format || "lecture") !== state.formatFilter) return false;
    } else if (state.formatFilter === "checkpoint") {
      if (!session.checkpoint) return false;
    } else if (state.formatFilter === "app") {
      if (!(session.materials || []).some((m) => m.kind === "app")) return false;
    } else if (state.formatFilter === "homework") {
      if (!(session.materials || []).some((m) => m.kind === "homework")) return false;
    }
    if (state.query) {
      const q = state.query.toLowerCase();
      const haystack = [
        session.code,
        session.title,
        session.keyMessage,
        session.keyMessageSource,
        session.unitOfAnalysis,
        session.checkpoint,
        ...(session.objectives || []),
        ...(session.materials || []).map((m) => m.label),
      ]
        .filter(Boolean)
        .join(" ")
        .toLowerCase();
      if (!haystack.includes(q)) return false;
    }
    return true;
  }

  function renderHeroAndArc(data) {
    const { course, weeks, checkpoints, arc } = data;
    const totalSessions = weeks.reduce((acc, w) => acc + w.sessions.length, 0);

    const ledeEl = document.getElementById("course-lede");
    if (ledeEl) ledeEl.textContent = course.lede;

    const accessEl = document.getElementById("course-access");
    if (accessEl) accessEl.textContent = course.access;

    const structureEl = document.getElementById("fact-structure");
    if (structureEl) {
      structureEl.textContent = `${weeks.length} instructional weeks · ${totalSessions} sessions · ${checkpoints.length} Navigator checkpoints`;
    }

    const arcList = document.getElementById("arc-list");
    if (arcList) {
      arcList.innerHTML = arc
        .map(
          (stage, idx) => `
          <li class="arc-stage">
            <div class="arc-meta">
              <p class="arc-weeks">${escapeHtml(stage.weeks)}</p>
              <span class="arc-num">0${idx + 1}</span>
            </div>
            <h3>${escapeHtml(stage.label)}</h3>
            <p class="arc-summary">${escapeHtml(stage.summary)}</p>
            <div class="session-tags" style="justify-content:flex-start;">
              ${renderQdmTags(stage.qdm)}
              <span class="meta-tag mono">Steps ${escapeHtml(stage.steps.join("–"))}</span>
            </div>
          </li>`
        )
        .join("");
    }
  }

  function renderRoadmapMatrix(data) {
    const matrixEl = document.getElementById("roadmap-matrix");
    if (!matrixEl) return;

    const allSessions = data.weeks.flatMap((w) => w.sessions);

    matrixEl.innerHTML = data.roadmapSteps
      .map((step) => {
        const count = allSessions.filter((s) => (s.roadmapSteps || []).includes(step.id)).length;
        const isSelected = state.selectedStep === step.id;
        const qdmBadges =
          step.qdm === "QDM" ? renderQdmTags(["Q", "D", "M"]) : renderQdmTags([step.qdm]);
        return `
          <li class="roadmap-cell">
            <button
              type="button"
              class="roadmap-step-btn"
              data-step="${step.id}"
              data-qdm="${escapeHtml(step.qdm)}"
              aria-pressed="${isSelected ? "true" : "false"}"
            >
              <div>
                <div class="step-top">
                  <span class="step-num">STEP 0${step.id}</span>
                  <span>${qdmBadges}</span>
                </div>
                <span class="step-title">${escapeHtml(step.title)}</span>
                <span class="step-sub">${escapeHtml(step.subtitle)}</span>
              </div>
              <span class="step-count">${count} sessions mapped</span>
            </button>
          </li>`;
      })
      .join("");

    matrixEl.querySelectorAll("[data-step]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const id = Number(btn.getAttribute("data-step"));
        state.selectedStep = state.selectedStep === id ? null : id;
        updateAll();
      });
    });
  }

  function renderCheckpointPanel(data) {
    const headEl = document.getElementById("checkpoint-heading");
    const subEl = document.getElementById("checkpoint-sub");
    const listEl = document.getElementById("checkpoint-list");
    if (!headEl || !listEl || !subEl) return;

    const checkpoints =
      state.selectedStep === null
        ? data.checkpoints
        : data.checkpoints.filter((cp) => cp.steps.includes(state.selectedStep));

    if (state.selectedStep === null) {
      headEl.textContent = "Living Study Record Checkpoints (CP1 to CP6)";
      subEl.textContent = "Select any Roadmap step above to filter sessions and checkpoints.";
    } else {
      const stepObj = data.roadmapSteps.find((s) => s.id === state.selectedStep);
      headEl.textContent = `Step 0${state.selectedStep}: ${stepObj ? stepObj.title : ""}`;
      subEl.textContent = stepObj ? stepObj.subtitle : "";
    }

    listEl.innerHTML = checkpoints
      .map(
        (cp) => `
        <li class="checkpoint-item">
          <span class="cp-code">${escapeHtml(cp.id)}</span>
          <span>
            ${escapeHtml(cp.title)}
            <a href="#session-${escapeHtml(cp.session)}" class="cp-session-jump" data-jump="${escapeHtml(cp.session)}">Session ${escapeHtml(cp.session)}</a>
          </span>
        </li>`
      )
      .join("");

    listEl.querySelectorAll("[data-jump]").forEach((link) => {
      link.addEventListener("click", (e) => {
        const code = link.getAttribute("data-jump");
        let targetDetails = document.getElementById(`session-${code}`);
        if (!targetDetails) {
          e.preventDefault();
          state.selectedStep = null;
          state.selectedQdm = null;
          state.selectedFormat = "all";
          state.query = "";
          const searchInput = document.getElementById("session-search");
          const formatSelect = document.getElementById("format-filter");
          if (searchInput) searchInput.value = "";
          if (formatSelect) formatSelect.value = "all";
          updateAll();
          targetDetails = document.getElementById(`session-${code}`);
          if (targetDetails) {
            targetDetails.scrollIntoView({ block: "start" });
          }
        }
        if (targetDetails && targetDetails instanceof HTMLDetailsElement) {
          targetDetails.open = true;
        }
      });
    });
  }

  function renderDirectory(data) {
    const stackEl = document.getElementById("weeks-stack");
    const statusEl = document.getElementById("filter-status");
    const resetBtn = document.getElementById("reset-filters");
    if (!stackEl) return;

    const totalSessions = data.weeks.reduce((n, w) => n + w.sessions.length, 0);
    let shownSessions = 0;

    const weekBlocks = data.weeks
      .map((week) => {
        const matchingSessions = week.sessions.filter(sessionMatches);
        if (matchingSessions.length === 0) return "";
        shownSessions += matchingSessions.length;

        const rowsHtml = matchingSessions
          .map((session) => {
            const stepsLabel = `Steps ${(session.roadmapSteps || []).join(", ")}`;
            const formatBadge =
              session.format && session.format !== "lecture"
                ? `<span class="meta-tag">${escapeHtml(session.format)}</span>`
                : "";
            const cpBadge = session.checkpoint
              ? `<span class="meta-tag checkpoint" title="Causal Navigator Living Study Checkpoint">${escapeHtml(session.checkpoint)}</span>`
              : "";
            const materials = session.materials || [];
            const matHtml = materials
              .map((m) => {
                const isExternal = /^https?:\/\//i.test(m.path);
                const href = isExternal ? m.path : `./${m.path}`;
                return `
                  <li>
                    <a class="material-link" href="${escapeHtml(href)}" target="_blank" rel="noopener noreferrer">
                      <span class="material-kind">${escapeHtml(KIND_LABELS[m.kind] || m.kind)}</span>
                      <span class="material-label">${escapeHtml(m.label)}</span>
                      <span class="material-arrow" aria-hidden="true">&#8599;</span>
                    </a>
                  </li>`;
              })
              .join("");

            return `
              <details class="session-row" id="session-${escapeHtml(session.code)}">
                <summary>
                  <span class="session-code">${escapeHtml(session.code)}</span>
                  <span class="session-main">
                    <span class="session-title">${escapeHtml(session.title)}</span>
                    ${
                      session.keyMessage
                        ? `<span class="session-quote">&ldquo;${escapeHtml(session.keyMessage)}&rdquo;${
                            session.keyMessageSource
                              ? `<span class="session-quote-src"> &middot; ${escapeHtml(session.keyMessageSource)}</span>`
                              : ""
                          }</span>`
                        : ""
                    }
                  </span>
                  <span class="session-tags">
                    ${cpBadge}
                    ${formatBadge}
                    ${renderQdmTags(session.qdm)}
                    <span class="meta-tag mono">${escapeHtml(stepsLabel)}</span>
                  </span>
                </summary>
                <div class="session-body">
                  <div>
                    ${
                      session.unitOfAnalysis
                        ? `<p class="unit-line"><strong>Unit of Analysis</strong> ${escapeHtml(session.unitOfAnalysis)}</p>`
                        : ""
                    }
                    <p class="sub-eyebrow">By the end of this session you can</p>
                    <ul class="objectives-list">
                      ${(session.objectives || []).map((obj) => `<li><span>${escapeHtml(obj)}</span></li>`).join("")}
                    </ul>
                  </div>
                  <div>
                    <p class="sub-eyebrow">Published Materials (${materials.length})</p>
                    <ul class="materials-list">
                      ${matHtml}
                    </ul>
                    <p class="session-folder-note">
                      Session README: <a href="./${escapeHtml(session.folder)}/README.md" target="_blank" rel="noopener noreferrer"><code>${escapeHtml(session.folder)}/</code></a>
                    </p>
                  </div>
                </div>
              </details>`;
          })
          .join("");

        const weekNumPadded = String(week.number).padStart(2, "0");
        return `
          <section class="week-section" aria-labelledby="week-${week.number}">
            <h3 class="week-heading" id="week-${week.number}">
              <span class="week-num">${weekNumPadded}</span>
              <span>Week ${week.number}</span>
              <span class="week-theme">${escapeHtml(week.theme)}</span>
            </h3>
            ${rowsHtml}
          </section>`;
      })
      .filter(Boolean)
      .join("");

    stackEl.innerHTML =
      weekBlocks ||
      `<div class="empty-state">Zero sessions match the active filter combination. Reset filters to view all ${totalSessions} sessions.</div>`;

    const hasActiveFilter =
      state.selectedStep !== null ||
      state.selectedQdm !== "ALL" ||
      state.formatFilter !== "all" ||
      state.query.trim() !== "";

    if (statusEl) {
      statusEl.textContent = `Showing ${shownSessions} of ${totalSessions} sessions`;
    }
    if (resetBtn) {
      resetBtn.hidden = !hasActiveFilter;
    }
    syncExpandAllButton();
  }

  function syncExpandAllButton() {
    const expandBtn = document.querySelector("[data-expand-all]");
    if (!expandBtn) return;
    const rows = Array.from(document.querySelectorAll("details.session-row"));
    const allOpen = rows.length > 0 && rows.every((d) => d.open);
    expandBtn.setAttribute("aria-expanded", allOpen ? "true" : "false");
  }

  function updateQdmButtons() {
    document.querySelectorAll("[data-qdm-filter]").forEach((btn) => {
      const val = btn.getAttribute("data-qdm-filter");
      btn.setAttribute("aria-pressed", val === state.selectedQdm ? "true" : "false");
    });
  }

  function updateAll() {
    if (!state.data) return;
    updateQdmButtons();
    renderRoadmapMatrix(state.data);
    renderCheckpointPanel(state.data);
    renderDirectory(state.data);
  }

  function bindControls() {
    document.querySelectorAll("[data-qdm-filter]").forEach((btn) => {
      btn.addEventListener("click", () => {
        const val = btn.getAttribute("data-qdm-filter") || "ALL";
        state.selectedQdm = state.selectedQdm === val && val !== "ALL" ? "ALL" : val;
        updateAll();
      });
    });

    const searchInput = document.getElementById("session-search");
    if (searchInput) {
      searchInput.addEventListener("input", () => {
        state.query = searchInput.value.trim();
        renderDirectory(state.data);
      });
    }

    const formatSelect = document.getElementById("format-filter");
    if (formatSelect) {
      formatSelect.addEventListener("change", () => {
        state.formatFilter = formatSelect.value;
        renderDirectory(state.data);
      });
    }

    const resetBtn = document.getElementById("reset-filters");
    if (resetBtn) {
      resetBtn.addEventListener("click", () => {
        state.selectedStep = null;
        state.selectedQdm = "ALL";
        state.formatFilter = "all";
        state.query = "";
        if (searchInput) searchInput.value = "";
        if (formatSelect) formatSelect.value = "all";
        updateAll();
      });
    }

    const expandBtn = document.querySelector("[data-expand-all]");
    if (expandBtn) {
      expandBtn.addEventListener("click", () => {
        const expand = expandBtn.getAttribute("aria-expanded") !== "true";
        document.querySelectorAll("details.session-row").forEach((d) => {
          d.open = expand;
        });
        syncExpandAllButton();
      });
    }

    document.addEventListener(
      "toggle",
      (event) => {
        if (event.target instanceof HTMLDetailsElement && event.target.classList.contains("session-row")) {
          syncExpandAllButton();
        }
      },
      { capture: true }
    );
  }

  async function init() {
    try {
      state.data = await loadCurriculum();
      renderHeroAndArc(state.data);
      bindControls();
      updateAll();

      // Open deep-linked session if URL has #session-XX
      if (window.location.hash && window.location.hash.startsWith("#session-")) {
        const target = document.getElementById(window.location.hash.slice(1));
        if (target && target instanceof HTMLDetailsElement) {
          target.open = true;
          target.scrollIntoView({ block: "start" });
        }
      }
    } catch (err) {
      const stackEl = document.getElementById("weeks-stack");
      if (stackEl) {
        stackEl.innerHTML = `<div class="empty-state">Unable to load curriculum manifest: ${escapeHtml(err.message)}</div>`;
      }
    }
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
