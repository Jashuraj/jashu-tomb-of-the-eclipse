#!/usr/bin/env python3
"""Batch 5C/6 packer: 25-frame Iron Wing Shield Enforcer (glass slit protected) + 3 metro textures."""

from __future__ import annotations

import json
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw

from pack_batch4_assets import make_seamless_tile, patch_watermark_by_template
from pack_chroma_sprites import segment_characters

ROOT = Path(__file__).resolve().parent.parent
RAW_5C = ROOT / "raw_art" / "batch_5c"
RAW_METRO = ROOT / "raw_art" / "batch_6_metro"

OUT_SHEET = ROOT / "assets" / "sprites" / "enemies" / "ironwing_shield_sheet.png"
OUT_META = ROOT / "assets" / "sprites" / "enemies" / "ironwing_shield_sheet_meta.json"
OUT_PROOF = ROOT / "raw_art" / "shield_cutout_check.png"
OUT_METRO = ROOT / "assets" / "textures" / "viaduct"

CELL_SIZE: int = 256
BASELINE_Y: int = 248
TARGET_REF_H: float = 222.0
MAX_CELL_SPAN: float = 246.0


def shield_chroma_key_and_despill(rgba: np.ndarray) -> np.ndarray:
    """Key vivid chroma green ONLY (G >= 175 and G - max(R,B) >= 85) so mint glass slit stays opaque."""
    out = rgba.copy()
    rgb = out[:, :, :3].astype(np.int16)
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    max_rb = np.maximum(r, b)
    g_dom = g - max_rb

    # Strict vivid neon chroma key ONLY — keeps pale mint-green shield glass 100% solid.
    is_vivid_green = (g >= 175) & (g_dom >= 85)
    alpha = np.where(is_vivid_green, 0, 255).astype(np.uint8)

    # Drop tiny specks and isolated Flow star watermark in bottom-right corner.
    h, w = alpha.shape
    num_lbl, lbl_img, stats, centroids = cv2.connectedComponentsWithStats(alpha, connectivity=8)
    clean_alpha = np.zeros_like(alpha)
    for lbl in range(1, num_lbl):
        area = int(stats[lbl, cv2.CC_STAT_AREA])
        cx, cy = float(centroids[lbl][0]), float(centroids[lbl][1])
        if area < 350:
            continue
        if cx > w * 0.85 and cy > h * 0.70 and area < 16000:
            comp_mask = lbl_img == lbl
            if float(g_dom[comp_mask].mean()) > 6.0 or float(rgb[comp_mask].mean()) > 150.0:
                continue
        clean_alpha[lbl_img == lbl] = 255

    # Trim strictly vivid-green 1-px outer AA fringe touching transparency.
    kernel = np.ones((3, 3), dtype=np.uint8)
    for _ in range(2):
        touches_trans = cv2.dilate((clean_alpha == 0).astype(np.uint8), kernel, iterations=1) > 0
        fringe = (clean_alpha > 0) & touches_trans & (g_dom >= 36) & (g >= 115)
        if not np.any(fringe):
            break
        clean_alpha[fringe] = 0

    # Clamp G <= max(R, B) on ALL greenish pixels so the clear shield glass reads frosted silver-grey!
    greenish = (clean_alpha > 0) & (g > max_rb)
    out[:, :, 1][greenish] = max_rb[greenish].astype(np.uint8)
    out[:, :, 3] = clean_alpha
    return out


