#!/usr/bin/env python3
"""Fixed 2048x2048 (8x8x256) smooth 6-8 frame Jashu atlas packer.

Strict preservation rules:
- NEVER searches for, imports, modifies, or moves `wall_run` frames or metadata.
- Always preserves `idle` and any animation whose replacement `grid_jashu_*.png` is missing.
- Keeps `jashu_sheet.png` strictly 2048x2048 RGBA PNG (max 64 unique cells).
- Deduplicates shared sequences (`jump/fall/lane_hop`, `slash_combo/slash_1/2/3`).
- Writes atomically via temp files and validates PNG + JSON read-back before replacing.
"""

from __future__ import annotations

import argparse
import json
import os
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any

import cv2
import numpy as np
from PIL import Image, ImageDraw

from remove_gemini_wm import remove_gemini_watermark

ROOT = Path(__file__).resolve().parent.parent
FALLBACK_RAW_ROOT = Path(r"D:\JAHU THE TRESURE HUNTING GAME PROJECT WITH ANTIGRAVITY\raw_art")
OUT_SHEET = ROOT / "assets" / "sprites" / "player" / "jashu_sheet.png"
OUT_META = ROOT / "assets" / "sprites" / "player" / "jashu_sheet_meta.json"
AUDIT_OUT = ROOT / "raw_art" / "_audit_sheets" / "jashu_smooth_check.png"

CELL_SIZE: int = 256
SHEET_COLS: int = 8
SHEET_ROWS: int = 8
ATLAS_CAPACITY: int = SHEET_COLS * SHEET_ROWS  # 64
BASELINE_Y: int = 246
TARGET_REF_H: float = 215.0
MAX_CELL_SPAN: float = 244.0  # >= 6 px breathing padding per cell


@dataclass(frozen=True)
class GridSourceSpec:
    family_id: str
    filename: str
    cols: int
    rows: int
    expected_frames: int
    ref_index: int
    slot_coords: tuple[tuple[int, int], ...]  # physical (col, row) per packed unique frame
    unique_indices: tuple[int, ...]  # source indices stored uniquely in atlas
    derived_sequences: dict[str, tuple[int, ...]]  # anim_name -> source indices referencing unique_indices
    y_lifts: dict[int, int]  # airborne lift pixels above y=246
    align_modes: dict[int, str]  # 'hip' | 'torso' | 'center' (default 'torso')
    non_upright_indices: tuple[int, ...] = ()


