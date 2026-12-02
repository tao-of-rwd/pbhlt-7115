#!/usr/bin/env python3
"""Validate that the PBHLT 7115 repository is safe, self-consistent, and ready for public GitHub."""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parents[1]

# Note: Credence (`causally-credible`) and CAPRE synthetic benchmark exports
# intentionally ship paired `observed.csv` + `oracle_truth.csv` (renamed from
# `answer_key.csv` in public labs so assessment keys remain unambiguously banned).
FORBIDDEN_FILENAME_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("assessment answer key", re.compile(r"(^|[_\-\s])(answer[_\-\s]?key|test[_\-\s]?key|short[_\-\s]?key|pt[12][_\-\s]?202\d[_\-\s]?key|hw\d+[_\-\s]?key)(\.|$)", re.IGNORECASE)),
    ("assessment solution file", re.compile(r"(^|[_\-\s])(hw\d*[_\-\s]?solutions?|solution_to_study_question)(\.|$)", re.IGNORECASE)),
    ("grading script or gradebook", re.compile(r"(^|[_\-\s])(Grades-PBHLT|hw\d+_grader|Permission\s+codes)", re.IGNORECASE)),
    ("student submission artifact", re.compile(r"_predictions\.csv$|u\d{7}", re.IGNORECASE)),
    ("local Claude config", re.compile(r"^settings\.local\.json$|^launch\.json$", re.IGNORECASE)),
    ("plaintext credential note", re.compile(r"UN\s+and\s+PW|mimic_local_config", re.IGNORECASE)),
    ("class video recording", re.compile(r"\.(mp4|mov|mkv|avi)$", re.IGNORECASE)),
    ("DUA or unperturbed patient dataset", re.compile(
        r"(sccs_demo_data_anon\.csv|mimic_iv_v3\d*|ajcc_aligned_cohort|"
        r"ajcc_complete_ml|ajcc_enhanced_features|ajcc_ml_ready|data_for_rf\.full|"
        r"Data_AW\.RData|sepsis_processed_state_action\.csv)",
        re.IGNORECASE,
    )),
]

FORBIDDEN_DIR_NAMES = {
    "submissions",
    "instructor-only",
    "local",
    "rsconnect",
    "temp_pptx_extract",
    "pptx_extract",
}

TEXT_EXTENSIONS = {
    ".md", ".tex", ".rmd", ".r", ".py", ".ipynb", ".html",
    ".json", ".yaml", ".yml", ".ts", ".tsx", ".js", ".mjs", ".css", ".scss", ".txt", ".bib",
}

FORBIDDEN_TEXT_PATTERNS: list[tuple[str, re.Pattern[str]]] = [
    ("Windows user path leak", re.compile(r"\b[A-Za-z]:[/\\]Users[/\\][A-Za-z0-9._-]+", re.IGNORECASE)),
    ("macOS user path leak", re.compile(r"(?<![A-Za-z0-9_])/Users/[A-Za-z0-9._-]+")),
    ("private Gmail thread URL", re.compile(r"mail\.google\.com/mail", re.IGNORECASE)),
    ("confidential deck marker", re.compile(r"\bCONFIDENTIAL\s*[-:]\s*(DO\s+NOT\s+DISTRIBUTE|INTERNAL\s+USE)", re.IGNORECASE)),
    ("student UID pattern", re.compile(r"\bu60\d{5}\b", re.IGNORECASE)),
    ("legacy roadmap subdomain (use navigator.tao-rwd.com)", re.compile(r"roadmap\.tao-rwd\.com", re.IGNORECASE)),
    ("legacy 9-step Roadmap drift (use 8-step Navigator)", re.compile(r"\b(9-step|nine-step)\s+(causal\s+)?roadmap\b", re.IGNORECASE)),
]

MD_REL_LINK_RE = re.compile(r"(?<!!)\[[^\]]+\]\(([^)#\s]+)")
HTML_ATTR_LINK_RE = re.compile(r'(?:href|src)="([^"]+)"')

MAX_BINARY_BYTES = 15 * 1024 * 1024  # 15 MB ceiling prevents textbook/recording dumps


def iter_repo_files(root: Path) -> list[Path]:
    files: list[Path] = []
    for path in sorted(root.rglob("*")):
        rel_parts = [p.lower() for p in path.relative_to(root).parts]
        if ".git" in rel_parts or "node_modules" in rel_parts or "__pycache__" in rel_parts:
            continue
        if path.is_file():
            files.append(path)
    return files


