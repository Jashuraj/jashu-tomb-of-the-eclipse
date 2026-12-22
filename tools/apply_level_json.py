#!/usr/bin/env python3
"""Validates s1_l<XX>.json against schema_v1.json + asset_catalog.json,
applies metadata non-destructively to s1_l<XX>_*.tscn, and runs run_pipeline.py."""

from __future__ import annotations

import argparse
import hashlib
import json
import math
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEVELS_DATA = ROOT / "data" / "levels"
SCENES_DIR = ROOT / "scenes" / "levels"


def _is_num(v: object) -> bool:
    return isinstance(v, (int, float)) and not isinstance(v, bool) and math.isfinite(float(v))


def _support_top_y(geo: dict, x: float, y: float) -> float | None:
    best_y: float | None = None
    best_dy = 1e9
    for f in geo.get("floors", []):
        if f["x_start"] - 0.6 <= x <= f["x_end"] + 0.6:
            dy = abs(y - f["top_y"])
            if dy < best_dy:
                best_dy = dy
                best_y = float(f["top_y"])
    for p in geo.get("platforms", []):
        hw = float(p["width"]) * 0.5 + 0.6
        if p["x"] - hw <= x <= p["x"] + hw:
            dy = abs(y - p["y"])
            if dy < best_dy:
                best_dy = dy
                best_y = float(p["y"])
    return best_y


def validate_level(data: dict, catalog: dict) -> list[str]:
    errs: list[str] = []
    req_top = ["schema_version", "meta", "geometry", "props", "enemies", "gates_and_switches", "collectibles_and_story"]
    for k in req_top:
        if k not in data:
            errs.append(f"Missing top-level field: {k}")
    if errs:
        return errs
    if data.get("schema_version") != 1:
        errs.append(f"Invalid schema_version: {data.get('schema_version')}")

    meta = data["meta"]
    spawn = meta.get("spawn_point", [])
    if not (isinstance(spawn, list) and len(spawn) == 3 and all(_is_num(v) for v in spawn)):
        errs.append("meta.spawn_point must be 3 finite numbers")
        spawn = [0.0, 0.0, 0.0]

    bds = set(catalog.get("backdrops", []))
    bts = set(catalog.get("biome_texture_ids", []))
    bgms = set(catalog.get("bgm_tracks", []))
    prop_ids = set(catalog.get("prop_ids", []))
    arch_ids = set(catalog.get("archetype_ids", []))
    dlg_ids = set(catalog.get("dialogue_ids", []))

    if meta.get("backdrop_file") and meta["backdrop_file"] not in bds:
        errs.append(f"Unknown backdrop_file: {meta['backdrop_file']}")
    if meta.get("biome_texture") and meta["biome_texture"] not in bts:
        errs.append(f"Unknown biome_texture: {meta['biome_texture']}")
    if meta.get("bgm_track") and meta["bgm_track"] not in bgms:
        errs.append(f"Unknown bgm_track: {meta['bgm_track']}")

    geo = data["geometry"]
    # Build merged horizontal traversal intervals to validate unreachable gaps > 6.2 m.
    intervals: list[tuple[float, float]] = []
    for f in geo.get("floors", []):
        if not all(_is_num(f.get(k)) for k in ("x_start", "x_end", "top_y", "thickness")):
            errs.append(f"Non-finite floor numeric field: {f.get('id')}")
            continue
        intervals.append((float(f["x_start"]), float(f["x_end"])))
    for p in geo.get("platforms", []):
        if not all(_is_num(p.get(k)) for k in ("x", "y", "width", "height")):
            errs.append(f"Non-finite platform numeric field: {p.get('id')}")
            continue
        hw = float(p["width"]) * 0.5
        intervals.append((float(p["x"]) - hw, float(p["x"]) + hw))
    for w in geo.get("wall_runs", []):
        if not all(_is_num(w.get(k)) for k in ("x_start", "x_end", "base_y", "height")):
            errs.append(f"Non-finite wall_run numeric field: {w.get('id')}")
            continue
        intervals.append((float(w["x_start"]) - 0.8, float(w["x_end"]) + 0.8))

    if intervals:
        intervals.sort()
        cur_end = intervals[0][1]
        for s0, s1 in intervals[1:]:
            gap = s0 - cur_end
            if gap > 6.2:
                errs.append(f"Unreachable gap {gap:.2f}m between {cur_end:.2f} and {s0:.2f} (> 6.2m without assist)")
            cur_end = max(cur_end, s1)

    # Validate KillZones do not touch SpawnPoint.
    sx, sy = float(spawn[0]), float(spawn[1])
    for kz in geo.get("kill_zones", []):
        if not all(_is_num(kz.get(k)) for k in ("x_start", "x_end", "top_y")):
            errs.append("Non-finite kill_zone field")
            continue
        if float(kz["x_start"]) - 0.5 <= sx <= float(kz["x_end"]) + 0.5 and sy <= float(kz["top_y"]) + 0.5:
            errs.append(f"KillZone touches SpawnPoint ({sx:.2f}, {sy:.2f})")

    # Validate props against catalog + grounding <= 0.05 m unless airborne.
    for pr in data.get("props", []):
        pid = pr.get("prop_id", "")
        if pid not in prop_ids:
            errs.append(f"Unknown prop_id '{pid}' on {pr.get('id')}")
        if not all(_is_num(pr.get(k)) for k in ("x", "y", "z", "scale")):
            errs.append(f"Non-finite prop numeric field on {pr.get('id')}")
            continue
        if bool(pr.get("grounded_to_floor", False)) and not bool(pr.get("airborne", False)):
            hh = float(pr.get("sprite_half_h", 0.0))
            bottom_y = float(pr["y"]) - hh
            sup = _support_top_y(geo, float(pr["x"]), bottom_y)
            if sup is not None and abs(bottom_y - sup) > 0.055:
                errs.append(f"Floating prop '{pr.get('id')}': bottom={bottom_y:.3f} vs deck={sup:.3f} (>0.05m)")

    # Validate enemies.
    for en in data.get("enemies", []):
        aid = en.get("archetype_id", "")
        if aid not in arch_ids:
            errs.append(f"Unknown archetype_id '{aid}' on {en.get('id')}")
        if not all(_is_num(en.get(k)) for k in ("x", "y", "z", "aggro_range", "patrol_min_x", "patrol_max_x")):
            errs.append(f"Non-finite enemy field on {en.get('id')}")
        if en.get("facing") not in (-1, 1):
            errs.append(f"Invalid enemy facing on {en.get('id')}: {en.get('facing')}")

    # Validate story dialogue_ids when supplied.
    cs = data.get("collectibles_and_story", {})
    for grp in ("lore_notes", "story_beats"):
        for item in cs.get(grp, []):
            did = str(item.get("dialogue_id", "")).strip()
            if did and did not in dlg_ids:
                errs.append(f"Unknown dialogue_id '{did}' in {grp}/{item.get('id')}")

    return errs


