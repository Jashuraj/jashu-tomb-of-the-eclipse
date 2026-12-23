#!/usr/bin/env python3
"""Pack 4 generated Egyptian power emblems (Recall, Weight, Blind, Weld)."""
from __future__ import annotations

import shutil
from pathlib import Path

import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SRC = Path(
    r"C:\Users\4N0NYM0U5\.gemini\antigravity\brain\fb4f8f89-a525-4d2e-8870-e424be3711ae\hud_power_emblems_sheet_v2_1798000832281.jpg"
)
RAW_DEST = ROOT / "raw_art" / "noir_hud"
OUT_DIR = ROOT / "assets" / "sprites" / "ui" / "noir_hud"
AUDIT_DIR = ROOT / "raw_art" / "_audit_sheets"

NAMES = [
    "power_icon_recall.png",
    "power_icon_weight.png",
    "power_icon_blind.png",
    "power_icon_weld.png",
]


def key_vivid_green(img: Image.Image) -> Image.Image:
    rgba = np.array(img.convert("RGBA"), dtype=np.uint8)
    r = rgba[:, :, 0].astype(np.int16)
    g = rgba[:, :, 1].astype(np.int16)
    b = rgba[:, :, 2].astype(np.int16)
    # Key vivid chroma green globally (handles interior holes in Recall, Blind, Weld!)
    # while protecting cyan (high B) and gold (high R).
    vivid = (g >= 140) & ((g - np.maximum(r, b)) >= 62)
    rgba[vivid, 3] = 0

    h, w = rgba.shape[:2]
    # 2-pass border fringe strip + despill
    for _ in range(2):
        alpha = rgba[:, :, 3]
        trans = alpha == 0
        touch = np.zeros((h, w), dtype=bool)
        touch[:-1, :] |= trans[1:, :]
        touch[1:, :] |= trans[:-1, :]
        touch[:, :-1] |= trans[:, 1:]
        touch[:, 1:] |= trans[:, :-1]
        border = (~trans) & touch
        r = rgba[:, :, 0].astype(np.int16)
        g = rgba[:, :, 1].astype(np.int16)
        b = rgba[:, :, 2].astype(np.int16)
        mx = np.maximum(r, b)
        fringe = border & (g >= 120) & ((g - mx) >= 34)
        rgba[fringe, 3] = 0
        desp = border & (~fringe) & (g > mx)
        rgba[desp, 1] = mx[desp].astype(np.uint8)
    return Image.fromarray(rgba, mode="RGBA")


def split_x(mask: np.ndarray, expected: int = 4) -> list[tuple[int, int]]:
    proj = mask.sum(axis=0)
    occ = proj > 8
    segs = []
    s = None
    for i, v in enumerate(occ):
        if v and s is None:
            s = i
        elif not v and s is not None:
            if i - s > 20:
                segs.append((s, i))
            s = None
    if s is not None and len(occ) - s > 20:
        segs.append((s, len(occ)))
    if len(segs) != expected:
        raise RuntimeError(f"Expected {expected} power emblems, got {len(segs)}: {segs}")
    return segs


def fit_square(img: Image.Image, size: int = 128, pad: int = 6) -> Image.Image:
    arr = np.array(img)
    ys, xs = np.where(arr[:, :, 3] > 20)
    crop = img.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    cw, ch = crop.size
    inner = size - pad * 2
    scale = inner / max(cw, ch)
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(ch * scale)))
    res = crop.resize((nw, nh), Image.Resampling.LANCZOS)
    out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    out.paste(res, ((size - nw) // 2, (size - nh) // 2), res)
    return out


def main() -> None:
    RAW_DEST.mkdir(parents=True, exist_ok=True)
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    AUDIT_DIR.mkdir(parents=True, exist_ok=True)
    raw_dst = RAW_DEST / SRC.name
    if not raw_dst.exists():
        shutil.copy2(SRC, raw_dst)
    img = Image.open(raw_dst).convert("RGB")
    rgba = key_vivid_green(img)
    segs = split_x(np.array(rgba)[:, :, 3] > 20, expected=4)
    sheet = Image.new("RGBA", (620, 168), (12, 17, 28, 255))
    for idx, (name, (x0, x1)) in enumerate(zip(NAMES, segs)):
        cell = rgba.crop((x0, 0, x1, rgba.height))
        out = fit_square(cell, size=128, pad=6)
        out.save(OUT_DIR / name)
        sheet.paste(out, (20 + idx * 148, 20), out)
        print(f"Saved {name}")
    sheet.convert("RGB").save(AUDIT_DIR / "noir_powers_check.png")
    print(f"Saved {AUDIT_DIR / 'noir_powers_check.png'}")


if __name__ == "__main__":
    main()
