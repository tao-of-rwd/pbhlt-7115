#!/usr/bin/env python3
"""Generate or verify the Tao of RWD brand TypeScript course manifest from course/curriculum.json."""

from __future__ import annotations

import argparse
import difflib
import json
import re
import sys
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parents[1]
DEFAULT_MANIFEST = REPO_ROOT / "course" / "curriculum.json"
DEFAULT_INDEX_HTML = REPO_ROOT / "index.html"

VALID_MATERIAL_KINDS = {"slides", "handout", "notebook", "homework", "guide", "app", "reading"}
VALID_FORMATS = {"lecture", "lab", "workshop", "special topic"}


def ts_str(value: str) -> str:
    """Serialize a Python string as a double-quoted TypeScript string literal."""
    return json.dumps(value, ensure_ascii=False)


def resolve_material_url(path_value: str, base_url: str) -> str:
    if path_value.startswith(("http://", "https://")):
        return path_value
    return f"{base_url.rstrip('/')}/{path_value.lstrip('/')}"


def render_brand_typescript(manifest: dict[str, Any]) -> str:
    course_obj = manifest["course"]
    base_url = course_obj.get("publicPagesBaseUrl", "https://tao-of-rwd.github.io/pbhlt-7115")

    lines: list[str] = [
        "// PBHLT 7115 Causal Methods in Public Health (University of Utah).",
        "// Generated from course/curriculum.json via tools/sync_brand_manifest.py.",
        "// Do not edit by hand; update course/curriculum.json and re-run sync_brand_manifest.py.",
        "",
        'export type MaterialKind = "slides" | "handout" | "notebook" | "homework" | "guide" | "app" | "reading";',
        'export type QDMPhase = "Q" | "D" | "M";',
        "",
        "export interface Material {",
        "  kind: MaterialKind;",
        "  label: string;",
        "  url: string;",
        "}",
        "",
        "export interface Session {",
        "  code: string;",
        "  title: string;",
        "  keyMessage?: string;",
        "  keyMessageSource?: string;",
        "  objectives: string[];",
        "  materials: Material[];",
        '  video: "planned" | "available";',
        "  videoUrl?: string;",
        '  format?: "lecture" | "lab" | "workshop" | "special topic";',
        "  qdm?: QDMPhase[];",
        "  roadmapSteps?: number[];",
        "  checkpoint?: string;",
        "  unitOfAnalysis?: string;",
        "}",
        "",
        "export interface Week {",
        "  number: number;",
        "  theme?: string;",
        "  sessions: Session[];",
        "}",
        "",
        "export interface CourseArcStage {",
        "  label: string;",
        "  weeks: string;",
        "  summary: string;",
        "  qdm?: QDMPhase[];",
        "  steps?: number[];",
        "}",
        "",
        "export const course = {",
        f"  code: {ts_str(course_obj['code'])},",
        f"  title: {ts_str(course_obj['title'])},",
        f"  institution: {ts_str(course_obj['institution'])},",
        f"  instructor: {ts_str(course_obj['instructor'])},",
        f"  term: {ts_str(course_obj['term'])},",
        f"  lede: {ts_str(course_obj['lede'])},",
        f"  access: {ts_str(course_obj['access'])},",
        f"  tools: [{', '.join(ts_str(t) for t in course_obj.get('tools', []))}],",
        "};",
        "",
        "export const arc: CourseArcStage[] = [",
    ]

    for stage in manifest.get("arc", []):
        lines.append("  {")
        lines.append(f"    label: {ts_str(stage['label'])},")
        lines.append(f"    weeks: {ts_str(stage['weeks'])},")
        lines.append(f"    summary: {ts_str(stage['summary'])},")
        if "qdm" in stage:
            lines.append(f"    qdm: [{', '.join(ts_str(p) for p in stage['qdm'])}],")
        if "steps" in stage:
            lines.append(f"    steps: [{', '.join(str(s) for s in stage['steps'])}],")
        lines.append("  },")
    lines.append("];")
    lines.append("")
    lines.append("export const weeks: Week[] = [")

    for week in manifest.get("weeks", []):
        lines.append("  {")
        lines.append(f"    number: {int(week['number'])},")
        if week.get("theme"):
            lines.append(f"    theme: {ts_str(week['theme'])},")
        lines.append("    sessions: [")
        for sess in week.get("sessions", []):
            fmt = sess.get("format")
            if fmt and fmt not in VALID_FORMATS:
                raise ValueError(f"Unsupported session format '{fmt}' in session {sess.get('code')}")
            lines.append("      {")
            lines.append(f"        code: {ts_str(sess['code'])},")
            lines.append(f"        title: {ts_str(sess['title'])},")
            if sess.get("keyMessage"):
                lines.append(f"        keyMessage: {ts_str(sess['keyMessage'])},")
            if sess.get("keyMessageSource"):
                lines.append(f"        keyMessageSource: {ts_str(sess['keyMessageSource'])},")
            if fmt and fmt != "lecture":
                lines.append(f"        format: {ts_str(fmt)},")
            if sess.get("qdm"):
                lines.append(f"        qdm: [{', '.join(ts_str(q) for q in sess['qdm'])}],")
            if sess.get("roadmapSteps"):
                lines.append(f"        roadmapSteps: [{', '.join(str(n) for n in sess['roadmapSteps'])}],")
            if sess.get("checkpoint"):
                lines.append(f"        checkpoint: {ts_str(sess['checkpoint'])},")
            if sess.get("unitOfAnalysis"):
                lines.append(f"        unitOfAnalysis: {ts_str(sess['unitOfAnalysis'])},")

            lines.append("        objectives: [")
            for obj in sess.get("objectives", []):
                lines.append(f"          {ts_str(obj)},")
            lines.append("        ],")

            mats = sess.get("materials", [])
            if not mats:
                lines.append("        materials: [],")
            else:
                lines.append("        materials: [")
                for mat in mats:
                    kind = mat["kind"]
                    if kind not in VALID_MATERIAL_KINDS:
                        raise ValueError(f"Unsupported material kind '{kind}' in session {sess.get('code')}")
                    url = resolve_material_url(mat["path"], base_url)
                    lines.append(
                        f"          {{ kind: {ts_str(kind)}, label: {ts_str(mat['label'])}, url: {ts_str(url)} }},"
                    )
                lines.append("        ],")

            video_state = sess.get("video", "planned")
            lines.append(f"        video: {ts_str(video_state)},")
            if sess.get("videoUrl"):
                lines.append(f"        videoUrl: {ts_str(sess['videoUrl'])},")
            lines.append("      },")
        lines.append("    ],")
        lines.append("  },")

    lines.append("];")
    lines.append("")
    lines.append("export const sessionCount = weeks.reduce((n, w) => n + w.sessions.length, 0);")
    lines.append("")
    return "\n".join(lines)