def validate_tree(root: Path, require_manifest: bool = False) -> list[str]:
    errors: list[str] = []
    self_path = (root / "tools" / "validate_public_repo.py").resolve()
    test_path = (root / "tools" / "tests" / "test_public_gate.py").resolve()

    for file_path in iter_repo_files(root):
        rel = file_path.relative_to(root)
        rel_str = rel.as_posix()

        # 1. Directory checks
        for part in rel.parts[:-1]:
            if part.lower() in FORBIDDEN_DIR_NAMES:
                errors.append(f"[FORBIDDEN_DIR] {rel_str} sits inside '{part}/'")

        # 2. Filename pattern checks
        for label, pattern in FORBIDDEN_FILENAME_PATTERNS:
            if pattern.search(file_path.name):
                errors.append(f"[FORBIDDEN_FILE:{label}] {rel_str}")

        # 3. File size ceiling
        size_bytes = file_path.stat().st_size
        if size_bytes > MAX_BINARY_BYTES:
            mb = size_bytes / (1024 * 1024)
            errors.append(f"[OVERSIZED_FILE] {rel_str} is {mb:.1f} MB (limit 15.0 MB)")

        # 4. Content checks on text files (skip validator & its unit test)
        if file_path.resolve() in {self_path, test_path}:
            continue
        if file_path.suffix.lower() in TEXT_EXTENSIONS:
            try:
                content = file_path.read_text(encoding="utf-8", errors="replace")
            except OSError as exc:
                errors.append(f"[READ_ERROR] {rel_str}: {exc}")
                continue
            for label, pattern in FORBIDDEN_TEXT_PATTERNS:
                match = pattern.search(content)
                if match:
                    errors.append(f"[FORBIDDEN_CONTENT:{label}] {rel_str} matched '{match.group(0)}'")

            if file_path.suffix.lower() == ".md":
                # Strip fenced code blocks before checking Markdown links so instructional examples do not false-positive
                prose = re.sub(r"```.*?```", "", content, flags=re.DOTALL)
                for match in MD_REL_LINK_RE.finditer(prose):
                    target = match.group(1).strip()
                    if target.startswith(("http://", "https://", "mailto:", "#")):
                        continue
                    # Ignore instructional placeholder paths like path/to/...
                    if target.startswith("path/to/"):
                        continue
                    if not (file_path.parent / target).exists():
                        errors.append(f"[BROKEN_MD_LINK] {rel_str} -> {target}")

            if file_path.name == "index.html" and file_path.parent == root:
                for match in HTML_ATTR_LINK_RE.finditer(content):
                    target = match.group(1).split("#")[0].split("?")[0].strip()
                    if not target or target.startswith(("http://", "https://", "mailto:", "data:")):
                        continue
                    if not (file_path.parent / target).exists():
                        errors.append(f"[BROKEN_HTML_LINK] {rel_str} -> {target}")

    # 5. Curriculum manifest link check
    manifest_path = root / "course" / "curriculum.json"
    if require_manifest and not manifest_path.exists():
        errors.append("[MISSING_MANIFEST] course/curriculum.json does not exist")
    elif manifest_path.exists():
        try:
            manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
            for week in manifest.get("weeks", []):
                for session in week.get("sessions", []):
                    code = session.get("code", "?")
                    folder = session.get("folder")
                    if folder and not (root / folder).is_dir():
                        errors.append(f"[MANIFEST_FOLDER] Session {code} folder missing: {folder}")
                    for mat in session.get("materials", []):
                        local_rel = mat.get("path")
                        if local_rel and not local_rel.startswith(("http://", "https://")):
                            if not (root / local_rel).exists():
                                errors.append(f"[MANIFEST_PATH] Session {code} material missing: {local_rel}")
        except json.JSONDecodeError as exc:
            errors.append(f"[MANIFEST_JSON] course/curriculum.json invalid JSON: {exc}")

    return errors


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=REPO_ROOT, help="Repository root to scan")
    parser.add_argument("--require-manifest", action="store_true", help="Fail if course/curriculum.json is absent")
    args = parser.parse_args(argv)

    issues = validate_tree(args.root.resolve(), require_manifest=args.require_manifest)
    if issues:
        print(f"Public-readiness gate FAILED with {len(issues)} issue(s):", file=sys.stderr)
        for item in issues:
            print(f"  - {item}", file=sys.stderr)
        return 1

    scanned = len(iter_repo_files(args.root.resolve()))
    print(f"Public-readiness gate PASSED ({scanned} files verified clean).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