# Exact 59/64 deterministic non-overlapping layout (idle [0..3,0] and wall_run [0..5,3] untouched).
GRID_SPECS: tuple[GridSourceSpec, ...] = (
    GridSourceSpec(
        family_id="run",
        filename="grid_jashu_run_8f.png",
        cols=4,
        rows=2,
        expected_frames=8,
        ref_index=0,
        slot_coords=tuple((c, 1) for c in range(8)),
        unique_indices=(0, 1, 2, 3, 4, 5, 6, 7),
        derived_sequences={"run": (0, 1, 2, 3, 4, 5, 6, 7)},
        y_lifts={},
        align_modes={i: "hip" for i in range(8)},
    ),
    GridSourceSpec(
        family_id="jump_fall",
        filename="grid_jashu_jump_fall_6f.png",
        cols=3,
        rows=2,
        expected_frames=6,
        ref_index=0,
        slot_coords=tuple((c, 2) for c in range(6)),
        unique_indices=(0, 1, 2, 3, 4, 5),
        derived_sequences={
            "jump": (0, 1, 2),
            "fall": (3, 4, 5),
            "lane_hop": (1, 2, 3),
        },
        y_lifts={0: 0, 1: 12, 2: 34, 3: 22, 4: 10, 5: 0},
        align_modes={i: "torso" for i in range(6)},
        non_upright_indices=(2,),
    ),
    GridSourceSpec(
        family_id="shoot_parry",
        filename="grid_jashu_shoot_parry_8f.png",
        cols=4,
        rows=2,
        expected_frames=8,
        ref_index=0,
        slot_coords=tuple((c, 4) for c in range(8)),
        unique_indices=(0, 1, 2, 3, 4, 5, 6, 7),
        derived_sequences={
            "shoot_aim": (0, 1, 2, 3),
            "parry": (4, 5, 6, 7),
        },
        y_lifts={},
        align_modes={i: "torso" for i in range(8)},
    ),
    GridSourceSpec(
        family_id="slash_combo",
        filename="grid_jashu_slash_combo_8f.png",
        cols=4,
        rows=2,
        expected_frames=8,
        ref_index=0,
        slot_coords=tuple((c, 5) for c in range(8)),
        unique_indices=(0, 1, 2, 3, 4, 5, 6, 7),
        derived_sequences={
            "slash_combo": (0, 1, 2, 3, 4, 5, 6, 7),
            "slash_1": (0, 1, 2, 3),
            "slash_2": (2, 3, 4, 5),
            "slash_3": (4, 5, 6, 7),
        },
        y_lifts={},
        align_modes={i: "torso" for i in range(8)},
    ),
    GridSourceSpec(
        family_id="dodge",
        filename="grid_jashu_dodge_6f.png",
        cols=3,
        rows=2,
        expected_frames=6,
        ref_index=5,
        slot_coords=tuple((c, 6) for c in range(6)),
        unique_indices=(0, 1, 2, 3, 4, 5),
        derived_sequences={"dodge": (0, 1, 2, 3, 4, 5)},
        y_lifts={},
        align_modes={0: "torso", 1: "center", 2: "center", 3: "center", 4: "center", 5: "torso"},
        non_upright_indices=(2, 3),
    ),
    GridSourceSpec(
        family_id="death",
        filename="grid_jashu_death_6f.png",
        cols=3,
        rows=2,
        expected_frames=6,
        ref_index=0,
        slot_coords=tuple((c, 7) for c in range(6)),
        unique_indices=(0, 1, 2, 3, 4, 5),
        derived_sequences={"death": (0, 1, 2, 3, 4, 5)},
        y_lifts={},
        align_modes={0: "torso", 1: "torso", 2: "center", 3: "center", 4: "center", 5: "center"},
        non_upright_indices=(2, 3, 4, 5),
    ),
    GridSourceSpec(
        family_id="cast_hurt",
        filename="grid_jashu_cast_hurt_8f.png",
        cols=4,
        rows=2,
        expected_frames=8,
        ref_index=3,
        # hurt -> [4..6, 0], stone_recall_kneel -> [6..7, 6], mind_cast -> [6..7, 7]
        slot_coords=((6, 6), (7, 6), (6, 7), (7, 7), (4, 0), (5, 0), (6, 0)),
        unique_indices=(0, 1, 2, 3, 4, 5, 6),
        derived_sequences={
            "stone_recall_kneel": (0, 1),
            "mind_cast": (2, 3),
            "hurt": (4, 5, 6),
        },
        y_lifts={},
        align_modes={0: "center", 1: "center", 2: "center", 3: "torso", 4: "torso", 5: "torso", 6: "torso"},
        non_upright_indices=(0, 1, 2),
    ),
)

MANAGED_GRID_FILENAMES: frozenset[str] = frozenset(s.filename.lower() for s in GRID_SPECS)


def resolve_raw_root() -> Path:
    local = ROOT / "raw_art"
    if local.exists():
        return local
    if FALLBACK_RAW_ROOT.exists():
        return FALLBACK_RAW_ROOT
    return local


