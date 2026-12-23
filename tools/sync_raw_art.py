#!/usr/bin/env python3
"""Universal single-folder asset scanner for raw_art/ (recursive, newest-wins).

Routes newly dropped files automatically by filename pattern:
  - bg_l*.png               -> 6% edge crop, 1920x1080 -> assets/textures/backgrounds/
  - tex_*.png               -> 7% edge crop, 512x512 seamless -> assets/textures/ (in-place if matched)
  - *_ref_right.png         -> 128x128 dark circular portrait -> assets/sprites/ui/<name>_portrait.png
  - l*_*.{mp3,ogg,wav}      -> loudnorm looping OGG -> assets/audio/music/
  - theme_*.{mp3,ogg,wav}   -> loudnorm looping OGG -> assets/audio/music/

Skips up-to-date destinations unless --force is passed.
"""

from __future__ import annotations

import argparse
import re
import shutil
import subprocess
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

from make_npc_portraits import OUT_SIZE as PORTRAIT_SIZE, make_midnight_dock_backdrop, remove_outer_bg_safe
from pack_batch4_assets import make_seamless_tile, patch_watermark_by_template
from remove_gemini_wm import remove_gemini_watermark

ROOT = Path(__file__).resolve().parent.parent
RAW_ROOT = ROOT / "raw_art"
OUT_BG = ROOT / "assets" / "textures" / "backgrounds"
OUT_TITLE_PARALLAX = ROOT / "assets" / "textures" / "title_parallax"
OUT_TITLE_MENU = ROOT / "assets" / "textures" / "title_menu"
OUT_TEX_ROOT = ROOT / "assets" / "textures"
OUT_UI = ROOT / "assets" / "sprites" / "ui"
OUT_ENEMIES = ROOT / "assets" / "sprites" / "enemies"
OUT_MUSIC = ROOT / "assets" / "audio" / "music"
OUT_SFX = ROOT / "assets" / "audio" / "sfx"

TITLE_PARALLAX_NAMES = {
    "title_master_keyart.png": "opaque",
    "title_layer0_sanctuary.png": "opaque",
    "title_layer2_jashu_pillar.png": "chroma",
    "title_layer3_left_monolith.png": "chroma",
}
MENU_PARALLAX_NAMES = {
    "menu_ruins_bg.png": "opaque",
    "menu_mummy.png": "chroma",
    "menu_hunter_back.png": "chroma",
}
OUT_PROPS = ROOT / "assets" / "sprites" / "props"
TITLE_PARALLAX_SIZE = (2112, 1188)
PROOF_TITLE_PARALLAX_PATH = RAW_ROOT / "title_parallax_check.png"
PROOF_TITLE_MENU_PATH = RAW_ROOT / "menu_mummy_check.png"

AUDIO_EXTS = {".mp3", ".ogg", ".wav", ".m4a", ".flac"}
IMAGE_EXTS = {".png", ".jpg", ".jpeg", ".webp"}
SKIP_DIR_NAMES = {"fails", "__pycache__", "_audit_sheets"}
SKIP_PORTRAIT_STEMS = {
    "jashu", "smuggler", "rifleman", "ironwing_shield", "tomb_crawler", "khopesh", "rashid",
    "knife_flanker", "breacher_shotgun", "cultist_brute", "saboteur_grenadier", "scarab_swarm",
}
SKIP_AUDIO_STEMS = {"l15_sinai_cliff1", "l17_turquoise_tombs1"}

EXPLORE_BGM_STEMS = {"l7_bent_interior", "l9_red_kiln", "l12_nile_barge", "l15_sinai_cliff", "l17_turquoise_tombs"}
COMBAT_BGM_STEMS = {"l10_aswan_quarry", "boss_duel_finale", "boss_sand_warden"}

KNOWN_TEX_SUBDIRS: dict[str, str] = {
    "tex_pyramid_limestone.png": "bent_pyramid",
    "tex_desert_sand.png": "bent_pyramid",
    "tex_corbelled_stone.png": "bent_pyramid",
    "tex_crypt_floor.png": "two_doors",
    "tex_twin_door.png": "two_doors",
    "tex_red_pyramid_stone.png": "red_pyramid",
    "tex_aswan_granite.png": "aswan_quarry",
    "tex_sinai_cliff.png": "sinai_cliff",
    "tex_turquoise_mine.png": "turquoise_mine",
}

CANONICAL_BG_PREFIXES: dict[str, str] = {
    "bg_l1": "bg_l1_pier_nine.png",
    "bg_l2": "bg_l2_cairo_museum.png",
    "bg_l3": "bg_l3_viaduct_chase.png",
    "bg_l4": "bg_l4_auction_ship.png",
    "bg_l5": "bg_l5_bent_pyramid.png",
    "bg_l6": "bg_l6_two_doors.png",
    "bg_l7": "bg_l7_the_angle_breaks.png",
    "bg_l8": "bg_l8_red_dust_workbench.png",
    "bg_l9": "bg_l9_red_pyramid.png",
    "bg_l10": "bg_l10_aswan_quarry.png",
    "bg_l11": "bg_l11_pink_stone_echo.png",
    "bg_l12": "bg_l12_barge_on_nile.png",
    "bg_l13": "bg_l13_quarry_kiln.png",
    "bg_l14": "bg_l14_granite_cage.png",
    "bg_l15": "bg_l15_climb_to_mefkat.png",
    "bg_l16": "bg_l16_forest_of_stones.png",
    "bg_l17": "bg_l17_first_alphabet.png",
    "bg_l18": "bg_l18_turquoise_cave.png",
    "bg_l19": "bg_l19_broken_seal.png",
    "bg_l20": "bg_l20_oath_stone.png",
}

