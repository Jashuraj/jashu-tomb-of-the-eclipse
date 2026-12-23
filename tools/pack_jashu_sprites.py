#!/usr/bin/env python3
"""Reusable sprite-strip packer for Jashu: Tomb of the Eclipse (Batch 2A + 2B).

Cutout pipeline tuned for Godot 4.7 SpriteBase3D.ALPHA_CUT_DISCARD:
1. Outer-border flood-fill removing neutral near-white pixels (min>=215, sat<=20).
2. All-body enclosed neutral near-white hole cleanup (min>=212, sat<=22, area>=4 px),
   skipping only tiny eye spots (area<90 px) inside the center-head eye band
   (6%-19% height, 35%-65% width) on upright frames.
3. 2-pass white-halo defringe on opaque pixels touching transparency (min>=185, sat<=24).
4. Connected-component isolation + uniform per-strip scale locked to upright ref (~215 px).
5. Power-of-two 2048x2048 (8x8) atlas optimal for ETC2/ASTC/WebGL2 mipmaps.
"""

from __future__ import annotations

import json
import pathlib
from dataclasses import dataclass
from typing import Sequence

import cv2
import numpy as np
from PIL import Image

CELL_SIZE: int = 256
SHEET_COLS: int = 8
SHEET_ROWS: int = 8
BASELINE_Y: int = 248
TARGET_REF_H: float = 215.0
MAX_CELL_SPAN: float = 250.0

ROOT = pathlib.Path(__file__).resolve().parent.parent
RAW_2A = ROOT / "raw_art" / "batch_2a"
RAW_2B = ROOT / "raw_art" / "batch_2b"
OUT_SHEET = ROOT / "assets" / "sprites" / "player" / "jashu_sheet.png"
OUT_META = ROOT / "assets" / "sprites" / "player" / "jashu_sheet_meta.json"
PROOF_OUT = ROOT / "raw_art" / "jashu_cutout_check.png"


@dataclass(frozen=True)
class SliceDef:
    name: str
    indices: tuple[int, ...]
    out_row: int
    out_col_start: int


@dataclass(frozen=True)
class StripSpec:
    label: str
    path: pathlib.Path
    expected_count: int
    ref_index: int
    ground_aligned: bool
    y_offsets: dict[int, int]
    non_upright_indices: tuple[int, ...]
    slices: tuple[SliceDef, ...]
    grid_rows: int = 1
    grid_cols: int = 1


def remove_outer_background(rgba: np.ndarray) -> np.ndarray:
    """Pass 1: Remove neutral near-white pixels connected to the outer image border."""
    h, w, _ = rgba.shape
    rgb = rgba[:, :, :3].astype(np.int16)
    cmin = rgb.min(axis=2)
    cmax = rgb.max(axis=2)
    sat = cmax - cmin

    # Exact requested rule: low-saturation near-white connected to outer border.
    candidate = ((cmin >= 215) & (sat <= 20)).astype(np.uint8)

    _num_labels, labels = cv2.connectedComponents(candidate, connectivity=4)
    edge_labels = set(np.unique(labels[0, :]).tolist())
    edge_labels.update(np.unique(labels[h - 1, :]).tolist())
    edge_labels.update(np.unique(labels[:, 0]).tolist())
    edge_labels.update(np.unique(labels[:, w - 1]).tolist())
    edge_labels.discard(0)

    is_outer_bg = np.isin(labels, list(edge_labels))
    fg_mask = (~is_outer_bg).astype(np.uint8)

    # Drop tiny isolated background specks (e.g., faint corner watermark diamond).
    fg_num, fg_labels, fg_stats, _ = cv2.connectedComponentsWithStats(fg_mask, connectivity=8)
    clean_fg = np.zeros((h, w), dtype=np.uint8)
    for lbl in range(1, fg_num):
        if fg_stats[lbl, cv2.CC_STAT_AREA] >= 1200:
            clean_fg[fg_labels == lbl] = 255

    out = rgba.copy()
    out[:, :, 3] = clean_fg
    return out


