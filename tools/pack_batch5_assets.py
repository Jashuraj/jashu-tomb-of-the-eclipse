#!/usr/bin/env python3
"""Batch 5 asset packer: Nour portrait, Nour chroma-key NPC sheet, and 4 Cairo Museum textures."""

from __future__ import annotations

import json
from pathlib import Path

import cv2
import numpy as np
from PIL import Image, ImageDraw

from pack_batch4_assets import make_seamless_tile, patch_watermark_by_template
from pack_chroma_sprites import (
    BASELINE_Y,
    CELL_SIZE,
    TARGET_REF_H,
    chroma_key_and_despill,
    segment_characters,
)
from make_npc_portraits import OUT_SIZE, remove_outer_bg_safe

ROOT = Path(__file__).resolve().parent.parent
RAW_REF = ROOT / "raw_art" / "batch_5_refs" / "nour_ref_right.png"
RAW_NOUR_STRIP = ROOT / "raw_art" / "batch_5b" / "strip_nour_idle_talk.png"
RAW_MUSEUM = ROOT / "raw_art" / "batch_5_museum"

OUT_PORTRAIT = ROOT / "assets" / "sprites" / "ui" / "nour_portrait.png"
OUT_NOUR_SHEET = ROOT / "assets" / "sprites" / "npcs" / "nour_sheet.png"
OUT_NOUR_META = ROOT / "assets" / "sprites" / "npcs" / "nour_sheet_meta.json"
OUT_MUSEUM = ROOT / "assets" / "textures" / "cairo_museum"
PROOF_PATH = ROOT / "raw_art" / "batch5_check.png"