def slice_grid_sheet(rgba: np.ndarray, cols: int, rows: int, label: str) -> list[np.ndarray]:
    """Slice a cols x rows sprite grid in strict row-major order with gutter validation."""
    if cols < 1 or rows < 1:
        raise ValueError(f"{label}: invalid grid {cols}x{rows}")
    h, w, _ = rgba.shape
    x_edges = [int(round(c * w / float(cols))) for c in range(cols + 1)]
    y_edges = [int(round(r * h / float(rows))) for r in range(rows + 1)]

    # Validate interior split lines land cleanly on background green (zero clipped limbs).
    rgb = rgba[:, :, :3].astype(np.int16)
    max_rb = np.maximum(rgb[:, :, 0], rgb[:, :, 2])
    is_fg = ~((rgb[:, :, 1] >= 135) & ((rgb[:, :, 1] - max_rb) >= 44))
    for xi in x_edges[1:-1]:
        if int(is_fg[:, xi].sum()) > 2:
            raise RuntimeError(f"{label}: vertical split x={xi} intersects foreground ({int(is_fg[:, xi].sum())} px)")
    for yi in y_edges[1:-1]:
        if int(is_fg[yi, :].sum()) > 2:
            raise RuntimeError(f"{label}: horizontal split y={yi} intersects foreground ({int(is_fg[yi, :].sum())} px)")

    cells: list[np.ndarray] = []
    for r in range(rows):
        for c in range(cols):
            cell = rgba[y_edges[r]:y_edges[r + 1], x_edges[c]:x_edges[c + 1]].copy()
            cells.append(cell)
    return cells


def chroma_key_cell(cell_rgba: np.ndarray, green_g_min: int = 135, green_diff_min: int = 44) -> np.ndarray:
    """Outer-border 4-connected flood-fill chroma-key + enclosed pure-chroma hole cleanup + soft edge despill."""
    out = cell_rgba.copy()
    h, w, _ = out.shape
    r = out[:, :, 0].astype(np.int16)
    g = out[:, :, 1].astype(np.int16)
    b = out[:, :, 2].astype(np.int16)
    max_rb = np.maximum(r, b)
    g_diff = g - max_rb

    # 1. Edge-connected flood-fill removes exterior green background only.
    bg_cand = ((g >= green_g_min) & (g_diff >= green_diff_min)).astype(np.uint8)
    _num_lbl, lbl_img = cv2.connectedComponents(bg_cand, connectivity=4)
    border_labels = set(np.unique(lbl_img[0, :]).tolist())
    border_labels.update(np.unique(lbl_img[h - 1, :]).tolist())
    border_labels.update(np.unique(lbl_img[:, 0]).tolist())
    border_labels.update(np.unique(lbl_img[:, w - 1]).tolist())
    border_labels.discard(0)
    is_bg = np.isin(lbl_img, list(border_labels))

    # 2. Clear enclosed pure neon-green pockets (#00FF00 gaps inside armpits/legs/ropes)
    #    while preserving disconnected olive/khaki/emerald garment details.
    enclosed_neon = (~is_bg) & (g >= 195) & (r <= 65) & (b <= 65)
    is_bg |= enclosed_neon

    # 3. Drop tiny disconnected specks (< 120 px) outside character silhouette.
    fg = (~is_bg).astype(np.uint8)
    fn, flbl, fstats, _ = cv2.connectedComponentsWithStats(fg, connectivity=8)
    clean_fg = np.zeros((h, w), dtype=np.uint8)
    for lid in range(1, fn):
        if int(fstats[lid, cv2.CC_STAT_AREA]) >= 120:
            clean_fg[flbl == lid] = 255
    is_bg = clean_fg == 0

    # 4. Preserve smooth fractional anti-aliased edges + 2-pass restrained green despill.
    alpha = np.where(is_bg, 0, 255).astype(np.uint8)
    kernel = np.ones((3, 3), dtype=np.uint8)
    near_bg = cv2.dilate(is_bg.astype(np.uint8), kernel, iterations=2) > 0
    edge_band = (alpha > 0) & near_bg
    # Softly feather pure-green AA fringe pixels into fractional alpha.
    soft_kill = edge_band & (g >= 120) & (g_diff >= 32)
    alpha[soft_kill] = np.clip(
        (255.0 * (1.0 - (g_diff[soft_kill] - 28.0) / 80.0)), 0.0, 220.0
    ).astype(np.uint8)
    # Zero out almost-invisible fringe specks cleanly.
    alpha[alpha < 24] = 0

    # Restrained despill strictly along transparent border band (never touches interior clothing).
    touches_trans = cv2.dilate((alpha == 0).astype(np.uint8), kernel, iterations=1) > 0
    spill = (alpha > 0) & touches_trans & (g > max_rb)
    out[:, :, 1][spill] = max_rb[spill].astype(np.uint8)
    # Second mild ring despill for outer 2 px anti-aliasing halo.
    touches_trans2 = cv2.dilate((alpha == 0).astype(np.uint8), kernel, iterations=2) > 0
    spill2 = (alpha > 0) & touches_trans2 & (g > max_rb) & (g_diff >= 16)
    out[:, :, 1][spill2] = np.maximum(max_rb[spill2], (g[spill2] - g_diff[spill2] * 0.75).astype(np.int16)).astype(np.uint8)

    out[:, :, 0][alpha == 0] = 0
    out[:, :, 1][alpha == 0] = 0
    out[:, :, 2][alpha == 0] = 0
    out[:, :, 3] = alpha
    return out


