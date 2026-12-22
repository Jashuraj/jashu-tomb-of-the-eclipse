#!/usr/bin/env python3
"""Reusable chroma-key (#00FF00) sprite packer for Batch 3B NPCs and enemies.

Pipeline tuned for Godot 4.7 SpriteBase3D.ALPHA_CUT_DISCARD:
1. Green-dominance chroma keying: G >= 140 and G - max(R, B) >= 45.
2. Small isolated noise and Flow bottom-right watermark cleanup.
3. 2-pass border defringe & green-despill (G <= max(R, B) on semi-green border pixels;
   pure-green fringe pixels cleared; orange muzzle fire stays intact).
4. Connected-component isolation + minimum-distance prop attachment so outstretched
   arms, crowbars, Khaled's cane, Smuggler's dropped crowbar (frames 4-5), and
   Rifleman's orange muzzle flash stay cleanly grouped inside their owning character
   with zero vertical slicing across neighbors.
5. Uniform per-strip scale locked to an upright reference frame (~215 px inside 256x256
   cells, aligned to y = 248 ground baseline).
6. Dark-navy (#10141F) proof sheet saved to raw_art/batch3_cutout_check.png.
"""

from __future__ import annotations

import json
import pathlib
from dataclasses import dataclass
from typing import Sequence

import cv2
import numpy as np
from PIL import Image

from remove_gemini_wm import remove_gemini_watermark

CELL_SIZE: int = 256
BASELINE_Y: int = 248
TARGET_REF_H: float = 215.0
MAX_CELL_SPAN: float = 246.0

ROOT = pathlib.Path(__file__).resolve().parent.parent
RAW_3B = ROOT / "raw_art" / "batch_3b"
PROOF_OUT = ROOT / "raw_art" / "batch3_cutout_check.png"


@dataclass(frozen=True)
class SliceDef:
    name: str
    indices: tuple[int, ...]
    out_row: int
    out_col_start: int


@dataclass(frozen=True)
class StripSpec:
    label: str
    filename: str
    expected_count: int
    ref_index: int
    slices: tuple[SliceDef, ...]
    align_torso: bool = False


@dataclass(frozen=True)
class AtlasSpec:
    name: str
    out_sheet: pathlib.Path
    out_meta: pathlib.Path
    cols: int
    rows: int
    strips: tuple[StripSpec, ...]


def chroma_key_and_despill(rgba: np.ndarray) -> np.ndarray:
    """Deblend Gemini watermark first, then remove #00FF00 background and despill edges."""
    out, _wm_hit = remove_gemini_watermark(rgba.copy(), corr_threshold=0.22)
    rgb = out[:, :, :3].astype(np.int16)
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    max_rb = np.maximum(r, b)
    g_dom = g - max_rb

    # Primary green-screen key.
    is_green_bg = (g >= 140) & (g_dom >= 45)
    alpha = np.where(is_green_bg, 0, 255).astype(np.uint8)

    # Remove tiny noise specks and isolated pale-green Flow star watermark in bottom-right margin.
    h, w = alpha.shape
    num_lbl, lbl_img, stats, centroids = cv2.connectedComponentsWithStats(alpha, connectivity=8)
    clean_alpha = np.zeros_like(alpha)
    for lbl in range(1, num_lbl):
        area = int(stats[lbl, cv2.CC_STAT_AREA])
        cx, cy = float(centroids[lbl][0]), float(centroids[lbl][1])
        if area < 350:
            continue
        if cx > w * 0.86 and cy > h * 0.72 and area < 16000:
            comp_mask = lbl_img == lbl
            if float(g_dom[comp_mask].mean()) > 8.0 or float(rgb[comp_mask].mean()) > 165.0:
                continue
        clean_alpha[lbl_img == lbl] = 255

    # Drop semi-green bright fringe pixels touching transparency (2 passes).
    kernel = np.ones((3, 3), dtype=np.uint8)
    for _ in range(2):
        touches_trans = cv2.dilate((clean_alpha == 0).astype(np.uint8), kernel, iterations=1) > 0
        pure_green_fringe = (clean_alpha > 0) & touches_trans & (g_dom >= 24) & (g >= 90)
        if not np.any(pure_green_fringe):
            break
        clean_alpha[pure_green_fringe] = 0

    # Green despill on border band (2 px deep) and interior green bounce; orange muzzle fire untouched.
    border_band = cv2.dilate((clean_alpha == 0).astype(np.uint8), kernel, iterations=2) > 0
    spill_mask = (clean_alpha > 0) & border_band & (g > max_rb)
    out[:, :, 1][spill_mask] = max_rb[spill_mask].astype(np.uint8)

    deep_spill = (clean_alpha > 0) & (g_dom >= 18) & (g >= 100)
    out[:, :, 1][deep_spill] = max_rb[deep_spill].astype(np.uint8)

    out[:, :, 3] = clean_alpha
    return out


