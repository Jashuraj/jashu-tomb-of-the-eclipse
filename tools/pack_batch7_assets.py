#!/usr/bin/env python3
"""Batch 6/7 asset packer: Kareem cameo portrait + 3 Nile Auction Ship textures."""

from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

from make_npc_portraits import OUT_SIZE, remove_outer_bg_safe
from pack_batch4_assets import make_seamless_tile, patch_watermark_by_template

ROOT = Path(__file__).resolve().parent.parent
RAW_ROOT = ROOT / "raw_art"
OUT_PORTRAIT = ROOT / "assets" / "sprites" / "ui" / "kareem_portrait.png"
OUT_SHIP = ROOT / "assets" / "textures" / "auction_ship"
PROOF_OUT = ROOT / "raw_art" / "batch7_check.png"


def _find_in_batches(subfolders: tuple[str, ...], filename: str) -> Path | None:
    for sub in subfolders:
        cand = RAW_ROOT / sub / filename
        if cand.exists():
            return cand
    return None


def make_auction_backdrop(size: int) -> np.ndarray:
    """Dark mahogany-navy ship auction cabin backdrop with subtle warm crimson-gold glow."""
    ys, xs = np.mgrid[0:size, 0:size].astype(np.float32)
    cx, cy = size * 0.5, size * 0.44
    dist = np.sqrt((xs - cx) ** 2 + (ys - cy) ** 2) / (size * 0.72)
    vig = np.clip(1.0 - dist, 0.0, 1.0) ** 1.4

    r = 22.0 + 38.0 * vig
    g = 12.0 + 18.0 * vig
    b = 18.0 + 20.0 * vig

    lx, ly = size * 0.78, size * 0.62
    ld = np.sqrt((xs - lx) ** 2 + (ys - ly) ** 2) / (size * 0.56)
    glow = np.exp(-(ld ** 2) * 2.1)
    r += 58.0 * glow
    g += 28.0 * glow
    b += 10.0 * glow

    out = np.zeros((size, size, 4), dtype=np.uint8)
    out[:, :, 0] = np.clip(r, 0, 255).astype(np.uint8)
    out[:, :, 1] = np.clip(g, 0, 255).astype(np.uint8)
    out[:, :, 2] = np.clip(b, 0, 255).astype(np.uint8)
    out[:, :, 3] = 255
    return out


def pack_kareem_portrait() -> Image.Image | None:
    src = _find_in_batches(("batch_7_refs", "batch_6_refs"), "kareem_ref_right.png")
    if src is None:
        print("Skip kareem_portrait.png (source not found)")
        return None
    raw = np.array(Image.open(src).convert("RGBA"))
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
    x0 = max(0, min(cleaned.shape[1] - crop_size, int(round(head_cx - crop_size * 0.5))))
    x1 = x0 + crop_size

    crop = cleaned[y0:y1, x0:x1]
    fg_arr = np.array(Image.fromarray(crop, mode="RGBA").resize((OUT_SIZE, OUT_SIZE), Image.Resampling.LANCZOS)).astype(np.float32)
    bg_arr = make_auction_backdrop(OUT_SIZE).astype(np.float32)
    a = fg_arr[:, :, 3:4] / 255.0
    comp = fg_arr[:, :, :3] * a + bg_arr[:, :, :3] * (1.0 - a)

    out_rgba = np.zeros((OUT_SIZE, OUT_SIZE, 4), dtype=np.uint8)
    out_rgba[:, :, :3] = np.clip(comp, 0, 255).astype(np.uint8)
    out_rgba[:, :, 3] = 255
    img = Image.fromarray(out_rgba, mode="RGBA")
    OUT_PORTRAIT.parent.mkdir(parents=True, exist_ok=True)
    img.save(OUT_PORTRAIT, "PNG")
    print(f"Wrote {OUT_PORTRAIT.name} from {src.parent.name}")
    return img


def pack_ship_textures() -> list[tuple[str, Image.Image]]:
    OUT_SHIP.mkdir(parents=True, exist_ok=True)
    out: list[tuple[str, Image.Image]] = []
    for fname in ["tex_ship_steel_deck.png", "tex_ship_hull_panel.png", "tex_auction_carpet.png"]:
        src = _find_in_batches(("batch_7_ship", "batch_6_ship"), fname)
        if src is None:
            print(f"Skip missing ship texture: {fname}")
            continue
        rgb = np.array(Image.open(src).convert("RGB"), dtype=np.uint8)
        cleaned = patch_watermark_by_template(rgb, (1585, 1585, 1840, 1895))
        seamless = make_seamless_tile(Image.fromarray(cleaned, mode="RGB"), out_size=512, blend_width=20)
        seamless.save(OUT_SHIP / fname, "PNG")
        out.append((fname, seamless))
        print(f"Wrote {fname} (512x512 border-preserved) from {src.parent.name}")
    return out


def main() -> None:
    kp = pack_kareem_portrait()
    texs = pack_ship_textures()
    if kp is not None or texs:
        canvas = Image.new("RGBA", (1180, 420), (16, 20, 31, 255))
        dr = ImageDraw.Draw(canvas)
        if kp is not None:
            canvas.paste(kp, (24, 40))
            dr.text((24, 18), "kareem_portrait.png", fill=(230, 200, 120, 255))
        ox = 190
        for name, tex in texs:
            canvas.paste(tex.resize((280, 280), Image.Resampling.LANCZOS), (ox, 40))
            dr.text((ox, 330), name, fill=(210, 225, 240, 255))
            ox += 316
        canvas.save(PROOF_OUT, "PNG")
        print(f"Wrote proof: {PROOF_OUT}")


if __name__ == "__main__":
    main()