STRIP_FAMILY_PREFIXES = (
    "strip_sand_warden_",
    "strip_linen_husk_",
    "strip_tomb_crawler_",
    "strip_khopesh_guardian_",
    "strip_rashid_",
    "strip_kareem_",
    "strip_knife_flanker_",
    "strip_breacher_shotgun_",
    "strip_cultist_brute_",
    "strip_saboteur_grenadier_",
    "strip_scarab_swarm_",
)
GROUPED_BGM_STEMS = {
    "l7_bent_interior",
    "l9_red_kiln",
    "l10_aswan_quarry",
    "l12_nile_barge",
    "l15_sinai_cliff",
    "l17_turquoise_tombs",
    "boss_duel_finale",
}
BG_RE = re.compile(r"^(bg_l\d+)", re.IGNORECASE)
AUDIO_RE = re.compile(r"^(l\d+_|theme_|boss_)", re.IGNORECASE)
SFX_RE = re.compile(r"^sfx_", re.IGNORECASE)
PROOF_BG_PATH = RAW_ROOT / "batch6_bg_check.png"


def _should_skip_file(path: Path) -> bool:
    if any(part.lower() in SKIP_DIR_NAMES for part in path.parts):
        return True
    name_l = path.name.lower()
    if name_l in {".gdignore", ".sync_manifest.json"} or name_l.endswith(".import"):
        return True
    if name_l.startswith("temp") or name_l.endswith("_check.png") or name_l.endswith("_preview.png"):
        return True
    return False


def _normalize_stem(stem: str) -> str:
    s = re.sub(r"\s*\(\d+\)\s*$", "", stem.strip().lower())
    s = re.sub(r"[\s\-]+", "_", s)
    return s


def _collect_newest_files() -> tuple[dict[str, Path], dict[str, Path]]:
    """Return (image_map by lower filename, audio_map by lower stem), newest mtime wins."""
    images: dict[str, Path] = {}
    audio: dict[str, Path] = {}
    if not RAW_ROOT.exists():
        return images, audio
    for p in RAW_ROOT.rglob("*"):
        if not p.is_file() or _should_skip_file(p):
            continue
        ext_l = p.suffix.lower()
        if ext_l in IMAGE_EXTS:
            key = _normalize_stem(p.stem) + ".png"
            prev = images.get(key)
            if prev is None or p.stat().st_mtime > prev.stat().st_mtime:
                images[key] = p
        elif ext_l in AUDIO_EXTS:
            key = _normalize_stem(p.stem)
            prev = audio.get(key)
            if prev is None or p.stat().st_mtime > prev.stat().st_mtime:
                audio[key] = p
    return images, audio


def _build_existing_texture_map() -> dict[str, Path]:
    """Map lower tex_*.png filename -> existing path under assets/textures/ (excluding backgrounds/)."""
    mapping: dict[str, Path] = {}
    if not OUT_TEX_ROOT.exists():
        return mapping
    for p in OUT_TEX_ROOT.rglob("tex_*.png"):
        if "backgrounds" in [part.lower() for part in p.parts]:
            continue
        mapping[p.name.lower()] = p
    return mapping


def _is_up_to_date(src: Path, dst: Path, force: bool) -> bool:
    return (not force) and dst.exists() and (src.stat().st_mtime <= dst.stat().st_mtime)


def _resolve_bg_dest(filename: str) -> Path:
    m = BG_RE.match(filename)
    if m:
        canon = CANONICAL_BG_PREFIXES.get(m.group(1).lower())
        if canon:
            return OUT_BG / canon
    return OUT_BG / filename.lower()


def _crop_to_16_9(rgb: np.ndarray, box: tuple[int, int, int, int]) -> np.ndarray:
    """Trim box symmetrically to exact 16:9 ratio without distortion."""
    x0, y0, x1, y1 = box
    cw = max(16, x1 - x0)
    ch = max(9, y1 - y0)
    target = 16.0 / 9.0
    if (cw / float(ch)) > target:
        new_w = int(round(ch * target))
        dx = (cw - new_w) // 2
        x0 += dx
        x1 = x0 + new_w
    else:
        new_h = int(round(cw / target))
        dy = (ch - new_h) // 2
        y0 += dy
        y1 = y0 + new_h
    return rgb[y0:y1, x0:x1]


