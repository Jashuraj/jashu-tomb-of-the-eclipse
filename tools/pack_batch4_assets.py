#!/usr/bin/env python3
"""Batch 4 asset cleaner, chroma-key icon packer, texture tile-prepper, and proof sheet generator."""

from __future__ import annotations

import os
from pathlib import Path
from typing import Tuple

import cv2
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
RAW_UI = ROOT / "raw_art" / "batch_4_ui"
RAW_TEX = ROOT / "raw_art" / "batch_4_textures"
OUT_UI = ROOT / "assets" / "sprites" / "ui"
OUT_TEX = ROOT / "assets" / "textures" / "pier_nine"
PROOF_PATH = ROOT / "raw_art" / "batch4_check.png"


def chroma_key_and_despill(img: Image.Image, corner_frac: float = 0.10) -> Image.Image:
    """Remove corner Gemini watermark, chroma-key #00FF00 background, and despill edges."""
    rgba = np.array(img.convert("RGBA"), dtype=np.uint8)
    h, w, _ = rgba.shape

    # Force bottom-right corner pure green to erase corner watermark cleanly.
    cy = int(h * (1.0 - corner_frac))
    cx = int(w * (1.0 - corner_frac))
    rgba[cy:, cx:, :3] = [0, 255, 0]

    r = rgba[:, :, 0].astype(np.int16)
    g = rgba[:, :, 1].astype(np.int16)
    b = rgba[:, :, 2].astype(np.int16)
    max_rb = np.maximum(r, b)
    g_dom = g - max_rb

    # Primary green-screen mask (preserves gold, bronze, orange corona, and cyan glow where B is high).
    bg_mask = (g >= 140) & (g_dom >= 45)
    # Soft fringe mask only on pixels adjacent to the keyed background.
    bg_u8 = bg_mask.astype(np.uint8)
    kernel = np.ones((3, 3), dtype=np.uint8)
    dilated_1 = cv2.dilate(bg_u8, kernel, iterations=1) > 0
    dilated_2 = cv2.dilate(bg_u8, kernel, iterations=2) > 0
    fringe_inner = dilated_1 & (~bg_mask)
    fringe_outer = dilated_2 & (~bg_mask)

    # Clear stubborn pale-green halo pixels directly touching transparency.
    halo_clear = fringe_inner & (g >= 110) & (g_dom >= 24)
    # Also remove enclosed bright-green gaps trapped inside letters (handled by global bg_mask above).
    alpha = rgba[:, :, 3].copy()
    alpha[bg_mask | halo_clear] = 0

    # Despill green bleed along 2-px border without hurting cyan runes (where B >= G or R+B high).
    spill_mask = fringe_outer & (g > max_rb)
    # Gentle partial clamp when cyan/blue is already strong.
    is_cyan = (b > r + 25) & (b >= 110)
    clamped_g = np.where(is_cyan, np.minimum(g, max_rb + 18), max_rb)
    rgba[:, :, 1] = np.where(spill_mask, np.clip(clamped_g, 0, 255), rgba[:, :, 1]).astype(np.uint8)

    # Secondary cleanup on isolated green specks (area < 12 px) adjacent to transparency.
    alpha_u8 = (alpha > 0).astype(np.uint8)
    num_cc, labels, stats, _ = cv2.connectedComponentsWithStats(alpha_u8, connectivity=8)
    for idx in range(1, num_cc):
        if stats[idx, cv2.CC_STAT_AREA] < 12:
            alpha[labels == idx] = 0

    rgba[:, :, 3] = alpha
    return Image.fromarray(rgba, mode="RGBA")


def tight_crop_and_fit(
    img: Image.Image,
    target_size: Tuple[int, int] | None = None,
    max_width: int | None = None,
    pad_px: int = 8,
) -> Image.Image:
    """Tight-crop to non-transparent bounds and fit cleanly with margin."""
    arr = np.array(img)
    ys, xs = np.where(arr[:, :, 3] > 10)
    if len(xs) == 0 or len(ys) == 0:
        raise ValueError("Image is completely transparent after keying.")
    x0, x1 = int(xs.min()), int(xs.max()) + 1
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    cropped = img.crop((x0, y0, x1, y1))

    if max_width is not None:
        cw, ch = cropped.size
        if cw > max_width - pad_px * 2:
            scale = (max_width - pad_px * 2) / float(cw)
            nw = max(1, int(round(cw * scale)))
            nh = max(1, int(round(ch * scale)))
            cropped = cropped.resize((nw, nh), Image.Resampling.LANCZOS)
        canvas = Image.new("RGBA", (cropped.width + pad_px * 2, cropped.height + pad_px * 2), (0, 0, 0, 0))
        canvas.paste(cropped, (pad_px, pad_px), cropped)
        return canvas

    assert target_size is not None
    tw, th = target_size
    avail_w = max(1, tw - pad_px * 2)
    avail_h = max(1, th - pad_px * 2)
    cw, ch = cropped.size
    scale = min(avail_w / float(cw), avail_h / float(ch))
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(ch * scale)))
    resized = cropped.resize((nw, nh), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (tw, th), (0, 0, 0, 0))
    ox = (tw - nw) // 2
    oy = (th - nh) // 2
    canvas.paste(resized, (ox, oy), resized)
    return canvas


