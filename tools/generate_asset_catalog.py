#!/usr/bin/env python3
"""Generates res://data/levels/asset_catalog.json strictly from real files on disk."""

from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def build_catalog() -> dict:
    props_dir = ROOT / "assets" / "sprites" / "props"
    props = {}
    for p in sorted(props_dir.glob("*.png")):
        props[p.stem] = f"res://assets/sprites/props/{p.name}"

    enemies_dir = ROOT / "scenes" / "enemies"
    enemies = {}
    for e in sorted(enemies_dir.glob("*.tscn")):
        enemies[e.stem] = f"res://scenes/enemies/{e.name}"

    bg_dir = ROOT / "assets" / "textures" / "backgrounds"
    backdrops = sorted(p.name for p in bg_dir.glob("*.png"))

    tex_root = ROOT / "assets" / "textures"
    biome_textures = {}
    for sub in sorted(tex_root.iterdir()):
        if not sub.is_dir() or sub.name in ("backgrounds", "title_menu", "title_parallax", "env"):
            continue
        for t in sorted(sub.glob("*.png")):
            biome_textures[t.stem] = f"res://assets/textures/{sub.name}/{t.name}"

    music_dir = ROOT / "assets" / "audio" / "music"
    bgm_tracks = sorted(
        {p.stem for p in music_dir.iterdir() if p.is_file() and p.suffix.lower() in (".ogg", ".mp3", ".wav")}
    )

    dialogue_ids: list[str] = []
    dlg_file = ROOT / "data" / "dialogue_s1.json"
    if dlg_file.exists():
        dialogue_ids = sorted(json.loads(dlg_file.read_text(encoding="utf-8")).keys())

    catalog = {
        "schema_version": 1,
        "props": props,
        "prop_ids": sorted(props.keys()),
        "enemies": enemies,
        "archetype_ids": sorted(enemies.keys()),
        "boss_ids": sorted(k for k in enemies if k.startswith("boss_")),
        "backdrops": backdrops,
        "biome_textures": biome_textures,
        "biome_texture_ids": sorted(biome_textures.keys()),
        "bgm_tracks": bgm_tracks,
        "dialogue_ids": dialogue_ids,
    }
    return catalog


def main() -> int:
    out_path = ROOT / "data" / "levels" / "asset_catalog.json"
    out_path.parent.mkdir(parents=True, exist_ok=True)
    cat = build_catalog()
    out_path.write_text(json.dumps(cat, indent=2) + "\n", encoding="utf-8")
    print(
        f"CATALOG_OK props={len(cat['prop_ids'])} enemies={len(cat['archetype_ids'])} "
        f"backdrops={len(cat['backdrops'])} biome_tex={len(cat['biome_texture_ids'])} "
        f"bgm={len(cat['bgm_tracks'])} dialogue={len(cat['dialogue_ids'])}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
