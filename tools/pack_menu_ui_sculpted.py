#!/usr/bin/env python3
"""Packs raw_art/menu_bar_active.png and slices raw_art/menu_icons_sheet.png
into assets/textures/title_menu/ with exact Gemini mark removal and soft fire matte."""

from __future__ import annotations

from pathlib import Path
import sys
import cv2
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import pack_eclipse_menu_v2 as pe

RAW = ROOT / "raw_art"
OUT = ROOT / "assets" / "textures" / "title_menu"
AUDIT = RAW / "_audit_sheets"


def _slice_5_icons(rgba: np.ndarray) -> list[np.ndarray]:
    col_has = (rgba[:, :, 3] > 28).any(axis=0)
    segs: list[tuple[int, int]] = []
    in_seg = False
    s0 = 0
    for x, v in enumerate(col_has):
        if v and not in_seg:
            in_seg = True
            s0 = x
        elif not v and in_seg:
            in_seg = False
            if x - s0 >= 60:
                segs.append((s0, x))
    if in_seg and len(col_has) - s0 >= 60:
        segs.append((s0, len(col_has)))
    if len(segs) != 5:
        print(f"WARN: expected 5 icon segments, found {len(segs)}: {segs}")
    out: list[np.ndarray] = []
    for x0, x1 in segs:
        crop = pe._tight_crop(pe._drop_tiny_specks(rgba[:, x0:x1], min_area=20), pad=10)
        # Center inside a clean square 160x160 transparent RGBA canvas preserving aspect ratio.
        h, w = crop.shape[:2]
        side = 160
        sc = (side - 14) / float(max(h, w))
        nw, nh = max(1, int(round(w * sc))), max(1, int(round(h * sc)))
        res = cv2.resize(crop, (nw, nh), interpolation=cv2.INTER_AREA)
        canvas = np.zeros((side, side, 4), dtype=np.uint8)
        ox = (side - nw) // 2
        oy = (side - nh) // 2
        canvas[oy:oy + nh, ox:ox + nw] = res
        out.append(canvas)
    return out


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    AUDIT.mkdir(parents=True, exist_ok=True)

    # 1. Sculpted gold active selection arrow bar.
    b_raw = np.array(Image.open(RAW / "menu_bar_active.png").convert("RGB"))
    b_clean, _ = pe._remove_square_gemini_wm(b_raw, "menu_bar_active")
    b_rgba = pe._drop_tiny_specks(pe._chroma_key_pro(b_clean, preserve_fire=False, clear_interior_green=True, g_min=150, diff_min=55, despill_radius=5.0), min_area=200)
    b_crop = pe._fit_max(pe._tight_crop(b_rgba, pad=6), max_w=1024, max_h=240)
    Image.fromarray(b_crop, mode="RGBA").save(OUT / "menu_bar_active.png", "PNG", optimize=True)
    print(f"[OUT] menu_bar_active.png {b_crop.shape[1]}x{b_crop.shape[0]}")

    # 2. 5 sculpted antique gold icons (preserve glowing Ankh fire!).
    i_raw = np.array(Image.open(RAW / "menu_icons_sheet.png").convert("RGB"))
    i_clean, _ = pe._remove_square_gemini_wm(i_raw, "menu_icons_sheet")
    i_rgba = pe._chroma_key_pro(i_clean, preserve_fire=True, clear_interior_green=False, despill_radius=5.0)
    icons = _slice_5_icons(i_rgba)
    names = ["menu_icon_ankh.png", "menu_icon_pyramid.png", "menu_icon_book.png", "menu_icon_gear.png", "menu_icon_quit.png"]
    for nm, img in zip(names, icons):
        Image.fromarray(img, mode="RGBA").save(OUT / nm, "PNG", optimize=True)
        print(f"[OUT] {nm} {img.shape[1]}x{img.shape[0]}")

    # Proof sheet on dark obsidian (#0B0D12).
    pw, ph = 980, 420
    canvas = np.full((ph, pw, 3), (11, 13, 18), dtype=np.uint8)
    bh, bw = b_crop.shape[:2]
    sc_b = min(900.0 / bw, 160.0 / bh)
    nbw, nbh = int(bw * sc_b), int(bh * sc_b)
    br = cv2.resize(b_crop, (nbw, nbh), interpolation=cv2.INTER_AREA).astype(np.float32)
    ba = br[:, :, 3:4] / 255.0
    patch = canvas[24:24 + nbh, 40:40 + nbw].astype(np.float32)
    canvas[24:24 + nbh, 40:40 + nbw] = np.clip(br[:, :, :3] * ba + patch * (1.0 - ba), 0, 255).astype(np.uint8)
    for idx, img in enumerate(icons):
        ir = img.astype(np.float32)
        ia = ir[:, :, 3:4] / 255.0
        ox = 44 + idx * 184
        oy = 220
        p2 = canvas[oy:oy + 160, ox:ox + 160].astype(np.float32)
        canvas[oy:oy + 160, ox:ox + 160] = np.clip(ir[:, :, :3] * ia + p2 * (1.0 - ia), 0, 255).astype(np.uint8)
    Image.fromarray(canvas, mode="RGB").save(AUDIT / "menu_ui_sculpted_check.png", "PNG")
    print(f"[AUDIT] {AUDIT / 'menu_ui_sculpted_check.png'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