def remove_enclosed_white_holes(crop_rgba: np.ndarray, is_upright: bool) -> int:
    """Pass 2: Clear enclosed neutral near-white holes across the entire character."""
    h_c, w_c, _ = crop_rgba.shape
    rgb = crop_rgba[:, :, :3].astype(np.int16)
    a = crop_rgba[:, :, 3]
    cmin = rgb.min(axis=2)
    cmax = rgb.max(axis=2)
    sat = cmax - cmin

    # Neutral near-white enclosed pocket candidates.
    hole_cand = ((a > 0) & (cmin >= 212) & (sat <= 22)).astype(np.uint8)
    num_lbl, lbl_img, stats, _ = cv2.connectedComponentsWithStats(hole_cand, connectivity=4)

    eye_y0 = h_c * 0.06
    eye_y1 = h_c * 0.19
    eye_x0 = w_c * 0.35
    eye_x1 = w_c * 0.65

    removed = 0
    clear_mask = np.zeros((h_c, w_c), dtype=bool)
    for lbl in range(1, num_lbl):
        area = int(stats[lbl, cv2.CC_STAT_AREA])
        if area < 4:
            continue
        bx = int(stats[lbl, cv2.CC_STAT_LEFT])
        by = int(stats[lbl, cv2.CC_STAT_TOP])
        bw = int(stats[lbl, cv2.CC_STAT_WIDTH])
        bh = int(stats[lbl, cv2.CC_STAT_HEIGHT])
        cx = bx + bw * 0.5
        cy = by + bh * 0.5

        # Protect tiny eye whites strictly inside center-head eye band on upright poses.
        if is_upright and area < 90 and (eye_x0 <= cx <= eye_x1) and (eye_y0 <= cy <= eye_y1):
            continue

        clear_mask |= (lbl_img == lbl)
        removed += 1

    if removed > 0:
        crop_rgba[:, :, 3][clear_mask] = 0
    return removed


def defringe_white_halo(crop_rgba: np.ndarray, passes: int = 2) -> int:
    """Pass 3: Clear 1-2 px border fringe of bright neutral grey/white pixels."""
    kernel = np.ones((3, 3), dtype=np.uint8)
    rgb = crop_rgba[:, :, :3].astype(np.int16)
    cmin = rgb.min(axis=2)
    cmax = rgb.max(axis=2)
    sat = cmax - cmin
    bright_neutral = (cmin >= 185) & (sat <= 24)

    total_removed = 0
    for _ in range(passes):
        alpha = crop_rgba[:, :, 3]
        touches_trans = cv2.dilate((alpha == 0).astype(np.uint8), kernel, iterations=1) > 0
        kill = (alpha > 0) & touches_trans & bright_neutral
        cnt = int(kill.sum())
        if cnt == 0:
            break
        crop_rgba[:, :, 3][kill] = 0
        total_removed += cnt
    return total_removed


def segment_characters(
    rgba_clean: np.ndarray, expected_count: int, label: str
) -> list[tuple[np.ndarray, tuple[int, int, int, int]]]:
    """Split a cleaned strip into isolated character (cropped_rgba, bbox) tuples."""
    alpha = (rgba_clean[:, :, 3] > 0).astype(np.uint8)
    num_lbl, lbl_img, stats, centroids = cv2.connectedComponentsWithStats(alpha, connectivity=8)

    major_labels: list[int] = []
    minor_labels: list[int] = []
    for lbl in range(1, num_lbl):
        area = int(stats[lbl, cv2.CC_STAT_AREA])
        if area >= 25000:
            major_labels.append(lbl)
        elif area >= 200:
            minor_labels.append(lbl)

    if len(major_labels) != expected_count:
        info = [(int(stats[l, cv2.CC_STAT_LEFT]), int(stats[l, cv2.CC_STAT_AREA])) for l in major_labels]
        raise RuntimeError(
            f"{label}: expected {expected_count} character components, found {len(major_labels)}: {info}"
        )

    major_labels.sort(key=lambda l: float(centroids[l][0]))
    group_masks: list[np.ndarray] = [(lbl_img == l) for l in major_labels]
    major_cx = [float(centroids[l][0]) for l in major_labels]

    # Attach detached small pieces (muzzle flash, strap tips) to nearest character.
    for ml in minor_labels:
        mcx = float(centroids[ml][0])
        nearest = min(range(len(major_cx)), key=lambda idx: abs(major_cx[idx] - mcx))
        group_masks[nearest] |= (lbl_img == ml)

    results: list[tuple[np.ndarray, tuple[int, int, int, int]]] = []
    for mask in group_masks:
        ys, xs = np.where(mask)
        x0, x1 = int(xs.min()), int(xs.max()) + 1
        y0, y1 = int(ys.min()), int(ys.max()) + 1
        crop = rgba_clean[y0:y1, x0:x1].copy()
        crop[:, :, 3] = np.where(mask[y0:y1, x0:x1], 255, 0).astype(np.uint8)
        results.append((crop, (x0, y0, x1, y1)))
    return results