def check_index_fallback(manifest: dict[str, Any], index_path: Path) -> list[str]:
    if not index_path.exists():
        return [f"{index_path} does not exist"]
    html = index_path.read_text(encoding="utf-8")
    match = re.search(
        r'<script\s+id="curriculum-fallback"\s+type="application/json">\s*(.*?)\s*</script>',
        html,
        flags=re.DOTALL,
    )
    if not match:
        return ['Missing <script id="curriculum-fallback" type="application/json"> in index.html']
    try:
        embedded = json.loads(match.group(1))
    except json.JSONDecodeError as exc:
        return [f"Invalid JSON in index.html #curriculum-fallback: {exc}"]
    if embedded != manifest:
        return ["Embedded #curriculum-fallback JSON in index.html differs from course/curriculum.json"]
    return []


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--manifest", type=Path, default=DEFAULT_MANIFEST, help="Path to course/curriculum.json")
    parser.add_argument("--output", type=str, default=None, help="Output path for generated .ts file (or '-' for stdout)")
    parser.add_argument("--sync-index", action="store_true", help="Refresh embedded #curriculum-fallback JSON in index.html")
    parser.add_argument("--check", action="store_true", help="Verify target output (and index.html fallback) without writing")
    args = parser.parse_args(argv)

    manifest_path = args.manifest.resolve()
    if not manifest_path.exists():
        print(f"Manifest missing: {manifest_path}", file=sys.stderr)
        return 1

    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    generated_ts = render_brand_typescript(manifest)

    if args.sync_index:
        html = DEFAULT_INDEX_HTML.read_text(encoding="utf-8")
        compact = json.dumps(manifest, ensure_ascii=False, indent=2)
        updated_html, count = re.subn(
            r'(<script\s+id="curriculum-fallback"\s+type="application/json">)\s*.*?\s*(</script>)',
            lambda m: f"{m.group(1)}\n{compact}\n    {m.group(2)}",
            html,
            count=1,
            flags=re.DOTALL,
        )
        if count != 1:
            print("Failed to locate #curriculum-fallback script block in index.html", file=sys.stderr)
            return 1
        DEFAULT_INDEX_HTML.write_text(updated_html, encoding="utf-8", newline="\n")
        fallback_js = REPO_ROOT / "site" / "curriculum-fallback.js"
        if fallback_js.exists():
            fallback_js.write_text(
                f"window.PBHLT_7115_CURRICULUM = {json.dumps(manifest, ensure_ascii=False)};\n",
                encoding="utf-8",
                newline="\n",
            )
        print("Synchronized index.html #curriculum-fallback from course/curriculum.json.")
        if not args.check and args.output is None:
            return 0

    if args.check:
        if args.output and args.output != "-":
            target_path = Path(args.output).resolve()
            if not target_path.exists():
                print(f"[SYNC_FAIL] Target TypeScript file does not exist: {target_path}", file=sys.stderr)
                return 1
            actual_ts = target_path.read_text(encoding="utf-8").replace("\r\n", "\n")
            if actual_ts != generated_ts:
                diff = list(
                    difflib.unified_diff(
                        actual_ts.splitlines(),
                        generated_ts.splitlines(),
                        fromfile=str(target_path),
                        tofile="generated_from_curriculum.ts",
                        lineterm="",
                    )
                )
                print(f"[SYNC_FAIL] {target_path} is out of sync with {manifest_path}:", file=sys.stderr)
                for line in diff[:60]:
                    print(line, file=sys.stderr)
                return 1
            print(f"[SYNC_OK] {target_path} matches {manifest_path}.")
            return 0

        issues = check_index_fallback(manifest, DEFAULT_INDEX_HTML)
        if issues:
            for item in issues:
                print(f"[SYNC_FAIL] {item}", file=sys.stderr)
            return 1
        total_weeks = len(manifest.get("weeks", []))
        total_sessions = sum(len(w.get("sessions", [])) for w in manifest.get("weeks", []))
        print(
            f"[SYNC_OK] Generated {len(generated_ts.splitlines())} lines of TypeScript "
            f"for {total_weeks} weeks / {total_sessions} sessions, and verified index.html fallback."
        )
        return 0

    if args.output is None or args.output == "-":
        sys.stdout.write(generated_ts)
        return 0

    out_path = Path(args.output).resolve()
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(generated_ts, encoding="utf-8", newline="\n")
    print(f"Wrote {out_path} ({len(generated_ts)} bytes).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
