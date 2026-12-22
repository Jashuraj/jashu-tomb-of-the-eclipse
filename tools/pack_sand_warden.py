#!/usr/bin/env python3
"""Pack all 25 chroma-key green frames of Boss 1: The Sand Warden.

Uses oversized 320x320 transparent cells inside a 2048x2048 power-of-two atlas
(6 cols x 5 rows) so the obelisk war-maul never clips on overhead slams or thrusts.
Locks uniform towering boss height (~270 px vs Jashu's 215 px at pixel_size=0.008),
upper-torso X-center alignment, and y = 310 boot baseline.
"""

from __future__ import annotations

import json
import pathlib
from dataclasses import dataclass

import cv2
import numpy as np
from PIL import Image, ImageDraw

from pack_chroma_sprites import segment_characters
from remove_gemini_wm import remove_gemini_watermark

ROOT = pathlib.Path(__file__).resolve().parent.parent
RAW_ROOT = ROOT / "raw_art"
OUT_SHEET = ROOT / "assets" / "sprites" / "enemies" / "boss_sand_warden_sheet.png"
OUT_META = ROOT / "assets" / "sprites" / "enemies" / "boss_sand_warden_sheet_meta.json"
PROOF_OUT = ROOT / "raw_art" / "sand_warden_cutout_check.png"

CELL_SIZE: int = 320
BASELINE_Y: int = 310
TARGET_REF_H: float = 270.0
MAX_CELL_SPAN: float = 310.0
ATLAS_W: int = 2048
ATLAS_H: int = 2048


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
    ref_height_divisor: float = 1.0


SPECS: tuple[StripSpec, ...] = (
    StripSpec("warden_idle", "strip_sand_warden_idle.png", 4, 0, (SliceDef("idle", (0, 1, 2, 3), 0, 0),)),
    StripSpec("warden_walk", "strip_sand_warden_walk.png", 6, 0, (SliceDef("walk", (0, 1, 2, 3, 4, 5), 1, 0),)),
    StripSpec("warden_thrust", "strip_sand_warden_thrust.png", 5, 0, (SliceDef("thrust", (0, 1, 2, 3, 4), 2, 0),)),
    StripSpec("warden_slam_red", "strip_sand_warden_slam_red.png", 4, 0, (SliceDef("slam_red", (0, 1, 2, 3), 3, 0),), ref_height_divisor=0.80),
    StripSpec(
        "warden_stag_death",
        "strip_sand_warden_stagger_death.png",
        6,
        0,
        (
            SliceDef("stagger", (0, 1), 4, 0),
            SliceDef("death", (2, 3, 4, 5), 4, 2),
        ),
    ),
)


def _find_strip(filename: str) -> pathlib.Path:
    matches = [p for p in RAW_ROOT.rglob(filename) if p.is_file()]
    if not matches:
        raise FileNotFoundError(f"Missing strip in raw_art/: {filename}")
    return max(matches, key=lambda p: p.stat().st_mtime)


def key_warden_green(rgba: np.ndarray) -> np.ndarray:
    """Deblend Gemini watermark first, then vivid green key preserving amber eyes & gold cracks."""
    out, wm_hit = remove_gemini_watermark(rgba.copy(), corr_threshold=0.22)
    if wm_hit:
        print("  [wm] reverse-alpha-deblended Gemini logo before chroma key")
    rgb = out[:, :, :3].astype(np.int16)
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    max_rb = np.maximum(r, b)
    g_dom = g - max_rb

    is_green_bg = (g >= 165) & (g_dom >= 75)
    alpha = np.where(is_green_bg, 0, 255).astype(np.uint8)

    h, w = alpha.shape
    num_lbl, lbl_img, stats, centroids = cv2.connectedComponentsWithStats(alpha, connectivity=8)
    clean_alpha = np.zeros_like(alpha)
    for lbl in range(1, num_lbl):
        area = int(stats[lbl, cv2.CC_STAT_AREA])
        cx, cy = float(centroids[lbl][0]), float(centroids[lbl][1])
        if area < 300:
            continue
        # Remove isolated pale-green/grey Flow/Gemini watermark in bottom-right corner.
        if cx > w * 0.87 and cy > h * 0.74 and area < 18000:
            comp = lbl_img == lbl
            if float(g_dom[comp].mean()) > 6.0 or float(rgb[comp].mean()) > 155.0:
                continue
        clean_alpha[lbl_img == lbl] = 255

    # 2-pass bright green fringe trim along silhouette edges.
    kernel = np.ones((3, 3), dtype=np.uint8)
    for _ in range(2):
        touches_trans = cv2.dilate((clean_alpha == 0).astype(np.uint8), kernel, iterations=1) > 0
        fringe = (clean_alpha > 0) & touches_trans & (g_dom >= 28) & (g >= 105)
        if not np.any(fringe):
            break
        clean_alpha[fringe] = 0

    # Green despill strictly on 2-px border & strongly greenish pixels (keeps warm gold/amber/red safe).
    border_band = cv2.dilate((clean_alpha == 0).astype(np.uint8), kernel, iterations=2) > 0
    spill = (clean_alpha > 0) & border_band & (g > max_rb)
    out[:, :, 1][spill] = max_rb[spill].astype(np.uint8)

    strong_green = (clean_alpha > 0) & (g_dom >= 22) & (g >= 110)
    out[:, :, 1][strong_green] = max_rb[strong_green].astype(np.uint8)

    out[:, :, 3] = clean_alpha
    return out


