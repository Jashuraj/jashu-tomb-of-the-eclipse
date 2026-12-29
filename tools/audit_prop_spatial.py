#!/usr/bin/env python3
"""Static spatial audit for Season 1 reboot props, grounding, deck bounds, and sniper LOS.

Strict D08 protection: reads only data/season_1_reboot/levels/s1r_l03..l16.json.
Never touches data/levels/s1_l02.json or any legacy L02 resource.
"""
from __future__ import annotations

import json
import pathlib
import sys
from typing import Any

from PIL import Image

ROOT = pathlib.Path(__file__).resolve().parent.parent
REBOOT_DIR = ROOT / "data" / "season_1_reboot" / "levels"
OUT_JSON = ROOT / "AI_BRIDGE" / "PROP_SPATIAL_AUDIT.json"

FLOOR_REAR_Z_MIN = -2.0
WALL_MOUNT_TOKENS = (
    "banner",
    "sconce",
    "torch",
    "lamp",
    "lantern",
    "sign",
    "decal",
    "claw",
    "mural",
    "relief",
    "window",
    "pipe",
    "chain",
    "arch",
    "crate_hang",
)
# Mirrors s1r_level_base.gd _build_decorative_props rear clamp.
SAFE_FLOOR_CLAMP_Z = -1.72

_alpha_cache: dict[str, tuple[int, int, int, int]] = {}


def alpha_metrics(res_path: str) -> tuple[int, int, int, int]:
    """Return (width, height, bottom_transparent_px, top_transparent_px) using alpha > 16."""
    if res_path in _alpha_cache:
        return _alpha_cache[res_path]
    if not res_path.startswith("res://"):
        return (0, 0, 0, 0)
    disk = ROOT / res_path.removeprefix("res://")
    if not disk.is_file():
        return (-1, -1, 0, 0)
    img = Image.open(disk).convert("RGBA")
    w, h = img.size
    a = img.getchannel("A")
    bbox = a.point(lambda v: 255 if v > 16 else 0).getbbox()
    if bbox is None:
        res = (w, h, h, 0)
    else:
        _, top_y, _, bot_y = bbox
        res = (w, h, h - bot_y, top_y)
    _alpha_cache[res_path] = res
    return res


def floor_top_under_x(floors: list[dict[str, Any]], x: float) -> float | None:
    best: float | None = None
    for fl in floors:
        xs = float(fl.get("x_start", 0.0))
        xe = float(fl.get("x_end", 0.0))
        if xs - 0.15 <= x <= xe + 0.15:
            ty = float(fl.get("top_y", 0.0))
            if best is None or ty > best:
                best = ty
    return best


def is_wall_or_vista(pr: dict[str, Any]) -> bool:
    asset = str(pr.get("asset", "")).lower()
    pid = str(pr.get("id", "")).lower()
    layer = str(pr.get("depth_layer", "")).lower()
    if layer in ("foreground", "vista", "sky", "wall"):
        return True
    if any(tok in asset or tok in pid for tok in WALL_MOUNT_TOKENS):
        # Free-standing street lamps/pillars with floor positions aren't wall decals.
        if "pillar" in asset or "obelisk" in asset or "stela" in asset or "statue" in asset:
            return False
        if "tent" in asset or "boulder" in asset or "rock" in asset:
            return False
        return True
    return False