def _unblend_wall_run_watermark(rgba: np.ndarray) -> None:
    """Gently invert faint translucent Gemini astroid star overlapping cell 7 knee."""
    h, w, _ = rgba.shape
    cx, cy, radius = 2464.5, 1274.5, 52.0
    y0, y1 = max(0, int(cy - radius)), min(h, int(cy + radius) + 1)
    x0, x1 = max(0, int(cx - radius)), min(w, int(cx + radius) + 1)
    if y1 <= y0 or x1 <= x0:
        return
    yy, xx = np.mgrid[y0:y1, x0:x1].astype(np.float32)
    dx = np.abs(xx - cx) / radius
    dy = np.abs(yy - cy) / radius
    # Superellipse |dx|^0.55 + |dy|^0.55 <= 1 approximates the 4-point sparkle.
    inside = (np.power(dx, 0.55) + np.power(dy, 0.55)) <= 0.96
    patch = rgba[y0:y1, x0:x1, :3].astype(np.float32)
    # Apply only onto opaque character pixels (never alter pure-white background).
    fg = patch.min(axis=2) < 220.0
    mask = inside & fg
    if not mask.any():
        return
    a = 0.14
    unblended = np.clip((patch - a * 255.0) / (1.0 - a), 0.0, 255.0)
    patch[mask] = unblended[mask]
    rgba[y0:y1, x0:x1, :3] = patch.astype(np.uint8)


def _runs_above(arr: np.ndarray, thr: int = 10) -> list[tuple[int, int]]:
    out: list[tuple[int, int]] = []
    start: int | None = None
    for i, v in enumerate(arr):
        if int(v) > thr and start is None:
            start = i
        elif int(v) <= thr and start is not None:
            out.append((start, i))
            start = None
    if start is not None:
        out.append((start, len(arr)))
    return out