def patch_tscn_metadata(tscn_path: Path, json_res_path: str, sha256_hex: str, spawn: list[float], bgm: str = "", biome_tex: str = "") -> None:
    txt = tscn_path.read_text(encoding="utf-8")
    sx, sy, sz = (round(float(v), 4) for v in spawn)
    pat_jashu = re.compile(
        r'(\[node name="Jashu" parent="\." instance=[^\n]+\]\ntransform = Transform3D\([^)]*\))',
        re.M,
    )
    m = pat_jashu.search(txt)
    if m:
        block = m.group(1)
        new_block = re.sub(
            r'Transform3D\(([^,]+,[^,]+,[^,]+,[^,]+,[^,]+,[^,]+,[^,]+,[^,]+,[^,]+),\s*[-0-9.eE]+,\s*[-0-9.eE]+,\s*[-0-9.eE]+\)',
            lambda mm: f"Transform3D({mm.group(1)}, {sx}, {sy}, {sz})",
            block,
        )
        txt = txt[: m.start()] + new_block + txt[m.end() :]

    pairs = [
        ("metadata/level_json_path", json_res_path),
        ("metadata/level_json_sha256", sha256_hex),
        ("metadata/bgm_track", bgm),
        ("metadata/biome_texture", biome_tex),
    ]
    for key, val in pairs:
        if not val:
            continue
        line = f'{key} = "{val}"'
        if f"{key} =" in txt:
            txt = re.sub(rf'{re.escape(key)} = "[^"]*"', line, txt)
        else:
            txt = re.sub(r'(script = ExtResource\("1_[^"]+"\)\n)', r'\1' + line + "\n", txt, count=1)

    tscn_path.write_text(txt, encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("json_file", nargs="?", default="", help="Path to s1_l<XX>.json")
    parser.add_argument("--all", action="store_true", help="Validate & apply all s1_l01..s1_l20.json.")
    parser.add_argument("--no-pipeline", action="store_true", help="Validate & patch without re-running full pipeline.")
    args = parser.parse_args()

    cat_path = LEVELS_DATA / "asset_catalog.json"
    if not cat_path.exists():
        print("ERROR: Missing asset_catalog.json", file=sys.stderr)
        return 1
    catalog = json.loads(cat_path.read_text(encoding="utf-8"))

    targets: list[Path] = []
    if args.all:
        targets = sorted(LEVELS_DATA.glob("s1_l[0-9][0-9].json"))
    elif args.json_file:
        targets = [Path(args.json_file).resolve()]
    else:
        print("ERROR: Pass a JSON path or --all", file=sys.stderr)
        return 1

    for jpath in targets:
        if not jpath.exists():
            print(f"ERROR: Missing JSON file: {jpath}", file=sys.stderr)
            return 1
        raw = jpath.read_text(encoding="utf-8")
        data = json.loads(raw)
        errs = validate_level(data, catalog)
        if errs:
            print(f"VALIDATION FAILED ({len(errs)} errors) for {jpath.name}:", file=sys.stderr)
            for e in errs:
                print("  - " + e, file=sys.stderr)
            return 1
        lvl_num = int(data["meta"]["level_num"])
        matches = sorted(SCENES_DIR.glob(f"s1_l{lvl_num:02d}_*.tscn"))
        if not matches:
            print(f"ERROR: No .tscn matching s1_l{lvl_num:02d}_*.tscn", file=sys.stderr)
            return 1
        tscn_path = matches[0]
        sha = hashlib.sha256(raw.encode("utf-8")).hexdigest()[:16]
        rel_res = "res://data/levels/" + jpath.name
        patch_tscn_metadata(
            tscn_path,
            rel_res,
            sha,
            data["meta"]["spawn_point"],
            str(data["meta"].get("bgm_track", "")),
            str(data["meta"].get("biome_texture", "")),
        )
        print(f"APPLIED_OK L{lvl_num:02d} -> {tscn_path.name} (sha={sha})")

    if not args.no_pipeline:
        pipe = subprocess.run([sys.executable, str(ROOT / "tools" / "run_pipeline.py"), "--full", "--skip-vo"], cwd=str(ROOT))
        return pipe.returncode
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
