#!/usr/bin/env python3
"""Reusable sprite-strip packer for Jashu: Tomb of the Eclipse (Batch 2A + 2B).

Features:
- Outer-border flood-fill background removal (preserves eyes, buckles, highlights).
- Enclosed white-hole cleanup strictly below top 28% of each character bbox
  (R>=245, G>=245, B>=245, area>=12 px) so arm-waist and leg loops turn transparent.
- Connected-component character isolation (handles diagonally overhanging limbs).
- Uniform per-strip scale locked to an upright standing reference frame (~215 px tall
  inside 256x256 cells, leaving headroom for overhead slash/gun poses).
- Power-of-two 2048x2048 (8x8) atlas layout optimal for ETC2/ASTC/WebGL2 mipmaps.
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
PREVIEW_OUT = ROOT / "raw_art" / "batch_2b_pack_preview.png"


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
    slices: tuple[SliceDef, ...]


def remove_outer_background(rgba: np.ndarray) -> np.ndarray:
    """Remove near-white background connected to the outer border only."""
    h, w, _ = rgba.shape
    rgb = rgba[:, :, :3].astype(np.float32)

    border_samples = np.concatenate(
        [rgb[0, :, :], rgb[h - 1, :, :], rgb[:, 0, :], rgb[:, w - 1, :]], axis=0
    )
    bg_color = np.median(border_samples, axis=0)
    dist = np.linalg.norm(rgb - bg_color, axis=2)

    cmax = rgb.max(axis=2)
    cmin = rgb.min(axis=2)
    sat = cmax - cmin

    candidate = ((dist <= 30.0) | ((cmin >= 230.0) & (sat <= 18.0))).astype(np.uint8)

    num_labels, labels = cv2.connectedComponents(candidate, connectivity=4)
    edge_labels = set(np.unique(labels[0, :]).tolist())
    edge_labels.update(np.unique(labels[h - 1, :]).tolist())
    edge_labels.update(np.unique(labels[:, 0]).tolist())
    edge_labels.update(np.unique(labels[:, w - 1]).tolist())
    edge_labels.discard(0)

    is_outer_bg = np.isin(labels, list(edge_labels))
    fg_mask = (~is_outer_bg).astype(np.uint8)

    # Drop tiny isolated specs (e.g., faint corner watermark diamond).
    fg_num, fg_labels, fg_stats, _ = cv2.connectedComponentsWithStats(fg_mask, connectivity=8)
    clean_fg = np.zeros((h, w), dtype=np.uint8)
    for lbl in range(1, fg_num):
        if fg_stats[lbl, cv2.CC_STAT_AREA] >= 1200:
            clean_fg[fg_labels == lbl] = 255

    # Trim 1px bright anti-aliased fringe attached to outer background.
    bright_fringe = (dist <= 65.0) & (cmin >= 205.0) & (sat <= 26.0)
    kernel = np.ones((3, 3), dtype=np.uint8)
    near_bg = cv2.dilate((clean_fg == 0).astype(np.uint8), kernel, iterations=1) > 0
    clean_fg[bright_fringe & near_bg] = 0

    out = rgba.copy()
    out[:, :, 3] = clean_fg
    return out


def remove_interior_white_holes(crop_rgba: np.ndarray) -> int:
    """Remove enclosed pure-white holes below top 28% of character bbox."""
    h_c, _w_c, _ = crop_rgba.shape
    min_y_allowed = int(round(h_c * 0.28))

    r = crop_rgba[:, :, 0]
    g = crop_rgba[:, :, 1]
    b = crop_rgba[:, :, 2]
    a = crop_rgba[:, :, 3]
    white_mask = ((a > 0) & (r >= 245) & (g >= 245) & (b >= 245)).astype(np.uint8)

    num_lbl, lbl_img, stats, _ = cv2.connectedComponentsWithStats(white_mask, connectivity=4)
    removed = 0
    hole_pixels = np.zeros((h_c, _w_c), dtype=bool)
    for lbl in range(1, num_lbl):
        area = int(stats[lbl, cv2.CC_STAT_AREA])
        top_y = int(stats[lbl, cv2.CC_STAT_TOP])
        if area >= 12 and top_y >= min_y_allowed:
            hole_pixels |= (lbl_img == lbl)
            removed += 1

    if removed > 0:
        # Also trim 1px near-white halo directly around punched interior holes.
        kernel = np.ones((3, 3), dtype=np.uint8)
        near_hole = cv2.dilate(hole_pixels.astype(np.uint8), kernel, iterations=1) > 0
        near_white = (r >= 220) & (g >= 220) & (b >= 220) & (a > 0)
        crop_rgba[:, :, 3][hole_pixels | (near_hole & near_white)] = 0
    return removed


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


def pack_strip(
    sheet: np.ndarray,
    spec: StripSpec,
    meta_anims: dict[str, dict],
) -> None:
    if not spec.path.exists():
        raise FileNotFoundError(f"Missing strip: {spec.path}")

    raw = np.array(Image.open(spec.path).convert("RGBA"))
    cleaned = remove_outer_background(raw)
    frames = segment_characters(cleaned, spec.expected_count, spec.label)

    total_holes = 0
    for crop, _bbox in frames:
        total_holes += remove_interior_white_holes(crop)

    ref_h = frames[spec.ref_index][0].shape[0]
    scale = TARGET_REF_H / float(ref_h)

    # Cap scale uniformly ONLY if any frame would clip outside a 256x256 cell.
    max_w = max(c.shape[1] for c, _ in frames)
    max_h = max(c.shape[0] for c, _ in frames)
    cap_scale = min(scale, MAX_CELL_SPAN / float(max_w), MAX_CELL_SPAN / float(max_h))
    if cap_scale < scale:
        print(f"  [{spec.label}] uniform cap applied: {scale:.4f} -> {cap_scale:.4f} (ref_h={ref_h}, max_w={max_w}, max_h={max_h})")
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
        f"ref_h={ref_h} scale={scale:.4f} (scaled_ref={ref_h * scale:.1f}px) holes_cut={total_holes}"
    )


def write_dark_preview(sheet: np.ndarray, preview_path: pathlib.Path) -> None:
    h, w, _ = sheet.shape
    bg = np.zeros((h, w, 4), dtype=np.uint8)
    bg[:, :, :3] = (24, 30, 40)
    bg[:, :, 3] = 255
    alpha = (sheet[:, :, 3:4] > 0).astype(np.float32)
    comp = (
        sheet[:, :, :3].astype(np.float32) * alpha
        + bg[:, :, :3].astype(np.float32) * (1.0 - alpha)
    ).astype(np.uint8)
    bg[:, :, :3] = comp
    for r in range(SHEET_ROWS):
        y_base = r * CELL_SIZE + BASELINE_Y
        bg[y_base : y_base + 1, :, :3] = (255, 198, 76)
        bg[r * CELL_SIZE : r * CELL_SIZE + 1, :, :3] = (52, 64, 80)
    for c in range(1, SHEET_COLS):
        x_line = c * CELL_SIZE
        bg[:, x_line : x_line + 1, :3] = (52, 64, 80)
    Image.fromarray(bg, mode="RGBA").save(preview_path)


def build_specs() -> Sequence[StripSpec]:
    return (
        StripSpec(
            label="idle",
            path=RAW_2A / "strip_idle.png",
            expected_count=4,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
            slices=(SliceDef("idle", (0, 1, 2, 3), 0, 0),),
        ),
        StripSpec(
            label="run",
            path=RAW_2A / "strip_run.png",
            expected_count=6,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
            slices=(SliceDef("run", (0, 1, 2, 3, 4, 5), 1, 0),),
        ),
        StripSpec(
            label="jump",
            path=RAW_2A / "strip_jump.png",
            expected_count=4,
            ref_index=3,
            ground_aligned=False,
            y_offsets={0: 0, 1: 6, 2: 18, 3: 0},
            slices=(SliceDef("jump", (0, 1, 2, 3), 2, 0),),
        ),
        StripSpec(
            label="wall_run",
            path=RAW_2A / "strip_wall_run2.png",
            expected_count=6,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
            slices=(SliceDef("wall_run", (0, 1, 2, 3, 4, 5), 3, 0),),
        ),
        StripSpec(
            label="dodge",
            path=RAW_2B / "strip_dodge.png",
            expected_count=4,
            ref_index=3,
            ground_aligned=True,
            y_offsets={},
            slices=(SliceDef("dodge", (0, 1, 2, 3), 4, 0),),
        ),
        StripSpec(
            label="shoot_aim",
            path=RAW_2B / "strip_shoot.png",
            expected_count=4,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
            slices=(SliceDef("shoot_aim", (0, 1, 2, 3), 4, 4),),
        ),
        StripSpec(
            label="slash_combo",
            path=RAW_2B / "strip_slash.png",
            expected_count=6,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
            slices=(SliceDef("slash_combo", (0, 1, 2, 3, 4, 5), 5, 0),),
        ),
        StripSpec(
            label="parry_mind",
            path=RAW_2B / "strip_parry_mind.png",
            expected_count=4,
            ref_index=0,
            ground_aligned=True,
            y_offsets={},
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
    write_dark_preview(sheet, PREVIEW_OUT)
    print(f"Wrote {OUT_SHEET} ({OUT_SHEET.stat().st_size} bytes, {SHEET_COLS*CELL_SIZE}x{SHEET_ROWS*CELL_SIZE})")
    print(f"Wrote {OUT_META}")
    print(f"Wrote {PREVIEW_OUT}")


if __name__ == "__main__":
    main()