def main() -> int:
    findings: list[dict[str, Any]] = []
    missing_assets: list[dict[str, Any]] = []
    grounding_issues: list[dict[str, Any]] = []
    rear_deck_issues: list[dict[str, Any]] = []
    sniper_los: list[dict[str, Any]] = []
    enemy_overlaps: list[dict[str, Any]] = []
    wall_run_summary: list[dict[str, Any]] = []
    switch_puzzles: list[dict[str, Any]] = []

    total_props = 0
    for lvl in range(3, 17):
        path = REBOOT_DIR / f"s1r_l{lvl:02d}.json"
        if not path.is_file():
            continue
        data = json.loads(path.read_text(encoding="utf-8"))
        floors = data.get("floors", [])
        props = data.get("props", [])
        enemies = data.get("enemies", [])
        puzzles = data.get("puzzles", [])
        wall_runs = data.get("wall_runs", [])

        wall_run_summary.append({
            "level": f"L{lvl:02d}",
            "count": len(wall_runs),
            "collapsing": sum(1 for w in wall_runs if w.get("collapsing")),
            "premature_before_l05": lvl < 5 and len(wall_runs) > 0,
        })
        for pz in puzzles:
            if pz.get("sprite") == "switch":
                switch_puzzles.append({"level": f"L{lvl:02d}", "id": pz.get("id")})

        for pr in props:
            total_props += 1
            pid = str(pr.get("id", ""))
            asset = str(pr.get("asset", ""))
            pos = pr.get("position", [0.0, 0.0, 0.0])
            px, py, pz_coord = float(pos[0]), float(pos[1]), float(pos[2])
            scale = float(pr.get("scale", 0.002))
            wall_or_vista = is_wall_or_vista(pr)

            w, h, bot_pad, _ = alpha_metrics(asset)
            if w == -1:
                missing_assets.append({"level": f"L{lvl:02d}", "id": pid, "asset": asset})
                continue

            fl_y = floor_top_under_x(floors, px)
            # Mirror runtime clamp for floor-standing props.
            effective_z = pz_coord if wall_or_vista or pz_coord >= -1.78 else SAFE_FLOOR_CLAMP_Z
            if not wall_or_vista and pz_coord < FLOOR_REAR_Z_MIN:
                rear_deck_issues.append({
                    "level": f"L{lvl:02d}",
                    "id": pid,
                    "asset": asset,
                    "authored_z": round(pz_coord, 3),
                    "runtime_clamped_z": round(effective_z, 3),
                    "note": "Clamped onto deck inside s1r_level_base.gd with contact shadow",
                })

            if not wall_or_vista and fl_y is not None and h > 0:
                alpha_half_h = (h * 0.5 - bot_pad) * scale
                visible_bot_y = py - alpha_half_h
                diff = visible_bot_y - fl_y
                if abs(diff) > 0.12:
                    grounding_issues.append({
                        "level": f"L{lvl:02d}",
                        "id": pid,
                        "asset": asset,
                        "floor_y": round(fl_y, 3),
                        "visible_bot_y": round(visible_bot_y, 3),
                        "diff_m": round(diff, 3),
                    })

        for en in enemies:
            eid = str(en.get("id", ""))
            etype = str(en.get("archetype", en.get("type", "")))
            epos = en.get("position", [float(en.get("x", 0.0)), float(en.get("y", 0.0)), float(en.get("z", 0.0))])
            ex, ey, ez = float(epos[0]), float(epos[1]), float(epos[2])
            blockers = []
            for pr in props:
                ppos = pr.get("position", [0.0, 0.0, 0.0])
                px, py, pz_coord = float(ppos[0]), float(ppos[1]), float(ppos[2])
                if abs(px - ex) < 1.8 and abs(pz_coord - ez) < 1.2 and abs(py - ey) < 2.2:
                    blockers.append(str(pr.get("id", "")))
            if blockers:
                enemy_overlaps.append({
                    "level": f"L{lvl:02d}",
                    "enemy_id": eid,
                    "type": etype,
                    "blockers": blockers,
                })
            if etype == "ironwing_rifle":
                fl_y = floor_top_under_x(floors, ex)
                sniper_los.append({
                    "level": f"L{lvl:02d}",
                    "enemy_id": eid,
                    "x": round(ex, 2),
                    "y": round(ey, 2),
                    "z": round(ez, 2),
                    "floor_supported": fl_y is not None,
                    "nearby_blockers": blockers,
                })

    report = {
        "scope": "data/season_1_reboot/levels/s1r_l03..l16.json (D08 legacy L02 excluded)",
        "total_props": total_props,
        "missing_assets": missing_assets,
        "grounding_issues_gt_12cm": grounding_issues,
        "rear_deck_z_clamped_at_runtime": rear_deck_issues,
        "enemy_prop_overlaps": enemy_overlaps,
        "sniper_count": len(sniper_los),
        "sniper_los_blocked": [s for s in sniper_los if s["nearby_blockers"]],
        "sniper_los": sniper_los,
        "wall_run_summary": wall_run_summary,
        "generic_switch_puzzles_remaining": switch_puzzles,
    }
    OUT_JSON.parent.mkdir(parents=True, exist_ok=True)
    OUT_JSON.write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")

    print(
        f"PROP_SPATIAL_AUDIT: total_props={total_props} missing={len(missing_assets)} "
        f"grounding_gt12cm={len(grounding_issues)} rear_z_clamped={len(rear_deck_issues)} "
        f"enemy_overlaps={len(enemy_overlaps)} snipers={len(sniper_los)} "
        f"snipers_blocked={len(report['sniper_los_blocked'])} "
        f"switch_puzzles={len(switch_puzzles)} "
        f"premature_wr={sum(1 for w in wall_run_summary if w['premature_before_l05'])}"
    )
    if missing_assets or grounding_issues or switch_puzzles or any(w["premature_before_l05"] for w in wall_run_summary):
        if grounding_issues:
            print("GROUNDING_ISSUES:", grounding_issues[:10])
        if missing_assets:
            print("MISSING_ASSETS:", missing_assets[:10])
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