def segment_by_x_valleys(rgba_clean: np.ndarray, expected_count: int, label: str) -> list[np.ndarray]:
    """Segment strip strictly into expected_count frames using horizontal X-column valleys."""
    alpha = (rgba_clean[:, :, 3] > 0).astype(np.uint8)
    col_sums = alpha.sum(axis=0)
    h, w = alpha.shape

    # Locate contiguous occupied X bands (small gaps < 14 px merged inside a pose).
    occupied = col_sums > 0
    runs: list[tuple[int, int]] = []
    in_run = False
    start = 0
    for x in range(w):
        if occupied[x] and not in_run:
            start = x
            in_run = True
        elif not occupied[x] and in_run:
            runs.append((start, x))
            in_run = False
    if in_run:
        runs.append((start, w))

    # Merge tiny adjacent fragments (e.g., baton tip separated by 10 px horizontally) until >= expected_count.
    merged: list[list[int]] = [[a, b] for a, b in runs if (b - a) >= 12]
    while len(merged) > expected_count:
        # Merge the closest pair by X gap.
        best_i = min(range(len(merged) - 1), key=lambda i: merged[i + 1][0] - merged[i][1])
        merged[best_i][1] = merged[best_i + 1][1]
        merged.pop(best_i + 1)

    if len(merged) != expected_count:
        raise RuntimeError(f"{label}: expected {expected_count} X-valley frames, found {len(merged)}: {merged}")

    crops: list[np.ndarray] = []
    for x0, x1 in merged:
        sub = rgba_clean[:, x0:x1]
        ys, xs = np.where(sub[:, :, 3] > 0)
        if len(xs) == 0:
            raise RuntimeError(f"{label}: empty slice {x0}..{x1}")
        y0, y1 = int(ys.min()), int(ys.max()) + 1
        cx0, cx1 = int(xs.min()), int(xs.max()) + 1
        crops.append(sub[y0:y1, cx0:cx1].copy())
    return crops


