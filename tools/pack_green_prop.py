#!/usr/bin/env python3
"""Chroma-key + green-despill + tight-crop packer for generated #00FF00 prop sprites."""

from __future__ import annotations

import sys
from pathlib import Path
import numpy as np
from PIL import Image

OUT_DIR = Path(__file__).resolve().parent.parent / "assets" / "sprites" / "props"


def pack_green_prop(src: Path, dst_name: str, max_dim: int = 768) -> None:
    img = Image.open(src).convert("RGBA")
    arr = np.asarray(img, dtype=np.float32)
    r, g, b = arr[..., 0], arr[..., 1], arr[..., 2]
    max_rb = np.maximum(r, b)
    # Remove neon chroma green cleanly (preserve dark olive/gold/brass/bronze/amber fire!).
    green_mask = (g >= 135.0) & ((g - max_rb) >= 48.0)
    # Despill residual green edge tint.
    soft_green = (~green_mask) & (g > max_rb + 12.0) & (g >= 90.0)
    arr[soft_green, 1] = max_rb[soft_green] + 6.0
    arr[green_mask, 3] = 0.0
    # 1-px defringe against pure alpha edge.
    a = arr[..., 3] > 128.0
    h, w = a.shape
    pad = np.pad(a, 1, mode="constant", constant_values=False)
    touch_trans = ~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:])
    fringe = a & touch_trans & ((g - max_rb) >= 18.0)
    arr[fringe, 3] = 0.0
    arr[a & touch_trans & (g > max_rb), 1] = max_rb[a & touch_trans & (g > max_rb)]

    # Tight crop with 10 px margin.
    ys, xs = np.where(arr[..., 3] > 128.0)
    if len(ys) == 0:
        raise RuntimeError(f"Empty cutout for {src}")
    y0, y1 = max(0, int(ys.min()) - 10), min(h, int(ys.max()) + 11)
    x0, x1 = max(0, int(xs.min()) - 10), min(w, int(xs.max()) + 11)
    cropped = Image.fromarray(np.clip(arr[y0:y1, x0:x1], 0, 255).astype(np.uint8), mode="RGBA")
    cw, ch = cropped.size
    if max(cw, ch) > max_dim:
        scale = max_dim / float(max(cw, ch))
        cropped = cropped.resize((max(1, int(cw * scale)), max(1, int(ch * scale))), Image.LANCZOS)
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    out_path = OUT_DIR / dst_name
    cropped.save(out_path)
    # Count residual vivid green pixels.
    check = np.asarray(cropped, dtype=np.float32)
    leaks = int(np.sum((check[..., 3] > 128.0) & (check[..., 1] >= 145.0) & ((check[..., 1] - np.maximum(check[..., 0], check[..., 2])) >= 50.0)))
    print(f"[OK] {dst_name} size={cropped.size[0]}x{cropped.size[1]} green_leaks={leaks}")


def main() -> None:
    if len(sys.argv) < 3 or len(sys.argv) % 2 == 0:
        print("Usage: pack_green_prop.py <src1> <dst_name1> [<src2> <dst_name2> ...]")
        raise SystemExit(1)
    for i in range(1, len(sys.argv), 2):
        pack_green_prop(Path(sys.argv[i]), sys.argv[i + 1])


if __name__ == "__main__":
    main()
