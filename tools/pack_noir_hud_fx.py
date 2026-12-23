#!/usr/bin/env python3
"""Pack blood liquid bar, cyan magic fog bar, and parry icon assets."""
from __future__ import annotations

import shutil
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
ART = Path(
    r"C:\Users\4N0NYM0U5\.gemini\antigravity\brain\fb4f8f89-a525-4d2e-8870-e424be3711ae"
)
RAW_NOIR = ROOT / "raw_art" / "noir_hud"
OUT_NOIR = ROOT / "assets" / "sprites" / "ui" / "noir_hud"
OUT_UI = ROOT / "assets" / "sprites" / "ui"


def make_h_seamless(arr: np.ndarray, blend_frac: float = 0.08) -> np.ndarray:
    """Apply subtle horizontal wrap-blend so scrolling bar strips never show a seam."""
    h, w, c = arr.shape
    bw = max(4, int(w * blend_frac))
    out = arr.astype(np.float32).copy()
    # Roll half-width, blend center seam smoothly only if left/right edges differ.
    edge_diff = float(np.abs(out[:, 0, :] - out[:, -1, :]).mean())
    print(f"  horizontal edge diff={edge_diff:.2f}")
    if edge_diff > 6.0:
        half = w // 2
        rolled = np.roll(out, half, axis=1)
        t = np.linspace(0.0, 1.0, bw, dtype=np.float32)[None, :, None]
        left_a = rolled[:, half - bw // 2 : half + bw // 2, :]
        right_b = out[:, -bw // 2 :, :]
        # Smooth crossfade across wrapped edges
        for i in range(bw):
            w_f = 0.5 - 0.5 * np.cos(np.pi * (i / max(1, bw - 1)))
            x_dst = (w - bw // 2 + i) % w
            x_src = i % bw
            out[:, x_dst, :] = out[:, x_dst, :] * w_f + rolled[:, (half - bw // 2 + x_src) % w, :] * (1.0 - w_f)
    return np.clip(out, 0, 255).astype(np.uint8)


def pack_strip(src: Path, dst: Path, out_w: int = 512, out_h: int = 128) -> None:
    if not src.exists():
        raise FileNotFoundError(src)
    RAW_NOIR.mkdir(parents=True, exist_ok=True)
    raw_copy = RAW_NOIR / src.name
    if not raw_copy.exists():
        shutil.copy2(src, raw_copy)
    img = Image.open(raw_copy).convert("RGB")
    # Crop a rich horizontal band near vertical center, keeping full width.
    w, h = img.size
    band_h = min(h, int(w * (out_h / out_w) * 1.6))
    y0 = max(0, (h - band_h) // 2)
    crop = img.crop((0, y0, w, y0 + band_h)).resize((out_w, out_h), Image.Resampling.LANCZOS)
    arr = make_h_seamless(np.array(crop))
    Image.fromarray(arr, mode="RGB").save(dst)
    print(f"Saved {dst.relative_to(ROOT)} ({out_w}x{out_h})")


def pack_parry_icon(src: Path, dst: Path, size: int = 128, pad: int = 12) -> None:
    if not src.exists():
        raise FileNotFoundError(src)
    RAW_NOIR.mkdir(parents=True, exist_ok=True)
    raw_copy = RAW_NOIR / src.name
    if not raw_copy.exists():
        shutil.copy2(src, raw_copy)
    img = Image.open(raw_copy).convert("RGB")
    arr = np.array(img, dtype=np.float32)
    lum = 0.299 * arr[:, :, 0] + 0.587 * arr[:, :, 1] + 0.114 * arr[:, :, 2]
    # Crisp luminance-to-alpha matching existing touch icons.
    alpha = np.where(lum < 24.0, 0.0, np.clip((lum - 24.0) / 200.0 * 255.0, 0.0, 255.0)).astype(np.uint8)
    ys, xs = np.where(alpha > 16)
    x0, x1 = int(xs.min()), int(xs.max()) + 1
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    rgba = np.zeros((arr.shape[0], arr.shape[1], 4), dtype=np.uint8)
    rgba[:, :, :3] = 255
    rgba[:, :, 3] = alpha
    crop = Image.fromarray(rgba, mode="RGBA").crop((x0, y0, x1, y1))
    cw, ch = crop.size
    inner = size - pad * 2
    scale = inner / max(cw, ch)
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(ch * scale)))
    res = crop.resize((nw, nh), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    canvas.paste(res, ((size - nw) // 2, (size - nh) // 2), res)
    canvas.save(dst)
    print(f"Saved {dst.relative_to(ROOT)} ({size}x{size})")


def measure_portrait_ring() -> None:
    p = Image.open(OUT_NOIR / "noir_topleft_frame.png").convert("RGBA")
    arr = np.array(p)
    alpha = arr[:, :, 3]
    h, w = alpha.shape
    # Find ALL transparent pixels inside the left bronze circle [x=35..245, y=20..228]
    sub = alpha[20:228, 35:245] < 180
    ys, xs = np.where(sub)
    xs_abs = xs + 35
    ys_abs = ys + 20
    # Compute interior bounds where transparent is strictly inside ring (exclude outside corners)
    # Sample row/col through approximate center (138, 123)
    row = alpha[123, 35:245] < 180
    col = alpha[20:228, 138] < 180
    rx = np.where(row)[0]
    ry = np.where(col)[0]
    hx0, hx1 = 35 + int(rx.min()), 35 + int(rx.max())
    hy0, hy1 = 20 + int(ry.min()), 20 + int(ry.max())
    print(f"HOLE at 880x247: x=[{hx0}..{hx1}] (w={hx1-hx0+1}), y=[{hy0}..{hy1}] (h={hy1-hy0+1})")
    print(f"HOLE at 440x124: x=[{hx0/2:.1f}..{hx1/2:.1f}] (w={(hx1-hx0+1)/2:.1f}), y=[{hy0/2:.1f}..{hy1/2:.1f}] (h={(hy1-hy0+1)/2:.1f})")


def main() -> None:
    OUT_NOIR.mkdir(parents=True, exist_ok=True)
    pack_strip(ART / "crimson_blood_liquid_texture_1797999673502.jpg", OUT_NOIR / "noir_hp_liquid.png", 512, 128)
    pack_strip(ART / "egyptian_arcane_cyan_fog_seamless_1797999695157.jpg", OUT_NOIR / "noir_lucidity_fog.png", 512, 128)
    pack_parry_icon(ART / "parry_icon_ui_1797999670987.jpg", OUT_UI / "icon_parry.png", 128, 12)
    measure_portrait_ring()


if __name__ == "__main__":
    main()