def _torso_center_x(crop_rgba: np.ndarray) -> float:
    mask = crop_rgba[:, :, 3] > 0
    ys, xs = np.where(mask)
    if len(xs) == 0:
        return crop_rgba.shape[1] * 0.5
    y0, y1 = int(ys.min()), int(ys.max())
    hh = max(1, y1 - y0 + 1)
    band_lo = y0 + int(hh * 0.15)
    band_hi = y0 + int(hh * 0.50)
    _bys, bxs = np.where(mask[band_lo:band_hi, :])
    if len(bxs) == 0:
        return float(xs.mean())
    return float(bxs.mean())


def _segment_with_fallback(cleaned: np.ndarray, expected: int, label: str) -> list[np.ndarray]:
    """Handle exact thrust war-maul contour split, connected components, or X-valley fallback."""
    if label == "warden_thrust":
        # Sever strictly the upper touching bridge between Frame 2's horizontal obelisk tip
        # and Frame 3's rear shoulder (y=570..672, x=1784..1798); never slice legs below y=672.
        work = cleaned.copy()
        work[570:672, 1784:1798, 3] = 0
        try:
            return segment_characters(work, expected, label)
        except RuntimeError:
            pass
    try:
        return segment_characters(cleaned, expected, label)
    except RuntimeError as exc:
        print(f"  [{label}] fallback X-valley split ({exc})")
        alpha = (cleaned[:, :, 3] > 0).astype(np.uint8)
        col = alpha.sum(axis=0).astype(np.float32)
        h, w = alpha.shape
        cuts = [0]
        for k in range(1, expected):
            center = int(round(w * (k / float(expected))))
            lo = max(cuts[-1] + 20, center - int(w * 0.08))
            hi = min(w - 20, center + int(w * 0.08))
            valley = lo + int(np.argmin(col[lo:hi]))
            cuts.append(valley)
        cuts.append(w)
        frames: list[np.ndarray] = []
        for i in range(expected):
            sub = cleaned[:, cuts[i]:cuts[i + 1]].copy()
            ys, xs = np.where(sub[:, :, 3] > 0)
            if len(xs) == 0:
                frames.append(np.zeros((16, 16, 4), dtype=np.uint8))
            else:
                frames.append(sub[int(ys.min()):int(ys.max()) + 1, int(xs.min()):int(xs.max()) + 1])
        return frames