def crop_cell_fg(rgba: np.ndarray) -> np.ndarray:
    ys, xs = np.where(rgba[:, :, 3] >= 32)
    if ys.size == 0:
        raise RuntimeError("Empty character frame after chroma-keying")
    return rgba[int(ys.min()):int(ys.max()) + 1, int(xs.min()):int(xs.max()) + 1].copy()


def _compute_anchor_x(resized: np.ndarray, mode: str) -> float:
    nh, nw, _ = resized.shape
    alpha = resized[:, :, 3] > 127
    if mode == "hip" and nh >= 24:
        # Match test_aaa_pass1.gd hip band exactly (0.45..0.62 of final bbox height).
        ys, _ = np.where(alpha)
        if ys.size > 0:
            min_y, max_y = int(ys.min()), int(ys.max())
            hh = max_y - min_y + 1
            y0 = min_y + int(hh * 0.45)
            y1 = max(y0 + 1, min_y + int(hh * 0.62))
            _bys, bxs = np.where(alpha[y0:y1, :])
            if bxs.size > 0:
                return float(bxs.mean())
    elif mode == "torso" and nh >= 24:
        y0 = int(round(nh * 0.25))
        y1 = max(y0 + 1, int(round(nh * 0.55)))
        _bys, bxs = np.where(alpha[y0:y1, :])
        if bxs.size > 0:
            return float(bxs.mean())
    return nw * 0.5


def render_normalized_cell(crop: np.ndarray, scale: float, align_mode: str, lift_px: int) -> np.ndarray:
    """Scale uniformly preserving pose height/width, ground to y=246 minus airborne lift."""
    nw = max(1, int(round(crop.shape[1] * scale)))
    nh = max(1, int(round(crop.shape[0] * scale)))
    resized = np.array(
        Image.fromarray(crop, mode="RGBA").resize((nw, nh), Image.Resampling.LANCZOS),
        dtype=np.uint8,
    )
    # Crisp alpha floor optimal for ALPHA_CUT_DISCARD + smooth mipmaps.
    resized[:, :, :3][resized[:, :, 3] <= 24] = 0
    resized[:, :, 3][resized[:, :, 3] <= 24] = 0
    # Final light border despill at atlas resolution.
    kernel = np.ones((3, 3), dtype=np.uint8)
    touches = cv2.dilate((resized[:, :, 3] == 0).astype(np.uint8), kernel, iterations=1) > 0
    rr = resized[:, :, 0].astype(np.int16)
    gg = resized[:, :, 1].astype(np.int16)
    bb = resized[:, :, 2].astype(np.int16)
    mrb = np.maximum(rr, bb)
    sp = (resized[:, :, 3] > 0) & touches & (gg > mrb)
    resized[:, :, 1][sp] = mrb[sp].astype(np.uint8)

    canvas = np.zeros((CELL_SIZE, CELL_SIZE, 4), dtype=np.uint8)
    anchor_cx = _compute_anchor_x(resized, align_mode)
    dest_x = int(round(CELL_SIZE * 0.5 - anchor_cx))
    dest_x = max(2, min(CELL_SIZE - nw - 2, dest_x))

    # Clamp airborne lift so top padding >= 2 px never crops head/hair.
    max_lift = max(0, BASELINE_Y - nh - 2)
    applied_lift = min(max(0, lift_px), max_lift)
    dest_y = max(2, BASELINE_Y - nh - applied_lift)

    canvas[dest_y:dest_y + nh, dest_x:dest_x + nw] = resized
    return canvas


