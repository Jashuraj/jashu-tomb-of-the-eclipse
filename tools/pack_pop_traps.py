#!/usr/bin/env python3
"""Slices raw_art/sheet_pop_traps.png into 5 clean RGBA sprites in assets/sprites/props/
with exact reverse-alpha Gemini watermark removal and vivid-green keying
(preserving the cyan glow on the pressure plate and oxidized iron on spikes)."""

from __future__ import annotations

from pathlib import Path
import sys
import cv2
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import pack_eclipse_menu_v2 as pe

RAW = ROOT / "raw_art" / "sheet_pop_traps.png"
OUT = ROOT / "assets" / "sprites" / "props"
AUDIT = ROOT / "raw_art" / "_audit_sheets" / "pop_traps_check.png"

NAMES = [
    "prop_spike_trap.png",
    "prop_pendulum_blade.png",
    "prop_crumbling_slab.png",
    "prop_rolling_boulder.png",
    "prop_pressure_plate.png",
]


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    raw = np.array(Image.open(RAW).convert("RGB"))
    clean, _ = pe._remove_square_gemini_wm(raw, "sheet_pop_traps")
    # Remove neon #00FF00 AND darker cast green floor shadows while keeping cyan glow (B>=140) intact!
    rgba = pe._chroma_key_pro(
        clean,
        preserve_fire=False,
        clear_interior_green=True,
        g_min=95,
        diff_min=32,
        despill_radius=5.0,
    )
    rf = rgba[:, :, 0].astype(np.float32)
    gf = rgba[:, :, 1].astype(np.float32)
    bf = rgba[:, :, 2].astype(np.float32)
    is_green_shadow = (gf >= 70.0) & ((gf - np.maximum(rf, bf)) >= 24.0) & (bf < 135.0)
    rgba[:, :, 3] = np.where(is_green_shadow, 0, rgba[:, :, 3])
    # Extra mild despill on spike grate & blade lower rim.
    mrb = np.maximum(rf, bf)
    spill = np.clip(gf - mrb, 0.0, 255.0)
    not_cyan = bf < 130.0
    rgba[:, :, 1] = np.where(not_cyan & (spill > 6.0), np.clip(mrb + spill * 0.08, 0.0, 255.0).astype(np.uint8), rgba[:, :, 1])
    # Clear faint stray pixels inside grate holes via largest-valley split:
    cnt = (rgba[:, :, 3] > 28).sum(axis=0)
    def _min_x(a: int, b: int) -> int:
        return a + int(np.argmin(cnt[a:b]))
    c1 = _min_x(580, 680)
    c2 = _min_x(1060, 1110)
    c3 = _min_x(1580, 1700)
    c4 = _min_x(2050, 2110)
    segs = [(0, c1), (c1, c2), (c2, c3), (c3, c4), (c4, rgba.shape[1])]
    print(f"[CUTS] {segs} min_counts={[int(cnt[x]) for x in (c1, c2, c3, c4)]}")

    proof_imgs: list[tuple[str, np.ndarray]] = []
    for nm, (x0, x1) in zip(NAMES, segs):
        sub = rgba[:, x0:x1].copy()
        # Keep main prop body (drop stray overhanging corner slivers from neighbor slices).
        if nm != "prop_crumbling_slab.png":
            a_bin = (sub[:, :, 3] > 24).astype(np.uint8)
            num_c, lbl_c, st_c, _ = cv2.connectedComponentsWithStats(a_bin, connectivity=8)
            if num_c > 1:
                best = 1 + int(np.argmax(st_c[1:, cv2.CC_STAT_AREA]))
                sub[:, :, 3] = np.where(lbl_c == best, sub[:, :, 3], 0)
        else:
            sub = pe._drop_tiny_specks(sub, min_area=120)
        crop = pe._tight_crop(sub, pad=10)
        crop = pe._fit_max(crop, max_w=512, max_h=512)
        Image.fromarray(crop, mode="RGBA").save(OUT / nm, "PNG", optimize=True)
        print(f"[OUT] {nm} {crop.shape[1]}x{crop.shape[0]}")
        proof_imgs.append((nm, crop))

    cw, ch = 300, 300
    canvas = np.full((ch, cw * len(proof_imgs), 3), (14, 18, 28), dtype=np.uint8)
    for i, (nm, img) in enumerate(proof_imgs):
        ih, iw = img.shape[:2]
        sc = min((cw - 24) / float(iw), (ch - 48) / float(ih))
        nw, nh = max(1, int(iw * sc)), max(1, int(ih * sc))
        rs = cv2.resize(img, (nw, nh), interpolation=cv2.INTER_AREA).astype(np.float32)
        a = rs[:, :, 3:4] / 255.0
        ox = i * cw + (cw - nw) // 2
        oy = 36 + (ch - 48 - nh) // 2
        patch = canvas[oy:oy + nh, ox:ox + nw].astype(np.float32)
        canvas[oy:oy + nh, ox:ox + nw] = np.clip(rs[:, :, :3] * a + patch * (1.0 - a), 0, 255).astype(np.uint8)
        cv2.putText(canvas, nm.replace(".png", ""), (i * cw + 12, 22), cv2.FONT_HERSHEY_SIMPLEX, 0.48, (236, 205, 126), 1, cv2.LINE_AA)
    AUDIT.parent.mkdir(parents=True, exist_ok=True)
    Image.fromarray(canvas, mode="RGB").save(AUDIT, "PNG")
    print(f"[AUDIT] {AUDIT}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