def pack_strip(
    sheet: np.ndarray,
    spec: StripSpec,
    meta_anims: dict[str, dict],
) -> None:
    if not spec.path.exists():
        raise FileNotFoundError(f"Missing strip: {spec.path}")

    raw = np.array(Image.open(spec.path).convert("RGBA"))
    if spec.path.name == "Jashu Wall Run.png":
        _unblend_wall_run_watermark(raw)
    cleaned = remove_outer_background(raw)
    if spec.grid_rows > 1:
        row_runs = _runs_above((cleaned[:, :, 3] > 0).sum(axis=1))
        if len(row_runs) != spec.grid_rows:
            raise RuntimeError(f"{spec.label}: expected {spec.grid_rows} rows, found {len(row_runs)}: {row_runs}")
        frames = []
        for ri, (ry0, ry1) in enumerate(row_runs):
            frames.extend(segment_characters(cleaned[ry0:ry1, :, :], spec.grid_cols, f"{spec.label}_r{ri}"))
    else:
        frames = segment_characters(cleaned, spec.expected_count, spec.label)

    total_holes = 0
    total_fringe = 0
    for idx, (crop, _bbox) in enumerate(frames):
        is_upright = idx not in spec.non_upright_indices
        total_holes += remove_enclosed_white_holes(crop, is_upright)
        total_fringe += defringe_white_halo(crop, passes=2)

    ref_h = frames[spec.ref_index][0].shape[0]
    scale = TARGET_REF_H / float(ref_h)

    max_w = max(c.shape[1] for c, _ in frames)
    max_h = max(c.shape[0] for c, _ in frames)
    cap_scale = min(scale, MAX_CELL_SPAN / float(max_w), MAX_CELL_SPAN / float(max_h))
    if cap_scale < scale:
        print(f"  [{spec.label}] uniform cap applied: {scale:.4f} -> {cap_scale:.4f}")
        scale = cap_scale

    for sl in spec.slices:
        placed_cells: list[list[int]] = []
        for offset_i, src_idx in enumerate(sl.indices):
            out_col = sl.out_col_start + offset_i
            crop, _bbox = frames[src_idx]
            new_w = max(1, int(round(crop.shape[1] * scale)))
            new_h = max(1, int(round(crop.shape[0] * scale)))
            resized = np.array(
                Image.fromarray(crop, mode="RGBA").resize((new_w, new_h), Image.Resampling.LANCZOS)
            )
            resized[:, :, 3] = np.where(resized[:, :, 3] >= 128, 255, 0).astype(np.uint8)
            # Final 1-pass border defringe at target atlas resolution so Lanczos leaves zero bright crust.
            defringe_white_halo(resized, passes=1)

            # Align upright frames horizontally: run uses pelvis/hip band (45%-62%) so swinging arms
            # never jitter hip center; other upright frames use upper-torso/head (15%-50%).
            is_upright = src_idx not in spec.non_upright_indices
            if is_upright and new_h >= 24:
                if spec.label == "run":
                    band_y0 = int(round(new_h * 0.45))
                    band_y1 = max(band_y0 + 1, int(round(new_h * 0.62)))
                elif spec.label == "wall_run":
                    band_y0 = int(round(new_h * 0.38))
                    band_y1 = max(band_y0 + 1, int(round(new_h * 0.58)))
                else:
                    band_y0 = int(round(new_h * 0.15))
                    band_y1 = max(band_y0 + 1, int(round(new_h * 0.50)))
                band_alpha = resized[band_y0:band_y1, :, 3] > 0
                _bys, bxs = np.where(band_alpha)
                if bxs.size > 0:
                    anchor_cx = float(bxs.mean())
                else:
                    anchor_cx = new_w * 0.5
                dest_x = out_col * CELL_SIZE + int(round(CELL_SIZE * 0.5 - anchor_cx))
                # Clamp safely inside the 256px cell so raised blades/boots never clip.
                dest_x = max(out_col * CELL_SIZE + 1, min((out_col + 1) * CELL_SIZE - new_w - 1, dest_x))
            else:
                dest_x = out_col * CELL_SIZE + (CELL_SIZE - new_w) // 2
            lift = 0 if spec.ground_aligned else spec.y_offsets.get(src_idx, 0)
            dest_y = sl.out_row * CELL_SIZE + max(2, BASELINE_Y - new_h - lift)

            sheet_y0 = max(sl.out_row * CELL_SIZE, dest_y)
            sheet_y1 = min((sl.out_row + 1) * CELL_SIZE, dest_y + new_h)
            sheet_x0 = max(out_col * CELL_SIZE, dest_x)
            sheet_x1 = min((out_col + 1) * CELL_SIZE, dest_x + new_w)

            src_y0 = sheet_y0 - dest_y
            src_x0 = sheet_x0 - dest_x
            sheet[sheet_y0:sheet_y1, sheet_x0:sheet_x1] = resized[
                src_y0 : src_y0 + (sheet_y1 - sheet_y0),
                src_x0 : src_x0 + (sheet_x1 - sheet_x0),
            ]
            placed_cells.append([out_col, sl.out_row])

        meta_anims[sl.name] = {
            "row": sl.out_row,
            "frames": placed_cells,
            "source_strip": spec.path.name,
            "source_indices": list(sl.indices),
        }

    print(
        f"Packed {spec.label}: {spec.expected_count}f ref={spec.ref_index} "
        f"ref_h={ref_h} scale={scale:.4f} holes_cut={total_holes} fringe_px={total_fringe}"
    )


def write_dark_navy_proof(sheet: np.ndarray, proof_path: pathlib.Path) -> None:
    """Render proof sheet on solid #10141F dark navy background."""
    h, w, _ = sheet.shape
    bg = np.zeros((h, w, 4), dtype=np.uint8)
    bg[:, :, :3] = (16, 20, 31)  # #10141F
    bg[:, :, 3] = 255
    alpha = (sheet[:, :, 3:4] > 0).astype(np.float32)
    comp = (
        sheet[:, :, :3].astype(np.float32) * alpha
        + bg[:, :, :3].astype(np.float32) * (1.0 - alpha)
    ).astype(np.uint8)
    bg[:, :, :3] = comp
    for r in range(SHEET_ROWS):
        y_base = r * CELL_SIZE + BASELINE_Y
        bg[y_base : y_base + 1, :, :3] = (120, 96, 44)
        bg[r * CELL_SIZE : r * CELL_SIZE + 1, :, :3] = (32, 40, 56)
    for c in range(1, SHEET_COLS):
        x_line = c * CELL_SIZE
        bg[:, x_line : x_line + 1, :3] = (32, 40, 56)
    Image.fromarray(bg, mode="RGBA").save(proof_path)


