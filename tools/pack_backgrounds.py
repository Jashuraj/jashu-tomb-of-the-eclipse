#!/usr/bin/env python3
"""Optional panorama background auto-swapper (crops 6% watermark margins -> 1920x1080)."""

from __future__ import annotations

from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
RAW_ROOT = ROOT / "raw_art"
OUT_BG = ROOT / "assets" / "textures" / "backgrounds"

FILES = [
    "bg_l1_pier_nine.png",
    "bg_l2_cairo_museum.png",
    "bg_l3_viaduct_chase.png",
    "bg_l4_auction_ship.png",
]


def main() -> None:
    OUT_BG.mkdir(parents=True, exist_ok=True)
    found = 0
    for fname in FILES:
        src: Path | None = None
        for sub in ("batch_7_backgrounds", "batch_6_backgrounds"):
            cand = RAW_ROOT / sub / fname
            if cand.exists():
                src = cand
                break
        if src is None:
            print(f"skip missing panorama: {fname}")
            continue
        im = Image.open(src).convert("RGB")
        w, h = im.size
        mx = int(round(w * 0.06))
        my = int(round(h * 0.06))
        cropped = im.crop((mx, my, w - mx, h - my)).resize((1920, 1080), Image.Resampling.LANCZOS)
        cropped.save(OUT_BG / fname, "PNG")
        print(f"wrote {fname} (1920x1080) from {src.parent.name}")
        found += 1
    print(f"packed {found} panorama background(s)")


if __name__ == "__main__":
    main()