def _process_title_parallax_plate(src: Path, dst: Path, mode: str, dry_run: bool) -> None:
    if dry_run:
        print(f"[DRY] TITLE PLATE ({mode}): {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)}")
        return
    dst.parent.mkdir(parents=True, exist_ok=True)
    if mode == "opaque":
        rgb = np.array(Image.open(src).convert("RGB"), dtype=np.uint8)
        rgb, wm_removed = remove_gemini_watermark(rgb, corr_threshold=0.22)
        h, w, _ = rgb.shape
        # Balanced 8% total edge trim (4% per side) to strip border artifacts & corner watermark cleanly.
        mx = int(round(w * 0.04))
        my = int(round(h * 0.04))
        crop = _crop_to_16_9(rgb, (mx, my, w - mx, h - my))
        Image.fromarray(crop, mode="RGB").resize(TITLE_PARALLAX_SIZE, Image.Resampling.LANCZOS).save(dst, "PNG")
        print(f"[OK] TITLE PLATE (opaque): {src.name} -> {dst.relative_to(ROOT)} (2112x1188, wm_deblended={wm_removed})")
        return

    import cv2
    rgba = np.array(Image.open(src).convert("RGBA"), dtype=np.uint8)
    h, w, _ = rgba.shape
    # Force bottom-right 8%x8% corner to pure neon green #00FF00 to delete corner watermark cleanly.
    cy0 = int(round(h * 0.92))
    cx0 = int(round(w * 0.92))
    rgba[cy0:h, cx0:w, 0] = 0
    rgba[cy0:h, cx0:w, 1] = 255
    rgba[cy0:h, cx0:w, 2] = 0
    rgba[cy0:h, cx0:w, 3] = 255

    r = rgba[:, :, 0].astype(np.int16)
    g = rgba[:, :, 1].astype(np.int16)
    b = rgba[:, :, 2].astype(np.int16)
    max_rb = np.maximum(r, b)
    # Strict vivid chroma-key so pale cyan fracture veins stay 100% opaque.
    is_green = (g >= 175) & ((g - max_rb) >= 85)
    alpha = np.where(is_green, 0, 255).astype(np.uint8)

    # Also drop tiny isolated opaque green-halo specks (area < 180 px).
    num_lbl, lbl_img, stats, _ = cv2.connectedComponentsWithStats((alpha > 0).astype(np.uint8), connectivity=8)
    clean_alpha = np.zeros((h, w), dtype=np.uint8)
    for lbl in range(1, num_lbl):
        if int(stats[lbl, cv2.CC_STAT_AREA]) >= 180:
            clean_alpha[lbl_img == lbl] = 255
    alpha = clean_alpha

    # 2-pass edge green-despill + bright neon fringe drop.
    kernel = np.ones((3, 3), dtype=np.uint8)
    out = rgba.copy()
    for _ in range(2):
        touches_trans = cv2.dilate((alpha == 0).astype(np.uint8), kernel, iterations=1) > 0
        # Kill residual high-green fringe pixels touching transparency.
        rr = out[:, :, 0].astype(np.int16)
        gg = out[:, :, 1].astype(np.int16)
        bb = out[:, :, 2].astype(np.int16)
        mrb = np.maximum(rr, bb)
        fringe = (alpha > 0) & touches_trans & (gg >= 135) & ((gg - mrb) >= 42)
        alpha[fringe] = 0
        # Soft despill strictly on green-dominant edge pixels (preserve cyan where B >= G - 18).
        edge_spill = (alpha > 0) & touches_trans & (gg > mrb) & ((gg - bb) > 18)
        out[:, :, 1][edge_spill] = mrb[edge_spill].astype(np.uint8)

    out[:, :, 3] = alpha
    # Mild global despill on any remaining vivid neon pixels without touching cyan veins.
    rr = out[:, :, 0].astype(np.int16)
    gg = out[:, :, 1].astype(np.int16)
    bb = out[:, :, 2].astype(np.int16)
    mrb = np.maximum(rr, bb)
    vivid_leak = (out[:, :, 3] > 0) & (gg >= 175) & ((gg - mrb) >= 85)
    out[:, :, 1][vivid_leak] = mrb[vivid_leak].astype(np.uint8)

    resized = Image.fromarray(out, mode="RGBA").resize(TITLE_PARALLAX_SIZE, Image.Resampling.LANCZOS)
    res_arr = np.array(resized, dtype=np.uint8)
    # Keep smooth edges while wiping any faint green Lanczos bleed in transparent regions.
    res_arr[:, :, 0][res_arr[:, :, 3] <= 4] = 0
    res_arr[:, :, 1][res_arr[:, :, 3] <= 4] = 0
    res_arr[:, :, 2][res_arr[:, :, 3] <= 4] = 0
    res_arr[:, :, 3][res_arr[:, :, 3] <= 4] = 0
    Image.fromarray(res_arr, mode="RGBA").save(dst, "PNG")
    fg_pct = (res_arr[:, :, 3] > 128).mean() * 100.0
    print(f"[OK] TITLE PLATE (chroma): {src.name} -> {dst.relative_to(ROOT)} (2112x1188, fg={fg_pct:.1f}%)")


def _process_menu_chroma_sprite(src: Path, dst: Path, dry_run: bool) -> None:
    if dry_run:
        print(f"[DRY] MENU SPRITE (chroma): {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)}")
        return
    import cv2
    dst.parent.mkdir(parents=True, exist_ok=True)
    rgba = np.array(Image.open(src).convert("RGBA"), dtype=np.uint8)
    h, w, _ = rgba.shape
    cy0 = int(round(h * 0.90))
    cx0 = int(round(w * 0.90))
    rgba[cy0:h, cx0:w] = [0, 255, 0, 255]

    r = rgba[:, :, 0].astype(np.int16)
    g = rgba[:, :, 1].astype(np.int16)
    b = rgba[:, :, 2].astype(np.int16)
    max_rb = np.maximum(r, b)
    is_green = (g >= 155) & ((g - max_rb) >= 62)
    alpha = np.where(is_green, 0, 255).astype(np.uint8)

    # Remove tiny isolated neon green artifacts (area < 240 px).
    num_lbl, lbl_img, stats, _ = cv2.connectedComponentsWithStats((alpha > 0).astype(np.uint8), connectivity=8)
    clean_alpha = np.zeros((h, w), dtype=np.uint8)
    for lbl in range(1, num_lbl):
        if int(stats[lbl, cv2.CC_STAT_AREA]) >= 240:
            clean_alpha[lbl_img == lbl] = 255
    alpha = clean_alpha

    # 2-pass edge green-despill protecting turquoise patina where B >= G - 20.
    kernel = np.ones((3, 3), dtype=np.uint8)
    out = rgba.copy()
    for _ in range(2):
        touches_trans = cv2.dilate((alpha == 0).astype(np.uint8), kernel, iterations=1) > 0
        rr = out[:, :, 0].astype(np.int16)
        gg = out[:, :, 1].astype(np.int16)
        bb = out[:, :, 2].astype(np.int16)
        mrb = np.maximum(rr, bb)
        fringe = (alpha > 0) & touches_trans & (gg >= 120) & ((gg - mrb) >= 34)
        alpha[fringe] = 0
        edge_spill = (alpha > 0) & touches_trans & (gg > mrb) & ((gg - bb) > 20)
        out[:, :, 1][edge_spill] = mrb[edge_spill].astype(np.uint8)

    # Mild global despill on neon green reflections inside bandages/straps.
    rr = out[:, :, 0].astype(np.int16)
    gg = out[:, :, 1].astype(np.int16)
    bb = out[:, :, 2].astype(np.int16)
    mrb = np.maximum(rr, bb)
    vivid = (alpha > 0) & (gg > mrb) & ((gg - mrb) >= 24) & ((gg - bb) > 22)
    out[:, :, 1][vivid] = mrb[vivid].astype(np.uint8)
    out[:, :, 3] = alpha

    ys, xs = np.where(alpha > 0)
    if ys.size == 0:
        print(f"[SKIP] MENU SPRITE empty after keying: {src.name}")
        return
    # Tight crop with 12 px margin and cap max edge at 1024 px for fast gl_compatibility load.
    y0 = max(0, int(ys.min()) - 12)
    y1 = min(h, int(ys.max()) + 13)
    x0 = max(0, int(xs.min()) - 12)
    x1 = min(w, int(xs.max()) + 13)
    crop = out[y0:y1, x0:x1]
    ch, cw, _ = crop.shape
    scale = min(1024.0 / max(1.0, float(cw)), 1024.0 / max(1.0, float(ch)))
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(ch * scale)))
    resized = np.array(Image.fromarray(crop, mode="RGBA").resize((nw, nh), Image.Resampling.LANCZOS), dtype=np.uint8)
    resized[:, :, :3][resized[:, :, 3] <= 4] = 0
    resized[:, :, 3][resized[:, :, 3] <= 4] = 0
    Image.fromarray(resized, mode="RGBA").save(dst, "PNG")
    # Print normalized landmark stats for eye flares / muzzle tip alignment.
    rr2 = resized[:, :, 0].astype(np.int16)
    gg2 = resized[:, :, 1].astype(np.int16)
    bb2 = resized[:, :, 2].astype(np.int16)
    green_leak = int(((resized[:, :, 3] > 128) & (gg2 >= 165) & ((gg2 - np.maximum(rr2, bb2)) >= 65)).sum())
    print(f"[OK] MENU SPRITE (chroma): {src.name} -> {dst.relative_to(ROOT)} ({nw}x{nh}, green_leak={green_leak})")