def make_museum_backdrop(size: int) -> np.ndarray:
    """Create a dark sandstone-indigo Cairo Museum portrait backdrop with subtle warm lamp glow."""
    ys, xs = np.mgrid[0:size, 0:size].astype(np.float32)
    cx, cy = size * 0.5, size * 0.44
    dist = np.sqrt((xs - cx) ** 2 + (ys - cy) ** 2) / (size * 0.72)
    vig = np.clip(1.0 - dist, 0.0, 1.0) ** 1.4

    r = 16.0 + 30.0 * vig
    g = 17.0 + 26.0 * vig
    b = 24.0 + 24.0 * vig

    lx, ly = size * 0.78, size * 0.65
    ld = np.sqrt((xs - lx) ** 2 + (ys - ly) ** 2) / (size * 0.58)
    glow = np.exp(-(ld ** 2) * 2.1)
    r += 54.0 * glow
    g += 36.0 * glow
    b += 14.0 * glow

    out = np.zeros((size, size, 4), dtype=np.uint8)
    out[:, :, 0] = np.clip(r, 0, 255).astype(np.uint8)
    out[:, :, 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[:, :, 2] = np.clip(b, 0, 255).astype(np.uint8)
    out[:, :, 3] = 255
    return out


def build_nour_portrait() -> Image.Image:
    raw = np.array(Image.open(RAW_REF).convert("RGBA"))
    cleaned = remove_outer_bg_safe(raw)

    alpha = cleaned[:, :, 3] > 0
    ys, xs = np.where(alpha)
    char_top = int(ys.min())
    char_bottom = int(ys.max())
    char_h = char_bottom - char_top

    head_band_y1 = char_top + int(char_h * 0.14)
    _hys, hxs = np.where(alpha[char_top:head_band_y1, :])
    head_cx = float(hxs.mean()) + 8.0

    crop_size = int(round(char_h * 0.295))
    top_pad = int(round(crop_size * 0.11))
    y0 = max(0, char_top - top_pad)
    y1 = min(cleaned.shape[0], y0 + crop_size)
    x0 = int(round(head_cx - crop_size * 0.5))
    x0 = max(0, min(cleaned.shape[1] - crop_size, x0))
    x1 = x0 + crop_size

    crop = cleaned[y0:y1, x0:x1]
    fg_img = Image.fromarray(crop, mode="RGBA").resize((OUT_SIZE, OUT_SIZE), Image.Resampling.LANCZOS)
    fg_arr = np.array(fg_img).astype(np.float32)

    bg_arr = make_museum_backdrop(OUT_SIZE).astype(np.float32)
    a = fg_arr[:, :, 3:4] / 255.0
    comp = fg_arr[:, :, :3] * a + bg_arr[:, :, :3] * (1.0 - a)

    out_rgba = np.zeros((OUT_SIZE, OUT_SIZE, 4), dtype=np.uint8)
    out_rgba[:, :, :3] = np.clip(comp, 0, 255).astype(np.uint8)
    out_rgba[:, :, 3] = 255

    res = Image.fromarray(out_rgba, mode="RGBA")
    OUT_PORTRAIT.parent.mkdir(parents=True, exist_ok=True)
    res.save(OUT_PORTRAIT, "PNG")
    print(f"Wrote {OUT_PORTRAIT.name} ({OUT_SIZE}x{OUT_SIZE})")
    return res


def pack_nour_sheet() -> tuple[Image.Image, dict]:
    cols, rows = 8, 1
    sheet = np.zeros((rows * CELL_SIZE, cols * CELL_SIZE, 4), dtype=np.uint8)
    if RAW_NOUR_STRIP.exists():
        raw = np.array(Image.open(RAW_NOUR_STRIP).convert("RGBA"))
        cleaned = chroma_key_and_despill(raw)
        frames = segment_characters(cleaned, 6, "nour")
        ref_h = frames[0].shape[0]
        scale = TARGET_REF_H / float(ref_h)
        max_w = max(f.shape[1] for f in frames)
        max_h = max(f.shape[0] for f in frames)
        scale = min(scale, 246.0 / float(max_w), 246.0 / float(max_h))

        for col_i, crop in enumerate(frames):
            new_w = max(1, int(round(crop.shape[1] * scale)))
            new_h = max(1, int(round(crop.shape[0] * scale)))
            resized = np.array(Image.fromarray(crop, mode="RGBA").resize((new_w, new_h), Image.Resampling.LANCZOS))
            resized[:, :, 3] = np.where(resized[:, :, 3] >= 128, 255, 0).astype(np.uint8)
            rgb = resized[:, :, :3].astype(np.int16)
            max_rb = np.maximum(rgb[:, :, 0], rgb[:, :, 2])
            g_dom = rgb[:, :, 1] - max_rb
            kernel = np.ones((3, 3), dtype=np.uint8)
            touches_trans = cv2.dilate((resized[:, :, 3] == 0).astype(np.uint8), kernel, iterations=1) > 0
            resized[:, :, 3][touches_trans & (g_dom >= 28) & (rgb[:, :, 1] >= 90)] = 0
            edge_spill = (resized[:, :, 3] > 0) & touches_trans & (rgb[:, :, 1] > max_rb)
            resized[:, :, 1][edge_spill] = max_rb[edge_spill].astype(np.uint8)

            # Upper-torso X-center alignment (top 15%-50%) + strict y=248 baseline.
            y_lo = int(new_h * 0.15)
            y_hi = max(y_lo + 1, int(new_h * 0.50))
            band = resized[y_lo:y_hi, :, 3] > 0
            torso_cx = float(np.where(band)[1].mean()) if np.any(band) else float(new_w) * 0.5
            rel_x = max(0, min(CELL_SIZE - new_w, int(round((CELL_SIZE * 0.5) - torso_cx))))
            dest_x = col_i * CELL_SIZE + rel_x
            dest_y = max(2, BASELINE_Y - new_h)
            sheet[dest_y:dest_y + new_h, dest_x:dest_x + new_w] = resized

        meta = {
            "cell_size": CELL_SIZE,
            "sheet_cols": cols,
            "sheet_rows": rows,
            "baseline_y": BASELINE_Y,
            "target_ref_height": TARGET_REF_H,
            "animations": {
                "nour_idle": {"row": 0, "frames": [[0, 0], [1, 0], [2, 0], [3, 0]], "source_strip": RAW_NOUR_STRIP.name},
                "nour_talk": {"row": 0, "frames": [[4, 0], [5, 0]], "source_strip": RAW_NOUR_STRIP.name},
            },
        }
        print(f"Packed Nour 6f strip -> {OUT_NOUR_SHEET.name} (2048x256, scale={scale:.4f})")
    else:
        raw = np.array(Image.open(RAW_REF).convert("RGBA"))
        cleaned = remove_outer_bg_safe(raw)
        ys, xs = np.where(cleaned[:, :, 3] > 0)
        crop = cleaned[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
        scale = TARGET_REF_H / float(crop.shape[0])
        new_w = max(1, int(round(crop.shape[1] * scale)))
        new_h = max(1, int(round(crop.shape[0] * scale)))
        resized = np.array(Image.fromarray(crop, mode="RGBA").resize((new_w, new_h), Image.Resampling.LANCZOS))
        resized[:, :, 3] = np.where(resized[:, :, 3] >= 128, 255, 0).astype(np.uint8)
        dest_x = (CELL_SIZE - new_w) // 2
        dest_y = max(2, BASELINE_Y - new_h)
        sheet[dest_y:dest_y + new_h, dest_x:dest_x + new_w] = resized
        meta = {
            "cell_size": CELL_SIZE,
            "sheet_cols": cols,
            "sheet_rows": rows,
            "baseline_y": BASELINE_Y,
            "animations": {
                "nour_idle": {"row": 0, "frames": [[0, 0]]},
                "nour_talk": {"row": 0, "frames": [[0, 0]]},
            },
        }
        print(f"Packed Nour 1f fallback -> {OUT_NOUR_SHEET.name}")

    OUT_NOUR_SHEET.parent.mkdir(parents=True, exist_ok=True)
    img = Image.fromarray(sheet, mode="RGBA")
    img.save(OUT_NOUR_SHEET, "PNG")
    OUT_NOUR_META.write_text(json.dumps(meta, indent=2) + "\n", encoding="utf-8")
    return img, meta


def pack_museum_textures() -> list[tuple[str, Image.Image]]:
    OUT_MUSEUM.mkdir(parents=True, exist_ok=True)
    names = [
        "tex_museum_marble.png",
        "tex_museum_wall.png",
        "tex_museum_pillar.png",
        "tex_museum_wood_case.png",
    ]
    out: list[tuple[str, Image.Image]] = []
    for fname in names:
        src_path = RAW_MUSEUM / fname
        if not src_path.exists():
            print(f"Skip missing texture: {fname}")
            continue
        rgb = np.array(Image.open(src_path).convert("RGB"), dtype=np.uint8)
        cleaned = patch_watermark_by_template(rgb, (1585, 1585, 1840, 1895))
        # Preserve original seamless marble/panel/frieze tile borders instead of slicing mid-tile.
        seamless = make_seamless_tile(Image.fromarray(cleaned, mode="RGB"), out_size=512, blend_width=20)
        seamless.save(OUT_MUSEUM / fname, "PNG")
        out.append((fname, seamless))
        print(f"Wrote {fname} (512x512 border-preserved)")
    return out


def build_proof(portrait: Image.Image, nour_sheet: Image.Image, textures: list[tuple[str, Image.Image]]) -> None:
    canvas = Image.new("RGBA", (1600, 920), (16, 20, 31, 255))
    draw = ImageDraw.Draw(canvas)

    # Top row: portrait + 6 Nour frames
    canvas.paste(portrait, (24, 30))
    draw.text((24, 12), "nour_portrait.png", fill=(230, 200, 120, 255))
    crop_6 = nour_sheet.crop((0, 0, 6 * CELL_SIZE, CELL_SIZE))
    crop_6.thumbnail((1380, 230), Image.Resampling.LANCZOS)
    canvas.paste(crop_6, (184, 24), crop_6)
    draw.text((184, 8), "nour_sheet.png (idle 0-3, talk 4-5)", fill=(230, 200, 120, 255))

    # Row 2: 4 museum textures
    ox = 24
    oy = 290
    draw.text((24, 268), "Cairo Museum Textures (512x512 Cleaned)", fill=(230, 200, 120, 255))
    for name, tex in textures:
        canvas.paste(tex.resize((256, 256), Image.Resampling.LANCZOS), (ox, oy))
        draw.text((ox, oy + 264), name, fill=(210, 225, 240, 255))
        ox += 300

    # Row 3: 2x2 tile preview
    ox = 24
    oy = 590
    draw.text((24, 570), "2x2 Seamless Tile Check", fill=(230, 200, 120, 255))
    for name, tex in textures:
        tile = tex.resize((140, 140), Image.Resampling.LANCZOS)
        grid = Image.new("RGB", (280, 280))
        grid.paste(tile, (0, 0))
        grid.paste(tile, (140, 0))
        grid.paste(tile, (0, 140))
        grid.paste(tile, (140, 140))
        canvas.paste(grid, (ox, oy))
        draw.text((ox, oy + 286), "2x2 " + name, fill=(210, 225, 240, 255))
        ox += 310

    PROOF_PATH.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(PROOF_PATH, "PNG")
    print(f"Wrote proof sheet: {PROOF_PATH}")


def main() -> None:
    portrait = build_nour_portrait()
    nour_sheet, _meta = pack_nour_sheet()
    textures = pack_museum_textures()
    build_proof(portrait, nour_sheet, textures)


if __name__ == "__main__":
    main()
