#!/usr/bin/env python3
"""Automated build, asset sync, VO generation, import, test, and boot orchestrator.

Usage:
  python tools/run_pipeline.py --level 11
  python tools/run_pipeline.py --full
"""

from __future__ import annotations

import argparse
import os
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
GODOT_EXE = r"D:\tools\godot-4.7.2\Godot_v4.7.2-stable_win64_console.exe"


def _has_local_art_key() -> bool:
    if os.environ.get("GEMINI_API_KEY"):
        return True
    env_file = ROOT / ".env"
    if env_file.exists():
        for line in env_file.read_text(encoding="utf-8", errors="ignore").splitlines():
            s = line.strip()
            if s.startswith("GEMINI_API_KEY=") and len(s.split("=", 1)[1].strip()) > 0:
                return True
    return False


def _run_step(label: str, cmd: list[str], cwd: Path = ROOT) -> subprocess.CompletedProcess[str]:
    print(f"[PIPELINE] {label}...")
    return subprocess.run(cmd, cwd=str(cwd), capture_output=True, text=True, errors="replace")


def _maybe_auto_gen_art() -> None:
    auto_script = ROOT / "tools" / "auto_gen_art.py"
    if not auto_script.exists() or not _has_local_art_key():
        print("[PIPELINE] Auto-art skipped (no local GEMINI_API_KEY / auto_gen_art.py).")
        return
    res = _run_step("Auto-gen art", [sys.executable, str(auto_script)])
    if res.returncode != 0:
        print(f"[WARN] Auto-gen art returned {res.returncode}; continuing with fallbacks.")


def _sync_assets() -> bool:
    res = _run_step("sync_raw_art.py", [sys.executable, str(ROOT / "tools" / "sync_raw_art.py")])
    print(res.stdout.strip().splitlines()[-1] if res.stdout.strip() else "[OK] sync_raw_art")
    if res.returncode != 0:
        print(res.stderr)
        return False
    return True


def _gen_vo() -> bool:
    res = _run_step("gen_temp_vo.py", [sys.executable, str(ROOT / "tools" / "gen_temp_vo.py")])
    if res.returncode != 0:
        print(res.stdout[-600:])
        print(res.stderr[-600:])
        return False
    out_lines = [l for l in res.stdout.splitlines() if l.startswith("wrote ")]
    print(f"[PIPELINE] VO clips newly generated: {len(out_lines)}")
    return True


def _godot_import() -> bool:
    res = _run_step(
        "Godot headless import",
        [GODOT_EXE, "--headless", "--path", ".", "--import", "--rendering-method", "gl_compatibility"],
    )
    combined = (res.stdout or "") + "\n" + (res.stderr or "")
    bad = [l for l in combined.splitlines() if re.search(r"(SCRIPT ERROR|PARSE ERROR|SHADER ERROR)", l)]
    if bad:
        print("[FAIL] Import errors:")
        for l in bad[:20]:
            print("  " + l)
        return False
    # Godot 4.7 editor import sometimes emits exit code on teardown after succeeding; check fatal stderr.
    if res.returncode != 0 and res.returncode != -1073741819:
        print(f"[FAIL] Import exit={res.returncode}")
        print(combined[-800:])
        return False
    return True


def _run_tests(only_level: int | None, full: bool) -> bool:
    tests_dir = ROOT / "tests"
    all_suites = sorted(tests_dir.glob("test_*.tscn"))
    if only_level is not None and not full:
        target_name = f"test_m4_l{only_level:02d}.tscn"
        target_path = tests_dir / target_name
        # Run core regressions + target level suite for fast iteration, or full on demand.
        suites = [s for s in all_suites if s.name in {
            "test_aaa_pass1.tscn",
            "test_aaa_pass2.tscn",
            "test_step1.tscn",
            "test_step2a.tscn",
            target_name,
        }]
        if target_path.exists() and target_path not in suites:
            suites.append(target_path)
    else:
        suites = all_suites

    failed = 0
    leaked = 0
    for suite in suites:
        res = subprocess.run(
            [GODOT_EXE, "--headless", "--path", ".", "--rendering-method", "gl_compatibility", f"res://tests/{suite.name}"],
            cwd=str(ROOT),
            capture_output=True,
            text=True,
            errors="replace",
        )
        out = (res.stdout or "") + "\n" + (res.stderr or "")
        if res.returncode != 0 or re.search(r"(SCRIPT ERROR|ASSERT FAILED|PARSE ERROR|SHADER ERROR)", out):
            failed += 1
            print(f"FAIL: {suite.name} ec={res.returncode}")
            print(out[-1400:])
            return False
        if "leaked at exit" in out:
            leaked += 1
            print(f"LEAK: {suite.name}")
        else:
            print(f"PASS: {suite.name}")
    print(f"TESTS SUMMARY TOTAL={len(suites)} FAILED={failed} LEAK={leaked}")
    return failed == 0 and leaked == 0


def _boot_check() -> bool:
    res = _run_step(
        "Headless boot check",
        [GODOT_EXE, "--headless", "--path", ".", "--rendering-method", "gl_compatibility", "--quit-after", "3"],
    )
    out = (res.stdout or "") + "\n" + (res.stderr or "")
    has_err = bool(re.search(r"(SCRIPT ERROR|PARSE ERROR|SHADER ERROR|ERROR:|leaked at exit)", out))
    if res.returncode != 0 or has_err:
        print(f"[FAIL] BOOT_EXIT={res.returncode}")
        print(out[-1200:])
        return False
    print(f"BOOT_EXIT={res.returncode}")
    return True


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--level", type=int, default=None, help="Target level number for targeted fast verify.")
    parser.add_argument("--full", action="store_true", help="Run all accumulated test suites.")
    parser.add_argument("--skip-vo", action="store_true", help="Skip VO synthesis when WAVs already exist.")
    args = parser.parse_args()

    _maybe_auto_gen_art()
    if not _sync_assets():
        return 1
    if not args.skip_vo and not _gen_vo():
        return 1
    if not _godot_import():
        return 1
    if not _run_tests(args.level, args.full):
        return 1
    if not _boot_check():
        return 1
    print("PIPELINE OK")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
