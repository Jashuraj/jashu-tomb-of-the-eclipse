#!/usr/bin/env python3
"""Reusable sprite-strip packer for Jashu: Tomb of the Eclipse.

Uses outer-border flood-fill background removal (never global white replacement)
so eyes, silver buckles, and highlights remain intact, with hard alpha edges
suitable for Godot 4.7 SpriteBase3D.ALPHA_CUT_DISCARD.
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
SHEET_ROWS: int = 6
BASELINE_Y: int = 248
MAX_CELL_SPAN: int = 244

ROOT = pathlib.Path(__file__).resolve().parent.parent
RAW_2A = ROOT / "raw_art" / "batch_2a"
OUT_SHEET = ROOT / "assets" / "sprites" / "player" / "jashu_sheet.png"
OUT_META = ROOT / "assets" / "sprites" / "player" / "jashu_sheet_meta.json"
PREVIEW_OUT = ROOT / "raw_art" / "batch_2a_pack_preview.png"


@dataclass(frozen=True)
class StripSpec:
    name: str
    path: pathlib.Path
    expected_count: int
    row: int
    keep_indices: tuple[int, ...]
    target_tallest_h: int
    ground_aligned: bool
    y_offsets: dict[int, int]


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

    # Candidate background pixels: close to outer border white or very pale desaturated edge.
    candidate = ((dist <= 30.0) | ((cmin >= 230.0) & (sat <= 18.0))).astype(np.uint8)

    # Flood-fill ONLY components touching any of the 4 outer edges.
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

    # Trim 1px bright anti-aliased fringe attached to outer background to prevent white halos.
    bright_fringe = (dist <= 65.0) & (cmin >= 205.0) & (sat <= 26.0)
    kernel = np.ones((3, 3), dtype=np.uint8)
    near_bg = cv2.dilate((clean_fg == 0).astype(np.uint8), kernel, iterations=1) > 0
    clean_fg[bright_fringe & near_bg] = 0

    out = rgba.copy()
    out[:, :, 3] = clean_fg
    return out


def segment_characters(
    rgba_clean: np.ndarray, expected_count: int, label: str
) -> list[tuple[np.ndarray, tuple[int, int, int, int]]]:
    """Split a cleaned strip into isolated character (cropped_rgba, bbox) tuples.

    Uses connected components instead of X-column projection so diagonal limbs
    that overhang a neighbor horizontally never merge two poses together.
    """
    alpha = (rgba_clean[:, :, 3] > 0).astype(np.uint8)
    # Tiny 3x3 close reconnects crisp 1px line breaks inside a single character only.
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

    # Sort major bodies left-to-right by centroid X.
    major_labels.sort(key=lambda l: float(centroids[l][0]))
    group_masks: list[np.ndarray] = [(lbl_img == l) for l in major_labels]
    major_cx = [float(centroids[l][0]) for l in major_labels]

    # Attach any small detached parts (e.g. strap tips, floating sparks) to nearest major character.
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
    frames = segment_characters(cleaned, spec.expected_count, spec.name)

    selected = [frames[i] for i in spec.keep_indices]
    tallest_h = max(b[3] - b[1] for _, b in selected)
    widest_w = max(b[2] - b[0] for _, b in selected)

    # Single uniform scale per strip preserves natural crouch/lean proportions.
    scale = min(spec.target_tallest_h / float(tallest_h), MAX_CELL_SPAN / float(widest_w))

    placed_cells: list[list[int]] = []
    for out_col, (orig_idx, (crop, _bbox)) in enumerate(zip(spec.keep_indices, selected)):
        new_w = max(1, int(round(crop.shape[1] * scale)))
        new_h = max(1, int(round(crop.shape[0] * scale)))
        resized = np.array(
            Image.fromarray(crop, mode="RGBA").resize((new_w, new_h), Image.Resampling.LANCZOS)
        )
        # Re-threshold alpha strictly for crisp ALPHA_CUT_DISCARD edges.
        resized[:, :, 3] = np.where(resized[:, :, 3] >= 128, 255, 0).astype(np.uint8)

        dest_x = out_col * CELL_SIZE + (CELL_SIZE - new_w) // 2
        if spec.ground_aligned:
            bottom_y = BASELINE_Y + spec.y_offsets.get(orig_idx, 0)
            dest_y = spec.row * CELL_SIZE + max(2, bottom_y - new_h)
        else:
            lift = spec.y_offsets.get(orig_idx, 0)
            dest_y = spec.row * CELL_SIZE + max(2, BASELINE_Y - new_h - lift)

        sheet_y0 = max(spec.row * CELL_SIZE, dest_y)
        sheet_y1 = min((spec.row + 1) * CELL_SIZE, dest_y + new_h)
        sheet_x0 = max(out_col * CELL_SIZE, dest_x)
        sheet_x1 = min((out_col + 1) * CELL_SIZE, dest_x + new_w)

        src_y0 = sheet_y0 - dest_y
        src_x0 = sheet_x0 - dest_x
        sheet[sheet_y0:sheet_y1, sheet_x0:sheet_x1] = resized[
            src_y0 : src_y0 + (sheet_y1 - sheet_y0),
            src_x0 : src_x0 + (sheet_x1 - sheet_x0),
        ]
        placed_cells.append([out_col, spec.row])

    meta_anims[spec.name] = {
        "row": spec.row,
        "frames": placed_cells,
        "kept_source_indices": list(spec.keep_indices),
    }
    print(f"Packed {spec.name}: {len(placed_cells)} frames (row={spec.row}, scale={scale:.4f})")


def write_dark_preview(sheet: np.ndarray, preview_path: pathlib.Path) -> None:
    h, w, _ = sheet.shape
    bg = np.zeros((h, w, 4), dtype=np.uint8)
    bg[:, :, :3] = (24, 30, 40)
    bg[:, :, 3] = 255
    alpha = (sheet[:, :, 3:4] > 0).astype(np.float32)
    comp = (sheet[:, :, :3].astype(np.float32) * alpha + bg[:, :, :3].astype(np.float32) * (1.0 - alpha)).astype(np.uint8)
    bg[:, :, :3] = comp
    # Draw subtle cell grid and baseline markers for visual inspection.
    for r in range(SHEET_ROWS):
        y_base = r * CELL_SIZE + BASELINE_Y
        bg[y_base : y_base + 1, :, :3] = (255, 198, 76)
    for c in range(1, SHEET_COLS):
        x_line = c * CELL_SIZE
        bg[:, x_line : x_line + 1, :3] = (60, 74, 92)
    Image.fromarray(bg, mode="RGBA").save(preview_path)


def build_specs() -> Sequence[StripSpec]:
    return (
        StripSpec(
            name="idle",
            path=RAW_2A / "strip_idle.png",
            expected_count=4,
            row=0,
            keep_indices=(0, 1, 2, 3),
            target_tallest_h=232,
            ground_aligned=True,
            y_offsets={},
        ),
        StripSpec(
            name="run",
            path=RAW_2A / "strip_run.png",
            expected_count=6,
            row=1,
            keep_indices=(0, 1, 2, 3, 4, 5),
            target_tallest_h=214,
            ground_aligned=True,
            y_offsets={},
        ),
        StripSpec(
            name="jump",
            path=RAW_2A / "strip_jump.png",
            expected_count=4,
            row=2,
            keep_indices=(0, 1, 2, 3),
            target_tallest_h=232,
            ground_aligned=False,
            y_offsets={0: 0, 1: 6, 2: 18, 3: 0},
        ),
        StripSpec(
            name="wall_run",
            path=RAW_2A / "strip_wall_run.png",
            expected_count=6,
            row=3,
            # Skip reversed-lean frame index 3 (Frame 4).
            keep_indices=(0, 1, 2, 4, 5),
            target_tallest_h=218,
            ground_aligned=True,
            y_offsets={},
        ),
    )


def main() -> None:
    sheet = np.zeros((SHEET_ROWS * CELL_SIZE, SHEET_COLS * CELL_SIZE, 4), dtype=np.uint8)
    meta: dict = {
        "cell_size": CELL_SIZE,
        "sheet_cols": SHEET_COLS,
        "sheet_rows": SHEET_ROWS,
        "baseline_y": BASELINE_Y,
        "animations": {},
    }
    for spec in build_specs():
        pack_strip(sheet, spec, meta["animations"])

    OUT_SHEET.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(sheet, mode="RGBA").save(OUT_SHEET)
    OUT_META.write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
    write_dark_preview(sheet, PREVIEW_OUT)
    print(f"Wrote {OUT_SHEET} ({OUT_SHEET.stat().st_size} bytes)")
    print(f"Wrote {OUT_META}")
    print(f"Wrote {PREVIEW_OUT}")


if __name__ == "__main__":
    main()
