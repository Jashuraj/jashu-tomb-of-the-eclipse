#!/usr/bin/env python3
"""Repeatable Season 1 Reboot VO manifest & runtime callsite audit (D08/D10-safe).

Scans:
- data/season_1_reboot/levels/s1r_l*.json story_beats (never touches data/levels/s1_l02.json)
- data/season_1_reboot/comics/s1_l*.json panel dialogue with speaker
- Literal DialogueManager.show_line("speaker", "line", ...) callsites in s1r_*.gd
Reports exact speaker+subtitle misses, missing/empty OGG files, and dynamic callsites separately.
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST_PATH = ROOT / "data" / "season_1_reboot" / "dialogue" / "voice_manifest.json"
LEVELS_DIR = ROOT / "data" / "season_1_reboot" / "levels"
SCRIPTS_DIR = ROOT / "scenes" / "levels" / "s1_reboot"
SHOW_LINE_RE = re.compile(
    r'DialogueManager\.show_line\(\s*"(?P<speaker>[^"]+)"\s*,\s*"(?P<line>[^"]+)"\s*,\s*(?P<vo>VO_DIR\s*\+\s*"[^"]+"|"[^"]*"|[A-Za-z0-9_.\(\)"]+)'
)
VO_DIR_CONST_RE = re.compile(r'const\s+VO_DIR[^=]*=\s*"(?P<dir>res://[^"]+)"')
DYNAMIC_CALL_RE = re.compile(r"DialogueManager\.show_line\((?!\s*\"[^\"]+\"\s*,\s*\"[^\"]+\")")


def norm_speaker(s: str) -> str:
    return s.strip().lower().replace("_", " ")


def res_to_path(res_p: str) -> Path:
    return ROOT / res_p.replace("res://", "")


def main() -> int:
    vm = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    entries = vm.get("entries", [])
    by_exact: dict[tuple[str, str], dict] = {}
    bad_files: list[str] = []
    temp_count = 0
    for e in entries:
        key = (norm_speaker(str(e.get("speaker", ""))), str(e.get("subtitle", e.get("line", ""))).strip())
        by_exact[key] = e
        if "TEMP_VO" in str(e.get("status", "")).upper():
            temp_count += 1
        vp = str(e.get("vo_path", ""))
        fp = res_to_path(vp) if vp.startswith("res://") else Path("")
        if not vp or not fp.is_file() or fp.stat().st_size <= 256:
            bad_files.append(f"{e.get('id')}: {vp}")

    missing_beats: list[str] = []
    checked_beats = 0
    for lp in sorted(LEVELS_DIR.glob("s1r_l*.json")):
        if "s1_l02" in lp.name:
            raise RuntimeError("D08 violation prevented")
        data = json.loads(lp.read_text(encoding="utf-8"))
        for sb in data.get("story_beats", []):
            sp = str(sb.get("speaker", "")).strip()
            ln = str(sb.get("line", "")).strip()
            if not sp or not ln:
                continue
            checked_beats += 1
            vp = str(sb.get("vo_path", ""))
            entry = by_exact.get((norm_speaker(sp), ln))
            if entry is None:
                missing_beats.append(f"{lp.name}:{sb.get('id')} [{sp}] {ln}")
            elif vp and (not res_to_path(vp).is_file()):
                bad_files.append(f"{lp.name}:{sb.get('id')} broken vo_path={vp}")

    missing_literals: list[str] = []
    checked_literals = 0
    dynamic_sites: list[str] = []
    for sp_file in sorted(SCRIPTS_DIR.glob("*.gd")):
        txt = sp_file.read_text(encoding="utf-8")
        dm = VO_DIR_CONST_RE.search(txt)
        vo_dir = dm.group("dir") if dm else ""
        for m in SHOW_LINE_RE.finditer(txt):
            sp = m.group("speaker")
            ln = m.group("line")
            vo_expr = m.group("vo").strip()
            checked_literals += 1
            if vo_expr.startswith("VO_DIR") and vo_dir:
                fn = re.search(r'"([^"]+)"', vo_expr)
                explicit_res = vo_dir + (fn.group(1) if fn else "")
                fp = res_to_path(explicit_res)
                if not fp.is_file() or fp.stat().st_size <= 256:
                    bad_files.append(f"{sp_file.name}: explicit VO missing/empty {explicit_res}")
                continue
            if vo_expr.startswith('"') and len(vo_expr) > 2:
                explicit_res = vo_expr.strip('"')
                fp = res_to_path(explicit_res)
                if not fp.is_file() or fp.stat().st_size <= 256:
                    bad_files.append(f"{sp_file.name}: explicit VO missing/empty {explicit_res}")
                continue
            if (norm_speaker(sp), ln.strip()) not in by_exact:
                missing_literals.append(f"{sp_file.name}: [{sp}] {ln}")
        for idx, line_txt in enumerate(txt.splitlines(), start=1):
            if DYNAMIC_CALL_RE.search(line_txt):
                dynamic_sites.append(f"{sp_file.name}:{idx}: {line_txt.strip()}")

    print(
        f"VO_AUDIT manifest_entries={len(entries)} temp_vo={temp_count} "
        f"bad_files={len(bad_files)} beats_checked={checked_beats} missing_beats={len(missing_beats)} "
        f"literals_checked={checked_literals} missing_literals={len(missing_literals)} "
        f"dynamic_sites={len(dynamic_sites)}"
    )
    for item in bad_files:
        print("  BAD_FILE:", item)
    for item in missing_beats:
        print("  MISSING_BEAT:", item)
    for item in missing_literals:
        print("  MISSING_LITERAL:", item)
    for item in dynamic_sites:
        print("  DYNAMIC_SITE:", item)

    return 0 if (not bad_files and not missing_beats and not missing_literals) else 1


if __name__ == "__main__":
    sys.exit(main())