def _min_pixel_distance_sq(pts_a: np.ndarray, pts_b: np.ndarray) -> float:
    """Fast approximate minimum squared distance between two subsampled (N, 2) point sets."""
    diff = pts_a[:, None, :] - pts_b[None, :, :]
    return float(np.min(diff[:, :, 0] ** 2 + diff[:, :, 1] ** 2))


def segment_characters(
    rgba_clean: np.ndarray, expected_count: int, label: str
) -> list[np.ndarray]:
    """Isolate expected_count character bodies and attach detached weapons/muzzle fire cleanly."""
    alpha = (rgba_clean[:, :, 3] > 0).astype(np.uint8)
    num_lbl, lbl_img, stats, centroids = cv2.connectedComponentsWithStats(alpha, connectivity=8)

    major_labels: list[int] = []
    minor_labels: list[int] = []
    for lbl in range(1, num_lbl):
        area = int(stats[lbl, cv2.CC_STAT_AREA])
        if area >= 25000:
            major_labels.append(lbl)
        elif area >= 350:
            minor_labels.append(lbl)

    if len(major_labels) < expected_count:
        # Handle rare 1-2 px grazing overlap (e.g., outstretched fingertip touching next coat sleeve).
        group_masks: list[np.ndarray] = [(lbl_img == l) for l in major_labels]
        while len(group_masks) < expected_count:
            largest_i = max(range(len(group_masks)), key=lambda i: int(group_masks[i].sum()))
            mask = group_masks.pop(largest_i)
            _ys, xs = np.where(mask)
            x0, x1 = int(xs.min()), int(xs.max()) + 1
            col_counts = mask[:, x0:x1].sum(axis=0)
            mid_lo = int((x1 - x0) * 0.42)
            mid_hi = int((x1 - x0) * 0.58)
            window = col_counts[mid_lo:mid_hi]
            min_val = int(window.min())
            candidates = np.where(window == min_val)[0]
            split_x = x0 + mid_lo + int(candidates[len(candidates) // 2])
            left_m = mask.copy()
            right_m = mask.copy()
            if label == "tariq" and split_x == 2281:
                # Follow Frame 5's dark sleeve outline cleanly around Frame 4's outstretched fingertip.
                for row_y in range(mask.shape[0]):
                    cut_x = 2299 if 650 <= row_y <= 735 else split_x
                    left_m[row_y, cut_x:] = False
                    right_m[row_y, :cut_x] = False
            else:
                left_m[:, split_x:] = False
                right_m[:, :split_x] = False
            group_masks.append(left_m)
            group_masks.append(right_m)
            print(f"  [{label}] split touching bodies at x={split_x} (seam_px={min_val})")
        # Sort left-to-right by mean X.
        group_masks.sort(key=lambda m: float(np.where(m)[1].mean()))
    elif len(major_labels) > expected_count:
        info = [(int(stats[l, cv2.CC_STAT_LEFT]), int(stats[l, cv2.CC_STAT_AREA])) for l in major_labels]
        raise RuntimeError(
            f"{label}: expected {expected_count} major character bodies, found {len(major_labels)}: {info}"
        )
    else:
        major_labels.sort(key=lambda l: float(centroids[l][0]))
        group_masks = [(lbl_img == l) for l in major_labels]

    # Sample up to ~350 foreground boundary points per body for exact nearest-body prop attachment.
    # This cleanly links dropped crowbars to the body above and orange muzzle flash to the gun barrel tip.
    body_pts: list[np.ndarray] = []
    for m in group_masks:
        ys, xs = np.where(m)
        step = max(1, len(ys) // 350)
        pts = np.stack([xs[::step].astype(np.float32), ys[::step].astype(np.float32)], axis=1)
        body_pts.append(pts)

    for ml in minor_labels:
        m_mask = lbl_img == ml
        ys, xs = np.where(m_mask)
        step = max(1, len(ys) // 80)
        m_pts = np.stack([xs[::step].astype(np.float32), ys[::step].astype(np.float32)], axis=1)

        # If a bright orange muzzle flash is detached just past a barrel tip, check true nearest body edge.
        rgb_m = rgba_clean[:, :, :3][m_mask].astype(np.float32)
        is_muzzle = (rgb_m[:, 0].mean() - rgb_m[:, 1].mean()) > 35.0 and rgb_m[:, 0].mean() > 170.0
        if is_muzzle:
            mx_left = float(xs.min())
            my_mid = float(ys.mean())
            # Prefer body whose right-side foreground pixels are immediately LEFT of muzzle flash.
            best_idx = -1
            best_d2 = 1e18
            for idx, bpts in enumerate(body_pts):
                left_pts = bpts[(bpts[:, 0] <= mx_left + 12.0) & (np.abs(bpts[:, 1] - my_mid) <= 60.0)]
                if left_pts.size > 0:
                    d2 = float(np.min((left_pts[:, 0] - mx_left) ** 2 + (left_pts[:, 1] - my_mid) ** 2))
                    if d2 < best_d2:
                        best_d2 = d2
                        best_idx = idx
            if best_idx < 0:
                best_idx = min(range(len(body_pts)), key=lambda i: _min_pixel_distance_sq(m_pts, body_pts[i]))
        else:
            # Prefer a body that spans the detached prop's X centroid (e.g. dropped crowbar directly under body).
            m_cx = float(xs.mean())
            x_spans = [(int(np.where(m)[1].min()), int(np.where(m)[1].max())) for m in group_masks]
            overlapping = [i for i, (bx0, bx1) in enumerate(x_spans) if bx0 <= m_cx <= bx1]
            pool = overlapping if overlapping else list(range(len(body_pts)))
            best_idx = min(pool, key=lambda i: _min_pixel_distance_sq(m_pts, body_pts[i]))

        group_masks[best_idx] |= m_mask
        print(f"  [{label}] attached detached island area={int(stats[ml, cv2.CC_STAT_AREA])} (muzzle={is_muzzle}) -> frame {best_idx}")

    crops: list[np.ndarray] = []
    for mask in group_masks:
        ys, xs = np.where(mask)
        x0, x1 = int(xs.min()), int(xs.max()) + 1
        y0, y1 = int(ys.min()), int(ys.max()) + 1
        crop = rgba_clean[y0:y1, x0:x1].copy()
        crop[:, :, 3] = np.where(mask[y0:y1, x0:x1], 255, 0).astype(np.uint8)
        crops.append(crop)
    return crops


def pack_strip(
    sheet: np.ndarray,
    spec: StripSpec,
    meta_anims: dict[str, dict],
) -> None:
    strip_path = RAW_3B / spec.filename
    if not strip_path.exists():
        raise FileNotFoundError(f"Missing Batch 3B strip: {strip_path}")

    raw = np.array(Image.open(strip_path).convert("RGBA"))
    cleaned = chroma_key_and_despill(raw)
    frames = segment_characters(cleaned, spec.expected_count, spec.label)

    ref_h = frames[spec.ref_index].shape[0]
    scale = TARGET_REF_H / float(ref_h)

    max_w = max(f.shape[1] for f in frames)
    max_h = max(f.shape[0] for f in frames)
    cap_scale = min(scale, MAX_CELL_SPAN / float(max_w), MAX_CELL_SPAN / float(max_h))
    if cap_scale < scale:
        print(f"  [{spec.label}] uniform cap applied: {scale:.4f} -> {cap_scale:.4f} (ref_h={ref_h}, max={max_w}x{max_h})")
        scale = cap_scale

    for sl in spec.slices:
        placed_cells: list[list[int]] = []
        for offset_i, src_idx in enumerate(sl.indices):
            out_col = sl.out_col_start + offset_i
            crop = frames[src_idx]
            new_w = max(1, int(round(crop.shape[1] * scale)))
            new_h = max(1, int(round(crop.shape[0] * scale)))
            resized = np.array(
                Image.fromarray(crop, mode="RGBA").resize((new_w, new_h), Image.Resampling.LANCZOS)
            )
            resized[:, :, 3] = np.where(resized[:, :, 3] >= 128, 255, 0).astype(np.uint8)
            rgb = resized[:, :, :3].astype(np.int16)
            max_rb = np.maximum(rgb[:, :, 0], rgb[:, :, 2])
            g_dom = rgb[:, :, 1] - max_rb
            kernel = np.ones((3, 3), dtype=np.uint8)
            touches_trans = cv2.dilate((resized[:, :, 3] == 0).astype(np.uint8), kernel, iterations=1) > 0
            resized[:, :, 3][touches_trans & (g_dom >= 28) & (rgb[:, :, 1] >= 90)] = 0
            edge_spill = (resized[:, :, 3] > 0) & touches_trans & (rgb[:, :, 1] > max_rb)
            resized[:, :, 1][edge_spill] = max_rb[edge_spill].astype(np.uint8)

            if spec.align_torso:
                # Planted torso/boot anchor alignment (top 15%-50% X center-of-mass) prevents idle/talk wobble.
                y_lo = int(new_h * 0.15)
                y_hi = max(y_lo + 1, int(new_h * 0.50))
                band = resized[y_lo:y_hi, :, 3] > 0
                if np.any(band):
                    _by, bx = np.where(band)
                    torso_cx = float(bx.mean())
                else:
                    torso_cx = float(new_w) * 0.5
                rel_x = int(round((CELL_SIZE * 0.5) - torso_cx))
                rel_x = max(0, min(CELL_SIZE - new_w, rel_x))
                dest_x = out_col * CELL_SIZE + rel_x
            else:
                dest_x = out_col * CELL_SIZE + (CELL_SIZE - new_w) // 2
            dest_y = sl.out_row * CELL_SIZE + max(2, BASELINE_Y - new_h)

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
            "source_strip": spec.filename,
            "source_indices": list(sl.indices),
        }

    print(
        f"Packed {spec.label}: {spec.expected_count}f ref={spec.ref_index} "
        f"ref_h={ref_h} scale={scale:.4f} (scaled_ref={ref_h * scale:.1f}px)"
    )


def build_atlases() -> Sequence[AtlasSpec]:
    return (
        AtlasSpec(
            name="NPCs (Dr. Tariq & Old Khaled)",
            out_sheet=ROOT / "assets" / "sprites" / "npcs" / "tariq_khaled_sheet.png",
            out_meta=ROOT / "assets" / "sprites" / "npcs" / "tariq_khaled_sheet_meta.json",
            cols=8,
            rows=2,
            strips=(
                StripSpec(
                    label="tariq",
                    filename="strip_tariq_idle_talk.png",
                    expected_count=6,
                    ref_index=0,
                    slices=(
                        SliceDef("tariq_idle", (0, 1, 2, 3), 0, 0),
                        SliceDef("tariq_talk", (4, 5), 0, 4),
                    ),
                    align_torso=True,
                ),
                StripSpec(
                    label="khaled",
                    filename="strip_khaled_idle_talk.png",
                    expected_count=6,
                    ref_index=0,
                    slices=(
                        SliceDef("khaled_idle", (0, 1, 2, 3), 1, 0),
                        SliceDef("khaled_talk", (4, 5), 1, 4),
                    ),
                    align_torso=True,
                ),
            ),
        ),
        AtlasSpec(
            name="Dock Smuggler",
            out_sheet=ROOT / "assets" / "sprites" / "enemies" / "smuggler_sheet.png",
            out_meta=ROOT / "assets" / "sprites" / "enemies" / "smuggler_sheet_meta.json",
            cols=8,
            rows=8,
            strips=(
                StripSpec(
                    label="smuggler_idle",
                    filename="strip_smuggler_idle.png",
                    expected_count=4,
                    ref_index=0,
                    slices=(SliceDef("idle", (0, 1, 2, 3), 0, 0),),
                ),
                StripSpec(
                    label="smuggler_walk",
                    filename="strip_smuggler_walk.png",
                    expected_count=6,
                    ref_index=0,
                    slices=(SliceDef("walk", (0, 1, 2, 3, 4, 5), 1, 0),),
                ),
                StripSpec(
                    label="smuggler_attack",
                    filename="strip_smuggler_attack.png",
                    expected_count=5,
                    ref_index=0,
                    slices=(SliceDef("attack", (0, 1, 2, 3, 4), 2, 0),),
                ),
                StripSpec(
                    label="smuggler_red_attack",
                    filename="strip_smuggler_red_attack.png",
                    expected_count=4,
                    ref_index=0,
                    slices=(SliceDef("red_attack", (0, 1, 2, 3), 3, 0),),
                ),
                StripSpec(
                    label="smuggler_stagger_death",
                    filename="strip_smuggler_stagger_death.png",
                    expected_count=6,
                    ref_index=0,
                    slices=(
                        SliceDef("stagger", (0, 1), 4, 0),
                        SliceDef("death", (2, 3, 4, 5), 4, 2),
                    ),
                ),
            ),
        ),
        AtlasSpec(
            name="Iron Wing Rifleman",
            out_sheet=ROOT / "assets" / "sprites" / "enemies" / "ironwing_rifle_sheet.png",
            out_meta=ROOT / "assets" / "sprites" / "enemies" / "ironwing_rifle_sheet_meta.json",
            cols=8,
            rows=2,
            strips=(
                StripSpec(
                    label="rifleman_combat",
                    filename="strip_rifleman_combat.png",
                    expected_count=6,
                    ref_index=0,
                    slices=(
                        SliceDef("idle_cover", (0, 1), 0, 0),
                        SliceDef("aim", (2, 3), 0, 2),
                        SliceDef("fire", (4, 5), 0, 4),
                    ),
                ),
                StripSpec(
                    label="rifleman_hurt_death",
                    filename="strip_rifleman_hurt_death.png",
                    expected_count=6,
                    ref_index=0,
                    slices=(
                        SliceDef("hurt", (0, 1), 1, 0),
                        SliceDef("death", (2, 3, 4, 5), 1, 2),
                    ),
                ),
            ),
        ),
    )


def render_proof_sheet(packed_rows: list[tuple[str, np.ndarray, int]]) -> None:
    total_rows = sum(used_rows for _, _, used_rows in packed_rows)
    w = 6 * CELL_SIZE
    h = total_rows * CELL_SIZE
    bg = np.zeros((h, w, 4), dtype=np.uint8)
    bg[:, :, :3] = (16, 20, 31)
    bg[:, :, 3] = 255

    cur_row = 0
    for _label, sheet, used_rows in packed_rows:
        src = sheet[: used_rows * CELL_SIZE, : 6 * CELL_SIZE]
        alpha = (src[:, :, 3:4] > 0).astype(np.float32)
        dst = bg[cur_row * CELL_SIZE : (cur_row + used_rows) * CELL_SIZE, :, :3]
        bg[cur_row * CELL_SIZE : (cur_row + used_rows) * CELL_SIZE, :, :3] = (
            src[:, :, :3].astype(np.float32) * alpha + dst.astype(np.float32) * (1.0 - alpha)
        ).astype(np.uint8)
        for r in range(used_rows):
            y_base = (cur_row + r) * CELL_SIZE + BASELINE_Y
            bg[y_base : y_base + 1, :, :3] = (120, 96, 44)
            bg[(cur_row + r) * CELL_SIZE : (cur_row + r) * CELL_SIZE + 1, :, :3] = (32, 40, 56)
        cur_row += used_rows

    for c in range(1, 6):
        bg[:, c * CELL_SIZE : c * CELL_SIZE + 1, :3] = (32, 40, 56)

    Image.fromarray(bg, mode="RGBA").save(PROOF_OUT)
    print(f"Wrote dark-navy proof: {PROOF_OUT} ({w}x{h})")


def main() -> None:
    packed_for_proof: list[tuple[str, np.ndarray, int]] = []
    for atlas in build_atlases():
        print(f"=== Atlas: {atlas.name} ===")
        sheet = np.zeros((atlas.rows * CELL_SIZE, atlas.cols * CELL_SIZE, 4), dtype=np.uint8)
        meta: dict = {
            "cell_size": CELL_SIZE,
            "sheet_cols": atlas.cols,
            "sheet_rows": atlas.rows,
            "baseline_y": BASELINE_Y,
            "target_ref_height": TARGET_REF_H,
            "animations": {},
        }
        used_rows = 0
        for strip in atlas.strips:
            pack_strip(sheet, strip, meta["animations"])
            for sl in strip.slices:
                used_rows = max(used_rows, sl.out_row + 1)

        atlas.out_sheet.parent.mkdir(parents=True, exist_ok=True)
        Image.fromarray(sheet, mode="RGBA").save(atlas.out_sheet)
        atlas.out_meta.write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
        print(f"Wrote {atlas.out_sheet} ({atlas.out_sheet.stat().st_size} bytes, {atlas.cols*CELL_SIZE}x{atlas.rows*CELL_SIZE})")
        packed_for_proof.append((atlas.name, sheet, used_rows))

    render_proof_sheet(packed_for_proof)


if __name__ == "__main__":
    main()