def pack_shield_atlas() -> Image.Image:
    specs = [
        ("idle", "strip_shield_idle.png", 4, 0, [("idle", (0, 1, 2, 3), 0, 0)]),
        ("walk", "strip_shield_walk.png", 6, 0, [("walk", (0, 1, 2, 3, 4, 5), 1, 0)]),
        ("baton_attack", "strip_shield_baton_attack.png", 5, 0, [("baton_attack", (0, 1, 2, 3, 4), 2, 0)]),
        ("shield_bash_red", "strip_shield_bash_red.png", 4, 0, [("shield_bash_red", (0, 1, 2, 3), 3, 0)]),
        (
            "stagger_death",
            "strip_shield_stagger_death.png",
            6,
            0,
            [("stagger", (0, 1), 4, 0), ("death", (2, 3, 4, 5), 4, 2)],
        ),
    ]

    cols, rows = 8, 8
    sheet = np.zeros((rows * CELL_SIZE, cols * CELL_SIZE, 4), dtype=np.uint8)
    meta: dict = {
        "cell_size": CELL_SIZE,
        "sheet_cols": cols,
        "sheet_rows": rows,
        "baseline_y": BASELINE_Y,
        "target_ref_height": TARGET_REF_H,
        "animations": {},
    }

    for label, fname, count, ref_i, slices in specs:
        src_path = RAW_5C / fname
        if not src_path.exists():
            raise FileNotFoundError(f"Missing shield strip: {src_path}")
        raw = np.array(Image.open(src_path).convert("RGBA"))
        cleaned = shield_chroma_key_and_despill(raw)
        frames = segment_characters(cleaned, count, label)

        ref_h = frames[ref_i].shape[0]
        scale = TARGET_REF_H / float(ref_h)
        max_w = max(f.shape[1] for f in frames)
        max_h = max(f.shape[0] for f in frames)
        scale = min(scale, MAX_CELL_SPAN / float(max_w), MAX_CELL_SPAN / float(max_h))

        for sl_name, indices, out_row, out_col_start in slices:
            placed: list[list[int]] = []
            for offset_i, src_idx in enumerate(indices):
                out_col = out_col_start + offset_i
                crop = frames[src_idx]
                nw = max(1, int(round(crop.shape[1] * scale)))
                nh = max(1, int(round(crop.shape[0] * scale)))
                resized = np.array(
                    Image.fromarray(crop, mode="RGBA").resize((nw, nh), Image.Resampling.LANCZOS)
                )
                resized[:, :, 3] = np.where(resized[:, :, 3] >= 128, 255, 0).astype(np.uint8)
                rgb = resized[:, :, :3].astype(np.int16)
                max_rb = np.maximum(rgb[:, :, 0], rgb[:, :, 2])
                # Final silver-grey despill pass protecting glass slit.
                spill = (resized[:, :, 3] > 0) & (rgb[:, :, 1] > max_rb)
                resized[:, :, 1][spill] = max_rb[spill].astype(np.uint8)

                # Align by upper-torso X center (top 15%-50%) + strict y=248 boot baseline.
                y_lo = int(nh * 0.15)
                y_hi = max(y_lo + 1, int(nh * 0.50))
                band = resized[y_lo:y_hi, :, 3] > 0
                torso_cx = float(np.where(band)[1].mean()) if np.any(band) else float(nw) * 0.5
                rel_x = max(0, min(CELL_SIZE - nw, int(round((CELL_SIZE * 0.5) - torso_cx))))
                dest_x = out_col * CELL_SIZE + rel_x
                dest_y = out_row * CELL_SIZE + max(2, BASELINE_Y - nh)
                sheet[dest_y:dest_y + nh, dest_x:dest_x + nw] = resized
                placed.append([out_col, out_row])

            meta["animations"][sl_name] = {
                "row": out_row,
                "frames": placed,
                "source_strip": fname,
                "source_indices": list(indices),
            }
        print(f"Packed shield {label}: {count}f ref_h={ref_h} scale={scale:.4f}")

    OUT_SHEET.parent.mkdir(parents=True, exist_ok=True)
    sheet_img = Image.fromarray(sheet, mode="RGBA")
    sheet_img.save(OUT_SHEET, "PNG")
    OUT_META.write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
    print(f"Wrote {OUT_SHEET.name} ({OUT_SHEET.stat().st_size} bytes, 2048x2048)")

    # Save dark-navy proof sheet of all 5 packed rows (6 cols x 5 rows)
    pw, ph = 6 * CELL_SIZE, 5 * CELL_SIZE
    proof = Image.new("RGBA", (pw, ph), (16, 20, 31, 255))
    proof.alpha_composite(sheet_img.crop((0, 0, pw, ph)))
    dr = ImageDraw.Draw(proof)
    for r in range(5):
        yb = r * CELL_SIZE + BASELINE_Y
        dr.line([(0, yb), (pw, yb)], fill=(120, 96, 44, 255), width=1)
        dr.line([(0, r * CELL_SIZE), (pw, r * CELL_SIZE)], fill=(36, 46, 64, 255), width=1)
    for c in range(1, 6):
        dr.line([(c * CELL_SIZE, 0), (c * CELL_SIZE, ph)], fill=(36, 46, 64, 255), width=1)
    OUT_PROOF.parent.mkdir(parents=True, exist_ok=True)
    proof.save(OUT_PROOF, "PNG")
    print(f"Wrote shield proof: {OUT_PROOF}")
    return sheet_img


def pack_metro_textures() -> None:
    OUT_METRO.mkdir(parents=True, exist_ok=True)
    for fname in ["tex_metro_concrete.png", "tex_metro_pillar.png", "tex_metro_train.png"]:
        src_path = RAW_METRO / fname
        if not src_path.exists():
            print(f"Skip missing metro texture: {fname}")
            continue
        rgb = np.array(Image.open(src_path).convert("RGB"), dtype=np.uint8)
        cleaned = patch_watermark_by_template(rgb, (1585, 1585, 1840, 1895))
        seamless = make_seamless_tile(Image.fromarray(cleaned, mode="RGB"), out_size=512, blend_width=20)
        seamless.save(OUT_METRO / fname, "PNG")
        print(f"Wrote {fname} (512x512 border-preserved)")


def main() -> None:
    pack_shield_atlas()
    pack_metro_textures()


if __name__ == "__main__":
    main()