def pack_touch_icons() -> list[tuple[str, Image.Image]]:
    """Slice 4x2 white-on-black sheet into 8 centered 128x128 RGBA icons."""
    src = Image.open(RAW_UI / "touch_icons_grid.png").convert("RGB")
    arr = np.array(src, dtype=np.uint8)
    h, w, _ = arr.shape

    # Clear bottom-right 8% x 8% corner to pure black to drop any corner sparkle.
    arr[int(h * 0.92):, int(w * 0.92):] = 0

    names = [
        ["icon_jump.png", "icon_shoot.png", "icon_sword.png", "icon_dodge.png"],
        ["icon_craft.png", "icon_pause.png", "icon_settings.png", "icon_map.png"],
    ]
    cw = w // 4
    ch = h // 2
    results: list[tuple[str, Image.Image]] = []

    for r_idx in range(2):
        for c_idx in range(4):
            cell = arr[r_idx * ch:(r_idx + 1) * ch, c_idx * cw:(c_idx + 1) * cw]
            lum = cell.mean(axis=2).astype(np.float32)
            # Clean noise floor < 20 -> 0; boost crisp white icons slightly so mid-AA stays sharp.
            alpha = np.where(lum < 20.0, 0.0, np.clip((lum - 16.0) * (255.0 / 215.0), 0.0, 255.0)).astype(np.uint8)
            rgba = np.zeros((ch, cw, 4), dtype=np.uint8)
            rgba[:, :, :3] = 255
            rgba[:, :, 3] = alpha
            icon_img = tight_crop_and_fit(Image.fromarray(rgba, mode="RGBA"), target_size=(128, 128), pad_px=14)
            out_path = OUT_UI / names[r_idx][c_idx]
            icon_img.save(out_path, "PNG")
            results.append((names[r_idx][c_idx], icon_img))
    return results


def patch_watermark_by_template(rgb: np.ndarray, hole_box: tuple[int, int, int, int]) -> np.ndarray:
    """Replace the Gemini diamond watermark using the best-matching clean texture patch."""
    x0, y0, x1, y1 = hole_box
    pad = 48
    px0, py0 = max(0, x0 - pad), max(0, y0 - pad)
    px1, py1 = min(rgb.shape[1], x1 + pad), min(rgb.shape[0], y1 + pad)
    templ = rgb[py0:py1, px0:px1]
    th, tw, _ = templ.shape

    # Ring mask excludes the watermark rectangle itself when scoring candidate regions.
    mask = np.ones((th, tw), dtype=np.uint8) * 255
    mask[(y0 - py0):(y1 - py0), (x0 - px0):(x1 - px0)] = 0

    # Search clean left/top space avoiding the watermark area entirely.
    search = rgb[:y0 + pad, :].copy()
    templ_gray = cv2.cvtColor(templ, cv2.COLOR_RGB2GRAY)
    search_gray = cv2.cvtColor(search, cv2.COLOR_RGB2GRAY)
    mask_f = mask.astype(np.uint8)

    # Also search left half of full height to capture identical horizontal rows/bricks/planks.
    res = cv2.matchTemplate(search_gray, templ_gray, cv2.TM_SQDIFF, mask=mask_f)
    # Invalidate spots overlapping the watermark box itself.
    inv_x0 = max(0, x0 - tw)
    inv_y0 = max(0, y0 - th)
    res[inv_y0:, inv_x0:] = np.inf
    _, _, min_loc, _ = cv2.minMaxLoc(res)
    sx, sy = min_loc

    # Fall back if top search returned invalid; pick left region in exact same Y band.
    if not np.isfinite(res[sy, sx]):
        sx, sy = max(0, px0 - 512), py0

    patch = rgb[sy:sy + th, sx:sx + tw].astype(np.float32)
    dst = rgb.astype(np.float32).copy()

    # Soft feathered mask strictly covering hole_box with 22 px inner feather ramp.
    blend = np.zeros((th, tw), dtype=np.float32)
    inner_x0 = x0 - px0
    inner_y0 = y0 - py0
    inner_x1 = x1 - px0
    inner_y1 = y1 - py0
    blend[inner_y0:inner_y1, inner_x0:inner_x1] = 1.0
    blend = cv2.GaussianBlur(blend, (45, 45), sigmaX=12.0, sigmaY=12.0)
    # Guarantee full 1.0 opacity over the core star region.
    core = np.zeros_like(blend)
    core[inner_y0 + 16:inner_y1 - 16, inner_x0 + 16:inner_x1 - 16] = 1.0
    blend = np.clip(np.maximum(blend, core), 0.0, 1.0)[:, :, None]

    dst[py0:py1, px0:px1] = dst[py0:py1, px0:px1] * (1.0 - blend) + patch * blend
    return np.clip(dst, 0, 255).astype(np.uint8)