def _write_title_menu_proof() -> None:
    p_bg = OUT_TITLE_MENU / "menu_ruins_bg.png"
    p_mum = OUT_TITLE_MENU / "menu_mummy.png"
    p_hun = OUT_TITLE_MENU / "menu_hunter_back.png"
    if not (p_bg.exists() or p_mum.exists() or p_hun.exists()):
        return
    canvas = Image.new("RGBA", (1840, 620), (16, 20, 31, 255))
    draw = ImageDraw.Draw(canvas)
    if p_bg.exists():
        t_bg = Image.open(p_bg).convert("RGBA").resize((760, 428), Image.Resampling.LANCZOS)
        canvas.paste(t_bg, (24, 42))
        draw.text((24, 18), "menu_ruins_bg.png (2112x1188)", fill=(230, 200, 120, 255))
    if p_mum.exists():
        m = Image.open(p_mum).convert("RGBA")
        m.thumbnail((480, 540), Image.Resampling.LANCZOS)
        canvas.paste(m, (820, 42), m)
        draw.text((820, 18), f"menu_mummy.png ({m.width}x{m.height})", fill=(230, 200, 120, 255))
    if p_hun.exists():
        hu = Image.open(p_hun).convert("RGBA")
        hu.thumbnail((480, 540), Image.Resampling.LANCZOS)
        canvas.paste(hu, (1330, 42), hu)
        draw.text((1330, 18), f"menu_hunter_back.png ({hu.width}x{hu.height})", fill=(230, 200, 120, 255))
    canvas.save(PROOF_TITLE_MENU_PATH, "PNG")
    print(f"[OK] MENU PROOF: {PROOF_TITLE_MENU_PATH.relative_to(ROOT)}")


def _write_title_parallax_proof() -> None:
    p0 = OUT_TITLE_PARALLAX / "title_layer0_sanctuary.png"
    p2 = OUT_TITLE_PARALLAX / "title_layer2_jashu_pillar.png"
    p3 = OUT_TITLE_PARALLAX / "title_layer3_left_monolith.png"
    if not (p0.exists() or p2.exists() or p3.exists()):
        return
    canvas = Image.new("RGBA", (1920, 620), (16, 20, 31, 255))
    draw = ImageDraw.Draw(canvas)
    for idx, (label, path) in enumerate([("L0 Sanctuary", p0), ("L2 Jashu+Pillar", p2), ("L3 Left Monolith", p3)]):
        ox = 20 + idx * 630
        if path.exists():
            tile = Image.open(path).convert("RGBA").resize((600, 338), Image.Resampling.LANCZOS)
            canvas.paste(tile, (ox, 36), tile)
            draw.text((ox, 16), label, fill=(230, 200, 120, 255))
    if p0.exists() and p2.exists() and p3.exists():
        comp = Image.open(p0).convert("RGBA").resize((390, 219), Image.Resampling.LANCZOS)
        l2 = Image.open(p2).convert("RGBA").resize((390, 219), Image.Resampling.LANCZOS)
        l3 = Image.open(p3).convert("RGBA").resize((390, 219), Image.Resampling.LANCZOS)
        comp = Image.alpha_composite(comp, l2)
        comp = Image.alpha_composite(comp, l3)
        canvas.paste(comp, (20, 390))
        draw.text((425, 420), "Composite Check (L0 + L2 + L3)", fill=(230, 200, 120, 255))
    canvas.save(PROOF_TITLE_PARALLAX_PATH, "PNG")
    print(f"[OK] TITLE PROOF: {PROOF_TITLE_PARALLAX_PATH.relative_to(ROOT)}")