def _copy_existing_cell(sheet: np.ndarray, col: int, row: int) -> np.ndarray:
    x0, y0 = col * CELL_SIZE, row * CELL_SIZE
    return sheet[y0:y0 + CELL_SIZE, x0:x0 + CELL_SIZE].copy()


def _paste_cell(sheet: np.ndarray, col: int, row: int, cell: np.ndarray) -> None:
    x0, y0 = col * CELL_SIZE, row * CELL_SIZE
    sheet[y0:y0 + CELL_SIZE, x0:x0 + CELL_SIZE] = cell


def _write_audit_sheet(sheet: np.ndarray, anims: dict[str, Any], out_path: Path) -> None:
    order = [
        "idle", "walk", "run", "wall_run", "jump", "fall", "lane_hop",
        "dodge", "slash_combo", "slash_1", "slash_2", "slash_3",
        "shoot_aim", "parry", "hurt", "death", "stone_recall_kneel", "mind_cast",
    ]
    rows_to_draw: list[tuple[str, list[list[int]]]] = []
    for name in order:
        if name == "walk" and "walk" not in anims and "run" in anims:
            rows_to_draw.append(("walk (uses run)", anims["run"]["frames"]))
        elif name in anims and anims[name].get("frames"):
            rows_to_draw.append((name, anims[name]["frames"]))

    if not rows_to_draw:
        return
    prev = 160
    scale_f = prev / float(CELL_SIZE)
    base_y_prev = int(round(BASELINE_Y * scale_f))
    label_w = 210
    max_cols = max(len(fr) for _, fr in rows_to_draw)
    cw = label_w + max_cols * (prev + 8) + 16
    ch = 24 + len(rows_to_draw) * (prev + 24) + 16

    canvas = Image.new("RGBA", (cw, ch), (18, 22, 30, 255))
    draw = ImageDraw.Draw(canvas)
    # Build reusable checkerboard tile representing transparency clearly.
    chk = np.zeros((prev, prev, 4), dtype=np.uint8)
    for py in range(0, prev, 16):
        for px in range(0, prev, 16):
            tone = (46, 52, 64, 255) if ((py // 16 + px // 16) % 2 == 0) else (32, 37, 47, 255)
            chk[py:py + 16, px:px + 16] = tone
    chk_img = Image.fromarray(chk, mode="RGBA")

    draw.text((16, 6), "JASHU SMOOTH ATLAS AUDIT (red line = y=246 boot baseline, wall_run preserved)", fill=(235, 206, 132, 255))
    for r_idx, (name, coords) in enumerate(rows_to_draw):
        oy = 28 + r_idx * (prev + 24)
        draw.text((16, oy + prev // 2 - 6), f"{name} ({len(coords)}f)", fill=(224, 218, 204, 255))
        for f_idx, (col, row) in enumerate(coords):
            ox = label_w + f_idx * (prev + 8)
            canvas.paste(chk_img, (ox, oy))
            cell = _copy_existing_cell(sheet, int(col), int(row))
            tile = Image.fromarray(cell, mode="RGBA").resize((prev, prev), Image.Resampling.LANCZOS)
            canvas.paste(tile, (ox, oy), tile)
            # Red horizontal ground-contact indicator at y=246.
            draw.line([(ox, oy + base_y_prev), (ox + prev - 1, oy + base_y_prev)], fill=(238, 56, 56, 235), width=2)
            draw.rectangle([ox, oy, ox + prev - 1, oy + prev - 1], outline=(72, 82, 102, 200), width=1)
            draw.text((ox + 4, oy + prev + 3), f"#{f_idx} [{col},{row}]", fill=(170, 198, 224, 255))

    out_path.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(out_path, "PNG")
    print(f"[OK] AUDIT SHEET: {out_path}")


def _validate_outputs(sheet_path: Path, meta_path: Path) -> dict[str, Any]:
    im = Image.open(sheet_path).convert("RGBA")
    if im.size != (SHEET_COLS * CELL_SIZE, SHEET_ROWS * CELL_SIZE):
        raise RuntimeError(f"Atlas dimension violation: {im.size} != (2048, 2048)")
    meta = json.loads(meta_path.read_text(encoding="utf-8"))
    anims = meta.get("animations", {})
    used: set[tuple[int, int]] = set()
    for name, info in anims.items():
        frames = info.get("frames", [])
        if not frames:
            raise RuntimeError(f"Animation '{name}' has 0 frames")
        for pair in frames:
            c, r = int(pair[0]), int(pair[1])
            if not (0 <= c < SHEET_COLS and 0 <= r < SHEET_ROWS):
                raise RuntimeError(f"Animation '{name}' out-of-bounds coord [{c}, {r}]")
            used.add((c, r))
    if len(used) > ATLAS_CAPACITY:
        raise RuntimeError(f"Atlas exceeded 64 cells: {len(used)}")
    return {"used_cells": len(used), "free_cells": ATLAS_CAPACITY - len(used), "animations": len(anims)}


def sync_jashu_atlas(
    images: dict[str, Path] | None = None,
    force: bool = False,
    dry_run: bool = False,
    include_idle_ref: bool = False,
) -> dict[str, Any]:
    """Pack present grid_jashu_*.png sheets into 2048x2048 jashu_sheet.png, preserving idle and wall_run."""
    if not OUT_SHEET.exists() or not OUT_META.exists():
        raise FileNotFoundError(f"Missing existing Jashu atlas/meta: {OUT_SHEET}, {OUT_META}")

    raw_root = resolve_raw_root()
    if images is None:
        images = {}
        if raw_root.exists():
            for p in raw_root.rglob("*.png"):
                if p.is_file():
                    images.setdefault(p.name.lower(), p)

    available: list[tuple[GridSourceSpec, Path]] = []
    for spec in GRID_SPECS:
        src = images.get(spec.filename.lower())
        if src is None:
            candidate = raw_root / spec.filename
            if candidate.exists():
                src = candidate
        if src is not None and src.exists():
            available.append((spec, src))

    if not available:
        print("[INFO] No grid_jashu_*.png sheets found; preserving existing atlas.")
        return {"updated": False, "imported": [], "preserved": []}

    sheet_mtime = OUT_SHEET.stat().st_mtime
    needs_update = force or any(src.stat().st_mtime > sheet_mtime for _, src in available)
    if not needs_update:
        print("[UP-TO-DATE] jashu_sheet.png is newer than all grid_jashu_*.png sources.")
        return {"updated": False, "imported": [], "preserved": []}

    if dry_run:
        print(f"[DRY] Would pack {len(available)} grid_jashu sheets into 2048x2048 jashu_sheet.png (wall_run untouched).")
        return {"updated": True, "imported": [s.family_id for s, _ in available], "preserved": ["idle", "wall_run"]}

    old_sheet = np.array(Image.open(OUT_SHEET).convert("RGBA"), dtype=np.uint8)
    if old_sheet.shape != (2048, 2048, 4):
        raise RuntimeError(f"Existing atlas is not 2048x2048 RGBA: {old_sheet.shape}")
    old_meta: dict[str, Any] = json.loads(OUT_META.read_text(encoding="utf-8"))
    old_anims: dict[str, Any] = old_meta.get("animations", {})

    new_sheet = np.zeros((2048, 2048, 4), dtype=np.uint8)
    new_anims: dict[str, Any] = {}
    occupied_owners: dict[tuple[int, int], str] = {}

    def claim_cell(coord: tuple[int, int], owner: str, cell_img: np.ndarray) -> None:
        if coord in occupied_owners:
            raise RuntimeError(f"Atlas cell collision at {coord}: '{occupied_owners[coord]}' vs '{owner}'")
        c, r = coord
        if not (0 <= c < SHEET_COLS and 0 <= r < SHEET_ROWS):
            raise RuntimeError(f"Atlas coord out of bounds for '{owner}': {coord}")
        occupied_owners[coord] = owner
        _paste_cell(new_sheet, c, r, cell_img)

    # 1. Always preserve idle and wall_run EXACTLY bit-for-bit at their existing coordinates.
    replaced_anims: set[str] = set()
    for spec, _src in available:
        replaced_anims.update(spec.derived_sequences.keys())

    preserved_names: list[str] = []
    for anim_name, anim_info in old_anims.items():
        if anim_name in replaced_anims:
            continue
        # Preserve idle, wall_run, and any animation whose replacement sheet is missing.
        coords_out: list[list[int]] = []
        for pair in anim_info.get("frames", []):
            coord = (int(pair[0]), int(pair[1]))
            if coord not in occupied_owners:
                claim_cell(coord, anim_name, _copy_existing_cell(old_sheet, coord[0], coord[1]))
            coords_out.append([coord[0], coord[1]])
        new_anims[anim_name] = {
            "row": int(anim_info.get("row", coords_out[0][1])),
            "frames": coords_out,
            "source_strip": anim_info.get("source_strip", ""),
            "source_indices": list(anim_info.get("source_indices", list(range(len(coords_out))))),
        }
        preserved_names.append(anim_name)

    # Verify wall_run preservation strictly before packing anything new.
    if "wall_run" in old_anims:
        assert new_anims["wall_run"] == old_anims["wall_run"], "wall_run metadata must remain identical"

    # 2. Check capacity before processing pixels.
    needed_unique = len(occupied_owners) + sum(len(spec.unique_indices) for spec, _ in available)
    if needed_unique > ATLAS_CAPACITY:
        report = [f"CAPACITY EXCEEDED: {needed_unique} > {ATLAS_CAPACITY} unique cells"]
        for k, v in new_anims.items():
            report.append(f"  preserved {k}: {len(v['frames'])} refs")
        for spec, _ in available:
            report.append(f"  incoming {spec.family_id}: {len(spec.unique_indices)} unique")
        raise RuntimeError("\n".join(report))

    # 3. Slice, watermark-clean, chroma-key, scale-lock, baseline-align, and pack each grid sheet.
    imported_families: list[str] = []
    for spec, src in available:
        raw_rgba = np.array(Image.open(src).convert("RGBA"), dtype=np.uint8)
        rgb_clean, wm_removed = remove_gemini_watermark(raw_rgba[:, :, :3], corr_threshold=0.22)
        if wm_removed:
            raw_rgba[:, :, :3] = rgb_clean
        raw_cells = slice_grid_sheet(raw_rgba, spec.cols, spec.rows, spec.family_id)
        if len(raw_cells) != spec.expected_frames:
            raise RuntimeError(f"{spec.family_id}: expected {spec.expected_frames} cells, got {len(raw_cells)}")

        crops = [crop_cell_fg(chroma_key_cell(c)) for c in raw_cells]
        ref_h = float(crops[spec.ref_index].shape[0])
        scale = TARGET_REF_H / max(1.0, ref_h)
        max_w = max(c.shape[1] for c in crops)
        max_h = max(c.shape[0] for c in crops)
        cap_scale = min(scale, MAX_CELL_SPAN / float(max_w), MAX_CELL_SPAN / float(max_h))
        if cap_scale < scale:
            # Ensure vertical lift doesn't push frames off cell top either.
            scale = cap_scale

        src_to_coord: dict[int, tuple[int, int]] = {}
        for slot_i, src_idx in enumerate(spec.unique_indices):
            coord = spec.slot_coords[slot_i]
            cell_256 = render_normalized_cell(
                crops[src_idx],
                scale=scale,
                align_mode=spec.align_modes.get(src_idx, "torso"),
                lift_px=spec.y_lifts.get(src_idx, 0),
            )
            claim_cell(coord, spec.family_id, cell_256)
            src_to_coord[src_idx] = coord

        for anim_name, seq_indices in spec.derived_sequences.items():
            frames_coords = [[src_to_coord[idx][0], src_to_coord[idx][1]] for idx in seq_indices]
            new_anims[anim_name] = {
                "row": frames_coords[0][1],
                "frames": frames_coords,
                "source_strip": src.name,
                "source_indices": list(seq_indices),
            }

        if include_idle_ref and spec.family_id == "cast_hurt":
            print("[INFO] Optional cast_hurt frame 7 idle reference detected (not overwriting idle automatically).")

        imported_families.append(spec.family_id)
        print(
            f"[OK] JASHU GRID {spec.family_id}: {src.name} -> "
            f"{len(spec.unique_indices)} unique cells (scale={scale:.4f}, wm_removed={wm_removed})"
        )

    new_meta: dict[str, Any] = {
        "cell_size": CELL_SIZE,
        "sheet_cols": SHEET_COLS,
        "sheet_rows": SHEET_ROWS,
        "baseline_y": BASELINE_Y,
        "target_ref_height": TARGET_REF_H,
        "used_cells": len(occupied_owners),
        "free_cells": ATLAS_CAPACITY - len(occupied_owners),
        "animations": new_anims,
    }

    # 4. Atomic write + read-back verification before replacing live atlas/meta.
    tmp_sheet = OUT_SHEET.with_suffix(".tmp.png")
    tmp_meta = OUT_META.with_suffix(".tmp.json")
    try:
        Image.fromarray(new_sheet, mode="RGBA").save(tmp_sheet, "PNG")
        tmp_meta.write_text(json.dumps(new_meta, indent=2) + "\n", encoding="utf-8")
        check = _validate_outputs(tmp_sheet, tmp_meta)
        os.replace(tmp_sheet, OUT_SHEET)
        os.replace(tmp_meta, OUT_META)
    finally:
        if tmp_sheet.exists():
            tmp_sheet.unlink(missing_ok=True)
        if tmp_meta.exists():
            tmp_meta.unlink(missing_ok=True)

    _write_audit_sheet(new_sheet, new_anims, AUDIT_OUT)
    print(
        f"[OK] JASHU ATLAS: 2048x2048 used={check['used_cells']}/64 free={check['free_cells']} "
        f"imported={imported_families} preserved={preserved_names}"
    )
    return {
        "updated": True,
        "imported": imported_families,
        "preserved": preserved_names,
        "used_cells": check["used_cells"],
        "free_cells": check["free_cells"],
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Pack smooth 6-8 frame Jashu grid sheets into 2048x2048 atlas.")
    parser.add_argument("--force", action="store_true", help="Force repack even if atlas is newer.")
    parser.add_argument("--dry-run", action="store_true", help="Validate and report without writing.")
    parser.add_argument("--include-idle-ref", action="store_true", help="Report optional cast_hurt frame 7 idle ref.")
    args = parser.parse_args()
    sync_jashu_atlas(force=args.force, dry_run=args.dry_run, include_idle_ref=args.include_idle_ref)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