def make_seamless_tile(img: Image.Image, out_size: int = 512, blend_width: int = 64) -> Image.Image:
    """Apply a half-offset feathered seam blend so the texture repeats invisibly."""
    resized = np.array(img.resize((out_size, out_size), Image.Resampling.LANCZOS), dtype=np.float32)
    half = out_size // 2
    shifted = np.roll(np.roll(resized, shift=half, axis=0), shift=half, axis=1)

    # Blend the shifted original seams (now passing through center X=half and Y=half) with unshifted clean interior.
    y_idx = np.abs(np.arange(out_size) - half).astype(np.float32)
    x_idx = np.abs(np.arange(out_size) - half).astype(np.float32)
    bw = float(blend_width) * 0.5
    wy = np.clip(1.0 - y_idx / bw, 0.0, 1.0)
    wx = np.clip(1.0 - x_idx / bw, 0.0, 1.0)
    # Smooth cosine falloff
    wy = 0.5 - 0.5 * np.cos(wy * np.pi)
    wx = 0.5 - 0.5 * np.cos(wx * np.pi)
    w_seam = np.maximum(wy[:, None], wx[None, :])[:, :, None]

    blended = shifted * (1.0 - w_seam) + resized * w_seam
    # Roll back so original framing stays intact while outer edges wrap seamlessly.
    final = np.roll(np.roll(blended, shift=-half, axis=0), shift=-half, axis=1)
    return Image.fromarray(np.clip(final, 0, 255).astype(np.uint8), mode="RGB")


def clean_repeating_texture(filename: str) -> Image.Image:
    """Erase interior Gemini star, crop 7% border, resize to 512x512, and make seamless."""
    rgb = np.array(Image.open(RAW_TEX / filename).convert("RGB"), dtype=np.uint8)
    h, w, _ = rgb.shape

    # Patch the watermark bounding region (~x=1595..1830, y=1595..1835) before cropping.
    cleaned = patch_watermark_by_template(rgb, (1590, 1590, 1835, 1835))

    # Crop 7% off all four edges.
    my = int(round(h * 0.07))
    mx = int(round(w * 0.07))
    cropped = Image.fromarray(cleaned[my:h - my, mx:w - mx], mode="RGB")
    seamless = make_seamless_tile(cropped, out_size=512, blend_width=64)
    seamless.save(OUT_TEX / filename, "PNG")
    return seamless


def clean_ancient_crate() -> Image.Image:
    """Keep full crate framing, mirror clean bottom-left bracket corner over bottom-right watermark."""
    rgb = np.array(Image.open(RAW_TEX / "tex_ancient_crate.png").convert("RGB"), dtype=np.float32)
    h, w, _ = rgb.shape
    # Watermark measured at x=[1590..1773], y=[1607..1774]; 25% = 512 px covers x=[1536..2048], y=[1536..2048].
    sz = int(round(min(w, h) * 0.25))
    bl = rgb[h - sz:h, 0:sz]
    bl_mirrored = np.fliplr(bl)

    # Feathered ramp along top and left edges of the mirrored patch.
    ramp = 38
    wy = np.ones(sz, dtype=np.float32)
    wx = np.ones(sz, dtype=np.float32)
    r_lin = 0.5 - 0.5 * np.cos(np.linspace(0.0, 1.0, ramp, dtype=np.float32) * np.pi)
    wy[:ramp] = r_lin
    wx[:ramp] = r_lin
    alpha = np.minimum(wy[:, None], wx[None, :])[:, :, None]

    dst = rgb.copy()
    dst[h - sz:h, w - sz:w] = dst[h - sz:h, w - sz:w] * (1.0 - alpha) + bl_mirrored * alpha
    out = Image.fromarray(np.clip(dst, 0, 255).astype(np.uint8), mode="RGB")
    out = out.resize((512, 512), Image.Resampling.LANCZOS)
    out.save(OUT_TEX / "tex_ancient_crate.png", "PNG")
    return out