def _process_prop_chroma(src: Path, dst: Path, dry_run: bool) -> None:
    if dry_run:
        print(f"[DRY] PROP (chroma): {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)}")
        return
    import cv2
    dst.parent.mkdir(parents=True, exist_ok=True)
    rgba = np.array(Image.open(src).convert("RGBA"), dtype=np.uint8)
    h, w, _ = rgba.shape
    cy0 = int(round(h * 0.92))
    cx0 = int(round(w * 0.92))
    rgba[cy0:h, cx0:w] = [0, 255, 0, 255]
    r = rgba[:, :, 0].astype(np.int16)
    g = rgba[:, :, 1].astype(np.int16)
    b = rgba[:, :, 2].astype(np.int16)
    mrb = np.maximum(r, b)
    # Strict vivid neon-green chroma-key (protects cyan-turquoise patina/veins and brass highlights).
    is_turquoise = (b >= g - 24) & (b >= 70)
    is_green = (g >= 175) & ((g - mrb) >= 85) & (~is_turquoise)
    alpha = np.where(is_green, 0, 255).astype(np.uint8)
    num_lbl, lbl_img, stats, _ = cv2.connectedComponentsWithStats((alpha > 0).astype(np.uint8), connectivity=8)
    clean_a = np.zeros((h, w), dtype=np.uint8)
    for lbl in range(1, num_lbl):
        if int(stats[lbl, cv2.CC_STAT_AREA]) >= 220:
            clean_a[lbl_img == lbl] = 255
    alpha = clean_a
    kernel = np.ones((3, 3), dtype=np.uint8)
    out = rgba.copy()
    for _ in range(2):
        touches = cv2.dilate((alpha == 0).astype(np.uint8), kernel, iterations=1) > 0
        rr, gg, bb = out[:, :, 0].astype(np.int16), out[:, :, 1].astype(np.int16), out[:, :, 2].astype(np.int16)
        mx = np.maximum(rr, bb)
        alpha[(alpha > 0) & touches & (gg >= 130) & ((gg - mx) >= 38) & (~is_turquoise)] = 0
        spill = (alpha > 0) & touches & (gg > mx) & (~is_turquoise)
        out[:, :, 1][spill] = mx[spill].astype(np.uint8)
    out[:, :, 3] = alpha
    # Also kill bright yellow-green headlight flare bleed on prop edges (e.g., green lamp cone on train nose).
    rr, gg, bb = out[:, :, 0].astype(np.int16), out[:, :, 1].astype(np.int16), out[:, :, 2].astype(np.int16)
    green_flare = (alpha > 0) & (gg >= 150) & ((gg - bb) >= 65) & (gg > rr + 12) & (~is_turquoise)
    alpha[green_flare] = 0
    out[:, :, 3] = alpha
    # Strip tiny isolated leftover debris after flare cleanup.
    nl2, li2, st2, _ = cv2.connectedComponentsWithStats((alpha > 0).astype(np.uint8), connectivity=8)
    ca2 = np.zeros((h, w), dtype=np.uint8)
    for lbl in range(1, nl2):
        if int(st2[lbl, cv2.CC_STAT_AREA]) >= 400:
            ca2[li2 == lbl] = 255
    alpha = ca2
    out[:, :, 3] = alpha
    # Despill subtle green reflection left in tiny cracks while protecting turquoise flecks.
    rr, gg, bb = out[:, :, 0].astype(np.int16), out[:, :, 1].astype(np.int16), out[:, :, 2].astype(np.int16)
    mx = np.maximum(rr, bb)
    crack_spill = (alpha > 0) & (gg > mx) & ((gg - mx) >= 18) & (~is_turquoise)
    out[:, :, 1][crack_spill] = mx[crack_spill].astype(np.uint8)
    ys, xs = np.where(alpha > 0)
    if ys.size == 0:
        print(f"[SKIP] PROP empty after keying: {src.name}")
        return
    crop = out[int(ys.min()):int(ys.max()) + 1, int(xs.min()):int(xs.max()) + 1]
    scale = min(1536.0 / max(1.0, float(crop.shape[1])), 768.0 / max(1.0, float(crop.shape[0])))
    nw = max(1, int(round(crop.shape[1] * scale)))
    nh = max(1, int(round(crop.shape[0] * scale)))
    resized = np.array(Image.fromarray(crop, mode="RGBA").resize((nw, nh), Image.Resampling.LANCZOS), dtype=np.uint8)
    resized[:, :, :3][resized[:, :, 3] <= 4] = 0
    resized[:, :, 3][resized[:, :, 3] <= 4] = 0
    Image.fromarray(resized, mode="RGBA").save(dst, "PNG")
    print(f"[OK] PROP (chroma): {src.name} -> {dst.relative_to(ROOT)} ({nw}x{nh})")


def _process_bg(src: Path, dst: Path, dry_run: bool) -> None:
    if dry_run:
        print(f"[DRY] BG: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)}")
        return
    dst.parent.mkdir(parents=True, exist_ok=True)
    rgb = np.array(Image.open(src).convert("RGB"), dtype=np.uint8)
    # Mathematically reverse-alpha-deblend Gemini's bottom-right diamond logo FIRST on every background.
    rgb, wm_removed = remove_gemini_watermark(rgb, corr_threshold=0.25)
    h, w, _ = rgb.shape
    canon = dst.name.lower()

    if canon == "bg_l1_pier_nine.png":
        crop = _crop_to_16_9(rgb, (0, 0, w, h))
    elif canon == "bg_l2_cairo_museum.png":
        # Light 4% floor/edge trim after exact WM removal.
        mx = int(round(w * 0.02))
        my = int(round(h * 0.02))
        crop = _crop_to_16_9(rgb, (mx, my, w - mx, h - my))
    elif canon == "bg_l3_viaduct_chase.png":
        # Crop bottom 26% (removes full painted parapet/handrail top tube).
        y1 = int(round(h * 0.74))
        crop = _crop_to_16_9(rgb, (0, 0, w, y1))
    elif canon == "bg_l4_auction_ship.png":
        # Crop bottom 19% (removes painted steel deck bollards).
        y1 = int(round(h * 0.81))
        crop = _crop_to_16_9(rgb, (0, 0, w, y1))
    elif canon == "bg_l5_bent_pyramid.png":
        crop = _crop_to_16_9(rgb, (0, 0, w, h))
    elif canon == "bg_l6_two_doors.png":
        crop = _crop_to_16_9(rgb, (0, 0, w, h))
    else:
        # Balanced 10% total edge trim (5% per side) strips corner watermark remnants cleanly.
        mx = int(round(w * 0.05))
        my = int(round(h * 0.05))
        crop = _crop_to_16_9(rgb, (mx, my, w - mx, h - my))

    Image.fromarray(crop, mode="RGB").resize((1920, 1080), Image.Resampling.LANCZOS).save(dst, "PNG")
    print(f"[OK] BG: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)} (1920x1080, wm_deblended={wm_removed}, src_crop={crop.shape[1]}x{crop.shape[0]})")


