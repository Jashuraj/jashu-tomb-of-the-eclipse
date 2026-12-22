#!/usr/bin/env python3
"""Refreshes asset_catalog.json and exports Levels 1-20 into res://data/levels/s1_lXX.json."""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GODOT_EXE = r"D:\tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe"


def main() -> int:
    r1 = subprocess.run([sys.executable, str(ROOT / "tools" / "generate_asset_catalog.py")], cwd=str(ROOT))
    if r1.returncode != 0:
        return r1.returncode
    r2 = subprocess.run(
        [GODOT_EXE, "--headless", "--path", ".", "--rendering-method", "gl_compatibility", "res://tools/export_levels_json.tscn"],
        cwd=str(ROOT),
    )
    return r2.returncode


if __name__ == "__main__":
    raise SystemExit(main())