def build_proof_sheet(
    title_logo: Image.Image,
    painted_icons: list[tuple[str, Image.Image]],
    touch_icons: list[tuple[str, Image.Image]],
    textures: list[tuple[str, Image.Image]],
) -> None:
    """Save dark-navy visual proof sheet verifying zero watermarks, zero halos, and clean seams."""
    sheet_w, sheet_h = 1600, 1260
    canvas = Image.new("RGBA", (sheet_w, sheet_h), (16, 20, 31, 255))
    draw = ImageDraw.Draw(canvas)

    # Row 1: Title Logo
    logo_disp = title_logo.copy()
    logo_disp.thumbnail((760, 260), Image.Resampling.LANCZOS)
    canvas.paste(logo_disp, (24, 24), logo_disp)
    draw.text((24, 10), "title_logo.png", fill=(230, 200, 120, 255))

    # Row 1 Right: 4 painted green-keyed icons
    ox = 820
    for name, icon in painted_icons:
        disp = icon.copy()
        disp.thumbnail((156, 156), Image.Resampling.LANCZOS)
        canvas.paste(disp, (ox, 50), disp)
        draw.text((ox, 214), name, fill=(210, 225, 240, 255))
        ox += 186

    # Row 2: 8 white touch & menu icons
    ox = 24
    oy = 310
    draw.text((24, 288), "Touch & Menu Icons (128x128 RGBA)", fill=(230, 200, 120, 255))
    for name, icon in touch_icons:
        draw.rectangle([ox - 4, oy - 4, ox + 132, oy + 132], outline=(55, 70, 95, 255), width=1)
        canvas.paste(icon, (ox, oy), icon)
        draw.text((ox, oy + 138), name.replace(".png", ""), fill=(210, 225, 240, 255))
        ox += 190

    # Row 3: 5 cleaned 512x512 textures (shown at 256x256)
    ox = 24
    oy = 510
    draw.text((24, 488), "Pier Nine Textures (512x512 Cleaned)", fill=(230, 200, 120, 255))
    for name, tex in textures:
        disp = tex.resize((256, 256), Image.Resampling.LANCZOS)
        canvas.paste(disp, (ox, oy))
        draw.text((ox, oy + 264), name, fill=(210, 225, 240, 255))
        ox += 310

    # Row 4: 2x2 tiled preview of the 4 repeating textures to verify seamlessness
    ox = 24
    oy = 830
    draw.text((24, 808), "2x2 Seamless Tile Check", fill=(230, 200, 120, 255))
    for name, tex in textures[:4]:
        tile = tex.resize((180, 180), Image.Resampling.LANCZOS)
        grid = Image.new("RGB", (360, 360))
        grid.paste(tile, (0, 0))
        grid.paste(tile, (180, 0))
        grid.paste(tile, (0, 180))
        grid.paste(tile, (180, 180))
        canvas.paste(grid, (ox, oy))
        draw.text((ox, oy + 368), "2x2 " + name, fill=(210, 225, 240, 255))
        ox += 392

    PROOF_PATH.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(PROOF_PATH, "PNG")


def main() -> None:
    OUT_UI.mkdir(parents=True, exist_ok=True)
    OUT_TEX.mkdir(parents=True, exist_ok=True)

    # 1. Green-screen painted UI assets
    logo_keyed = chroma_key_and_despill(Image.open(RAW_UI / "title_logo.png"), corner_frac=0.10)
    title_logo = tight_crop_and_fit(logo_keyed, max_width=1024, pad_px=12)
    title_logo.save(OUT_UI / "title_logo.png", "PNG")
    print(f"title_logo.png -> {title_logo.size}")

    painted_specs = [
        ("icon_gold_coin.png", (128, 128), 8),
        ("icon_scarab_shard.png", (128, 128), 8),
        ("icon_lucidity.png", (128, 128), 8),
        ("icon_mind_power.png", (256, 256), 12),
    ]
    painted_icons: list[tuple[str, Image.Image]] = []
    for fname, tsize, pad in painted_specs:
        keyed = chroma_key_and_despill(Image.open(RAW_UI / fname), corner_frac=0.10)
        fitted = tight_crop_and_fit(keyed, target_size=tsize, pad_px=pad)
        fitted.save(OUT_UI / fname, "PNG")
        painted_icons.append((fname, fitted))
        print(f"{fname} -> {fitted.size}")

    # 2. 4x2 touch & menu white icons
    touch_icons = pack_touch_icons()
    for fname, im in touch_icons:
        print(f"{fname} -> {im.size}")

    # 3. 5 Pier Nine textures
    textures: list[tuple[str, Image.Image]] = []
    for fname in [
        "tex_dock_concrete.png",
        "tex_warehouse_brick.png",
        "tex_container_rust.png",
        "tex_barge_wood.png",
    ]:
        t = clean_repeating_texture(fname)
        textures.append((fname, t))
        print(f"{fname} -> {t.size}")

    crate = clean_ancient_crate()
    textures.append(("tex_ancient_crate.png", crate))
    print(f"tex_ancient_crate.png -> {crate.size}")

    build_proof_sheet(title_logo, painted_icons, touch_icons, textures)
    print(f"Proof saved to {PROOF_PATH}")


if __name__ == "__main__":
    main()