def _build_boss_ref_sheet(src: Path) -> None:
    """Cut sand_warden_ref_right.png into a clean 256x256 single-frame boss atlas."""
    out_sheet = ROOT / "assets" / "sprites" / "enemies" / "boss_sand_warden_sheet.png"
    out_meta = ROOT / "assets" / "sprites" / "enemies" / "boss_sand_warden_sheet_meta.json"
    out_sheet.parent.mkdir(parents=True, exist_ok=True)
    raw = np.array(Image.open(src).convert("RGBA"))
    r = raw[:, :, 0].astype(np.int16)
    g = raw[:, :, 1].astype(np.int16)
    b = raw[:, :, 2].astype(np.int16)
    is_green = (g >= 145) & (g - np.maximum(r, b) >= 48)
    cleaned = raw.copy()
    if int(is_green.sum()) > raw.shape[0] * raw.shape[1] * 0.12:
        cleaned[:, :, 3] = np.where(is_green, 0, 255).astype(np.uint8)
    else:
        cleaned = remove_outer_bg_safe(raw)
    ys, xs = np.where(cleaned[:, :, 3] > 0)
    if len(xs) == 0:
        return
    crop = Image.fromarray(cleaned[int(ys.min()):int(ys.max()) + 1, int(xs.min()):int(xs.max()) + 1], mode="RGBA")
    scale = 232.0 / max(1.0, float(crop.height))
    nw = max(1, min(248, int(round(crop.width * scale))))
    nh = max(1, min(240, int(round(crop.height * scale))))
    resized = crop.resize((nw, nh), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    canvas.paste(resized, ((256 - nw) // 2, 248 - nh), resized)
    canvas.save(out_sheet, "PNG")
    import json
    meta = {
        "frame_size": 256,
        "animations": {
            "idle": {"frames": [[0, 0]]},
            "thrust": {"frames": [[0, 0]]},
            "red_slam": {"frames": [[0, 0]]},
            "stagger": {"frames": [[0, 0]]},
            "roar": {"frames": [[0, 0]]},
            "death": {"frames": [[0, 0]]},
        },
    }
    out_meta.write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print(f"[OK] BOSS REF: {src.relative_to(RAW_ROOT)} -> {out_sheet.relative_to(ROOT)}")


def _write_bg_proof_sheet() -> None:
    """Save dark-navy contact sheet showing L1-L4 cropped panoramas and kareem_portrait.png."""
    bg_names = ["bg_l1_pier_nine.png", "bg_l2_cairo_museum.png", "bg_l3_viaduct_chase.png", "bg_l4_auction_ship.png"]
    existing = [OUT_BG / n for n in bg_names if (OUT_BG / n).exists()]
    kareem_path = OUT_UI / "kareem_portrait.png"
    if not existing and not kareem_path.exists():
        return
    canvas = Image.new("RGBA", (1520, 820), (16, 20, 31, 255))
    draw = ImageDraw.Draw(canvas)
    positions = [(24, 38), (664, 38), (24, 434), (664, 434)]
    for idx, fname in enumerate(bg_names):
        p = OUT_BG / fname
        ox, oy = positions[idx]
        if p.exists():
            thumb = Image.open(p).convert("RGB").resize((612, 344), Image.Resampling.LANCZOS)
            canvas.paste(thumb, (ox, oy))
            draw.text((ox, oy - 18), fname, fill=(230, 200, 120, 255))
            # Draw small thin white frame around bottom-right corner check zone.
            draw.rectangle([ox + 512, oy + 264, ox + 611, oy + 343], outline=(90, 200, 255, 180), width=1)
        else:
            draw.rectangle([ox, oy, ox + 612, oy + 344], outline=(80, 90, 110, 255), width=2)
            draw.text((ox + 16, oy + 16), f"MISSING: {fname}", fill=(240, 120, 120, 255))
    if kareem_path.exists():
        kp = Image.open(kareem_path).convert("RGBA").resize((192, 192), Image.Resampling.NEAREST)
        canvas.paste(kp, (1302, 54), kp)
        draw.text((1302, 32), "kareem_portrait.png", fill=(230, 200, 120, 255))
    canvas.save(PROOF_BG_PATH, "PNG")
    print(f"[OK] PROOF: {PROOF_BG_PATH.relative_to(ROOT)}")


def _process_crate_texture(src: Path, dst: Path) -> None:
    rgb = np.array(Image.open(src).convert("RGB"), dtype=np.float32)
    h, w, _ = rgb.shape
    sz = int(round(min(w, h) * 0.25))
    bl_mirrored = np.fliplr(rgb[h - sz:h, 0:sz])
    ramp = max(8, min(38, sz // 4))
    wy = np.ones(sz, dtype=np.float32)
    wx = np.ones(sz, dtype=np.float32)
    r_lin = 0.5 - 0.5 * np.cos(np.linspace(0.0, 1.0, ramp, dtype=np.float32) * np.pi)
    wy[:ramp] = r_lin
    wx[:ramp] = r_lin
    alpha = np.minimum(wy[:, None], wx[None, :])[:, :, None]
    dst_arr = rgb.copy()
    dst_arr[h - sz:h, w - sz:w] = dst_arr[h - sz:h, w - sz:w] * (1.0 - alpha) + bl_mirrored * alpha
    Image.fromarray(np.clip(dst_arr, 0, 255).astype(np.uint8), mode="RGB").resize(
        (512, 512), Image.Resampling.LANCZOS
    ).save(dst, "PNG")


def _process_texture(src: Path, dst: Path, dry_run: bool) -> None:
    if dry_run:
        print(f"[DRY] TEX: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)}")
        return
    dst.parent.mkdir(parents=True, exist_ok=True)
    if src.name.lower() == "tex_ancient_crate.png":
        _process_crate_texture(src, dst)
        print(f"[OK] TEX: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)} (512x512 crate)")
        return
    rgb = np.array(Image.open(src).convert("RGB"), dtype=np.uint8)
    h, w, _ = rgb.shape
    if h >= 1024 and w >= 1024:
        bx0, bx1 = int(w * 0.77), int(w * 0.90)
        by0, by1 = int(h * 0.77), int(h * 0.90)
        rgb = patch_watermark_by_template(rgb, (bx0, by0, bx1, by1))
    my = int(round(h * 0.07))
    mx = int(round(w * 0.07))
    cropped = Image.fromarray(rgb[my:h - my, mx:w - mx], mode="RGB")
    # Zero green-despill is run on biome tiles so tex_turquoise_mine.png keeps vivid cyan-turquoise veins.
    seamless = make_seamless_tile(cropped, out_size=512, blend_width=48)
    seamless.save(dst, "PNG")
    print(f"[OK] TEX: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)} (512x512 seamless)")


def _process_portrait(src: Path, dst: Path, dry_run: bool) -> None:
    if dry_run:
        print(f"[DRY] PORTRAIT: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)}")
        return
    dst.parent.mkdir(parents=True, exist_ok=True)
    raw = np.array(Image.open(src).convert("RGBA"))
    cleaned = remove_outer_bg_safe(raw)
    alpha = cleaned[:, :, 3] > 0
    ys, _xs = np.where(alpha)
    if len(ys) == 0:
        print(f"[SKIP] PORTRAIT empty after bg removal: {src.relative_to(RAW_ROOT)}")
        return
    char_top = int(ys.min())
    char_bottom = int(ys.max())
    char_h = max(1, char_bottom - char_top)
    head_band_y1 = char_top + max(1, int(char_h * 0.14))
    _hys, hxs = np.where(alpha[char_top:head_band_y1, :])
    head_cx = float(hxs.mean()) if len(hxs) > 0 else float(cleaned.shape[1]) * 0.5

    crop_size = max(16, int(round(char_h * 0.305)))
    top_pad = int(round(crop_size * 0.11))
    y0 = max(0, char_top - top_pad)
    y1 = min(cleaned.shape[0], y0 + crop_size)
    x0 = max(0, min(cleaned.shape[1] - crop_size, int(round(head_cx - crop_size * 0.5))))
    x1 = min(cleaned.shape[1], x0 + crop_size)

    crop = cleaned[y0:y1, x0:x1]
    fg_arr = np.array(
        Image.fromarray(crop, mode="RGBA").resize((PORTRAIT_SIZE, PORTRAIT_SIZE), Image.Resampling.LANCZOS),
        dtype=np.float32,
    )
    bg_arr = make_midnight_dock_backdrop(PORTRAIT_SIZE).astype(np.float32)
    a = fg_arr[:, :, 3:4] / 255.0
    comp = fg_arr[:, :, :3] * a + bg_arr[:, :, :3] * (1.0 - a)
    out_rgba = np.zeros((PORTRAIT_SIZE, PORTRAIT_SIZE, 4), dtype=np.uint8)
    out_rgba[:, :, :3] = np.clip(comp, 0, 255).astype(np.uint8)
    out_rgba[:, :, 3] = 255
    Image.fromarray(out_rgba, mode="RGBA").save(dst, "PNG")
    print(f"[OK] PORTRAIT: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)} (128x128)")


def _process_audio(src: Path, dst: Path, ffmpeg_path: str | None, dry_run: bool) -> None:
    if dry_run:
        print(f"[DRY] AUDIO: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)}")
        return
    dst.parent.mkdir(parents=True, exist_ok=True)
    if ffmpeg_path:
        stem_l = dst.stem.lower()
        target_lufs = -15.0 if (stem_l in COMBAT_BGM_STEMS or "combat" in stem_l or "boss" in stem_l or "chase" in stem_l) else -18.0
        af = (
            "silenceremove=start_periods=1:start_duration=0.02:start_threshold=-45dB,"
            f"areverse,silenceremove=start_periods=1:start_duration=0.05:start_threshold=-45dB,areverse,"
            f"loudnorm=I={target_lufs:.1f}:TP=-1.0:LRA=11"
        )
        cmd = [
            ffmpeg_path,
            "-y",
            "-loglevel",
            "error",
            "-i",
            str(src),
            "-af",
            af,
            "-c:a",
            "libvorbis",
            "-q:a",
            "5",
            "-ar",
            "44100",
            "-ac",
            "2",
            str(dst),
        ]
        subprocess.run(cmd, check=True)
        print(f"[OK] AUDIO: {src.relative_to(RAW_ROOT)} -> {dst.relative_to(ROOT)} (loudnorm={target_lufs:.0f} LUFS OGG)")
    else:
        copy_dst = dst.with_suffix(src.suffix.lower())
        shutil.copy2(src, copy_dst)
        print(f"[OK] AUDIO: {src.relative_to(RAW_ROOT)} -> {copy_dst.relative_to(ROOT)} (copied)")


def sync(force: bool = False, dry_run: bool = False, rebuild_bg: bool = False) -> dict[str, int]:
    images, audio = _collect_newest_files()
    tex_map = _build_existing_texture_map()
    ffmpeg_path = shutil.which("ffmpeg")
    stats = {"updated": 0, "up_to_date": 0, "skipped": 0}

    for fname_l, src in sorted(images.items()):
        if fname_l in MENU_PARALLAX_NAMES:
            dst = OUT_TITLE_MENU / fname_l
            if _is_up_to_date(src, dst, force):
                stats["up_to_date"] += 1
            else:
                if MENU_PARALLAX_NAMES[fname_l] == "opaque":
                    _process_title_parallax_plate(src, dst, "opaque", dry_run)
                else:
                    _process_menu_chroma_sprite(src, dst, dry_run)
                stats["updated"] += 1
        elif fname_l in TITLE_PARALLAX_NAMES:
            dst = OUT_TITLE_PARALLAX / fname_l
            if _is_up_to_date(src, dst, force):
                stats["up_to_date"] += 1
            else:
                _process_title_parallax_plate(src, dst, TITLE_PARALLAX_NAMES[fname_l], dry_run)
                stats["updated"] += 1
        elif fname_l.startswith("prop_") and fname_l.endswith(".png"):
            dst = OUT_PROPS / fname_l
            if _is_up_to_date(src, dst, force):
                stats["up_to_date"] += 1
            else:
                _process_prop_chroma(src, dst, dry_run)
                stats["updated"] += 1
        elif fname_l.startswith("bg_l"):
            dst = _resolve_bg_dest(fname_l)
            if _is_up_to_date(src, dst, force or rebuild_bg):
                stats["up_to_date"] += 1
            else:
                _process_bg(src, dst, dry_run)
                stats["updated"] += 1
        elif fname_l.startswith("tex_"):
            if fname_l in tex_map:
                dst = tex_map[fname_l]
            elif fname_l in KNOWN_TEX_SUBDIRS:
                dst = OUT_TEX_ROOT / KNOWN_TEX_SUBDIRS[fname_l] / fname_l
            else:
                dst = OUT_TEX_ROOT / fname_l
            if _is_up_to_date(src, dst, force):
                stats["up_to_date"] += 1
            else:
                _process_texture(src, dst, dry_run)
                stats["updated"] += 1
        elif fname_l == "sand_warden_ref_right.png":
            # Do not overwrite multi-frame packed boss atlas if strip_sand_warden_*.png exist.
            has_strips = any(k.startswith("strip_sand_warden_") for k in images)
            if has_strips:
                stats["skipped"] += 1
                continue
            dst_boss = ROOT / "assets" / "sprites" / "enemies" / "boss_sand_warden_sheet.png"
            if _is_up_to_date(src, dst_boss, force):
                stats["up_to_date"] += 1
            elif not dry_run:
                _build_boss_ref_sheet(src)
                stats["updated"] += 1
            else:
                print(f"[DRY] BOSS REF: {src.relative_to(RAW_ROOT)} -> {dst_boss.relative_to(ROOT)}")
                stats["updated"] += 1
        elif fname_l == "boss_gunship_rig.png":
            dst_ship = OUT_ENEMIES / "boss_gunship_rig.png"
            if _is_up_to_date(src, dst_ship, force):
                stats["up_to_date"] += 1
            else:
                _process_prop_chroma(src, dst_ship, dry_run)
                stats["updated"] += 1
        elif any(fname_l.startswith(pfx) for pfx in STRIP_FAMILY_PREFIXES):
            print(f"[INFO] Detected animation strip: {src.relative_to(RAW_ROOT)} (ready for chroma X-valley pack)")
            stats["skipped"] += 1
        elif fname_l.endswith("_ref_right.png"):
            char_name = fname_l[:-len("_ref_right.png")].strip()
            if not char_name or char_name in SKIP_PORTRAIT_STEMS:
                stats["skipped"] += 1
                continue
            dst = OUT_UI / f"{char_name}_portrait.png"
            if _is_up_to_date(src, dst, force):
                stats["up_to_date"] += 1
            else:
                _process_portrait(src, dst, dry_run)
                stats["updated"] += 1
        else:
            stats["skipped"] += 1

    for stem_l, src in sorted(audio.items()):
        if stem_l in SKIP_AUDIO_STEMS:
            stats["skipped"] += 1
            continue
        if SFX_RE.match(stem_l):
            dst_sfx = (OUT_SFX / f"{stem_l}.ogg") if ffmpeg_path else (OUT_SFX / src.name.lower())
            if _is_up_to_date(src, dst_sfx, force):
                stats["up_to_date"] += 1
            else:
                _process_audio(src, dst_sfx, ffmpeg_path, dry_run)
                stats["updated"] += 1
            continue
        if not AUDIO_RE.match(stem_l) and stem_l not in GROUPED_BGM_STEMS:
            stats["skipped"] += 1
            continue
        dst = (OUT_MUSIC / f"{stem_l}.ogg") if ffmpeg_path else (OUT_MUSIC / src.name.lower())
        if _is_up_to_date(src, dst, force):
            stats["up_to_date"] += 1
        else:
            _process_audio(src, dst, ffmpeg_path, dry_run)
            stats["updated"] += 1

    # Auto-pack smooth 6-8 frame Jashu grid sheets into fixed 2048x2048 atlas (wall_run strictly preserved).
    from pack_jashu_smooth import sync_jashu_atlas
    jashu_res = sync_jashu_atlas(images=images, force=force, dry_run=dry_run)
    if jashu_res.get("updated"):
        stats["updated"] += 1

    # Auto-pack the 5 new regular enemy strip families when present and newer than output atlas.
    from pack_season1_units import NEW_ENEMY_UNITS, pack_unit
    for unit in NEW_ENEMY_UNITS:
        dst_png = OUT_ENEMIES / f"{unit.sheet_name}.png"
        dst_meta = OUT_ENEMIES / f"{unit.sheet_name}_meta.json"
        strip_srcs: list[Path] = []
        for st in unit.strips:
            key = _normalize_stem(Path(st.filename).stem) + ".png"
            if key in images:
                strip_srcs.append(images[key])
        if len(strip_srcs) != len(unit.strips):
            continue
        newest_src = max(s.stat().st_mtime for s in strip_srcs)
        if (not force) and dst_png.exists() and dst_meta.exists() and newest_src <= dst_png.stat().st_mtime:
            stats["up_to_date"] += 1
        elif dry_run:
            print(f"[DRY] ENEMY ATLAS: {unit.unit_id} -> {dst_png.relative_to(ROOT)}")
            stats["updated"] += 1
        else:
            pack_unit(unit)
            stats["updated"] += 1

    # Auto-slice the 4 credit-saving prop & VFX atlas sheets when present in raw_art/.
    from pack_atlas_sheets import pack_all_sheets
    if not dry_run:
        packed_sheets = pack_all_sheets(images=images, force=force)
        stats["updated"] += 0 if not packed_sheets else 0

    if not dry_run:
        _write_bg_proof_sheet()
        _write_title_parallax_proof()
        _write_title_menu_proof()

    print(
        f"sync_raw_art summary: updated={stats['updated']} "
        f"up_to_date={stats['up_to_date']} skipped={stats['skipped']}"
    )
    return stats


def main() -> None:
    parser = argparse.ArgumentParser(description="Scan raw_art/ and sync matching assets into res://assets/.")
    parser.add_argument("--force", action="store_true", help="Reprocess even when destination is newer.")
    parser.add_argument("--rebuild-bg", action="store_true", help="Force re-crop all bg_l*.png panoramas.")
    parser.add_argument("--dry-run", action="store_true", help="Print planned actions without writing files.")
    args = parser.parse_args()
    sync(force=args.force, dry_run=args.dry_run, rebuild_bg=args.rebuild_bg)


if __name__ == "__main__":
    main()