def main() -> None:
    sheet = np.zeros((ATLAS_H, ATLAS_W, 4), dtype=np.uint8)
    meta_anims: dict[str, dict] = {}
    proof_rows: list[tuple[str, list[Image.Image]]] = []

    for spec in SPECS:
        src = _find_strip(spec.filename)
        raw = np.array(Image.open(src).convert("RGBA"))
        cleaned = key_warden_green(raw)
        frames = _segment_with_fallback(cleaned, spec.expected_count, spec.label)
        ref_h = max(1, frames[spec.ref_index].shape[0]) * spec.ref_height_divisor
        scale = TARGET_REF_H / float(ref_h)

        # Keep true-to-life scale without clipping giant war-mauls outside 320x320.
        max_w = max(f.shape[1] for f in frames)
        max_h = max(f.shape[0] for f in frames)
        cap = min(scale, MAX_CELL_SPAN / float(max(1, max_w)), MAX_CELL_SPAN / float(max(1, max_h)))
        if cap < scale:
            print(f"  [{spec.label}] uniform cap: {scale:.4f} -> {cap:.4f} (ref_h={ref_h}, max={max_w}x{max_h})")
            scale = cap
        else:
            print(f"  [{spec.label}] scale={scale:.4f} (ref_h={ref_h}, max={max_w}x{max_h})")

        for sl in spec.slices:
            cells: list[list[int]] = []
            thumbs: list[Image.Image] = []
            for offset_i, idx in enumerate(sl.indices):
                crop = frames[idx]
                nw = max(1, min(CELL_SIZE - 4, int(round(crop.shape[1] * scale))))
                nh = max(1, min(BASELINE_Y - 2, int(round(crop.shape[0] * scale))))
                resized = np.array(
                    Image.fromarray(crop, mode="RGBA").resize((nw, nh), Image.Resampling.LANCZOS)
                )
                resized[:, :, 3] = np.where(resized[:, :, 3] >= 128, 255, 0).astype(np.uint8)
                # Final 1-px defringe after Lanczos downsample.
                rgb = resized[:, :, :3].astype(np.int16)
                max_rb = np.maximum(rgb[:, :, 0], rgb[:, :, 2])
                g_dom = rgb[:, :, 1] - max_rb
                kernel = np.ones((3, 3), dtype=np.uint8)
                near_t = cv2.dilate((resized[:, :, 3] == 0).astype(np.uint8), kernel, iterations=1) > 0
                resized[:, :, 3][near_t & (g_dom >= 28) & (rgb[:, :, 1] >= 100)] = 0
                spill = (resized[:, :, 3] > 0) & near_t & (rgb[:, :, 1] > max_rb)
                resized[:, :, 1][spill] = max_rb[spill].astype(np.uint8)

                cell = np.zeros((CELL_SIZE, CELL_SIZE, 4), dtype=np.uint8)
                tcx = _torso_center_x(resized)
                ox = int(round(CELL_SIZE * 0.5 - tcx))
                ox = max(2, min(CELL_SIZE - nw - 2, ox))
                oy = max(2, BASELINE_Y - nh)
                cell[oy:oy + nh, ox:ox + nw] = resized

                col = sl.out_col_start + offset_i
                ry = sl.out_row * CELL_SIZE
                rx = col * CELL_SIZE
                sheet[ry:ry + CELL_SIZE, rx:rx + CELL_SIZE] = cell
                cells.append([col, sl.out_row])
                thumbs.append(Image.fromarray(cell, mode="RGBA"))
            meta_anims[sl.name] = {"frames": cells}
            proof_rows.append((sl.name, thumbs))

    OUT_SHEET.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(sheet, mode="RGBA").save(OUT_SHEET, "PNG")
    meta = {
        "frame_size": CELL_SIZE,
        "baseline_y": BASELINE_Y,
        "target_ref_h": TARGET_REF_H,
        "animations": meta_anims,
    }
    OUT_META.write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print(f"Wrote {OUT_SHEET.relative_to(ROOT)} ({ATLAS_W}x{ATLAS_H}, 25 frames in 320x320 cells)")

    # Save dark-navy proof sheet.
    pw = 6 * 184 + 28
    ph = len(proof_rows) * 204 + 24
    proof = Image.new("RGBA", (pw, ph), (16, 20, 31, 255))
    dr = ImageDraw.Draw(proof)
    oy = 16
    for name, imgs in proof_rows:
        dr.text((16, oy), name, fill=(235, 205, 120, 255))
        ox = 16
        for im in imgs:
            thumb = im.resize((176, 176), Image.Resampling.LANCZOS)
            dr.rectangle([ox - 1, oy + 16, ox + 177, oy + 193], outline=(55, 72, 100, 255), width=1)
            proof.paste(thumb, (ox, oy + 17), thumb)
            ox += 184
        oy += 204
    proof.save(PROOF_OUT, "PNG")
    print(f"Wrote proof: {PROOF_OUT.relative_to(ROOT)}")


if __name__ == "__main__":
    main()