def build_specs() -> Sequence[StripSpec]:
    return (
        StripSpec(
            label="idle",
            path=RAW_2A / "strip_idle.png",
            expected_count=4,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
            non_upright_indices=(),
            slices=(SliceDef("idle", (0, 1, 2, 3), 0, 0),),
        ),
        StripSpec(
            label="run",
            path=RAW_2A / "strip_run.png",
            expected_count=6,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
            non_upright_indices=(),
            slices=(SliceDef("run", (0, 1, 2, 3, 4, 5), 1, 0),),
        ),
        StripSpec(
            label="jump",
            path=RAW_2A / "strip_jump.png",
            expected_count=4,
            ref_index=3,
            ground_aligned=False,
            y_offsets={0: 0, 1: 6, 2: 18, 3: 0},
            non_upright_indices=(2,),
            slices=(SliceDef("jump", (0, 1, 2, 3), 2, 0),),
        ),
        StripSpec(
            label="wall_run",
            path=ROOT / "raw_art" / "Jashu Wall Run.png",
            expected_count=8,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
            non_upright_indices=(),
            slices=(SliceDef("wall_run", (0, 1, 3, 4, 7, 5), 3, 0),),
            grid_rows=2,
            grid_cols=4,
        ),
        StripSpec(
            label="dodge",
            path=RAW_2B / "strip_dodge.png",
            expected_count=4,
            ref_index=3,
            ground_aligned=True,
            y_offsets={},
            non_upright_indices=(0, 1, 2),
            slices=(SliceDef("dodge", (0, 1, 2, 3), 4, 0),),
        ),
        StripSpec(
            label="shoot_aim",
            path=RAW_2B / "strip_shoot.png",
            expected_count=4,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
            non_upright_indices=(),
            slices=(SliceDef("shoot_aim", (0, 1, 2, 3), 4, 4),),
        ),
        StripSpec(
            label="slash_combo",
            path=RAW_2B / "strip_slash.png",
            expected_count=6,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
            non_upright_indices=(),
            slices=(SliceDef("slash_combo", (0, 1, 2, 3, 4, 5), 5, 0),),
        ),
        StripSpec(
            label="parry_mind",
            path=RAW_2B / "strip_parry_mind.png",
            expected_count=4,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
            non_upright_indices=(2,),
            slices=(
                SliceDef("parry", (0, 1), 6, 0),
                SliceDef("stone_recall_kneel", (2,), 6, 2),
                SliceDef("mind_cast", (3,), 6, 3),
            ),
        ),
        StripSpec(
            label="hurt_death",
            path=RAW_2B / "strip_hurt_death.png",
            expected_count=6,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
            non_upright_indices=(2, 3, 4, 5),
            slices=(
                SliceDef("hurt", (0, 1), 7, 0),
                SliceDef("death", (2, 3, 4, 5), 7, 2),
            ),
        ),
    )


def main() -> None:
    sheet = np.zeros((SHEET_ROWS * CELL_SIZE, SHEET_COLS * CELL_SIZE, 4), dtype=np.uint8)
    meta: dict = {
        "cell_size": CELL_SIZE,
        "sheet_cols": SHEET_COLS,
        "sheet_rows": SHEET_ROWS,
        "baseline_y": BASELINE_Y,
        "target_ref_height": TARGET_REF_H,
        "animations": {},
    }
    for spec in build_specs():
        pack_strip(sheet, spec, meta["animations"])

    OUT_SHEET.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(sheet, mode="RGBA").save(OUT_SHEET)
    OUT_META.write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
    write_dark_navy_proof(sheet, PROOF_OUT)
    print(f"Wrote {OUT_SHEET} ({OUT_SHEET.stat().st_size} bytes)")
    print(f"Wrote {PROOF_OUT}")


if __name__ == "__main__":
    main()
