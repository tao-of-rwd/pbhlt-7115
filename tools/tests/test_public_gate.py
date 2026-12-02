"""Unit tests for the PBHLT 7115 public-readiness privacy and manifest gate."""

from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

TOOLS_DIR = Path(__file__).resolve().parents[1]
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

import validate_public_repo as gate  # noqa: E402


class PublicGateTests(unittest.TestCase):
    def test_clean_tree_passes(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "sessions" / "01a-intro").mkdir(parents=True)
            (root / "sessions" / "01a-intro" / "README.md").write_text(
                "# Session 1a\nVisit https://navigator.tao-rwd.com\n", encoding="utf-8"
            )
            (root / "course").mkdir()
            manifest = {
                "weeks": [
                    {
                        "number": 1,
                        "sessions": [
                            {
                                "code": "1a",
                                "folder": "sessions/01a-intro",
                                "materials": [{"kind": "guide", "path": "sessions/01a-intro/README.md"}],
                            }
                        ],
                    }
                ]
            }
            (root / "course" / "curriculum.json").write_text(json.dumps(manifest), encoding="utf-8")
            self.assertEqual(gate.validate_tree(root, require_manifest=True), [])

    def test_blocks_answer_keys_dua_data_and_local_paths(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            (root / "sessions" / "05a-sccs").mkdir(parents=True)
            (root / "sessions" / "05a-sccs" / "HW5_answer_key.pdf").write_bytes(b"%PDF-1.4")
            (root / "sessions" / "05a-sccs" / "sccs_demo_data_anon.csv").write_text("id,day\n1,4\n", encoding="utf-8")
            (root / "sessions" / "05a-sccs" / "notes.md").write_text(
                "Path C:/Users/example_instructor/Box and old https://roadmap.tao-rwd.com link", encoding="utf-8"
            )
            issues = gate.validate_tree(root)
            joined = "\n".join(issues)
            self.assertIn("FORBIDDEN_FILE:assessment answer key", joined)
            self.assertIn("FORBIDDEN_FILE:DUA or unperturbed patient dataset", joined)
            self.assertIn("FORBIDDEN_CONTENT:Windows user path leak", joined)
            self.assertIn("FORBIDDEN_CONTENT:legacy roadmap subdomain", joined)


if __name__ == "__main__":
    unittest.main()
